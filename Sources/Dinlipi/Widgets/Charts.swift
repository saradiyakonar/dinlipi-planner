import SwiftUI
@testable import Core
@testable import Links
@testable import Pictures
/// Four strengths for a year of squares.
private func heat(_ i: Int, _ h: Double) -> Color { let q: [(Double, Double)] = T.dark ? [(0.4, 0.06), (0.52, 0.09), (0.66, 0.12), (0.82, 0.13)] : [(0.87, 0.07), (0.76, 0.11), (0.64, 0.13), (0.5, 0.13)]; return ok(q[i - 1].0, q[i - 1].1, h) }
struct Datum: Identifiable { let key: String, label: String, v: Double, tip: String; var now = false; var id: String { key } }
/// One series, one hue, thin bars with a tip on hover. A quiet line marks the target.
struct Bars: View { let data: [Datum], hue: Double; var h = 150.0, goal: Double?, goalLabel: String?; let summary: String; var grow = false; @State private var at: Int?
  var body: some View { GeometryReader { z in let w = z.size.width, full = z.size.height, top = max(1, goal ?? 0, data.map(\.v).max() ?? 0) * 1.08, H = full - 24, g = w / Double(max(1, data.count)), bw = min(26, max(3, g - (g > 14 ? 8 : 2))), y: (Double) -> Double = { H - $0 / top * (H - 8) }
      ZStack(alignment: .topLeading) { Canvas { c, _ in c.fill(Path(CGRect(x: 0, y: H, width: w, height: 1)), with: .color(T.line))
          for (i, d) in data.enumerated() { let b = max(d.v > 0 ? 3 : 0, H - y(d.v)), x = Double(i) * g; if b > 0 { c.fill(Path(roundedRect: CGRect(x: x + (g - bw) / 2, y: H - b, width: bw, height: b), cornerRadii: RectangleCornerRadii(topLeading: min(5, bw / 2, b), topTrailing: min(5, bw / 2, b))), with: .color(T.dl(hue, at == nil || at == i ? 1 : 0.5))) }
            if !d.label.isEmpty { let end = i == data.count - 1 && d.label.count > 2; c.words(d.label, Letters.sans(12, d.now ? 640 : 450, tab: true), d.now ? T.ink : T.ink3, end ? w : x + g / 2, full - 9, end: end ? 1 : 0.5) } }
          if let goal, goal > 0 { c.stroke(Path { $0.move(to: CGPoint(x: 0, y: y(goal))); $0.addLine(to: CGPoint(x: w, y: y(goal))) }, with: .color(T.ink3), style: StrokeStyle(lineWidth: 1, dash: [3, 5])); if let l = goalLabel { let f = Letters.sans(11.5, 450), s = CGSize(width: lineOf(l, f, .black).1, height: 15); c.fill(Path(roundedRect: CGRect(x: w - s.width - 3, y: y(goal) - 4 - s.height, width: s.width + 4, height: s.height), cornerRadius: 4), with: .color(T.card.opacity(0.85))); c.words(l, f, T.ink2, w, y(goal) - 4 - s.height / 2, end: 1) } } }
        if let i = at, data.indices.contains(i) { Color.clear.hoverTip(TipAt(x: Double(i) * g + g / 2, y: max(28, y(data[i].v)), t: data[i].tip), 60, max(60, w - 60)) } }
        .contentShape(Rectangle()).points { p in switch p { case .active(let q): at = data.isEmpty ? nil : min(data.count - 1, max(0, Int(q.x / g))); case .ended: at = nil } } }
      .frame(minHeight: h, idealHeight: h, maxHeight: grow ? .infinity : h).accessibilityElement().accessibilityLabel(summary) } }
