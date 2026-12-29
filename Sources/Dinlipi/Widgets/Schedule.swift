import SwiftUI
@testable import Core
@testable import Links
@testable import Pictures
private let A = 300.0, B = 1410.0, STARS: [[Double]] = { let r = rng(41); return (0..<34).map { _ in let a = r(), b = r(), c = r(); return [a, b, c] } }()
/// What's open: an event, or a new one.
struct EvAt: Identifiable { var e: Ev? = nil; var day: ISO; var start: Int? = nil; var id: String { (e?.id ?? "new") + day } }
/// The whole day as one sky: the sun walks its arc and events sit where they fall.
struct ScheduleCard: View { @State private var open: EvAt?
  private struct Put: Identifiable { let e: Ev, L: Double, W: Double, k: Int; var id: String { e.id } }
  private func x(_ m: Double, _ w: Double) -> Double { max(0, min(1, (m - A) / (B - A))) * w }
  private func place(_ timed: [Ev], _ w: Double) -> [Put] { var lanes: [Double] = []; return timed.map { e in let label = min(190, Double(e.title.count) * 7.4 + 48), s = Double(e.start!), L = min(x(s, w), w - label - 8), R = max(L + label, x(Double(e.end ?? e.start! + 30), w)); var k = lanes.firstIndex { $0 <= L } ?? lanes.count; if k == lanes.count { lanes.append(0) }; lanes[k] = R + 6; k = min(3, k); return Put(e: e, L: L, W: min(R, w - 6) - L, k: k) } }
  var body: some View { let day = ui.day, min_ = ui.min, _ = desk.v, list = eventsOn(S, day), timed = list.filter { $0.start != nil }, whole = list.filter { $0.start == nil }
    let on = timed.first { $0.start! <= min_ && ($0.end ?? $0.start! + 30) > min_ }, next = timed.first { $0.start! > min_ }, status = on.map { "\($0.title) until \(fmtTime($0.end ?? $0.start! + 30))" } ?? next.map { "Free until \(fmtTime($0.start!))" } ?? (timed.isEmpty ? "An open day" : "Free for the rest of the day")
    Card("Today’s schedule", sub: status) {
      GeometryReader { z in let w = z.size.width; ZStack(alignment: .topLeading) { Sky(w: w, day: day, min_: Double(min_), x: { x($0, w) }); ForEach(place(timed, w)) { p in EvPill(e: p.e, past: (p.e.end ?? p.e.start! + 30) <= min_, w: p.W) { open = EvAt(e: p.e, day: day) }.offset(x: p.L, y: 150 - Double(p.k) * 33) } } }.frame(height: 232).round(18)
      if !whole.isEmpty { Wrap(6) { Text("All day").sm().fg(T.ink2); ForEach(whole) { e in Chip(e.title, areaOf(e.area).hue) { open = EvAt(e: e, day: day) } } }.padding(.top, 12) }
      Spacer(minLength: 0)
    } right: { CalRefresh(small: true); Btn("Open day", .ghost, small: true) { ui.calDay = day; go("calendar") }; IB("plus", "Add an event") { open = EvAt(day: day, start: min(1380, Int((Double(min_ + 1) / 30).rounded(.up)) * 30)) } }.sheet(for: $open) { o, close in EventSheet(e: o.e, date: o.day, start: o.start, close: close) } }
  private struct EvPill: View { let e: Ev, past: Bool, w: Double, act: () -> Void; var body: some View { let c = areaOf(e.area).hue; Press(act) { o in HStack(spacing: 7) { Circle().fill(ok(0.6, 0.16, c)).frame(width: 9, height: 9); Text(e.title).t(12.5, 580).one(); Spacer(minLength: 0) }.fg(ok(0.34, 0.1, c)).padding(.horizontal, 12).frame(width: w, height: 28).background(Capsule().fill(ok(0.985, 0.01, c)).shadow(color: ok(0.2, 0.08, 270, 0.4), radius: 5, y: 4)).offset(y: o ? -2 : 0) }.opacity(past ? 0.72 : 1).help("\(e.title), \(fmtTime(e.start!))").accessibilityLabel("\(e.title), \(fmtTime(e.start!))") } }
  private struct Sky: View { let w: Double, day: ISO, min_: Double, x: (Double) -> Double
    var body: some View { let sun = sunTimes(day, S.settings.city), rise = Double(sun.rise), set = Double(sun.set), H = 232.0, up = min_ >= rise && min_ <= set, y: (Double) -> Double = { 168 - sin(max(0, min(1, ($0 - rise) / (set - rise))) * .pi) * 126 }, p: (Double) -> Double = { max(0, min(1, ($0 - A) / (B - A))) }
      Canvas { g, _ in let st: [(Double, String)] = [(0, "#6d6fb5"), (p(rise), "#c9a6cf"), (p(rise + 70), "#f8d3bd"), (p(rise + 210), "#bfe2f3"), (p(750), "#94cff2"), (p(set - 190), "#b9dcee"), (p(set - 60), "#fbd3a4"), (p(set + 10), "#ee9a90"), (p(set + 90), "#8364a8"), (p(set + 210), "#343b7c"), (1, "#1a2150")]
        g.fill(Path(CGRect(x: 0, y: 0, width: w, height: H)), with: .linearGradient(Gradient(stops: st.map { .init(color: hx($0.1), location: $0.0) }), startPoint: .zero, endPoint: CGPoint(x: w, y: 0)))
        let sx = x(set + 90); for s in STARS { g.circ(sx + (w - sx) * s[0], 10 + 130 * s[1], 0.7 + s[2], .white.opacity(0.75)) }
        g.stroke(Path { q in for i in 0...40 { let m = rise + (set - rise) * Double(i) / 40, a = CGPoint(x: x(m), y: y(m)); if i == 0 { q.move(to: a) } else { q.addLine(to: a) } } }, with: .color(.white.opacity(0.95)), style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [1, 8]))
        if up { g.at(x(min_), y(min_)) { $0.circ(0, 0, 28, hx("#fff3c4", 0.35)); $0.circ(0, 0, 20, hx("#ffe9a0", 0.5)); $0.circ(0, 0, 13, hx("#ffd34f")) } } else { g.at(x(min_), 44) { $0.circ(0, 0, 22, hx("#dfe6ff", 0.18)); $0.shape("M4 -11 A11.5 11.5 0 1 0 11 6 A9 9 0 0 1 4 -11Z", hx("#fff6d8")) } }
        g.shape("M0 \(H - 34) Q \(w * 0.12) \(H - 60) \(w * 0.28) \(H - 40) T \(w * 0.56) \(H - 42) T \(w * 0.84) \(H - 44) T \(w) \(H - 46) V\(H) H0Z", hx("#5fa37a", 0.85)); g.shape("M0 \(H - 26) Q \(w * 0.2) \(H - 40) \(w * 0.4) \(H - 28) T \(w * 0.8) \(H - 30) T \(w) \(H - 26) V\(H) H0Z", hx("#2f6b57"))
        for m in [360.0, 540, 720, 900, 1080, 1260] { g.fill(Path(CGRect(x: x(m) - 0.5, y: H - 27, width: 1, height: 6)), with: .color(.white.opacity(0.7))); g.words(m == 720 ? "Noon" : fmtTime(Int(m)), Letters.sans(12, 540), .white, x(m), H - 12, end: 0.5) }
        g.fill(Path(CGRect(x: x(min_) - 0.8, y: 8, width: 1.6, height: H - 38)), with: .color(.white.opacity(0.9))) }.frame(width: w, height: 232).accessibilityHidden(true) } } }
