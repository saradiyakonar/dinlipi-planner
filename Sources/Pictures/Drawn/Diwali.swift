@testable import Core
import Foundation
private final class P {
  var sky: [String]
  var far: String
  var mid: [String]
  var near: [String]
  var ledge: [String]
  var win: String
  var night: Double
  var dome: String
  init(sky: [String], far: String, mid: [String], near: [String], ledge: [String], win: String, night: Double, dome: String) {
    self.sky = sky
    self.far = far
    self.mid = mid
    self.near = near
    self.ledge = ledge
    self.win = win
    self.night = night
    self.dome = dome
  }
}
private let PAL: [String: P] = [
  "morning": P(sky: ["#a9b6e6", "#e6c9dc", "#ffd9b4", "#ffe7bf"], far: "#c5aac8", mid: ["#d99c92", "#b8788a"], near: ["#c4736a", "#94506a"], ledge: ["#e8a06a", "#b5604c"], win: "#7a4860", night: 0, dome: "#f6d9b0"),
  "noon": P(sky: ["#6fb1e8", "#b5d7ee", "#fbe7cd", "#ffe9c2"], far: "#cdb7cf", mid: ["#e6ab8e", "#c98381"], near: ["#d27f62", "#a35a60"], ledge: ["#f0ac68", "#c26c48"], win: "#83505c", night: 0, dome: "#fbe3b8"),
  "evening": P(sky: ["#241d58", "#6b3478", "#d65a6e", "#ff9d58"], far: "#6a3b74", mid: ["#59306a", "#3e2256"], near: ["#3d2157", "#281542"], ledge: ["#a4503f", "#5f2a42"], win: "#ffc566", night: 0.75, dome: "#7c4478"),
  "night": P(sky: ["#080a26", "#15123f", "#33205e", "#5f3069"], far: "#2b1f56", mid: ["#2c1f55", "#1e1541"], near: ["#1f1540", "#120c2a"], ledge: ["#7a3a36", "#3c1b32"], win: "#ffc566", night: 1, dome: "#3b2a66")
]
/// A clay lamp with a living flame.
func clayDiya(_ c: C, _ x: Double, _ y: Double, _ s: Double, _ k: Double, _ t: Double, _ j: Double, _ night: Double) {
  let g = clamp(k)
  let fl = 1 + 0.09 * sin(t * 8.3 + j * 2.1) + 0.05 * sin(t * 19 + j)
  let sw = sin(t * 2.6 + j * 1.4) * 1.6
  if g > 0.03 {
    glow(c, x + 14 * s, y - 18 * s, 78 * s * fl, "#ff9a3a", g * (0.3 + 0.3 * night))
    glow(c, x + 14 * s, y - 18 * s, 30 * s * fl, "#ffd98a", g * 0.62)
    c.save()
    c.translate(x, y + 9 * s)
    c.scale(1, 0.24)
    glow(c, 0, 0, 62 * s, "#ffb35a", g * 0.5)
    c.restore()
  }
  c.save()
  c.translate(x, y)
  c.scale(s, s)
  c.fillStyle = "rgba(40,10,30,.28)"
  ell(c, 1, 9, 19, 3.6)
  c.fill()
  c.beginPath()
  c.moveTo(-18, -4)
  c.bezierCurveTo(-16, 9, -7, 9, 0, 9)
  c.bezierCurveTo(9, 9, 16, 7, 22, -6)
  c.bezierCurveTo(14, -1, -10, -1, -18, -4)
  c.closePath()
  c.fillStyle = lg(c, -18, 0, 22, 4, mix("#e0834a", "#8a4038", night * 0.35), mix("#a8502f", "#4c2032", night * 0.35))
  c.fill()
  ell(c, 1, -4, 19.4, 4.4, -0.05)
  c.fillStyle = mix("#c4673c", "#6c3036", night * 0.35)
  c.fill()
  ell(c, 0.5, -3.8, 16, 3, -0.05)
  c.fillStyle = mix("#7a3a22", "#f2a640", g * 0.75)
  c.fill()
  c.fillStyle = "#fff4dc"
  for i in stride(from: -2.0, through: 2, by: 1) {
    circle(c, i * 6, 4.6 - abs(i) * 0.9, 1.05)
    c.fill()
  }
  c.strokeStyle = "#f6ead2"
  c.lineWidth = 1.7
  c.lineCap = "round"
  c.beginPath()
  c.moveTo(8, -4)
  c.quadraticCurveTo(13, -6, 14, -9.5)
  c.stroke()
  if g > 0.03 {
    c.translate(14, -9)
    for (q, col, a) in [(1.0, "#ff8a26", 0.92), (0.7, "#ffc44a", 1.0), (0.38, "#fffbe2", 1.0)] {
      let H = 22 * g * fl * q
      let W = 5.4 * g * q
      c.globalAlpha = a
      c.fillStyle = col
      c.beginPath()
      c.moveTo(0, 1.6)
      c.bezierCurveTo(-W * 1.5, -H * 0.12, -W * 0.7 + sw * 0.3, -H * 0.62, sw * q, -H)
      c.bezierCurveTo(W * 0.8 + sw * 0.3, -H * 0.55, W * 1.5, -H * 0.1, 0, 1.6)
      c.fill()
    }
  } else {
    c.fillStyle = "#3a2a2a"
    circle(c, 14, -10, 1.3)
    c.fill()
  }
  c.restore()
}
let diwali: Scene = Scene(id: "diwali", name: "Diwali", place: "Rooftops on the brightest night of the year", noun: ["diya", "diyas"], verb: "lit", finale: "Every diya is lit. Happy Diwali!", hue: 45, accent: 38, ink: [
  "morning": "dark",
  "noon": "dark",
  "evening": "light",
  "night": "light"
], make: { (k: Kit) -> Runtime in
  let w = k.w
  let h = k.h
  let u = k.u
  let r = k.r
  let tod = k.tod
  let p = PAL[tod]!
  let st = stars(r, 150, w, h * 0.5)
  var wins: [[Double]] = []
  let fw = Fireworks(["#ff6b7f", "#ffd166", "#6ee7d2", "#8fb4ff", "#e19bff", "#ffa45c", "#fff1b8"])
  let L0 = k.layer(0, { (c: C) -> Void in sky(c, w, h, p.sky, 0.78) })
  let L1 = k.layer(4, { (c: C) -> Void in
    let q: () -> Double = rng(3)
    c.fillStyle = p.far
    do {
      var x = -40.0
      while x < w + 60 {
        let W = (26 + q() * 44) * u
        let H = (54 + q() * 62) * u
        c.fillRect(x, h * 0.8 - H, W + 1, h)
        if q() < 0.3 { c.fillRect(x + W * 0.3, h * 0.8 - H - 9 * u, W * 0.26, 9 * u) }
        x += W
      }
    }
    let tx = w * 0.45
    let ty = h * 0.62
    c.beginPath()
    c.moveTo(tx - 58 * u, h)
    c.lineTo(tx - 58 * u, ty - 14 * u)
    c.quadraticCurveTo(tx, ty - 46 * u, tx + 58 * u, ty - 14 * u)
    c.lineTo(tx + 58 * u, h)
    c.fill()
    for q2 in [[-38.0, 0.5], [38.0, 0.5], [0.0, 1.0]] {
      let dx = q2[0]
      let s = q2[1]
      let X = tx + dx * u
      let B = ty - (s == 1 ? 32.0 : 16.0) * u
      let S = 58 * s * u
      c.beginPath()
      c.moveTo(X - S * 0.3, B)
      c.bezierCurveTo(X - S * 0.36, B - S * 0.6, X - S * 0.12, B - S * 0.95, X, B - S * 1.04)
      c.bezierCurveTo(X + S * 0.12, B - S * 0.95, X + S * 0.36, B - S * 0.6, X + S * 0.3, B)
      c.fill()
      c.fillRect(X - 1 * u, B - S * 1.04 - 11 * u * s, 2 * u, 12 * u * s)
      c.beginPath()
      c.moveTo(X + u, B - S * 1.04 - 11 * u * s)
      c.lineTo(X + 10 * u * s, B - S * 1.04 - 7 * u * s)
      c.lineTo(X + u, B - S * 1.04 - 4 * u * s)
      c.fill()
    }
  })
  var edges: [[Double]] = []
  let L2 = k.layer(9, { (c: C) -> Void in
    let q: () -> Double = rng(11)
    do {
      var x = -30.0
      while x < w + 40 {
        let W = (74 + q() * 78) * u
        let H = (58 + q() * 56) * u
        let y = h * 0.93 - H
        c.fillStyle = lg(c, 0, y, 0, h, p.mid[0], p.mid[1])
        c.fillRect(x, y, W + 1, h)
        c.fillStyle = mix(p.mid[0], "#ffffff", 0.1)
        c.fillRect(x - 2 * u, y - 4 * u, W + 4 * u, 5 * u)
        edges.push([x, y - 2 * u, W])
        if q() < 0.45 {
          let a = x + W * (0.2 + q() * 0.4)
          c.fillStyle = p.mid[1]
          c.fillRect(a, y - 24 * u, 22 * u, 20 * u)
          rr(c, a - 2 * u, y - 27 * u, 26 * u, 4 * u, 2)
          c.fill()
        } else if q() < 0.6 {
          let X = x + W * 0.5
          c.fillStyle = mix(p.dome, p.mid[0], 0.3)
          c.beginPath()
          c.moveTo(X - 17 * u, y - 4 * u)
          c.bezierCurveTo(X - 22 * u, y - 20 * u, X - 7 * u, y - 26 * u, X, y - 35 * u)
          c.bezierCurveTo(X + 7 * u, y - 26 * u, X + 22 * u, y - 20 * u, X + 17 * u, y - 4 * u)
          c.fill()
        }
        let n = floor(W / (22 * u))
        for a in stride(from: 0.0, to: n, by: 1) {
          for b in stride(from: 0.0, to: 3, by: 1) {
            let X = x + (a + 0.5) * W / n
            let Y = y + (15 + b * 24) * u
            if Y > h * 0.86 { continue }
            let on = q() < 0.72
            c.fillStyle = on || p.night == 0 ? (p.night != 0 ? p.win : rgba(p.win, 0.5)) : rgba("#120a2a", 0.45)
            c.beginPath()
            c.roundRect(X - 4.4 * u, Y - 6 * u, 8.8 * u, 13 * u, [4.4 * u, 4.4 * u, 0.0, 0.0])
            c.fill()
            if on { wins.push([X, Y, q()]) }
          }
        }
        x += W
      }
    }
  })
  let ly = h * 0.845
  let L3 = k.layer(18, { (c: C) -> Void in
    c.fillStyle = lg(c, 0, ly - 4 * u, 0, h, p.ledge[0], p.ledge[1])
    c.fillRect(-60, ly, w + 120, h)
    c.fillStyle = mix(p.ledge[0], "#ffe6b8", p.night != 0 ? 0.16 : 0.4)
    c.fillRect(-60, ly - 5 * u, w + 120, 9 * u)
    c.fillStyle = rgba("#2a0f2a", 0.18)
    c.fillRect(-60, ly + 4 * u, w + 120, 4 * u)
    c.strokeStyle = rgba("#fff0d8", p.night != 0 ? 0.42 : 0.75)
    c.lineWidth = 1.5 * u
    let y = ly + 30 * u
    for x in stride(from: -20.0, to: w + 40, by: 58 * u) {
      for i in stride(from: 0.0, to: 8, by: 1) {
        c.save()
        c.translate(x, y)
        c.rotate(i / 8 * TAU)
        c.beginPath()
        c.moveTo(3 * u, 0)
        c.quadraticCurveTo(8 * u, -4.4 * u, 14 * u, 0)
        c.quadraticCurveTo(8 * u, 4.4 * u, 3 * u, 0)
        c.stroke()
        c.restore()
      }
      circle(c, x, y, 2 * u)
      c.stroke()
      c.beginPath()
      c.moveTo(x + 18 * u, y)
      c.quadraticCurveTo(x + 24 * u, y - 9 * u, x + 29 * u, y)
      c.quadraticCurveTo(x + 34 * u, y + 9 * u, x + 40 * u, y)
      c.stroke()
    }
  })
  func mari(_ c: C, _ t: Double, _ px: Double) {
    for i in stride(from: 0.0, to: 6, by: 1) {
      let x0 = w * (i / 6) - px
      let x1 = w * ((i + 1) / 6) - px
      let n = 19.0
      for j in stride(from: 0.0, to: n, by: 1) {
        let q = (j + 0.5) / n
        let x = lerp(x0, x1, q)
        let y = ly + 5 * u + 4 * q * (1 - q) * 17 * u + sin(t * 1.3 + i + q * 4) * 0.7 * u
        circle(c, x, y, 3.5 * u)
        c.fillStyle = mix(j % 3 != 0 ? "#ff9f1c" : "#ffd23f", "#5a2040", p.night * 0.22)
        c.fill()
        circle(c, x, y, 1.6 * u)
        c.fillStyle = rgba("#fff0b0", 0.4)
        c.fill()
      }
    }
  }
  return Runtime(draw: { (f: Frame) -> Void in
    let c = f.c
    let t = f.t
    let dt = f.dt
    blit(f, L0)
    if p.night > 0.3 { drawStars(c, st, t, p.night * 0.9) }
    if tod == "morning" || tod == "noon" { sun(c, w * 0.66, h * (tod == "noon" ? 0.2 : 0.32), 20 * u, "#fffbe6", "#ffd97a", "#ffe2a0", t, 0.45) }
    if dt != 0 && f.finT < 1.2 && f.finT - dt <= 0 { for i in stride(from: 0.0, to: 4, by: 1) { fw.launch(w, h, u, w * (0.36 + i * 0.16)) } }
    if f.fin > 0.1 { fw.next = min(fw.next, 0.9) }
    fw.step(dt, w, h, u, p.night != 0 ? lerp(3.6, 0.6, f.fin) : f.fin != 0 ? 1.1 : 1.0e9)
    blit(f, L1)
    fw.draw(c, u)
    if p.night != 0 { glow(c, w * 0.45 - f.px * 4, h * 0.6, 130 * u, "#ffa85a", 0.22 * p.night) }
    blit(f, L2)
    if p.night != 0 {
      for q3 in wins {
        let x = q3[0]
        let y = q3[1]
        let q = q3[2]
        glow(c, x - f.px * 9, y - f.py * 4, 15 * u, "#ffb554", p.night * (0.24 + 0.09 * sin(t * (1 + q) + q * 20)))
      }
    }
    for q4 in edges {
      let x = q4[0]
      let y = q4[1]
      let W = q4[2]
      bulbs(c, x - f.px * 9, y - f.py * 4, x + W - f.px * 9, y - f.py * 4, 8 * u, rnd(W / (9 * u)), ["#ffd166", "#ff7a90", "#74e0c8", "#ffb84d"], t, u, p.night, "#2a1a3a", 1.35)
    }
    blit(f, L3)
    mari(c, t, f.px * 18)
    let xs = spread(f.items.len, w * 0.045, w * 0.955, 14)
    f.items.forEachI { (i: Item, j: Double) -> Void in
      let x = xs[j] - f.px * 18
      let y = ly - 9 * u - f.py * 7
      let s = 1.06 * u * (1 + i.hover * 0.1)
      clayDiya(c, x, y, s, i.k, t, j, p.night)
      i.x = x
      i.y = y - 8 * u
      i.r = 23 * u
      if i.pop != 0 {
        glow(c, x + 14 * s, y - 20 * s, 84 * u * (1.35 - i.pop), "#ffd08a", i.pop * 0.8)
        for q in stride(from: 0.0, to: 10, by: 1) {
          let a = -Double.pi * (q + 0.5) / 10
          let d = (1 - i.pop) * 54 * u
          glow(c, x + 14 * s + cos(a) * d, y - 16 * s + sin(a) * d + (1 - i.pop) ** 2 * 26 * u, 4 * u, "#ffe2a0", i.pop)
        }
      }
    }
  }, click: { (x: Double, y: Double) -> Void in if y < h * 0.7 { fw.burst(x, y, fw.cols[floor(chance() * 7)], u) } })
})
// ── Small things kept together ──
private final class Diwali {
  var click: (Double, Double) -> Void
  var draw: (Frame) -> Void
  init(click: @escaping (Double, Double) -> Void, draw: @escaping (Frame) -> Void) {
    self.click = click
    self.draw = draw
  }
}