/// Squares for each day, a column a week, with a label for the one under the pointer.
private struct Squares: View { struct Sq { let d: ISO, fill: Color?, off: Bool, tip: String }; let w: Double, sq: [Sq], weeks: Int, round: Double, label: String; var months: (Int) -> Bool = { _ in true }; @State private var tip: TipAt?
  var body: some View { let day = ui.day, g = (w - 34) / Double(weeks), z = min(g - 3, 17)
    Canvas { c, _ in func word(_ t: String, _ x: Double, _ y: Double) { c.words(t, Letters.sans(11.5, 450), T.ink3, x, y) }
      for (i, n) in ["Mon", "", "Wed", "", "Fri", "", "Sun"].enumerated() where !n.isEmpty { word(n, 0, 20 + Double(i) * (z + 3) + z / 2) }
      for (i, s) in sq.enumerated() { let x = 34 + Double(i / 7) * g, y = 20 + Double(i % 7) * (z + 3), p = Path(roundedRect: CGRect(x: x, y: y, width: z, height: z), cornerRadius: z * round); if s.d.hasSuffix("-01") && months(i) { word(MONTHS[monthOf(s.d) - 1].cut(3), x, 7) }
        if let f = s.fill { c.fill(p, with: .color(f)) } else if s.d != day { c.stroke(p, with: .color(T.line), lineWidth: 1) }; if s.d == day { c.stroke(p, with: .color(T.ink), lineWidth: 1.8) }; if s.off { c.circ(x + z / 2, y + z / 2, z * 0.17, T.ink3) } } }
      .frame(width: w, height: 20 + 7 * (z + 3)).contentShape(Rectangle()).points { p in guard case .active(let q) = p else { tip = nil; return }; let a = ((q.x - 34) / g).rounded(.down), b = ((q.y - 20) / (z + 3)).rounded(.down), i = Int(a) * 7 + Int(b); guard a >= 0, b >= 0, b <= 6, sq.indices.contains(i) else { tip = nil; return }; tip = TipAt(x: 34 + a * g + z / 2, y: 20 + b * (z + 3), t: sq[i].tip) }
      .hoverTip(tip, 115, max(115, w - 115)).accessibilityElement().accessibilityLabel(label) } }
private struct Key: View { let fills: [Color], r: Double; var body: some View { HStack(spacing: 4) { Text("Less"); ForEach(fills.indices, id: \.self) { RoundedRectangle(cornerRadius: r).fill(fills[$0]).frame(width: 12, height: 12) }; Text("More") } } }
private struct RateKey: Hashable { let rev: Int, day: ISO, weeks: Int }
private struct Rates { let cells: [(d: ISO, r: Double?, off: Bool)], kept: Int, full: Int }
private let rateMemo = Memo<RateKey, Rates>(ratesFor)
private func ratesFor(_ k: RateKey) -> Rates {
  let s = S, start = addDays(weekStart(k.day), -(k.weeks - 1) * 7), first = s.habits.map(\.createdAt).min() ?? "9"; var cells: [(d: ISO, r: Double?, off: Bool)] = []
  for i in 0..<k.weeks * 7 { let d = addDays(start, i); if d > k.day { break }; let r = dayRate(s, d); cells.append((d: d, r: r, off: r == nil && first <= d && isOff(s, d))) }
  let q: [Double] = cells.compactMap { $0.r }, half = q.filter { $0 >= 0.5 }.count, full = q.filter { $0 >= 0.999 }.count
  return Rates(cells: cells, kept: q.isEmpty ? 0 : jsRound(Double(half) / Double(q.count) * 100), full: full)
}
struct Consistency: View {
  var body: some View { Wide { w0 in let w = w0 - 44, weeks = max(16, min(53, Int((w - 34) / 17))), q = rateMemo(RateKey(rev: S.rev, day: ui.day, weeks: weeks)), fills = [T.line] + (1...4).map { heat($0, 158) }
      Card("Consistency", sub: "Last \(weeks) weeks") {
        Squares(w: w, sq: q.cells.map { c in Squares.Sq(d: c.d, fill: c.r.map { r in fills[r == 0 ? 0 : r < 0.4 ? 1 : r < 0.75 ? 2 : r < 0.999 ? 3 : 4] }, off: c.off, tip: "\(fmtFull(c.d)): \(c.off ? "day off" : c.r.map { "\(jsRound($0 * 100))% done" } ?? "nothing planned")") }, weeks: weeks, round: 0.32, label: "You kept at least half your habits on \(q.kept)% of days, and every one of them on \(q.full) days.")
        Spacer(minLength: 0); HStack(spacing: 4) { (Text("\(q.kept)%").foregroundStyle(T.ink).fontWeight(.medium) + Text(" of days on track, \(q.full) perfect day\(q.full == 1 ? "" : "s")")).grow(); RoundedRectangle(cornerRadius: 3.5).strokeBorder(T.line2).frame(width: 12, height: 12).overlay { Circle().fill(T.ink3).frame(width: 4, height: 4) }; Text("Day off").padding(.trailing, 10); Key(fills: fills, r: 4) }.sm(tab: true).fg(T.ink2).padding(.top, 12) } } } }