/// Fetches what's new from Google now, instead of waiting for the next quiet check.
struct CalRefresh: View { var small = false
  var body: some View { let _ = ui.min, asking = desk.asking, bad = desk.why[.calendar], when = asking ? "Asking Google what’s new…" : bad.map { sayWhy(.calendar, $0) } ?? desk.at[.calendar].map { "Updated \(ago($0))" } ?? ""
    if S.settings.links.calendar != nil { if small { Spin(on: asking) { IB("sync", "Refresh calendars", off: asking) { later { await refreshCalendar(true) } } }.help(when) } else { HStack(spacing: 10) { Btn(asking ? "Refreshing" : "Refresh", icon: "sync", off: asking) { later { await refreshCalendar(true) } }; Text(when).sm().fg(bad != nil && !asking ? T.bad : T.ink2).one() } } } } }
/// Turns round and round while something's being fetched.
struct Spin<V: View>: View { let on: Bool; @ViewBuilder let v: () -> V; var body: some View { TimelineView(.animation(minimumInterval: 1 / 30, paused: !on || T.calm)) { t in v().rotationEffect(.degrees(on && !T.calm ? t.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1) * 360 : 0)) } } }

// ── Adding and changing events ──
struct EventSheet: View { var e: Ev? = nil; let date: ISO; var start: Int? = nil; let close: () -> Void; var body: some View { if let e, e.out != nil { OutSheet(e: e, close: close) } else { OwnSheet(e: e, date: date, start: start, close: close) } } }
/// The parts of an event that can be typed.
struct EvForm { var title = ""; var date: ISO; var all = false; var start: Int; var end: Int; var area = Area.home; var rep = Repeat.none; var note = ""; var countdown = false
  var bad: Bool { !all && end <= start }; var good: Bool { !title.trim.isEmpty && !bad } }
