import SwiftUI
@testable import Core
/// Birthdays, renewals and papers that run out, so none of them has to be carried around.
struct DatesCard: View { @State private var edit: Remind?; @State private var new = false
  static func face(_ k: RemindKind) -> (String, Double) { switch k { case .birthday: ("gift", 350); case .renewal: ("repeat", 215); case .paper: ("notes", 285); case .warranty: ("check", 145); case .other: ("calendar", 60) } }
  var body: some View { let s = S, day = ui.day, l = s.marks.sorted { (markOn($0, day), $0.name) < (markOn($1, day), $1.name) }, near = marksNear(s, day).count
    Card("Dates to remember", sub: near > 0 ? "\(near) soon" : nil) { if l.isEmpty { Empty("Nothing to keep in your head", "Birthdays, renewals, warranties, your passport. Each comes up in time to do something about it.", icon: "gift") { Btn("Add a date") { new = true } }; Spacer(minLength: 0) }
      else { Roll { VStack(spacing: 0) { each(l) { i, m in DateRow(m: m) { edit = m }.li(i, 8) } } } } }
    right: { if !l.isEmpty { IB("plus", "Add a date to remember") { new = true } } }.sheet(for: $edit) { m, x in DateSheet(m, close: x) }.sheet($new) { x in DateSheet(close: x) } } }
struct DateRow: View { let m: Remind; let open: () -> Void
  var body: some View { let day = ui.day, d = markOn(m, day), f = DatesCard.face(m.kind), near = markOpen(m, day) && addDays(d, -m.ahead) <= day; HStack(spacing: 11) { Disc(f.0, f.1, 32, icon: 15); Press(1, open) { _ in VStack(alignment: .leading, spacing: 0) { Text(m.name).t(14, 540).one(); Text([markSaid(m, day), m.kind == .other ? nil : m.kind.name.low].compactMap { $0 }.joined(separator: ", ")).sm().fg(near && d <= addDays(day, 1) ? T.bad : T.ink2).one() }.grow() }.accessibilityLabel("Edit \(m.name)")
    if near { Dots("What to do about \(m.name)", s: true, [MI("Make it a task for today", "check") { let t = m.kind == .birthday ? "Something for \(m.name)" : "Sort out \(m.name)"; moving { undoable("\(t.cut(50)) is on today", icon: "check") { p in let id = p.addTask(t) { $0.due = max(d, day) }; p.sendTo(id, day, now: ui.min) } } }, MI("It’s taken care of", "x") { moving { undoable("\(m.name.cut(40)): done", sub: m.every == nil ? nil : "Next \(fmtFull(markOn({ var x = m; x.seen = d; return x }(), day)))", icon: "check") { p in if m.every == nil { p.marks.drop(m.id) } else { p.marks.edit(m.id) { $0.seen = d } } } } }]) } } } }
