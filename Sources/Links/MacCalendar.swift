import EventKit
import Foundation
@testable import Core
// The Mac's own calendars, where Google's show up once the account is added in System Settings.
struct AddEvent: Codable, Equatable, Sendable { var cal: String, title: String, date: ISO; var start: Int? = nil, end: Int? = nil, note: String? = nil; var `repeat` = "none" }
/// `day` and `at` are where it was, which is what picks one day out of a repeating event.
struct ChangeEvent: Codable, Equatable, Sendable { var key: String, day: ISO; var at: Int? = nil; var title = "", date: ISO = ""; var start: Int? = nil, end: Int? = nil, note: String? = nil }
protocol CalendarHelper: Sendable { func status() async -> String; func allow() async -> String; func refresh() async throws; func calendars() async throws -> [Cal]; func events(from: ISO, to: ISO, cals: [String]) async throws -> [RawEv]; func add(_ i: AddEvent) async throws; func change(_ i: ChangeEvent) async throws; func remove(_ i: ChangeEvent) async throws }
actor MacCalendar: CalendarHelper {
  private let store = EKEventStore(), cal = Calendar.current
  func status() -> String { switch EKEventStore.authorizationStatus(for: .event) { case .fullAccess: return "yes"; case .notDetermined: return "ask"; case .writeOnly: return "partly"; default: return "no" } }
  func allow() async -> String { if status() != "yes" { _ = try? await store.requestFullAccessToEvents() }; return status() }
  private func need() throws { if status() != "yes" { throw Why("noaccess") } }
  private func day(_ s: ISO) throws -> Date { let p = s.parts("-").compactMap { Int($0) }; guard p.count == 3, let d = cal.date(from: DateComponents(year: p[0], month: p[1], day: p[2])) else { throw Why("other") }; return d }
  private func iso(_ d: Date) -> ISO { let c = cal.dateComponents([.year, .month, .day], from: d); return String(format: "%04d-%02d-%02d", c.year!, c.month!, c.day!) }
  private func mins(_ d: Date) -> Int { let c = cal.dateComponents([.hour, .minute], from: d); return c.hour! * 60 + c.minute! }
  private func at(_ d: Date, _ m: Int) -> Date { m >= 1440 ? cal.date(byAdding: .day, value: 1, to: d)! : cal.date(bySettingHour: m / 60, minute: m % 60, second: 0, of: d)! }
  private func others(_ e: EKEvent) -> Int { (e.attendees ?? []).filter { !$0.isCurrentUser && $0.participantType != .room && $0.participantType != .resource }.count }
  private func raw(_ e: EKEvent) -> RawEv {
    // An all-day event ends at the last moment of its last day.
    let end = e.isAllDay ? max(e.startDate, e.endDate.addingTimeInterval(-1)) : e.endDate!, n = others(e)
    return RawEv(key: e.eventIdentifier ?? "", cal: e.calendar.calendarIdentifier, title: e.title ?? "", date: iso(e.startDate), to: iso(end), start: e.isAllDay ? nil : mins(e.startDate), end: e.isAllDay ? nil : mins(e.endDate), note: e.notes.map { $0.cut(5000) }, where: e.location, url: e.url?.absoluteString, people: n, repeats: e.hasRecurrenceRules || e.isDetached, canEdit: e.calendar.allowsContentModifications && n == 0 && (e.organizer?.isCurrentUser ?? true), no: (e.attendees ?? []).contains { $0.isCurrentUser && $0.participantStatus == .declined } || e.status == .canceled) }
  /// One day of a repeating event shares its identifier with the rest, so the day and time pick it out.
  private func find(_ i: ChangeEvent) throws -> EKEvent { let d = try day(i.day), l = store.events(matching: store.predicateForEvents(withStart: d, end: cal.date(byAdding: .day, value: 1, to: d)!, calendars: nil)).filter { $0.eventIdentifier == i.key && iso($0.startDate) == i.day }; guard let e = l.first(where: { $0.isAllDay ? i.at == nil : mins($0.startDate) == i.at }) ?? l.first else { throw Why("gone") }; return e }
  private func fill(_ e: EKEvent, _ title: String, _ date: ISO, _ s: Int?, _ end: Int?, _ note: String?) throws {
    let d = try day(date); e.title = title; if let n = note { e.notes = n.orNil }
    // A longer all-day event keeps its length when it moves.
    if let s { e.isAllDay = false; e.startDate = at(d, s); e.endDate = at(d, max(s + 5, end ?? s + 60)) } else { let len = e.isAllDay && e.startDate != nil ? max(0, cal.dateComponents([.day], from: cal.startOfDay(for: e.startDate), to: cal.startOfDay(for: e.endDate.addingTimeInterval(-1))).day ?? 0) : 0; e.isAllDay = true; e.startDate = d; e.endDate = cal.date(byAdding: .day, value: len, to: d)! } }
  private func save(_ f: () throws -> Void) throws { do { try f() } catch { throw Why("refused") } }
  private final class Heard: @unchecked Sendable { private let l = NSLock(); private var t: Date?; var at: Date? { get { l.withLock { t } } set { l.withLock { t = newValue } } } }
  /// Asks Google for news and waits for it. It lands a few seconds later, or nothing comes at all because nothing is new.
  func refresh() async throws { try need(); let heard = Heard(), began = Date(), ear = NotificationCenter.default.addObserver(forName: .EKEventStoreChanged, object: nil, queue: nil) { _ in heard.at = Date() }; defer { NotificationCenter.default.removeObserver(ear) }; store.refreshSourcesIfNecessary(); while true { try await Task.sleep(for: .milliseconds(200)); let gone = Date().timeIntervalSince(began); if let at = heard.at { if Date().timeIntervalSince(at) > 1.5 || gone > 14 { return } } else if gone > 6 { return } } }
  func calendars() throws -> [Cal] { try need(); return store.calendars(for: .event).filter { $0.type != .birthday }.map { Cal(id: $0.calendarIdentifier, name: $0.title, account: $0.source?.title ?? "", canEdit: $0.allowsContentModifications, sub: $0.type == .subscription) } }
  func events(from: ISO, to: ISO, cals: [String]) throws -> [RawEv] { try need(); let l = store.calendars(for: .event).filter { cals.contains($0.calendarIdentifier) }; if l.isEmpty { return [] }; return store.events(matching: store.predicateForEvents(withStart: try day(from), end: cal.date(byAdding: .day, value: 1, to: try day(to))!, calendars: l)).map(raw) }
  func add(_ i: AddEvent) throws {
    try need(); guard let c = store.calendar(withIdentifier: i.cal), c.allowsContentModifications else { throw Why("refused") }; let e = EKEvent(eventStore: store); e.calendar = c; try fill(e, i.title, i.date, i.start, i.end, i.note); let f: [String: EKRecurrenceFrequency] = ["daily": .daily, "weekdays": .weekly, "weekly": .weekly, "monthly": .monthly, "yearly": .yearly]
    if let q = f[i.repeat] { e.addRecurrenceRule(i.repeat == "weekdays" ? EKRecurrenceRule(recurrenceWith: q, interval: 1, daysOfTheWeek: [.monday, .tuesday, .wednesday, .thursday, .friday].map { EKRecurrenceDayOfWeek($0) }, daysOfTheMonth: nil, monthsOfTheYear: nil, weeksOfTheYear: nil, daysOfTheYear: nil, setPositions: nil, end: nil) : EKRecurrenceRule(recurrenceWith: q, interval: 1, end: nil)) }; try save { try store.save(e, span: .thisEvent, commit: true) } }
  func change(_ i: ChangeEvent) throws { try need(); let e = try find(i); if others(e) > 0 { throw Why("invite") }; try fill(e, i.title, i.date, i.start, i.end, i.note); try save { try store.save(e, span: .thisEvent, commit: true) } }
  func remove(_ i: ChangeEvent) throws { try need(); let e = try find(i); if others(e) > 0 { throw Why("invite") }; try save { try store.remove(e, span: .thisEvent, commit: true) } }
}
