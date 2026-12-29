@testable import Core
import Foundation
// Made by bits.cjs from the older app's widgets.
/// A krishnachura that grows with every level: seed, sprout, sapling, leaf, bud, and at last all red.
func paintTree(_ c: C, _ w: Double, _ h: Double, _ t: Double, _ lv: Double, _ dark: Bool) {
  let gy = h * 0.87
  let g = clamp((lv - 1) / 14)
  let cx = w / 2
  let sky = lg(c, 0, 0, 0, h, stop(nil, dark ? "#2b2f66" : "#cfe8fb"), stop(0.7, dark ? "#5a4d86" : "#fdeee0"), stop(nil, dark ? "#7a5f92" : "#ffe6c9"))
  c.fillStyle = sky
  c.fillRect(0, 0, w, h)
  glow(c, w * 0.8, h * 0.2, 60, dark ? "#dfe4ff" : "#fff3c0", 0.6)
  circle(c, w * 0.8, h * 0.2, 11)
  c.fillStyle = dark ? "#f2f0dc" : "#ffd970"
  c.fill()
  c.fillStyle = dark ? "#3a4478" : "#a9d3b0"
  c.beginPath()
  c.moveTo(0, h)
  c.lineTo(0, gy - 16)
  c.quadraticCurveTo(w * 0.3, gy - 42, w * 0.62, gy - 14)
  c.quadraticCurveTo(w * 0.85, gy - 32, w, gy - 20)
  c.lineTo(w, h)
  c.fill()
  c.fillStyle = lg(c, 0, gy - 8, 0, h, dark ? "#2f5a58" : "#7cc079", dark ? "#1d3d47" : "#4c9a63")
  c.beginPath()
  c.moveTo(0, h)
  c.lineTo(0, gy + 2)
  c.quadraticCurveTo(w / 2, gy - 14, w, gy + 2)
  c.lineTo(w, h)
  c.fill()
  ell(c, cx, gy + 3, lerp(12, 74, g), lerp(3, 8, g))
  c.fillStyle = "rgba(20,30,50,.2)"
  c.fill()
  let bark: String = dark ? "#3d2f4c" : "#7a5442"
  let leaf: [String] = dark ? ["#2f7a62", "#469670", "#24604f"] : ["#4fae5f", "#83cb66", "#2f8a50"]
  let red: [String] = ["#ff5a36", "#e83a2c", "#ff8a4a"]
  if lv < 2 {
    ell(c, cx, gy - 1, 15, 6)
    c.fillStyle = "#7d5338"
    c.fill()
    ell(c, cx, gy - 7, 6.5, 8.5, 0.3)
    c.fillStyle = "#a3643a"
    c.fill()
    ell(c, cx - 2, gy - 9, 1.8, 3.4, 0.3)
    c.fillStyle = "rgba(255,235,200,.6)"
    c.fill()
    return
  }
  if lv < 5 {
    let H = lerp(30, 88, (lv - 2) / 2.6)
    let sw = sin(t * 1.2) * 3
    c.strokeStyle = dark ? "#4f9a6c" : "#5a9c52"
    c.lineWidth = 3.6
    c.lineCap = "round"
    c.beginPath()
    c.moveTo(cx, gy)
    c.quadraticCurveTo(cx + 2, gy - H * 0.6, cx + sw, gy - H)
    c.stroke()
    for i in stride(from: 0.0, to: lv * 2, by: 1) {
      let q = 1 - i / (lv * 2) * 0.72
      let d: Double = i % 2 != 0 ? 1.0 : -1.0
      let x = cx + sw * q
      let y = gy - H * q
      let l = lerp(13, 27, q) * (lv / 3.4)
      let a = d * (0.5 + sin(t * 1.4 + i) * 0.06)
      c.save()
      c.translate(x, y)
      c.rotate(a - (d < 0 ? 0.0 : 0.0))
      c.beginPath()
      c.moveTo(0, 0)
      c.quadraticCurveTo(d * l * 0.5, -l * 0.46, d * l, -l * 0.12)
      c.quadraticCurveTo(d * l * 0.5, l * 0.26, 0, 0)
      c.fillStyle = leaf[i % 3]
      c.fill()
      c.restore()
    }
    return
  }
  let r: () -> Double = rng(77)
  var tips: [[Double]] = []
  let depth = 5 + rnd(g * 2)
  let L0 = lerp(h * 0.17, h * 0.212, g)
  let W0 = lerp(7, 15, g)
  c.strokeStyle = bark
  c.lineCap = "round"
  func br(_ x: Double, _ y: Double, _ a: Double, _ l: Double, _ wd: Double, _ k: Double) {
    let sw = sin(t * 0.9 + k * 0.7 + x * 0.01) * 0.012 * (depth - k + 1)
    let x2 = x + cos(a + sw) * l
    let y2 = y + sin(a + sw) * l
    c.lineWidth = wd
    c.beginPath()
    c.moveTo(x, y)
    c.quadraticCurveTo((x + x2) / 2 + sin(a) * l * 0.08, (y + y2) / 2, x2, y2)
    c.stroke()
    if k <= 1 {
      tips.push([x2, y2, r()])
      return
    }
    if k <= 3 { tips.push([x2, y2, r()]) }
    let n: Double = k > depth - 2 ? 2.0 : r() < 0.34 ? 3.0 : 2.0
    for i in stride(from: 0.0, to: n, by: 1) {
      let s = (i - (n - 1) / 2) * (0.62 + r() * 0.34)
      br(x2, y2, a + s + (r() - 0.5) * 0.22 + (a < -Double.pi / 2 ? -0.05 : 0.05), l * (0.7 + r() * 0.13), wd * 0.64, k - 1)
    }
  }
  br(cx, gy, -Double.pi / 2, L0, W0, depth)
  let bl = clamp((lv - 8) / 8)
  let s = lerp(6.5, 9, g)
  tips.forEachI { (p0: [Double], i: Double) -> Void in
    let x = p0[0]
    let y = p0[1]
    let q = p0[2]
    ell(c, x, y, s * (1 + q * 0.5), s * 0.72 * (1 + q * 0.5), q * 3)
    c.fillStyle = rgba(leaf[i % 3], 0.92)
    c.fill()
  }
  tips.forEachI { (p0: [Double], i: Double) -> Void in
    let x = p0[0]
    let y = p0[1]
    let q = p0[2]
    if q < bl * 0.96 {
      let z: Double = lv < 12 ? 2.6 : lerp(4, 7, q)
      for k in stride(from: 0.0, to: (lv < 12 ? 1.0 : 3.0), by: 1) {
        circle(c, x + cos(i + k * 2.1) * z, y + sin(i * 1.7 + k * 2.1) * z * 0.7 - 2, z * 0.8)
        c.fillStyle = mix(red[(i + k) % 3], dark ? "#40204a" : "#ffffff", dark ? 0.18 : 0.0)
        c.fill()
      }
    }
  }
  if lv >= 9 {
    for i in stride(from: 0.0, to: 9, by: 1) {
      let q = i * 0.618 % 1
      let a = (t * (0.07 + q * 0.05) + q) % 1
      ell(c, cx + (q - 0.5) * w * 0.6 + sin(t + i) * 14, lerp(h * 0.3, gy + 4, a), 3.2, 1.8, t + i)
      c.fillStyle = rgba(red[i % 3], sin(a * Double.pi))
      c.fill()
    }
  }
}
private final class Splash {
  var x: Double
  var y: Double
  var vx: Double
  var vy: Double
  var a: Double
  init(x: Double, y: Double, vx: Double, vy: Double, a: Double) {
    self.x = x
    self.y = y
    self.vx = vx
    self.vy = vy
    self.a = a
  }
}
private final class Fizz {
  var x: Double
  var y: Double
  var r: Double
  var s: Double
  init(x: Double, y: Double, r: Double, s: Double) {
    self.x = x
    self.y = y
    self.r = r
    self.s = s
  }
}
/// What the glass remembers between frames.
final class Glassful {
  var k: Double = 0.0
  var v: Double = 0.0
  var amp: Double = 0.0
  var pour: Double = 0.0
  var add: Bool = false
  var done: Double = 0.0
  var y0: Double = 0.0
  var y1: Double = 0.0
  fileprivate var drops: [Splash] = []
  fileprivate var bub: [Fizz] = []
}
/// Room above the glass, over the card's heading, for the jug to tip in.
let TOP = 56.0
/// A brass jug; the origin is the lip it pours from.
private func jug(_ c: C, _ s: Double, _ tilt: Double) {
  c.save()
  c.scale(s, s)
  c.rotate(tilt)
  c.translate(4, 8)
  let g = lg(c, 0, 0, 78, 0, "#f7dc8f", stop(0.35, "#d9a441"), stop(0.7, "#b57a2b"), "#8c5a22")
  c.strokeStyle = g
  c.lineWidth = 7
  c.lineCap = "round"
  c.beginPath()
  c.moveTo(64, 0)
  c.bezierCurveTo(98, -4, 98, 52, 70, 50)
  c.stroke()
  c.beginPath()
  c.moveTo(-6, -8)
  c.quadraticCurveTo(12, -2, 22, 0)
  c.lineTo(62, -4)
  c.quadraticCurveTo(58, 12, 62, 20)
  c.bezierCurveTo(88, 36, 84, 82, 58, 88)
  c.lineTo(26, 88)
  c.bezierCurveTo(-2, 82, -4, 36, 20, 20)
  c.quadraticCurveTo(16, 8, -6, -8)
  c.closePath()
  c.fillStyle = g
  c.fill()
  c.strokeStyle = "rgba(110,66,20,.5)"
  c.lineWidth = 1.6
  for y in [22.0, 44.0, 66.0] {
    c.beginPath()
    c.moveTo(y == 22 ? 21.0 : 6.0, y)
    c.quadraticCurveTo(42, y + 7, y == 22 ? 62.0 : 79.0, y)
    c.stroke()
  }
  c.fillStyle = "rgba(255,250,220,.5)"
  ell(c, 20, 52, 4, 17, 0.12)
  c.fill()
  rr(c, 22, 86, 40, 7, 3)
  c.fillStyle = "#a56c26"
  c.fill()
  c.restore()
}
func paintWater(_ c: C, _ w: Double, _ full_h: Double, _ t: Double, _ dt: Double, _ calm: Bool, _ dark: Bool, _ s: Glassful, _ n: Double, _ goal: Double) {
  let h = full_h - TOP
  c.save()
  c.translate(0, TOP)
  let tgt = min(1.04, n / goal)
  let full = n >= goal
  if calm {
    s.k = tgt
    s.done = Number(full)
    s.pour = 0
    s.drops = []
    s.bub = []
  }
  do {
    var i = 0.0
    while i < 2 && dt != 0 {
      defer { i += 1 }
      let q = dt / 2
      s.v += ((tgt - s.k) * 62 - s.v * 9.5) * q
      s.k += s.v * q
    }
  }
  s.amp = max(0, s.amp - dt * 1.5) + (abs(s.v) > 0.02 ? abs(s.v) * dt * 7 : 0.0)
  s.amp = min(1.5, s.amp)
  s.done += (Number(full) - s.done) * min(1, dt * 5)
  s.pour = max(0, s.pour - dt / 1.15)
  let cx = w * 0.5
  let H = min(h * 0.76, w * 0.7)  // in a tall card the glass keeps its shape and sits in the middle
  let y1 = h * 0.95 - (h * 0.76 - H) / 2
  let y0 = y1 - H
  let T = min(w * 0.23, H * 0.4)
  let B = T * 0.74
  s.y0 = y0 + H * 0.1
  s.y1 = y1 - 9
  func side(_ y: Double) -> Double { lerp(B, T, (y1 - y) / H) }
  let ly = lerp(y1 - 9, y0 + H * 0.12, clamp(s.k, 0, 1.03))
  func wv(_ x: Double, _ p: Double = 0) -> Double { sin(x * 0.045 + t * 2.2 + p) * (1.5 + s.amp * 5) + sin(x * 0.09 - t * 3.1 + p) * (0.7 + s.amp * 2.6) }
  c.fillStyle = rgba(dark ? "#0b0a22" : "#5a4a8a", dark ? 0.35 : 0.13)
  ell(c, cx, y1 + 2, B * 1.35, 7)
  c.fill()
  if s.k > 0.02 {
    c.save()
    c.translate(cx + 14, y1 + 3)
    c.scale(1, 0.18)
    glow(c, 0, 0, B * 1.9, "#7fd0ff", 0.36)
    c.restore()
  }
  func cup(_ p: Double = 0) {
    c.beginPath()
    c.moveTo(cx - T + p, y0 + p)
    c.lineTo(cx - B + p, y1 - 10)
    c.quadraticCurveTo(cx - B + p + 1, y1 - p, cx - B + 11, y1 - p)
    c.lineTo(cx + B - 11, y1 - p)
    c.quadraticCurveTo(cx + B - p - 1, y1 - p, cx + B - p, y1 - 10)
    c.lineTo(cx + T - p, y0 + p)
  }
  cup()
  c.closePath()
  c.fillStyle = dark ? "rgba(200,215,255,.08)" : "rgba(170,200,235,.16)"
  c.fill()
  c.save()
  cup(3)
  c.closePath()
  c.clip()
  func surf(_ p: Double, _ dy: Double) {
    c.beginPath()
    c.moveTo(cx - T, h)
    for x in stride(from: cx - T, through: cx + T, by: 4) { c.lineTo(x, ly + dy + wv(x, p)) }
    c.lineTo(cx + T, h)
    c.closePath()
  }
  if s.k > 0.01 {
    surf(2.4, -4)
    c.fillStyle = dark ? "rgba(120,190,255,.4)" : "rgba(120,200,250,.5)"
    c.fill()
    surf(0, 0)
    c.fillStyle = lg(c, 0, ly, 0, y1, stop(nil, dark ? "#69b8f4" : "#8bdcff"), stop(0.5, dark ? "#3f8fdf" : "#4fb4f2"), stop(nil, dark ? "#2f6bc4" : "#2f8fe0"))
    c.fill()
    c.strokeStyle = "rgba(255,255,255,.75)"
    c.lineWidth = 1.7
    c.beginPath()
    for x in stride(from: cx - T, through: cx + T, by: 4) { if x == cx - T { c.moveTo(x, ly + wv(x)) } else { c.lineTo(x, ly + wv(x)) } }
    c.stroke()
    if dt != 0 && chance() < dt * (1.4 + s.amp * 12) && s.k > 0.12 {
      s.bub.push(Fizz(x: cx + (chance() - 0.5) * B * 1.7, y: y1 - 10, r: 1 + chance() * 2.6, s: chance() * 9))
    }
    for b in s.bub {
      b.y -= dt * (26 + b.r * 9)
      b.x += sin(t * 3 + b.s) * dt * 6
      c.strokeStyle = "rgba(255,255,255,.65)"
      c.lineWidth = 1
      circle(c, b.x, b.y, b.r)
      c.stroke()
    }
    s.bub = (s.bub.filter { (b: Fizz) -> Bool in return b.y > ly + 5 }).slice(-40)
    let ice = min(3, floor(s.k * 5))
    for i in stride(from: 0.0, to: ice, by: 1) {
      let x = cx + [-0.42, 0.3, -0.04][i] * side(ly)
      let y = ly + [7.0, 11.0, 20.0][i] + wv(x, i) * 0.8
      let z = min(T * 0.32, 21)
      let a = [0.24, -0.34, 0.1][i] + sin(t * 1.1 + i * 2) * 0.07 + s.amp * sin(t * 6 + i) * 0.1
      c.save()
      c.translate(x, y)
      c.rotate(a)
      rr(c, -z / 2, -z / 2, z, z, 5)
      c.fillStyle = "rgba(255,255,255,.42)"
      c.fill()
      c.strokeStyle = "rgba(255,255,255,.85)"
      c.lineWidth = 1.4
      c.stroke()
      c.fillStyle = "rgba(255,255,255,.55)"
      rr(c, -z / 2 + 4, -z / 2 + 4, z * 0.36, z * 0.2, 2)
      c.fill()
      c.restore()
    }
  }
  c.restore()
  cup()
  c.strokeStyle = dark ? "rgba(215,226,255,.62)" : "rgba(110,140,190,.62)"
  c.lineWidth = 2.6
  c.lineJoin = "round"
  c.lineCap = "round"
  c.stroke()
  ell(c, cx, y0, T, T * 0.07)
  c.lineWidth = 1.6
  c.stroke()
  c.strokeStyle = "rgba(255,255,255,.7)"
  c.lineWidth = 4
  c.beginPath()
  c.moveTo(cx - T + 13, y0 + 20)
  c.lineTo(cx - B + 9, y1 - 34)
  c.stroke()
  c.fillStyle = dark ? "rgba(220,230,255,.6)" : "rgba(80,100,150,.55)"
  do {
    var i = 1.0
    while i < goal && goal <= 16 {
      defer { i += 1 }
      let y = lerp(y1 - 9, y0 + H * 0.12, i / goal)
      let x = cx + side(y)
      c.fillRect(x - 9, y, 6, 1.4)
    }
  }
  // The slice of lebu that turns up when the glass is full
  if s.done > 0.02 {
    let z = outBack(s.done, 2) * T * 0.36
    c.save()
    c.translate(cx + T * 0.78, y0 + 2)
    c.rotate(0.4 + sin(t * 1.3) * 0.03)
    circle(c, 0, 0, z)
    c.fillStyle = "#b5d334"
    c.fill()
    circle(c, 0, 0, z * 0.88)
    c.fillStyle = "#f7fbd0"
    c.fill()
    for i in stride(from: 0.0, to: 8, by: 1) {
      c.save()
      c.rotate(i / 8 * TAU)
      c.beginPath()
      c.moveTo(z * 0.1, 0)
      c.lineTo(z * 0.76, -z * 0.24)
      c.quadraticCurveTo(z * 0.86, 0, z * 0.76, z * 0.24)
      c.closePath()
      c.fillStyle = "#d9e85f"
      c.fill()
      c.restore()
    }
    c.restore()
  }
  // Pour: jug swings in, tips, a thread of water falls, jug leaves
  if s.pour > 0 {
    let e = 1 - s.pour
    let inn = clamp(e / 0.22)
    let out = clamp((e - 0.78) / 0.22)
    let p = inn * inn * (3 - 2 * inn) * (1 - out * out)
    let S = min(1, h / 250) * 0.92
    let jx = lerp(cx + T + 34, cx + 8, p)
    let jy = lerp(y0 - 44, y0 - 22, p)
    let tilt = lerp(0.12, -0.92, clamp((e - 0.13) / 0.17) * (1 - clamp((e - 0.68) / 0.14)))
    let fl = clamp((e - 0.24) / 0.1)
    let end = clamp((e - 0.68) / 0.1)
    if fl > 0 && end < 1 {
      let y2 = lerp(jy, ly + 4, fl)
      let y3 = lerp(jy, ly, end)
      let x2 = cx - 3
      c.lineCap = "round"
      for (wd, col) in [(8.5, dark ? "#5aaef2" : "#6fccfa"), (3.4, "rgba(255,255,255,.7)")] {
        c.strokeStyle = col
        c.lineWidth = wd * S * (1 - end * 0.6)
        c.beginPath()
        c.moveTo(lerp(jx, x2, end), y3)
        c.quadraticCurveTo(x2 + 1, lerp(y3, y2, 0.3), x2 + sin(t * 24) * 0.7, y2)
        c.stroke()
      }
      if fl >= 1 {
        s.amp = min(1.5, s.amp + dt * 4.5)
        if dt != 0 && s.drops.len < 34 {
          for i in stride(from: 0.0, to: 2, by: 1) { s.drops.push(Splash(x: x2, y: ly, vx: (chance() - 0.5) * 110, vy: -50 - chance() * 100, a: 1)) }
        }
      }
    }
    c.save()
    c.globalAlpha = clamp(p * 2.2)
    c.translate(jx, jy)
    jug(c, S, tilt)
    c.restore()
  }
  for d in s.drops {
    d.vy += 420 * dt
    d.x += d.vx * dt
    d.y += d.vy * dt
    d.a -= dt * 1.7
    c.fillStyle = rgba(mix("#6fc7f7", "#ffffff", 0.3), max(0, d.a))
    circle(c, d.x, d.y, 1.9)
    c.fill()
  }
  s.drops = s.drops.filter { (d: Splash) -> Bool in return d.a > 0 && d.y < ly + 12 }
  if !(s.pour > 0) {
    let x = cx + side(ly) + 13
    rr(c, x - 4, ly - 11, 8, 22, 4)
    c.fillStyle = dark ? "rgba(225,235,255,.9)" : "rgba(95,115,170,.75)"
    c.fill()
  }
  c.restore()
}
private let SKY: [[String]] = [["#3d4668", "#5f6c8e", "#8b93ab"], ["#5d7296", "#8ba1bb", "#c3ccd6"], ["#7fb0d6", "#b7d6e6", "#f2e8dc"], ["#63b0e8", "#a9dcf2", "#ffe9c4"], ["#ff9a86", "#ffc48f", "#ffe7b0"]]
private let HILL: [[String]] = [["#4a5672", "#333d58"], ["#66809a", "#47617c"], ["#7fae9f", "#578d80"], ["#74bd88", "#449a70"], ["#d98f7c", "#a95f73"]]
private let R: () -> Double = rng(63)
private let CL = made(13) { (_: Double) -> [Double] in return [R(), R(), R()] }
private let DR = made(150) { (_: Double) -> [Double] in return [R(), R(), R()] }
private let PT = made(34) { (_: Double) -> [Double] in return [R(), R(), R(), R()] }
private func cloud(_ c: C, _ x: Double, _ y: Double, _ s: Double, _ col: String, _ a: Double) {
  c.fillStyle = rgba(col, a)
  c.beginPath()
  for q2 in [[-52.0, 6.0, 22.0], [-26.0, -8.0, 31.0], [6.0, -17.0, 37.0], [38.0, -5.0, 29.0], [62.0, 8.0, 19.0], [0.0, 11.0, 30.0]] {
    let dx = q2[0]
    let dy = q2[1]
    let r = q2[2]
    c.moveTo(x + (dx + r) * s, y + dy * s)
    c.arc(x + dx * s, y + dy * s, r * s, 0, 6.3)
  }
  c.fill()
}
final class Weather {
  var v: Double = 3.0
}
/// The sky over the journal is the weather inside: rain when it's heavy, gold when it's lovely.
func paintMood(_ c: C, _ w: Double, _ h: Double, _ t: Double, _ dt: Double, _ calm: Bool, _ dark: Bool, _ s: Weather, _ mood: Double? = nil) {
  let goal = mood ?? 3
  s.v = calm ? goal : s.v + (goal - s.v) * min(1, dt * 2.6)
  let m = clamp(s.v - 1, 0, 4)
  let i = min(3, floor(m))
  let k = m - i
  func col(_ a: [[String]], _ j: Double) -> String { mix(a[i][j], a[i + 1][j], k) }
  func dim(_ x: String) -> String { dark ? mix(x, "#1b1a40", 0.52) : x }
  c.fillStyle = lg(c, 0, 0, 0, h, stop(nil, dim(col(SKY, 0))), stop(0.55, dim(col(SKY, 1))), stop(nil, dim(col(SKY, 2))))
  c.fillRect(0, 0, w, h)
  let sy = lerp(h * 0.95, h * 0.36, clamp((m - 0.8) / 2.4))
  let sx = w * 0.72
  glow(c, sx, sy, h * 1.1, "#fff0b8", clamp((m - 1) / 2) * 0.8, false)
  c.save()
  c.translate(sx, sy)
  c.rotate(t * 0.04)
  for q in stride(from: 0.0, to: 14, by: 1) {
    c.rotate(Double.pi / 7)
    c.fillStyle = rgba("#fff4cf", 0.13 * clamp((m - 2.2) / 1.5))
    c.beginPath()
    c.moveTo(36, -6)
    c.lineTo(w, -w * 0.06)
    c.lineTo(w, w * 0.06)
    c.lineTo(36, 6)
    c.fill()
  }
  c.restore()
  circle(c, sx, sy, 33)
  c.fillStyle = dark ? "#ffdf9a" : "#ffe9a6"
  c.fill()
  let cov = clamp(1.25 - m * 0.26)
  let cc = dim(mix("#79839f", "#ffffff", clamp(m / 2.4)))
  CL.forEachI { (p0: [Double], q: Double) -> Void in
    let a = p0[0]
    let b = p0[1]
    let s = p0[2]
    let al = clamp(cov * 1.7 - q * 0.075)
    if al > 0 {
      let sz = lerp(0.8, 2.1, s) * (h / 260)
      let W = w + 340
      cloud(c, ((a * W + t * (5 + s * 9)) % W) - 170, h * (0.08 + b * 0.4), sz, cc, al * 0.85)
    }
  }
  func hills(_ y: Double, _ amp: Double, _ f: Double, _ cl: String) {
    c.fillStyle = cl
    c.beginPath()
    c.moveTo(0, h)
    for x in stride(from: 0.0, through: w + 12, by: 12) { c.lineTo(x, y + sin(x * f + 1) * amp + sin(x * f * 2.3) * amp * 0.4) }
    c.lineTo(w, h)
    c.fill()
  }
  hills(h * 0.8, 13, 0.0052, dim(col(HILL, 0)))
  hills(h * 0.9, 9, 0.0078, dim(col(HILL, 1)))
  let rain = clamp(1.25 - m)
  if rain > 0 {
    c.strokeStyle = rgba("#dbe6f7", 0.42 * rain)
    c.lineWidth = 1.2
    c.beginPath()
    for q3 in DR {
      let a = q3[0]
      let b = q3[1]
      let s = q3[2]
      let y = ((b + t * (0.9 + s * 0.5)) % 1.1) * h
      let x = ((a * w - y * 0.16) + w) % w
      c.moveTo(x, y)
      c.lineTo(x - 2.4, y + 14 + s * 9)
    }
    c.stroke()
  }
  let joy = clamp((m - 3) / 1)
  if joy > 0 {
    for q4 in PT {
      let a = q4[0]
      let b = q4[1]
      let s = q4[2]
      let q = q4[3]
      let y = ((b + t * (0.035 + s * 0.04)) % 1.1) * h
      let x = (a * w + sin(t * 0.7 + q * 6) * 26 + t * 7) % w
      c.save()
      c.translate(x, y)
      c.rotate(t * (0.5 + s) + q * 6)
      ell(c, 0, 0, 5.4, 3)
      c.fillStyle = rgba(["#ff6f7d", "#fff0dd", "#ffb14e"][floor(q * 3)], joy * 0.92)
      c.fill()
      c.restore()
    }
  }
  let bird = clamp((m - 2) / 1.4)
  if bird > 0 {
    c.strokeStyle = rgba(dark ? "#efe6ff" : "#45466e", 0.65 * bird)
    c.lineWidth = 1.8
    c.lineCap = "round"
    for q in stride(from: 0.0, to: 6, by: 1) {
      let x = (t * 20 + q * 34 + (q % 2) * 13) % (w + 240) - 120
      let y = h * 0.28 + q * 9 + sin(t + q) * 6
      let f = sin(t * 6.5 + q) * 5
      c.beginPath()
      c.moveTo(x - 8, y - f)
      c.quadraticCurveTo(x - 3, y - 3, x, y)
      c.quadraticCurveTo(x + 3, y - 3, x + 8, y - f)
      c.stroke()
    }
  }
}
private final class Wisp {
  var x: Double
  var y: Double
  var r: Double
  var a: Double
  init(x: Double, y: Double, r: Double, a: Double) {
    self.x = x
    self.y = y
    self.r = r
    self.a = a
  }
}
final class Flame {
  var lit: Double = 0.0
  var wax: Double = 1.0
  fileprivate var wisps: [Wisp] = []
}
/// The focus timer: a scented candle that burns down as you work. Pause it and the flame goes out.
func paintCandle(_ c: C, _ w: Double, _ h: Double, _ T: Double, _ dt: Double, _ calm: Bool, _ dark: Bool, _ s: Flame, _ live: Bool, _ left: Double, _ on: Bool) {
  let was = s.lit
  s.lit = calm ? Number(on) : s.lit + (Number(on) - s.lit) * (1 - exp(-dt * 7))
  s.wax = calm ? left : s.wax + (left - s.wax) * (1 - exp(-dt * 5))
  let L = s.lit
  let by = h * 0.9
  let cx = w * 0.7
  let gw = min(104, w * 0.27)
  let gh = min(118, h * 0.46)
  let top = by - gh
  let full = gh * 0.72
  let lvl = by - 8 - full * (0.14 + 0.86 * s.wax)
  let fl: Double = calm ? 1.0 : 1 + 0.05 * sin(T * 9.1) + 0.04 * sin(T * 15.7 + 1)
  let sway: Double = calm ? 0.0 : sin(T * 2.3) * 1.6 + sin(T * 5.1) * 0.8
  // The desk after dark
  c.fillStyle = lg(c, 0, 0, 0, h, dark ? "#1f2148" : "#e6def4", dark ? "#46305c" : "#fbe4da")
  c.fillRect(0, 0, w, h)
  for i in stride(from: 0.0, to: 7, by: 1) {
    glow(c, w * (0.1 + (i * 0.37) % 0.95), h * (0.16 + (i * 0.23) % 0.4), 34 + i % 3 * 12, ["#ffb3a1", "#c6b1ff", "#ffd894"][i % 3], (dark ? 0.2 : 0.26) * (0.8 + 0.2 * sin(T * 0.5 + i)), dark)
  }
  glow(c, cx, lvl - 16, 190 * fl, "#ffb45c", L * (dark ? 0.42 : 0.5), dark)
  c.fillStyle = dark ? "#191634" : "#dcc3b2"
  c.fillRect(0, by - 2, w, h)
  if L > 0.01 {
    c.save()
    c.beginPath()
    c.rect(0, by - 2, w, h)
    c.clip()
    c.translate(cx, by)
    c.scale(1, 0.22)
    glow(c, 0, 0, gw * 1.5, "#ffbf72", 0.55 * L)
    c.restore()
  }
  // Two paperbacks and the headphones
  let bx = w * 0.09
  for (y, l, a, b) in [(0.0, 1.0, "#e2705a", "#fff1dc"), (15.0, 0.88, "#4d74b8", "#fff1dc")] {
    let W = min(116, w * 0.3) * l
    c.fillStyle = dark ? rgba(b, 0.75) : b
    rr(c, bx + 4, by - 15 - y, W - 4, 13, 2)
    c.fill()
    c.fillStyle = a
    rr(c, bx, by - 17 - y, W, 3.4, 1.7)
    c.fill()
    rr(c, bx, by - 5.4 - y, W, 3.4, 1.7)
    c.fill()
    rr(c, bx, by - 17 - y, 5, 15, 2)
    c.fill()
  }
  let hx = bx + min(52, w * 0.13)
  let hy = by - 34
  c.strokeStyle = dark ? "#d9cff2" : "#4a3f63"
  c.lineCap = "round"
  c.lineWidth = 4
  c.beginPath()
  c.ellipse(hx, hy - 15, 25, 31, 0, Double.pi, 0)
  c.stroke()
  c.lineWidth = 7
  c.beginPath()
  c.ellipse(hx, hy - 15, 25, 31, 0, Double.pi * 1.28, Double.pi * 1.72)
  c.stroke()
  for s in [-1.0, 1.0] {
    ell(c, hx + s * 19, hy - 14, 5.5, 13, s * 0.08)
    c.fillStyle = dark ? "#7a6d9c" : "#2f2745"
    c.fill()
    ell(c, hx + s * 26, hy - 14, 7, 14.5, s * 0.08)
    c.fillStyle = "#f2917d"
    c.fill()
    ell(c, hx + s * 28, hy - 15, 2.4, 7.5, s * 0.08)
    c.fillStyle = "rgba(255,255,255,.35)"
    c.fill()
  }
  // Jar, wax, wick
  c.fillStyle = "rgba(30,15,40,.2)"
  ell(c, cx + 3, by, gw * 0.6, 6)
  c.fill()
  c.save()
  rr(c, cx - gw / 2, top, gw, gh, 15)
  c.clip()
  c.fillStyle = dark ? "rgba(220,214,255,.13)" : "rgba(255,255,255,.42)"
  c.fillRect(cx - gw / 2, top, gw, gh)
  c.fillStyle = lg(c, 0, lvl, 0, by, L > 0.02 ? "#fff1cd" : dark ? "#cfc4dd" : "#f8ebdd", dark ? "#a98fae" : "#efcdb9")
  c.fillRect(cx - gw / 2, lvl, gw, by)
  glow(c, cx, lvl + 6, gw * 0.75, "#ffb03e", 0.62 * L * fl)
  ell(c, cx, lvl, gw / 2, 7)
  c.fillStyle = L > 0.02 ? "#fff6dd" : dark ? "#ded4ea" : "#fdf4e9"
  c.fill()
  ell(c, cx, lvl, gw * 0.27 * (0.4 + 0.6 * L), 4)
  c.fillStyle = rgba("#ffd98f", 0.85 * L)
  c.fill()
  c.restore()
  c.strokeStyle = dark ? "rgba(235,230,255,.42)" : "rgba(255,255,255,.95)"
  c.lineWidth = 2
  rr(c, cx - gw / 2, top, gw, gh, 15)
  c.stroke()
  c.fillStyle = "rgba(255,255,255,.3)"
  rr(c, cx - gw / 2 + 8, top + 12, 5, gh - 30, 2.5)
  c.fill()
  c.fillStyle = "rgba(255,252,245,.94)"
  rr(c, cx - gw * 0.31, by - 39, gw * 0.62, 25, 4)
  c.fill()
  c.fillStyle = "#4a3f63"
  c.font = "400 13px 'Instrument Serif'"
  c.textAlign = "center"
  c.textBaseline = "middle"
  c.fillText("do not disturb", cx, by - 26, gw * 0.56)
  c.strokeStyle = "#4a3a3a"
  c.lineWidth = 2.2
  c.beginPath()
  c.moveTo(cx, lvl)
  c.lineTo(cx + 0.6, lvl - 9)
  c.stroke()
  let wy = lvl - 8
  if L > 0.02 {
    let H = 34 * L * fl
    let W = 7.5 * L
    func tongue(_ k: Double, _ col: Paint) {
      c.beginPath()
      c.moveTo(cx, wy + 3)
      c.bezierCurveTo(cx - W * 1.5 * k, wy - H * 0.16 * k, cx - W * 0.7 * k + sway * 0.4, wy - H * 0.6 * k, cx + sway * k, wy - H * k)
      c.bezierCurveTo(cx + W * 0.7 * k + sway * 0.4, wy - H * 0.6 * k, cx + W * 1.5 * k, wy - H * 0.16 * k, cx, wy + 3)
      c.fillStyle = col
      c.fill()
    }
    glow(c, cx, wy - H * 0.45, 46 * fl, "#ffc061", 0.8 * L)
    tongue(1, lg(c, 0, wy - H, 0, wy + 3, "#ffd36a", "#ff8f34"))
    tongue(0.62, "#fff4c6")
  } else if live {
    circle(c, cx + 0.6, lvl - 10, 1.8)
    c.fillStyle = "#e2673c"
    c.fill()
  }
  // One ribbon of smoke when it goes out
  if dt != 0 && !on && was > 0.04 { s.wisps.push(Wisp(x: cx, y: wy - 8, r: 2.2, a: 0.55)) }
  for p in s.wisps {
    p.y -= dt * 34
    p.x += sin(T * 1.6 + p.y * 0.05) * dt * 20
    p.r += dt * 6
    p.a -= dt * 0.2
    c.fillStyle = rgba(dark ? "#e8e2f6" : "#8f86a8", max(0, p.a) * 0.3)
    circle(c, p.x, p.y, p.r)
    c.fill()
  }
  s.wisps = (s.wisps.filter { (p: Wisp) -> Bool in return p.a > 0.01 }).slice(-120)
  if L > 0.05 {
    for i in stride(from: 0.0, to: 9, by: 1) {
      let q = (T * (0.05 + i * 0.006) + i * 0.27) % 1
      glow(c, cx + sin(i * 4 + T * 0.4) * gw * 0.9, lerp(lvl, h * 0.08, q), 3.2, "#ffe2a6", L * sin(q * Double.pi) * 0.75)
    }
  }
}