func times(_ n: Int) -> String { "\(group(n)) contribution\(n == 1 ? "" : "s")" }
/// A year of GitHub, one square a day. Darker means more, measured against the person's own usual days. No streaks, no gaps pointed out.
struct GitHeat: View { let slot: Acc; @State private var open = false
  var body: some View { let who = slot == .work ? S.settings.links.work : S.settings.links.mine, h = desk.heat[slot]
    Card(slot == .work ? "Work on GitHub" : "Personal GitHub", sub: who.map { "@" + $0.login }) {
      if who == nil { Empty(slot == .work ? "Your work on GitHub" : "Your own GitHub", slot == .work ? "Connect the account you use at work to see your year here." : "Your personal account only needs a username.", icon: "commit") { Btn("Connect GitHub") { open = true } } }
      else if let h { Wide(700) { Year(h: h, slot: slot, w: $0) } } else { Text(desk.busy.contains(.github) ? "Fetching your year…" : "Nothing fetched yet. Press Sync on the Work page.").t().fg(T.ink2).padding(.vertical, 30) }
      Spacer(minLength: 0) } right: { if let h { Text("\(times(h.total)) in a year").sm(tab: true).fg(T.ink2) } }.sheet($open) { GithubSheet(slot: slot, close: $0) } } }
private struct Year: View { let h: Heat, slot: Acc, w: Double
  var body: some View { let day = ui.day, weeks = max(16, min(53, Int((w - 34) / 13))), start = addDays(weekStart(day), -(weeks - 1) * 7), m = Dictionary(h.days.map { ($0.date, $0.n) }, uniquingKeysWith: { $1 }), some = m.values.filter { $0 > 0 }.sorted(), q: (Double) -> Int = { some.isEmpty ? 0 : some[Int(Double(some.count - 1) * $0)] }, marks = [q(0.25), q(0.5), q(0.75)], c = slot == .work ? 250.0 : 305, fills = [T.well] + (1...4).map { heat($0, c) }
    let cells = (0..<weeks * 7).map { addDays(start, $0) }.filter { $0 <= day }.map { (d: $0, n: m[$0] ?? 0) }, best = cells.reduce(cells[0]) { $1.n > $0.n ? $1 : $0 }, from = addDays(day, -30), month = cells.filter { $0.d > from }.reduce(0) { $0 + $1.n }
    Squares(w: w, sq: cells.map { x in Squares.Sq(d: x.d, fill: fills[x.n == 0 ? 0 : x.n <= marks[0] ? 1 : x.n <= marks[1] ? 2 : x.n <= marks[2] ? 3 : 4], off: false, tip: "\(fmtFull(x.d)): \(x.n > 0 ? times(x.n) : "nothing")") }, weeks: weeks, round: 0.28, label: "\(times(h.total)) in the last year. \(times(month)) in the last 30 days.\(best.n > 0 ? " The fullest day was \(fmtFull(best.d)), with \(best.n)." : "")", months: { $0 < cells.count - 14 })
    HStack { Text("\(times(month)) in the last 30 days").grow(); Key(fills: fills, r: 3.5) }.sm(tab: true).fg(T.ink2).padding(.top, 12) } }
