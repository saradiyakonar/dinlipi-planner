import SwiftUI
/// How wide a column is: so many points, a share of what's left, or as wide as what's in it.
enum Tr { case px(Double), fr(Double), auto }
struct Span: LayoutValueKey { static let defaultValue = 1 }
struct Alone: LayoutValueKey { static let defaultValue = false }
extension View { func span(_ n: Int) -> some View { layoutValue(key: Span.self, value: n) } }
/// A grid of rows. Everything in a row gets the same height, so cards line up.
struct Rows: Layout {
  enum Cols { case of([Tr]), fill(Double), fit(Double) }
  var cols: Cols, gx = 16.0, gy = 16.0, stretch = true, mid = false
  init(_ n: Int, _ gx: Double = 16, _ gy: Double? = nil, stretch: Bool = true, mid: Bool = false) { cols = .of(Array(repeating: .fr(1), count: n)); self.gx = gx; self.gy = gy ?? gx; self.stretch = stretch; self.mid = mid }
  init(_ t: [Tr], _ gx: Double = 16, _ gy: Double? = nil, stretch: Bool = true, mid: Bool = false) { cols = .of(t); self.gx = gx; self.gy = gy ?? gx; self.stretch = stretch; self.mid = mid }
  init(min: Double, _ gx: Double = 16, _ gy: Double? = nil, fit: Bool = false, stretch: Bool = true) { cols = fit ? .fit(min) : .fill(min); self.gx = gx; self.gy = gy ?? gx; self.stretch = stretch }
  struct Cache { var w = -1.0; var plan: Plan? }
  struct Plan { var x: [Double], w: [Double], row: [Int], top: [Double], h: [Double], each: [CGSize], total: Double }
  func makeCache(subviews: Subviews) -> Cache { Cache() }
  func updateCache(_ c: inout Cache, subviews: Subviews) { c = Cache() }
  private func widths(_ W: Double, _ subs: Subviews) -> [Double] {
    switch cols {
    case .fill(let m): let n = max(1, Int((W + gx) / (m + gx))); return Array(repeating: (W - gx * Double(n - 1)) / Double(n), count: n)
    case .fit(let m): let n = min(max(1, subs.count), max(1, Int((W + gx) / (m + gx)))); return Array(repeating: (W - gx * Double(n - 1)) / Double(n), count: n)
    case .of(let t): var w = t.map { q -> Double in if case .px(let p) = q { return p }; return 0 }, fr = 0.0
      for (i, q) in t.enumerated() { if case .fr(let f) = q { fr += f }; if case .auto = q { var k = i; while k < subs.count { w[i] = max(w[i], subs[k].sizeThatFits(.unspecified).width); k += t.count } } }
      let left = max(0, W - gx * Double(t.count - 1) - w.reduce(0, +)); for (i, q) in t.enumerated() { if case .fr(let f) = q { w[i] = left * f / fr } }; return w }
  }
  private func plan(_ W: Double, _ subs: Subviews, _ c: inout Cache) -> Plan {
    if c.w == W, let p = c.plan { return p }; let cw = widths(W, subs), n = cw.count; var p = Plan(x: [], w: [], row: [], top: [], h: [], each: [], total: 0), at = 0, row = 0; var left: [Double] = [0]; for w in cw { left.append(left.last! + w + gx) }
    for s in subs { let k = min(n, s[Span.self]); if at + k > n { at = 0; row += 1 }; p.x.append(left[at]); p.w.append(max(0, left[at + k] - left[at] - gx)); p.row.append(row); at += k }
    p.h = Array(repeating: 0, count: subs.isEmpty ? 0 : row + 1); for (i, s) in subs.enumerated() { let z = s.sizeThatFits(ProposedViewSize(width: p.w[i], height: nil)); p.each.append(z); p.h[p.row[i]] = max(p.h[p.row[i]], z.height) }
    var y = 0.0; for h in p.h { p.top.append(y); y += h + gy }; p.total = max(0, y - gy); c.w = W; c.plan = p; return p
  }
  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize { let W = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? 600; return CGSize(width: W, height: plan(W, subviews, &cache).total) }
  func placeSubviews(in b: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) {
    let p = plan(b.width, subviews, &cache), extra = p.h.count == 1 && b.height > p.total ? b.height - p.total : 0
    for (i, s) in subviews.enumerated() { let H = p.h[p.row[i]] + extra, y = b.minY + p.top[p.row[i]]; s.place(at: CGPoint(x: b.minX + p.x[i], y: mid ? y + (H - p.each[i].height) / 2 : y), anchor: .topLeading, proposal: ProposedViewSize(width: p.w[i], height: stretch ? H : p.each[i].height)) } }
}
/// Cards packed to suit the window: two, three or four columns, each card as tall as it needs, and the next one moving up into whatever room is free.
/// Spans are out of twelve, as in `Rows(12)`: 4 is one column, 8 is two, 12 is the full width.
struct Pack: Layout { var g = 16.0, names: [String] = [], known: Known?, /** Cards of a set height, which never grow to close a gap. */ fixed: Set<Int> = []
  /// How tall each card asked to be at each width, so a new order can be tried out without drawing it.
  final class Known { var tall: [String: Double] = [:]; func key(_ id: String, _ w: Double) -> String { "\(id)|\(Int(w.rounded()))" } }
  struct Cache { var w = -1.0; var plan: Plan? }
  struct Plan { var at: [CGRect] = [], total = 0.0 }
  func makeCache(subviews: Subviews) -> Cache { Cache() }
  func updateCache(_ c: inout Cache, subviews: Subviews) { c = Cache() }
  static func columns(_ W: Double) -> Int { W < 880 ? 2 : W < 1400 ? 3 : 4 }
  /// The most a card grows to close a gap under it, or half its height if that's more. Beyond that it looks stretched.
  private let most = 130.0
  private func plan(_ W: Double, _ subs: Subviews, _ c: inout Cache) -> Plan {
    if c.w == W, let p = c.plan { return p }; let p = lay(W, subs.map { $0[Span.self] }) { i, w in let h = subs[i].sizeThatFits(ProposedViewSize(width: w, height: nil)).height; if let k = known, names.indices.contains(i) { k.tall[k.key(names[i], w)] = h }; return h }; c.w = W; c.plan = p; return p }
  /// Where each card would go, given how wide they are out of twelve and how tall each is at a width.
  func lay(_ W: Double, _ spans: [Int], _ tall: (Int, Double) -> Double) -> Plan { let n = Self.columns(W), one = (W - g * Double(n - 1)) / Double(n), wide = spans.map { $0 > 10 ? n : $0 > 8 ? min(n, 3) : $0 > 4 ? 2 : 1 }
    var p = Plan(at: Array(repeating: .zero, count: spans.count)), foot = Array(repeating: 0.0, count: n), above = Array(repeating: [Int](), count: n), line = Array(spans.indices)
    func spot(_ k: Int) -> (col: Int, y: Double) { var b = (col: 0, y: Double.infinity); for x in 0...(n - k) { let t = foot[x..<(x + k)].max()!; if t < b.y - 1 { b = (x, t) } }; return b }
    /// An empty stretch with nothing above it to grow goes to the cards beside it, which then lie across both columns.
    func spread(_ end: Double, _ cols: Swift.Range<Int>, grown: Bool) { for x in cols where end - foot[x] > most && !(grown && !above[x].isEmpty) { for m in [x - 1, x + 1] where cols.contains(m) { let l = above[m].filter { p.at[$0].minY >= foot[x] - 1 }; guard let top = l.map({ p.at[$0].minY }).min(), top - foot[x] < most, l.allSatisfy({ p.at[$0].width <= one + 1 && !fixed.contains($0) }) else { continue }
        let w = one * 2 + g; if l.contains(where: { tall($0, w) > p.at[$0].height + 1 }) { continue }
        for i in l { p.at[i].origin.x = Double(min(x, m)) * (one + g); p.at[i].size.width = w }; foot[x] = foot[m]; above[x] = []; break } } }
    while !line.isEmpty {
      // The last few, with a clear line above them, share the full width.
      if line.count < n, line.allSatisfy({ wide[$0] == 1 && !fixed.contains($0) }), foot.max()! - foot.min()! < 1 { let m = Double(line.count), w = (W - g * (m - 1)) / m, y = foot[0], h = line.map { tall($0, w) }.max()!; for (j, i) in line.enumerated() { p.at[i] = CGRect(x: Double(j) * (w + g), y: y, width: w, height: h) }; foot[0] = y + h + g; break }
      var q = 0, (col, y) = spot(wide[line[0]])
      // If a wide card would leave a hole, whichever of the next few small ones fills it best goes first. It has to leave less empty than before, so wide cards never wait long.
      let k0 = wide[line[0]]; if k0 > 1, let deep = foot[col..<(col + k0)].min(), y - deep > most {
        func empty(_ f: [Double]) -> Double { (0...(n - k0)).map { x in let t = f[x..<(x + k0)], m = t.max()!; return (m, t.reduce(0.0) { $0 + m - $1 }) }.min { $0.0 < $1.0 - 1 }!.1 }
        let low = foot[col..<(col + k0)].firstIndex(of: deep)!; var best = empty(foot)
        for (j, c) in line.enumerated().prefix(8) where wide[c] == 1 { var f = foot; f[low] += tall(c, one) + g; let e = empty(f); if e < best - 1 { best = e; q = j } }
        if q > 0 { (col, y) = (low, deep) } }
      let i = line.remove(at: q), k = wide[i], w = one * Double(k) + g * Double(k - 1)
      // A wide card closes off the columns it lies across, so what's above it shares out any gap that leaves.
      for x in col..<(col + k) { let gap = y - foot[x], l = above[x].filter { !fixed.contains($0) }; if gap > 1, !l.isEmpty { let low: Double = l.map { Double(p.at[$0].height) }.min()!, more = min(max(most, low * 0.5), gap / Double(l.count)); var down = 0.0; for a in above[x] { p.at[a].origin.y += down; if !fixed.contains(a) { p.at[a].size.height += more; down += more } } } }
      if k > 1 { spread(y - g, col..<(col + k), grown: true) }
      let h = tall(i, w); p.at[i] = CGRect(x: Double(col) * (one + g), y: y, width: w, height: h)
      for x in col..<(col + k) { foot[x] = y + h + g; above[x] = k == 1 ? above[x] + [i] : [] }; if line.isEmpty { spread(foot.max()! - g, 0..<n, grown: false) } }
    p.total = max(0, (foot.max() ?? 0) - g); return p }
  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) -> CGSize { let W = proposal.width.flatMap { $0.isFinite ? $0 : nil } ?? 900; return CGSize(width: W, height: plan(W, subviews, &cache).total) }
  func placeSubviews(in b: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout Cache) { let p = plan(b.width, subviews, &cache); for (i, s) in subviews.enumerated() { let r = p.at[i]; s.place(at: CGPoint(x: b.minX + r.minX, y: b.minY + r.minY), anchor: .topLeading, proposal: ProposedViewSize(r.size)) } }
}
/// Things side by side that carry on underneath when there's no room.
struct Wrap: Layout { var gx = 8.0, gy = 8.0, side = HorizontalAlignment.leading, last = false; /* last: the last thing sits at the far end of its row. */ init(_ g: Double = 8, _ gy: Double? = nil, _ side: HorizontalAlignment = .leading, last: Bool = false) { gx = g; self.gy = gy ?? g; self.side = side; self.last = last }
  private func lines(_ W: Double, _ subs: Subviews) -> [[(Int, CGSize)]] { var out: [[(Int, CGSize)]] = [[]], x = 0.0; for (i, s) in subs.enumerated() { var z = s.sizeThatFits(.unspecified); if z.width > W { z = s.sizeThatFits(ProposedViewSize(width: W, height: nil)) }; if !out[out.count - 1].isEmpty && x + z.width > W + 0.5 { out.append([]); x = 0 }; out[out.count - 1].append((i, z)); x += z.width + gx }; return out }
  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize { let W = proposal.width ?? .infinity, l = lines(W, subviews); let h = l.reduce(0.0) { $0 + ($1.map(\.1.height).max() ?? 0) } + gy * Double(max(0, l.count - 1)), w = (l.map { r -> Double in r.reduce(0.0) { $0 + $1.1.width } + gx * Double(max(0, r.count - 1)) }.max() ?? 0.0); return CGSize(width: side == .leading && !last || !W.isFinite ? w : W, height: h) }
  func placeSubviews(in b: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) { var y = b.minY; for r in lines(b.width, subviews) { let h = r.map(\.1.height).max() ?? 0, w = r.reduce(0.0) { $0 + $1.1.width } + gx * Double(max(0, r.count - 1)); var x = b.minX + (side == .center ? (b.width - w) / 2 : side == .trailing ? b.width - w : 0); for (i, z) in r { if last && i == subviews.count - 1 { x = max(x, b.maxX - z.width) }; subviews[i].place(at: CGPoint(x: x, y: y + (h - z.height) / 2), anchor: .topLeading, proposal: ProposedViewSize(z)); x += z.width + gx }; y += h + gy } }
}
/// Columns like a newspaper's: each thing goes under the last, and the columns end up about as long as each other.
struct Masonry: Layout { var n = 4, least = 230.0, gx = 20.0, gy = 0.0; init(_ n: Int, _ least: Double, _ gx: Double, _ gy: Double = 0) { self.n = n; self.least = least; self.gx = gx; self.gy = gy }
  private func plan(_ W: Double, _ subs: Subviews) -> (w: Double, at: [(Int, Double)], h: Double) {
    let k = max(1, min(n, Int((W + gx) / (least + gx)))), w = (W - gx * Double(k - 1)) / Double(k), hs = subs.map { $0.sizeThatFits(ProposedViewSize(width: w, height: nil)).height }
    func fill(_ lim: Double) -> [(Int, Double)]? { var c = 0, y = 0.0, out: [(Int, Double)] = []; for h in hs { if y > 0 && y + h > lim { c += 1; y = 0; if c >= k { return nil } }; out.append((c, y)); y += h + gy }; return out }
    let all = hs.reduce(0, +) + gy * Double(max(0, hs.count - 1)); var lo = max(hs.max() ?? 0, all / Double(k)), hi = all + 1; for _ in 0..<24 { let m = (lo + hi) / 2; if fill(m) != nil { hi = m } else { lo = m } }; let at = fill(hi) ?? []; return (w, at, zip(at, hs).map { $0.1 + $1 }.max() ?? 0) }
  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize { let W = proposal.width ?? 900; return CGSize(width: W, height: plan(W, subviews).h) }
  func placeSubviews(in b: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) { let p = plan(b.width, subviews); for (i, s) in subviews.enumerated() { s.place(at: CGPoint(x: b.minX + Double(p.at[i].0) * (p.w + gx), y: b.minY + p.at[i].1), anchor: .topLeading, proposal: ProposedViewSize(width: p.w, height: nil)) } }
}