private struct WhenRows: View { @Binding var f: EvForm; var drags = false
  var body: some View { Rows(2, 12) { Field("Date") { DateIn("Date", f.date) { if let d = $0 { f.date = d } } }; Field("All day") { Switch(f.all, "All day") { f.all = $0 }.frame(height: 40) } }
    if !f.all { Rows(2, 12) { Field("Starts") { TimeIn("Starts", f.start) { if let v = $0 { let len = max(15, f.end - f.start); f.start = v; if drags { f.end = min(1439, v + len) } } } }; Field("Ends", hint: f.bad ? "Pick a time after the start." : nil) { TimeIn("Ends", f.end) { if let v = $0 { f.end = v } } } } } } }
private let REPS: [Opt<Repeat>] = [Opt(.none, "Never"), Opt(.daily, "Every day"), Opt(.weekdays, "Monday to Friday"), Opt(.weekly, "Every week"), Opt(.monthly, "Every month"), Opt(.yearly, "Every year")]
private struct OwnSheet: View { let e: Ev?, date: ISO, close: () -> Void; @State private var f: EvForm; @State private var at: String; @State private var busy = false
  init(e: Ev?, date: ISO, start: Int?, close: @escaping () -> Void) { self.e = e; self.date = date; self.close = close; let s = e?.start ?? start ?? 600; _f = State(initialValue: EvForm(title: e?.title ?? "", date: e?.date ?? date, all: e != nil && e!.start == nil, start: s, end: e?.end ?? (e?.start != nil ? s + 60 : (start ?? 600) + 60), area: e?.area ?? .home, rep: e?.repeat ?? .none, note: e?.note ?? "", countdown: e?.countdown == true)); _at = State(initialValue: Saver.kept("lastCal") ?? "") }
  private var cals: [Cal] { let side = S.settings.links.calendar?.cals ?? [:]; return desk.cals.filter { $0.canEdit && side[$0.id] != nil } }
  private var cal: Cal? { e == nil ? cals.first { $0.id == at } : nil }
  private func save() { guard f.good, !busy else { return }; if e == nil && !cals.isEmpty { Saver.keep("lastCal", cal?.id ?? "") }; let t = f.title.trim
    if let cal { busy = true; let q = f; later { let done = await calendarDo("\(t) is in \(cal.name)") { try await Mac.calendar.add(AddEvent(cal: cal.id, title: t, date: q.date, start: q.all ? nil : q.start, end: q.all ? nil : q.end, note: q.note, repeat: q.rep.rawValue)) }; busy = false; if done { close() } }; return }
    moving { update { p in var x = e ?? Ev(id: uid(), title: t, date: f.date, area: f.area); x.title = t; x.date = f.date; x.area = f.area; x.repeat = f.rep; x.note = f.note; x.countdown = f.countdown ? true : nil; x.start = f.all ? nil : f.start; x.end = f.all ? nil : f.end; if let e { p.events.edit(e.id) { $0 = x } } else { p.events.append(x) } } }; close() }
  var body: some View { let rep = e != nil && e!.repeat != .none, side = S.settings.links.calendar?.cals ?? [:]
    Sheet(e == nil ? "Add an event" : "Edit event", close: close, submit: save) { FormBox {
      Field("What") { Inp($f.title, "Dentist, movie with Riya, bus to Goa…", label: "What", max: 120, focus: true) }
      if e == nil && !cals.isEmpty { Field("Save it in") { Select("Save it in", cal?.id ?? "", [Opt("", "Dinlipi, just on this Mac")] + cals.map { Opt($0.id, "\($0.name)\(side[$0.id] == .work ? " (work)" : " (personal)")") }) { at = $0 } } }
      WhenRows(f: $f, drags: true); Field("Repeats") { Select("Repeats", f.rep, REPS) { f.rep = $0 } }
      if cal == nil { AreaPick(f.area) { f.area = $0 }; HStack { Text("Count down to it on Today").t().fg(T.ink2).grow(); Switch(f.countdown, "Count down to it on Today") { f.countdown = $0 } } }
      Field("Note") { Area_($f.note, label: "Note") } } }
    foot: { if let e { Btn(rep ? "Delete all" : "Delete", .bad) { undoable(rep ? "All repeats deleted" : "Event deleted") { $0.events.drop(e.id) }; close() }; Spacer() }; if rep { Btn("Skip \(fmtLong(date).parts(" ")[0])", .ghost) { undoable("Removed from this day") { $0.events.edit(e!.id) { $0.skip = ($0.skip ?? []) + [date] } }; close() } }; Btn("Cancel", .ghost, close); Btn(busy ? "Adding…" : e == nil ? "Add event" : "Save", .main, off: !f.good || busy, save) } } }
