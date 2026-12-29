@testable import Core
import Foundation
// Ingredients seen from above, each about 50 across from the middle. `bit` is how it looks in the dish, `raw` how it looks lying on the table.
typealias Draw = (Brush) -> Void
private let GREEN = ["#2f7a3a", "#4b9a45", "#1f5f35"]
func flecks(_ g: Brush, _ l: [[Double]], _ k: Double = 1) { g.dabs(l, GREEN, 15 * k, 6.5 * k) }
/// A leaf with its middle vein, pointing right.
func leaf(_ g: Brush, _ col: String = "#3f8a44", _ L: Double = 50, _ w: Double = 17) {
  let p = g.shape([[-L, 0.0], [-L * 0.4, -w], [L * 0.35, -w * 0.8], [L, 0.0], [L * 0.35, w * 0.85], [-L * 0.4, w]], 1.5)
  g.body(p, col, L * 0.6, BodyLook(dir: 0.3, n: 7))
  g.ink([[-L * 1.15, 1.0], [0.0, 0.0], [L * 0.8, 0.0]], tint2(col, 22), 2.6, 0.8)
  for i in [-0.4, 0.0, 0.4] {
    g.ink([[L * i, 0.0], [L * (i + 0.24), -w * 0.6]], tint2(col, 20), 1.6, 0.6)
    g.ink([[L * i, 0.0], [L * (i + 0.24), w * 0.6]], tint2(col, 20), 1.6, 0.6)
  }
}
func sprig(_ g: Brush) {
  g.ink([[-70.0, 24.0], [-20.0, 6.0], [30.0, -4.0], [74.0, -24.0]], "#4f7d3a", 5)
  for q1 in [[-44.0, 10.0, 1.9], [-40.0, 14.0, -2.3], [-10.0, 0.0, 1.7], [-4.0, 4.0, -1.9], [26.0, -6.0, 1.4], [32.0, -4.0, -1.6], [62.0, -18.0, 0.9], [68.0, -20.0, -1.0], [74.0, -24.0, -0.3]] {
    let x = q1[0]
    let y = q1[1]
    let t = q1[2]
    g.at(x, y, 0.52, t < 0 ? t + 0.7 : t - 0.7 + 0.3, { () -> Void in g.at(48, 0, 1, 0, { () -> Void in leaf(g, g.pick(GREEN), 46, 20) }) })
  }
}
private func citrus(_ skin: String, _ pulp: String, _ pith: String) -> (Brush) -> Void {
  return { (g: Brush) -> Void in
    let o = g.blob(52, 52, 0.02)
    g.body(o, skin, 50, BodyLook(n: 8))
    g.fill(g.blob(46, 46, 0.02), pith)
    for i in stride(from: 0.0, to: 9, by: 1) {
      let a = i / 9 * TAU
      let b = a + TAU / 9 - 0.13
      g.body(g.shape([[cos((a + b) / 2) * 6, sin((a + b) / 2) * 6], [cos(a) * 34, sin(a) * 34], [cos((a + b) / 2) * 41, sin((a + b) / 2) * 41], [cos(b) * 34, sin(b) * 34]], 1), pulp, 16, BodyLook(dir: (a + b) / 2, n: 5, x: cos(a) * 24, y: sin(a) * 24))
    }
  }
}
private func wedge(_ skin: String, _ pulp: String, _ pith: String) -> (Brush) -> Void {
  return { (g: Brush) -> Void in
    let p = g.shape([[-58.0, 6.0], [-34.0, -28.0], [4.0, -40.0], [40.0, -26.0], [58.0, 6.0], [20.0, 16.0], [-20.0, 16.0]], 1)
    g.body(p, skin, 50, BodyLook(dir: 0, n: 8))
    g.body(g.shape([[-50.0, 4.0], [-28.0, -20.0], [4.0, -30.0], [34.0, -18.0], [50.0, 4.0], [16.0, 9.0], [-18.0, 9.0]], 1), pith, 40, BodyLook(n: 3))
    g.body(g.shape([[-42.0, 2.0], [-24.0, -14.0], [4.0, -23.0], [28.0, -13.0], [42.0, 2.0], [14.0, 5.0], [-16.0, 5.0]], 1), pulp, 36, BodyLook(n: 8))
    for i in stride(from: -3.0, through: 3, by: 1) { g.ink([[i * 3, 4.0], [i * 11, -20 + abs(i) * 5]], pith, 2.4, 0.8) }
  }
}
let lemon: (Brush) -> Void = citrus("#f2b91f", "#f9cf45", "#fdf0bd")
let lime: (Brush) -> Void = citrus("#5d9a35", "#a9cf5c", "#ecf5c4")
let orange: (Brush) -> Void = citrus("#ee8420", "#f79f3a", "#fde3b5")
private func roundFruit(_ col: String, _ x: @escaping (Brush) -> Void) -> (Brush) -> Void {
  return { (g: Brush) -> Void in
    let p = g.blob(48, 45)
    g.drop(p, 8, 9)
    g.body(p, col, 48, BodyLook(n: 16, v: 9))
    g.shade(p, col, -9, -10, 0.4)
    g.wax([[-28.0, -12.0], [-18.0, -28.0], [-2.0, -34.0]], tint2(col, 55), 8, WaxLook(a: 0.7))
    x(g)
  }
}
/// A curled prawn.
private func prawn(_ g: Brush) {
  for i in stride(from: 0.0, to: 6, by: 1) {
    let a = 0.5 + i * 0.62
    g.ink([[cos(a) * 20, sin(a) * 20], [cos(a) * 6, sin(a) * 7]], "#d95a34", 3)
  }
  let n = 7.0
  for i in stride(from: 0.0, to: n, by: 1) {
    let a = 0.1 + i / n * 4.4
    let b = a + 4.4 / n + 0.1
    let w = 25 - i * 2
    let R = 34.0
    let p = g.shape([[cos(a) * (R - w / 2), sin(a) * (R - w / 2)], [cos(a) * (R + w / 2), sin(a) * (R + w / 2)], [cos((a + b) / 2) * (R + w / 2 + 3), sin((a + b) / 2) * (R + w / 2 + 3)], [cos(b) * (R + w / 2), sin(b) * (R + w / 2)], [cos(b) * (R - w / 2), sin(b) * (R - w / 2)]], 1)
    g.body(p, i % 2 != 0 ? "#f0794c" : "#f7946a", 18, BodyLook(dir: a, n: 5, x: cos(a) * R, y: sin(a) * R))
    g.wax([[cos(b) * (R - w / 2), sin(b) * (R - w / 2)], [cos(b) * (R + w / 2), sin(b) * (R + w / 2)]], "#dc4f2c", 5, WaxLook(m: 2))
  }
  for t in [-0.25, 0.1, 0.45] {
    g.at(cos(4.6) * 34, sin(4.6) * 34, 1, 4.6 + Double.pi / 2 + t, { () -> Void in g.body(g.shape([[0.0, -4.0], [20.0, -9.0], [32.0, 0.0], [20.0, 6.0], [0.0, 5.0]], 1), "#e55f38", 16, BodyLook(n: 3)) })
  }
}
/// A whole one, head and whiskers and all.
func bigPrawn(_ g: Brush) {
  let spine: [[Double]] = [[58.0, -92.0], [52.0, -46.0], [44.0, 0.0], [22.0, 38.0], [-18.0, 52.0], [-56.0, 38.0], [-76.0, 4.0]]
  for i in stride(from: 0.0, to: 6, by: 1) {
    g.ink([[54 - i * 3, -118.0], [44 - i * 15, -164 + i * 9], [30 - i * 23, -186 + i * 24]], "#e4512c", 2.8)
  }
  for i in stride(from: 0.0, to: 9, by: 1) {
    let y = -70 + i * 12
    g.ink([[34 - i, y], [10 - i * 2, y + 4], [2 - i * 2, y + 16]], "#d9502d", 3.6)
  }
  g.wax(spine, "#e95f35", 46, WaxLook(dry: 0.05, m: 13))
  g.wax(spine.mapI { (p0: [Double], i: Double) -> [Double] in
    let x = p0[0]
    let y = p0[1]
    return [x + 9 - i * 2, y - 2 + i]
  }, "#f58a5c", 15, WaxLook(m: 5))
  for i in stride(from: 1.0, to: 6, by: 1) {
    let got2 = spine[i]
    let x = got2[0]
    let y = got2[1]
    let got3 = spine.get(i + 1) ?? spine[i]
    let u = got3[0]
    let v = got3[1]
    let d = atan2(v - spine[i - 1][1], u - spine[i - 1][0]) + Double.pi / 2
    g.ink([[x - cos(d) * 23, y - sin(d) * 23], [x + 5, y + 2], [x + cos(d) * 23, y + sin(d) * 23]], "#c23f22", 4)
  }
  g.body(g.shape([[36.0, -58.0], [38.0, -96.0], [56.0, -132.0], [74.0, -100.0], [76.0, -58.0], [56.0, -48.0]]), "#ea6238", 34, BodyLook(dir: 1.5, n: 8))
  g.fill(g.blob(6.5, 6.5, 0, 66, -100), "#241a1c")
  g.fill(g.blob(2, 2, 0, 64, -102), "#fff")
  for t in [-0.6, -0.15, 0.3] {
    g.at(-78, 0, 1, -1.75 + t, { () -> Void in g.body(g.shape([[0.0, -7.0], [30.0, -14.0], [46.0, -2.0], [32.0, 9.0], [0.0, 8.0]]), "#ee6d43", 22, BodyLook(n: 4)) })
  }
}
func mussel(_ g: Brush) {
  let p = g.shape([[0.0, -76.0], [24.0, -44.0], [34.0, 0.0], [24.0, 38.0], [0.0, 54.0], [-24.0, 38.0], [-34.0, 0.0], [-22.0, -44.0]])
  g.drop(p, 6, 7)
  g.body(p, "#232936", 48, BodyLook(dir: 1.5, n: 16, v: 10))
  g.wax([[-23.0, -28.0], [-28.0, 6.0], [-18.0, 36.0]], "#7f93b8", 7, WaxLook(a: 0.75))
  g.body(g.shape([[0.0, -52.0], [15.0, -24.0], [20.0, 6.0], [12.0, 32.0], [-4.0, 38.0], [-17.0, 24.0], [-18.0, -8.0], [-10.0, -34.0]]), "#e9dccb", 28, BodyLook(n: 5))
  g.body(g.shape([[2.0, -36.0], [13.0, -10.0], [13.0, 14.0], [2.0, 28.0], [-10.0, 16.0], [-12.0, -8.0]]), "#ee8b3c", 24, BodyLook(dir: 1.4, n: 9, v: 10))
  g.ink([[2.0, -26.0], [6.0, 0.0], [0.0, 20.0]], "#b85a20", 3)
}
private func squid(_ g: Brush) {
  g.wax((g.ring(36, 33, 0.05) + [[36.0, 2.0], [33.0, 10.0]]), "#f3ddb0", 18, WaxLook(dry: 0.15))
  g.edge(g.ring(46, 42, 0.04), "#dba554", 4, 0.8)
  g.edge(g.ring(26, 23, 0.05), "#dba554", 4, 0.8)
}
private func tomato(_ g: Brush) {
  g.body(g.blob(48, 47), "#cf3322", 48, BodyLook(n: 10))
  g.fill(g.blob(41, 40), "#ea6a4d")
  for i in stride(from: 0.0, to: 5, by: 1) {
    let a = i / 5 * TAU + 0.3
    g.at(cos(a) * 24, sin(a) * 24, 1, a, { () -> Void in
      g.body(g.blob(12, 9.5, 0.08), "#c83a26", 10, BodyLook(n: 3))
      g.dabs([[-3.0, -3.0], [4.0, 1.0], [-2.0, 4.0]], ["#f7d98a"], 6, 3.4)
    })
  }
}
private func calyx(_ g: Brush, _ k: Double = 1) {
  for i in stride(from: 0.0, to: 5, by: 1) {
    g.at(2, -4, k, i / 5 * TAU + 0.4, { () -> Void in g.body(g.shape([[0.0, -4.0], [14.0, -6.0], [30.0, 0.0], [14.0, 5.0], [0.0, 4.0]]), "#3e7b36", 14, BodyLook(n: 3)) })
  }
  g.ink([[2.0, -4.0], [6.0, -16 * k]], "#5a8a3c", 6 * k)
}
private func onionRing(_ g: Brush) {
  let red = g.r() < 0.6
  let a: String = red ? "#a5416f" : "#e8dcae"
  for r in [46.0, 33.0, 20.0] {
    if g.r() < 0.9 {
      g.edge(g.ring(r, r * 0.92, 0.05), a, 7, 0.95)
      g.edge(g.ring(r - 5, (r - 5) * 0.92, 0.05), red ? "#f1d3e0" : "#fffbe6", 5, 0.95)
    }
  }
}
private func onion(_ g: Brush) {
  let p = g.shape([[0.0, -62.0], [12.0, -44.0], [44.0, -22.0], [50.0, 12.0], [26.0, 42.0], [0.0, 48.0], [-26.0, 42.0], [-50.0, 12.0], [-44.0, -22.0], [-12.0, -44.0]])
  g.drop(p, 8, 9)
  g.body(p, "#9c3f63", 46, BodyLook(dir: 1.5, n: 16, v: 9))
  for x in [-32.0, -14.0, 6.0, 26.0] { g.ink([[x * 0.2, -46.0], [x * 1.05, -6.0], [x * 0.5, 40.0]], "#6d2443", 2.8, 0.7) }
  g.wax([[-26.0, -8.0], [-28.0, 10.0], [-20.0, 26.0]], "#e3a3bd", 7, WaxLook(a: 0.7))
  g.dabs([[-6.0, 50.0], [2.0, 52.0], [9.0, 49.0]], ["#cbb489"], 14, 3, DabLook(dir: 1.5))
}
private func garlic(_ g: Brush) {
  let p = g.shape([[2.0, -64.0], [9.0, -38.0], [40.0, -16.0], [46.0, 16.0], [24.0, 40.0], [0.0, 44.0], [-24.0, 40.0], [-46.0, 16.0], [-40.0, -16.0], [-7.0, -38.0]])
  g.drop(p, 8, 9)
  g.body(p, "#f3ead8", 44, BodyLook(dir: 1.5, n: 12, v: 5))
  for x in [-26.0, -9.0, 9.0, 26.0] { g.ink([[x * 0.2, -36.0], [x * 1.05, 0.0], [x * 0.5, 38.0]], "#b9939f", 2.8, 0.7) }
}
private func clove(_ g: Brush) {
  let p = g.shape([[0.0, -34.0], [15.0, -10.0], [14.0, 16.0], [0.0, 26.0], [-15.0, 14.0], [-12.0, -12.0]])
  g.body(p, "#f5ecd2", 24, BodyLook(n: 5, v: 5))
  g.ink([[-6.0, -14.0], [-9.0, 6.0]], "#cdb68b", 3)
}
private func chilli(_ col: String) -> (Brush) -> Void {
  return { (g: Brush) -> Void in
    let p = g.shape([[-64.0, -8.0], [-34.0, -17.0], [8.0, -9.0], [46.0, 13.0], [74.0, 42.0], [38.0, 27.0], [0.0, 11.0], [-40.0, 9.0]], 1)
    g.drop(p, 7, 9)
    g.body(p, col, 50, BodyLook(dir: 0.4, n: 14, v: 8))
    g.wax([[-46.0, -8.0], [-10.0, -5.0], [26.0, 8.0]], tint2(col, 50), 5, WaxLook(a: 0.8))
    g.body(g.shape([[-60.0, -12.0], [-72.0, -13.0], [-76.0, 0.0], [-62.0, 6.0], [-54.0, -2.0]]), "#4a7d35", 10, BodyLook(n: 3))
    g.ink([[-72.0, -4.0], [-86.0, -10.0], [-94.0, -22.0]], "#5b8c3c", 6)
  }
}
private func ringlet(_ col: String) -> (Brush) -> Void {
  return { (g: Brush) -> Void in
    g.edge(g.ring(24, 21, 0.06), col, 9)
    g.dabs([[-6.0, -4.0], [6.0, 3.0]], ["#f7e6b0"], 6, 4)
  }
}
private func mushroom(_ g: Brush) {
  let p = g.shape([[-46.0, 0.0], [-38.0, -30.0], [0.0, -44.0], [38.0, -30.0], [46.0, 0.0], [30.0, 6.0], [15.0, 4.0], [16.0, 34.0], [0.0, 42.0], [-16.0, 34.0], [-15.0, 4.0], [-30.0, 6.0]])
  g.drop(p, 5, 6, 0.18)
  g.body(p, "#efdfc6", 44, BodyLook(n: 12, v: 6))
  g.ink([[-46.0, 0.0], [-36.0, -30.0], [0.0, -44.0], [36.0, -30.0], [46.0, 0.0]], "#8f6545", 5)
  g.wax([[-28.0, -2.0], [-14.0, -14.0], [0.0, -17.0], [14.0, -14.0], [28.0, -2.0]], "#a9805c", 8, WaxLook(dry: 0.5))
}
private func carrot(_ g: Brush) {
  let p = g.blob(38, 36)
  g.body(p, "#ee8128", 36, BodyLook(n: 9))
  g.edge(g.ring(36, 34), "#cf6418", 4, 0.7)
  g.fill(g.blob(15, 14, 0.12), "#f8a94c")
  for i in stride(from: 0.0, to: 8, by: 1) {
    let a = i / 8 * TAU
    g.ink([[cos(a) * 17, sin(a) * 16], [cos(a) * 28, sin(a) * 27]], "#d96f1d", 2.4, 0.6)
  }
}
private func carrotRaw(_ g: Brush) {
  for t in [-0.5, -0.15, 0.2, 0.55] {
    g.at(-70, 0, 0.9, Double.pi + t, { () -> Void in
      g.ink([[0.0, 0.0], [30.0, 4.0], [62.0, 0.0]], "#4c8a3b", 6)
      g.dabs([[30.0, -8.0], [42.0, 10.0], [52.0, -8.0], [62.0, 6.0]], GREEN, 22, 8)
    })
  }
  let p = g.shape([[-76.0, -4.0], [-66.0, -24.0], [-20.0, -20.0], [40.0, -10.0], [92.0, 3.0], [40.0, 11.0], [-20.0, 22.0], [-66.0, 24.0]])
  g.drop(p, 7, 10)
  g.body(p, "#ec7a25", 60, BodyLook(dir: 0.05, n: 16))
  for x in [-46.0, -20.0, 8.0, 34.0] { g.ink([[x, -13 + x * 0.05], [x + 3, 0.0]], "#bd5614", 3.4, 0.8) }
}
private func potato(_ g: Brush) {
  let p = g.slab([[-34.0, -22.0], [8.0, -36.0], [36.0, -14.0], [32.0, 22.0], [-6.0, 34.0], [-36.0, 14.0]], 5)
  g.drop(p, 4, 5, 0.2)
  g.body(p, "#f1c65b", 36, BodyLook(n: 10, v: 8))
  g.shade(p, "#f1c65b", -8, -9, 0.4)
}
private func potatoRaw(_ g: Brush) {
  let p = g.blob(62, 46, 0.06)
  g.drop(p, 8, 10)
  g.body(p, "#c79a5f", 56, BodyLook(n: 18))
  g.dabs(g.strew(9, 40, 16), ["#8d6236"], 9, 4)
}
private func sliceOf(_ skin: String, _ flesh: String, _ seed: String, _ k: Double = 1) -> (Brush) -> Void {
  return { (g: Brush) -> Void in
    g.body(g.blob(42 * k, 40 * k), skin, 40, BodyLook(n: 7))
    g.body(g.blob(36 * k, 34 * k), flesh, 34, BodyLook(n: 7, v: 4))
    g.dabs(g.strew(10, 24 * k, 9), [seed], 8, 3.6)
  }
}
private func okra(_ g: Brush) {
  let p = g.shape([[-70.0, 0.0], [-52.0, -17.0], [-8.0, -17.0], [40.0, -9.0], [82.0, 0.0], [40.0, 10.0], [-8.0, 18.0], [-52.0, 17.0]])
  g.drop(p, 6, 8)
  g.body(p, "#5f8f35", 54, BodyLook(dir: 0, n: 14, v: 9))
  g.wax([[-52.0, -5.0], [0.0, -6.0], [68.0, 0.0]], "#a9c766", 6)
  g.wax([[-52.0, 8.0], [0.0, 8.0], [56.0, 4.0]], "#3c6426", 5)
  g.body(g.shape([[-70.0, -11.0], [-54.0, -16.0], [-50.0, 0.0], [-54.0, 16.0], [-70.0, 11.0]]), "#7ea545", 14, BodyLook(n: 3))
  g.ink([[-68.0, 0.0], [-86.0, -3.0]], "#7a9c4a", 8)
}
private func okraCut(_ g: Brush) {
  let p = g.shape([[0.0, -34.0], [28.0, -18.0], [28.0, 17.0], [0.0, 33.0], [-28.0, 17.0], [-28.0, -18.0]])
  g.body(p, "#5f9438", 30, BodyLook(n: 6))
  g.fill(g.blob(21, 20), "#d5e0a0")
  for i in stride(from: 0.0, to: 5, by: 1) { g.fill(g.blob(4.6, 4.6, 0.05, cos(i * 1.257) * 12, sin(i * 1.257) * 12), "#f8f3d8") }
}
private func pea(_ g: Brush) {
  let p = g.blob(15, 14.5)
  g.body(p, "#6fae3c", 14, BodyLook(n: 4))
  g.dabs([[-5.0, -5.0]], ["#cfe79a"], 7, 4)
}
private func chickpea(_ col: String) -> (Brush) -> Void {
  return { (g: Brush) -> Void in
    let p = g.blob(18, 16, 0.07)
    g.body(p, col, 16, BodyLook(n: 5))
    g.shade(p, col, -4, -4, 0.4)
    g.ink([[-4.0, -12.0], [0.0, -4.0], [4.0, 2.0]], tint2(col, -28), 2.4, 0.6)
  }
}
private func corn(_ g: Brush) {
  let p = g.shape([[0.0, -13.0], [12.0, -7.0], [11.0, 9.0], [0.0, 13.0], [-11.0, 9.0], [-12.0, -7.0]])
  g.body(p, "#f7c62f", 12, BodyLook(n: 4))
  g.dabs([[-3.0, -4.0]], ["#fff0a8"], 6, 3)
}
private func cob(_ g: Brush) {
  let p = g.shape([[-84.0, 0.0], [-66.0, -28.0], [0.0, -32.0], [60.0, -24.0], [88.0, 0.0], [60.0, 24.0], [0.0, 32.0], [-66.0, 28.0]])
  g.drop(p, 7, 10)
  g.fill(p, "#e2a51c")
  g.within(p, { () -> Void in
    for y in stride(from: -26.0, through: 26, by: 13) {
      for x in stride(from: -80.0, to: 90, by: 14) { g.at(x + (y % 2 != 0 ? 6.0 : 0.0), y, 0.62, 0, { () -> Void in corn(g) }) }
    }
  })
}
private func broccoli(_ g: Brush) {
  g.body(g.shape([[-11.0, 8.0], [11.0, 8.0], [15.0, 44.0], [-15.0, 44.0]]), "#a7c46c", 20, BodyLook(dir: 1.5, n: 5))
  for q4 in [[-26.0, -2.0, 20.0], [25.0, -3.0, 20.0], [-12.0, -22.0, 21.0], [14.0, -24.0, 20.0], [0.0, -4.0, 22.0]] {
    let x = q4[0]
    let y = q4[1]
    let r = q4[2]
    let p = g.blob(r, r, 0.12, x, y)
    g.body(p, "#3d7f3a", r, BodyLook(n: 7, x: x, y: y))
    g.dabs(g.strew(8, r - 5, 5).map { (q: [Double]) -> [Double] in return [q[0] + x, q[1] + y] }, ["#2a6231", "#6aa552"], 6, 5)
  }
}
private func avocado(_ g: Brush) {
  let p = g.shape([[0.0, -66.0], [22.0, -42.0], [40.0, 4.0], [30.0, 42.0], [0.0, 54.0], [-30.0, 42.0], [-40.0, 4.0], [-22.0, -42.0]])
  g.drop(p, 7, 8)
  g.body(p, "#3f5a2c", 46, BodyLook(n: 8))
  g.body(g.shape([[0.0, -58.0], [18.0, -38.0], [33.0, 4.0], [25.0, 36.0], [0.0, 46.0], [-25.0, 36.0], [-33.0, 4.0], [-18.0, -38.0]]), "#c3d264", 38, BodyLook(n: 8))
  g.body(g.shape([[0.0, -48.0], [12.0, -30.0], [25.0, 6.0], [18.0, 30.0], [0.0, 37.0], [-18.0, 30.0], [-25.0, 6.0], [-12.0, -30.0]]), "#eeedaa", 30, BodyLook(n: 6))
  let s = g.blob(19, 20, 0.04, 0, 12)
  g.body(s, "#8a5430", 18, BodyLook(n: 8, x: 0, y: 12))
  g.dabs([[-6.0, 4.0]], ["#d9a878"], 12, 5)
}
private func paneer(_ g: Brush) {
  let p = g.slab([[-30.0, -26.0], [26.0, -30.0], [31.0, 25.0], [-26.0, 29.0]], 3)
  g.drop(p, 6, 7, 0.24)
  g.body(p, "#f8eed6", 30, BodyLook(n: 6, v: 4))
  g.wax([[-20.0, -14.0], [16.0, -17.0]], "#d79a4c", 8, WaxLook(dry: 0.6, a: 0.8))
  g.wax([[-16.0, 6.0], [18.0, 3.0]], "#d79a4c", 8, WaxLook(dry: 0.6, a: 0.7))
}
private func cheese(_ g: Brush) { g.dabs(g.strew(5, 26, 13), ["#fbedc4", "#f6dd98"], 28, 9) }
private func cheeseRaw(_ g: Brush) {
  let p = g.slab([[-62.0, 26.0], [48.0, -44.0], [64.0, 22.0], [44.0, 38.0], [-52.0, 42.0]], 2)
  g.drop(p, 8, 10)
  g.body(p, "#f4c74e", 54, BodyLook(n: 10))
  for q5 in [[20.0, 0.0, 11.0], [-14.0, 20.0, 8.0], [42.0, -14.0, 7.0]] {
    let x = q5[0]
    let y = q5[1]
    let r = q5[2]
    g.fill(g.blob(r, r * 0.85, 0.06, x, y), "#d99f2b")
  }
}
private func chicken(_ g: Brush) {
  let p = g.shape([[-40.0, -8.0], [-20.0, -32.0], [18.0, -30.0], [42.0, -6.0], [34.0, 24.0], [0.0, 34.0], [-32.0, 24.0]], 5)
  g.drop(p, 5, 6, 0.24)
  g.body(p, "#c9803f", 40, BodyLook(n: 14, v: 11))
  g.wax([[-20.0, -16.0], [6.0, -20.0], [24.0, -8.0]], "#efbd78", 9, WaxLook(dry: 0.5))
  g.wax([[-22.0, 12.0], [2.0, 18.0], [22.0, 10.0]], "#8c4c20", 8, WaxLook(dry: 0.6))
}
private func drumstick(_ g: Brush) {
  g.wax([[28.0, 26.0], [66.0, 58.0]], "#f5ead6", 15, WaxLook(dry: 0.05))
  g.fill(g.blob(11, 10, 0.1, 70, 54), "#f5ead6")
  g.fill(g.blob(11, 10, 0.1, 62, 64), "#f5ead6")
  let p = g.shape([[-54.0, -30.0], [-22.0, -52.0], [18.0, -36.0], [38.0, 0.0], [40.0, 32.0], [10.0, 36.0], [-28.0, 26.0], [-54.0, 4.0]])
  g.drop(p, 6, 8)
  g.body(p, "#b9652b", 50, BodyLook(n: 18, v: 11))
  g.wax([[-34.0, -26.0], [-8.0, -36.0], [14.0, -20.0]], "#eeb16a", 11, WaxLook(dry: 0.5))
  g.wax([[-26.0, 12.0], [4.0, 20.0], [26.0, 20.0]], "#7c3b17", 9, WaxLook(dry: 0.55))
}
private func fishBit(_ g: Brush) {
  let p = g.shape([[-52.0, 0.0], [-34.0, -28.0], [16.0, -31.0], [52.0, -8.0], [44.0, 20.0], [0.0, 30.0], [-36.0, 24.0]])
  g.drop(p, 6, 7, 0.24)
  g.body(p, "#f0a07a", 46, BodyLook(dir: 1.2, n: 10))
  for i in stride(from: 0.0, to: 5, by: 1) {
    g.wax([[-34 + i * 18, -23.0], [-24 + i * 17, 0.0], [-36 + i * 18, 22.0]], "#fbd9c4", 5, WaxLook(dry: 0.3))
  }
}
/// A whole fish on its side.
func fish(_ g: Brush) {
  g.body(g.shape([[92.0, 0.0], [136.0, -40.0], [150.0, -34.0], [132.0, 0.0], [150.0, 36.0], [136.0, 40.0]]), "#6d8ea1", 30, BodyLook(n: 7, x: 120))
  g.body(g.shape([[-20.0, -40.0], [14.0, -66.0], [56.0, -40.0]]), "#6d8ea1", 28, BodyLook(n: 5, y: -48))
  g.body(g.shape([[-4.0, 38.0], [22.0, 60.0], [46.0, 34.0]]), "#6d8ea1", 24, BodyLook(n: 5, y: 48))
  let p = g.shape([[-142.0, 4.0], [-104.0, -32.0], [-40.0, -48.0], [36.0, -38.0], [102.0, -8.0], [102.0, 9.0], [36.0, 38.0], [-40.0, 46.0], [-104.0, 32.0]])
  g.drop(p, 8, 12)
  g.body(p, "#9db7c1", 100, BodyLook(dir: 0.05, n: 24, v: 10))
  g.within(p, { () -> Void in
    g.wax([[-120.0, -18.0], [-20.0, -34.0], [90.0, -8.0]], "#48677a", 26, WaxLook(dry: 0.4))
    g.wax([[-120.0, 26.0], [-20.0, 38.0], [90.0, 10.0]], "#eef2ec", 20, WaxLook(dry: 0.35))
    for x in stride(from: -50.0, to: 80, by: 22) { g.ink(g.arc(13, -1.3, 1.3, x, 0), "#5f7f90", 3, 0.7) }
  })
  g.ink([[-82.0, -36.0], [-68.0, 0.0], [-84.0, 34.0]], "#4c6878", 5)
  g.fill(g.blob(11, 11, 0.04, -110, -6), "#f7f3e2")
  g.fill(g.blob(6, 6, 0.04, -110, -6), "#1d2228")
}
func halfEgg(_ g: Brush) {
  let p = g.blob(36, 46, 0.02)
  g.drop(p, 5, 6, 0.22)
  g.body(p, "#fdf8ea", 40, BodyLook(n: 6, v: 3))
  g.body(g.blob(21, 22, 0.03, 0, 5), "#f5a623", 20, BodyLook(n: 8, y: 5))
  g.dabs([[-7.0, -2.0]], ["#fbd27a"], 12, 6)
}
func friedEgg(_ g: Brush) {
  let p = g.blob(74, 66, 0.11)
  g.drop(p, 6, 7, 0.2)
  g.body(p, "#fdf9ee", 70, BodyLook(n: 10, v: 3))
  g.edge(g.ring(71, 63, 0.09), "#d99a4c", 5, 0.55)
  let y = g.blob(27, 26, 0.03, 4, -2)
  g.body(y, "#f7a51f", 26, BodyLook(n: 8, x: 4, y: -2))
  g.shade(y, "#f7a51f", -5, -6, 0.4)
  g.wax([[-8.0, -10.0], [0.0, -17.0], [10.0, -17.0]], "#fde3a2", 7)
}
private func banana(_ g: Brush) {
  let p = g.blob(34, 32)
  g.body(p, "#fbeab0", 32, BodyLook(n: 6, v: 4))
  g.edge(g.ring(33, 31), "#e0b64c", 4, 0.7)
  g.edge(g.ring(19, 18, 0.05), "#ecd07c", 3, 0.7)
  for i in stride(from: 0.0, to: 3, by: 1) {
    let a = i / 3 * TAU
    g.ink([[0.0, 0.0], [cos(a) * 10, sin(a) * 10]], "#c9a04e", 3, 0.8)
  }
  g.dabs(g.ring(12, 11, 0.1).filterI { (_: [Double], i: Double) -> Bool in return i % 2 == 0 }, ["#9a7038"], 3, 2.6)
}
private func bananaRaw(_ g: Brush) {
  for q6 in [[-0.25, -14.0], [0.12, 14.0]] {
    let t = q6[0]
    let y = q6[1]
    g.at(0, y, 1, t, { () -> Void in
      let p = g.shape([[-88.0, -26.0], [-62.0, 4.0], [0.0, 24.0], [58.0, 8.0], [90.0, -26.0], [82.0, -34.0], [46.0, -14.0], [0.0, -4.0], [-50.0, -18.0], [-80.0, -36.0]])
      g.drop(p, 6, 9)
      g.body(p, "#f5cd3b", 70, BodyLook(dir: 0.1, n: 14))
      g.ink([[-76.0, -20.0], [-40.0, 4.0], [10.0, 10.0], [70.0, -14.0]], "#c99417", 4, 0.7)
      g.fill(g.blob(8, 7, 0.1, 86, -31), "#5a4020")
      g.fill(g.blob(8, 7, 0.1, -85, -33), "#6b4d22")
    })
  }
}
private func strawberry(_ g: Brush) {
  let p = g.shape([[0.0, 46.0], [-26.0, 20.0], [-38.0, -12.0], [-22.0, -32.0], [0.0, -28.0], [22.0, -32.0], [38.0, -12.0], [26.0, 20.0]])
  g.drop(p, 5, 6, 0.22)
  g.body(p, "#d93440", 36, BodyLook(n: 12))
  g.dabs(g.strew(13, 28, 10), ["#fbdc93"], 6, 3.2, DabLook(dir: 1.5))
  for i in stride(from: 0.0, to: 5, by: 1) {
    g.at(0, -28, 1, -2.7 + i * 0.55, { () -> Void in g.body(g.shape([[0.0, -4.0], [13.0, -7.0], [24.0, 0.0], [13.0, 6.0], [0.0, 4.0]]), "#4a8f3c", 12, BodyLook(n: 2)) })
  }
}
private func blueberry(_ g: Brush) {
  let p = g.blob(18, 17.5)
  g.body(p, "#3d4c86", 17, BodyLook(n: 7, v: 9))
  g.dabs([[-6.0, -6.0]], ["#a9b8e2"], 9, 4.5)
  g.edge(g.ring(5, 5, 0.12, 3, 3), "#1f294f", 3)
}
private func mango(_ g: Brush) {
  let p = g.slab([[-22.0, -20.0], [20.0, -24.0], [24.0, 18.0], [-18.0, 22.0]], 3)
  g.drop(p, 4, 5, 0.2)
  g.body(p, "#f8a92a", 24, BodyLook(n: 6, v: 8))
}
private func mangoRaw(_ g: Brush) {
  let p = g.shape([[-50.0, 12.0], [-34.0, -34.0], [14.0, -46.0], [54.0, -20.0], [56.0, 14.0], [24.0, 40.0], [-22.0, 42.0]])
  g.drop(p, 8, 10)
  g.body(p, "#f3a02c", 52, BodyLook(n: 14))
  g.wax([[-26.0, -24.0], [12.0, -36.0], [42.0, -16.0]], "#d9542f", 24, WaxLook(dry: 0.4, a: 0.7))
  g.wax([[-30.0, 20.0], [0.0, 28.0]], "#a9b83c", 16, WaxLook(dry: 0.5, a: 0.6))
}
private func appleBit(_ g: Brush) {
  let p = g.shape([[-44.0, -8.0], [-20.0, -26.0], [18.0, -26.0], [44.0, -8.0], [26.0, 10.0], [0.0, 15.0], [-26.0, 10.0]])
  g.drop(p, 4, 5, 0.2)
  g.body(p, "#fbf1c9", 38, BodyLook(n: 6, v: 4))
  g.wax([[-44.0, -8.0], [-20.0, -26.0], [18.0, -26.0], [44.0, -8.0]], "#c8342f", 8, WaxLook(dry: 0.1))
}
private func nut(_ g: Brush) {
  let p = g.shape([[-28.0, 6.0], [-18.0, -16.0], [8.0, -18.0], [28.0, -2.0], [22.0, 13.0], [6.0, 5.0], [-8.0, 8.0], [-20.0, 18.0]])
  g.drop(p, 3, 4, 0.2)
  g.body(p, "#e8c48a", 24, BodyLook(n: 6))
  g.ink([[-20.0, 6.0], [-8.0, -6.0], [10.0, -8.0]], "#b88746", 3, 0.7)
}
private func almond(_ g: Brush) {
  let p = g.shape([[-28.0, 0.0], [-8.0, -14.0], [14.0, -11.0], [28.0, 0.0], [14.0, 12.0], [-8.0, 14.0]])
  g.drop(p, 3, 4, 0.2)
  g.body(p, "#a8683a", 24, BodyLook(dir: 0, n: 6))
  for y in [-5.0, 0.0, 5.0] { g.ink([[-18.0, y], [0.0, y * 1.3], [18.0, y]], "#7a4420", 2, 0.6) }
}
private func coconutBit(_ g: Brush) { g.dabs(g.strew(6, 26, 9), ["#fffaf0", "#f3ead9"], 26, 5.5) }
private func coconut(_ g: Brush) {
  let p = g.blob(70, 68, 0.03)
  g.drop(p, 9, 11)
  g.body(p, "#6b4528", 66, BodyLook(n: 16))
  g.dabs(g.ring(66, 64, 0.06), ["#8d6340", "#4a2d18"], 20, 4)
  g.body(g.blob(57, 55, 0.02), "#fdfaf1", 54, BodyLook(n: 6, v: 3))
  let q = g.blob(42, 40, 0.03)
  g.body(q, "#ece6d8", 40, BodyLook(n: 5, v: 4))
  g.shade(q, "#cfc6b4", 8, 9, 0.5)
}
private func chocolate(_ g: Brush) {
  let p = g.slab([[-26.0, -20.0], [18.0, -27.0], [30.0, 14.0], [-14.0, 25.0]], 4)
  g.drop(p, 4, 5, 0.24)
  g.body(p, "#5b3322", 28, BodyLook(n: 6, v: 7))
  g.wax([[-18.0, -13.0], [12.0, -18.0]], "#a06c50", 5, WaxLook(a: 0.8))
}
private func chocolateRaw(_ g: Brush) {
  let p = g.slab([[-70.0, -44.0], [66.0, -48.0], [70.0, 42.0], [-66.0, 46.0]], 3)
  g.drop(p, 8, 10)
  g.body(p, "#54301f", 66, BodyLook(n: 10))
  for x in stride(from: -2.0, to: 2, by: 1) {
    for y in stride(from: -1.0, to: 1, by: 1) {
      let q = g.slab([[x * 33 + 4, y * 43 + 4], [x * 33 + 29, y * 43 + 3], [x * 33 + 30, y * 43 + 38], [x * 33 + 4, y * 43 + 39]], 1)
      g.body(q, "#6f4330", 18, BodyLook(n: 3, x: x * 33 + 16, y: y * 43 + 20))
      g.ink([[x * 33 + 6, y * 43 + 6], [x * 33 + 27, y * 43 + 5]], "#a87a60", 3, 0.7)
    }
  }
}
private func butter(_ g: Brush) {
  let p = g.slab([[-28.0, -22.0], [22.0, -27.0], [29.0, 20.0], [-22.0, 26.0]], 3)
  g.drop(p, 5, 6, 0.2)
  g.body(p, "#fbe07a", 28, BodyLook(n: 6, v: 5))
  g.wax([[-18.0, -13.0], [14.0, -16.0]], "#fff6c8", 7)
}
private func slice(_ g: Brush) {
  let p = g.shape([[-46.0, -20.0], [-54.0, -44.0], [-24.0, -58.0], [24.0, -58.0], [54.0, -44.0], [46.0, -20.0], [47.0, 46.0], [-47.0, 46.0]])
  g.drop(p, 7, 9)
  g.body(p, "#b8773a", 54, BodyLook(n: 10))
  g.body(g.shape([[-38.0, -18.0], [-44.0, -40.0], [-20.0, -49.0], [20.0, -49.0], [44.0, -40.0], [38.0, -18.0], [38.0, 38.0], [-38.0, 38.0]]), "#f3d7a2", 46, BodyLook(n: 10, v: 5))
  g.dabs(g.strew(16, 34, 9), ["#dcb274", "#fff0cb"], 8, 4)
}
private func ginger(_ g: Brush) {
  let p = g.shape([[-70.0, 6.0], [-54.0, -22.0], [-24.0, -14.0], [-16.0, -42.0], [10.0, -44.0], [14.0, -14.0], [44.0, -22.0], [68.0, -4.0], [54.0, 20.0], [16.0, 18.0], [2.0, 42.0], [-22.0, 36.0], [-26.0, 16.0], [-52.0, 24.0]])
  g.drop(p, 7, 9)
  g.body(p, "#d9ad6a", 60, BodyLook(n: 14))
  for q7 in [[-48.0, 0.0], [-8.0, -28.0], [46.0, 0.0], [-10.0, 26.0]] {
    let x = q7[0]
    let y = q7[1]
    g.ink(g.arc(12, -1, 1.2, x, y), "#a4763a", 3, 0.7)
  }
}
private func pepperBit(_ g: Brush) {
  let c = g.pick(["#d2392b", "#f0b429", "#4f9a3f"])
  g.wax(g.arc(34, 0.3, 2.7, 0, -14), c, 13, WaxLook(dry: 0.08))
  g.ink(g.arc(39, 0.5, 2.5, 0, -14), tint2(c, 40), 3, 0.7)
}
private func pepperRaw(_ g: Brush) {
  let c = g.pick(["#cf3628", "#efae22", "#4c9440"])
  let p = g.shape([[-14.0, -46.0], [-44.0, -38.0], [-50.0, 0.0], [-36.0, 42.0], [-10.0, 50.0], [0.0, 42.0], [12.0, 50.0], [38.0, 42.0], [50.0, 0.0], [44.0, -38.0], [14.0, -46.0], [0.0, -36.0]])
  g.drop(p, 8, 10)
  g.body(p, c, 48, BodyLook(dir: 1.5, n: 16))
  g.ink([[-6.0, -32.0], [-14.0, 4.0], [-6.0, 40.0]], tint2(c, -30), 4, 0.6)
  g.wax([[-32.0, -24.0], [-36.0, 6.0], [-28.0, 26.0]], tint2(c, 55), 8, WaxLook(a: 0.75))
  g.wax([[0.0, -38.0], [4.0, -62.0]], "#4c7e35", 12)
}
private func honeyRaw(_ g: Brush) {
  bowlOf(g, "#f4ead6", "#e39a1d", "#b9552c")
  g.wax([[-26.0, -16.0], [-8.0, -26.0], [12.0, -24.0]], "#fbd98a", 8)
}
/// A little dish of something.
func bowlOf(_ g: Brush, _ wall: String, _ fill: String, _ trim: String, _ inside: (() -> Void)? = nil) {
  let p = g.blob(74, 73, 0.018)
  g.drop(p, 9, 12)
  g.body(p, wall, 70, BodyLook(n: 10, v: 4))
  g.edge(g.ring(71, 70, 0.015), trim, 6)
  let q = g.blob(57, 56, 0.02)
  g.body(q, fill, 54, BodyLook(n: 14, v: 6))
  if inside != nil { g.within(q, inside!) }
  g.shade(q, tint2(fill, -40), 7, 8, 0.4)
  g.edge(g.ring(58, 57, 0.015), trim, 3.5, 0.7)
}
private func small(_ fill: String, _ inside: ((Brush) -> Void)? = nil) -> (Brush) -> Void {
  return { (g: Brush) -> Void in bowlOf(g, "#fbf5e8", fill, g.pick(["#2f5fa8", "#b8362c", "#2f7a5a", "#c9822b"]), inside == nil ? nil : ({ () -> Void in inside!(g) })) }
}
private func beet(_ g: Brush) {
  g.body(g.blob(36, 34), "#8e1f4b", 34, BodyLook(n: 8))
  for r in [26.0, 17.0, 8.0] { g.edge(g.ring(r, r * 0.94, 0.05), "#c24b7c", 3, 0.7) }
}
private func seeds(_ col: String) -> (Brush) -> Void {
  return { (g: Brush) -> Void in
    for q8 in g.strew(5, 26, 12) {
      let x = q8[0]
      let y = q8[1]
      g.fill(g.blob(6.5, 5.5, 0.1, x, y), tint(col, g.n(-6, 6)))
      g.dabs([[x - 2, y - 2]], ["#ffd9dd"], 3, 2)
    }
  }
}
private func olive(_ g: Brush) {
  let c = g.pick(["#7b8a2f", "#46263a", "#95992f"])
  let p = g.blob(22, 18)
  g.body(p, c, 20, BodyLook(n: 6))
  g.fill(g.blob(6, 5, 0.1, 10, 0), "#c23a2b")
  g.dabs([[-8.0, -6.0]], [tint2(c, 60)], 10, 4)
}
private func sausage(_ g: Brush) {
  let p = g.blob(34, 31)
  g.body(p, "#b54a35", 32, BodyLook(n: 8))
  g.edge(g.ring(33, 30), "#7e2a20", 5, 0.8)
  g.dabs(g.strew(7, 22, 9), ["#eab59b"], 7, 4)
}
/// Star anise and a stick of cinnamon.
func spice(_ g: Brush) {
  g.at(28, 4, 1, 0.5, { () -> Void in
    let p = g.slab([[-46.0, -9.0], [46.0, -11.0], [47.0, 9.0], [-46.0, 11.0]], 2)
    g.drop(p, 5, 6)
    g.body(p, "#9a5a2c", 40, BodyLook(dir: 0, n: 8))
    g.ink([[-42.0, 0.0], [0.0, -1.0], [42.0, 1.0]], "#5e3114", 4)
  })
  g.at(-34, -8, 0.8, 0, { () -> Void in
    for i in stride(from: 0.0, to: 8, by: 1) {
      g.at(0, 0, 1, i / 8 * TAU, { () -> Void in
        g.body(g.shape([[4.0, -5.0], [22.0, -10.0], [40.0, 0.0], [22.0, 9.0], [4.0, 5.0]]), "#6d3b1c", 18, BodyLook(n: 3, x: 20))
        g.fill(g.blob(5, 4, 0.1, 22, 0), "#d08a3e")
      })
    }
  })
}
final class Food {
  var bit: (Brush) -> Void
  var raw: ((Brush) -> Void)?
  var many: Double?
  var size: Double?
  var dust: Bool?
  init(bit: @escaping (Brush) -> Void, raw: ((Brush) -> Void)? = nil, many: Double? = nil, size: Double? = nil, dust: Bool? = nil) {
    self.bit = bit
    self.raw = raw
    self.many = many
    self.size = size
    self.dust = dust
  }
}
let FOOD: [String: Food] = [
  "prawn": Food(bit: prawn, raw: bigPrawn, many: 5, size: 1.25),
  "seafood": Food(bit: { (g: Brush) -> Void in (g.pick([mussel, squid, prawn]))(g) }, raw: mussel, many: 8, size: 1.15),
  "fish": Food(bit: fishBit, raw: fish, many: 5, size: 1.25),
  "chicken": Food(bit: chicken, raw: drumstick, many: 7, size: 1.15),
  "sausage": Food(bit: sausage, many: 6),
  "egg": Food(bit: halfEgg, raw: { (g: Brush) -> Void in
    let p = g.blob(38, 48, 0.02)
    g.drop(p, 8, 9)
    g.body(p, g.pick(["#e9c29a", "#f7ead6"]), 40, BodyLook(n: 9, v: 4))
    g.shade(p, "#c99a6c", -8, -9, 0.3)
  }, many: 3, size: 1.3),
  "paneer": Food(bit: paneer, many: 8, size: 1.1),
  "tomato": Food(bit: tomato, raw: roundFruit("#d23a26", { (g: Brush) -> Void in calyx(g) }), many: 5),
  "onion": Food(bit: onionRing, raw: onion, many: 5),
  "garlic": Food(bit: clove, raw: garlic, many: 4, size: 0.9),
  "ginger": Food(bit: { (g: Brush) -> Void in g.dabs(g.strew(6, 26, 8), ["#ecca85"], 26, 5) }, raw: ginger, many: 3),
  "chilli": Food(bit: ringlet("#cb2f20"), raw: chilli("#cf3322"), many: 6, size: 0.8),
  "greenchilli": Food(bit: ringlet("#4b8d36"), raw: chilli("#4d8f38"), many: 6, size: 0.8),
  "pepper": Food(bit: pepperBit, raw: pepperRaw, many: 6),
  "mushroom": Food(bit: mushroom, many: 6),
  "carrot": Food(bit: carrot, raw: carrotRaw, many: 6, size: 0.85),
  "potato": Food(bit: potato, raw: potatoRaw, many: 7),
  "aubergine": Food(bit: sliceOf("#4b2a55", "#ecdcae", "#a98a55"), raw: { (g: Brush) -> Void in
    let p = g.shape([[-72.0, -10.0], [-36.0, -28.0], [20.0, -36.0], [68.0, -22.0], [80.0, 8.0], [52.0, 34.0], [0.0, 30.0], [-46.0, 12.0]])
    g.drop(p, 8, 10)
    g.body(p, "#4c2b5c", 66, BodyLook(dir: 0.2, n: 16))
    g.wax([[-30.0, -14.0], [16.0, -22.0], [48.0, -14.0]], "#a68cc0", 9, WaxLook(a: 0.7))
    g.body(g.shape([[-90.0, -8.0], [-62.0, -26.0], [-48.0, -10.0], [-56.0, 8.0], [-72.0, 6.0]]), "#4f8440", 18, BodyLook(n: 4, x: -68))
  }, many: 5),
  "okra": Food(bit: okraCut, raw: okra, many: 10, size: 0.8),
  "cucumber": Food(bit: sliceOf("#3c7c38", "#dfecb4", "#b9cf82"), many: 6),
  "avocado": Food(bit: avocado, many: 3, size: 1.1),
  "broccoli": Food(bit: broccoli, many: 6, size: 1.05),
  "peas": Food(bit: pea, raw: small("#5b9a35", { (g: Brush) -> Void in
    for q9 in g.strew(26, 54, 16) {
      let x = q9[0]
      let y = q9[1]
      g.at(x, y, 0.8, 0, { () -> Void in pea(g) })
    }
  }), many: 22, size: 0.95),
  "corn": Food(bit: corn, raw: cob, many: 24),
  "chickpeas": Food(bit: chickpea("#e0b063"), many: 20, size: 1.05),
  "beans": Food(bit: chickpea("#8a3326"), many: 20, size: 1.05),
  "beet": Food(bit: beet, many: 6),
  "olive": Food(bit: olive, raw: small("#8a9440", { (g: Brush) -> Void in
    for q10 in g.strew(11, 48, 26) {
      let x = q10[0]
      let y = q10[1]
      g.at(x, y, 0.95, g.n(0, 6), { () -> Void in olive(g) })
    }
  }), many: 7),
  "leaf": Food(bit: { (g: Brush) -> Void in leaf(g) }, raw: sprig, many: 5, size: 0.75, dust: true),
  "lemon": Food(bit: wedge("#efb41c", "#f9cf45", "#fdf0bd"), raw: lemon, many: 2, size: 1.25),
  "lime": Food(bit: wedge("#5d9a35", "#a9cf5c", "#ecf5c4"), raw: lime, many: 2, size: 1.2),
  "cheese": Food(bit: cheese, raw: cheeseRaw, many: 7, dust: true),
  "coconut": Food(bit: coconutBit, raw: coconut, many: 5, dust: true),
  "nut": Food(bit: nut, raw: small("#c98f4e", { (g: Brush) -> Void in
    for q11 in g.strew(12, 50, 24) {
      let x = q11[0]
      let y = q11[1]
      g.at(x, y, 0.9, g.n(0, 6), { () -> Void in (g.pick([nut, almond]))(g) })
    }
  }), many: 8, size: 0.85),
  "peanut": Food(bit: almond, many: 9, size: 0.7),
  "pomegranate": Food(bit: seeds("#c0203c"), many: 7, dust: true),
  "banana": Food(bit: banana, raw: bananaRaw, many: 6),
  "strawberry": Food(bit: strawberry, many: 6),
  "blueberry": Food(bit: blueberry, many: 14),
  "mango": Food(bit: mango, raw: mangoRaw, many: 9),
  "apple": Food(bit: appleBit, raw: roundFruit("#c93a34", { (g: Brush) -> Void in
    g.ink([[0.0, -10.0], [5.0, -30.0]], "#5d3a1e", 6)
    g.at(26, -30, 0.5, -0.4, { () -> Void in leaf(g) })
  }), many: 6),
  "orange": Food(bit: orange, many: 4, size: 0.9),
  "chocolate": Food(bit: chocolate, raw: chocolateRaw, many: 8, size: 0.75),
  "butter": Food(bit: butter, many: 1, size: 1.2),
  "milk": Food(bit: { (g: Brush) -> Void in g.wax([[-40.0, 6.0], [-12.0, -14.0], [14.0, 8.0], [40.0, -8.0]], "#fffaf0", 11, WaxLook(a: 0.85)) }, raw: small("#fffaf0"), many: 2, dust: true),
  "honey": Food(bit: { (g: Brush) -> Void in g.wax([[-40.0, 6.0], [-12.0, -14.0], [14.0, 8.0], [40.0, -8.0]], "#e8a02a", 8) }, raw: honeyRaw, many: 2, dust: true),
  "bread": Food(bit: potato, raw: slice, many: 5),
  "rice": Food(bit: { (_: Brush) -> Void in

  }, raw: small("#f8f1df", { (g: Brush) -> Void in g.dabs(g.strew(60, 54, 5), ["#fffdf4", "#e6d8b4"], 13, 5) }), many: 0),
  "flour": Food(bit: { (_: Brush) -> Void in

  }, raw: small("#fbf6ea"), many: 0),
  "oil": Food(bit: { (_: Brush) -> Void in

  }, raw: small("#d9a92c", { (g: Brush) -> Void in g.wax([[-26.0, -14.0], [-6.0, -26.0], [16.0, -22.0]], "#fbeaa0", 8) }), many: 0),
  "spice": Food(bit: spice, many: 1, size: 0.9)
]
