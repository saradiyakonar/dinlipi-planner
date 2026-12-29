@testable import Core
import Foundation
/// Each story's picture, painted in a 400 by 640 world. The words sit over the bottom third.
let VW = 400.0
let VH = 640.0
typealias Painter = (C, Double, DayBits?) -> Void
final class DayBits {
  var habits: Double
  var water: Double
  var focus: Double
  var night: Bool
  init(habits: Double, water: Double, focus: Double, night: Bool) {
    self.habits = habits
    self.water = water
    self.focus = focus
    self.night = night
  }
}
private func fill(_ c: C, _ col: Paint) {
  c.fillStyle = col
  c.fill()
}
private func box(_ c: C, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ col: Paint, _ r: Double = 0) {
  if r != 0 {
    rr(c, x, y, w, h, r)
    fill(c, col)
  } else {
    c.fillStyle = col
    c.fillRect(x, y, w, h)
  }
}
private func poly(_ c: C, _ p: [Double], _ col: Paint) {
  c.beginPath()
  for i in stride(from: 0.0, to: p.len, by: 2) { c.lineTo(p[i], p[i + 1]) }
  c.closePath()
  fill(c, col)
}
private func line(_ c: C, _ p: [Double], _ col: String, _ w: Double) {
  c.strokeStyle = col
  c.lineWidth = w
  c.lineJoin = "round"
  c.lineCap = c.lineJoin
  c.beginPath()
  for i in stride(from: 0.0, to: p.len, by: 2) { c.lineTo(p[i], p[i + 1]) }
  c.stroke()
}
private func back(_ c: C, _ s: [String]) {
  c.fillStyle = lg(c, 0, 0, 0, VH, all: s)
  c.fillRect(-80, -80, VW + 160, VH + 160)
}
private func seeded<T>(_ seed: Double, _ n: Double, _ f: @escaping (@escaping () -> Double, Double) -> T) -> () -> [T] {
  return once({ () -> [T] in
    let r: () -> Double = rng(seed)
    return made(n) { (i: Double) -> T in return f(r, i) }
  })
}
private func steam(_ c: C, _ x: Double, _ y: Double, _ t: Double, _ a: Double = 0.3, _ s: Double = 1, _ col: String = "#ffffff") {
  for i in stride(from: 0.0, to: 9, by: 1) {
    let q = (t * 0.22 + i / 9) % 1
    circle(c, x + sin(q * 6 + i * 0.4 + t * 0.7) * 9 * s * q, y - q * 78 * s, (3 + q * 13) * s)
    fill(c, rgba(col, a * sin(q * Double.pi)))
  }
}
/// Someone seen from behind: hair, shoulders, a top.
private func pal(_ c: C, _ x: Double, _ y: Double, _ s: Double, _ hair: String, _ top: String, _ kind: String = "short", _ skin: String = "#b97a55") {
  c.save()
  c.translate(x, y)
  c.scale(s, s)
  c.beginPath()
  c.moveTo(-34, 70)
  c.bezierCurveTo(-36, 26, -26, 14, -9, 9)
  c.lineTo(9, 9)
  c.bezierCurveTo(26, 14, 36, 26, 34, 70)
  c.closePath()
  fill(c, top)
  box(c, -7, -4, 14, 17, skin, 5)
  if kind == "long" {
    c.beginPath()
    c.moveTo(-19, -18)
    c.bezierCurveTo(-20, -46, 20, -46, 19, -18)
    c.bezierCurveTo(21, 4, 23, 18, 17, 30)
    c.quadraticCurveTo(0, 36, -17, 30)
    c.bezierCurveTo(-23, 18, -21, 4, -19, -18)
    fill(c, hair)
  } else {
    ell(c, -16.5, -14, 3.5, 5)
    fill(c, skin)
    ell(c, 16.5, -14, 3.5, 5)
    fill(c, skin)
    ell(c, 0, -19, 17, 19)
    fill(c, hair)
    if kind == "bun" {
      circle(c, 0, -42, 9.5)
      fill(c, hair)
    } else {
      rr(c, -12, -14, 24, 15, 7)
      fill(c, hair)
    }
  }
  c.restore()
}
private func bookFlat(_ c: C, _ x: Double, _ y: Double, _ w: Double, _ h: Double, _ col: String) {
  box(c, x, y, w, h, col, 2.5)
  box(c, x + 4, y + h * 0.17, w - 4, h * 0.66, "#fff3dd", 1)
  box(c, x, y, 6, h, mix(col, "#000000", 0.14), 2.5)
}
private func leaf(_ c: C, _ x: Double, _ y: Double, _ l: Double, _ a: Double, _ col: String) {
  c.save()
  c.translate(x, y)
  c.rotate(a)
  c.beginPath()
  c.moveTo(0, 0)
  c.bezierCurveTo(l * 0.2, -l * 0.42, l * 0.75, -l * 0.34, l, 0)
  c.bezierCurveTo(l * 0.75, l * 0.34, l * 0.2, l * 0.42, 0, 0)
  fill(c, lg(c, 0, -l * 0.3, 0, l * 0.3, mix(col, "#ffffff", 0.2), col))
  line(c, [l * 0.05, 0.0, l * 0.9, 0.0], rgba("#ffffff", 0.3), 1.2)
  c.restore()
}
private let twinkle: () -> [Twinkle] = seeded(4, 70, { (r: @escaping () -> Double, _: Double) -> Twinkle in return (Twinkle(x: r() * 440 - 20, y: r() * 330, r: 0.5 + r() * 1.5, p: r() * TAU, s: 0.5 + r() * 1.5)) })
private let starry: () -> [Twinkle] = once({ () -> [Twinkle] in return stars(rng(8), 80, VW + 40, 380) })
private func drift(_ seed: Double, _ a: String, _ b: String, _ y: Double, _ n: Double = 3) -> () -> [Drift] {
  return once({ () -> [Drift] in
    return made(n) { (i: Double) -> Drift in return (Drift(img: cloud(seed + i, 200, a, b), w: 150 + i * 50, x: i * 170, y: y + i * 44, v: 5 + i * 2.5, a: 0.92)) }
  })
}
private let people = [["#2b1d2e", "#ff8f7a", "long"], ["#3a2620", "#6fb7c9", "short"], ["#1f1a2c", "#ffd166", "bun"], ["#4a2c22", "#a98bf0", "short"], ["#241a28", "#8fd0a0", "long"]]
private let cafeWalk: () -> [CafeWalk] = seeded(21, 5, { (r: @escaping () -> Double, _: Double) -> CafeWalk in return (CafeWalk(v: 16 + r() * 16, o: r() * 460, c: ["#e8705c", "#5f8fd0", "#f2c14e", "#8a6fc4"][floor(r() * 4)])) })
private let skylineA: () -> [SkylineA] = seeded(31, 15, { (r: @escaping () -> Double, i: Double) -> SkylineA in return (SkylineA(x: i * 32 - 30, w: 28 + r() * 14, h: 50 + r() * 110, k: r())) })
private let crowd: () -> [Crowd] = seeded(41, 26, { (r: @escaping () -> Double, i: Double) -> Crowd in return (Crowd(x: (i % 13) * 34 - 6 + r() * 12, y: 372 + floor(i / 13) * 44 + r() * 10, s: 0.8 + r() * 0.25, p: r() * TAU, up: r() < 0.5)) })
private let spines: () -> [Spine] = seeded(51, 60, { (r: @escaping () -> Double, _: Double) -> Spine in
  return (Spine(w: 11 + r() * 13, h: 62 + r() * 24, c: ["#e8705c", "#f2c14e", "#5f9ea8", "#f5ead8", "#8a6fc4", "#e79ab0", "#4d74b8", "#7fb069"][floor(r() * 8)], l: r() < 0.07))
})
private let cloudsDay: () -> [Drift] = drift(60, "#ffffff", "#dcecfb", 60)
private let cloudsGold: () -> [Drift] = drift(70, "#ffe0b8", "#f08a86", 34)
private let cloudsDawn: () -> [Drift] = drift(80, "#ffe4d6", "#e79ab8", 40)
private let tops: [String] = ["#ff8f7a", "#ffd166", "#8fd0a0", "#6fb7c9", "#a98bf0", "#f5ead8", "#e79ab0", "#5f8fd0"]
private let day_: Painter = { (c: C, t: Double, v: DayBits?) -> Void in
  let v = v ?? DayBits(habits: 0.6, water: 0.7, focus: 0.4, night: false)
  back(c, (v.night ? ["#1b1f4b", "#43367e", "#a65a8e"] : ["#ffb59a", "#ff8fa0", "#8f6fd0"]))
  if v.night { drawStars(c, starry(), t, 0.9) }
  for i in stride(from: 0.0, to: 9, by: 1) {
    glow(c, 200 + cos(t * 0.13 + i * 2.1) * (90 + i * 16), 230 + sin(t * 0.17 + i * 1.7) * (70 + i * 13), 70 + i * 9, ["#ffd9a0", "#ff9ec4", "#a9b8ff"][i % 3], 0.3)
  }
  let k = smooth(0, 1.3, t)
  for (r, val, col, hi) in [(118.0, v.habits, "#ff7a5c", "#ffc27a"), (88.0, v.water, "#4fb4e6", "#a6e6ff"), (58.0, v.focus, "#ffd24a", "#fff0a8")] {
    let e = clamp(val) * k * TAU - Double.pi / 2
    c.lineCap = "round"
    c.lineWidth = 22
    c.strokeStyle = "rgba(255,255,255,.24)"
    circle(c, 200, 232, r)
    c.stroke()
    if val > 0.005 {
      c.beginPath()
      c.arc(200, 232, r, -Double.pi / 2, e)
      c.strokeStyle = lg(c, 80, 110, 320, 350, hi, col)
      c.stroke()
      let x = 200 + cos(e) * r
      let y = 232 + sin(e) * r
      circle(c, x, y, 6)
      fill(c, "#ffffff")
      glow(c, x, y, 26, "#ffffff", 0.45 + 0.2 * sin(t * 3))
    }
  }
  let b = 1 + 0.06 * sin(t * 2.2)
  c.save()
  c.translate(200, 236)
  c.scale(b, b)
  c.beginPath()
  c.moveTo(0, 17)
  c.bezierCurveTo(-34, -4, -17, -30, 0, -12)
  c.bezierCurveTo(17, -30, 34, -4, 0, 17)
  fill(c, "#ffffff")
  c.restore()
}
private let cafe_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#f7dcc0", "#efc09a", "#c98a6a"])
  box(c, 40, 44, 320, 268, "#7a4a3a", 14)
  c.save()
  rr(c, 50, 54, 300, 248, 8)
  c.clip()
  c.fillStyle = lg(c, 0, 54, 0, 302, "#bfe6f5", "#fdf0d8")
  c.fillRect(50, 54, 300, 248)
  for b in skylineA() {
    box(c, b.x, 268 - b.h, b.w, b.h, mix("#f2c9a8", "#d99a8a", b.k))
    for y in stride(from: 0.0, to: 5, by: 1) {
      for x in stride(from: 0.0, to: 2, by: 1) { box(c, b.x + 6 + x * 12, 278 - b.h + y * 20, 6, 9, "rgba(255,255,255,.5)") }
    }
  }
  box(c, 40, 262, 320, 60, "#d8c4b8")
  for (i, p) in cafeWalk().entries() {
    let d: Double = i % 2 != 0 ? 1.0 : -1.0
    let x = 200 + d * (((t * p.v + p.o) % 460) - 230)
    let y = 280 + (i % 3) * 5
    let w = sin(t * p.v * 0.3) * 7
    line(c, [x, y - 16, x - w, y + 6], "#4a3548", 5)
    line(c, [x, y - 16, x + w, y + 6], "#5a4458", 5)
    box(c, x - 9, y - 47, 18, 34, p.c, 8)
    circle(c, x, y - 55, 8)
    fill(c, "#3a2620")
  }
  c.fillStyle = "rgba(255,255,255,.16)"
  poly(c, [80.0, 54.0, 150.0, 54.0, 70.0, 302.0, 20.0, 302.0], "rgba(255,255,255,.2)")
  poly(c, [176.0, 54.0, 196.0, 54.0, 116.0, 302.0, 96.0, 302.0], "rgba(255,255,255,.14)")
  c.restore()
  box(c, 196, 54, 7, 248, "#7a4a3a")
  c.save()
  c.translate(200, 40)
  for i in stride(from: 0.0, to: 10, by: 1) {
    c.beginPath()
    c.moveTo(-180 + i * 36, -30)
    c.lineTo(-144 + i * 36, -30)
    c.lineTo(-144 + i * 36, 26)
    c.arc(-162 + i * 36, 26, 18, 0, Double.pi)
    c.closePath()
    fill(c, i % 2 != 0 ? "#fff6e8" : "#e8705c")
  }
  c.restore()
  for x in [96.0, 304.0] {
    line(c, [x, 0.0, x, 92.0], "#5a3a34", 2.5)
    c.beginPath()
    c.arc(x, 112, 24, Double.pi, 0)
    c.closePath()
    fill(c, "#f2b84a")
    glow(c, x, 118, 78, "#ffd98a", 0.45 + 0.04 * sin(t * 2 + x))
  }
  box(c, -80, 352, 560, 400, lg(c, 0, 352, 0, 640, "#a8654a", "#6b3a34"))
  box(c, -80, 346, 560, 10, "#c98a62")
  ell(c, 158, 402, 74, 17)
  fill(c, "rgba(50,20,20,.25)")
  ell(c, 156, 395, 70, 16)
  fill(c, "#fff8ec")
  ell(c, 156, 392, 44, 10)
  fill(c, "#ecd9c4")
  c.beginPath()
  c.moveTo(112, 332)
  c.bezierCurveTo(112, 384, 126, 392, 156, 392)
  c.bezierCurveTo(186, 392, 200, 384, 200, 332)
  fill(c, lg(c, 112, 0, 200, 0, "#ffffff", "#ead9ca"))
  c.strokeStyle = "#f4e8da"
  c.lineWidth = 9
  c.beginPath()
  c.arc(203, 354, 15, -1.3, 1.6)
  c.stroke()
  ell(c, 156, 332, 44, 11)
  fill(c, "#fffaf2")
  ell(c, 156, 333, 38, 8.5)
  fill(c, "#a86a42")
  c.save()
  ell(c, 156, 333, 38, 8.5)
  c.clip()
  c.translate(156, 334)
  c.scale(1, 0.36)
  for r in [15.0, 9.0, 4.0] {
    c.beginPath()
    c.moveTo(0, r)
    c.bezierCurveTo(-r * 1.9, -r * 0.2, -r, -r * 1.6, 0, -r * 0.6)
    c.bezierCurveTo(r, -r * 1.6, r * 1.9, -r * 0.2, 0, r)
    fill(c, r == 9 ? "#a86a42" : "#fbe8cc")
  }
  c.restore()
  steam(c, 156, 322, t, 0.34)
  c.save()
  c.translate(292, 402)
  c.rotate(-0.12)
  box(c, -52, -13, 104, 30, "#4d74b8", 4)
  box(c, -48, -15, 98, 27, "#fff6e4", 3)
  box(c, -52, -22, 104, 9, "#5f8fd0", 4)
  c.restore()
  c.save()
  c.translate(292, 372)
  c.rotate(-0.1)
  line(c, [-30.0, 6.0, 34.0, 2.0], "#ffd166", 5)
  poly(c, [34.0, -1.0, 43.0, 1.5, 34.0, 5.0], "#4a3548")
  c.restore()
}
private let gig_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#120e34", "#3a1c62", "#1a1138"])
  let b = max(0, sin(t * 5.2)) ** 3
  for (x, a, col) in [(70.0, 0.34, "#ff5f8f"), (150.0, 0.12, "#ffb84a"), (250.0, -0.12, "#4fc4ff"), (330.0, -0.34, "#b07aff")] {
    let s = a + sin(t * 0.9 + x) * 0.2
    c.save()
    c.globalCompositeOperation = .lighter
    c.translate(x, 34)
    c.rotate(-s)
    c.beginPath()
    c.moveTo(-6, 0)
    c.lineTo(-52, 380)
    c.lineTo(52, 380)
    c.lineTo(6, 0)
    c.fillStyle = lg(c, 0, 0, 0, 380, rgba(col, 0.6 + b * 0.25), rgba(col, 0))
    c.fill()
    c.restore()
    box(c, x - 13, 18, 26, 22, "#0c0924", 5)
    glow(c, x, 40, 40, col, 0.8)
  }
  box(c, -80, 6, 560, 12, "#0c0924")
  glow(c, 200, 250, 210, "#ff7ab0", 0.4 + b * 0.25)
  box(c, 40, 322, 320, 80, lg(c, 0, 322, 0, 400, "#5a2f7a", "#26164e"), 6)
  for x in [58.0, 296.0] {
    box(c, x, 236, 46, 90, "#0f0b2a", 5)
    for y in [258.0, 298.0] {
      circle(c, x + 23, y, 14 + b * 1.6)
      fill(c, "#2e2458")
      circle(c, x + 23, y, 6)
      fill(c, "#5a4a96")
    }
  }
  do {
    let y = 322.0
    let n = sin(t * 2.6) * 3
    c.save()
    c.translate(200 + n, y)
    line(c, [-3.0, -50.0, -16.0, 0.0], "#1b1440", 13)
    line(c, [5.0, -50.0, 17.0, 0.0], "#1b1440", 13)
    box(c, -21, -106, 42, 62, "#ffcf5a", 14)
    ell(c, 0, -122, 14, 16)
    fill(c, "#a86a48")
    c.beginPath()
    c.arc(0, -126, 17, Double.pi * 0.94, Double.pi * 2.06)
    c.bezierCurveTo(24, -108, 20, -94, 16, -92)
    c.lineTo(12, -122)
    c.lineTo(-12, -122)
    c.lineTo(-16, -92)
    c.bezierCurveTo(-20, -94, -24, -108, -17, -122)
    fill(c, "#1b1230")
    c.save()
    c.rotate(-0.42 + b * 0.04)
    ell(c, 16, -62, 24, 17)
    fill(c, "#e8504a")
    ell(c, -3, -62, 17, 13)
    fill(c, "#e8504a")
    circle(c, 10, -62, 7)
    fill(c, "#3a1420")
    box(c, -86, -66, 78, 7, "#6b3a2a", 3)
    box(c, -98, -70, 16, 15, "#3a2018", 4)
    c.restore()
    line(c, [-20.0, -96.0, -46.0, -74.0, -56.0, -44 + n], "#a86a48", 9)
    line(c, [20.0, -94.0, 38.0, -72.0, 18 + b * 5, -58 + b * 6], "#a86a48", 9)
    c.restore()
  }
  line(c, [236.0, 322.0, 232.0, 208.0], "#8a80c0", 3)
  box(c, 220, 200, 17, 11, "#d8d2f0", 5)
  for p in crowd() {
    let y = p.y - abs(sin(t * 2.6 + p.p)) * 7
    c.fillStyle = "#0b0820"
    circle(c, p.x, y, 14 * p.s)
    c.fill()
    rr(c, p.x - 21 * p.s, y + 9, 42 * p.s, 420, 16)
    c.fill()
    if p.up { line(c, [p.x + 14, y + 26, p.x + 21 + sin(t * 2.6 + p.p) * 6, y - 30], "#0b0820", 8) }
  }
  do {
    let x = 122.0
    let y = 350 - abs(sin(t * 2.6)) * 4
    box(c, x - 11, y - 18, 22, 36, "#0b0820", 4)
    box(c, x - 9, y - 16, 18, 32, lg(c, 0, y - 16, 0, y + 16, "#ff8fb8", "#6a4ad0"), 2)
    glow(c, x, y, 40, "#ff9ec4", 0.35)
  }
  for s in twinkle().slice(0, 26) {
    glow(c, s.x, (s.y * 1.2 + 420 - t * 14 * s.s % 420) % 420, 4 + s.r * 3, "#ffd6f0", 0.4 + 0.4 * sin(t * s.s * 2 + s.p))
  }
}
private let thrift_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#ffe0d2", "#ffc2c4", "#c77f98"])
  for i in stride(from: 0.0, to: 7, by: 1) { box(c, i * 66 - 40, -80, 33, 480, "rgba(255,255,255,.17)") }
  c.save()
  c.translate(200, 100)
  c.scale(0.86, 0.86)
  box(c, -104, -26, 208, 52, "#fff8ec", 10)
  c.fillStyle = "#c2446a"
  c.font = "400 30px 'Instrument Serif'"
  c.textAlign = "center"
  c.textBaseline = "middle"
  c.fillText("everything ₹200", 0, 1)
  c.restore()
  for x in [112.0, 288.0] { line(c, [x, 0.0, x, 78.0], "#8a5a6a", 2) }
  line(c, [18.0, 146.0, 382.0, 146.0], "#7a5a72", 8)
  for x in [30.0, 370.0] {
    line(c, [x, 146.0, x, 420.0], "#7a5a72", 8)
    line(c, [x - 26, 424.0, x + 26, 424.0], "#7a5a72", 9)
  }
  for i in stride(from: 0.0, to: 11, by: 1) {
    let x = 58 + i * 28.5
    let near = exp(-(((x - 200 - sin(t * 0.55) * 128) / 38) ** 2))
    let a = sin(t * 1.5 + i * 0.8) * 0.02 + near * 0.13 * sin(t * 3 + i)
    let col = tops[(i * 3 + 1) % 8]
    let up = near * 9
    c.save()
    c.translate(x, 146)
    c.rotate(a)
    c.strokeStyle = "#5a4458"
    c.lineWidth = 2.5
    c.beginPath()
    c.arc(0, -4, 6, Double.pi, Double.pi * 2.4)
    c.lineTo(0, 8)
    c.stroke()
    line(c, [-24.0, 24 - up * 0, 0.0, 9.0, 24.0, 24.0], "#c98f63", 4)
    let L = 122 + (i % 3) * 22
    c.beginPath()
    c.moveTo(-9, 15)
    c.lineTo(-27, 25)
    c.lineTo(-38, 70)
    c.lineTo(-25, 73)
    c.lineTo(-25, L)
    c.lineTo(25, L)
    c.lineTo(25, 73)
    c.lineTo(38, 70)
    c.lineTo(27, 25)
    c.lineTo(9, 15)
    c.quadraticCurveTo(0, 23, -9, 15)
    c.closePath()
    fill(c, lg(c, -30, 0, 34, 0, mix(col, "#ffffff", 0.12), mix(col, "#7a3a5a", 0.16)))
    c.save()
    c.clip()
    if i % 4 == 1 { for k in stride(from: 0.0, to: 9, by: 1) { box(c, -40, 34 + k * 17, 80, 7, "rgba(255,255,255,.42)") } }
    if i % 4 == 2 {
      for k in stride(from: 0.0, to: 16, by: 1) {
        circle(c, -22 + (k % 4) * 15 + (bits(k, ">>", 2)) % 2 * 7, 44 + (bits(k, ">>", 2)) * 24, 4.5)
        fill(c, "rgba(255,255,255,.6)")
      }
    }
    if i % 4 == 3 {
      for k in stride(from: 0.0, to: 6, by: 1) {
        box(c, -40, 30 + k * 22, 80, 4, "rgba(60,20,60,.24)")
        box(c, -34 + k * 14, 10, 4, 200, "rgba(60,20,60,.18)")
      }
    }
    c.restore()
    poly(c, [6.0, 40.0, 17.0, 44.0, 15.0, 57.0, 4.0, 53.0], "#fff8ec")
    c.restore()
  }
  box(c, 96, 372, 208, 56, "#c98f63", 6)
  for i in stride(from: 0.0, to: 6, by: 1) { box(c, 100 + i * 34, 376, 30, 48, i % 2 != 0 ? "#b97f55" : "#d6a076", 2) }
  for (x, y, r, col) in [(120.0, 366.0, 24.0, "#5f8fd0"), (164.0, 360.0, 28.0, "#ffd166"), (212.0, 364.0, 25.0, "#8fd0a0"), (254.0, 360.0, 27.0, "#e8705c"), (284.0, 368.0, 20.0, "#a98bf0")] {
    ell(c, x, y, r, r * 0.72, 0.2)
    fill(c, col)
  }
  box(c, 90, 372, 220, 10, "#e2b489", 4)
}
private let maggi_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#1c1b47", "#2f2a63", "#4a2f5a"])
  box(c, 232, 44, 126, 150, "#0f1238", 10)
  drawStars(c, starry().slice(0, 40).map { (s: Twinkle) -> Twinkle in return (Twinkle(x: 238 + s.x * 0.26, y: 50 + s.y * 0.35, r: s.r, p: s.p, s: s.s)) }, t, 1)
  moon(c, 322, 82, 14, 0.3)
  for i in stride(from: 0.0, to: 6, by: 1) {
    box(c, 234 + i * 21, 154 - (i * 37 % 34), 19, 60, "#1a1d4e")
    box(c, 239 + i * 21, 164 - (i * 37 % 34), 4, 6, i % 2 != 0 ? "#ffd27a" : "#3a3f82")
  }
  box(c, 226, 190, 138, 9, "#5a4a86", 3)
  box(c, 292, 44, 5, 150, "#5a4a86")
  box(c, 26, 60, 158, 9, "#6b4a6a", 3)
  for (x, h, col) in [(40.0, 40.0, "#e8705c"), (74.0, 32.0, "#f2c14e"), (106.0, 44.0, "#5f9ea8"), (142.0, 34.0, "#e79ab0")] {
    box(c, x, 60 - h, 24, h, col, 5)
    box(c, x + 3, 54 - h, 18, 8, "#fff3dd", 3)
    box(c, x + 4, 72 - h, 16, 10, "rgba(255,255,255,.7)", 2)
  }
  glow(c, 200, 300, 250, "#ffa24d", 0.45)
  box(c, -80, 372, 560, 400, lg(c, 0, 372, 0, 640, "#6a4066", "#2a1a44"))
  box(c, -80, 366, 560, 10, "#8a5a7a")
  box(c, 78, 344, 244, 26, "#2a2148", 8)
  for i in stride(from: 0.0, to: 17, by: 1) {
    let x = 122 + i * 9.7
    let h = 13 + 4 * sin(t * 13 + i * 2.1)
    c.beginPath()
    c.moveTo(x - 4, 345)
    c.quadraticCurveTo(x, 345 - h * 1.5, x + 4, 345)
    fill(c, "#5fb4ff")
    circle(c, x, 342, 2)
    fill(c, "#e2f4ff")
  }
  glow(c, 200, 342, 100, "#4f9dff", 0.35)
  line(c, [306.0, 262.0, 392.0, 246.0], "#3a2a4a", 15)
  c.beginPath()
  c.moveTo(92, 248)
  c.lineTo(308, 248)
  c.lineTo(296, 318)
  c.quadraticCurveTo(294, 330, 280, 330)
  c.lineTo(120, 330)
  c.quadraticCurveTo(106, 330, 104, 318)
  fill(c, lg(c, 92, 0, 308, 0, "#c9c2dd", "#8a82ac", "#6a6290"))
  ell(c, 200, 248, 110, 29)
  fill(c, "#e4dff0")
  ell(c, 200, 249, 101, 24)
  fill(c, "#e08a34")
  c.save()
  ell(c, 200, 249, 101, 24)
  c.clip()
  for i in stride(from: 0.0, to: 26, by: 1) {
    let x = 106 + (i * 47) % 188
    let y = 236 + (i * 29) % 30
    c.strokeStyle = i % 3 != 0 ? "#ffd772" : "#f7bd4a"
    c.lineWidth = 4.5
    c.beginPath()
    for k in stride(from: 0.0, through: 14, by: 1) { c.lineTo(x - 26 + k * 4.5, y + sin(k * 1.2 + i + t * 1.4) * 3.4) }
    c.stroke()
  }
  for i in stride(from: 0.0, to: 15, by: 1) {
    circle(c, 116 + (i * 61) % 170, 238 + (i * 17) % 26, 3.2)
    fill(c, i % 3 == 0 ? "#e8504a" : i % 3 == 1 ? "#5cae52" : "#ffffff")
  }
  c.restore()
  ell(c, 236, 244, 30, 11)
  fill(c, "#fffdf5")
  ell(c, 239, 242, 12, 6.5)
  fill(c, "#ffb52e")
  ell(c, 236, 240, 4, 1.8)
  fill(c, "rgba(255,255,255,.75)")
  for i in stride(from: 0.0, to: 6, by: 1) {
    let q = (t * 0.9 + i * 0.17) % 1
    circle(c, 124 + (i * 53) % 156, 252 - (i % 3) * 6, 5 * q)
    c.strokeStyle = rgba("#fff0c4", 0.7 * (1 - q))
    c.lineWidth = 1.5
    c.stroke()
  }
  steam(c, 160, 232, t, 0.26, 1.35, "#ffe9d0")
  steam(c, 226, 226, t + 2, 0.26, 1.5, "#ffe9d0")
  box(c, 30, 292, 52, 76, "#ffd42e", 5)
  box(c, 30, 292, 52, 14, "#e8402e", 3)
  c.fillStyle = "#c22e24"
  c.font = "italic 400 17px 'Instrument Serif'"
  c.textAlign = "center"
  c.textBaseline = "middle"
  c.fillText("2 min", 56, 336)
}
private let metro_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#f3eefc", "#cfc4ea", "#7a6aa8"])
  box(c, 36, 66, 328, 196, "#5a4f86", 26)
  c.save()
  rr(c, 46, 76, 308, 176, 18)
  c.clip()
  c.fillStyle = lg(c, 0, 76, 0, 252, "#6a4a9e", "#ff9a86", "#ffd48a")
  c.fillRect(40, 70, 320, 190)
  sun(c, 250, 196, 19, "#fff6d6", "#ffc25a", "#ffb07a", t, 0.3)
  for (v, base, col, k) in [(26.0, 0.0, "#b0608a", 1.0), (70.0, 22.0, "#5a3a7a", 0.85)] {
    for i in stride(from: -1.0, to: 14, by: 1) {
      let n = floor(t * v / 40) + i
      let r = abs(sin(n * 12.9898 + base) * 43758.5453) % 1
      let x = 46 + i * 40 - (t * v) % 40
      let h = (34 + r * 78) * k
      box(c, x, 254 - h, 38, h + 4, col)
      for y in stride(from: 0.0, to: 4, by: 1) {
        for q in stride(from: 0.0, to: 2, by: 1) {
          if abs(sin(n * 7 + y * 3 + q)) > 0.45 { box(c, x + 7 + q * 15, 264 - h + y * 18, 7, 9, "rgba(255,220,150,.75)") }
        }
      }
    }
  }
  for i in stride(from: 0.0, to: 4, by: 1) {
    let x = 380 - ((t * 420 + i * 130) % 520)
    box(c, x, 76, 5, 180, "rgba(40,20,70,.5)")
  }
  c.restore()
  poly(c, [80.0, 76.0, 130.0, 76.0, 86.0, 252.0, 36.0, 252.0], "rgba(255,255,255,.12)")
  let sw = sin(t * 2.1) * 1.5
  box(c, -80, 26, 560, 9, "#b9aedb", 4)
  for x in [84.0, 200.0, 316.0] {
    let a = sin(t * 2.1 + x) * 0.07
    c.save()
    c.translate(x, 32)
    c.rotate(a)
    line(c, [0.0, 0.0, 0.0, 40.0], "#6a5f96", 5)
    c.strokeStyle = "#ffd166"
    c.lineWidth = 7
    circle(c, 0, 56, 15)
    c.stroke()
    c.restore()
  }
  box(c, -80, 330, 560, 400, "#4a3f78")
  box(c, -80, 292, 560, 74, "#ff8f7a", 14)
  for i in stride(from: 0.0, to: 6, by: 1) { box(c, -40 + i * 86, 300, 3, 60, "rgba(120,30,60,.2)") }
  box(c, -80, 360, 560, 34, "#e2705f", 10)
  c.save()
  c.translate(0, sw)
  pal(c, 200, 266, 1.65, "#2b1d2e", "#5fb0c0", "long")
  c.strokeStyle = "#fff6e4"
  c.lineWidth = 9
  c.beginPath()
  c.arc(200, 236, 35, Double.pi * 1.04, -Double.pi * 0.04)
  c.stroke()
  for s in [-1.0, 1.0] { box(c, 200 + s * 34 - 9, 224, 18, 32, "#ffd166", 9) }
  c.restore()
  for i in stride(from: 0.0, to: 6, by: 1) {
    let q = (t * 0.24 + i / 6) % 1
    let x = 200 + (i % 2 != 0 ? 1.0 : -1.0) * (46 + q * 74 + sin(q * 8) * 8)
    let y = 226 - q * 130
    c.save()
    c.globalAlpha = sin(q * Double.pi)
    c.translate(x, y)
    c.rotate(sin(t + i) * 0.2)
    c.fillStyle = "#ffffff"
    ell(c, 0, 0, 7, 5.2, -0.4)
    c.fill()
    line(c, [6.0, -2.0, 6.0, -27.0, 18.0, -22.0], "#ffffff", 3)
    c.restore()
  }
}
private let reset_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#dff3f5", "#bfe0ea", "#7aa8c4"])
  sun(c, 326, 74, 24, "#fffbe6", "#ffdc7a", "#fff0b8", t, 0.35)
  drawDrift(c, cloudsDay(), t, VW)
  for b in skylineA() { box(c, b.x, 402 - b.h, b.w + 6, b.h, mix("#a9cbdb", "#c4dbe4", b.k)) }
  box(c, -80, 388, 560, 400, lg(c, 0, 388, 0, 640, "#e2a184", "#a8604e"))
  for i in stride(from: 0.0, to: 9, by: 1) { box(c, i * 52 - 30, 366, 10, 26, "#f7dcc8", 3) }
  box(c, -80, 358, 560, 12, "#fff1e2", 5)
  line(c, [22.0, 122.0, 22.0, 392.0], "#8a6a5a", 7)
  line(c, [378.0, 122.0, 378.0, 392.0], "#8a6a5a", 7)
  func y(_ x: Double) -> Double { 128 + sin((x - 22) / 356 * Double.pi) * 20 + sin(t * 1.1 + x * 0.02) * 2 }
  c.strokeStyle = "#fffaf0"
  c.lineWidth = 2.5
  c.beginPath()
  for x in stride(from: 22.0, through: 378, by: 8) { c.lineTo(x, y(x)) }
  c.stroke()
  func cloth(_ x: Double, _ w: Double, _ h: Double, _ col: String, _ k: Double) {
    func g(_ e: Double, _ q: Double) -> Double { sin(t * 2.2 + k + e * 3 + q * 4) * 12 * q }
    c.beginPath()
    for e in stride(from: 0.0, through: 1.001, by: 0.1) { c.lineTo(x + w * e, y(x + w * e)) }
    for q in stride(from: 0.1, through: 1.001, by: 0.1) { c.lineTo(x + w + g(1, q), y(x + w) + h * q) }
    do {
      var e = 1.0
      while e >= -0.001 {
        defer { e -= 0.1 }
        c.lineTo(x + w * e + g(e, 1), y(x) + h + sin(e * 9 + t * 2.4 + k) * 5)
      }
    }
    do {
      var q = 0.9
      while q > 0 {
        defer { q -= 0.1 }
        c.lineTo(x + g(0, q), y(x) + h * q)
      }
    }
    c.closePath()
    fill(c, lg(c, x, 0, x + w, 0, col, mix(col, "#ffffff", 0.4 + 0.18 * sin(t * 2.2 + k)), mix(col, "#4a5a8a", 0.12), col))
    for e in [0.06, 0.94] { box(c, x + w * e - 3, y(x + w * e) - 8, 6, 16, "#f2b84a", 2) }
  }
  cloth(40, 128, 176, "#ffb8a0", 0)
  cloth(182, 72, 92, "#fff4e0", 2)
  cloth(268, 94, 150, "#8fb4ee", 4)
  c.save()
  c.translate(118, 366)
  poly(c, [-52.0, -36.0, 52.0, -36.0, 42.0, 18.0, -42.0, 18.0], "#f2c98a")
  for i in stride(from: 0.0, to: 5, by: 1) { box(c, -46 + i * 20, -30, 9, 42, "rgba(160,100,50,.24)", 2) }
  for (a, b, col) in [(-26.0, -42.0, "#8fd0a0"), (6.0, -47.0, "#e79ab0"), (30.0, -41.0, "#fff4e0")] {
    ell(c, a, b, 26, 16)
    fill(c, col)
  }
  box(c, -57, -40, 114, 12, "#ffdca8", 6)
  c.restore()
  for i in stride(from: 0.0, to: 12, by: 1) {
    let q = (t * 0.09 + i / 12) % 1
    let x = 60 + (i * 97) % 300 + sin(t + i) * 14
    c.strokeStyle = rgba("#ffffff", 0.85 * sin(q * Double.pi))
    c.lineWidth = 1.8
    circle(c, x, 380 - q * 330, 5 + i % 4 * 3)
    c.stroke()
    circle(c, x - 3, 377 - q * 330, 1.8)
    fill(c, rgba("#ffffff", 0.9 * sin(q * Double.pi)))
  }
}
private let rooftop_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#141a48", "#3a2f7a", "#c25f8e"])
  drawStars(c, starry(), t, 1)
  moon(c, 318, 84, 22, 0.42)
  for b in skylineA() {
    box(c, b.x, 352 - b.h, b.w + 4, b.h + 30, mix("#2a2560", "#3a2f70", b.k))
    for y in stride(from: 0.0, to: 7, by: 1) {
      for x in stride(from: 0.0, to: 2, by: 1) {
        if abs(sin(b.x * 3 + y * 5 + x)) > 0.55 {
          box(c, b.x + 7 + x * 12, 362 - b.h + y * 17, 5, 7, rgba("#ffd27a", 0.55 + 0.3 * sin(t * 0.4 + y + b.x)))
        }
      }
    }
  }
  for x in [-6.0, 200.0, 406.0] { line(c, [x, 150.0, x, 400.0], "#1f1a4a", 6) }
  let col: [String] = ["#ffd98a", "#ff9ec4", "#a9d8ff", "#ffe9b8"]
  bulbs(c, -6, 152, 200, 152, 44, 9, col, t, 1.15, 1, "#1f1a4a", 5)
  bulbs(c, 200, 152, 406, 152, 44, 9, col, t + 1, 1.15, 1, "#1f1a4a", 5)
  glow(c, 200, 320, 230, "#ffb07a", 0.32)
  box(c, -80, 368, 560, 400, lg(c, 0, 368, 0, 640, "#6a3f72", "#2a1f55"))
  box(c, -80, 344, 560, 30, "#4a357a")
  box(c, -80, 338, 560, 9, "#7a5aa0", 3)
  people.forEachI { (p0: [String], i: Double) -> Void in
    let h = p0[0]
    let top = p0[1]
    let k = p0[2]
    let x = 60 + i * 70
    let b = abs(sin(t * 1.6 + i * 1.1)) * 4
    pal(c, x, 322 - b + (i % 2) * 7, 1.08, h, top, k)
  }
  do {
    let i = 2.0
    let x = 200.0
    let b = abs(sin(t * 1.6 + i * 1.1)) * 4
    line(c, [x + 30, 352 - b, x + 50, 306 - b, x + 56, 276 - b + sin(t * 3) * 3], "#b97a55", 10)
    box(c, x + 47, 254 - b + sin(t * 3) * 3, 17, 24, "#ff8f7a", 4)
  }
  box(c, 118, 398, 164, 12, "#c98f63", 5)
  for (x, w, h, cc) in [(132.0, 40.0, 15.0, "#ffd166"), (184.0, 24.0, 23.0, "#8fd0a0"), (218.0, 50.0, 13.0, "#ff8f7a")] {
    box(c, x, 398 - h, w, h, cc, 5)
  }
}
private let movie_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#2a1236", "#5a1f3e", "#2a1030"])
  let f = 0.75 + 0.12 * sin(t * 1.9) + 0.08 * sin(t * 5.3)
  glow(c, 200, 180, 270, "#7ab8ff", 0.34 * f)
  box(c, 50, 66, 300, 180, "#120a20", 10)
  c.save()
  rr(c, 58, 74, 284, 164, 5)
  c.clip()
  c.fillStyle = lg(c, 0, 74, 0, 238, "#2f3f8f", "#ff8f8a", "#ffd48a")
  c.fillRect(58, 74, 284, 164)
  circle(c, 246, 170, 28)
  fill(c, "#fff3c4")
  for i in stride(from: 0.0, to: 6, by: 1) {
    let x = 40 + ((i * 74 + t * 8) % 400)
    box(c, x, 198 - (i * 31 % 40), 46, 80, "#5a3a7a")
  }
  c.fillStyle = "#241038"
  c.fillRect(58, 222, 284, 20)
  for q9 in [[186.0, 1.0], [214.0, 0.94]] {
    let x = q9[0]
    let s = q9[1]
    circle(c, x, 196, 9 * s)
    c.fill()
    rr(c, x - 11 * s, 204, 22 * s, 30, 8)
    c.fill()
  }
  line(c, [192.0, 214.0, 209.0, 214.0], "#241038", 5)
  c.restore()
  c.save()
  c.globalCompositeOperation = .lighter
  poly(c, [200.0, 640.0, 58.0, 238.0, 342.0, 238.0], rgba("#9fc4ff", 0.055 * f))
  c.restore()
  box(c, 34, 336, 332, 92, lg(c, 0, 336, 0, 428, "#c2446a", "#8a2a54"), 26)
  box(c, 20, 358, 46, 80, "#a83a62", 20)
  box(c, 334, 358, 46, 80, "#a83a62", 20)
  for (i, x) in [112.0, 200.0, 288.0].entries() {
    let p = people[(i * 2 + 1) % 5]
    pal(c, x, 322 + sin(t * 1.2 + i) * 1.5, 1.3, p[0], p[1], p[2])
    c.strokeStyle = rgba("#a9ccff", 0.5 * f)
    c.lineWidth = 2.5
    c.beginPath()
    c.arc(x, 298, 25, -2.5, -0.65)
    c.stroke()
  }
  box(c, 34, 366, 332, 92, lg(c, 0, 366, 0, 458, "#d6587c", "#8a2a54"), 26)
  c.save()
  c.translate(200, 376)
  poly(c, [-36.0, -30.0, 36.0, -30.0, 27.0, 32.0, -27.0, 32.0], "#fff6e8")
  for i in stride(from: 0.0, to: 4, by: 1) {
    poly(c, [-28 + i * 18, -30.0, -19 + i * 18, -30.0, -17 + i * 14, 32.0, -23 + i * 13, 32.0], "#e8504a")
  }
  for i in stride(from: 0.0, to: 15, by: 1) {
    circle(c, -31 + (i * 17) % 64, -34 - (i % 3) * 7, 8)
    fill(c, i % 2 != 0 ? "#fff0c0" : "#ffe08f")
  }
  for i in stride(from: 0.0, to: 3, by: 1) {
    let q = (t * 0.42 + i / 3) % 1
    circle(c, (i - 1) * 40 * q, -52 - sin(q * Double.pi) * 52, 6.5)
    fill(c, rgba("#fff0c0", min(1, (1 - q) * 4)))
  }
  c.restore()
}
private let repot_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#e4f4d8", "#bfe2ba", "#7ab08a"])
  box(c, 60, 48, 280, 220, "#ffffff", 12)
  c.save()
  rr(c, 70, 58, 260, 200, 6)
  c.clip()
  c.fillStyle = lg(c, 0, 58, 0, 258, "#a8def2", "#f6fbe6")
  c.fillRect(70, 58, 260, 200)
  drawDrift(c, cloudsDay(), t, VW)
  for i in stride(from: 0.0, to: 6, by: 1) {
    circle(c, 80 + i * 52, 262, 38 + i % 2 * 12)
    fill(c, i % 2 != 0 ? "#8fcf94" : "#79bf86")
  }
  c.restore()
  box(c, 196, 58, 8, 200, "#ffffff")
  poly(c, [100.0, 58.0, 170.0, 58.0, 330.0, 420.0, 210.0, 420.0], "rgba(255,250,210,.3)")
  box(c, -80, 372, 560, 400, lg(c, 0, 372, 0, 640, "#d9a06a", "#9a6440"))
  box(c, -80, 366, 560, 9, "#efc08a")
  let g = smooth(0, 2.6, t)
  let gr: [String] = ["#4fa35c", "#3f8f50", "#74bf68"]
  c.strokeStyle = "#3f7f48"
  c.lineWidth = 5
  c.lineCap = "round"
  let L: [[Double]] = [[-2.6, 118.0, 66.0], [-2.12, 156.0, 74.0], [-1.6, 182.0, 78.0], [-1.08, 152.0, 72.0], [-0.55, 114.0, 64.0], [-1.85, 98.0, 56.0], [-1.3, 92.0, 54.0]]
  L.forEachI { (p0: [Double], i: Double) -> Void in
    let a = p0[0]
    let d = p0[1]
    let l = p0[2]
    let s = sin(t * 0.9 + i) * 0.035
    let k = clamp(g * 1.6 - i * 0.08)
    let x = 200 + cos(a + s) * d * k
    let y = 304 + sin(a + s) * d * k
    c.strokeStyle = "#3f7f48"
    c.lineWidth = 5
    c.beginPath()
    c.moveTo(200, 306)
    c.quadraticCurveTo(200 + cos(a) * d * 0.25, 304 + sin(a) * d * 0.7, x, y)
    c.stroke()
    leaf(c, x - cos(a) * 12, y - sin(a) * 12, l * k, a + (i % 2 != 0 ? 0.4 : -0.3) + s * 2, gr[i % 3])
  }
  ell(c, 200, 306, 58, 11)
  fill(c, "#6b4330")
  poly(c, [136.0, 304.0, 264.0, 304.0, 248.0, 396.0, 152.0, 396.0], lg(c, 136, 0, 264, 0, "#ec8a66", "#c25f46"))
  box(c, 128, 298, 144, 22, "#f2a07c", 6)
  c.strokeStyle = "rgba(255,255,255,.55)"
  c.lineWidth = 3.5
  c.beginPath()
  for i in stride(from: 0.0, through: 8, by: 1) { c.lineTo(146 + i * 13.5, 350.0 + (i % 2 != 0 ? -8.0 : 8.0)) }
  c.stroke()
  c.save()
  c.translate(320, 372)
  c.rotate(-0.36 + 0.05 * sin(t * 1.3))
  box(c, -28, -58, 58, 52, "#5f9ec8", 10)
  line(c, [-28.0, -26.0, -66.0, -56.0], "#5f9ec8", 9)
  poly(c, [-60.0, -66.0, -78.0, -52.0, -66.0, -42.0], "#78b4da")
  c.strokeStyle = "#5f9ec8"
  c.lineWidth = 7
  c.beginPath()
  c.arc(28, -34, 17, -1.5, 1.5)
  c.stroke()
  c.restore()
  for i in stride(from: 0.0, to: 12, by: 1) {
    let q = (t * 1.15 + i / 12) % 1
    ell(c, 252 - q * 24 + (i % 4) * 3, 296 + q * 12 - (1 - q) * 9, 1.8, 4)
    fill(c, rgba("#8fd0f2", 0.9 * (1 - q)))
  }
  line(c, [62.0, 398.0, 102.0, 384.0], "#8a5a3f", 9)
  poly(c, [100.0, 372.0, 138.0, 374.0, 146.0, 384.0, 136.0, 391.0, 102.0, 394.0], "#b8c0cc")
}
private let turf_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#0e1838", "#1a3a4e", "#2f8a52"])
  drawStars(c, starry(), t, 0.5)
  for x in [38.0, 362.0] {
    line(c, [x, 400.0, x, 74.0], "#3a4a6a", 6)
    box(c, x - 29, 48, 58, 34, "#2a3856", 5)
    for i in stride(from: 0.0, to: 6, by: 1) {
      let a = x - 19 + (i % 3) * 19
      let b = 57 + floor(i / 3) * 15
      circle(c, a, b, 6)
      fill(c, "#fffbe0")
    }
    glow(c, x, 65, 130, "#f2ffe0", 0.75)
    c.save()
    c.globalCompositeOperation = .lighter
    poly(c, x < 200 ? [x, 70.0, 60.0, 430.0, 380.0, 430.0] : [x, 70.0, 20.0, 430.0, 340.0, 430.0], rgba("#dfffd6", 0.075))
    c.restore()
  }
  c.fillStyle = "rgba(200,220,255,.18)"
  c.strokeStyle = "rgba(200,220,255,.17)"
  c.lineWidth = 1.2
  c.beginPath()
  for i in stride(from: -8.0, to: 34, by: 1) {
    c.moveTo(i * 15, 130)
    c.lineTo(i * 15 + 160, 306)
    c.moveTo(i * 15 + 160, 130)
    c.lineTo(i * 15, 306)
  }
  c.stroke()
  c.fillStyle = lg(c, 0, 296, 0, 640, "#2f9a5a", "#1c6a44")
  c.fillRect(-80, 296, 560, 400)
  for i in stride(from: 0.0, to: 6, by: 1) {
    poly(c, [-80 + i * 110, 296.0, -26 + i * 110, 296.0, -90 + i * 150, 640.0, -170 + i * 150, 640.0], "rgba(255,255,255,.055)")
  }
  c.strokeStyle = "rgba(255,255,255,.75)"
  c.lineWidth = 3
  ell(c, 200, 398, 104, 26)
  c.stroke()
  line(c, [-80.0, 398.0, 480.0, 398.0], "rgba(255,255,255,.55)", 3)
  line(c, [128.0, 298.0, 128.0, 228.0, 272.0, 228.0, 272.0, 298.0], "#ffffff", 5)
  c.strokeStyle = "rgba(255,255,255,.3)"
  c.lineWidth = 1
  c.beginPath()
  for i in stride(from: 1.0, to: 9, by: 1) {
    c.moveTo(128 + i * 16, 230)
    c.lineTo(128 + i * 16, 298)
  }
  for i in stride(from: 1.0, to: 5, by: 1) {
    c.moveTo(130, 228 + i * 14)
    c.lineTo(270, 228 + i * 14)
  }
  c.stroke()
  let q = (t * 0.36) % 1
  func run(_ x: Double, _ y: Double, _ s: Double, _ col: String, _ ph: Double, _ k: Double) {
    let w = sin(t * 7 + ph) * 13
    let hop = abs(cos(t * 7 + ph)) * 4
    c.save()
    c.translate(x, y)
    ell(c, 0, 4, 20 * s, 5 * s)
    fill(c, "rgba(8,30,30,.35)")
    c.translate(0, -hop * s)
    c.scale(s * k, s)
    line(c, [0.0, -34.0, 5 + w * 0.5, -18.0, w, 0.0], "#a86a48", 7)
    line(c, [0.0, -34.0, 4 - w * 0.5, -18.0, -w - 3, -3.0], "#8f5a3c", 7)
    line(c, [0.0, -34.0, 3 + w * 0.3, -24.0], "#1f2a4a", 11)
    box(c, -11, -72, 22, 40, col, 8)
    line(c, [4.0, -64.0, 15 - w * 0.6, -48.0], "#a86a48", 6)
    circle(c, 2, -82, 10)
    fill(c, "#2b1d1a")
    circle(c, 5, -80, 7.5)
    fill(c, "#a86a48")
    c.restore()
  }
  run(96 + sin(t * 0.8) * 20, 344, 0.9, "#ffd166", 1, 1)
  run(312 - sin(t * 0.7) * 24, 362, 1, "#6fb7ff", 3, -1)
  run(206 + sin(t * 0.5) * 40, 420, 1.35, "#ff7a6a", 0, 1)
  let bx = 90 + q * 222
  let by = 366 - sin(q * Double.pi) * 118
  ell(c, bx, 372, 13, 4)
  fill(c, "rgba(8,30,30,.3)")
  circle(c, bx, by, 13)
  fill(c, "#ffffff")
  c.save()
  c.translate(bx, by)
  c.rotate(t * 5)
  c.fillStyle = "#1f2a3a"
  for i in stride(from: 0.0, to: 5, by: 1) {
    circle(c, cos(i * TAU / 5) * 9, sin(i * TAU / 5) * 9, 2.7)
    c.fill()
  }
  circle(c, 0, 0, 3.2)
  c.fill()
  c.restore()
}
private let hills_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#8fd4e4", "#f2f0d8", "#7ab8a0"])
  sun(c, 110, 96, 25, "#fffbe6", "#ffe08a", "#fff2c0", t, 0.45)
  drawDrift(c, cloudsDay(), t, VW)
  poly(c, [150.0, 300.0, 268.0, 96.0, 390.0, 300.0], lg(c, 0, 96, 0, 300, "#8aa8d8", "#a9cbe0"))
  poly(c, [228.0, 165.0, 268.0, 96.0, 312.0, 168.0, 290.0, 158.0, 274.0, 176.0, 256.0, 158.0, 244.0, 172.0], "#ffffff")
  poly(c, [-40.0, 320.0, 70.0, 150.0, 190.0, 320.0], "#9cc0de")
  poly(c, [44.0, 190.0, 70.0, 150.0, 98.0, 190.0, 80.0, 184.0, 68.0, 196.0, 58.0, 182.0], "#ffffff")
  for (y, a, col, col2, l) in [(272.0, 20.0, "#7fc0a4", "#a9d8b4", 210.0), (316.0, 16.0, "#54a382", "#7abf94", 160.0)] {
    c.beginPath()
    c.moveTo(-80, 640)
    for x in stride(from: -80.0, through: 480, by: 8) { c.lineTo(x, y + sin(x / l * TAU + y) * a) }
    c.lineTo(480, 640)
    fill(c, lg(c, 0, y - a, 0, y + 90, col2, col))
  }
  for i in stride(from: 0.0, to: 14, by: 1) {
    pine(c, -10 + i * 32, 352 + sin(i * 2.3) * 12, 42 + (i * 13) % 26, i % 2 != 0 ? "#2f7a62" : "#3f8f70", i % 2 != 0 ? "#3f8f70" : "#54a382")
  }
  c.beginPath()
  c.moveTo(-80, 440)
  c.quadraticCurveTo(120, 350, 480, 396)
  c.lineTo(480, 700)
  c.lineTo(-80, 700)
  fill(c, "#3f8a62")
  c.strokeStyle = "#5a5f72"
  c.lineWidth = 46
  c.beginPath()
  c.moveTo(-80, 448)
  c.quadraticCurveTo(140, 372, 480, 420)
  c.stroke()
  c.save()
  c.strokeStyle = "#fff2c8"
  c.lineWidth = 3
  c.setLineDash([18.0, 14.0])
  c.lineDashOffset = t * 60
  c.beginPath()
  c.moveTo(-80, 448)
  c.quadraticCurveTo(140, 372, 480, 420)
  c.stroke()
  c.restore()
  c.save()
  c.translate(196 + sin(t * 0.5) * 14, 398 + sin(t * 9) * 0.9)
  c.rotate(-0.045)
  box(c, -88, -76, 176, 70, lg(c, 0, -76, 0, -6, "#ff8f6a", "#e2604a"), 14)
  box(c, -88, -34, 176, 10, "#fff2dc")
  for i in stride(from: 0.0, to: 4, by: 1) {
    box(c, -74 + i * 34, -66, 27, 25, lg(c, 0, -66, 0, -41, "#d8f2fa", "#a8d8ea"), 5)
    if i != 1 {
      circle(c, -60 + i * 34, -49, 8)
      fill(c, "#3a2620")
      box(c, -69 + i * 34, -43, 18, 3, tops[i + 2])
    }
  }
  box(c, 62, -66, 26, 34, "#c8ecf6", 6)
  for (x, w, h, col) in [(-62.0, 40.0, 18.0, "#5f8fd0"), (-18.0, 30.0, 23.0, "#ffd166"), (16.0, 40.0, 15.0, "#8fd0a0")] {
    box(c, x, -76 - h, w, h, col, 5)
  }
  line(c, [-68.0, -78.0, 62.0, -78.0], "#5a3a4a", 3)
  for x in [-52.0, 52.0] {
    circle(c, x, -5, 15)
    fill(c, "#2a2438")
    circle(c, x, -5, 7)
    fill(c, "#cfc8dc")
    c.save()
    c.translate(x, -5)
    c.rotate(t * 5)
    line(c, [-5.0, 0.0, 5.0, 0.0], "#5a5270", 2)
    c.restore()
  }
  circle(c, 86, -20, 5)
  fill(c, "#fff3b0")
  c.restore()
  birds(c, 250, 130, t, "rgba(60,80,110,.6)", 5, 1.2)
}
private let golden_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#ff9f7a", "#ffcf8a", "#c2607a"])
  drawDrift(c, cloudsGold(), t, VW)
  sun(c, 200, 226, 48, "#fffbe0", "#ffc85a", "#ffd48a", t, 0.75)
  for q13 in [[-1.0, 0.0], [1.0, 400.0]] {
    let s = q13[0]
    let x0 = q13[1]
    for i in stride(from: 0.0, to: 4, by: 1) {
      let d = i / 4
      let x = x0 + s * -1 * (d * 118)
      let w = 84 - i * 13
      let h = 330 - i * 58
      let col = mix(["#a8485a", "#c2605a", "#8a3f62", "#d0785a"][i], "#ffb07a", d * 0.55)
      let L: Double = s < 0 ? x - 30 : x - w + 30
      box(c, L, 396 - h, w, h, col)
      for y in stride(from: 0.0, to: 7 - i, by: 1) {
        for q in stride(from: 0.0, to: 2, by: 1) {
          box(c, L + 12 + q * (w / 2.3), 414 - h + y * 40, w / 5, 22, (y + q + i) % 3 != 0 ? rgba("#5a2342", 0.42) : "#ffe2a0", 2)
        }
      }
      box(c, L - 4, 392 - h, w + 8, 7, mix(col, "#ffe2b8", 0.4), 2)
    }
  }
  poly(c, [118.0, 396.0, 282.0, 396.0, 480.0, 700.0, -80.0, 700.0], lg(c, 0, 396, 0, 640, "#ffb884", "#a8506a"))
  poly(c, [184.0, 396.0, 216.0, 396.0, 262.0, 700.0, 138.0, 700.0], "rgba(255,240,190,.4)")
  for y in [150.0, 178.0] {
    c.strokeStyle = "rgba(70,25,60,.55)"
    c.lineWidth = 1.8
    c.beginPath()
    c.moveTo(-20, y - 30)
    c.quadraticCurveTo(200, y + 44, 420, y - 40)
    c.stroke()
  }
  birds(c, 176 + sin(t * 0.12) * 40, 118, t, "rgba(90,30,60,.65)", 5, 1.3)
  glow(c, 200, 300, 230, "#ffd08a", 0.35)
  c.save()
  c.translate(200, 372)
  poly(c, [-20.0, 60.0, -34.0, 190.0, 44.0, 190.0, 22.0, 60.0], "rgba(90,30,70,.3)")
  line(c, [-8.0, -4.0, -12.0, 62.0], "#4a2850", 15)
  line(c, [9.0, -4.0, 13.0, 62.0], "#3f2148", 15)
  box(c, -24, -74, 48, 78, lg(c, -24, 0, 24, 0, "#fff0d4", "#f2b88a"), 16)
  circle(c, 0, -94, 19)
  fill(c, "#2e1a2e")
  box(c, -12, -90, 24, 17, "#2e1a2e", 7)
  line(c, [22.0, -60.0, 40.0, -78.0, 26.0, -96.0], "#f2c49a", 11)
  line(c, [-22.0, -60.0, -40.0, -78.0, -26.0, -96.0], "#fff0d4", 11)
  line(c, [-18.0, -66.0, 20.0, -10.0], "#e8504a", 3)
  c.restore()
  let sn = (t % 3.2) / 0.5
  if sn < 1 { glow(c, 200, 276, 170 * (0.4 + sn), "#ffffff", 0.9 * (1 - sn)) }
  c.save()
  c.translate(200, 262)
  rr(c, -24, -13, 48, 32, 6)
  fill(c, "#2a2038")
  box(c, -9, -19, 18, 8, "#2a2038", 2)
  circle(c, 0, 3, 11)
  fill(c, "#6a5a8a")
  circle(c, 0, 3, 6)
  fill(c, "#1a1228")
  circle(c, -3, 0, 2.2)
  fill(c, "#ffffff")
  c.restore()
}
private let chapter_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#3a2048", "#7a3f52", "#c2705a"])
  glow(c, 298, 130, 230, "#ffc26a", 0.75 + 0.03 * sin(t * 2.3))
  line(c, [298.0, 0.0, 298.0, 74.0], "#2a1838", 3)
  poly(c, [262.0, 122.0, 334.0, 122.0, 316.0, 72.0, 280.0, 72.0], "#f2a04a")
  ell(c, 298, 122, 36, 7)
  fill(c, "#fff0c0")
  for i in stride(from: 0.0, to: 9, by: 1) {
    let W = [18.0, 14.0, 22.0, 16.0, 20.0, 13.0, 19.0, 24.0, 15.0][i]
    let x = 28 + [0.0, 18.0, 32.0, 54.0, 70.0, 90.0, 103.0, 122.0, 146.0][i]
    let h = [70.0, 82.0, 64.0, 78.0, 72.0, 86.0, 66.0, 76.0, 80.0][i]
    box(c, x, 136 - h, W - 1, h, ["#e8705c", "#5f9ea8", "#f2c14e", "#8a6fc4", "#f5ead8", "#4d74b8", "#e79ab0", "#7fb069", "#ff8f7a"][i], 2)
    box(c, x + 3, 146 - h, W - 7, 3, "rgba(255,255,255,.55)")
  }
  box(c, 14, 136, 182, 9, "#c98a5a", 3)
  c.beginPath()
  c.moveTo(-60, 640)
  c.lineTo(-60, 372)
  c.bezierCurveTo(40, 322, 120, 352, 200, 346)
  c.bezierCurveTo(290, 340, 360, 326, 460, 368)
  c.lineTo(460, 640)
  fill(c, lg(c, 0, 330, 0, 640, "#ffb8a0", "#a8506a"))
  for i in stride(from: 0.0, to: 7, by: 1) {
    c.strokeStyle = "rgba(255,255,255,.28)"
    c.lineWidth = 3
    c.beginPath()
    c.moveTo(-60, 392 + i * 26)
    c.bezierCurveTo(100, 356 + i * 26, 260, 392 + i * 26, 460, 372 + i * 26)
    c.stroke()
  }
  c.save()
  c.translate(190, 300)
  c.rotate(-0.03)
  c.beginPath()
  c.moveTo(-122, 34)
  c.lineTo(-114, -54)
  c.lineTo(114, -54)
  c.lineTo(122, 34)
  c.closePath()
  fill(c, "#3f5f9e")
  for s in [-1.0, 1.0] {
    c.beginPath()
    c.moveTo(0, -44)
    c.bezierCurveTo(s * 34, -68, s * 80, -62, s * 108, -54)
    c.lineTo(s * 116, 28)
    c.bezierCurveTo(s * 80, 18, s * 32, 14, 0, 34)
    c.closePath()
    fill(c, lg(c, 0, 0, s * 110, 0, "#e6d0ac", "#fff8e8", "#fff2d8"))
    c.strokeStyle = "rgba(90,60,70,.4)"
    c.lineWidth = 2.2
    for i in stride(from: 0.0, to: 7, by: 1) {
      c.beginPath()
      c.moveTo(s * 14, -36 + i * 10)
      c.bezierCurveTo(s * 40, -50 + i * 10, s * 70, -50 + i * 10, s * (i == 6 ? 62.0 : 98.0), -45 + i * 10)
      c.stroke()
    }
  }
  let q = (t * 0.2) % 1
  let a = Double.pi * smooth(0.25, 0.75, q)
  if q > 0.25 && q < 0.75 {
    let X = cos(a) * 110
    let up = sin(a) * 44
    c.beginPath()
    c.moveTo(0, -44)
    c.quadraticCurveTo(X * 0.5, -66 - up, X, -54 - up)
    c.lineTo(X * 1.05, 28 - up)
    c.quadraticCurveTo(X * 0.5, 14 - up * 0.7, 0, 34)
    c.closePath()
    fill(c, "#fffaee")
    c.strokeStyle = "rgba(120,80,80,.25)"
    c.lineWidth = 1
    c.stroke()
  }
  poly(c, [40.0, 22.0, 54.0, 24.0, 54.0, 62.0, 47.0, 54.0, 40.0, 60.0], "#ff7a5c")
  c.restore()
  c.save()
  c.translate(330, 352)
  ell(c, 0, 24, 44, 9)
  fill(c, "rgba(70,20,50,.24)")
  box(c, -27, -28, 54, 52, lg(c, -27, 0, 27, 0, "#fff6e6", "#e2c4ae"), 12)
  c.strokeStyle = "#f4e2d0"
  c.lineWidth = 8
  c.beginPath()
  c.arc(28, -3, 13, -1.4, 1.4)
  c.stroke()
  ell(c, 0, -28, 27, 7)
  fill(c, "#fffaf0")
  ell(c, 0, -27, 22, 5)
  fill(c, "#a8603a")
  c.restore()
  for s in twinkle().slice(0, 18) {
    glow(c, 180 + s.x * 0.55, 90 + (s.y + t * 9 * s.s) % 260, 3 + s.r * 2, "#ffe2a6", 0.35 + 0.3 * sin(t * s.s + s.p))
  }
}
private let cook_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#fff0c8", "#ffcf9a", "#d07a5a"])
  for y in stride(from: 0.0, to: 6, by: 1) {
    for x in stride(from: -1.0, to: 9, by: 1) {
      box(c, x * 52 + (y % 2) * 26, y * 48 - 2, 49, 45, (x * 3 + y * 5) % 7 == 0 ? "#ffd9a8" : "rgba(255,255,255,.4)", 4)
    }
  }
  box(c, 24, 84, 352, 10, "#a8644a", 4)
  for q14 in [[52.0, 0.0], [96.0, 1.0], [140.0, 2.0]] {
    let x = q14[0]
    let k = q14[1]
    let a = sin(t * 1.1 + k) * 0.05
    c.save()
    c.translate(x, 90)
    c.rotate(a)
    line(c, [0.0, 0.0, 0.0, 40.0], "#7a5a6a", 5)
    if k == 0 {
      ell(c, 0, 54, 12, 17)
      fill(c, "#8a7a96")
    } else if k == 1 { box(c, -11, 36, 22, 34, "#c98f63", 5) } else {
      c.strokeStyle = "#8a7a96"
      c.lineWidth = 3
      ell(c, 0, 56, 11, 18)
      c.stroke()
      ell(c, 0, 56, 5, 18)
      c.stroke()
    }
    c.restore()
  }
  for (x, col) in [(250.0, "#5cae52"), (298.0, "#e8504a"), (342.0, "#f2c14e")] {
    box(c, x - 16, 50, 32, 34, "rgba(255,255,255,.75)", 6)
    box(c, x - 14, 62, 28, 20, col, 4)
    box(c, x - 14, 44, 28, 9, "#a8644a", 3)
  }
  box(c, -80, 368, 560, 400, lg(c, 0, 368, 0, 640, "#b8604a", "#7a3440"))
  box(c, -80, 360, 560, 12, "#ffe2bc", 4)
  people.slice(0, 3).forEachI { (p0: [String], i: Double) -> Void in
    let h = p0[0]
    let top = p0[1]
    let x = [82.0, 200.0, 318.0][i]
    let b = sin(t * 1.8 + i * 2) * 2
    let y = 262 + b
    c.beginPath()
    c.moveTo(x - 40, 362)
    c.bezierCurveTo(x - 42, y + 44, x - 26, y + 32, x, y + 30)
    c.bezierCurveTo(x + 26, y + 32, x + 42, y + 44, x + 40, 362)
    fill(c, top)
    if i == 1 {
      poly(c, [x - 20, y + 48, x + 20, y + 48, x + 24, 362.0, x - 24, 362.0], "#fff6e8")
      line(c, [x - 18, y + 48, x - 10, y + 31], "#fff6e8", 4)
      line(c, [x + 18, y + 48, x + 10, y + 31], "#fff6e8", 4)
    }
    box(c, x - 8, y + 14, 16, 22, "#a86a48", 6)
    if i != 1 {
      c.beginPath()
      c.moveTo(x - 27, y - 4)
      c.bezierCurveTo(x - 30, y - 42, x + 30, y - 42, x + 27, y - 4)
      c.bezierCurveTo(x + 30, y + 20, x + 27, y + 28, x + 20, y + 30)
      c.lineTo(x - 20, y + 30)
      c.bezierCurveTo(x - 27, y + 28, x - 30, y + 20, x - 27, y - 4)
      fill(c, i != 0 ? h : "#2b1d2e")
    }
    ell(c, x, y, 21, 24)
    fill(c, ["#b97a55", "#a86a48", "#c98a62"][i])
    c.beginPath()
    c.arc(x, y - 6, 23, Double.pi, 0)
    c.quadraticCurveTo(x + 10, y - 15, x - 4, y - 10)
    c.quadraticCurveTo(x - 16, y - 8, x - 23, y - 6)
    fill(c, i == 1 ? "#3a2620" : h)
    c.strokeStyle = "#3a1f28"
    c.lineWidth = 2.4
    c.lineCap = "round"
    for s in [-1.0, 1.0] {
      c.beginPath()
      c.arc(x + s * 8, y + 2, 3, Double.pi, 0)
      c.stroke()
      circle(c, x + s * 13, y + 8, 3.6)
      fill(c, "rgba(255,110,100,.35)")
    }
    c.strokeStyle = "#3a1f28"
    c.beginPath()
    c.arc(x, y + 8, 5.5, 0.2, Double.pi - 0.2)
    c.stroke()
  }
  box(c, 130, 318, 140, 50, lg(c, 130, 0, 270, 0, "#e8604a", "#b83a3e"), 12)
  box(c, 116, 326, 20, 11, "#8a2a34", 5)
  box(c, 264, 326, 20, 11, "#8a2a34", 5)
  ell(c, 200, 319, 70, 12)
  fill(c, "#ffb59a")
  ell(c, 200, 320, 62, 9)
  fill(c, "#d8432e")
  for i in stride(from: 0.0, to: 9, by: 1) {
    c.strokeStyle = "#ffe08f"
    c.lineWidth = 4
    c.beginPath()
    c.arc(152 + i * 12, 323, 9, Double.pi + sin(t + i) * 0.3, TAU)
    c.stroke()
  }
  steam(c, 176, 306, t, 0.4, 1.1)
  steam(c, 226, 304, t + 1.5, 0.4, 1.2)
  box(c, 24, 350, 88, 12, "#e2b06a", 5)
  let ch = abs(sin(t * 5)) * 11
  for i in stride(from: 0.0, to: 4, by: 1) {
    circle(c, 40 + i * 11, 345, 6.5)
    fill(c, "#ff6a4a")
    circle(c, 40 + i * 11, 345, 3.2)
    fill(c, "#ffb08a")
  }
  poly(c, [80.0, 346 - ch, 84.0, 326 - ch, 112.0, 332 - ch, 110.0, 346 - ch], "#e2e6ee")
  line(c, [111.0, 338 - ch, 126.0, 336 - ch], "#5a3a34", 8)
  for q16 in [[300.0, 11.0], [326.0, 13.0], [352.0, 10.0]] {
    let x = q16[0]
    let r = q16[1]
    circle(c, x, 361 - r, r)
    fill(c, "#e8504a")
    line(c, [x, 361 - r * 2, x + 3, 356 - r * 2], "#4f9d5a", 4)
  }
}
private let bookshop_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#ffe9c2", "#f2b98a", "#8a4f52"])
  var i = 0.0
  for r in stride(from: 0.0, to: 3, by: 1) {
    let y = 126 + r * 104
    box(c, -80, y - 104, 560, 104, r % 2 != 0 ? "#8a5444" : "#7d4a3f")
    var x = -14.0
    while x < 410 {
      let s = spines()[after(&i, 1) % 60]
      let w = s.w * 1.25
      let near = exp(-(((x - 200 - sin(t * 0.5 + r) * 150) / 22) ** 2)) * (r == 1 ? 1.0 : 0.0)
      c.save()
      if s.l {
        c.translate(x + 9, y)
        c.rotate(-0.2)
        c.translate(-x, -y)
      }
      box(c, x, y - s.h - near * 9, w, s.h, lg(c, x, 0, x + w, 0, mix(s.c, "#ffffff", 0.14), mix(s.c, "#3a1a2a", 0.15)), 2)
      box(c, x + 3, y - s.h * 0.82 - near * 9, w - 6, 4, "rgba(255,255,255,.55)")
      box(c, x + 3, y - s.h * 0.26 - near * 9, w - 6, 9, "rgba(255,240,210,.4)")
      c.restore()
      x += w + (s.l ? 18.0 : 1.5)
    }
    box(c, -80, y, 560, 11, "#c98a5a")
  }
  bulbs(c, -10, 8, 410, 8, 30, 13, ["#ffe2a0"], t, 1.1, 0.9, "#4a2a34", 3)
  box(c, -80, 345, 560, 400, lg(c, 0, 345, 0, 640, "#b0705a", "#5a3040"))
  var y = 432.0
  for q17 in (([(124.0, 21.0, "#4d74b8"), (112.0, 18.0, "#e8705c"), (118.0, 23.0, "#f2c14e"), (100.0, 17.0, "#7fb069"), (108.0, 19.0, "#8a6fc4")])).entries() {
    let k = q17.0
    let w = q17.1.0
    let h = q17.1.1
    let col = q17.1.2
    y -= h
    bookFlat(c, 38.0 + (k % 2 != 0 ? 9.0 : 0.0), y, w, h, col)
  }
  y = 432
  for q18 in (([(118.0, 22.0, "#e79ab0"), (106.0, 19.0, "#5f9ea8"), (112.0, 20.0, "#ff8f7a")])).entries() {
    let k = q18.0
    let w = q18.1.0
    let h = q18.1.1
    let col = q18.1.2
    y -= h
    bookFlat(c, 246.0 + (k % 2 != 0 ? 7.0 : 0.0), y, w, h, col)
  }
  do {
    let X = 302.0
    let Y = 371.0
    let tw = sin(t * 1.3)
    let b = 1 + 0.02 * sin(t * 2)
    c.save()
    c.translate(X, Y)
    c.scale(1.1, 1.1 * b)
    c.strokeStyle = "#f0a04c"
    c.lineWidth = 9
    c.lineCap = "round"
    c.beginPath()
    c.moveTo(24, -8)
    c.quadraticCurveTo(50, -10, 46 + tw * 6, -36 + tw * 4)
    c.stroke()
    ell(c, 2, -20, 25, 22)
    fill(c, "#f0a04c")
    circle(c, -6, -48, 17)
    fill(c, "#f0a04c")
    poly(c, [-21.0, -54.0, -20.0, -74.0, -7.0, -63.0], "#f0a04c")
    poly(c, [8.0, -54.0, 8.0, -74.0, -5.0, -63.0], "#f0a04c")
    ell(c, 0, -12, 13, 13)
    fill(c, "#fff0d8")
    ell(c, -6, -42, 8, 6)
    fill(c, "#fff0d8")
    let bl: Double = t % 4 > 3.85 ? 0.15 : 1.0
    for s in [-1.0, 1.0] {
      ell(c, -6 + s * 6.5, -50, 2.5, 3.4 * bl)
      fill(c, "#3a1f28")
    }
    poly(c, [-8.0, -45.0, -4.0, -45.0, -6.0, -42.5], "#e8705c")
    c.restore()
  }
}
private let sunrise_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#5a5aa8", "#ff9f9a", "#ffd9a0"])
  let r = smooth(0, 3.5, t)
  glow(c, 200, 270, 290, "#ffc07a", 0.65)
  rays(c, 200, 292 - r * 50, 330, "#ffe2a6", 0.65, t)
  drawDrift(c, cloudsDawn(), t, VW)
  sun(c, 200, 300 - r * 70, 42, "#fffbe6", "#ffc05a", "#ffd08a", t, 0.4)
  birds(c, 130 + sin(t * 0.1) * 30, 140, t, "rgba(80,50,100,.6)", 7, 1.3)
  for b in skylineA() {
    box(c, b.x, 340 - b.h * 0.7, b.w + 4, b.h, mix("#a8608e", "#8a5290", b.k))
    if b.k > 0.7 { box(c, b.x + 8, 330 - b.h * 0.7, 12, 11, "#8a5290") }
  }
  c.fillStyle = "rgba(255,214,180,.4)"
  for i in stride(from: 0.0, to: 4, by: 1) {
    ell(c, 200 + sin(t * 0.2 + i * 2) * 60, 318 + i * 8, 260, 9)
    c.fill()
  }
  poly(c, [-80.0, 336.0, 480.0, 336.0, 480.0, 700.0, -80.0, 700.0], lg(c, 0, 336, 0, 640, "#8a5a92", "#4a3a70"))
  poly(c, [168.0, 336.0, 232.0, 336.0, 430.0, 700.0, -30.0, 700.0], "#6a5088")
  for i in stride(from: 0.0, to: 6, by: 1) {
    let q = ((i / 6 + t * 0.09) % 1) ** 2
    let y = 336 + q * 330
    let w = 2 + q * 13
    poly(c, [200 - w / 2, y, 200 + w / 2, y, 200 + w * 0.7, y + 8 + q * 44, 200 - w * 0.7, y + 8 + q * 44], "rgba(255,240,214,.75)")
  }
  palm(c, 42, 372, 168, 20, sin(t * 0.8) * 0.05, "#5a3a62", "#4a4a80", "#5f5a92")
  palm(c, 366, 364, 140, -16, sin(t * 0.7 + 1) * 0.05, "#5a3a62", "#4a4a80", "#5f5a92")
  c.save()
  c.translate(292, 394)
  box(c, -44, -44, 88, 46, "#c2605a", 4)
  box(c, -50, -50, 100, 10, "#ffd9b0", 3)
  for i in stride(from: 0.0, to: 6, by: 1) {
    poly(c, [-56 + i * 19, -86.0, -37 + i * 19, -86.0, -34 + i * 17.5, -66.0, -51 + i * 17.5, -66.0], i % 2 != 0 ? "#fff2e0" : "#ff7a6a")
  }
  for x in [-46.0, 46.0] { line(c, [x, -68.0, x, 0.0], "#5a3a52", 4) }
  ell(c, -14, -55, 14, 10)
  fill(c, "#9a8ab8")
  box(c, -17, -71, 6, 8, "#9a8ab8", 2)
  steam(c, -14, -70, t, 0.42, 0.62)
  for x in [12.0, 24.0, 36.0] { box(c, x - 4, -60, 8, 11, "#e2a06a", 2) }
  glow(c, 0, -58, 64, "#ffc26a", 0.55)
  c.restore()
  c.save()
  c.translate(150 + sin(t * 0.35) * 8, 418)
  let w = sin(t * 3.2) * 11
  ell(c, 0, 3, 22, 5)
  fill(c, "rgba(40,20,60,.3)")
  line(c, [0.0, -42.0, w, 0.0], "#3a2a58", 9)
  line(c, [0.0, -42.0, -w, 0.0], "#2f2250", 9)
  box(c, -13, -88, 26, 50, "#ffd166", 10)
  line(c, [-8.0, -78.0, -14 - w * 0.6, -52.0], "#e8b84a", 7)
  circle(c, 0, -100, 12)
  fill(c, "#2b1d2e")
  c.restore()
}
private let payday_: Painter = { (c: C, t: Double, _: DayBits?) -> Void in
  back(c, ["#d8f2c8", "#9ad8a8", "#4f9a8a"])
  for i in stride(from: 0.0, to: 8, by: 1) { glow(c, (i * 83) % 400, 60 + (i * 57) % 260, 80, "#fff6b8", 0.3 + 0.1 * sin(t + i)) }
  let col: [String] = ["#ffd24a", "#ffc02e"]
  ell(c, 200, 402, 116, 17)
  fill(c, "rgba(20,70,60,.22)")
  let wob = sin(t * 2.4) * 0.012
  c.save()
  c.translate(200, 398)
  c.rotate(wob)
  c.beginPath()
  c.moveTo(-46, 0)
  c.bezierCurveTo(-122, -26, -112, -150, -38, -166)
  c.lineTo(38, -166)
  c.bezierCurveTo(112, -150, 122, -26, 46, 0)
  c.closePath()
  fill(c, lg(c, -100, 0, 104, 0, "#f2946a", "#d8643e", "#a8442e"))
  ell(c, 0, -168, 42, 12)
  fill(c, "#f2a27a")
  rr(c, -23, -172, 46, 7, 3.5)
  fill(c, "#6b2a22")
  c.strokeStyle = "#ffe2b0"
  c.lineWidth = 4
  for y in [-118.0, -42.0] {
    c.beginPath()
    c.moveTo(-94.0 + (y > -60 ? 6.0 : 0.0), y)
    c.quadraticCurveTo(0, y + 26, 94.0 - (y > -60 ? 6.0 : 0.0), y)
    c.stroke()
  }
  for i in stride(from: 0.0, to: 7, by: 1) {
    let x = -72 + i * 24
    let y = -68 + (1 - (x / 72) ** 2) * 14
    circle(c, x, y, 6.5)
    fill(c, i % 2 != 0 ? "#ffe2b0" : "#ffd166")
  }
  ell(c, -58, -112, 9, 26, 0.5)
  fill(c, "rgba(255,255,255,.24)")
  c.restore()
  for i in stride(from: 0.0, to: 5, by: 1) {
    let q = (t * 0.42 + i / 5) % 1
    let x = 200 + sin(i * 2.4) * 34 * (1 - q)
    let y = 6 + q * q * 222
    let sx = abs(cos(t * 4 + i * 1.3))
    c.save()
    c.globalAlpha = q > 0.94 ? (1 - q) / 0.06 : 1.0
    c.translate(x, y)
    c.scale(max(0.12, sx), 1)
    circle(c, 0, 0, 20)
    fill(c, lg(c, -18, -18, 18, 18, "#fff0a0", col[0], "#e89a1e"))
    circle(c, 0, 0, 15)
    c.strokeStyle = "rgba(160,90,10,.45)"
    c.lineWidth = 2
    c.stroke()
    c.fillStyle = "#a8641a"
    c.font = "560 20px 'Instrument Sans'"
    c.textAlign = "center"
    c.textBaseline = "middle"
    c.fillText("₹", 0, 1)
    c.restore()
  }
  for q19 in [[70.0, 5.0], [330.0, 3.0]] {
    let x = q19[0]
    let n = q19[1]
    for i in stride(from: 0.0, to: n, by: 1) {
      ell(c, x, 408 - i * 12, 28, 9)
      fill(c, "#e8a02a")
      ell(c, x, 404 - i * 12, 28, 9)
      fill(c, "#ffd24a")
      ell(c, x, 404 - i * 12, 20, 6)
      fill(c, "#ffe48a")
    }
  }
  let p: [String] = ["#ff8f7a", "#ffd166", "#a98bf0", "#6fb7ff"]
  for i in stride(from: 0.0, to: 18, by: 1) {
    let q = (t * 0.13 + i / 18) % 1
    c.save()
    c.translate(20 + (i * 71) % 370 + sin(t + i) * 12, q * 440 - 14)
    c.rotate(t * 1.5 + i)
    c.fillStyle = p[i % 4]
    c.globalAlpha = 0.9 * min(1, (1 - q) * 5)
    c.fillRect(-5, -3, 10, 6 * abs(cos(t * 2 + i)) + 1)
    c.restore()
  }
}
let VIGNETTES: [String: (C, Double, DayBits?) -> Void] = ["day": day_, "cafe": cafe_, "gig": gig_, "thrift": thrift_, "maggi": maggi_, "metro": metro_, "reset": reset_, "rooftop": rooftop_, "movie": movie_, "repot": repot_, "turf": turf_, "hills": hills_, "golden": golden_, "chapter": chapter_, "cook": cook_, "bookshop": bookshop_, "sunrise": sunrise_, "payday": payday_]
/// Where the picture's heart is: x, y, and how much of it a small round preview shows.
let FOCUS: [String: [Double]] = [
  "day": [200.0, 232.0, 150.0],
  "cafe": [160.0, 350.0, 92.0],
  "gig": [200.0, 230.0, 112.0],
  "thrift": [200.0, 230.0, 126.0],
  "maggi": [200.0, 262.0, 122.0],
  "metro": [200.0, 226.0, 104.0],
  "reset": [150.0, 220.0, 124.0],
  "rooftop": [200.0, 270.0, 122.0],
  "movie": [200.0, 200.0, 146.0],
  "repot": [200.0, 256.0, 142.0],
  "turf": [200.0, 330.0, 116.0],
  "hills": [196.0, 340.0, 122.0],
  "golden": [200.0, 280.0, 116.0],
  "chapter": [196.0, 280.0, 134.0],
  "cook": [200.0, 292.0, 118.0],
  "bookshop": [302.0, 340.0, 78.0],
  "sunrise": [200.0, 258.0, 116.0],
  "payday": [200.0, 290.0, 138.0]
]
/// Paints a story to fill w by h, leaning in towards its heart as slides pass.
func paintStory(_ c: C, _ key: String, _ w: Double, _ h: Double, _ t: Double, _ zoom: Double = 1, _ v: DayBits? = nil) {
  let s = max(w / VW, h / VH) * zoom
  let got20 = FOCUS[key]!
  let fx = got20[0]
  let fy = got20[1]
  let k = clamp((zoom - 1) * 3.2)
  let cx = VW / 2 + (fx - VW / 2) * k
  let cy = VH / 2 + (fy + 60 - VH / 2) * k * 0.55
  c.save()
  c.translate(w / 2, h / 2)
  c.scale(s, s)
  c.translate(-cx, -cy)
  VIGNETTES[key]!(c, t, v)
  c.restore()
}
func paintBubble(_ c: C, _ key: String, _ size: Double, _ t: Double, _ v: DayBits? = nil) {
  let got21 = FOCUS[key]!
  let x = got21[0]
  let y = got21[1]
  let r = got21[2]
  let s = size / 2 / r
  c.save()
  circle(c, size / 2, size / 2, size / 2)
  c.clip()
  c.translate(size / 2, size / 2)
  c.scale(s, s)
  c.translate(-x, -y)
  VIGNETTES[key]!(c, t, v)
  c.restore()
}
// ── Small things kept together ──
private final class CafeWalk {
  var v: Double
  var o: Double
  var c: String
  init(v: Double, o: Double, c: String) {
    self.v = v
    self.o = o
    self.c = c
  }
}
private final class SkylineA {
  var x: Double
  var w: Double
  var h: Double
  var k: Double
  init(x: Double, w: Double, h: Double, k: Double) {
    self.x = x
    self.w = w
    self.h = h
    self.k = k
  }
}
private final class Crowd {
  var x: Double
  var y: Double
  var s: Double
  var p: Double
  var up: Bool
  init(x: Double, y: Double, s: Double, p: Double, up: Bool) {
    self.x = x
    self.y = y
    self.s = s
    self.p = p
    self.up = up
  }
}
private final class Spine {
  var w: Double
  var h: Double
  var c: String
  var l: Bool
  init(w: Double, h: Double, c: String, l: Bool) {
    self.w = w
    self.h = h
    self.c = c
    self.l = l
  }
}
