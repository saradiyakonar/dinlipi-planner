import SwiftUI
@testable import Core
/// When the evening look back arrives, unless another time is picked.
let EVENING = 1200
private var shutOn: ISO? { nights.closed ?? Saver.kept("dayClosed") }
/// What the notification and the line on Today say. Nothing when there's nothing to look back on.
func dayLine(_ day: ISO) -> String? { let e = dayEnd(S, day), n = e.done.count, food = ateLine(day); if n == 0 && e.left.isEmpty && food == nil { return nil }
  let did = [n == 0 ? nil : "\(plural(n, "thing")) done", e.left.isEmpty ? nil : "\(e.left.count) still open"].compactMap { $0 }.joined(separator: ", "); return [did.isEmpty ? nil : did + ".", food].compactMap { $0 }.joined(separator: " ") }
/// Opens the look back. A notification left for days opens today instead.
func lookBack(_ day: ISO) { guard S.profile.onboarded else { return }; ui.evening = day == addDays(ui.day, -1) ? day : ui.day }
/// Once an evening, when its time comes. The food is looked at first, so the notification can say how it went.
@MainActor func sendEvening() { let day = ui.day, at = S.settings.evening ?? EVENING; if at == 0 || ui.min < at || shutOn == day || Saver.kept("eveningSent", ISO.self) == day || dayLine(day) == nil { return }; Saver.keep("eveningSent", day)
  later { if claudeOn && !S.profile.sample { await lookAtFood(day) }; if shutOn != day && ui.evening == nil, let l = dayLine(day) { notify("How \(relLow(day, ui.day)) went", l, opens: ["evening": day]) } } }

/// On Today in the evening: one line that opens the look back, for when the notification was missed.
struct EveningStrip: View { var body: some View { let day = ui.day, at = S.settings.evening ?? EVENING; if ui.min >= (at == 0 ? EVENING : at) && shutOn != day, let l = dayLine(day) {
    Card { HStack(spacing: 14) { Disc("moon", T.a, 40, icon: 19); VStack(alignment: .leading, spacing: 1) { Text("How today went").t(15, 600); Text(l).sm().fg(T.ink2).wraps() }.grow(); Btn("Look back", .main) { lookBack(day) }; IB("x", "Put the look back away") { putAway(day) } } } } } }
private func putAway(_ day: ISO) { moving { nights.closed = day }; Saver.keep("dayClosed", day) }

/// What got done, what didn't, tomorrow at a glance and how the food was. One press and the day is closed.
struct LookBack: View { let day: ISO, close: () -> Void
  var body: some View { let s = S, e = dayEnd(s, day), next = nextOn(s, day), ev = eventsOn(s, next).filter { $0.start != nil }, n = e.done.count, food = !ateOn(s, day, now: nowOn(day)).had.isEmpty
    Sheet("How \(relLow(day, ui.day)) went", w: 860, close: close) { VStack(alignment: .leading, spacing: 24) { Rows(min: 220, 28, 18, fit: true) {
        VStack(alignment: .leading, spacing: 7) { head("Done", "check", 150); if n == 0 { Text("Not much ticked off. That’s fine too.").t().fg(T.ink2).wraps() }; ForEach(Array(e.done.prefix(5).enumerated()), id: \.offset) { Text($1).t().lineLimit(2).wraps() }; if n > 5 { Text("and \(n - 5) more").sm().fg(T.ink2) } }.grow()
        VStack(alignment: .leading, spacing: 5) { head("Still open", "clock", 60); if e.left.isEmpty { Text("Nothing. You’re clear.").t().fg(T.ink2) }; ForEach(e.left.prefix(5)) { t in HStack(spacing: 8) { Check(false, "\(t.title), done", c: 265, size: 19) { moving { undoable("Done: \(t.title.cut(40))", icon: "check") { $0.toggleTask(t.id, day) } } }; Text(t.title).t().lineLimit(2).wraps().grow(); Dots("More for \(t.title)", s: true, [MI("Move to \(relLow(next, ui.day))", "arrowDown") { putOff(t.id, to: next) }, MI("Move to next week", "calendar") { putOff(t.id, to: addDays(weekStart(day), 7)) }, MI("Let it go", "x", bad: true) { moving { undoable("\(t.title.cut(40)) deleted") { $0.tasks.drop(t.id) } } }]) } }; if e.left.count > 5 { Text("and \(e.left.count - 5) more").sm().fg(T.ink2) } }.grow()
        VStack(alignment: .leading, spacing: 7) { head(relDay(next, ui.day), "sunrise", 45); Text(ev.isEmpty ? "No meetings." : "\(plural(ev.count, "event")), first at \(fmtTime(ev.map { $0.start! }.min()!)): \(ev.min { $0.start! < $1.start! }!.title)").t().lineLimit(2).wraps(); let c = wantedOn(s, next).filter { t in !e.left.contains { $0.id == t.id } }.count; Text(c == 0 ? "No tasks picked yet." : "\(plural(c, "task")) picked.").t(); if let m = s.meals[next]?[.breakfast] ?? s.meals[next]?[.lunch] { Text("\(s.meals[next]?[.breakfast] != nil ? "Breakfast" : "Lunch"): \(m.name)").t().one() }; if s.plans[next] != nil { Text("It has a plan.").t().fg(T.ink2) } }.grow() }
        if food { EatingCard(day: day, inSheet: true).padding(.top, 20).rule() } } }
    foot: { if shutOn == day { Btn("Done", .main, close) } else { Btn("Not now", .ghost) { close(); putAway(day) }; Spacer(); Btn("Close the day", .main, icon: "moon") { close(); closeDay(day) } } } }
  private func head(_ t: String, _ i: String, _ hue: Double) -> some View { HStack(spacing: 7) { Icon(i, 15).fg(T.dl(hue)); Text(t).t(14, 600) }.accessibilityAddTraits(.isHeader) } }

