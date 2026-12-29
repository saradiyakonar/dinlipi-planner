import SwiftUI
@testable import Core
/// `page` is the page it looks into. With that page turned off, the widget goes too.
struct Widget: Identifiable { let id: String, name: String, about: String, icon: String, hue: Double, span: Int; var page: String?; /** Whether it can be any height. Stories are one row, however tall. */ var loose: Bool { id != "stories" }; let make: () -> AnyView
  init<V: View>(_ id: String, _ name: String, _ about: String, _ icon: String, _ hue: Double, _ span: Int, _ page: String? = nil, _ v: @escaping () -> V) { self.id = id; self.name = name; self.about = about; self.icon = icon; self.hue = hue; self.span = span; self.page = page; make = { AnyView(v()) } } }
let WIDGETS: [Widget] = [
  Widget("late", "Late tasks", "What went past its day. Hidden when nothing has", "clock", 60, 8) { LateCard() },
  Widget("bazaar", "Bazaar list", "What’s left to buy this week", "basket", 130, 4, "meals") { Bazaar_(at: ui.day, small: true) },
  Widget("kitchen", "What can I cook?", "Ideas from what’s at home, and what to use up", "flame", 40, 4, "meals") { CookCard(small: true) },
  Widget("house", "Round the house", "Chores and plants that are ready", "broom", 215, 4, "home") { HouseCard() },
  Widget("week", "How your week went", "The look back you get on Sundays, kept here", "calendar", 265, 12) { WeekCard() },
  Widget("stories", "Stories", "A few everyday moments, new each day", "camera", 330, 12) { Stories() },
  Widget("habits", "Habits", "Everything you’re keeping up", "sprout", 150, 8) { Habits() },
  Widget("water", "Water", "Glasses so far", "droplet", 235, 4) { Water() },
  Widget("schedule", "Today’s schedule", "The day as one sky, with your events on it", "sunrise", 60, 8, "calendar") { ScheduleCard() },
  Widget("upcoming", "Coming up", "Events over the next seven days", "calendar", 285, 4, "calendar") { Upcoming() },
  Widget("countdown", "Countdown", "Days until something you’re waiting for", "hour", 30, 4, "calendar") { Countdown() },
  Widget("tasks", "Today’s tasks", "What’s picked or due", "check", 75, 4) { TasksCard() },
  Widget("doing", "In progress", "Work you’ve started, in review or stuck", "work", 265, 4, "work") { Doing() },
  Widget("prs", "Pull requests", "Your open ones on GitHub", "pr", 155, 4, "work") { Prs() },
  Widget("heatwork", "Work GitHub", "A year of contributions", "commit", 250, 8, "work") { GitHeat(slot: .work) },
  Widget("heatmine", "Personal GitHub", "A year of contributions, your own account", "repo", 300, 8, "work") { GitHeat(slot: .mine) },
  Widget("meals", "Today’s meals", "What’s on the plate", "meals", 45, 4, "meals") { Thali() },
  Widget("cook", "Something to cook", "A recipe from your journal", "utensils", 20, 4, "meals") { Cook() },
  Widget("mood", "Mood", "How the day feels", "smile", 45, 4) { Mood() },
  Widget("sleep", "Sleep", "Last night’s hours", "moon", 280, 4) { SleepCard() },
  Widget("breathe", "Breathe", "A slow minute", "wind", 200, 4) { Breathe() },
  Widget("money", "Money", "Spent this month, and a quick way to add", "money", 145, 4, "money") { MoneyToday() },
  Widget("month", "In and out", "What came in, what went, what’s left", "wallet", 155, 4, "money") { MonthMoney() },
  Widget("bills", "Bills due", "The next two weeks, to tick off", "receipt", 85, 4, "money") { Bills() },
  Widget("library", "Library", "The book you’re in, and your shelf", "library", 20, 8, "library") { Library() },
  Widget("line", "A saved line", "One you kept from a book", "quote", 40, 4, "library") { SavedLine() },
  Widget("exams", "Exams", "Days left for each", "graduation", 300, 4, "study") { Exams() },
  Widget("revise", "To revise", "Topics that are due again", "brain", 320, 4, "study") { Revise() },
  Widget("pinned", "Pinned notes", "The ones you pinned", "pin", 75, 4, "notes") { Pinned() },
  Widget("tree", "Your tree", "It grows with your points", "flower", 140, 4) { Tree() },
  Widget("consistency", "Consistency", "Your habits, day by day", "target", 160, 8) { Consistency() },
  Widget("balance", "Life balance", "Which parts of life got your time", "heart", 350, 4) { BalanceCard() },
  Widget("goals", "Goals", "The big things, and the next step", "goals", 195, 12, "goals") { GoalsMini() }]
