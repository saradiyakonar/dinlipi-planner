import SwiftUI
@testable import Core
@testable import Pictures
private func fmtV(_ n: Double) -> String { num((n * 10).rounded() / 10) }
func habitSub(_ h: Habit, _ v: Double, _ t: Double) -> String { h.kind == .check ? (v > 0 ? "Done" : "Not yet") : "\(fmtV(v)) of \(fmtV(t)) \(h.link == .water ? "glasses" : h.link == .sleep ? "hours" : h.unit)" }
func pickHabit(_ id: String, _ day: ISO) { guard let h = S.habits.by(id) else { return }; if h.link == .journal && !habitDone(S, h, day) { return go("journal") }; moving { update { $0.bumpHabit(h, day) } } }
/// Marigolds on a string: one bead per habit, lit as they're done.
struct Garland: View { let done: [Bool]
  var body: some View { let n = Double(done.count), on = done.filter { $0 }.count
    GeometryReader { g in let w = g.size.width, r = min(8.5, w / n / 2.6)
      ZStack { Path { p in p.move(to: CGPoint(x: 4, y: 6)); p.addQuadCurve(to: CGPoint(x: w - 4, y: 6), control: CGPoint(x: w / 2, y: 40)) }.stroke(T.line2, lineWidth: 1.4)
        ForEach(done.indices, id: \.self) { i in let q = (Double(i) + 0.5) / n, lit = i < on, h: Double = i % 2 == 1 ? 58 : 78
          Vec(24, 24, x: -12, y: -12) { c in if lit { for k in 0..<8 { let a = Double(k) / 8 * 6.283; c.circ(cos(a) * r * 0.62, sin(a) * r * 0.62, r * 0.46, ok(0.78, 0.165, h)) } }; c.circ(0, 0, lit ? r * 0.55 : r * 0.62, lit ? ok(0.7, 0.17, h - 10) : T.line2) }
            .frame(width: 24, height: 24).scaleEffect(lit ? 1 : 0.62).animation(T.calm ? nil : .interpolatingSpring(stiffness: 500, damping: 14), value: lit).position(x: q * w, y: 6 + 4 * q * (1 - q) * 17) } } }
      .frame(height: 36).padding(.top, -6).padding(.bottom, 10).accessibilityElement().accessibilityLabel("Habits done").accessibilityValue("\(on) of \(done.count)") } }
struct Tile: View { let h: Habit, day: ISO, edit: () -> Void; @State private var fx = 0; @State private var over = false
  var body: some View { let v = habitValue(S, h, day), t = habitTarget(S, h), st = streak(S, h, day), done = v >= t - 1e-6, mins = max(1, (t - v).rounded())
    WithTimer(only: h.id) { tm, left, _ in let mine = tm?.kind == .habit && tm?.refId == h.id, p = min(1, mine ? max(v / t, 1 - left / tm!.total) : v / t)
      ZStack(alignment: .topLeading) { Button { pickHabit(h.id, day) } label: { VStack(alignment: .leading, spacing: 0) { Icon(done ? "check" : h.icon, 18, w: done ? 3 : 1.9).fg(done ? T.card : T.xl(h.hue)).frame(width: 34, height: 34).background(Circle().fill(done ? T.dl(h.hue) : T.fl(h.hue))).scaleEffect(done ? 1.06 : 1); Spacer(minLength: 0); Text(h.name).t(13.5, 580, lh: 1.25).fg(T.ink).one()
            Text(mine ? clock(left) : h.kind == .check ? (done ? "Done" : h.schedule.isWeekly ? "\(h.schedule.perWeek) times a week" : "Tap when done") : habitSub(h, v, t)).sm(tab: true).fg(T.ink2).one() }.padding(.vertical, 12).padding(.horizontal, 13).frame(maxWidth: .infinity, alignment: .leading).frame(height: 112).contentShape(Rectangle()) }.buttonStyle(Squash()).accessibilityLabel("\(h.name). \(habitSub(h, v, t)).").accessibilityAddTraits(done ? .isSelected : [])
        HStack(spacing: 0) { Spacer(minLength: 0); if st.n > 1 { HStack(spacing: 2) { Icon("flame", 13, fill: true); Text("\(st.n)\(st.unit)").num(12.5, 620) }.fg(T.xl(48, T.dark ? 0.05 : 0.11)).padding(.horizontal, 4).help(st.unit == "w" ? "\(st.n) weeks in a row" : "\(st.n) days in a row") }
          Dots("More for \(h.name)", s: true, [MI("Edit", "edit", edit), h.kind == .timer && !mine ? MI("Start \(Int(mins)) min timer", "play") { startTimer(.habit, h.name, mins, h.id) } : nil, v > 0 ? MI(h.kind == .count ? "Take back \(fmtV(h.step))" : "Clear today", "undo") { moving { update { $0.bumpHabit(h, day, -1) } } } : nil, MI("Remove", "trash", bad: true) { moving { undoable("\(h.name) removed") { $0.habits.edit(h.id) { $0.archived = true } } } }]).frame(width: over ? 26 : 0, alignment: .trailing).clipped().opacity(over ? 1 : 0).animation(T.calm ? nil : .out(0.2), value: over) }.frame(height: 26).padding(.top, 9).padding(.trailing, 8)
        if h.kind == .timer && !done && !mine { IB("play", "Start \(h.name) timer", size: 15, fill: true, c: T.xl(h.hue)) { startTimer(.habit, h.name, mins, h.id) }.background(Circle().fill(T.card).padding(1)).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomTrailing).padding(.trailing, 9).padding(.bottom, 11) }
        XpFloat(at: fx, c: h.hue).padding(.leading, 54).padding(.top, 8) }
        .frame(height: 112).background { ZStack(alignment: .bottom) { T.tl(h.hue); GeometryReader { g in VStack(spacing: -1) { Spacer(minLength: 0); Wave(c: T.fl(h.hue), still: T.calm || p == 0 || !over).frame(height: 8); T.fl(h.hue).frame(height: p > 0 ? g.size.height * p + (p < 1 ? 7 : 14) : 0) }.opacity(p > 0 ? 1 : 0).animation(T.calm ? nil : .timingCurve(0.3, 1.3, 0.5, 1, duration: 0.75), value: p) } }.accessibilityHidden(true).allowsHitTesting(false) }.round(20).hovers { over = $0 }.onChange(of: done) { if done { fx += 1 } } } } }