/// Seven days side by side, to see where there's room and to give loose tasks a day.
struct WeekAhead: View { let close: () -> Void
  private func mins(_ s: Planner, _ d: ISO) -> Int { busyOn(s, d).reduce(0) { $0 + $1.z - $1.a } }
  private func move(_ t: Todo, _ day: ISO) -> [MI?] { (0..<7).map { addDays(day, $0) }.filter { $0 != t.focus }.map { d in MI(relDay(d, day), "calendar") { putOff(t.id, to: d) } } + [t.focus == nil ? nil : MI("No day", "x") { undoable("\(t.title.cut(40)) has no day now") { p in p.tasks.edit(t.id) { $0.focus = nil }; for d in p.plans.keys { p.plans[d]?.blocks.removeAll { $0.ref == t.id } } } }] }
  var body: some View { let s = S, day = ui.day, _ = desk.v, days = (0..<7).map { addDays(day, $0) }, loose = looseTasks(s, day), busy = think.busy.contains("spread"), H = min(330, T.tall - 420)
    Sheet("The week ahead", w: min(1180, T.w - 60), close: close) { VStack(alignment: .leading, spacing: 18) {
        HStack(alignment: .top, spacing: 8) { ForEach(days, id: \.self) { d in col(s, d, day, H) } }
        if loose.isEmpty { Text("Every open task has its day.").t().fg(T.ink2) } else { VStack(alignment: .leading, spacing: 8) { Text(plural(loose.count, "task") + " without a day").t(14, 600); Upto(96) { Wrap(6) { ForEach(loose) { t in Pop("Give \(t.title) a day") { _, flip in Chip(t.title.cut(46), t.due != nil && t.due! < day ? 25 : 265, flip) } content: { c in MenuList(items: move(t, day).compactMap { $0 }, close: c) } } } } } } } }
    foot: { Btn("Fill the meals", .ghost, icon: "meals", off: think.busy.contains("meals")) { later { await fillWeek(day) } }; Spacer(); Btn(busy ? "Spreading them" : "Spread them for me", icon: "sparkle", off: busy || loose.isEmpty) { later { await spreadWeek() } }; Btn("Done", .main, close) } }
  private func col(_ s: Planner, _ d: ISO, _ day: ISO, _ H: Double) -> some View { let ev = eventsOn(s, d), l = s.tasks.filter { !$0.done && ($0.focus == d || $0.focus == nil && $0.due == d) }.sorted { ($0.priority, $0.order) < ($1.priority, $1.order) }, off = isOff(s, d), m = mins(s, d)
    return VStack(alignment: .leading, spacing: 8) { VStack(alignment: .leading, spacing: 0) { Text(d == day ? "Today" : DAYS_LONG[dow(d)]).s(18).one(); Text(off ? "Day off" : m == 0 ? "No meetings" : "\(fmtDur(Double(m))) of meetings").sm().fg(T.ink2).one() }
      ScrollView { VStack(alignment: .leading, spacing: 5) { ForEach(ev.prefix(6)) { e in Text("\(e.start.map { fmtTime($0) + " " } ?? "")\(e.title)").sm(540).fg(T.xl(areaOf(e.area).hue)).lineLimit(2).wraps().padding(.horizontal, 8).padding(.vertical, 5).grow().background(RoundedRectangle(cornerRadius: 9).fill(T.tl(areaOf(e.area).hue))) }
          ForEach(l) { t in HStack(alignment: .top, spacing: 2) { Text(t.title).sm(500).lineLimit(3).wraps().grow(); Dots("Move \(t.title)", s: true, move(t, day)) }.padding(.leading, 8).padding(.vertical, 3).background(RoundedRectangle(cornerRadius: 9).fill(T.card)) }
          if let x = s.meals[d]?[.dinner] { HStack(alignment: .top, spacing: 5) { Icon("meals", 13); Text(x.name).sm().lineLimit(2).wraps() }.fg(T.ink2).padding(.top, 2) } }.grow() }.scrollIndicators(.never) }
      .padding(10).frame(height: H).frame(maxWidth: .infinity, alignment: .topLeading).background(RoundedRectangle(cornerRadius: 16).fill(d == day ? T.accSoft.opacity(0.6) : T.well)).accessibilityElement(children: .contain).accessibilityLabel(fmtLong(d)) } }