struct DateSheet: View { let m: Remind?, close: () -> Void; @State private var f: Remind; @State private var on: ISO?; @State private var own = false
  init(_ m: Remind? = nil, close: @escaping () -> Void) { self.m = m; self.close = close; _f = State(initialValue: m ?? Remind(id: uid(), kind: .birthday, name: "", on: ui.day, every: 12, ahead: RemindKind.birthday.ahead, addedAt: ui.day)); _on = State(initialValue: m?.on); _own = State(initialValue: m != nil) }
  private var bad: Bool { f.name.trim.isEmpty || on == nil }
  private func save() { guard !bad, let on else { return }; var x = f; x.name = x.name.trim; x.note = x.note?.trim.orNil; if x.on != on { x.seen = nil }; x.on = on; moving { update { if $0.marks.by(x.id) == nil { $0.marks.append(x) } else { $0.marks.edit(x.id) { $0 = x } } } }; close() }
  var body: some View { Sheet(m == nil ? "A date to remember" : "Date to remember", close: close, submit: save) { FormBox {
      Field("What it is") { Wrap(6) { ForEach(RemindKind.allCases, id: \.self) { k in let c = DatesCard.face(k); Chip(k.name, c.1, icon: c.0, on: f.kind == k) { f.kind = k; if !own { f.every = k.every; f.ahead = k.ahead } } } } }
      Field(f.kind == .birthday ? "Whose" : "Name") { Inp($f.name, f.kind == .birthday ? "Riya" : f.kind == .paper ? "Passport" : f.kind == .warranty ? "Headphones" : "Bike insurance", label: "Name", max: 80, focus: m == nil) }
      Rows(2, 12) { Field(f.kind == .paper || f.kind == .warranty ? "Runs out on" : "On") { DateIn("On", on) { on = $0 } }; Field("Again") { Select("Again", f.every ?? 0, [Opt(0, "Just once"), Opt(1, "Every month"), Opt(3, "Every three months"), Opt(6, "Twice a year"), Opt(12, "Every year")]) { own = true; f.every = $0 == 0 ? nil : $0 } } }
      Field("Tell me") { Step_(label: "days before", v: Double(f.ahead), lo: 0, hi: 120, say: f.ahead == 0 ? "On the day" : "\(plural(f.ahead, "day")) before") { own = true; f.ahead = Int($0) } }
      Field("Notes", hint: "Only for you. Claude never sees these.") { Area_(Binding(get: { f.note ?? "" }, set: { f.note = $0 }), f.kind == .birthday ? "Present ideas" : "Where the papers are", label: "Notes", least: 60, max: 1000) } } }
    foot: { if let m { Btn("Delete", .bad) { close(); moving { undoable("\(m.name) deleted") { $0.marks.drop(m.id) } } }; Spacer() }; Btn("Cancel", .ghost, close); Btn(m == nil ? "Add" : "Save", .main, off: bad, save) } } }

// ── Lists ──
struct ListsCard: View { @State private var open: Ticks?; @State private var new = false
  var body: some View { let l = S.lists; Card("Lists") { if l.isEmpty { Empty("Lists you can use again", "Packing, people coming over, a big cooking day. Tick through one, then start it over next time.", icon: "check") { Btn("Make a list") { new = true } }; Spacer(minLength: 0) }
      else { Roll { VStack(spacing: 0) { each(l) { i, x in let n = x.items.filter(\.done).count; Press(1, { open = x }) { _ in HStack(spacing: 11) { Disc("check", x.hue, 32, icon: 15); VStack(alignment: .leading, spacing: 5) { HStack { Text(x.name).t(14, 540).one().grow(); Text("\(n) of \(x.items.count)").num(12.5).fg(T.ink2) }; Bar(x.items.isEmpty ? 0 : Double(n) / Double(x.items.count), x.hue, h: 5, label: "\(x.name), ticked") } } }.accessibilityLabel("Open \(x.name)").li(i, 9) } } } } }
    right: { if !l.isEmpty { IB("plus", "Make a list") { new = true } } }.sheet(for: $open) { x, c in ListSheet(id: x.id, close: c) }.sheet($new) { c in NewList(close: c) { open = $0 } } } }
struct NewList: View { let close: () -> Void, made: (Ticks) -> Void; @State private var name = ""
  private func save(_ lines: [String]) { let n = name.trim; if n.isEmpty { return }; let x = Ticks(id: uid(), name: n.cap.cut(80), items: [], hue: [285, 45, 195, 140, 350, 75][S.lists.count % 6], addedAt: ui.day); moving { update { $0.lists.append(x); $0.addTo(x.id, lines) } }; close(); made(x) }
  private func ask() { let n = name.trim; if n.isEmpty { return }; later { if let l = await thinkList(n, []) { save(l) } } }
  var body: some View { let busy = think.busy.contains("list"), no = name.trim.isEmpty; Sheet("Make a list", close: close, submit: { claudeOn ? ask() : save([]) }) { FormBox { Field("What is it for?") { Inp($name, "Three days in Darjeeling in January", label: "What is it for?", max: 200, focus: true) } } }
    foot: { Btn("Cancel", .ghost, close); Btn(claudeOn ? "Start empty" : "Make it", claudeOn ? .soft : .main, off: no || busy) { save([]) }; if claudeOn { Btn(busy ? "Thinking" : "Write it for me", .main, icon: "sparkle", off: no || busy, ask) } } } }