/// A plant that grows with every level.
struct Tree: View { final class G { var n = -1.0 }; @State private var g = G()
  var body: some View { let xp = totalXp(S), now_ = xpMemo(S)[ui.day] ?? 0, l = levelOf(xp), n = Double(l.n), q = g
    Card(l.stage) { Draw("Your tree at level \(l.n): \(l.stage)") { f in if q.n < 0 || f.calm { q.n = n } else { q.n += (n - q.n) * min(1, f.dt * 1.4) }; paintTree(f.c, f.w, f.h, f.t, abs(n - q.n) < 0.02 ? n : q.n, f.dark) }.frame(minHeight: 200, idealHeight: 200, maxHeight: .infinity).round(18)
      VStack(spacing: 7) { Bar(l.t, label: "Progress to the next level"); HStack(spacing: 0) { Num(xp - l.base); Text(" of \(Core.num(l.next - l.base)) XP").grow(); Text("\(Core.num(now_)) today") }.sm(tab: true).fg(T.ink2) }.padding(.top, 14) } right: { Chip("Level \(l.n)") } } }
/// Six half circles, one per part of life, like ripples.
struct BalanceCard: View {
  var body: some View { let live = balance(S, ui.day).filter(\.any)
    Card("Life balance", sub: "Last 7 days") { if live.isEmpty { Empty("Nothing to weigh yet", "Once your habits begin, this shows which parts of life are getting your time.") }
      else { VStack(spacing: 14) { GeometryReader { z in let k = min(z.size.width / 280, z.size.height / 142); ZStack { ForEach(Array(live.enumerated()), id: \.offset) { i, b in let r = 132 - Double(i) * 19, c = b.area.hue; Half(r: r).stroke(T.tl(c), style: StrokeStyle(lineWidth: 11, lineCap: .round)); Half(r: r).trim(from: 0, to: b.pct).stroke(T.dl(c), style: StrokeStyle(lineWidth: 11, lineCap: .round)).opacity(b.pct > 0 ? 1 : 0).animation(T.calm ? nil : .out(0.9), value: b.pct) } }.frame(width: 280, height: 142).scaleEffect(k).frame(width: z.size.width, height: z.size.height) }.frame(height: 158).accessibilityHidden(true)
          Rows(2, 18, 6) { ForEach(Array(live.enumerated()), id: \.offset) { _, b in let a = b.area; HStack(spacing: 7) { Dot(a.hue); Text(a.name).grow(); Text("\(jsRound(b.pct * 100))%").num(12.5, 560) }.sm() } }; Spacer(minLength: 0) } } } }
  private struct Half: Shape { let r: Double; func path(in _: CGRect) -> Path { Path { $0.addArc(center: CGPoint(x: 140, y: 138), radius: r, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: false) } } } }
struct GoalsMini: View {
  var body: some View { let day = ui.day, open = S.goals.filter { $0.doneAt == nil }.prefix(3), week = stepsDone(S, weekStart(day), day).count
    Card("Goals", sub: open.isEmpty ? nil : week == 0 ? "No steps yet this week" : "\(plural(week, "step")) done this week") { if open.isEmpty { Empty("Where are you headed?", "One big thing, broken into small steps.", icon: "goals") { Btn("Set a goal") { go("goals") } } } else { Rows(min: 240, 28, 14, fit: true) { ForEach(Array(open)) { g in let p = goalPct(g), next = g.steps.first { !$0.done }; HStack(spacing: 14) { Ring(p, g.hue, size: 64, stroke: 7) { Text("\(jsRound(p * 100))%").num(14, 600) }; VStack(alignment: .leading, spacing: 0) { Text(g.title).t(14, 560).one(); Text(next.map { "Next: \($0.title)" } ?? (g.steps.isEmpty ? "Add the first step" : "Every step done")).sm().fg(T.ink2).one() }.grow(); if let next { Check(false, "\(next.title), done", c: g.hue) { let id = g.id; moving { undoable("Step done: \(next.title.cut(40))", icon: "goals") { $0.tickStep(id, next.id, day) } } } } } } } } } right: { Btn("Open goals", .ghost, small: true) { go("goals") } } } }
