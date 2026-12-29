@testable import Core
import Foundation
typealias Pt = [Double]
private func smooth(_ p: [[Double]], _ closed: Bool) -> Path2D {
  let P = Path2D()
  let n = p.len
  func at(_ i: Double) -> [Double] { closed ? p[(i + n) % n] : p[max(0, min(n - 1, i))] }
  P.moveTo(p[0][0], p[0][1])
  for i in stride(from: 0.0, to: (closed ? n : n - 1), by: 1) {
    let a = at(i - 1)
    let b = at(i)
    let c = at(i + 1)
    let d = at(i + 2)
    P.bezierCurveTo(b[0] + (c[0] - a[0]) / 6, b[1] + (c[1] - a[1]) / 6, c[0] - (d[0] - b[0]) / 6, c[1] - (d[1] - b[1]) / 6, c[0], c[1])
  }
  if closed { P.closePath() }
  return P
}
/// Evenly spaced points along a smooth line, for brushes that need to follow it.
private func along(_ p: [[Double]], _ gap: Double) -> [[Double]] {
  var out: [[Double]] = []
  for i in stride(from: 0.0, to: p.len - 1, by: 1) {
    let a = p[max(0, i - 1)]
    let b = p[i]
    let c = p[i + 1]
    let d = p[min(p.len - 1, i + 2)]
    let n = max(1, rnd(hypot(c[0] - b[0], c[1] - b[1]) / gap))
    for k in stride(from: 0.0, to: n, by: 1) {
      let t = k / n
      let u = t * t
      let v = u * t
      out.push([0.0, 1.0].map { (j: Double) -> Double in return 0.5 * (2 * b[j] + (c[j] - a[j]) * t + (2 * a[j] - 5 * b[j] + 4 * c[j] - d[j]) * u + (3 * b[j] - a[j] - 3 * c[j] + d[j]) * v) })
    }
  }
  out.push(p[p.len - 1])
  return out
}
final class BodyLook {
  var dir: Double?
  var n: Double?
  var v: Double?
  var w: Double?
  var x: Double?
  var y: Double?
  var a: Double?
  init(dir: Double? = nil, n: Double? = nil, v: Double? = nil, w: Double? = nil, x: Double? = nil, y: Double? = nil, a: Double? = nil) {
    self.dir = dir
    self.n = n
    self.v = v
    self.w = w
    self.x = x
    self.y = y
    self.a = a
  }
}
final class WaxLook {
  var dry: Double?
  var v: Double?
  var a: Double?
  var m: Double?
  init(dry: Double? = nil, v: Double? = nil, a: Double? = nil, m: Double? = nil) {
    self.dry = dry
    self.v = v
    self.a = a
    self.m = m
  }
}
final class DabLook {
  var dir: Double?
  var v: Double?
  init(dir: Double? = nil, v: Double? = nil) {
    self.dir = dir
    self.v = v
  }
}
final class Brush {
  var c: C
  var r: () -> Double
  init(_ c: C, _ r: @escaping () -> Double) {
    self.c = c
    self.r = r
    c.lineCap = "round"
    c.lineJoin = "round"
  }
  func n(_ a: Double, _ b: Double) -> Double { a + self.r() * (b - a) }
  func int(_ a: Double, _ b: Double) -> Double { floor(self.n(a, b + 1)) }
  func pick<T>(_ l: [T]) -> T { l[floor(self.r() * l.len)] }
  func mix<T>(_ l: [T]) -> [T] {
    var a: [T] = l
    for i in stride(from: a.len - 1, to: 0, by: -1) {
      let j = floor(self.r() * (i + 1))
      (a[i], a[j]) = (a[j], a[i])
    }
    return a
  }
  func at(_ x: Double, _ y: Double, _ k: Double, _ turn: Double, _ f: @escaping () -> Void) {
    let c = self.c
    c.save()
    c.translate(x, y)
    c.rotate(turn)
    c.scale(k, k)
    f()
    c.restore()
  }
  // ── Shapes ──
  /// A round thing nobody drew with a compass.
  func ring(_ rx: Double, _ ry: Double? = nil, _ rough: Double = 0.035, _ x: Double = 0, _ y: Double = 0) -> [[Double]] {
    let ry = ry ?? rx
    let a = self.r() * TAU
    let b = self.r() * TAU
    let n = 18.0
    return made(n) { (i: Double) -> [Double] in
      let t = i / n * TAU
      let k = 1 + rough * (sin(t * 2 + a) * 0.6 + sin(t * 5 + b) * 0.4 + (self.r() - 0.5) * 0.8)
      return [x + cos(t) * rx * k, y + sin(t) * ry * k]
    }
  }
  func blob(_ rx: Double, _ ry: Double? = nil, _ rough: Double = 0.035, _ x: Double = 0, _ y: Double = 0) -> Path2D {
    let ry = ry ?? rx
    return smooth(self.ring(rx, ry, rough, x, y), true)
  }
  func shape(_ p: [[Double]], _ j: Double = 1.5) -> Path2D {
    return smooth(p.map { (p0: [Double]) -> [Double] in
      let x = p0[0]
      let y = p0[1]
      return [x + self.n(-j, j), y + self.n(-j, j)]
    }, true)
  }
  /// Straight sides, a little off.
  func slab(_ p: [[Double]], _ j: Double = 2) -> Path2D {
    let P = Path2D()
    p.forEachI { (p0: [Double], i: Double) -> Void in
      let x = p0[0]
      let y = p0[1]
      if i != 0 { P.lineTo(x + self.n(-j, j), y + self.n(-j, j)) } else { P.moveTo(x, y) }
    }
    P.closePath()
    return P
  }
  func arc(_ r: Double, _ a: Double, _ b: Double, _ x: Double = 0, _ y: Double = 0, _ ry: Double? = nil) -> [[Double]] {
    let ry = ry ?? r
    let n = max(3, ceil(abs(b - a) / 0.45))
    return made(n + 1) { (i: Double) -> [Double] in
      let t = a + (b - a) * i / n
      return [x + cos(t) * r, y + sin(t) * ry]
    }
  }
  /// Places for n things in a circle, none too close to another.
  func strew(_ n: Double, _ R: Double, _ gap: Double, _ keep: [[Double]] = []) -> [[Double]] {
    var out: [[Double]] = []
    do {
      var t = 0.0
      while t < n * 26 && out.len < n {
        defer { t += 1 }
        let a = self.r() * TAU
        let d = sqrt(self.r()) * R
        let p: [Double] = [cos(a) * d, sin(a) * d]
        if ((out + keep)).every { (q: [Double]) -> Bool in return hypot(q[0] - p[0], q[1] - p[1]) > gap } { out.push(p) }
      }
    }
    return out
  }
  /// Gouache: a flat patch with strokes of nearly the same colour over it. `size` is roughly its half width.
  func body(_ p: Path2D, _ col: String, _ size: Double, _ o: BodyLook = BodyLook()) {
    let dir = o.dir ?? 0.6
    let n = o.n ?? 14
    let v = o.v ?? 7
    let w = o.w ?? 0.2
    let x = o.x ?? 0
    let y = o.y ?? 0
    let a = o.a ?? 0.55
    let c = self.c
    self.fill(p, col)
    self.within(p, { () -> Void in
      for i in stride(from: 0.0, to: n, by: 1) {
        let d = dir + self.n(-0.35, 0.35)
        let L = size * self.n(0.3, 0.9)
        let px = x + self.n(-size, size)
        let py = y + self.n(-size, size)
        let b = self.n(-0.3, 0.3) * L
        c.strokeStyle = tint(col, self.n(-v, v), self.n(-v, v) * 0.7, self.n(a * 0.5, a))
        c.lineWidth = size * w * self.n(0.4, 1.3)
        c.beginPath()
        c.moveTo(px - cos(d) * L / 2, py - sin(d) * L / 2)
        c.quadraticCurveTo(px - sin(d) * b, py + cos(d) * b, px + cos(d) * L / 2, py + sin(d) * L / 2)
        c.stroke()
      }
    })
  }
  /// Crayon: a bundle of dry lines that skip over the paper.
  func wax(_ p: [[Double]], _ col: String, _ w: Double, _ o: WaxLook = WaxLook()) {
    let dry = o.dry ?? 0.35
    let v = o.v ?? 6
    let a = o.a ?? 0.9
    let c = self.c
    let l = along(p, max(9, w * 0.6))
    let m = o.m ?? max(2, min(16, rnd(w / 2.6)))
    let nrm = l.mapI { (_: [Double], i: Double) -> [Double] in
      let s = l[max(0, i - 1)]
      let e = l[min(l.len - 1, i + 1)]
      let d = or(hypot(e[0] - s[0], e[1] - s[1]), 1)
      return [-(e[1] - s[1]) / d, (e[0] - s[0]) / d]
    }
    c.save()
    c.lineWidth = w / m * 1.55
    for j in stride(from: 0.0, to: m, by: 1) {
      let off = ((j + 0.5) / m - 0.5) * w
      let end = self.n(0, 0.06)
      c.strokeStyle = tint(col, self.n(-v, v), self.n(-3, 3), self.n(a * 0.7, a))
      c.setLineDash(self.r() < dry * 2 ? [self.n(12, 60) * (1.1 - dry), self.n(1, 10) * dry * 2, self.n(4, 26), self.n(1, 6) * dry * 2] : [])
      c.lineDashOffset = self.n(0, 40)
      c.beginPath()
      let s = floor(l.len * end)
      let q = l.len - floor(l.len * self.n(0, 0.06))
      for i in stride(from: s, to: q, by: 1) {
        let e = off + self.n(-0.5, 0.5) * w / m
        let X = l[i][0] + nrm[i][0] * e
        let Y = l[i][1] + nrm[i][1] * e
        if i == s { c.moveTo(X, Y) } else { c.lineTo(X, Y) }
      }
      c.stroke()
    }
    c.restore()
  }
  /// One wobbly line.
  func ink(_ p: [[Double]], _ col: String, _ w: Double, _ a: Double = 0.95) {
    let c = self.c
    let P = smooth(p.map { (p0: [Double]) -> [Double] in
      let x = p0[0]
      let y = p0[1]
      return [x + self.n(-w, w) * 0.22, y + self.n(-w, w) * 0.22]
    }, false)
    c.strokeStyle = tint(col, 0, 0, a)
    c.lineWidth = w
    c.stroke(P)
    c.strokeStyle = tint(col, 5, 0, a * 0.5)
    c.lineWidth = w * 0.45
    c.stroke(P)
  }
  func edge(_ p: [[Double]], _ col: String, _ w: Double, _ a: Double = 0.9) { self.ink((p + [p[0], p[1]]), col, w, a) }
  /// Short dabs of the brush, for herbs, seeds and grains.
  func dabs(_ l: [[Double]], _ cols: [String], _ len: Double, _ w: Double, _ o: DabLook = DabLook()) {
    let c = self.c
    let v = o.v ?? 6
    for q1 in l {
      let x = q1[0]
      let y = q1[1]
      let d: Double = o.dir == nil ? self.r() * TAU : o.dir! + self.n(-0.4, 0.4)
      let L = len * self.n(0.6, 1.2) / 2
      let b = self.n(-0.25, 0.25) * L
      c.strokeStyle = tint(self.pick(cols), self.n(-v, v), self.n(-4, 4))
      c.lineWidth = w * self.n(0.75, 1.2)
      c.beginPath()
      c.moveTo(x - cos(d) * L, y - sin(d) * L)
      c.quadraticCurveTo(x - sin(d) * b, y + cos(d) * b, x + cos(d) * L, y + sin(d) * L)
      c.stroke()
    }
  }
}
