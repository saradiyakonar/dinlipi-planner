@testable import Core
import Foundation
private final class P {
  var sky: [String]
  var far: String
  var dome: [String]
  var wall: [String]
  var gold: String
  var win: String
  var floor: [String]
  var night: Double
  var cloud: (String, String, Double)
  var brass: [String]
  init(sky: [String], far: String, dome: [String], wall: [String], gold: String, win: String, floor: [String], night: Double, cloud: (String, String, Double), brass: [String]) {
    self.sky = sky
    self.far = far
    self.dome = dome
    self.wall = wall
    self.gold = gold
    self.win = win
    self.floor = floor
    self.night = night
    self.cloud = cloud
    self.brass = brass
  }
}
private let PAL: [String: P] = [
  "morning": P(sky: ["#8fc7d8", "#cfe5df", "#fff0d2", "#ffe0b0"], far: "#b7cfc6", dome: ["#ffffff", "#cfdfe0"], wall: ["#fbf1dc", "#dcc7a6"], gold: "#d9a441", win: "#6f98a0", floor: ["#dcc9a8", "#b89a78"], night: 0, cloud: ("#ffffff", "#ffeeda", 0.95), brass: ["#e8bf62", "#a9762c"]),
  "noon": P(sky: ["#4aa9cf", "#93d2e0", "#dcf0e6", "#fbf4da"], far: "#a9d2c6", dome: ["#ffffff", "#cbe2e8"], wall: ["#fff7e4", "#e6d2ae"], gold: "#e0ab42", win: "#639aa8", floor: ["#e6d5b2", "#c4a682"], night: 0, cloud: ("#ffffff", "#e2f3f3", 1.0), brass: ["#efc766", "#b07d2e"]),
  "evening": P(sky: ["#1f3a68", "#59608f", "#d9886f", "#ffcf8c"], far: "#5f6488", dome: ["#e9c2b0", "#8f7596"], wall: ["#b78a8c", "#77587a"], gold: "#ffcf74", win: "#ffd383", floor: ["#7a5c78", "#4b3a5c"], night: 0.6, cloud: ("#ffcfae", "#a4789c", 0.7), brass: ["#d9a45a", "#7c4f3a"]),
  "night": P(sky: ["#071b30", "#0f3148", "#1f5460", "#4a8078"], far: "#143c4c", dome: ["#a9c4c8", "#3f6b78"], wall: ["#3c6470", "#1d3f50"], gold: "#ffd884", win: "#ffd383", floor: ["#1c3f4c", "#0d2632"], night: 1, cloud: ("#5a8a96", "#2f5a68", 0.4), brass: ["#c39a55", "#5a4a3c"])
]
private let GL: [String] = ["#ffb03a", "#35c9a8", "#ff6f7d", "#54a8ff", "#ffd95a", "#b584ff", "#ff8f4a"]
private func fanous(_ c: C, _ x: Double, _ y: Double, _ s: Double, _ k: Double, _ col: String, _ a: Double, _ p: P) {
  let g = clamp(k)
  if g > 0.02 {
    glow(c, x, y + 24 * s, 66 * s, col, g * (0.26 + 0.34 * p.night))
    glow(c, x, y + 24 * s, 26 * s, "#fff0c0", g * 0.6)
  }
  c.save()
  c.translate(x, y)
  c.rotate(a)
  c.scale(s, s)
  let b = lg(c, -12, 0, 12, 0, p.brass[0], mix(p.brass[0], "#ffffff", 0.25), p.brass[1])
  c.strokeStyle = p.brass[1]
  c.lineWidth = 1.4
  c.beginPath()
  c.arc(0, -1, 3.2, 0, TAU)
  c.stroke()
  c.fillStyle = b
  c.beginPath()
  c.moveTo(-10, 12)
  c.bezierCurveTo(-9, 5, -2, 6, 0, 1.5)
  c.bezierCurveTo(2, 6, 9, 5, 10, 12)
  c.closePath()
  c.fill()
  rr(c, -12, 11.4, 24, 2.8, 1)
  c.fill()
  c.beginPath()
  c.moveTo(-10.4, 14)
  c.lineTo(-13, 25)
  c.lineTo(-8.4, 37)
  c.lineTo(8.4, 37)
  c.lineTo(13, 25)
  c.lineTo(10.4, 14)
  c.closePath()
  c.fillStyle = lg(c, 0, 14, 0, 37, mix(mix(col, "#3c4a5c", 0.62), mix(col, "#ffffff", 0.18), g), mix(mix(col, "#2c3a4c", 0.7), col, g))
  c.fill()
  if g > 0.02 {
    let q = c.createRadialGradient(0, 27, 1, 0, 27, 13)
    q.addColorStop(0, rgba("#fffbe0", g))
    q.addColorStop(1, "rgba(255,240,180,0)")
    c.fillStyle = q
    c.fill()
  }
  c.strokeStyle = b
  c.lineWidth = 1.5
  c.stroke()
  c.beginPath()
  c.moveTo(-3.8, 14)
  c.lineTo(-4.8, 25)
  c.lineTo(-3, 37)
  c.moveTo(3.8, 14)
  c.lineTo(4.8, 25)
  c.lineTo(3, 37)
  c.moveTo(-13, 25)
  c.lineTo(13, 25)
  c.stroke()
  c.fillStyle = b
  rr(c, -10, 36.4, 20, 3, 1)
  c.fill()
  c.beginPath()
  c.moveTo(-6, 39)
  c.quadraticCurveTo(0, 46, 6, 39)
  c.fill()
  circle(c, 0, 45, 1.7)
  c.fill()
  c.restore()
}
let eid: Scene = Scene(id: "eid", name: "Eid", place: "New moon over an old city", noun: ["lantern", "lanterns"], verb: "glowing", finale: "Every lantern is glowing. Eid Mubarak!", hue: 175, accent: 170, ink: [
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
  let st = stars(r, 200, w, h * 0.6)
  let gy = h * 0.86
  let X = w * 0.56
  var wins: [[Double]] = []
  func onion(_ c: C, _ x: Double, _ y: Double, _ W: Double, _ H: Double, _ col: [String] = p.dome) {
    c.fillStyle = lg(c, x - W / 2, 0, x + W / 2, 0, stop(nil, col[0]), stop(0.4, mix(col[0], col[1], 0.2)), stop(nil, col[1]))
    c.beginPath()
    c.moveTo(x - W * 0.4, y)
    c.bezierCurveTo(x - W * 0.66, y - H * 0.34, x - W * 0.4, y - H * 0.7, x, y - H)
    c.bezierCurveTo(x + W * 0.4, y - H * 0.7, x + W * 0.66, y - H * 0.34, x + W * 0.4, y)
    c.closePath()
    c.fill()
    c.fillStyle = p.gold
    c.fillRect(x - 0.9 * u, y - H - 13 * u, 1.8 * u, 15 * u)
    circle(c, x, y - H - 4 * u, 2.2 * u)
    c.fill()
    c.beginPath()
    c.arc(x, y - H - 16 * u, 4 * u, 0.6, Double.pi * 2 - 1.8)
    c.lineWidth = 1.6 * u
    c.strokeStyle = p.gold
    c.stroke()
  }
  func arch(_ c: C, _ x: Double, _ y: Double, _ W: Double, _ H: Double) {
    c.beginPath()
    c.moveTo(x - W / 2, y)
    c.lineTo(x - W / 2, y - H * 0.55)
    c.bezierCurveTo(x - W / 2, y - H * 0.8, x - W * 0.12, y - H * 0.88, x, y - H)
    c.bezierCurveTo(x + W * 0.12, y - H * 0.88, x + W / 2, y - H * 0.8, x + W / 2, y - H * 0.55)
    c.lineTo(x + W / 2, y)
    c.closePath()
  }
  let L0 = k.layer(0, { (c: C) -> Void in sky(c, w, h, p.sky, 0.8) })
  let L1 = k.layer(4, { (c: C) -> Void in
    let q: () -> Double = rng(7)
    c.fillStyle = p.far
    do {
      var x = -40.0
      while x < w + 60 {
        let W = (30 + q() * 46) * u
        let H = (34 + q() * 46) * u
        c.fillRect(x, gy - H, W + 1, H)
        if q() < 0.3 {
          c.beginPath()
          c.moveTo(x + W * 0.16, gy - H)
          c.bezierCurveTo(x, gy - H - W * 0.3, x + W * 0.36, gy - H - W * 0.5, x + W / 2, gy - H - W * 0.72)
          c.bezierCurveTo(x + W * 0.64, gy - H - W * 0.5, x + W, gy - H - W * 0.3, x + W * 0.84, gy - H)
          c.fill()
        } else if q() < 0.2 {
          c.fillRect(x + W / 2 - 4 * u, gy - H - 50 * u, 8 * u, 52 * u)
          c.beginPath()
          c.arc(x + W / 2, gy - H - 50 * u, 6 * u, Double.pi, 0)
          c.fill()
        }
        x += W
      }
    }
  })
  let L2 = k.layer(8, { (c: C) -> Void in
    func wl(_ x: Double, _ W: Double, _ H: Double) {
      c.fillStyle = lg(c, x - W / 2, 0, x + W / 2, 0, p.wall[0], p.wall[1])
      c.fillRect(x - W / 2, gy - H, W, H)
    }
    func band(_ x: Double, _ W: Double, _ H: Double) {
      c.fillStyle = mix(p.wall[0], "#ffffff", 0.35)
      c.fillRect(x - W / 2 - 2 * u, gy - H - 3 * u, W + 4 * u, 4 * u)
      for a in stride(from: -W / 2, to: W / 2 - 3 * u, by: 9 * u) {
        c.beginPath()
        c.moveTo(x + a, gy - H - 3 * u)
        c.quadraticCurveTo(x + a + 4 * u, gy - H - 15 * u, x + a + 8 * u, gy - H - 3 * u)
        c.fill()
      }
    }
    for d in [-188.0, 188.0] {
      let x = X + d * u
      c.fillStyle = lg(c, x - 11 * u, 0, x + 11 * u, 0, p.wall[0], p.wall[1])
      c.beginPath()
      c.moveTo(x - 12 * u, gy)
      c.lineTo(x - 8.4 * u, gy - 174 * u)
      c.lineTo(x + 8.4 * u, gy - 174 * u)
      c.lineTo(x + 12 * u, gy)
      c.fill()
      for y in [62.0, 118.0, 172.0] {
        c.fillStyle = mix(p.wall[0], "#ffffff", 0.4)
        rr(c, x - 14 * u, gy - y * u, 28 * u, 5 * u, 1.6 * u)
        c.fill()
      }
      for s in [-7.0, 0.0, 7.0] { c.fillRect(x + s * u - 1.2 * u, gy - 190 * u, 2.4 * u, 18 * u) }
      onion(c, x, gy - 188 * u, 22 * u, 23 * u)
    }
    wl(X, 348 * u, 76 * u)
    band(X, 348 * u, 76 * u)
    wl(X, 134 * u, 108 * u)
    band(X, 134 * u, 108 * u)
    onion(c, X, gy - 113 * u, 102 * u, 92 * u)
    onion(c, X - 104 * u, gy - 80 * u, 64 * u, 58 * u)
    onion(c, X + 104 * u, gy - 80 * u, 64 * u, 58 * u)
    for d in [-64.0, 64.0] { onion(c, X + d * u, gy - 110 * u, 19 * u, 22 * u) }
    let lit: Gradient = p.night != 0 ? lg(c, 0, gy - 80 * u, 0, gy, "#ffe2a4", "#f3a95e") : lg(c, 0, gy - 80 * u, 0, gy, mix(p.win, "#24404c", 0.24), p.win)
    func A(_ d: Double, _ W: Double, _ H: Double) {
      c.fillStyle = mix(p.wall[0], "#ffffff", 0.42)
      arch(c, X + d * u, gy, (W + 9) * u, (H + 7) * u)
      c.fill()
      c.fillStyle = lit
      arch(c, X + d * u, gy, W * u, H * u)
      c.fill()
      if p.night != 0 { wins.push([X + d * u, gy - H * 0.45 * u, W]) }
    }
    A(0, 60, 86)
    for d in [-98.0, -148.0, 98.0, 148.0] { A(d, 33, 55) }
    c.strokeStyle = rgba(p.gold, 0.8)
    c.lineWidth = 1.3 * u
    for d in [-45.0, 45.0] {
      for y in [30.0, 62.0] {
        c.save()
        c.translate(X + d * u, gy - y * u)
        for i in stride(from: 0.0, to: 8, by: 1) {
          c.rotate(TAU / 8)
          c.beginPath()
          c.moveTo(0, 0)
          c.lineTo(4 * u, -3 * u)
          c.lineTo(8 * u, 0)
          c.lineTo(4 * u, 3 * u)
          c.closePath()
          c.stroke()
        }
        c.restore()
      }
    }
  })
  let L3 = k.layer(12, { (c: C) -> Void in
    c.fillStyle = lg(c, 0, gy, 0, h, p.floor[0], p.floor[1])
    c.fillRect(-60, gy - 1, w + 120, h)
    c.strokeStyle = rgba(mix(p.floor[0], "#ffffff", 0.5), 0.36)
    c.lineWidth = 1.2 * u
    for i in stride(from: -16.0, through: 16, by: 1) {
      c.beginPath()
      c.moveTo(X + i * 34 * u, gy)
      c.lineTo(X + i * 96 * u, h + 20)
      c.stroke()
    }
    for y in [9.0, 22.0, 40.0] {
      c.beginPath()
      c.moveTo(-60, gy + y * u)
      c.lineTo(w + 60, gy + y * u)
      c.stroke()
    }
  })
  let cl = [0.0, 1.0, 2.0].map { (i: Double) -> Drift in
    return (Drift(img: cloud(200 + i, 230, p.cloud.0, p.cloud.1), w: (170 + i * 40) * u, x: w * (0.1 + i * 0.36), y: h * [0.08, 0.24, 0.3][i], v: 2.4 + i, a: p.cloud.2))
  }
  let pig = made(9) { (i: Double) -> [Double] in return [w * (0.2 + r() * 0.7), gy + (9 + r() * 16) * u, r() * 9, i] }
  var scare = 0.0
  return Runtime(draw: { (f: Frame) -> Void in
    let c = f.c
    let t = f.t
    let dt = f.dt
    blit(f, L0)
    if p.night > 0.3 { drawStars(c, st, t, p.night) }
    if p.night > 0.3 {
      let mx = w * 0.8
      let my = h * 0.17
      let R = 20 * u
      glow(c, mx, my, 100 * u, "#ffeec0", 0.42)
      c.save()
      c.translate(mx, my)
      c.rotate(-0.5)
      c.beginPath()
      c.arc(0, 0, R, Double.pi * 0.5 - 0.95, Double.pi * 1.5 + 0.95 - Double.pi * 0, true)
      c.restore()
      c.save()
      c.translate(mx, my)
      c.rotate(0.5)
      c.beginPath()
      c.moveTo(0, -R)
      c.bezierCurveTo(-R * 1.36, -R, -R * 1.36, R, 0, R)
      c.bezierCurveTo(-R * 0.86, R * 0.66, -R * 0.86, -R * 0.66, 0, -R)
      c.fillStyle = "#fff4d0"
      c.fill()
      c.restore()
      glow(c, mx + 13 * u, my - 7 * u, 13 * u, "#ffffff", 0.8)
      c.fillStyle = "#fff"
      circle(c, mx + 13 * u, my - 7 * u, 1.7 * u)
      c.fill()
    } else { sun(c, w * 0.8, h * (tod == "noon" ? 0.18 : 0.26), 20 * u, "#fffbe6", "#ffdc78", "#ffe6a8", t, 0.45) }
    drawDrift(c, cl, t, w, -f.px * 2)
    if p.night < 0.9 { birds(c, w * 0.34 + sin(t * 0.06) * 100, h * 0.36, t, rgba("#3f5a62", 0.5), 7, 0.9 * u) }
    blit(f, L1)
    if p.night != 0 { glow(c, X - f.px * 6, gy - 90 * u, 230 * u, "#ffd08a", 0.17 * p.night) }
    blit(f, L2)
    for q1 in wins {
      let x = q1[0]
      let y = q1[1]
      let W = q1[2]
      glow(c, x - f.px * 8, y - f.py * 3, W * 1.25 * u, "#ffc56b", 0.36 * p.night)
    }
    blit(f, L3)
    if p.night != 0 {
      for q2 in wins {
        let x = q2[0]
        let W = q2[2]
        c.save()
        c.translate(x - f.px * 10, gy + 10 * u)
        c.scale(1, 0.24)
        glow(c, 0, 0, W * 1.7 * u, "#ffc56b", 0.38 * p.night)
        c.restore()
      }
    }
    if scare > 0 { scare = max(0, scare - dt * 0.35) }
    for q3 in pig {
      let a = q3[0]
      let b = q3[1]
      let z = q3[2]
      let i = q3[3]
      let q = sin(scare * Double.pi)
      let x = a + sin(t * 0.13 + z) * 26 * u + q * (i % 2 != 0 ? 90.0 : -90.0) * u
      let y = b - q * (90 + i * 13) * u
      let S = 0.72 * u
      let d: Double = cos(t * 0.13 + z) > 0 ? 1.0 : -1.0
      let peck = max(0, sin(t * 1.7 + z * 3)) ** 6
      c.save()
      c.translate(x, y)
      c.scale(d * S, S)
      c.fillStyle = mix(i % 3 != 0 ? "#9fb0bd" : "#f4f1ea", "#18384a", p.night * 0.45)
      if q > 0.05 {
        let fl = sin(t * 22 + z)
        ell(c, 0, 0, 9, 4)
        c.fill()
        c.beginPath()
        c.moveTo(-4, 0)
        c.quadraticCurveTo(-3, -16 * fl, -9, -19 * fl)
        c.quadraticCurveTo(6, -13 * fl, 5, 0)
        c.fill()
      } else {
        c.rotate(peck * 0.5)
        ell(c, 0, -6, 8.4, 5, -0.24)
        c.fill()
        circle(c, 7.4, -12, 3.2)
        c.fill()
        c.beginPath()
        c.moveTo(-6, -5)
        c.lineTo(-15, -2.4)
        c.lineTo(-6, -2)
        c.fill()
        c.fillStyle = "#e08a5a"
        c.fillRect(10, -12.4, 3, 1.3)
        c.fillRect(-1, -2, 1.2, 3)
        c.fillRect(2, -2, 1.2, 3)
      }
      c.restore()
    }
    let n = f.items.len
    let seg = max(2, rnd(n / 5))
    func rope(_ q: Double) -> [Double] {
      let e = (q * seg) % 1
      return [q * w - f.px * 17, h * 0.36 + 4 * e * (1 - e) * 24 * u - f.py * 6]
    }
    c.strokeStyle = rgba(p.night != 0 ? "#d9c28a" : "#8a6a42", 0.7)
    c.lineWidth = 1.2 * u
    c.beginPath()
    for i in stride(from: 0.0, through: 60, by: 1) {
      let got4 = rope(min(0.99999, i / 60))
      let x = got4[0]
      let y = got4[1]
      if i != 0 { c.lineTo(x, y) } else { c.moveTo(x, y) }
    }
    c.stroke()
    f.items.forEachI { (i: Item, j: Double) -> Void in
      let got5 = rope((j + 0.5) / n)
      let x = got5[0]
      let y = got5[1]
      let dr = (10 + (j * 29 % 3) * 11) * u
      let a = sin(t + j * 1.5) * 0.06 + (i.pop != 0 ? sin(i.pop * 18) * 0.2 * i.pop : 0.0)
      let X2 = x - sin(a) * dr
      let Y2 = y + dr
      c.strokeStyle = rgba(p.brass[1], 0.8)
      c.lineWidth = u
      c.beginPath()
      c.moveTo(x, y)
      c.lineTo(X2, Y2)
      c.stroke()
      fanous(c, X2, Y2 + 4 * u, 0.98 * u * (1 + i.hover * 0.1), i.k * (1 + (0.05 + f.fin * 0.1) * sin(t * 4 + j)), GL[j % 7], a, p)
      i.x = X2
      i.y = Y2 + 27 * u
      i.r = 22 * u
      if i.pop != 0 { glow(c, i.x, i.y, 80 * u * (1.35 - i.pop), GL[j % 7], i.pop * 0.75) }
    }
    if f.fin != 0 {
      for i in stride(from: 0.0, to: 26, by: 1) {
        let q = i * 0.618 % 1
        let y = ((i * 0.381 % 1) * h * 0.5 + t * 7) % (h * 0.8)
        let b = 0.5 + 0.5 * sin(t * 2.4 + i * 2)
        c.save()
        c.translate(q * w, y)
        c.rotate(t * 0.3 + i)
        c.fillStyle = rgba("#ffe9a8", b * 0.85 * f.fin)
        c.beginPath()
        for z in stride(from: 0.0, to: 8, by: 1) {
          let R = (z % 2 != 0 ? 1.2 : 4.0) * u
          let a = z / 8 * TAU
          c.lineTo(cos(a) * R, sin(a) * R)
        }
        c.fill()
        c.restore()
      }
    }
  }, click: { (_x: Double, y: Double) -> Void in if y > gy - 10 { scare = 1 } })
})
// ── Small things kept together ──
private final class Eid {
  var click: (Double, Double) -> Void
  var draw: (Frame) -> Void
  init(click: @escaping (Double, Double) -> Void, draw: @escaping (Frame) -> Void) {
    self.click = click
    self.draw = draw
  }
}
