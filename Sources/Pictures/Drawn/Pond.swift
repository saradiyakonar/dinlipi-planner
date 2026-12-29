@testable import Core
import Foundation
private final class Pal: Waters {
  var deep: String
  var mid: String
  var sky: String
  var skyA: Double
  var shine: String
  var cau: Double
  var lamp: Double
  var pad: [String]
  var petal: [String]
  var leaf: [String]
  var tint: String
  var dark: Double
  init(deep: String, mid: String, sky: String, skyA: Double, shine: String, cau: Double, lamp: Double, pad: [String], petal: [String], leaf: [String], tint: String, dark: Double) {
    self.deep = deep
    self.mid = mid
    self.sky = sky
    self.skyA = skyA
    self.shine = shine
    self.cau = cau
    self.lamp = lamp
    self.pad = pad
    self.petal = petal
    self.leaf = leaf
    self.tint = tint
    self.dark = dark
  }
}
private let PAL: [String: Pal] = [
  "morning": Pal(deep: "#6f77bd", mid: "#8d95d2", sky: "#e9e6f6", skyA: 0.95, shine: "#ffffff", cau: 0.62, lamp: 0, pad: ["#5fae7b", "#8fd09a", "#3f8b63"], petal: ["#fff4f7", "#f9c3d6", "#ee8fb4"], leaf: ["#4e9a68", "#76bd84", "#357a55"], tint: "#7f86c8", dark: 0),
  "noon": Pal(deep: "#1d7f92", mid: "#39a5ad", sky: "#c4eeec", skyA: 0.62, shine: "#f4fff2", cau: 0.8, lamp: 0, pad: ["#4fa662", "#8bcf7c", "#33804c"], petal: ["#fff7f9", "#fbb8cf", "#ea7ba6"], leaf: ["#3f9154", "#6fbc66", "#2b7043"], tint: "#2b93a0", dark: 0),
  "evening": Pal(deep: "#4a3a78", mid: "#7b5796", sky: "#f3a98c", skyA: 0.8, shine: "#ffd9b0", cau: 0.66, lamp: 0.45, pad: ["#4b8f72", "#7cb58a", "#31695a"], petal: ["#fff0ea", "#f6aeb9", "#dd7599"], leaf: ["#3e7a62", "#649f78", "#2a584c"], tint: "#5f4886", dark: 0.25),
  "night": Pal(deep: "#0d1840", mid: "#17306e", sky: "#3f74c4", skyA: 0.72, shine: "#a9d4ff", cau: 0.72, lamp: 1, pad: ["#2f6a5d", "#4f927a", "#1e4a48"], petal: ["#fff9ee", "#ffd3df", "#e69abb"], leaf: ["#26584f", "#3f7f6a", "#173b3c"], tint: "#14265a", dark: 0.55)
]
// ── Koi ──
private let KOI: [[String]] = [["#fffaf2", "#f0572b", "#2b2a35"], ["#fffaf2", "#f0572b", ""], ["#ffd27a", "#f39a2d", ""], ["#fffdf8", "#e8432a", ""], ["#f7f4ee", "#3a3a48", "#f0572b"], ["#ffb45e", "#fff3dc", ""], ["#fffaf2", "#f47a3c", "#2b2a35"], ["#f3efe6", "#d9a441", ""]]
private let PROF: [Double] = [0.36, 0.74, 0.95, 1.0, 0.97, 0.88, 0.74, 0.58, 0.41, 0.26, 0.14]
private final class Crumb {
  var x: Double
  var y: Double
  var n: Double
  var a: Double
  init(x: Double, y: Double, n: Double, a: Double) {
    self.x = x
    self.y = y
    self.n = n
    self.a = a
  }
}
/// Lets the checks watch where each koi is and which way it faces. The water stays plain meanwhile, to save time.
nonisolated(unsafe) var koiSeen: (([[Double]]) -> Void)?
private final class Koi {
  var x: Double
  var y: Double
  var col: [String]
  var p: [[Double]] = []
  var a: Double = 0
  var sp: Double = 26.0
  var tgt: Double = 26.0
  var ph: Double = 0
  var wob: Double = 0
  var len: Double = 0
  var w: Double = 0
  var pat: [[Double]] = []
  /// Where it's heading, how much longer it will keep trying, and how long it drifts once it's there.
  var goal: [Double] = []
  var left: Double = 0
  var drift: Double = 0
  /// How long until the pointer interests it again.
  var bored: Double = 0
  var r: () -> Double
  var seg: Double = 0
  init(_ r: @escaping () -> Double, _ x: Double, _ y: Double, _ u: Double, _ col: [String]) {
    self.x = x
    self.y = y
    self.col = col
    self.r = r
    self.a = r() * TAU
    self.ph = r() * 9
    self.wob = r() * 50
    self.len = (50 + r() * 24) * u
    self.w = self.len * (0.112 + r() * 0.02)
    self.bored = r() * 6
    self.seg = self.len / 11
    for i in stride(from: 0.0, to: 15, by: 1) { self.p.push([x - cos(self.a) * i * self.seg, y - sin(self.a) * i * self.seg]) }
    self.pat = made(4) { (_: Double) -> [Double] in return [1 + r() * 7.5, (r() - 0.5) * 1.1, 0.6 + r() * 0.8, r() < 0.7 ? 1.0 : 2.0] }
  }
  /// Picks somewhere else in the pond: a good way off, not straight behind, and not where the others are.
  private func choose(_ f: Frame, _ all: [Koi]) {
    let m = 52 * f.u
    var best = -1e9
    for _ in 0..<9 {
      let x = m + r() * (f.w - m * 2)
      let y = m + r() * (f.h - m * 2)
      let d = hypot(x - self.x, y - self.y)
      let back = 1 - cos(atan2(y - self.y, x - self.x) - self.a)
      var crowd = 0.0
      for o in all where o !== self {
        crowd += max(0, 1 - hypot(o.x - x, o.y - y) / (130 * f.u))
        if o.goal.count == 2 { crowd += max(0, 1 - hypot(o.goal[0] - x, o.goal[1] - y) / (130 * f.u)) }
      }
      let good = min(d / (330 * f.u), 1.2) - back * 0.45 - crowd * 0.35 + r() * 0.5
      if good > best {
        best = good
        self.goal = [x, y]
      }
    }
    self.left = 12 + r() * 14
  }
  func step(_ f: Frame, _ all: [Koi], _ food: [Crumb], _ pads: [[Double]]) {
    let dt = f.dt
    let w = f.w
    let h = f.h
    let u = f.u
    var ax = 0.0
    var ay = 0.0
    let X = self.x
    let Y = self.y
    self.left -= dt
    self.drift -= dt
    self.bored -= dt
    if self.goal.isEmpty || self.left < 0 { self.choose(f, all) }
    if hypot(self.goal[0] - X, self.goal[1] - Y) < 40 * u {
      if r() < 0.35 { self.drift = 1.5 + r() * 3 }
      self.choose(f, all)
    }
    // Some koi are curious. They come to see what the pointer is, swim on past it, and forget about it for a while.
    if f.inside && self.bored < 0 {
      let d = hypot(f.mx - X, f.my - Y)
      if d < 300 * u {
        if r() < 0.4 {
          let a = atan2(f.my - Y, f.mx - X) + (r() - 0.5) * 0.7
          self.goal = [clamp(f.mx + cos(a) * 70 * u, 50 * u, w - 50 * u), clamp(f.my + sin(a) * 70 * u, 50 * u, h - 50 * u)]
          self.left = 14
          self.drift = 0
        }
        self.bored = 9 + r() * 14
      }
    }
    // It weaves a little either side of the line to where it's going, so it never leans one way for long.
    let na = sin(f.t * 0.53 + self.wob) * 0.6 + sin(f.t * 0.29 + self.wob * 2.7) * 0.4
    let to = atan2(self.goal[1] - Y, self.goal[0] - X) + na * 0.5
    ax += cos(to)
    ay += sin(to)
    self.tgt = self.drift > 0 ? 12 * u : (27 + 9 * sin(f.t * 0.37 + self.wob)) * u
    var meal: Crumb? = nil
    var md = 260 * u
    for q in food {
      let d = hypot(q.x - X, q.y - Y)
      if d < md {
        md = d
        meal = q
      }
    }
    if meal != nil {
      ax += (meal!.x - X) / (md + 1) * 3
      ay += (meal!.y - Y) / (md + 1) * 3
      self.tgt = (62 + 40 * (1 - md / (260 * u))) * u
      if md < 9 * u { meal!.n = 0 }
    }
    for o in all {
      if o !== self {
        let dx = X - o.x
        let dy = Y - o.y
        let d = hypot(dx, dy)
        if d < 34 * u && d > 0.1 {
          ax += dx / d * (1 - d / (34 * u)) * 1.5
          ay += dy / d * (1 - d / (34 * u)) * 1.5
        }
      }
    }
    for q1 in pads {
      let x = q1[0]
      let y = q1[1]
      let r = q1[2]
      let dx = X - x
      let dy = Y - y
      let d = hypot(dx, dy)
      if d < r && d > 0.1 {
        ax += dx / d * 0.35
        ay += dy / d * 0.35
      }
    }
    let m = 46 * u
    if X < m { ax += (m - X) / m * 3 }
    if X > w - m { ax -= (X - w + m) / m * 3 }
    if Y < m { ay += (m - Y) / m * 3 }
    if Y > h - m { ay -= (Y - h + m) / m * 3 }
    let want = atan2(ay, ax)
    var da = ((want - self.a + Double.pi) % TAU + TAU) % TAU - Double.pi
    // Long, easy bends, unless there's food.
    let turn = (meal != nil ? 1.5 + self.sp / (30 * u) : 1.1) * dt
    da = clamp(da * dt * (meal != nil ? 3.4 : 1.5), -turn, turn)
    self.a += da
    self.sp += (self.tgt - self.sp) * min(1, dt * 1.7)
    self.ph += dt * (3.2 + self.sp / (7.5 * u))
    let sw = sin(self.ph) * 0.16
    self.x += cos(self.a + sw) * self.sp * dt
    self.y += sin(self.a + sw) * self.sp * dt
    self.p[0] = [self.x, self.y]
    for i in stride(from: 1.0, to: self.p.len, by: 1) {
      let q = self.p[i]
      let b = self.p[i - 1]
      let sg: Double = i > 10 ? self.seg * 1.15 : self.seg
      let lat = sin(self.ph - i * 0.55) * (i / 14) ** 1.6 * self.sp * dt * 0.5
      let ang0 = atan2(b[1] - q[1], b[0] - q[0])
      var x = q[0] - sin(ang0) * lat
      var y = q[1] + cos(ang0) * lat
      let d = or(hypot(b[0] - x, b[1] - y), 1)
      x = b[0] + (x - b[0]) / d * sg
      y = b[1] + (y - b[1]) / d * sg
      self.p[i] = [x, y]
    }
  }
  func outline(_ c: C, _ dx: Double = 0, _ dy: Double = 0, _ grow: Double = 0) {
    var L: [[Double]] = []
    var R: [[Double]] = []
    for i in stride(from: 0.0, to: 11, by: 1) {
      let a = self.p[max(0, i - 1)]
      let b = self.p[i + 1]
      let q = self.p[i]
      let m = or(hypot(a[0] - b[0], a[1] - b[1]), 1)
      let nx = -(a[1] - b[1]) / m
      let ny = (a[0] - b[0]) / m
      let w = self.w * PROF[i] + grow
      L.push([q[0] + nx * w + dx, q[1] + ny * w + dy])
      R.push([q[0] - nx * w + dx, q[1] - ny * w + dy])
    }
    let hx = self.p[0][0] + cos(self.a) * self.w * 0.95 + dx
    let hy = self.p[0][1] + sin(self.a) * self.w * 0.95 + dy
    c.beginPath()
    c.moveTo(hx, hy)
    let s: [[Double]] = (L + Array(R.reversed()))
    c.quadraticCurveTo(hx + (L[0][0] - R[10][0]) * 0.28, hy + (L[0][1] - R[10][1]) * 0.28, s[0][0], s[0][1])
    for i in stride(from: 0.0, to: s.len - 1, by: 1) {
      let mx = (s[i][0] + s[i + 1][0]) / 2
      let my = (s[i][1] + s[i + 1][1]) / 2
      c.quadraticCurveTo(s[i][0], s[i][1], mx, my)
    }
    c.lineTo(s[s.len - 1][0], s[s.len - 1][1])
    c.quadraticCurveTo(hx - (L[0][0] - R[10][0]) * 0, hy, hx, hy)
    c.closePath()
  }
  func shadow(_ c: C, _ u: Double, _ a: Double) {
    c.fillStyle = "rgba(8,14,40,\(num(a)))"
    self.outline(c, 5 * u, 11 * u, 0.5)
    c.fill()
  }
  func draw(_ c: C, _ dark: Double) {
    let p = self.p
    let w = self.w
    let base = self.col[0]
    func dim(_ x: String) -> String { dark != 0 ? mix(x, "#5b7fc0", dark * 0.32) : x }
    func ang(_ i: Double) -> Double { atan2(p[i - 1][1] - p[i + 1][1], p[i - 1][0] - p[i + 1][0]) }
    // Fins first, so the body sits on them.
    c.fillStyle = rgba(dim(mix(base, self.col[1], 0.25)), 0.62)
    let fl = sin(self.ph * 0.7) * 0.22
    for s in [-1.0, 1.0] {
      for q2 in [[2.0, 2.3, 0.95], [6.0, 1.35, 0.75]] {
        let i = q2[0]
        let l = q2[1]
        let sp = q2[2]
        let a = ang(i)
        let bx = p[i][0]
        let by = p[i][1]
        let k = a + Double.pi + s * (sp + fl * s)
        let ex = bx + cos(k) * w * l * 1.25
        let ey = by + sin(k) * w * l * 1.25
        let sx = bx - sin(a) * s * w * 0.7
        let sy = by + cos(a) * s * w * 0.7
        c.beginPath()
        c.moveTo(sx + cos(a) * w * 0.5, sy + sin(a) * w * 0.5)
        c.quadraticCurveTo(sx - sin(a) * s * w * l * 0.9, sy + cos(a) * s * w * l * 0.9, ex, ey)
        c.quadraticCurveTo(sx - cos(a) * w * 0.8, sy - sin(a) * w * 0.8, sx - cos(a) * w * 0.5, sy - sin(a) * w * 0.5)
        c.fill()
      }
    }
    let T = p[10]
    let ta = atan2(T[1] - p[12][1], T[0] - p[12][0]) + Double.pi
    let tl = w * 3.5
    c.fillStyle = rgba(dim(mix(base, self.col[1], 0.15)), 0.7)
    for s in [-1.0, 1.0] {
      let a = ta + s * 0.36 + sin(self.ph - 6.4) * 0.3
      let ex = T[0] + cos(a) * tl
      let ey = T[1] + sin(a) * tl
      c.beginPath()
      c.moveTo(T[0] + cos(ta - Double.pi) * w * 0.5, T[1] + sin(ta - Double.pi) * w * 0.5)
      c.quadraticCurveTo(T[0] + cos(a + s * 0.5) * tl * 0.55, T[1] + sin(a + s * 0.5) * tl * 0.55, ex, ey)
      c.quadraticCurveTo(T[0] + cos(ta) * tl * 0.52, T[1] + sin(ta) * tl * 0.52, T[0] + cos(ta) * w * 0.2, T[1] + sin(ta) * w * 0.2)
      c.fill()
    }
    c.save()
    self.outline(c)
    c.fillStyle = dim(base)
    c.fill()
    c.clip()
    for q3 in self.pat {
      let i = q3[0]
      let off = q3[1]
      let s = q3[2]
      let k = q3[3]
      let j = floor(i)
      let q = p[j]
      let n = p[j + 1]
      let fr = i - j
      let x = lerp(q[0], n[0], fr)
      let y = lerp(q[1], n[1], fr)
      let a = atan2(q[1] - n[1], q[0] - n[0])
      let cl = or(self.col[k], self.col[1])
      c.fillStyle = dim(cl)
      ell(c, x - sin(a) * off * w, y + cos(a) * off * w, w * s * 1.55, w * s * 0.92, a)
      c.fill()
    }
    c.lineWidth = w * 0.5
    c.strokeStyle = "rgba(255,255,255,0.3)"
    c.lineCap = "round"
    c.beginPath()
    c.moveTo(p[1][0], p[1][1])
    for i in stride(from: 2.0, to: 9, by: 1) { c.lineTo(p[i][0], p[i][1]) }
    c.stroke()
    c.restore()
    c.fillStyle = "#20202c"
    let e = self.a
    for s in [-1.0, 1.0] {
      circle(c, p[0][0] + cos(e) * w * 0.32 - sin(e) * s * w * 0.42, p[0][1] + sin(e) * w * 0.32 + cos(e) * s * w * 0.42, w * 0.13)
      c.fill()
    }
  }
}
// ── Leaves and flowers ──
private func pad(_ c: C, _ x: Double, _ y: Double, _ r: Double, _ rot: Double, _ col: [String]) {
  c.save()
  c.translate(x, y)
  c.rotate(rot)
  let g = 0.17
  c.beginPath()
  c.moveTo(r * 0.12, 0)
  c.arc(0, 0, r, g, TAU - g)
  c.closePath()
  c.fillStyle = rg(c, -r * 0.2, -r * 0.2, r * 1.25, col[1], col[0], col[2])
  c.fill()
  c.strokeStyle = rgba(col[1], 0.55)
  c.lineWidth = max(0.7, r * 0.03)
  for i in stride(from: 1.0, to: 12, by: 1) {
    let a = g + i / 12 * (TAU - g * 2)
    c.beginPath()
    c.moveTo(r * 0.08, 0)
    c.quadraticCurveTo(cos(a + 0.06) * r * 0.5, sin(a + 0.06) * r * 0.5, cos(a) * r * 0.9, sin(a) * r * 0.9)
    c.stroke()
  }
  c.beginPath()
  c.arc(0, 0, r * 0.975, g, TAU - g)
  c.strokeStyle = rgba(mix(col[1], "#ffffff", 0.4), 0.5)
  c.lineWidth = max(0.8, r * 0.035)
  c.stroke()
  c.restore()
}
func lotus(_ c: C, _ x: Double, _ y: Double, _ r: Double, _ k: Double, _ rot: Double, _ col: [String], _ lit: Double = 0) {
  c.save()
  c.translate(x, y)
  c.rotate(rot)
  func petal(_ a: Double, _ l: Double, _ w: Double, _ f1: String, _ f2: String) {
    c.save()
    c.rotate(a)
    c.beginPath()
    c.moveTo(0, 0)
    c.bezierCurveTo(l * 0.28, -w, l * 0.72, -w * 0.92, l, 0)
    c.bezierCurveTo(l * 0.72, w * 0.92, l * 0.28, w, 0, 0)
    c.fillStyle = lg(c, 0, 0, l, 0, f1, f2)
    c.fill()
    c.strokeStyle = rgba(col[2], 0.28)
    c.lineWidth = 0.6
    c.stroke()
    c.restore()
  }
  let o = clamp(k, 0, 1.1)
  if o < 0.04 {
    for i in stride(from: 0.0, to: 5, by: 1) { petal(i / 5 * TAU, r * 0.34, r * 0.13, col[1], col[2]) }
    circle(c, 0, 0, r * 0.13)
    c.fillStyle = mix(col[1], "#ffffff", 0.3)
    c.fill()
    c.restore()
    return
  }
  func L(_ d: Double) -> Double { outBack(clamp((o - d) / (1 - d)), 0.9) }
  let a = L(0)
  let b = L(0.12)
  let d = L(0.24)
  for i in stride(from: 0.0, to: 9, by: 1) {
    petal(i / 9 * TAU, r * lerp(0.34, 1, a), r * lerp(0.13, 0.25, a), col[0], mix(col[1], col[2], 0.25))
  }
  for i in stride(from: 0.0, to: 9, by: 1) { petal((i + 0.5) / 9 * TAU, r * lerp(0.3, 0.8, b), r * lerp(0.12, 0.22, b), "#ffffff", col[1]) }
  for i in stride(from: 0.0, to: 7, by: 1) {
    petal((i + 0.2) / 7 * TAU, r * lerp(0.24, 0.55, d), r * lerp(0.1, 0.17, d), "#ffffff", mix(col[0], col[1], 0.5))
  }
  circle(c, 0, 0, r * 0.2 * d + r * 0.05)
  c.fillStyle = rg(c, 0, 0, r * 0.24, "#fff2a8", "#f2b632")
  c.fill()
  c.fillStyle = "#d98e1f"
  for i in stride(from: 0.0, to: 8, by: 1) {
    circle(c, cos(i / 8 * TAU) * r * 0.13 * d, sin(i / 8 * TAU) * r * 0.13 * d, r * 0.02)
    c.fill()
  }
  c.restore()
  if lit != 0 { glow(c, x, y, r * 2.2, "#ffe6b8", lit) }
}
/// A tea-light in a round glass, floating.
private func tealight(_ c: C, _ x: Double, _ y: Double, _ r: Double, _ t: Double, _ i: Double) {
  let f = 1 + 0.1 * sin(t * 9 + i * 3) + 0.06 * sin(t * 17 + i)
  glow(c, x, y, r * 6.5 * f, "#ffab3d", 0.34)
  circle(c, x, y, r * 1.25)
  c.fillStyle = rg(c, x, y, r * 1.25, stop(nil, rgba("#ffe9b0", 0.7)), stop(0.7, rgba("#bfe6ff", 0.28)), stop(nil, rgba("#eaf6ff", 0.75)))
  c.fill()
  circle(c, x, y, r * 0.78)
  c.fillStyle = "#fff3d6"
  c.fill()
  circle(c, x, y, r * 0.36 * f)
  c.fillStyle = "#ffc24d"
  c.fill()
  circle(c, x, y, r * 0.18 * f)
  c.fillStyle = "#fffbe6"
  c.fill()
  glow(c, x, y, r * 2.3 * f, "#ffe29a", 0.8)
}
/// Leaves and jaba flowers crowding the banks, seen from above.
private func bank(_ c: C, _ k: Kit, _ P: Pal) {
  let w = k.w
  let h = k.h
  let u = k.u
  let r: () -> Double = rng(77)
  func leaf(_ x: Double, _ y: Double, _ l: Double, _ a: Double, _ col: String, _ fat: Double = 0.3) {
    c.save()
    c.translate(x, y)
    c.rotate(a)
    c.beginPath()
    c.moveTo(0, 0)
    c.bezierCurveTo(l * 0.25, -l * fat, l * 0.75, -l * fat * 0.8, l, 0)
    c.bezierCurveTo(l * 0.75, l * fat * 0.8, l * 0.25, l * fat, 0, 0)
    c.fillStyle = lg(c, 0, -l * fat, 0, l * fat, mix(col, "#ffffff", 0.14), col)
    c.fill()
    c.strokeStyle = rgba(P.leaf[1], 0.55)
    c.lineWidth = 1
    c.beginPath()
    c.moveTo(0, 0)
    c.lineTo(l * 0.92, 0)
    c.stroke()
    c.restore()
  }
  func fern(_ x: Double, _ y: Double, _ l: Double, _ a: Double, _ col: String) {
    c.save()
    c.translate(x, y)
    c.rotate(a)
    c.strokeStyle = col
    c.lineWidth = 1.4
    c.beginPath()
    c.moveTo(0, 0)
    c.quadraticCurveTo(l * 0.5, -l * 0.12, l, 0)
    c.stroke()
    for i in stride(from: 2.0, to: 13, by: 1) {
      let q = i / 13
      let x0 = l * q
      let y0 = -l * 0.24 * q * (1 - q)
      let s = l * 0.2 * (1 - q * 0.8)
      for d in [-1.0, 1.0] {
        ell(c, x0 + s * 0.3, y0 + d * s * 0.45, s * 0.55, s * 0.17, d * 0.95)
        c.fillStyle = col
        c.fill()
      }
    }
    c.restore()
  }
  func jaba(_ x: Double, _ y: Double, _ s: Double, _ a: Double, _ col: String) {
    c.save()
    c.translate(x, y)
    c.rotate(a)
    for i in stride(from: 0.0, to: 5, by: 1) {
      c.save()
      c.rotate(i / 5 * TAU)
      c.beginPath()
      c.moveTo(0, 0)
      c.bezierCurveTo(s * 0.2, -s * 0.62, s * 0.95, -s * 0.6, s, -s * 0.05)
      c.bezierCurveTo(s * 0.98, s * 0.42, s * 0.3, s * 0.42, 0, 0)
      c.fillStyle = lg(c, 0, 0, s, 0, stop(nil, mix(col, "#4a0a22", 0.35)), stop(0.35, col), stop(nil, mix(col, "#ffffff", 0.22)))
      c.fill()
      c.restore()
    }
    c.strokeStyle = "#ffd6c9"
    c.lineWidth = s * 0.09
    c.lineCap = "round"
    c.beginPath()
    c.moveTo(0, 0)
    c.lineTo(s * 0.66, -s * 0.36)
    c.stroke()
    c.fillStyle = "#ffd34d"
    for i in stride(from: 0.0, to: 5, by: 1) {
      circle(c, s * (0.5 + i * 0.045), -s * (0.26 + i * 0.03) + (i % 2 != 0 ? 2.0 : -2.0), s * 0.05)
      c.fill()
    }
    c.restore()
  }
  c.shadowColor = "rgba(6,14,34,0.35)"
  c.shadowBlur = 12 * u
  c.shadowOffsetY = 7 * u
  func cl(_ x: Double, _ y: Double, _ a: Double, _ s: Double, _ n: Double, _ sp: Double = 1.9) {
    for i in stride(from: 0.0, to: n, by: 1) {
      leaf(x + (r() - 0.5) * 30 * u, y + (r() - 0.5) * 24 * u, (52 + r() * 46) * u * s, a + (i / (n - 1) - 0.5) * sp + (r() - 0.5) * 0.2, P.leaf[i % 3], 0.24 + r() * 0.12)
    }
    for i in stride(from: 0.0, to: 3, by: 1) { fern(x, y, (74 + r() * 34) * u * s, a + (i - 1) * 0.6 + r() * 0.2, P.leaf[(i + 1) % 3]) }
  }
  cl(w + 10 * u, h + 10 * u, -2.35, 1.5, 10)
  cl(w - 120 * u, h + 26 * u, -1.7, 0.8, 6)
  cl(110 * u, h + 26 * u, -1.35, 0.8, 6)
  cl(-16 * u, h * 0.62, -0.1, 0.62, 5)
  cl(w - 40 * u, -16 * u, 2.05, 1.2, 9)
  cl(-12 * u, h + 10 * u, -0.75, 1.35, 9)
  cl(w * 0.72, -20 * u, 1.55, 0.62, 5)
  cl(w * 0.36, h + 22 * u, -1.57, 0.6, 5)
  cl(w + 6 * u, h * 0.42, 3.1, 0.7, 5)
  c.shadowBlur = 6 * u
  c.shadowOffsetY = 3 * u
  func d(_ x: String) -> String { P.dark != 0 ? mix(x, "#2b2f78", P.dark * 0.42) : x }
  for q4 in [[w - 34, h - 34, 21.0, 0.4, 0.0], [w - 86, h - 14, 16.0, 2.0, 1.0], [w - 128, 12.0, 17.0, 1.2, 1.0], [w - 44, 22.0, 20.0, 2.6, 0.0], [30.0, h - 26, 20.0, -0.6, 0.0], [78.0, h - 8, 14.0, 1.5, 2.0], [w * 0.72 + 14, 8.0, 12.0, 0.0, 2.0], [w - 14, h * 0.45, 14.0, 3.0, 2.0]] {
    let x = q4[0]
    let y = q4[1]
    let s = q4[2]
    let a = q4[3]
    let k = q4[4]
    jaba(x, y, s * u, a, d(["#e0304f", "#f0708f", "#f7b7c4"][k]))
  }
  c.shadowColor = "transparent"
}
let pond: Scene = Scene(id: "pond", name: "Lotus pond", place: "A lotus pond in Bengal", noun: ["lotus", "lotuses"], verb: "open", finale: "Every lotus is open. The koi are dancing.", hue: 350, accent: 355, ink: [
  "morning": "light",
  "noon": "light",
  "evening": "light",
  "night": "light"
], make: { (k: Kit) -> Runtime in
  let w = k.w
  let h = k.h
  let u = k.u
  let r = k.r
  let P = PAL[k.tod]!
  let water = Water(w, h, min(1, 640 / w))
  let top = k.layer(9, { (c: C) -> Void in bank(c, k, P) })
  let lamps: [[Double]] = P.lamp != 0 ? [[w * 0.3, h * 0.42, 0.0], [w * 0.665, h * 0.34, 1.0], [w * 0.86, h * 0.72, 2.0]] : []
  let koi = made(rnd(clamp(w / 105, 7, 14))) { (i: Double) -> Koi in return Koi(r, w * (0.2 + r() * 0.65), h * (0.25 + r() * 0.55), u, KOI[i % KOI.len]) }
  var rip: [[Double]] = []
  var food: [Crumb] = []
  var lastX = 0.0
  var lastY = 0.0
  var nextDrop = 2.0
  let extra = made(5) { (_: Double) -> [Double] in return [w * (0.1 + r() * 0.85), h * (0.3 + r() * 0.6), (9 + r() * 9) * u, r() * TAU] }
  let petals = made(9) { (_: Double) -> [Double] in return [r() * w, r() * h, r() * TAU, 0.4 + r()] }
  let fly = Fly(x: w * 0.7, y: h * 0.4, tx: w * 0.6, ty: h * 0.5, a: 0, wait: 2)
  func addRip(_ x: Double, _ y: Double, _ s: Double) {
    _ = rip.unshift([x / h, y / h, 0.0, s])
    rip.len = min(8, rip.len)
  }
  return Runtime(draw: { (f: Frame) -> Void in
    let c = f.c
    let t = f.t
    let dt = f.dt
    for var q in rip { q[2] += dt }
    while rip.len != 0 && rip[rip.len - 1][2] > 3.4 { _ = rip.pop() }
    if f.inside && hypot(f.mx - lastX, f.my - lastY) > 44 * u {
      addRip(f.mx, f.my, 0.42)
      lastX = f.mx
      lastY = f.my
    }
    nextDrop -= dt
    if nextDrop < 0 {
      nextDrop = 1.8 + r() * 3
      addRip(r() * w, r() * h, 0.4)
    }
    for i in f.items { if i.pop > 0.98 && dt != 0 { addRip(i.x, i.y, 1.3) } }
    var L: [Double] = []
    let bright = P.lamp * (1 + f.fin * 0.3)
    for i in stride(from: 0.0, to: 4, by: 1) {
      let q = lamps.get(i)
      if q != nil {
        L.push((q![0] + sin(t * 0.2 + i * 2) * 9 * u) / h, (q![1] + cos(t * 0.17 + i) * 6 * u) / h, bright * (0.92 + 0.08 * sin(t * 5 + i * 2)), 0.36)
      } else { L.push(0.0, 0.0, 0.0, 1.0) }
    }
    var R: [Double] = []
    for i in stride(from: 0.0, to: 8, by: 1) { R.push(all: (rip.get(i) ?? [0.0, 0.0, 0.0, 0.0])) }
    if koiSeen == nil && water.fresh(P, t, L, R) { c.drawImage(water.k, 0, 0, w, h) } else {
      c.fillStyle = lg(c, 0, 0, 0, h, P.mid, P.deep)
      c.fillRect(0, 0, w, h)
    }
    // Where everything floats
    let n = f.items.len
    let xs = spread(n, w * 0.09, w * 0.93, 21)
    f.items.forEachI { (i: Item, j: Double) -> Void in
      i.r = 21 * u
      i.x = xs[j] + sin(t * 0.32 + j * 1.7) * 3 * u
      i.y = h * (0.7 + 0.13 * sin(j * 2.4 + 0.6)) + cos(t * 0.27 + j) * 2.5 * u
    }
    let pads = f.items.map { (i: Item) -> [Double] in return [i.x, i.y, 30 * u] }
    if dt != 0 { for q in koi { q.step(f, koi, food, pads) } ; koiSeen?(koi.map { [$0.x, $0.y, $0.a] }) }
    for i in stride(from: food.len - 1, through: 0, by: -1) {
      if food[i].n == 0 { food[i].a -= dt * 5 }
      if food[i].a <= 0 { food.splice(i, 1) }
    }
    for q in koi { q.shadow(c, u, 0.2 + P.dark * 0.14) }
    for q in koi { q.draw(c, P.dark) }
    c.fillStyle = "#e6c07a"
    for q in food {
      c.globalAlpha = clamp(q.a)
      circle(c, q.x, q.y, 2.6 * u)
      c.fill()
    }
    c.globalAlpha = 1
    for q5 in extra {
      let x = q5[0]
      let y = q5[1]
      let s = q5[2]
      let a = q5[3]
      ell(c, x + 3 * u, y + 5 * u, s, s)
      c.fillStyle = "rgba(8,14,40,.16)"
      c.fill()
      pad(c, x + sin(t * 0.2 + a) * 3, y, s, a + sin(t * 0.1 + a) * 0.1, P.pad)
    }
    f.items.forEachI { (i: Item, j: Double) -> Void in
      let s = (25 + (j * 7 % 5)) * u * (1 + i.hover * 0.08)
      let rot = j * 1.9 + sin(t * 0.13 + j) * 0.12
      ell(c, i.x + 4 * u, i.y + 7 * u, s, s)
      c.fillStyle = "rgba(8,14,40,.22)"
      c.fill()
      pad(c, i.x, i.y, s, rot, P.pad)
      lotus(c, i.x, i.y - 1.5 * u, 21 * u * (0.86 + 0.14 * clamp(i.k)) * (1 + i.hover * 0.1), i.k, rot * 0.6, P.petal, i.k * (P.dark != 0 ? 0.3 + f.fin * 0.18 * (1 + sin(t * 2 + j)) : 0.08))
      if i.pop != 0 {
        glow(c, i.x, i.y, 60 * u * (1.3 - i.pop), "#fff1cf", i.pop * 0.6)
        for q in stride(from: 0.0, to: 8, by: 1) {
          let a = q / 8 * TAU + j
          let d = (1 - i.pop) * 46 * u
          glow(c, i.x + cos(a) * d, i.y + sin(a) * d, 4 * u, "#fff3d0", i.pop)
        }
      }
    }
    lamps.forEachI { (q: [Double], i: Double) -> Void in tealight(c, L[i * 4] * h, L[i * 4 + 1] * h, 7.5 * u, t, i) }
    c.fillStyle = rgba(P.petal[1], 0.85)
    for var q in petals {
      if dt != 0 {
        q[0] += dt * 4 * q[3]
        q[1] += dt * 1.6 * sin(t * 0.3 + q[2])
        q[2] += dt * 0.14
        if q[0] > w + 10 { q[0] = -10 }
      }
      ell(c, q[0], q[1], 4 * u, 2 * u, q[2])
      c.fill()
    }
    blit(f, top)
    // Dragonfly
    if dt != 0 {
      fly.wait -= dt
      if fly.wait < 0 {
        let it: Item? = f.items.len != 0 ? f.items[floor(r() * f.items.len)] : nil
        fly.tx = it != nil ? it!.x : r() * w
        fly.ty = it != nil ? it!.y - 6 * u : r() * h
        fly.wait = 3 + r() * 5
      }
      let dx = fly.tx - fly.x
      let dy = fly.ty - fly.y
      let d = hypot(dx, dy)
      if d > 2 {
        fly.x += dx * dt * 2.2
        fly.y += dy * dt * 2.2
        if d > 8 { fly.a = atan2(dy, dx) }
      }
    }
    let bx = fly.x + sin(t * 2.3) * 2.5
    let by = fly.y + cos(t * 3.1) * 2
    c.save()
    c.translate(bx, by)
    c.rotate(fly.a)
    c.fillStyle = "rgba(214,238,255,.62)"
    let fl = 0.75 + 0.25 * abs(sin(t * 34))
    for s in [-1.0, 1.0] {
      for o in [0.0, 1.0] {
        ell(c, -o * 4 * u, s * 7 * u * fl, 2.4 * u, 8 * u * fl, s * (o != 0 ? -0.28 : 0.2))
        c.fill()
      }
    }
    c.strokeStyle = "#3f9fc0"
    c.lineWidth = 1.9 * u
    c.lineCap = "round"
    c.beginPath()
    c.moveTo(4 * u, 0)
    c.lineTo(-13 * u, 0)
    c.stroke()
    circle(c, 5 * u, 0, 2 * u)
    c.fillStyle = "#2b6f8c"
    c.fill()
    c.restore()
    c.fillStyle = lg(c, 0, 0, 0, h * 0.5, rgba(mix(P.deep, "#0a1030", 0.45), 0.42), rgba(P.deep, 0))
    c.fillRect(0, 0, w * 1, h * 0.5)
  }, click: { (x: Double, y: Double) -> Void in
    addRip(x, y, 1.5)
    food.push(Crumb(x: x, y: y, n: 1, a: 1))
    if food.len > 5 { _ = food.shift() }
  }, dispose: { () -> Void in water.dispose() })
})
// ── Small things kept together ──
private final class Pond {
  var click: (Double, Double) -> Void
  var dispose: () -> Void
  var draw: (Frame) -> Void
  init(click: @escaping (Double, Double) -> Void, dispose: @escaping () -> Void, draw: @escaping (Frame) -> Void) {
    self.click = click
    self.dispose = dispose
    self.draw = draw
  }
}
private final class Fly {
  var x: Double
  var y: Double
  var tx: Double
  var ty: Double
  var a: Double
  var wait: Double
  init(x: Double, y: Double, tx: Double, ty: Double, a: Double, wait: Double) {
    self.x = x
    self.y = y
    self.tx = tx
    self.ty = ty
    self.a = a
    self.wait = wait
  }
}