struct ListSheet: View { let id: String, close: () -> Void; @State private var add = ""
  private func put() { let l = add.split(whereSeparator: { ",\n;".contains($0) }).map(String.init); add = ""; if !l.isEmpty { moving { update { $0.addTo(id, l) } } } }
  var body: some View { if let x = S.lists.by(id) { let n = x.items.filter(\.done).count, busy = think.busy.contains("list"); Sheet(x.name, close: { put(); close() }) { VStack(alignment: .leading, spacing: 12) {
      if x.items.isEmpty { Text("Nothing on it yet.").t().fg(T.ink2) } else { Upto(min(440, T.tall - 330)) { VStack(spacing: 0) { each(x.items) { i, it in HStack(spacing: 11) { Check(it.done, it.text, c: x.hue) { moving { update { p in p.lists.edit(id) { $0.items.edit(it.id) { $0.done.toggle() } } } } }; Strike(it.text, it.done).t(14, 480).grow(); IB("x", "Take \(it.text) off", s: true) { moving { undoable("\(it.text.cut(40)) taken off") { p in p.lists.edit(id) { $0.items.drop(it.id) } } } } }.li(i, 6) } } } }
      HStack(spacing: 8) { Inp($add, "Socks, medicines, tickets", label: "Add to the list", soft: true, enter: put); if claudeOn { Btn(busy ? "Thinking" : "More ideas", icon: "sparkle", off: busy, h: 40) { let have = x.items.map(\.text); later { if let l = await thinkList(x.name, have) { moving { undoable("\(plural(l.count, "thing")) added", icon: "check") { $0.addTo(id, l) } } } } } } } } }
    foot: { Btn("Delete", .bad) { close(); moving { undoable("\(x.name.cut(40)) deleted") { $0.lists.drop(id) } } }; Spacer(); if n > 0 { Btn("Start over") { moving { undoable("Ready to use again") { p in p.lists.edit(id) { l in for i in l.items.indices { l.items[i].done = false } } } } } }; Btn("Done", .main) { put(); close() } } } } }

// ── After an update ──
/// What came with the last big update, with a way straight to each. Gone for good once it's closed.
struct NewsCard: View { @State private var shut = false
  private func one(_ icon: String, _ hue: Double, _ t: String, _ d: String, _ go_: @escaping () -> Void) -> some View { Press(1, go_) { _ in HStack(alignment: .top, spacing: 11) { Disc(icon, hue, 36, icon: 17); VStack(alignment: .leading, spacing: 2) { Text(t).t(14, 580); Text(d).sm().fg(T.ink2).wraps() }.grow() } }.accessibilityLabel(t) }
  var body: some View { if !shut && !S.profile.sample && S.profile.onboarded && Saver.kept("news", String.self) == "kitchen" { Card("New in Dinlipi") { Rows(min: 230, 22, 18, fit: true) {
      one("utensils", 45, "Fill your kitchen", "Say what’s at home and get ideas for what to cook with it.") { goKitchen() }
      one("broom", 215, "Set up your home", "Chores and plants get a rhythm, and dates and lists get a place.") { go("home") }
      one("sparkle", 285, "Tell Dinlipi anything", "Type whatever is on your mind. It gets sorted into the right places.") { ui.tell = true }
      one("palette", 350, "Dress it up", "Twelve colour themes, four kinds of titles, corners and more.") { go("settings") } } }
    right: { IB("x", "Close what’s new") { moving { shut = true }; Saver.keep("news", "seen") } } } } }