func onToday(_ ids: [String], _ off: [String]) -> [Widget] { ids.compactMap { id in WIDGETS.first { $0.id == id } }.filter { $0.page == nil || !off.contains($0.page!) } }
/// Widgets from a page that's turned off keep their place for when it's back.
func orderToday(_ l: [String]) { var q = l; let ids = S.settings.today; update { $0.settings.today = ids.map { l.contains($0) ? q.removeFirst() : $0 } } }
/// Whatever's been chosen, in that order. What's on screen comes first; the rest follow a few at a time, so opening Today never drops a frame.
struct TodayPage: View { /** How many cards are in place. The top of the page comes first, and the cards under it one by one once it has opened, so nothing holds it up. */ @State private var n = 0; @State private var edit = false; @State private var spots = Spots(); @State private var held: Held?; @State private var line: [String]?; @State private var sizing: (id: String, size: CardSize)?
  /// Where every card is. Kept out of sight of the page, so noting it down doesn't draw anything again.
  private final class Spots { var at: [String: CGRect] = [:]; var home = CGPoint.zero; var last = CGPoint.zero; var pull: Timer?; var wide = 0.0; var from: CGRect?; let known = Pack.Known() }
  private struct Held { let id: String, size: CGSize, grab: CGSize; var p: CGPoint }
  /// The size a card has: as it's being dragged, as it was left, or as it comes.
  private func size(_ w: Widget) -> CardSize { let z = sizing?.id == w.id ? sizing!.size : S.settings.sizes?[w.id] ?? CardSize(); return CardSize(span: z.span ?? w.span, h: w.loose ? z.h : nil) }
  /// Pulls a card's edge. It's as wide as so many columns, and as tall as it's left.
  private func pull(_ w: Widget, _ d: CGSize, _ x: Bool, _ y: Bool) { guard let r = spots.from ?? spots.at[w.id] else { return }; if spots.from == nil { spots.from = r }; let n = Pack.columns(spots.wide), one = (spots.wide - 16 * Double(n - 1)) / Double(n); var z = S.settings.sizes?[w.id] ?? CardSize()
    if x { let k = min(n, max(w.span > 4 ? 2 : 1, Int(((r.width + d.width + 16) / (one + 16)).rounded()))), now = Int(((r.width + 16) / (one + 16)).rounded()); if k != now { z.span = k == 1 ? 4 : k == 2 ? 8 : k == n ? 12 : 10 } }
    if y && w.loose && abs(d.height) > 4 { z.h = min(1000, max(150, ((r.height + d.height) / 10).rounded() * 10)) }
    let new = sizing?.id != w.id || sizing!.size.span != z.span; if sizing?.id == w.id && sizing!.size == z { return }; if new { moving { sizing = (w.id, z) } } else { sizing = (w.id, z) } }
  private func sized() { spots.from = nil; guard let q = sizing else { return }; if q.size != (S.settings.sizes?[q.id] ?? CardSize()) { undoable("\(WIDGETS.first { $0.id == q.id }?.name ?? "Card") has a new size", icon: "widgets") { $0.settings.sizes = ($0.settings.sizes ?? [:]).merging([q.id: q.size]) { $1 } } }; sizing = nil }
  private func usual(_ w: Widget) { if S.settings.sizes?[w.id] == nil { return }; moving { undoable("\(w.name) is its usual size", icon: "widgets") { $0.settings.sizes?[w.id] = nil } } }
  private func nudge(_ w: Widget, _ dw: Int, _ dh: Double) { guard let r = spots.at[w.id] else { return }; let n = Pack.columns(spots.wide), one = (spots.wide - 16 * Double(n - 1)) / Double(n); _ = r; pull(w, CGSize(width: Double(dw) * (one + 16), height: dh), dw != 0, dh != 0); sized() }
  private func list() -> [Widget] { let p = S.settings, late = lateTasks(S, ui.day).isEmpty; return onToday(line ?? p.today, p.hidden).filter { w in !(w.id == "late" && late) && !(w.id == "house" && S.cares.isEmpty) && !(w.id == "kitchen" && S.pantry.isEmpty && S.recipes.isEmpty) } }
  /// Picks a card up from any spot that isn't a button. The others make room as it passes over them.
  private func carry(_ w: Widget) -> some Gesture { DragGesture(minimumDistance: 8, coordinateSpace: .global).onChanged { e in
      if held == nil { guard let r = spots.at[w.id] else { return }; let s = CGPoint(x: e.startLocation.x - spots.home.x, y: e.startLocation.y - spots.home.y); spots.last = e.startLocation; line = S.settings.today; withAnimation(T.calm ? nil : .snap) { held = Held(id: w.id, size: r.size, grab: CGSize(width: s.x - r.minX, height: s.y - r.minY), p: s) } }
      place(e.location); pull(e.location.y) }.onEnded { _ in spots.pull?.invalidate(); spots.pull = nil; let l = line; moving { held = nil; if let l, l != S.settings.today { orderToday(l) }; line = nil } } }
  private func place(_ g: CGPoint) { guard held != nil else { return }; let p = CGPoint(x: g.x - spots.home.x, y: g.y - spots.home.y); held!.p = p; if hypot(g.x - spots.last.x, g.y - spots.last.y) < 24 { return }
    spots.last = g; guard let id = held?.id, let now = line else { return }; if let l = landing(id, p, now), l != now { moving { line = l } } }
  /// The order that puts what's carried where the pointer is. It takes that place, and the others move as little as they can.
  private func landing(_ id: String, _ p: CGPoint, _ now: [String]) -> [String]? { let shown = list().map(\.id), span = Dictionary(uniqueKeysWithValues: WIDGETS.map { ($0.id, size($0).span!) }), set = Set(WIDGETS.filter { size($0).h != nil }.map(\.id)); guard shown.count > 1, let i = shown.firstIndex(of: id), spots.wide > 0 else { return nil }
    func at(_ l: [String]) -> [String: CGRect] { let k = spots.known, r = Pack(fixed: Set(l.indices.filter { set.contains(l[$0]) })).lay(spots.wide, l.map { span[$0] ?? 4 }) { j, w in k.tall[k.key(l[j], w)] ?? spots.at[l[j]]?.height ?? 300 }; return Dictionary(uniqueKeysWithValues: zip(l, r.at)) }
    func off(_ r: CGRect) -> Double { hypot(max(0, r.minX - p.x, p.x - r.maxX), max(0, r.minY - p.y, p.y - r.maxY)) }
    let was = at(shown), mine = off(was[id]!); if mine == 0 { return nil }
    var tries: [[String]] = []; for j in shown.indices where j != i { var l = shown; l.remove(at: i); l.insert(id, at: j); tries.append(l); l = shown; l.swapAt(i, j); tries.append(l) }
    // Under the pointer comes first. Between orders that manage that, the one that disturbs the fewest cards.
    let best = tries.map { l -> (l: [String], off: Double, moved: Int) in let r = at(l); return (l, off(r[id]!), l.filter { $0 != id && abs(r[$0]!.minX - was[$0]!.minX) + abs(r[$0]!.minY - was[$0]!.minY) > 40 }.count) }.min { ($0.off, $0.moved) < ($1.off, $1.moved) }!
    guard best.off < mine - 1 else { return nil }; var q = best.l; return now.map { best.l.contains($0) ? q.removeFirst() : $0 } }
  /// Near the top or bottom of the window, the page moves along.
  private func pull(_ y: Double) { let by = y < 70 ? -14.0 : y > T.tall - 70 ? 14.0 : 0; spots.pull?.invalidate(); spots.pull = nil; if by == 0 { return }; let t = Timer(timeInterval: 1 / 60, repeats: true) { _ in ui.nudge = Nudge(by: by, n: ui.nudge.n + 1) }; RunLoop.main.add(t, forMode: .common); spots.pull = t }
  private func cell(_ w: Widget) -> some View {
    let slot = Slot_(w: w, h: size(w).h, mine: held?.id == w.id, sizing: sizing?.id == w.id, pull: { pull(w, $0, $1, $2) }, done: sized, usual: { usual(w) })
    let placed = slot.onGeometryChange(for: CGRect.self) { $0.frame(in: .named("today")) } action: { spots.at[w.id] = $0 }.onDisappear { spots.at[w.id] = nil }.gesture(carry(w))
    let moves = placed.accessibilityAction(named: "Move \(w.name) earlier") { step(w.id, -1) }.accessibilityAction(named: "Move \(w.name) later") { step(w.id, 1) }
    let wide = moves.accessibilityAction(named: "Make \(w.name) wider") { nudge(w, 1, 0) }.accessibilityAction(named: "Make \(w.name) narrower") { nudge(w, -1, 0) }
    return wide.accessibilityAction(named: "Make \(w.name) taller") { nudge(w, 0, 60) }.accessibilityAction(named: "Make \(w.name) shorter") { nudge(w, 0, -60) } }
  var body: some View { let all = list()
    VStack(spacing: 16) { TodayHero { edit = true }; SayBar(); MeCard(); NewsCard(); SundayCard(); EveningStrip(); DayCard()
      if all.isEmpty { Card { Empty("Nothing else on Today yet", "Pick what you’d like to see under your day.", icon: "widgets") { Btn("Choose widgets", .main) { edit = true } } } }
      Pack(names: all.prefix(n).map(\.id), known: spots.known, fixed: Set(all.indices.filter { size(all[$0]).h != nil })) { ForEach(all.prefix(n)) { w in cell(w).span(size(w).span!) } }
        .coordinateSpace(name: "today").onGeometryChange(for: Double.self) { $0.size.width } action: { spots.wide = $0 }.onGeometryChange(for: CGPoint.self) { $0.frame(in: .global).origin } action: { o in let d = CGPoint(x: o.x - spots.home.x, y: o.y - spots.home.y); spots.home = o; if held != nil { held!.p.x -= d.x; held!.p.y -= d.y } }
        .overlay(alignment: .topLeading) { if let h = held, let w = WIDGETS.first(where: { $0.id == h.id }) { w.make().environment(\.sized, size(w).h != nil).frame(width: h.size.width, height: h.size.height).scaleEffect(1.02).shadow(color: .black.opacity(0.22), radius: 22, y: 12).offset(x: h.p.x - h.grab.width, y: h.p.y - h.grab.height).allowsHitTesting(false).accessibilityHidden(true) } } }
      .task(id: "\(n)/\(all.count)") { Tests.filled = n >= all.count; if n < all.count { try? await Task.sleep(for: .milliseconds(n == 0 ? 240 : 24)); if !Task.isCancelled { n += 1 } } }
      .sheet($edit) { c in EditToday(close: c) } }
  private func step(_ id: String, _ by: Int) { var l = list().map(\.id); guard let i = l.firstIndex(of: id), l.indices.contains(i + by) else { return }; l.swapAt(i, i + by); moving { orderToday(l) } }
  /// A card in its place, with a grip that shows it can be carried.
  private struct Slot_: View { let w: Widget, h: Double?, mine: Bool, sizing: Bool; let pull: (CGSize, Bool, Bool) -> Void, done: () -> Void, usual: () -> Void; @State private var over = false
    var body: some View { w.make().environment(\.sized, h != nil).frame(height: h.map { CGFloat($0) }).overlay { if !mine { Edges(name: w.name, show: over || sizing, tall: w.loose, pull: pull, done: done, usual: usual) } }.opacity(mine ? 0 : 1).overlay { if mine { RoundedRectangle(cornerRadius: 24).strokeBorder(T.line2, style: StrokeStyle(lineWidth: 2, dash: [7, 6])) } }.overlay(alignment: .top) { Icon("grip", 15).rotationEffect(.degrees(90)).fg(T.ink3).frame(width: 44, height: 18).contentShape(Rectangle()).pointerStyle(mine ? .grabActive : .grabIdle).opacity(over && !mine ? 1 : 0).animation(T.calm ? nil : .easeOut(duration: 0.15), value: over).help("Drag to move \(w.name)").accessibilityHidden(true) }.contentShape(RoundedRectangle(cornerRadius: 24)).hovers { over = $0 } } } }