struct Habits: View { @State private var edit: Habit?; @State private var add = false
  var body: some View { let day = ui.day, list = habitsFor(S, day), done = list.map { habitDone(S, $0, day) }, n = done.filter { $0 }.count, off = isOff(S, day)
    Card("Habits", sub: list.isEmpty ? nil : off ? "Day off, so only if you feel like it" : "\(n) of \(list.count) done") {
      if list.isEmpty { Empty("Nothing planted yet", "Every habit you add becomes something in the picture above. Tick it, and it comes alive.", icon: "sprout") { Btn("Add a habit", .main) { add = true } } }
      else { if !off { Garland(done: done) }
        Rows(min: 148, 10) { ForEach(list) { h in Tile(h: h, day: day) { edit = h } }
          Press(1) { add = true } label: { o in VStack(spacing: 6) { Icon("plus", 20); Text("Add a habit").t(13.5, 540) }.fg(o ? T.ink : T.ink2).frame(maxWidth: .infinity).frame(height: 112).background(RoundedRectangle(cornerRadius: 20).fill(o ? T.well : .clear)).overlay { RoundedRectangle(cornerRadius: 20).strokeBorder(T.line2, style: StrokeStyle(lineWidth: 1.5, dash: [4.5, 4.5])) } } } } }
      .sheet(for: $edit) { h, close in HabitSheet(h: h, close: close) }.sheet($add) { HabitSheet(h: nil, close: $0) } } }
