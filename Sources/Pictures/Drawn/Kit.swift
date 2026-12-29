@testable import Core
import Foundation
func lerp(_ a: Double, _ b: Double, _ t: Double) -> Double { a + (b - a) * t }
func smooth(_ a: Double, _ b: Double, _ x: Double) -> Double {
  let t = clamp((x - a) / (b - a))
  return t * t * (3 - 2 * t)
}
func outBack(_ t: Double, _ s: Double = 1.4) -> Double {
  let u = t - 1
  return 1 + (s + 1) * u * u * u + s * u * u
}
func outCubic(_ t: Double) -> Double { 1 - (1 - t) ** 3 }
// ── Shapes ──
func circle(_ c: C, _ x: Double, _ y: Double, _ r: Double) {
  c.beginPath()
  c.arc(x, y, max(0, r), 0, TAU)
}
func ell(_ c: C, _ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ rot: Double = 0) {
  c.beginPath()
  c.ellipse(x, y, max(0, rx), max(0, ry), rot, 0, TAU)
}
func rr(_ c: C, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double) {
  c.beginPath()
  c.roundRect(x, y, w, h, min(r, w / 2, h / 2))
}
/// Smooth closed or open curve through points.
func curve(_ c: C, _ p: [[Double]], _ close: Bool = false, _ move: Bool = true) {
  let n = p.len
  if move {
    c.beginPath()
    c.moveTo(p[0][0], p[0][1])
  }
  for i in stride(from: 0.0, to: (close ? n : n - 1), by: 1) {
    let a = p[(i - 1 + n) % n]
    let b = p[i % n]
    let d = p[(i + 1) % n]
    let e = p[(i + 2) % n]
    let A: [Double] = !close && i == 0 ? b : a
    let E: [Double] = !close && i == n - 2 ? d : e
    c.bezierCurveTo(b[0] + (d[0] - A[0]) / 6, b[1] + (d[1] - A[1]) / 6, d[0] - (E[0] - b[0]) / 6, d[1] - (E[1] - b[1]) / 6, d[0], d[1])
  }
  if close { c.closePath() }
}
/// Height function made of a few sine waves: natural, seamless, cheap.
func wave(_ seed: Double, _ amp: Double, _ len: Double) -> (Double) -> Double {
  let r: () -> Double = rng(seed)
  let a: [Double] = [r() * 9, r() * 9, r() * 9]
  return { (x: Double) -> Double in return amp * (0.6 * sin(x / len * TAU + a[0]) + 0.28 * sin(x / len * TAU * 2.13 + a[1]) + 0.12 * sin(x / len * TAU * 4.7 + a[2])) }
}
func hill(_ c: C, _ w: Double, _ h: Double, _ y: @escaping (Double) -> Double, _ fill: Paint) {
  c.beginPath()
  c.moveTo(-60, h + 60)
  for x in stride(from: -60.0, through: w + 60, by: 6) { c.lineTo(x, y(x)) }
  c.lineTo(w + 60, h + 60)
  c.closePath()
  c.fillStyle = fill
  c.fill()
}
func sky(_ c: C, _ w: Double, _ h: Double, _ stops: [String], _ to: Double = 1) {
  c.fillStyle = lg(c, 0, -30, 0, h * to, all: stops)
  c.fillRect(-60, -60, w + 120, h + 120)
}
func rays(_ c: C, _ x: Double, _ y: Double, _ r: Double, _ color: String, _ a: Double, _ t: Double, _ n: Double = 14) {
  c.save()
  c.translate(x, y)
  c.rotate(t * 0.012)
  c.globalAlpha *= a
  c.fillStyle = rg(c, 0, 0, r, stop(0, rgba(color, 0.55)), stop(0.5, rgba(color, 0.16)), stop(1, rgba(color, 0)))
  for i in stride(from: 0.0, to: n, by: 1) {
    let k = i / n * TAU
    let wd = (i % 2 != 0 ? 0.055 : 0.1) * (1 + 0.15 * sin(t * 0.3 + i * 2))
    c.beginPath()
    c.moveTo(0, 0)
    c.lineTo(cos(k - wd) * r, sin(k - wd) * r)
    c.lineTo(cos(k + wd) * r, sin(k + wd) * r)
    c.fill()
  }
  c.restore()
}
/// 0 to 1 as a new picture arrives: the sun or moon comes up last, so a crossfade never shows it as a dark disc.
final class Arrive {
  var k: Double
  init(k: Double) {
    self.k = k
  }
}
let arrive: Arrive = Arrive(k: 1)
func sun(_ c: C, _ x: Double, _ y: Double, _ r: Double, _ core: String, _ edge: String, _ halo: String, _ t: Double, _ ray: Double = 0.5) {
  var y = y
  if arrive.k <= 0.01 { return }
  c.save()
  c.globalAlpha *= arrive.k
  y += (1 - arrive.k) * r * 1.6
  glow(c, x, y, r * 6, halo, 0.5)
  if ray != 0 { rays(c, x, y, r * 11, halo, ray, t) }
  circle(c, x, y, r)
  c.fillStyle = rg(c, x - r * 0.25, y - r * 0.3, r * 1.3, core, edge)
  c.fill()
  c.restore()
}
func moon(_ c: C, _ x: Double, _ y: Double, _ r: Double, _ phase: Double, _ tint: String = "#fdf6dc", _ halo: String = "#cfd8ff", _ back: String = "#26305a") {
  var y = y
  if arrive.k <= 0.01 { return }
  c.save()
  c.globalAlpha *= arrive.k
  y += (1 - arrive.k) * r * 1.6
  glow(c, x, y, r * 6, halo, 0.3)
  glow(c, x, y, r * 2.4, tint, 0.28)
  var p = phase
  let lit = (1 - cos(p * TAU)) / 2
  if lit < 0.1 { p = p < 0.5 ? 0.103 : 0.897 }
  c.save()
  circle(c, x, y, r)
  c.fillStyle = rgba(back, 0.55)
  c.fill()
  c.clip()
  let k = cos(p * TAU)
  let right = p < 0.5
  c.beginPath()
  c.arc(x, y, r, -Double.pi / 2, Double.pi / 2, !right)
  c.ellipse(x, y, abs(k) * r, r, 0, Double.pi / 2, -Double.pi / 2, right ? k > 0 : k < 0)
  c.closePath()
  c.fillStyle = rg(c, x - r * 0.2, y - r * 0.3, r * 1.5, "#fffdf3", tint)
  c.fill()
  c.clip()
  c.fillStyle = "rgba(180,170,140,0.2)"
  for q1 in [[-0.35, -0.25, 0.22], [0.25, 0.1, 0.28], [-0.1, 0.45, 0.17], [0.4, -0.45, 0.13], [-0.55, 0.25, 0.1]] {
    let a = q1[0]
    let b = q1[1]
    let s = q1[2]
    circle(c, x + a * r, y + b * r, s * r)
    c.fill()
  }
  c.restore()
  c.restore()
}
final class Twinkle {
  var x: Double
  var y: Double
  var r: Double
  var p: Double
  var s: Double
  init(x: Double, y: Double, r: Double, p: Double, s: Double) {
    self.x = x
    self.y = y
    self.r = r
    self.p = p
    self.s = s
  }
}
func stars(_ r: @escaping () -> Double, _ n: Double, _ w: Double, _ h: Double) -> [Twinkle] {
  return made(n) { (_: Double) -> Twinkle in return (Twinkle(x: r() * w, y: r() ** 1.3 * h, r: 0.45 + r() ** 3 * 1.35, p: r() * TAU, s: 0.5 + r() * 1.6)) }
}
func drawStars(_ c: C, _ s: [Twinkle], _ t: Double, _ a: Double = 1, _ col: String = "#fffaf0") {
  c.fillStyle = col
  let g = c.globalAlpha
  for k in s {
    c.globalAlpha = g * a * (0.45 + 0.5 * (0.5 + 0.5 * sin(t * k.s + k.p)))
    c.beginPath()
    c.arc(k.x, k.y, k.r, 0, TAU)
    c.fill()
  }
  c.globalAlpha = g
}
/// A soft layered cloud, prerendered.
func cloud(_ seed: Double, _ w: Double, _ top: String, _ bot: String, _ flat: Double = 0.75, _ dpr: Double = 2) -> Pic {
  let r: () -> Double = rng(seed)
  let h = w * 0.46
  let k = canvas(w * dpr, h * dpr)
  let c = k.c
  c.scale(dpr, dpr)
  let n = 7 + floor(r() * 4)
  var ps: [[Double]] = []
  for i in stride(from: 0.0, to: n, by: 1) {
    let u = (i + 0.5) / n
    let e = sin(u * Double.pi)
    let q = w * (0.055 + e * 0.105 * (0.7 + r() * 0.5))
    ps.push([w * (0.13 + 0.74 * u), max(q + 3, h * (flat - 0.08 - e * 0.2 * (0.5 + r() * 0.9))), q])
  }
  c.beginPath()
  for q2 in ps {
    let x = q2[0]
    let y = q2[1]
    let q = q2[2]
    c.moveTo(x + q, y)
    c.arc(x, y, q, 0, TAU)
  }
  c.roundRect(w * 0.08, h * (flat - 0.2), w * 0.84, h * 0.22, h * 0.11)
  c.fillStyle = lg(c, 0, h * 0.08, 0, h * flat, top, bot)
  c.fill()
  c.globalCompositeOperation = .atop
  for q3 in ps {
    let x = q3[0]
    let y = q3[1]
    let q = q3[2]
    c.fillStyle = rg(c, x - q * 0.3, y - q * 0.45, q * 1.1, rgba("#ffffff", 0.5), rgba("#ffffff", 0))
    c.fillRect(0, 0, w, h)
  }
  return k
}
final class Drift {
  var img: Pic
  var w: Double
  var x: Double
  var y: Double
  var v: Double
  var a: Double
  init(img: Pic, w: Double, x: Double, y: Double, v: Double, a: Double) {
    self.img = img
    self.w = w
    self.x = x
    self.y = y
    self.v = v
    self.a = a
  }
}
func drawDrift(_ c: C, _ d: [Drift], _ t: Double, _ W: Double, _ off: Double = 0) {
  for k in d {
    let h = k.w * 0.46
    let span = W + k.w + 80
    let x = ((k.x + t * k.v) % span + span) % span - k.w - 40
    let g = c.globalAlpha
    c.globalAlpha = g * k.a
    c.drawImage(k.img, x + off, k.y, k.w, h)
    c.globalAlpha = g
  }
}
func birds(_ c: C, _ x: Double, _ y: Double, _ t: Double, _ col: String, _ n: Double = 5, _ s: Double = 1) {
  c.strokeStyle = col
  c.lineWidth = 1.5 * s
  c.lineCap = "round"
  for i in stride(from: 0.0, to: n, by: 1) {
    let a = (i % 2 != 0 ? 1.0 : -1.0) * ceil(i / 2)
    let bx = x + a * 13 * s + sin(t * 0.7 + i) * 2
    let by = y + abs(a) * 6 * s + sin(t * 0.9 + i * 2) * 2
    let f = sin(t * 6 + i * 1.3) * 3.2 * s
    c.beginPath()
    c.moveTo(bx - 6 * s, by - f)
    c.quadraticCurveTo(bx - 2.5 * s, by - 2 * s, bx, by)
    c.quadraticCurveTo(bx + 2.5 * s, by - 2 * s, bx + 6 * s, by - f)
    c.stroke()
  }
}
func grass(_ c: C, _ r: @escaping () -> Double, _ w: Double, _ y: @escaping (Double) -> Double, _ n: Double, _ col: String, _ h0: Double = 9, _ a: Double = 0.7) {
  c.strokeStyle = col
  c.lineCap = "round"
  let g = c.globalAlpha
  for i in stride(from: 0.0, to: n, by: 1) {
    let x = r() * (w + 40) - 20
    let b = y(x) + r() * 60 + 4
    let k = 3 + floor(r() * 3)
    c.globalAlpha = g * a * (0.4 + r() * 0.6)
    c.lineWidth = 1 + r() * 0.8
    for j in stride(from: 0.0, to: k, by: 1) {
      let l = h0 * (0.6 + r() * 0.8)
      let d = (j - (k - 1) / 2) * 3
      c.beginPath()
      c.moveTo(x + d * 0.4, b)
      c.quadraticCurveTo(x + d * 0.6, b - l * 0.6, x + d * 1.8, b - l)
      c.stroke()
    }
  }
  c.globalAlpha = g
}
func palm(_ c: C, _ x: Double, _ y: Double, _ h: Double, _ lean: Double, _ sway: Double, _ trunk: String, _ leaf: String, _ leaf2: String, _ nuts: Bool = true) {
  let tx = x + lean
  let ty = y - h
  let mx = x + lean * 0.25
  let my = y - h * 0.55
  let w0 = h * 0.035
  c.beginPath()
  c.moveTo(x - w0, y)
  c.quadraticCurveTo(mx - w0 * 0.7, my, tx - w0 * 0.4, ty)
  c.lineTo(tx + w0 * 0.4, ty)
  c.quadraticCurveTo(mx + w0 * 0.8, my, x + w0 * 1.3, y)
  c.closePath()
  c.fillStyle = trunk
  c.fill()
  let fr: [Double] = [-2.9, -2.45, -2.0, -1.45, -1.05, -0.6, -0.15, 0.25, 3.0, 3.4]
  let L = h * 0.46
  fr.forEachI { (a0: Double, i: Double) -> Void in
    let a = a0 + sway * (0.7 + 0.3 * sin(i * 2.1))
    let l = L * (0.82 + 0.2 * sin(i * 3.7))
    let ex = tx + cos(a) * l
    let ey = ty + sin(a) * l * 0.62 + l * 0.42
    let qx = tx + cos(a) * l * 0.55
    let qy = ty + sin(a) * l * 0.75 - l * 0.08
    c.strokeStyle = i % 2 != 0 ? leaf : leaf2
    c.lineCap = "round"
    c.lineWidth = max(1, h * 0.009)
    c.beginPath()
    c.moveTo(tx, ty)
    c.quadraticCurveTo(qx, qy, ex, ey)
    c.stroke()
    c.lineWidth = max(0.9, h * 0.0085)
    c.beginPath()
    for k in stride(from: 1.0, to: 15, by: 1) {
      let u = k / 15
      let v = 1 - u
      let bx = v * v * tx + 2 * v * u * qx + u * u * ex
      let by = v * v * ty + 2 * v * u * qy + u * u * ey
      let len = l * 0.27 * sin(Double.pi * (0.18 + u * 0.78))
      let dx = 2 * v * (qx - tx) + 2 * u * (ex - qx)
      let dy = 2 * v * (qy - ty) + 2 * u * (ey - qy)
      let m = or(hypot(dx, dy), 1)
      let ux = dx / m
      let uy = dy / m
      for s in [-1.0, 1.0] {
        c.moveTo(bx, by)
        c.quadraticCurveTo(bx + ux * len * 0.4 - uy * s * len * 0.5, by + uy * len * 0.4 + ux * s * len * 0.5 + len * 0.1, bx + ux * len * 0.55 - uy * s * len * 0.75, by + uy * len * 0.5 + ux * s * len * 0.6 + len * 0.42)
      }
    }
    c.stroke()
  }
  if nuts {
    c.fillStyle = mix(leaf, "#7a5a2a", 0.55)
    for q4 in [[-3.0, 4.0], [3.0, 5.0], [0.0, 7.0]] {
      let a = q4[0]
      let b = q4[1]
      circle(c, tx + a * h * 0.007, ty + b * h * 0.007, h * 0.02)
      c.fill()
    }
  }
}
func pine(_ c: C, _ x: Double, _ y: Double, _ h: Double, _ col: String, _ col2: String) {
  let w = h * 0.42
  c.fillStyle = mix(col, "#2a1a14", 0.4)
  c.fillRect(x - h * 0.02, y - h * 0.12, h * 0.04, h * 0.13)
  for i in stride(from: 0.0, to: 4, by: 1) {
    let yy = y - h * 0.08 - i * h * 0.2
    let ww = w * (1 - i * 0.2)
    c.beginPath()
    c.moveTo(x, yy - h * 0.36)
    c.quadraticCurveTo(x + ww * 0.2, yy - h * 0.1, x + ww * 0.5, yy)
    c.quadraticCurveTo(x, yy + h * 0.05, x - ww * 0.5, yy)
    c.quadraticCurveTo(x - ww * 0.2, yy - h * 0.1, x, yy - h * 0.36)
    c.fillStyle = lg(c, x - ww / 2, 0, x + ww / 2, 0, col2, col)
    c.fill()
  }
}
/// Round leafy tree built from clusters.
func tree(_ c: C, _ r: @escaping () -> Double, _ x: Double, _ y: Double, _ s: Double, _ trunk: String, _ cols: [String], _ dots: String? = nil) {
  c.fillStyle = trunk
  c.beginPath()
  c.moveTo(x - s * 0.05, y)
  c.quadraticCurveTo(x - s * 0.02, y - s * 0.3, x - s * 0.14, y - s * 0.55)
  c.lineTo(x - s * 0.09, y - s * 0.56)
  c.quadraticCurveTo(x, y - s * 0.38, x + s * 0.02, y - s * 0.4)
  c.quadraticCurveTo(x + s * 0.06, y - s * 0.45, x + s * 0.15, y - s * 0.6)
  c.lineTo(x + s * 0.18, y - s * 0.57)
  c.quadraticCurveTo(x + s * 0.03, y - s * 0.25, x + s * 0.07, y)
  c.fill()
  for l in stride(from: 0.0, to: cols.len, by: 1) {
    for i in stride(from: 0.0, to: 11, by: 1) {
      let a = r() * TAU
      let d = sqrt(r()) * s * (0.36 - l * 0.05)
      let px = x + cos(a) * d * 1.25
      let py = y - s * 0.72 + sin(a) * d * 0.72 - l * s * 0.05
      circle(c, px, py, s * (0.13 + r() * 0.08) * (1 - l * 0.13))
      c.fillStyle = cols[l]
      c.fill()
    }
  }
  if !(dots ?? "").isEmpty {
    for i in stride(from: 0.0, to: 46, by: 1) {
      let a = r() * TAU
      let d = sqrt(r()) * s * 0.42
      circle(c, x + cos(a) * d * 1.2, y - s * 0.75 + sin(a) * d * 0.7, s * (0.012 + r() * 0.02))
      c.fillStyle = i % 4 != 0 ? dots! : mix(dots!, "#ffffff", 0.35)
      c.fill()
    }
  }
}
final class Puff {
  var x: Double
  var y: Double
  var vx: Double
  var vy: Double
  var r: Double
  var a: Double
  var age: Double
  var life: Double
  var col: String
  init(x: Double, y: Double, vx: Double, vy: Double, r: Double, a: Double, age: Double = 0, life: Double, col: String) {
    self.x = x
    self.y = y
    self.vx = vx
    self.vy = vy
    self.r = r
    self.a = a
    self.age = age
    self.life = life
    self.col = col
  }
}
final class Puffs {
  var p: [Puff] = []
  func add(_ o: Puff) { if self.p.len < 260 { self.p.push(o) } }
  func step(_ dt: Double) {
    for q in self.p {
      q.age += dt
      q.x += q.vx * dt
      q.y += q.vy * dt
      q.vx *= 1 - 0.35 * dt
      q.vy *= 1 - 0.25 * dt
    }
    self.p = self.p.filter { (q: Puff) -> Bool in return q.age < q.life }
  }
  func draw(_ c: C, _ grow: Double = 3, _ add: Bool = false) {
    for q in self.p {
      let u = q.age / q.life
      glow(c, q.x, q.y, q.r * (1 + u * grow), q.col, q.a * sin(Double.pi * min(1, u * 1.1 + 0.08)), add)
    }
  }
}
/// Little lights wandering in the dark.
func fireflies(_ c: C, _ r: [Double], _ t: Double, _ w: Double, _ y0: Double, _ y1: Double, _ col: String = "#ffe48a", _ a: Double = 1) {
  for i in stride(from: 0.0, to: r.len, by: 1) {
    let k = r[i]
    let x = (k * 7919 % 1) * w + sin(t * (0.2 + k * 0.3) + i) * 40
    let y = lerp(y0, y1, k * 104729 % 1) + sin(t * (0.3 + k * 0.4) + i * 2.3) * 16
    let b = max(0, sin(t * (0.8 + k) + i * 1.7)) ** 2
    glow(c, x, y, 11, col, a * b * 0.75)
    glow(c, x, y, 3.4, "#fffbe0", a * b)
  }
}
// ── What a scene is ──
final class Item {
  var id: String
  var label: String
  var sub: String
  var done: Bool
  var k: Double
  var v: Double
  var pop: Double
  var x: Double
  var y: Double
  var r: Double
  var hover: Double
  init(id: String, label: String, sub: String, done: Bool, k: Double, v: Double, pop: Double, x: Double, y: Double, r: Double, hover: Double) {
    self.id = id
    self.label = label
    self.sub = sub
    self.done = done
    self.k = k
    self.v = v
    self.pop = pop
    self.x = x
    self.y = y
    self.r = r
    self.hover = hover
  }
}
final class Frame {
  var c: C
  var t: Double
  var dt: Double
  var w: Double
  var h: Double
  var u: Double
  var px: Double
  var py: Double
  var mx: Double
  var my: Double
  var inside: Bool
  var items: [Item]
  var fin: Double
  var finT: Double
  var calm: Bool
  var phase: Double
  init(c: C, t: Double, dt: Double, w: Double, h: Double, u: Double, px: Double, py: Double, mx: Double, my: Double, inside: Bool, items: [Item], fin: Double, finT: Double, calm: Bool, phase: Double) {
    self.c = c
    self.t = t
    self.dt = dt
    self.w = w
    self.h = h
    self.u = u
    self.px = px
    self.py = py
    self.mx = mx
    self.my = my
    self.inside = inside
    self.items = items
    self.fin = fin
    self.finT = finT
    self.calm = calm
    self.phase = phase
  }
}
final class Layer {
  var depth: Double
  var img: Pic
  init(depth: Double, img: Pic) {
    self.depth = depth
    self.img = img
  }
}
final class Kit {
  var w: Double
  var h: Double
  var u: Double
  var tod: String
  var r: () -> Double
  var dpr: Double
  var layer: (Double, @escaping (C) -> Void) -> Layer
  var phase: Double
  init(w: Double, h: Double, u: Double, tod: String, r: @escaping () -> Double, dpr: Double, layer: @escaping (Double, @escaping (C) -> Void) -> Layer, phase: Double) {
    self.w = w
    self.h = h
    self.u = u
    self.tod = tod
    self.r = r
    self.dpr = dpr
    self.layer = layer
    self.phase = phase
  }
}
final class Runtime {
  var draw: (Frame) -> Void
  var click: ((Double, Double) -> Void)?
  var dispose: (() -> Void)?
  init(draw: @escaping (Frame) -> Void, click: ((Double, Double) -> Void)? = nil, dispose: (() -> Void)? = nil) {
    self.draw = draw
    self.click = click
    self.dispose = dispose
  }
}
final class Scene {
  var id: String
  var name: String
  var place: String
  var noun: [String]
  var verb: String
  var finale: String
  var hue: Double
  var accent: Double
  var ink: [String: String]
  var make: (Kit) -> Runtime
  init(id: String, name: String, place: String, noun: [String], verb: String, finale: String, hue: Double, accent: Double, ink: [String: String], make: @escaping (Kit) -> Runtime) {
    self.id = id
    self.name = name
    self.place = place
    self.noun = noun
    self.verb = verb
    self.finale = finale
    self.hue = hue
    self.accent = accent
    self.ink = ink
    self.make = make
  }
}
let PAD = 28.0
/// Draws a cached layer, shifted a little with the pointer for depth.
func blit(_ f: Frame, _ l: Layer, _ dx: Double = 0, _ dy: Double = 0) {
  f.c.drawImage(l.img, -PAD - f.px * l.depth + dx, -PAD - f.py * l.depth * 0.4 + dy, f.w + PAD * 2, f.h + PAD * 2)
}
/// Even x-positions for n items across a range, nudged so rows look planted, not ruled.
func spread(_ n: Double, _ a: Double, _ b: Double, _ seed: Double = 5) -> [Double] {
  let r: () -> Double = rng(seed)
  return made(n) { (i: Double) -> Double in
    let s = (b - a) / max(1, n)
    return a + s * (i + 0.5) + (r() - 0.5) * s * 0.35
  }
}