/// The edges of a card, to pull it bigger or smaller by. Twice on the corner gives it its usual size back.
struct Edges: View { let name: String, show: Bool; var wide = true, tall = true; let pull: (CGSize, Bool, Bool) -> Void, done: () -> Void, usual: () -> Void
  private func drag(_ x: Bool, _ y: Bool) -> some Gesture { DragGesture(minimumDistance: 2, coordinateSpace: .global).onChanged { pull($0.translation, x, y) }.onEnded { _ in done() } }
  var body: some View { ZStack(alignment: .bottomTrailing) { Color.clear.allowsHitTesting(false)
      if wide { Color.clear.frame(width: 9).frame(maxHeight: .infinity).padding(.vertical, 26).contentShape(Rectangle()).pointerStyle(.frameResize(position: .trailing)).highPriorityGesture(drag(true, false)) }
      if tall { Color.clear.frame(height: 9).frame(maxWidth: .infinity).padding(.horizontal, 26).contentShape(Rectangle()).pointerStyle(.frameResize(position: .bottom)).highPriorityGesture(drag(false, true)) }
      Canvas { c, z in for d in [5.0, 10.0] { c.stroke(Path { $0.move(to: CGPoint(x: z.width - 7 - d, y: z.height - 7)); $0.addLine(to: CGPoint(x: z.width - 7, y: z.height - 7 - d)) }, with: .color(T.ink2), style: StrokeStyle(lineWidth: 1.6, lineCap: .round)) } }.frame(width: 26, height: 26).opacity(show ? 1 : 0).animation(T.calm ? nil : .easeOut(duration: 0.15), value: show).contentShape(Rectangle()).pointerStyle(.frameResize(position: wide ? .bottomTrailing : .bottom)).highPriorityGesture(drag(wide, tall)).simultaneousGesture(TapGesture(count: 2).onEnded(usual)).help("Drag to resize. Double-click for the usual size.") }.accessibilityHidden(true) } }
