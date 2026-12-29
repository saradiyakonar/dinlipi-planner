@testable import Core
import Foundation
// What the food sits on: grounds and tablecloths, plates with painted rims, pans, boards, and the things lying round them. All seen from straight above.
typealias Kind = String
final class Ground {
  var id: String
  var name: String
  var col: String
  var kinds: [String]
  var ink: [String]
  var dark: Bool?
  init(id: String, name: String, col: String, kinds: [String], ink: [String], dark: Bool? = nil) {
    self.id = id
    self.name = name
    self.col = col
    self.kinds = kinds
    self.ink = ink
    self.dark = dark
  }
}
let GROUNDS: [Ground] = [Ground(id: "sage", name: "Sage green", col: "#a8b97a", kinds: ["flat", "flat", "leaves"], ink: ["#8aa05c", "#c3d09a", "#6f8848"]), Ground(id: "forest", name: "Dark green", col: "#2c4b3b", kinds: ["flowers", "flowers", "flat"], ink: ["#e8879a", "#f0a24a", "#f4d06a", "#f3e6d0"], dark: true), Ground(id: "clay", name: "Clay", col: "#c49a86", kinds: ["flat", "dots", "flat"], ink: ["#b08370", "#e2c3b0", "#a3705c"]), Ground(id: "sky", name: "Dusty blue", col: "#8fb1c6", kinds: ["check", "flat", "flowers"], ink: ["#f4efe0", "#e98a72", "#f2cf72", "#4d7896"]), Ground(id: "mustard", name: "Mustard", col: "#dfa93c", kinds: ["flat", "stripe", "leaves"], ink: ["#f3d27e", "#c5862a", "#f6e6b4"]), Ground(id: "tomato", name: "Tomato red", col: "#bf4a34", kinds: ["check", "flat", "flowers"], ink: ["#f3dcc0", "#f0a24a", "#f3b9ae", "#8d2f23"], dark: true), Ground(id: "cream", name: "Cream", col: "#efe1c4", kinds: ["stripe", "check", "flowers"], ink: ["#5d86a8", "#d9705a", "#e0a83e", "#7d9a5c"]), Ground(id: "plum", name: "Plum", col: "#5a3450", kinds: ["leaves", "flowers", "flat"], ink: ["#d98aa0", "#8b5a7c", "#e9b765", "#f0d8c8"], dark: true)]
private func flower(_ g: Brush, _ col: String, _ mid: String) {
  let n = g.int(5, 6)
  for i in stride(from: 0.0, to: n, by: 1) {
    g.at(0, 0, 1, i / n * TAU + g.n(-0.12, 0.12), { () -> Void in
      let p = g.shape([[5.0, -8.0], [30.0, -19.0], [46.0, 0.0], [30.0, 18.0], [5.0, 8.0]], 3)
      g.body(p, col, 24, BodyLook(n: 5, v: 9, x: 24))
      g.ink([[10.0, 0.0], [28.0, g.n(-2, 2)]], tint2(col, -22), 2.6, 0.6)
    })
  }
  g.body(g.blob(12, 11, 0.1), mid, 11, BodyLook(n: 4))
  g.dabs(g.strew(5, 8, 4), [tint2(mid, -35)], 4, 3)
}
func cloth(_ g: Brush, _ G: Ground, _ kind: String, _ W: Double, _ H: Double) {
  let c = g.c
  c.fillStyle = G.col
  c.fillRect(-20, -20, W + 40, H + 40)
  let dir = g.n(-0.5, 0.9)
  let size = max(W, H)
  for i in stride(from: 0.0, to: W * H / 3600, by: 1) {
    let x = g.n(0, W)
    let y = g.n(0, H)
    let L = g.n(60, 190)
    g.wax([[x - cos(dir) * L / 2, y - sin(dir) * L / 2], [x + g.n(-9, 9), y + g.n(-9, 9)], [x + cos(dir) * L / 2, y + sin(dir) * L / 2]], G.col, g.n(14, 34), WaxLook(dry: 0.5, v: G.dark == true ? 5.0 : 4.5, a: 0.42, m: 4))
  }
  func spots(_ gap: Double) -> [[Double]] {
    var out: [[Double]] = []
    do {
      var y = -gap / 2
      var k = 0.0
      while y < H + gap {
        defer { y += gap * 0.86; k += 1 }
        for x in stride(from: (k % 2) * gap / 2 - gap / 2, to: W + gap, by: gap) { out.push([x + g.n(-0.2, 0.2) * gap, y + g.n(-0.2, 0.2) * gap]) }
      }
    }
    return out
  }
  if kind == "flowers" {
    for q1 in spots(150) {
      let x = q1[0]
      let y = q1[1]
      let col = g.pick(G.ink)
      g.at(x, y, g.n(0.75, 1.15), g.n(0, TAU), { () -> Void in
        g.ink([[8.0, 4.0], [30.0, 44.0], [22.0, 84.0]], G.dark == true ? "#7f9b62" : "#7a9358", 4.5, 0.8)
        for s in [-1.0, 1.0] {
          g.at(27, 54, 0.42, 1.2 + s * 0.8, { () -> Void in g.at(46, 0, 1, 0, { () -> Void in leaf(g, G.dark == true ? "#7f9b62" : "#7a9358", 44, 17) }) })
        }
        flower(g, col, g.pick(G.ink.filter { (x: String) -> Bool in return x != col }))
      })
    }
  } else if kind == "leaves" {
    for q2 in spots(128) {
      let x = q2[0]
      let y = q2[1]
      g.at(x, y, g.n(0.7, 1), g.n(-0.9, 0.5), { () -> Void in
        let col = g.pick(G.ink)
        g.ink([[-52.0, 8.0], [0.0, 0.0], [54.0, -8.0]], col, 4.5, 0.85)
        for i in stride(from: -2.0, through: 2, by: 1) {
          for s in [-1.0, 1.0] { g.wax([[i * 20, -i * 1.6], [i * 20 + 13, s * 13], [i * 20 + 22, s * 22]], col, 11, WaxLook(m: 3)) }
        }
      })
    }
  } else if kind == "dots" {
    for q3 in spots(92) {
      let x = q3[0]
      let y = q3[1]
      g.wax([[x - 9, y], [x + 9, y + 3]], g.pick(G.ink), 17, WaxLook(a: 0.8, m: 5))
    }
  } else if kind == "check" {
    let s = g.n(74, 96)
    let col = G.ink[0]
    let t = g.n(-0.12, 0.12)
    c.save()
    c.translate(W / 2, H / 2)
    c.rotate(t)
    for i in stride(from: -size, to: size, by: s * 2) {
      g.wax([[i, -size], [i + g.n(-5, 5), 0.0], [i, size]], col, s, WaxLook(dry: 0.4, a: 0.42, m: 16))
      g.wax([[-size, i], [0.0, i + g.n(-5, 5)], [size, i]], col, s, WaxLook(dry: 0.4, a: 0.42, m: 16))
    }
    c.restore()
  } else if kind == "stripe" {
    let s = g.n(70, 110)
    let t = g.pick([0.0, 0.6, -0.6, Double.pi / 2])
    let a = G.ink[0]
    let b = G.ink[1]
    c.save()
    c.translate(W / 2, H / 2)
    c.rotate(t)
    do {
      var i = -size
      var k = 0.0
      while i < size {
        defer { i += s; k += 1 }
        g.wax([[i, -size], [i + g.n(-6, 6), -size / 3], [i + g.n(-6, 6), size / 3], [i, size]], k % 2 != 0 ? b : a, k % 2 != 0 ? s * 0.14 : s * 0.42, WaxLook(dry: 0.4, a: 0.8))
      }
    }
    c.restore()
  }
}
// ── Plates ──
final class Ware {
  var base: String
  var a: String
  var b: String
  var rim: String
  var kind: String
  var deep: Bool?
  init(base: String, a: String, b: String, rim: String, kind: String, deep: Bool? = nil) {
    self.base = base
    self.a = a
    self.b = b
    self.rim = rim
    self.kind = kind
    self.deep = deep
  }
}
let WARES: [Ware] = [Ware(base: "#f5e6cc", a: "#8b2f3b", b: "#5f86ad", rim: "#7a2834", kind: "rays"), Ware(base: "#f7efe0", a: "#6f8ba0", b: "#c5392b", rim: "#c5392b", kind: "folk"), Ware(base: "#f6f3ea", a: "#2f5c9e", b: "#2f5c9e", rim: "#2a4f8a", kind: "leaves"), Ware(base: "#f8ecd4", a: "#d9643a", b: "#e9a93a", rim: "#c9532d", kind: "petals"), Ware(base: "#f3ead6", a: "#2f7061", b: "#e0a13c", rim: "#2a6154", kind: "dots"), Ware(base: "#f7eede", a: "#d46a86", b: "#7a9a55", rim: "#c04f6e", kind: "petals"), Ware(base: "#f5ecd8", a: "#30587a", b: "#d8733f", rim: "#28496a", kind: "checks"), Ware(base: "#f2dfc2", a: "#3f7f8c", b: "#c9532d", rim: "#336b77", kind: "rays"), Ware(base: "#f7f1e3", a: "#7c5a94", b: "#e2a33d", rim: "#694a80", kind: "folk"), Ware(base: "#faf3e2", a: "#3f7a4c", b: "#d5503a", rim: "#356640", kind: "leaves"), Ware(base: "#f6ead2", a: "#c4832c", b: "#3e6d8c", rim: "#a96e20", kind: "rings"), Ware(base: "#5f8fa6", a: "#f5ead2", b: "#f0b75a", rim: "#3f6b80", kind: "leaves", deep: true), Ware(base: "#c8694a", a: "#f7e4c6", b: "#f0b75a", rim: "#a34c30", kind: "petals", deep: true), Ware(base: "#7f9f72", a: "#f6eed8", b: "#e9a99a", rim: "#5d7d52", kind: "folk", deep: true), Ware(base: "#d9a13c", a: "#fbf0d4", b: "#a8432c", rim: "#b07c22", kind: "dots", deep: true)]
private func round(_ g: Brush, _ R: Double, _ waves: Double, _ deep: Double) -> [[Double]] {
  let n: Double = waves != 0 ? waves * 6 : 40.0
  let o = g.n(0, TAU)
  return made(n) { (i: Double) -> [Double] in
    let t = i / n * TAU
    let k = 1 + (waves != 0 ? cos(t * waves + o) * deep : 0.0) + g.n(-0.004, 0.004)
    return [cos(t) * R * k, sin(t) * R * k]
  }
}
private func rim(_ g: Brush, _ w: Ware, _ R: Double, _ r: Double) {
  let mid = (R + r) / 2
  let wide = R - r
  func ring(_ n: Double, _ f: @escaping (Double, Double) -> Void) {
    let o = g.n(0, TAU)
    for i in stride(from: 0.0, to: n, by: 1) { f(o + i / n * TAU + g.n(-0.012, 0.012), i) }
  }
  func P(_ a: Double, _ d: Double) -> [Double] { [cos(a) * d, sin(a) * d] }
  func n(_ gap: Double) -> Double { max(8, rnd(TAU * mid / gap)) }
  if w.kind == "rays" {
    let m = n(66)
    ring(m, { (a: Double, _: Double) -> Void in g.wax([P(a, r * 0.95), P(a + 0.01, mid), P(a, R * 1)], w.a, TAU * mid / m * 0.52, WaxLook(dry: 0.45, v: 8)) })
    ring(m, { (a: Double, _: Double) -> Void in if g.r() < 0.5 { g.wax([P(a, r + wide * g.n(0.1, 0.4)), P(a, R - wide * g.n(0.05, 0.4))], w.b, 7, WaxLook(dry: 0.6, a: 0.7, m: 3)) } })
  } else if w.kind == "folk" {
    ring(n(92), { (a: Double, i: Double) -> Void in
      let got4 = P(a, mid)
      let x = got4[0]
      let y = got4[1]
      g.at(x, y, wide / 100, a, { () -> Void in
        if i % 2 != 0 {
          g.body(g.blob(27, 22, 0.12), w.a, 24, BodyLook(n: 6))
          g.wax([[-8.0, -5.0], [8.0, 4.0]], w.base, 7, WaxLook(a: 0.7, m: 2))
        } else { for s in [-1.0, 0.0, 1.0] { g.wax([[-24.0, s * 5], [0.0, s * 13], [22.0, s * 17]], w.b, 8, WaxLook(m: 3)) } }
      })
    })
    ring(n(46), { (a: Double, _: Double) -> Void in
      let got5 = P(a, r + wide * 0.08)
      let x = got5[0]
      let y = got5[1]
      g.dabs([[x, y]], [w.a], 10, 7)
    })
  } else if w.kind == "leaves" {
    ring(n(58), { (a: Double, i: Double) -> Void in
      let got6 = P(a, mid + (i % 2 != 0 ? wide * 0.08 : -wide * 0.05))
      let x = got6[0]
      let y = got6[1]
      g.at(x, y, wide / 100, a + (i % 2 != 0 ? 0.7 : -0.7), { () -> Void in
        let p = g.shape([[-36.0, 0.0], [-10.0, -16.0], [20.0, -13.0], [38.0, 0.0], [20.0, 13.0], [-10.0, 16.0]], 2.5)
        g.body(p, i % 2 != 0 ? w.a : tint2(w.b, 26), 26, BodyLook(n: 6, v: 9))
        g.ink([[-34.0, 0.0], [30.0, 0.0]], w.base, 3.4, 0.9)
      })
    })
  } else if w.kind == "petals" {
    ring(n(76), { (a: Double, i: Double) -> Void in
      let got7 = P(a, r + wide * 0.16)
      let x = got7[0]
      let y = got7[1]
      g.at(x, y, wide / 100, a, { () -> Void in
        g.body(g.shape([[0.0, -9.0], [40.0, -25.0], [66.0, 0.0], [40.0, 25.0], [0.0, 9.0]], 2), i % 2 != 0 ? w.b : w.a, 32, BodyLook(dir: 0, n: 8, x: 32))
        g.ink([[8.0, 0.0], [44.0, 0.0]], w.base, 4, 0.8)
      })
    })
  } else if w.kind == "dots" {
    ring(n(54), { (a: Double, i: Double) -> Void in
      let got8 = P(a, mid + wide * 0.12)
      let x = got8[0]
      let y = got8[1]
      g.body(g.blob(wide * 0.13, wide * 0.13, 0.1, x, y), i % 3 != 0 ? w.a : w.b, wide * 0.12, BodyLook(n: 4, x: x, y: y))
    })
    ring(n(27), { (a: Double, _: Double) -> Void in
      let got9 = P(a, r + wide * 0.16)
      let x = got9[0]
      let y = got9[1]
      g.dabs([[x, y]], [w.a], 11, 8, DabLook(dir: a))
    })
  } else if w.kind == "checks" {
    for row in [0.0, 1.0] {
      let m = n(48)
      ring(m, { (a: Double, i: Double) -> Void in
        if i % 2 == row {
          g.wax([P(a, r + wide * (0.12 + row * 0.4)), P(a, r + wide * (0.44 + row * 0.4))], i % 4 < 2 ? w.a : w.b, TAU * mid / m * 0.8, WaxLook(dry: 0.2))
        }
      })
    }
  } else {
    for (d, col, k) in [(0.24, w.a, 0.12), (0.52, w.b, 0.2), (0.8, w.a, 0.1)] {
      let l = round(g, r + wide * d, 0, 0)
      g.wax((l + [l[0]]), col, wide * k, WaxLook(dry: 0.35))
    }
  }
}
/// A plate of radius R with room for food up to about 0.72 of it.
func plate(_ g: Brush, _ w: Ware, _ R: Double = 400) {
  let waves = g.pick([0.0, g.int(11, 15), g.int(17, 22)])
  let p = round(g, R, waves, waves > 15 ? 0.016 : 0.026)
  let P = Path2D()
  p.forEachI { (p0: [Double], i: Double) -> Void in
    let x = p0[0]
    let y = p0[1]
    if i != 0 { P.lineTo(x, y) } else { P.moveTo(x, y) }
  }
  P.closePath()
  g.drop(P, 13, 17, 0.27)
  g.body(P, w.base, R * 0.9, BodyLook(n: 34, v: 3.5, w: 0.09))
  g.within(P, { () -> Void in rim(g, w, R, R * 0.74) })
  g.edge(p, w.rim, 9, 0.95)
  let q = round(g, R * 0.735, 0, 0)
  g.edge(q, tint2(w.base, -22), 5, 0.75)
  let Q = g.blob(R * 0.72, R * 0.72, 0.008)
  g.shade(Q, "#b59a78", 7, 9, 0.3)
}
/// A bowl of radius R, filled to 0.8 of it.
func bowl(_ g: Brush, _ w: Ware, _ fill: String, _ R: Double = 370, _ inside: (() -> Void)? = nil) {
  let p = round(g, R, 0, 0)
  let P = g.shape(p, 1)
  g.drop(P, 16, 22, 0.3)
  g.body(P, w.base, R * 0.9, BodyLook(n: 24, v: 4, w: 0.09))
  g.within(P, { () -> Void in rim(g, w, R * 0.99, R * 0.83) })
  g.edge(p, w.rim, 9)
  let Q = g.blob(R * 0.81, R * 0.81, 0.008)
  g.body(Q, fill, R * 0.75, BodyLook(n: 40, v: 5, w: 0.13))
  g.within(Q, { () -> Void in _ = inside?() })
  g.shade(Q, tint2(fill, -50), 13, 17, 0.42)
  g.edge(round(g, R * 0.815, 0, 0), tint2(w.rim, -10), 6, 0.8)
}
/// A wide pan or a deep pot with two handles.
func pan(_ g: Brush, _ col: String, _ fill: String, _ R: Double = 385, _ inside: (() -> Void)? = nil, _ one: Bool = false) {
  let turn = g.n(-0.5, 0.5)
  g.at(0, 0, 1, turn, { () -> Void in
    if one {
      let h = g.slab([[R * 0.95, -30.0], [R * 1.75, -24.0], [R * 1.78, 24.0], [R * 0.95, 30.0]], 4)
      g.drop(h, 12, 16)
      g.body(h, tint2(col, -16), 130, BodyLook(dir: 0, n: 14, x: R * 1.35))
      g.wax([[R * 1.05, -9.0], [R * 1.7, -7.0]], tint2(col, 38), 8, WaxLook(a: 0.7))
    } else {
      for s in [-1.0, 1.0] {
        let l: [[Double]] = [[s * R * 0.95, -84.0], [s * (R + 62), -74.0], [s * (R + 78), 0.0], [s * (R + 62), 74.0], [s * R * 0.95, 84.0]]
        g.wax(l.map { (p0: [Double]) -> [Double] in
          let x = p0[0]
          let y = p0[1]
          return [x + 11, y + 15]
        }, "#2a2026", 30, WaxLook(dry: 0, a: 0.3))
        g.wax(l, col, 32, WaxLook(dry: 0.05))
        g.wax(l.map { (p0: [Double]) -> [Double] in
          let x = p0[0]
          let y = p0[1]
          return [x - s * 5, y - 5]
        }, tint2(col, 40), 8, WaxLook(a: 0.75))
      }
    }
  })
  let p = round(g, R, 0, 0)
  let P = g.shape(p, 1)
  g.drop(P, 15, 20, 0.3)
  g.body(P, col, R * 0.9, BodyLook(n: 26, v: 6, w: 0.09))
  g.wax(g.arc(R * 0.965, 2.6, 5.6), tint2(col, 42), 10, WaxLook(a: 0.8))
  for a in [turn, turn + Double.pi] {
    for d in one ? [] : [-0.13, 0.13] {
      g.body(g.blob(9, 9, 0.05, cos(a + d) * R * 0.945, sin(a + d) * R * 0.945), tint2(col, 55), 8, BodyLook(n: 2, x: cos(a) * R, y: sin(a) * R))
    }
  }
  let Q = g.blob(R * 0.89, R * 0.89, 0.006)
  g.body(Q, fill, R * 0.82, BodyLook(n: 44, v: 5, w: 0.12))
  g.within(Q, { () -> Void in _ = inside?() })
  g.shade(Q, tint2(fill, -50), 11, 15, 0.4)
}
/// A wooden board, w wide and h tall, with a hole in the handle.
func board(_ g: Brush, _ w: Double = 720, _ h: Double = 560) {
  let x = w / 2
  let y = h / 2
  let p = g.shape([[-x, -y + 26], [-x + 22, -y], [0.0, -y - 4], [x - 22, -y], [x, -y + 26], [x + 3, 0.0], [x, y - 26], [x - 22, y], [0.0, y + 4], [-x + 22, y], [-x, y - 26], [-x - 3, 0.0]], 3)
  g.drop(p, 14, 18, 0.3)
  g.body(p, "#c98f56", w * 0.5, BodyLook(dir: 0, n: 46, v: 7, w: 0.05))
  g.within(p, { () -> Void in
    for i in stride(from: 0.0, to: 9, by: 1) {
      let v = -y + h * (i + 0.5) / 9 + g.n(-9, 9)
      g.ink([[-x, v], [-x * 0.4, v + g.n(-12, 12)], [x * 0.4, v + g.n(-12, 12)], [x, v]], "#99632f", g.n(2, 5), 0.5)
    }
  })
  let hole = g.blob(20, 20, 0.03, x - 48, -y + 48)
  g.fill(hole, "#6b421f")
}
/// A sheet of crumpled paper to serve things on.
func paper(_ g: Brush, _ w: Double = 640, _ h: Double = 500, _ col: String = "#f6ecd6") {
  let x = w / 2
  let y = h / 2
  let p = g.slab([[-x, -y + 14], [-x * 0.3, -y - 7], [x * 0.5, -y + 5], [x, -y - 9], [x + 8, 0.0], [x - 4, y], [x * 0.2, y + 7], [-x * 0.5, y - 4], [-x + 5, y + 5], [-x - 7, y * 0.2]], 7)
  g.drop(p, 9, 12, 0.22)
  g.body(p, col, w * 0.5, BodyLook(n: 26, v: 4, w: 0.07))
  for i in stride(from: 0.0, to: 6, by: 1) { g.ink([[g.n(-x, x), -y], [g.n(-x, x) * 0.7, 0.0], [g.n(-x, x), y]], tint2(col, -16), 3, 0.35) }
}
// ── Things on the table. Each is about 110 across unless it says so ──
private let steel: [String] = ["#cfd4d6", "#d9b65c"]
private func handle(_ g: Brush, _ m: String, _ y0: Double, _ y1: Double) {
  g.wax([[10.0, y0 + 6], [10.0, y1 + 8]], "#2a2026", 13, WaxLook(dry: 0, a: 0.24))
  g.wax([[0.0, y0], [g.n(-2, 2), (y0 + y1) / 2], [0.0, y1]], m, 14, WaxLook(dry: 0.05, v: 8))
  g.wax([[-3.0, y0 + 10], [-3.0, y1 - 10]], tint2(m, 55), 4, WaxLook(a: 0.8, m: 2))
}
func fork(_ g: Brush, _ m: String? = nil) {
  let m = m ?? g.pick(steel)
  handle(g, m, -30, 176)
  g.body(g.shape([[-21.0, -92.0], [21.0, -92.0], [20.0, -56.0], [8.0, -28.0], [-8.0, -28.0], [-20.0, -56.0]], 1), m, 24, BodyLook(dir: 1.5, n: 6, y: -60))
  for x in [-18.0, -6.0, 6.0, 18.0] { g.wax([[x, -84.0], [x, -156.0]], m, 7.5, WaxLook(dry: 0.05, m: 3)) }
}
func knife(_ g: Brush, _ m: String? = nil) {
  let m = m ?? g.pick(steel)
  handle(g, m, 30, 176)
  let p = g.shape([[-10.0, 34.0], [-13.0, -90.0], [-8.0, -156.0], [6.0, -168.0], [14.0, -120.0], [12.0, 34.0]], 1)
  g.drop(p, 8, 9, 0.2)
  g.body(p, tint2(m, 18), 90, BodyLook(dir: 1.5, n: 8, w: 0.06, y: -60))
  g.ink([[-7.0, 20.0], [-9.0, -90.0], [-4.0, -148.0]], "#fff", 3, 0.7)
}
func spoon(_ g: Brush, _ m: String? = nil) {
  let m = m ?? g.pick(steel)
  handle(g, m, -50, 176)
  let p = g.blob(29, 45, 0.02, 0, -98)
  g.drop(p, 7, 8, 0.2)
  g.body(p, m, 34, BodyLook(dir: 1.5, n: 7, y: -98))
  g.wax(g.arc(18, 2.4, 4.4, 0, -98, 30), tint2(m, 65), 7, WaxLook(a: 0.8))
}
func chopsticks(_ g: Brush, _ col: String? = nil) {
  let col = col ?? g.pick(["#7a3b26", "#b8392f", "#2f4a44"])
  for q11 in [[-13.0, -0.02], [13.0, 0.045]] {
    let x = q11[0]
    let t = q11[1]
    g.at(x, 0, 1, t, { () -> Void in
      let p = g.slab([[-7.0, 280.0], [-3.5, -280.0], [3.5, -280.0], [7.0, 280.0]], 1)
      g.drop(p, 9, 11)
      g.body(p, col, 120, BodyLook(dir: 1.5, n: 10, w: 0.05))
      g.body(g.slab([[-7.5, 280.0], [-6.0, 190.0], [6.0, 190.0], [7.5, 280.0]], 1), "#e6b85a", 30, BodyLook(n: 3, y: 235))
    })
  }
}
/// A folded napkin, about 200 by 300.
func napkin(_ g: Brush, _ col: String, _ stripe: String) {
  let p = g.slab([[-105.0, -150.0], [98.0, -158.0], [110.0, 148.0], [-98.0, 156.0]], 6)
  g.drop(p, 10, 13, 0.24)
  g.body(p, col, 150, BodyLook(dir: 1.4, n: 18, v: 5, w: 0.09))
  g.within(p, { () -> Void in
    let k = g.int(0, 2)
    if k < 2 {
      for i in stride(from: -4.0, through: 4, by: 1) {
        g.wax([[i * 26 - 4, -170.0], [i * 26 + g.n(-3, 3), 0.0], [i * 26 + 4, 170.0]], stripe, k != 0 ? (i % 2 != 0 ? 4.0 : 12.0) : 10.0, WaxLook(dry: 0.4))
      }
    } else {
      for i in stride(from: -4.0, through: 4, by: 1) { g.wax([[i * 28, -170.0], [i * 28, 170.0]], stripe, 11, WaxLook(dry: 0.4, a: 0.5)) }
      for i in stride(from: -6.0, through: 6, by: 1) { g.wax([[-120.0, i * 28], [120.0, i * 28]], stripe, 11, WaxLook(dry: 0.4, a: 0.5)) }
    }
    g.ink([[8.0, -170.0], [2.0, 0.0], [10.0, 170.0]], tint2(col, -30), 5, 0.4)
  })
  for i in stride(from: 0.0, to: 15, by: 1) { g.ink([[-98 + i * 14.5, 152.0], [-97 + i * 14.5 + g.n(-3, 3), 168.0]], col, 3.5) }
}
/// A glass from above, r is its radius.
func glass(_ g: Brush, _ drink: String, _ r: Double = 78, _ inside: (() -> Void)? = nil) {
  let p = g.blob(r, r, 0.012)
  g.drop(p, 14, 18, 0.24)
  g.body(p, "#e6edee", r, BodyLook(n: 8, v: 3, a: 0.4))
  let q = g.blob(r * 0.84, r * 0.84, 0.012)
  g.body(q, drink, r * 0.8, BodyLook(n: 14, v: 7))
  if inside != nil { g.within(q, inside!) }
  g.shade(q, tint2(drink, -40), 6, 8, 0.4)
  g.wax(g.arc(r * 0.6, 3.3, 4.8), tint2(drink, 55), 8, WaxLook(a: 0.75))
  g.edge(round(g, r * 0.99, 0, 0), "#ffffff", 5, 0.9)
  g.edge(round(g, r * 0.86, 0, 0), "#b8c8cc", 3, 0.7)
}
func ice(_ g: Brush) {
  let p = g.slab([[-27.0, -25.0], [25.0, -28.0], [28.0, 25.0], [-25.0, 27.0]], 3)
  g.c.globalAlpha = 0.62
  g.body(p, "#f3fafa", 26, BodyLook(n: 5, v: 3))
  g.c.globalAlpha = 1
  g.edge([[-26.0, -24.0], [24.0, -27.0], [27.0, 24.0], [-24.0, 26.0]], "#ffffff", 4, 0.9)
}
/// A striped paper straw standing in a glass about 100 wide.
func straw(_ g: Brush) {
  g.wax([[22.0, 34.0], [90.0, 36.0], [178.0, 34.0]], "#2a2026", 13, WaxLook(dry: 0, a: 0.2))
  g.wax([[10.0, 18.0], [75.0, 18.0], [165.0, 18.0]], "#fbf3e2", 14, WaxLook(dry: 0.02))
  for j in stride(from: 0.0, to: 9, by: 1) { g.wax([[17 + j * 17, 12.0], [22 + j * 17, 24.0]], "#cf3a34", 6.5, WaxLook(dry: 0.05, m: 3)) }
}
func sprigFlower(_ g: Brush) { flower(g, g.pick(["#f3e9d8", "#e8879a", "#f0a24a"]), "#e3b13a") }