struct HabitSheet: View { let was: Habit?, close: () -> Void; @State private var f: Habit
  init(h: Habit?, close: @escaping () -> Void) { was = h; self.close = close; _f = State(initialValue: h ?? Habit(id: "", name: "", icon: "sprout", hue: 160, kind: .check, target: 1, unit: "", step: 1, schedule: .on([0, 1, 2, 3, 4, 5, 6]), area: .body, createdAt: "")) }
  private var ok_: Bool { !f.name.trim.isEmpty && (f.schedule.isWeekly || !f.schedule.onDays.isEmpty) }
  private func save() { guard ok_ else { return }; var x = f; x.name = f.name.trim; x.target = max(0.5, f.target.isNaN || f.target == 0 ? 1 : f.target); x.step = max(0.5, f.step == 0 ? 1 : f.step)
    moving { update { p in if let w = was { x.id = w.id; x.createdAt = w.createdAt; p.habits.edit(w.id) { $0 = x } } else { x.id = uid(); x.createdAt = ui.day; p.habits.append(x) }; if x.link == .water { p.profile.waterGoal = x.target.rounded() }; if x.link == .sleep { p.profile.sleepGoal = x.target } } }; close() }
  private func start(_ i: HabitIdea) { f = i.habit; let p = S.profile; if f.link == .water { f.target = p.waterGoal } else if f.link == .sleep { f.target = p.sleepGoal } }
  var body: some View { let linked = f.link == .water || f.link == .sleep, ideas = was != nil ? [] : HABIT_IDEAS.filter { i in !S.habits.contains { x in x.archived != true && (x.name == i.habit.name || (i.habit.link != nil && x.link == i.habit.link)) } }
    Sheet(was == nil ? "Add a habit" : "Edit habit", close: close, submit: save) { FormBox {
      if !ideas.isEmpty { Field("Ideas") { Wrap(6) { ForEach(ideas, id: \.key) { i in Chip(i.habit.name, i.habit.hue, icon: i.habit.icon, on: f.name == i.habit.name) { start(i) } } } } }
      Field("Name") { Inp($f.name, "Gym, sketching, text Riya back…", label: "Name", max: 60, focus: true) }
      Field("Icon") { Wrap(4) { ForEach(HABIT_ICONS, id: \.self) { i in let on = f.icon == i; Press(0.92) { f.icon = i } label: { o in Icon(i, 17).fg(on || o ? T.ink : T.ink2).frame(width: 32, height: 32).background(Circle().fill(on ? T.fl(f.hue) : o ? T.well : .clear)) }.accessibilityLabel(i).accessibilityAddTraits(on ? .isSelected : []) } } }
      Field("Colour") { HuePick(f.hue) { f.hue = $0 } }
      if f.link == nil { Field("How you measure it") { Seg("How you measure it", f.kind, [Opt(.check, "Done or not"), Opt(.count, "Count"), Opt(.timer, "Timer")]) { k in f.kind = k; f.target = k == .check ? 1 : k == .timer ? 20 : 5; f.unit = k == .timer ? "min" : k == .count ? "times" : ""; f.step = 1 } } }
      if f.kind != .check { Rows(2, 12) { Field(linked ? "Daily goal" : "Goal") { NumIn(linked ? "Daily goal" : "Goal", f.target, 0.5, 2000, step: f.link == .sleep ? 0.5 : 1) { f.target = $0 ?? .nan } }; if f.kind == .count && f.link == nil { Field("Unit") { Inp($f.unit, label: "Unit", max: 16) } } } }
      Field("When") { VStack(alignment: .leading, spacing: 10) { Seg("When", f.schedule.isWeekly, [Opt(false, "Certain days"), Opt(true, "Times a week")]) { f.schedule = $0 ? .weekly(3) : .on([0, 1, 2, 3, 4, 5, 6]) }
          if f.schedule.isWeekly { let n = f.schedule.perWeek; HStack(spacing: 12) { Range("Times a week", Double(n), 1, 7) { f.schedule = .weekly(Int($0)) }; Text("\(n) a week").num(14, 560).frame(width: 92, alignment: .leading) } }
          else { let ds = f.schedule.onDays; HStack(spacing: 5) { ForEach(0..<7, id: \.self) { i in let on = ds.contains(i); Press { f.schedule = .on(on ? ds.filter { $0 != i } : (ds + [i]).sorted()) } label: { o in Text(DAYS[i]).t(12.5, 540).fg(T.xl(f.hue)).frame(maxWidth: .infinity).frame(height: 28).background(Capsule().fill(on || o ? T.fl(f.hue) : T.tl(f.hue))).overlay { if on { Capsule().strokeBorder(T.dl(f.hue), lineWidth: 1.5) } } }.accessibilityAddTraits(on ? .isSelected : []) } } } } }
      AreaPick(f.area) { f.area = $0 } } } foot: { Btn("Cancel", .ghost, close); Btn(was == nil ? "Add habit" : "Save", .main, off: !ok_, save) } } }
/// Which part of life something belongs to.
struct AreaPick: View { let v: Area, set: (Area) -> Void; init(_ v: Area, _ set: @escaping (Area) -> Void) { self.v = v; self.set = set }
  var body: some View { Field("Part of life") { Wrap(6) { ForEach(AREAS, id: \.id) { a in Chip(a.name, a.hue, on: v == a.id) { set(a.id) } } } } } }