/// An event that lives in one of the Mac's calendars. Changes go back there; an invitation can only be looked at.
private struct OutSheet: View { let e: Ev, close: () -> Void; @State private var f: EvForm; @State private var busy = false
  init(e: Ev, close: @escaping () -> Void) { self.e = e; self.close = close; _f = State(initialValue: EvForm(title: e.title, date: e.date, all: e.start == nil, start: e.start ?? 600, end: min(1439, e.end ?? 660), note: e.note)) }
  private var at: ChangeEvent { ChangeEvent(key: e.out!.key, day: e.out!.day, at: e.out!.at) }
  private func run(_ said: String, _ f: @escaping () async throws -> Void) { busy = true; later { let ok = await calendarDo(said, f); busy = false; if ok { close() } } }
  private func save() { guard f.good, !busy else { return }; var a = at; a.title = f.title.trim; a.date = f.date; a.start = f.all ? nil : f.start; a.end = f.all ? nil : f.end; a.note = f.note != e.note ? f.note : nil; let q = a; run("Saved") { try await Mac.calendar.change(q) } }
  private var from: some View { let o = e.out!; return Text("In \(o.calName).\(o.repeats == true && o.canEdit ? " It repeats, and changes here are only for this one." : "")\(o.canEdit ? "" : o.people > 0 ? " Other people are invited, so it can only be changed in Google Calendar." : " It can only be changed in Google Calendar.")").sm().fg(T.ink2).wraps() }
  @ViewBuilder private var join: some View { if let l = e.out!.link { Btn("Join the call", .main, icon: "video") { openLink(l) } } }
  @ViewBuilder private var place: some View { if let w = e.out!.where { Field("Where") { Text(w).t().textSelection(.enabled).wraps() } } }
  private var shown: Bool { !e.note.isEmpty && (e.out!.tidied == true || !e.out!.canEdit) }
  @ViewBuilder private var note: some View { if shown { Field("Note") { Text(e.note).t().textSelection(.enabled).wraps() } } }
  var body: some View { let o = e.out!
    if !o.canEdit { Sheet(e.title, close: close) { FormBox { Text("\(fmtLong(e.date))\(e.start.map { ", \(fmtTime($0)) to \(fmtTime(e.end ?? $0 + 30))" } ?? ", all day")").t(14, 560); place; if o.people > 0 { Text(o.people == 1 ? "One other person invited" : "\(o.people) other people invited").t() }; join; note; from } } foot: { Btn("Close", .main, close) } }
    else { Sheet("Edit event", close: close, submit: save) { FormBox { join; Field("What") { Inp($f.title, label: "What", max: 200, focus: true) }; WhenRows(f: $f); place; if shown { note } else { Field("Note") { Area_($f.note, label: "Note") } }; from } }
      foot: { Btn(o.repeats == true ? "Delete this one" : "Delete", .bad, off: busy) { let a = at; run("\(e.title) deleted") { try await Mac.calendar.remove(a) } }; Spacer(); Btn("Cancel", .ghost, close); Btn(busy ? "Saving…" : "Save", .main, off: !f.good || busy, save) } } } }