/// Changes show behind the sheet as they're made.
struct EditToday: View { let close: () -> Void; @State private var drag: (id: String, from: Int, dy: Double)?
  private let H = 54.0
  private func set(_ l: [String]) { moving { update { $0.settings.today = l } } }
  private func put(_ id: String, at j: Int) { var l = onToday(S.settings.today, S.settings.hidden).map(\.id); guard let i = l.firstIndex(of: id), j >= 0, j < l.count, i != j else { return }; l.remove(at: i); l.insert(id, at: j); moving { orderToday(l) } }
  private func face(_ w: Widget) -> some View { HStack(spacing: 10) { Disc(w.icon, w.hue, 36, icon: 16); VStack(alignment: .leading, spacing: 0) { Text(w.name).t(14, 560).one(); Text(w.about).sm().fg(T.ink2).one() }.grow() } }
  private func item(_ w: Widget, _ i: Int, _ n: Int) -> some View { let d = drag.flatMap { $0.id == w.id ? $0 : nil }, id = w.id; return Hov { over in HStack(spacing: 10) {
      Icon("grip", 16).fg(T.ink3).frame(width: 20, height: 34).contentShape(Rectangle()).pointerStyle(d == nil ? .grabIdle : .grabActive).gesture(DragGesture(minimumDistance: 2, coordinateSpace: .global).onChanged { e in let s = drag?.from ?? i; drag = (id, s, e.translation.height); put(id, at: min(n - 1, max(0, s + Int((e.translation.height / H).rounded())))) }.onEnded { _ in withAnimation(T.calm ? nil : .snap) { drag = nil } }).accessibilityHidden(true)
      face(w); HStack(spacing: 0) { IB("arrowUp", "Move \(w.name) up", s: true, off: i == 0, dim: 0.3) { put(id, at: i - 1) }; IB("arrowDown", "Move \(w.name) down", s: true, off: i == n - 1, dim: 0.3) { put(id, at: i + 1) }; IB("x", "Take \(w.name) off Today", s: true) { set(S.settings.today.filter { $0 != id }) } }}
      .padding(.horizontal, 6).frame(height: H).background(RoundedRectangle(cornerRadius: 15).fill(over || d != nil ? T.well : T.card)).scaleEffect(d == nil ? 1 : 1.02) }.offset(y: d.map { $0.dy - Double(i - $0.from) * H } ?? 0).zIndex(d == nil ? 0 : 5) }
  var body: some View { let p = S.settings, on = onToday(p.today, p.hidden), more = WIDGETS.filter { w in !p.today.contains(w.id) && (w.page == nil || !p.hidden.contains(w.page!)) }, away = WIDGETS.contains { $0.page != nil && p.hidden.contains($0.page!) }, tall = min(480, T.tall - 330)
    Sheet("What’s on Today", w: 760, close: close) { Rows(2, 30) {
        VStack(alignment: .leading, spacing: 0) { Text("On Today").s(19).accessibilityAddTraits(.isHeader); Text("Drag them into the order you like, here or on Today itself.").sm().fg(T.ink2).padding(.top, 2).padding(.bottom, 10); ScrollView { if on.isEmpty { Text("Nothing yet. Add something from the other side.").t().fg(T.ink2).wraps().grow().padding(.vertical, 14) }; VStack(spacing: 0) { ForEach(Array(on.enumerated()), id: \.element.id) { i, w in item(w, i, on.count) } }.padding(.horizontal, 8).padding(.vertical, 2) }.scrollDisabled(drag != nil).frame(height: tall).padding(.horizontal, -8) }.accessibilityElement(children: .contain).accessibilityLabel("On Today")
        VStack(alignment: .leading, spacing: 0) { Text("You can add").s(19).accessibilityAddTraits(.isHeader); Text(away ? "Widgets from pages you’ve turned off aren’t here." : "They join at the end.").sm().fg(T.ink2).padding(.top, 2).padding(.bottom, 10); ScrollView { if more.isEmpty { Text("Everything’s already on Today.").t().fg(T.ink2).grow().padding(.vertical, 14) }; VStack(spacing: 0) { ForEach(more) { w in Press(1, { set(S.settings.today + [w.id]) }) { o in HStack(spacing: 10) { face(w); Icon("plus", 16).fg(T.ink3).padding(.trailing, 4) }.padding(.horizontal, 6).frame(height: H).background(RoundedRectangle(cornerRadius: 15).fill(o ? T.well : T.card)) }.accessibilityElement().accessibilityLabel("Add \(w.name)").accessibilityAddTraits(.isButton) } }.padding(.horizontal, 8).padding(.vertical, 2) }.frame(height: tall).padding(.horizontal, -8) }.accessibilityElement(children: .contain).accessibilityLabel("You can add") } }
    foot: { Btn("Back to how it was", .ghost, off: p.today == TODAY && (p.sizes ?? [:]).isEmpty) { moving { update { $0.settings.today = TODAY; $0.settings.sizes = nil } } }; Spacer(); Btn("Done", .main, close) } } }
