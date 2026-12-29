@testable import Core
import Foundation
/// Fireworks: shells that open as spheres, hang, droop and glitter out.
final class Spark {
  var x: Double
  var y: Double
  var vx: Double
  var vy: Double
  var a: Double
  var life: Double
  var col: String
  var s: Double
  var drag: Double
  var g: Double
  var tr: [Double]
  init(x: Double, y: Double, vx: Double, vy: Double, a: Double, life: Double, col: String, s: Double, drag: Double, g: Double, tr: [Double]) {
    self.x = x
    self.y = y
    self.vx = vx
    self.vy = vy
    self.a = a
    self.life = life
    self.col = col
    self.s = s
    self.drag = drag
    self.g = g
    self.tr = tr
  }
}
private final class Flash {
  var x: Double
  var y: Double
  var a: Double
  var col: String
  init(x: Double, y: Double, a: Double, col: String) {
    self.x = x
    self.y = y
    self.a = a
    self.col = col
  }
}
final class Fireworks {
  var cols: [String]
  var s: [Spark] = []
  fileprivate var f: [Flash] = []
  fileprivate var r: [BitR] = []
  var next: Double = 1.2
  init(_ cols: [String]) {
    self.cols = cols
  }
  func launch(_ w: Double, _ h: Double, _ u: Double, _ x: Double? = nil) {
    let x = x ?? (w * (0.3 + chance() * 0.62))
    self.r.push(BitR(x: x, y: h * 0.8, vy: -(228 + chance() * 40) * u, ty: h * (0.2 + chance() * 0.2), col: self.cols[floor(chance() * self.cols.len)], tr: []))
  }
  func burst(_ x: Double, _ y: Double, _ col: String, _ u: Double) {
    if self.s.len > 700 { return }
    let willow = chance() < 0.3
    let n: Double = willow ? 70.0 : 96.0
    let two = chance() < 0.6
    let c2 = self.cols[floor(chance() * self.cols.len)]
    let sp = (willow ? 140.0 : 160 + chance() * 45) * u
    self.f.push(Flash(x: x, y: y, a: 0, col: willow ? "#ffcf70" : col))
    // Even points on a sphere, seen flat: fuller at the rim, the way a real shell looks from the ground
    for i in stride(from: 0.0, to: n, by: 1) {
      let z = 1 - 2 * (i + 0.5) / n
      let q = sqrt(1 - z * z)
      let a = i * 2.39996 + chance() * 0.12
      let v = sp * (0.94 + chance() * 0.1)
      let inner = two && i % 3 == 0
      self.s.push(Spark(x: x, y: y, vx: cos(a) * q * v * (inner ? 0.5 : 1.0), vy: sin(a) * q * v * (inner ? 0.5 : 1.0), a: 0, life: (willow ? 2.0 : 1.35) + chance() * 0.6, col: willow ? "#ffc861" : inner ? c2 : col, s: 0.85 + chance() * 0.5, drag: willow ? 1.7 : 2.1, g: willow ? 34.0 : 24.0, tr: []))
    }
  }
  func step(_ dt: Double, _ w: Double, _ h: Double, _ u: Double, _ every: Double) {
    if dt == 0 { return }
    self.next -= dt
    if self.next < 0 {
      self.launch(w, h, u)
      self.next = every * (0.6 + chance() * 0.8)
    }
    for q in self.r {
      q.tr.push(q.x, q.y)
      if q.tr.len > 18 { q.tr.splice(0, 2) }
      q.y += q.vy * dt
      q.x += sin(q.y * 0.08) * 8 * u * dt
      q.vy += 62 * u * dt
      if q.y < q.ty || q.vy > -30 * u {
        self.burst(q.x, q.y, q.col, u)
        q.ty = -1
      }
    }
    self.r = self.r.filter { (q: BitR) -> Bool in return q.ty != -1 }
    for q in self.s {
      q.tr.push(q.x, q.y)
      if q.tr.len > 18 { q.tr.splice(0, 2) }
      q.a += dt
      q.x += q.vx * dt
      q.y += q.vy * dt
      let d = exp(-dt * q.drag)
      q.vx *= d
      q.vy = q.vy * d + q.g * u * dt
    }
    self.s = self.s.filter { (q: Spark) -> Bool in return q.a < q.life }
    for q in self.f { q.a += dt }
    self.f = self.f.filter { (q: Flash) -> Bool in return q.a < 0.7 }
  }
  func draw(_ c: C, _ u: Double) {
    for q in self.f {
      let e = q.a / 0.7
      glow(c, q.x, q.y, (90 + 150 * e) * u, q.col, 0.5 * (1 - e) ** 2)
    }
    c.save()
    c.globalCompositeOperation = .lighter
    c.lineCap = "round"
    c.lineJoin = "round"
    func trail(_ t: [Double], _ x: Double, _ y: Double) {
      c.beginPath()
      c.moveTo(t.get(0) ?? x, t.get(1) ?? y)
      for i in stride(from: 2.0, to: t.len, by: 2) { c.lineTo(t[i], t[i + 1]) }
      c.lineTo(x, y)
      c.stroke()
    }
    for q in self.r {
      c.strokeStyle = rgba("#ffcf8a", 0.35)
      c.lineWidth = 2.4 * u
      trail(q.tr, q.x, q.y)
      c.strokeStyle = rgba("#fff0cc", 0.85)
      c.lineWidth = 1.1 * u
      trail(q.tr.slice(-8), q.x, q.y)
    }
    for q in self.s {
      let e = q.a / q.life
      let a = min(1, (1 - e) * 1.7) * (e > 0.55 ? 0.45 + 0.55 * sin(q.a * 34 + q.x) ** 2 : 1.0)
      c.strokeStyle = q.col
      c.globalAlpha = a * 0.75
      c.lineWidth = 1.9 * q.s * u
      trail(q.tr, q.x, q.y)
      c.globalAlpha = a
      c.fillStyle = e < 0.1 ? "#fff6e0" : q.col
      circle(c, q.x, q.y, 1.4 * q.s * u * (1 - e * 0.35))
      c.fill()
    }
    c.restore()
  }
}
/// A drooping string of small bulbs.
func bulbs(_ c: C, _ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, _ sag: Double, _ n: Double, _ cols: [String], _ t: Double, _ u: Double, _ on: Double, _ wire: String = "#3a3050", _ size: Double = 1.9) {
  func at(_ q: Double) -> [Double] { [lerp(x0, x1, q), lerp(y0, y1, q) + 4 * q * (1 - q) * sag] }
  c.strokeStyle = rgba(wire, 0.8)
  c.lineWidth = u
  c.beginPath()
  for i in stride(from: 0.0, through: 20, by: 1) {
    let got1 = at(i / 20)
    let x = got1[0]
    let y = got1[1]
    if i != 0 { c.lineTo(x, y) } else { c.moveTo(x, y) }
  }
  c.stroke()
  for i in stride(from: 0.0, to: n, by: 1) {
    let got2 = at((i + 0.5) / n)
    let x = got2[0]
    let y = got2[1]
    let col = cols[i % cols.len]
    let b = 0.72 + 0.28 * sin(t * 2.2 + i * 1.9)
    if on > 0.05 { glow(c, x, y + 2 * u, size * 5.2 * u, col, 0.5 * on * b) }
    c.fillStyle = mix(col, "#ffffff", 0.55 * on * b)
    circle(c, x, y + 2 * u, size * u)
    c.fill()
  }
}
// ── Small things kept together ──
private final class BitR {
  var x: Double
  var y: Double
  var vy: Double
  var ty: Double
  var col: String
  var tr: [Double]
  init(x: Double, y: Double, vy: Double, ty: Double, col: String, tr: [Double]) {
    self.x = x
    self.y = y
    self.vy = vy
    self.ty = ty
    self.col = col
    self.tr = tr
  }
}
