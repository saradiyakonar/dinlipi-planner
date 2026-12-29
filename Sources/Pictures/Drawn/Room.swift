@testable import Core
import Foundation
/// Your own room: a desk by the window, records, plants, the cat, and photos that develop as the day gets done.
private final class Pal {
  var wall: [String]
  var floor: [String]
  var sky: [String]
  var far: [String]
  var near: [String]
  var trim: String
  var lamp: Double
  var night: Double
  var cloud: (String, String, Double)
  init(wall: [String], floor: [String], sky: [String], far: [String], near: [String], trim: String, lamp: Double, night: Double, cloud: (String, String, Double)) {
    self.wall = wall
    self.floor = floor
    self.sky = sky
    self.far = far
    self.near = near
    self.trim = trim
    self.lamp = lamp
    self.night = night
    self.cloud = cloud
  }
}
private let PAL: [String: Pal] = [
  "morning": Pal(wall: ["#fbe6d8", "#f6d3c6"], floor: ["#d9a883", "#c08c69"], sky: ["#9fd4f2", "#d7eef6", "#ffeccb"], far: ["#c9d6e8", "#b3c4dd"], near: ["#e8b7a4", "#c98f8a"], trim: "#fffaf2", lamp: 0.12, night: 0, cloud: ("#ffffff", "#ffe9d8", 0.9)),
  "noon": Pal(wall: ["#f3ebfa", "#e2d6f2"], floor: ["#cfa587", "#b58869"], sky: ["#6fbdf0", "#b4e0f7", "#e6f5f6"], far: ["#bcd0ea", "#a3bddf"], near: ["#dba79b", "#b98588"], trim: "#ffffff", lamp: 0.05, night: 0, cloud: ("#ffffff", "#e4f0fb", 0.95)),
  "evening": Pal(wall: ["#8d5f8f", "#c2737f"], floor: ["#7d4a55", "#5d3548"], sky: ["#6b4a94", "#f0808a", "#ffc27a"], far: ["#8a5a92", "#74498a"], near: ["#5d3a72", "#472c60"], trim: "#f7d9c8", lamp: 0.75, night: 0.55, cloud: ("#ffc3a6", "#c9708f", 0.8)),
  "night": Pal(wall: ["#2a2857", "#3a3068"], floor: ["#2c2144", "#1f1836"], sky: ["#0f1638", "#232a63", "#4a3f86"], far: ["#28306a", "#212858"], near: ["#1a1f49", "#141838"], trim: "#8d86bd", lamp: 1, night: 1, cloud: ("#4a5196", "#2e3570", 0.55))
]
private func shade(_ p: Pal, _ col: String, _ a: Double = 0.5) -> String { p.night != 0 ? mix(col, p.night == 1 ? "#1a1a48" : "#5a2f5a", p.night * a) : col }
/// Six small photographs.
private func photo(_ c: C, _ s: Double, _ i: Double) {
  func g(_ x: [String]) {
    c.fillStyle = lg(c, 0, -s, 0, s, all: x)
    c.fillRect(-s, -s, s * 2, s * 2)
  }
  switch i % 6 {
  case 0:
    g(["#ff8fa3", "#ffc27a", "#ffe6a8"])
    c.fillStyle = "#fff6d6"
    circle(c, 0, s * 0.18, s * 0.34)
    c.fill()
    c.fillStyle = "#5a4a8a"
    c.fillRect(-s, s * 0.36, s * 2, s)
    c.fillStyle = rgba("#ffd9a0", 0.8)
    for k in stride(from: 0.0, to: 4, by: 1) { c.fillRect(-s * (0.3 - k * 0.05), s * (0.46 + k * 0.14), s * (0.6 - k * 0.1), s * 0.05) }
  case 1:
    g(["#8fcdf0", "#dff2f2"])
    c.fillStyle = "#6a86b8"
    c.beginPath()
    c.moveTo(-s, s * 0.5)
    c.lineTo(-s * 0.3, -s * 0.42)
    c.lineTo(s * 0.2, s * 0.2)
    c.lineTo(s * 0.55, -s * 0.12)
    c.lineTo(s, s * 0.5)
    c.fill()
    c.fillStyle = "#ffffff"
    c.beginPath()
    c.moveTo(-s * 0.3, -s * 0.42)
    c.lineTo(-s * 0.08, -s * 0.12)
    c.lineTo(-s * 0.3, -s * 0.2)
    c.lineTo(-s * 0.52, -s * 0.13)
    c.fill()
    c.fillStyle = "#4f9d6a"
    c.fillRect(-s, s * 0.45, s * 2, s)
  case 2:
    g(["#f7e3cf", "#f0cbb0"])
    c.fillStyle = "#6b4335"
    ell(c, 0, s * 0.02, s * 0.56, s * 0.56)
    c.fillStyle = "#fffaf0"
    c.fill()
    circle(c, 0, s * 0.02, s * 0.42)
    c.fillStyle = "#9a6240"
    c.fill()
    c.strokeStyle = "#f7e0c0"
    c.lineWidth = s * 0.1
    c.beginPath()
    c.arc(-s * 0.1, s * 0.02, s * 0.14, Double.pi * 0.8, 0)
    c.arc(s * 0.12, s * 0.02, s * 0.12, Double.pi, Double.pi * 0.3)
    c.stroke()
  case 3:
    g(["#2f2a68", "#8a4f9a"])
    for q1 in [[-0.75, 0.5], [-0.4, 0.62], [-0.05, 0.5], [0.3, 0.66], [0.66, 0.54]] {
      let x = q1[0]
      let h = q1[1]
      c.fillStyle = "#17153c"
      circle(c, x * s, h * s, s * 0.2)
      c.fill()
      c.fillRect((x - 0.17) * s, h * s, s * 0.36, s)
    }
    c.fillStyle = rgba("#ffe07a", 0.5)
    for a in [-0.5, 0.1, 0.6] {
      c.beginPath()
      c.moveTo(a * s, -s)
      c.lineTo((a - 0.5) * s, s * 0.5)
      c.lineTo((a + 0.2) * s, s * 0.5)
      c.fill()
    }
  case 4:
    g(["#ffd9e0", "#ffb8c8"])
    c.fillStyle = "#f0a04c"
    circle(c, 0, s * 0.2, s * 0.5)
    c.fill()
    c.beginPath()
    c.moveTo(-s * 0.46, 0)
    c.lineTo(-s * 0.42, -s * 0.55)
    c.lineTo(-s * 0.05, -s * 0.24)
    c.moveTo(s * 0.46, 0)
    c.lineTo(s * 0.42, -s * 0.55)
    c.lineTo(s * 0.05, -s * 0.24)
    c.fill()
    c.strokeStyle = "#4a2b1a"
    c.lineWidth = s * 0.08
    c.lineCap = "round"
    c.beginPath()
    c.arc(-s * 0.2, s * 0.12, s * 0.09, Double.pi, 0)
    c.moveTo(s * 0.29, s * 0.12)
    c.arc(s * 0.2, s * 0.12, s * 0.09, 0, Double.pi, true)
    c.moveTo(-s * 0.1, s * 0.34)
    c.quadraticCurveTo(0, s * 0.42, s * 0.1, s * 0.34)
    c.stroke()
  default:
    g(["#7fd0d8", "#e8f6e0"])
    c.fillStyle = "#3f9aa8"
    c.fillRect(-s, s * 0.1, s * 2, s)
    c.fillStyle = "#ffffff"
    for k in stride(from: 0.0, to: 3, by: 1) {
      c.beginPath()
      c.ellipse(-s * 0.5 + k * s * 0.55, s * (0.2 + k * 0.14), s * 0.4, s * 0.06, 0, 0, TAU)
      c.fill()
    }
    c.fillStyle = "#f7dfae"
    c.beginPath()
    c.moveTo(-s, s * 0.72)
    c.quadraticCurveTo(0, s * 0.5, s, s * 0.8)
    c.lineTo(s, s)
    c.lineTo(-s, s)
    c.fill()
  }
}
private func monstera(_ c: C, _ x: Double, _ y: Double, _ l: Double, _ a: Double, _ col: String, _ hole: String) {
  c.save()
  c.translate(x, y)
  c.rotate(a)
  c.beginPath()
  c.moveTo(0, 0)
  c.bezierCurveTo(l * 0.1, -l * 0.52, l * 0.72, -l * 0.5, l, 0)
  c.bezierCurveTo(l * 0.72, l * 0.5, l * 0.1, l * 0.52, 0, 0)
  c.fillStyle = lg(c, 0, -l * 0.4, 0, l * 0.4, mix(col, "#ffffff", 0.16), col)
  c.fill()
  c.strokeStyle = hole
  c.lineCap = "round"
  c.lineWidth = l * 0.055
  for s in [-1.0, 1.0] {
    for k in [0.36, 0.55, 0.73] {
      c.beginPath()
      c.moveTo(l * (k + 0.09), s * l * 0.44 * sin(k * 2.7))
      c.lineTo(l * k, s * l * 0.17)
      c.stroke()
    }
  }
  c.strokeStyle = rgba("#ffffff", 0.26)
  c.lineWidth = 1
  c.beginPath()
  c.moveTo(0, 0)
  c.lineTo(l * 0.94, 0)
  c.stroke()
  c.restore()
}
let room: Scene = Scene(id: "room", name: "Your room", place: "A desk by the window, a record on, the cat asleep", noun: ["photo", "photos"], verb: "developed", finale: "Every photo came out. What a day.", hue: 285, accent: 15, ink: [
  "morning": "dark",
  "noon": "dark",
  "evening": "light",
  "night": "light"
], make: { (k: Kit) -> Runtime in
  let w = k.w
  let h = k.h
  let u = k.u
  let tod = k.tod
  let p = PAL[tod]!
  let WX = w * 0.66
  let WW = min(w * 0.26, 330 * u)
  let WY = h * 0.06
  let WH = h * 0.4
  let deskY = h * 0.86
  let DX = w * 0.565
  let DW = w * 0.4
  let st = stars(rng(5), 60, WW, WH * 0.8)
  let flY = h * 0.835
  let out = k.layer(2, { (c: C) -> Void in
    c.fillStyle = lg(c, 0, WY, 0, WY + WH, all: p.sky)
    c.fillRect(WX - 30, WY - 20, WW + 60, WH + 40)
    let q: () -> Double = rng(12)
    for (cols, base, lo, hi, sw) in [(p.far, 0.98, 0.24, 0.42, 26.0), (p.near, 1.04, 0.12, 0.27, 40.0)] {
      do {
        var x = WX - 30
        while x < WX + WW + 30 {
          let W = (sw * 0.7 + q() * sw) * u
          let H = WH * (lo + q() * (hi - lo))
          let y = WY + WH * base - H
          c.fillStyle = lg(c, 0, y, 0, y + H, cols[0], cols[1])
          c.fillRect(x, y, W + 1, H + 20)
          if q() < 0.5 {
            c.fillRect(x + W * 0.3, y - 7 * u, 9 * u, 7 * u)
            c.fillRect(x + W * 0.3 + 1 * u, y - 10 * u, 7 * u, 3 * u)
          }
          for a in stride(from: 0.0, to: 3, by: 1) {
            for b in stride(from: 0.0, to: 5, by: 1) {
              if q() < 0.55 {
                c.fillStyle = p.night != 0 ? rgba(q() < 0.7 ? "#ffd27a" : "#9fd0ff", 0.35 + q() * 0.5) : rgba("#ffffff", 0.35)
                c.fillRect(x + W * (0.16 + a * 0.28), y + (6 + b * 11) * u, W * 0.14, 5 * u)
              }
            }
          }
          x += W
        }
      }
    }
  })
  let wall = k.layer(5, { (c: C) -> Void in
    c.save()
    c.beginPath()
    c.rect(-60, -60, w + 120, h + 120)
    c.roundRect(WX, WY, WW, WH, 8 * u)
    c.clip("evenodd")
    c.fillStyle = lg(c, 0, 0, w * 0.4, h, p.wall[0], p.wall[1])
    c.fillRect(-60, -60, w + 120, h + 120)
    c.fillStyle = lg(c, 0, flY, 0, h, p.floor[0], p.floor[1])
    c.fillRect(-60, flY, w + 120, h)
    c.strokeStyle = rgba("#3a1f2a", 0.12)
    c.lineWidth = u
    for i in stride(from: 0.0, to: 4, by: 1) {
      let y = flY + (5 + i * 14 + i * i * 2) * u
      c.beginPath()
      c.moveTo(-60, y)
      c.lineTo(w + 60, y)
      c.stroke()
    }
    c.fillStyle = shade(p, p.trim, 0.35)
    c.fillRect(-60, flY - 6 * u, w + 120, 7 * u)
    c.restore()
    c.strokeStyle = shade(p, p.trim, 0.25)
    c.lineWidth = 7 * u
    rr(c, WX, WY, WW, WH, 8 * u)
    c.stroke()
    c.lineWidth = 3.5 * u
    c.beginPath()
    c.moveTo(WX + WW / 2, WY)
    c.lineTo(WX + WW / 2, WY + WH)
    c.moveTo(WX, WY + WH * 0.32)
    c.lineTo(WX + WW, WY + WH * 0.32)
    c.stroke()
    c.fillStyle = shade(p, p.trim, 0.25)
    rr(c, WX - 14 * u, WY + WH, WW + 28 * u, 9 * u, 3 * u)
    c.fill()
    c.fillStyle = rgba("#2a1430", 0.12)
    c.fillRect(WX - 8 * u, WY + WH + 9 * u, WW + 16 * u, 4 * u)
    // Two posters
    let px = w * 0.575
    let py = h * 0.1
    c.save()
    c.translate(px, py)
    c.rotate(-0.025)
    c.fillStyle = shade(p, "#ff7f6e")
    c.fillRect(0, 0, 46 * u, 62 * u)
    c.fillStyle = shade(p, "#ffe2a6")
    circle(c, 23 * u, 25 * u, 13 * u)
    c.fill()
    c.fillStyle = shade(p, "#4a2f6a")
    for i in stride(from: 0.0, to: 5, by: 1) {
      c.fillRect((8 + i * 6.4) * u, (52 - [8.0, 15.0, 11.0, 18.0, 7.0][i]) * u, 3.6 * u, [8.0, 15.0, 11.0, 18.0, 7.0][i] * u)
    }
    c.restore()
    let qx = WX + WW + 26 * u
    if qx + 44 * u < w {
      c.save()
      c.translate(qx, h * 0.12)
      c.rotate(0.03)
      c.fillStyle = shade(p, "#fff7e8", 0.4)
      c.fillRect(0, 0, 42 * u, 54 * u)
      c.fillStyle = shade(p, "#5f8fd0")
      c.beginPath()
      c.moveTo(6 * u, 40 * u)
      c.quadraticCurveTo(14 * u, 8 * u, 21 * u, 24 * u)
      c.quadraticCurveTo(28 * u, 40 * u, 36 * u, 12 * u)
      c.lineTo(36 * u, 46 * u)
      c.lineTo(6 * u, 46 * u)
      c.fill()
      c.restore()
    }
  })
  let furniture = k.layer(13, { (c: C) -> Void in
    // Bed on the left
    let y = h * 0.86
    let bw = w * 0.3
    c.fillStyle = shade(p, "#b98463")
    rr(c, -40, y - 52 * u, 44 * u + 40, 90 * u, 8 * u)
    c.fill()
    c.fillStyle = shade(p, "#fff8ef", 0.42)
    rr(c, -30, y - 15 * u, bw + 30, 34 * u, 9 * u)
    c.fill()
    c.fillStyle = shade(p, "#ffffff", 0.36)
    c.save()
    c.translate(38 * u, y - 23 * u)
    c.rotate(-0.1)
    rr(c, -28 * u, -12 * u, 62 * u, 27 * u, 12 * u)
    c.fill()
    c.restore()
    c.fillStyle = shade(p, "#ffc9b8", 0.45)
    c.save()
    c.translate(64 * u, y - 20 * u)
    c.rotate(0.13)
    rr(c, -24 * u, -10 * u, 50 * u, 23 * u, 11 * u)
    c.fill()
    c.restore()
    c.fillStyle = lg(c, 0, y - 24 * u, 0, y + 30 * u, shade(p, "#8fa8e8", 0.45), shade(p, "#6f86cf", 0.5))
    c.beginPath()
    c.moveTo(82 * u, y - 14 * u)
    c.bezierCurveTo(bw * 0.45, y - 32 * u, bw * 0.75, y - 18 * u, bw + 4 * u, y - 13 * u)
    c.quadraticCurveTo(bw + 12 * u, y + 8 * u, bw + 2 * u, y + 25 * u)
    c.quadraticCurveTo(bw * 0.6, y + 18 * u, 70 * u, y + 25 * u)
    c.quadraticCurveTo(64 * u, y + 4 * u, 82 * u, y - 14 * u)
    c.fill()
    c.strokeStyle = rgba("#ffffff", 0.22)
    c.lineWidth = 1.5 * u
    for i in stride(from: 0.0, to: 4, by: 1) {
      c.beginPath()
      c.moveTo(bw * (0.38 + i * 0.15), y - 19 * u)
      c.quadraticCurveTo(bw * (0.36 + i * 0.15), y, bw * (0.4 + i * 0.15), y + 20 * u)
      c.stroke()
    }
    // Record cabinet
    let rx = w * 0.4
    let ry = h * 0.79
    c.fillStyle = shade(p, "#c98f63")
    rr(c, rx - 62 * u, ry, 124 * u, 46 * u, 5 * u)
    c.fill()
    c.fillStyle = shade(p, "#8a5a3f")
    rr(c, rx - 56 * u, ry + 7 * u, 112 * u, 33 * u, 3 * u)
    c.fill()
    let q: () -> Double = rng(3)
    do {
      var x = rx - 53 * u
      while x < rx + 50 * u {
        let W = (2.4 + q() * 3) * u
        c.fillStyle = shade(p, ["#e8705c", "#f2c14e", "#5f9ea8", "#f5ead8", "#8a6fc4", "#e79ab0"][floor(q() * 6)])
        c.fillRect(x, ry + (10 + q() * 3) * u, W, 29 * u)
        x += W + 0.6 * u
      }
    }
    c.fillStyle = shade(p, "#6b4335")
    for d in [-50.0, 44.0] { c.fillRect(rx + d * u, ry + 46 * u, 6 * u, 10 * u) }
    c.fillStyle = shade(p, "#5a4a6a", 0.35)
    rr(c, rx - 40 * u, ry - 9 * u, 80 * u, 10 * u, 3 * u)
    c.fill()
    // Desk
    c.fillStyle = shade(p, "#e2b489", 0.55)
    rr(c, DX, deskY, DW, 9 * u, 3 * u)
    c.fill()
    c.fillStyle = shade(p, "#b98463", 0.55)
    for x in [DX + 12 * u, DX + DW - 20 * u] { c.fillRect(x, deskY + 9 * u, 8 * u, h * 0.2) }
    let X = DX + DW * 0.3
    c.fillStyle = shade(p, "#8a86a0", 0.3)
    c.beginPath()
    c.moveTo(X - 44 * u, deskY)
    c.lineTo(X + 44 * u, deskY)
    c.lineTo(X + 40 * u, deskY - 4 * u)
    c.lineTo(X - 40 * u, deskY - 4 * u)
    c.fill()
    c.fillStyle = shade(p, "#5a5670", 0.3)
    rr(c, X - 38 * u, deskY - 54 * u, 76 * u, 51 * u, 4 * u)
    c.fill()
    let B = DX + DW * 0.6
    for q3 in (([("#e8705c", 46.0), ("#f2c14e", 40.0), ("#5f9ea8", 43.0), ("#8a6fc4", 34.0)])).entries() {
      let i = q3.0
      let col = q3.1.0
      let l = q3.1.1
      c.fillStyle = shade(p, col)
      rr(c, B - l / 2 * u + (i % 2 != 0 ? 2.0 : -1.0) * u, deskY - (i + 1) * 8 * u, l * u, 7.4 * u, 1.6 * u)
      c.fill()
      c.fillStyle = shade(p, "#fff6e6", 0.4)
      c.fillRect(B + (l / 2 - 5) * u, deskY - (i + 1) * 8 * u + 1.6 * u, 3 * u, 4.4 * u)
    }
  })
  let plant = k.layer(20, { (c: C) -> Void in
    let x = w * 0.985
    let y = h * 1
    let g: [String] = p.night != 0 ? ["#2f6a5a", "#25544d", "#3c7d62"] : ["#4f9d5a", "#3f8a50", "#6fba62"]
    let hole = p.wall[1]
    c.strokeStyle = shade(p, "#4a7a4a")
    c.lineWidth = 3 * u
    c.lineCap = "round"
    let L: [[Double]] = [[-2.75, 92.0, 50.0], [-2.35, 118.0, 56.0], [-1.95, 150.0, 58.0], [-1.62, 118.0, 52.0], [-2.95, 58.0, 40.0]]
    for q4 in L {
      let a = q4[0]
      let d = q4[1]
      c.beginPath()
      c.moveTo(x, y - 32 * u)
      c.quadraticCurveTo(x + cos(a) * d * 0.3 * u, y - 32 * u + sin(a) * d * 0.7 * u, x + cos(a) * d * u, y - 32 * u + sin(a) * d * 0.86 * u)
      c.stroke()
    }
    L.forEachI { (p0: [Double], i: Double) -> Void in
      let a = p0[0]
      let d = p0[1]
      let l = p0[2]
      monstera(c, x + cos(a) * d * 0.84 * u, y - 32 * u + sin(a) * d * 0.8 * u, l * u, a + (i % 2 != 0 ? 0.35 : -0.25), g[i % 3], hole)
    }
    c.fillStyle = shade(p, "#f2e6d6", 0.5)
    c.beginPath()
    c.moveTo(x - 30 * u, y - 38 * u)
    c.lineTo(x + 34 * u, y - 38 * u)
    c.lineTo(x + 28 * u, y + 20 * u)
    c.lineTo(x - 24 * u, y + 20 * u)
    c.fill()
  })
  let cl = [0.0, 1.0, 2.0].map { (i: Double) -> Drift in
    return (Drift(img: cloud(310 + i, 200, p.cloud.0, p.cloud.1), w: (84 + i * 26) * u, x: i * WW * 0.5, y: WY + WH * (0.06 + i * 0.13), v: 3 + i * 1.4, a: p.cloud.2))
  }
  var spin = 0.0
  var notes: [Note] = []
  var next = 1.0
  return Runtime(draw: { (f: Frame) -> Void in
    let c = f.c
    let t = f.t
    let dt = f.dt
    spin += dt * 2.1
    c.save()
    c.beginPath()
    c.rect(WX - f.px * 5 - 2, WY - 4, WW + 4, WH + 8)
    c.clip()
    c.fillStyle = p.sky[1]
    c.fillRect(0, 0, w, h)
    blit(f, out)
    if p.night > 0.3 {
      c.save()
      c.translate(WX, WY)
      drawStars(c, st, t, p.night)
      c.restore()
    }
    if tod == "night" { moon(c, WX + WW * 0.74, WY + WH * 0.24, 15 * u, k.phase) } else {
      sun(c, WX + WW * (tod == "evening" ? 0.3 : 0.72), WY + WH * (tod == "evening" ? 0.5 : 0.22), 15 * u, "#fffbe6", tod == "evening" ? "#ffb45a" : "#ffdb70", tod == "evening" ? "#ff8f62" : "#ffe6a6", t, 0.22)
    }
    c.save()
    c.translate(WX, 0)
    drawDrift(c, cl, t, WW)
    c.restore()
    if p.night == 0 { birds(c, WX + WW * 0.3 + sin(t * 0.1) * 40 * u, WY + WH * 0.4, t, rgba("#4a5a80", 0.6), 4, 0.7 * u) }
    c.restore()
    blit(f, wall)
    // Light on the wall
    if p.night == 0 {
      c.save()
      c.globalAlpha = 0.3 + 0.04 * sin(t * 0.4)
      c.fillStyle = lg(c, WX, WY + WH, WX - w * 0.2, h, rgba("#fff3cf", 0.85), rgba("#fff3cf", 0))
      c.beginPath()
      c.moveTo(WX, WY + WH + 14 * u)
      c.lineTo(WX + WW, WY + WH + 14 * u)
      c.lineTo(WX + WW * 0.55, h)
      c.lineTo(WX - WW * 0.55, h)
      c.fill()
      c.restore()
    }
    // Curtains breathe
    let ox = -f.px * 6
    for s in [-1.0, 1.0] {
      let x0: Double = s < 0 ? WX - 12 * u : WX + WW + 12 * u
      let wd = WW * 0.2
      c.beginPath()
      c.moveTo(x0 + ox, WY - 10 * u)
      c.lineTo(x0 - s * wd + ox, WY - 10 * u)
      let sw = sin(t * 0.8 + s) * 6 * u
      c.bezierCurveTo(x0 - s * wd * 0.9 + ox + sw * 0.4, WY + WH * 0.5, x0 - s * wd * 0.6 + ox + sw, WY + WH * 0.8, x0 - s * wd * 0.75 + ox + sw * 1.4, WY + WH + 26 * u)
      c.lineTo(x0 + ox + sw * 0.5, WY + WH + 28 * u)
      c.closePath()
      c.fillStyle = lg(c, x0, 0, x0 - s * wd, 0, rgba(shade(p, "#ffffff", 0.45), 0.94), rgba(shade(p, "#ffeedd", 0.45), 0.7))
      c.fill()
      c.strokeStyle = rgba(p.night != 0 ? "#1a1a48" : "#c9a89a", 0.24)
      c.lineWidth = 1.4 * u
      for e in [0.3, 0.6] {
        c.beginPath()
        c.moveTo(x0 - s * wd * e + ox, WY - 8 * u)
        c.quadraticCurveTo(x0 - s * wd * e * 0.9 + ox + sw * 0.4, WY + WH * 0.6, x0 - s * wd * e * 0.8 + ox + sw * e * 1.5, WY + WH + 26 * u)
        c.stroke()
      }
    }
    c.strokeStyle = shade(p, "#8a5a3f", 0.4)
    c.lineWidth = 4 * u
    c.lineCap = "round"
    c.beginPath()
    c.moveTo(WX - 22 * u + ox, WY - 10 * u)
    c.lineTo(WX + WW + 22 * u + ox, WY - 10 * u)
    c.stroke()
    // The cat on the sill, breathing
    do {
      let x = WX + WW * 0.3 - f.px * 6
      let y = WY + WH + 1 * u
      let b = 1 + 0.035 * sin(t * 1.7)
      let tw = sin(t * 0.9) * 0.25
      let col = shade(p, "#4a4358", 0.3)
      let lt = shade(p, "#6a617c", 0.3)
      c.save()
      c.translate(x, y)
      c.scale(u * 1.12, u * 1.12)
      c.strokeStyle = col
      c.lineWidth = 6
      c.lineCap = "round"
      c.beginPath()
      c.moveTo(28, -6)
      c.quadraticCurveTo(42, -2, 41 + tw * 14, 14 + tw * 6)
      c.stroke()
      c.fillStyle = col
      c.beginPath()
      c.ellipse(4, -10 * b, 29, 12 * b, 0, 0, TAU)
      c.fill()
      circle(c, -22, -13, 10.5)
      c.fill()
      c.beginPath()
      c.moveTo(-31, -17)
      c.lineTo(-31, -29)
      c.lineTo(-23, -22)
      c.moveTo(-13, -17)
      c.lineTo(-14, -29.0 + (sin(t * 0.7) > 0.96 ? 3.0 : 0.0))
      c.lineTo(-21, -22)
      c.fill()
      c.fillStyle = lt
      c.beginPath()
      c.ellipse(-22, -9, 4.6, 3.2, 0, 0, TAU)
      c.fill()
      c.strokeStyle = p.night != 0 ? "#e8e2ff" : "#ffe9c4"
      c.lineWidth = 1.3
      c.beginPath()
      c.moveTo(-28, -14)
      c.quadraticCurveTo(-26, -12, -24, -14)
      c.moveTo(-20, -14)
      c.quadraticCurveTo(-18, -12, -16, -14)
      c.stroke()
      c.restore()
    }
    blit(f, furniture)
    let fx = f.px * 13
    let X = DX + DW * 0.3 - fx
    let dY = deskY - f.py * 5
    // Laptop: a playlist
    c.fillStyle = lg(c, X - 36 * u, dY - 50 * u, X + 36 * u, dY, "#4a3f8a", "#c2608a")
    rr(c, X - 35 * u, dY - 51 * u, 70 * u, 44 * u, 2.5 * u)
    c.fill()
    for i in stride(from: 0.0, to: 13, by: 1) {
      let H = (5 + 11 * abs(sin(t * 2.6 + i * 1.3) * sin(t * 1.1 + i * 0.6))) * u
      c.fillStyle = i % 3 != 0 ? "#ffd9b0" : "#ffffff"
      rr(c, X + (-27 + i * 4.2) * u, dY - 24 * u - H / 2, 2.4 * u, H, 1.2 * u)
      c.fill()
    }
    glow(c, X, dY - 28 * u, 84 * u, "#c88aff", 0.1 + 0.28 * p.night)
    // Iced coffee, getting there
    do {
      let x = DX + DW * 0.46 - fx
      let b = sin(t * 1.4) * 0.8 * u
      c.fillStyle = "rgba(255,255,255,.42)"
      c.beginPath()
      c.moveTo(x - 9 * u, dY - 29 * u)
      c.lineTo(x + 9 * u, dY - 29 * u)
      c.lineTo(x + 7 * u, dY)
      c.lineTo(x - 7 * u, dY)
      c.fill()
      c.fillStyle = lg(c, 0, dY - 23 * u, 0, dY, "#e3bb8c", "#7a4a30")
      c.beginPath()
      c.moveTo(x - 8 * u, dY - 22 * u)
      c.lineTo(x + 8 * u, dY - 22 * u)
      c.lineTo(x + 6.4 * u, dY - 1 * u)
      c.lineTo(x - 6.4 * u, dY - 1 * u)
      c.fill()
      c.fillStyle = "rgba(255,255,255,.55)"
      for q5 in [[-3.0, -19.0, 0.3], [3.0, -17.0, -0.4], [-1.0, -12.0, 0.8]] {
        let a = q5[0]
        let d = q5[1]
        let r = q5[2]
        c.save()
        c.translate(x + a * u, dY + d * u + b)
        c.rotate(r)
        c.fillRect(-2.6 * u, -2.6 * u, 5.2 * u, 5.2 * u)
        c.restore()
      }
      c.strokeStyle = "#ff8f7a"
      c.lineWidth = 2 * u
      c.beginPath()
      c.moveTo(x + 1 * u, dY - 8 * u)
      c.lineTo(x + 6 * u, dY - 40 * u)
      c.stroke()
    }
    // Desk lamp
    do {
      let x = DX + DW * 0.77 - fx
      c.strokeStyle = shade(p, "#e8705c", 0.35)
      c.lineWidth = 3.4 * u
      c.lineJoin = "round"
      c.beginPath()
      c.moveTo(x, dY)
      c.lineTo(x + 8 * u, dY - 30 * u)
      c.lineTo(x - 14 * u, dY - 56 * u)
      c.stroke()
      c.fillStyle = shade(p, "#e8705c", 0.35)
      rr(c, x - 12 * u, dY - 4 * u, 24 * u, 4.5 * u, 2 * u)
      c.fill()
      c.save()
      c.translate(x - 14 * u, dY - 56 * u)
      c.rotate(0.55)
      c.beginPath()
      c.moveTo(-5 * u, -6 * u)
      c.lineTo(5 * u, -6 * u)
      c.lineTo(14 * u, 12 * u)
      c.lineTo(-14 * u, 12 * u)
      c.fill()
      c.fillStyle = mix("#fff4d6", "#ffe19a", p.lamp)
      ell(c, 0, 12 * u, 13 * u, 3.4 * u)
      c.fill()
      c.restore()
      if p.lamp > 0.2 {
        glow(c, x - 21 * u, dY - 42 * u, 105 * u, "#ffbf6a", 0.5 * p.lamp)
        glow(c, x - 21 * u, dY - 44 * u, 34 * u, "#fff0c0", 0.5 * p.lamp)
      }
    }
    // The record goes round
    do {
      let x = w * 0.4 - fx
      let y = h * 0.79 - 10 * u - f.py * 5
      c.save()
      c.translate(x - 6 * u, y)
      c.scale(1, 0.3)
      circle(c, 0, 0, 27 * u)
      c.fillStyle = "#1c1830"
      c.fill()
      c.strokeStyle = "rgba(255,255,255,.14)"
      c.lineWidth = u
      for r in [23.0, 18.0, 14.0] {
        circle(c, 0, 0, r * u)
        c.stroke()
      }
      c.fillStyle = "rgba(255,255,255,.26)"
      for o in [0.0, Double.pi] {
        c.beginPath()
        c.moveTo(0, 0)
        c.arc(0, 0, 26 * u, spin + o, spin + o + 0.3)
        c.fill()
      }
      circle(c, 0, 0, 9 * u)
      c.fillStyle = "#ff8f7a"
      c.fill()
      c.fillStyle = "#ffe2a6"
      c.beginPath()
      c.moveTo(0, 0)
      c.arc(0, 0, 9 * u, spin, spin + 1.4)
      c.fill()
      c.restore()
      c.strokeStyle = shade(p, "#e9e2f2", 0.2)
      c.lineWidth = 2.2 * u
      c.beginPath()
      c.moveTo(x + 32 * u, y - 5 * u)
      c.lineTo(x + 26 * u, y - 3 * u)
      c.lineTo(x + 9 * u, y + sin(spin) * 0.5 * u)
      c.stroke()
      if dt != 0 {
        next -= dt
        if next < 0 && notes.len < 5 {
          notes.push(Note(x: x + 6 * u, y: y - 10 * u, a: 0, g: notes.len % 2))
          next = 1.7
        }
      }
      for n in notes {
        n.a += dt / 4
        n.y -= dt * 13 * u
        let nx = n.x + sin(n.a * 9) * 9 * u
        let al = sin(clamp(n.a) * Double.pi)
        c.save()
        c.globalAlpha = al * 0.85
        c.translate(nx, n.y)
        c.scale(u, u)
        c.strokeStyle = p.night != 0 ? "#ffd9b0" : "#b3527a"
        c.fillStyle = c.strokeStyle
        c.lineWidth = 1.5
        ell(c, 0, 0, 3.2, 2.4, -0.4)
        c.fill()
        c.beginPath()
        c.moveTo(2.8, -1)
        c.lineTo(2.8, -13)
        c.quadraticCurveTo(8, -11, 7, -6)
        c.stroke()
        c.restore()
      }
      do {
        var i = notes.len
        while after(&i, -1) != 0 {
          if notes[i].a >= 1 { notes.splice(i, 1) }
        }
      }
    }
    // Fairy lights and photos
    let n = f.items.len
    let xs = spread(n, w * (h < 260 ? 0.37 : 0.025), w * 0.93, 9)
    func sy(_ x: Double) -> Double { h * 0.515 + 13 * u * sin((x / w * 3 % 1) * Double.pi) - f.py * 4 }
    let ox2 = -f.px * 9
    for i in stride(from: 0.0, to: 3, by: 1) {
      bulbs(c, w * i / 3 + ox2 - (i != 0 ? 0.0 : 20.0), h * 0.515 - f.py * 4, w * (i + 1) / 3 + ox2 + (i == 2 ? 20.0 : 0.0), h * 0.515 - f.py * 4, 13 * u, 11, ["#ffd98a", "#ffc27a", "#ffe9b8"], t, u, max(0.3, p.lamp) + f.fin * 0.3, p.night != 0 ? "#141338" : "#7a5a6a", 2)
    }
    f.items.forEachI { (i: Item, j: Double) -> Void in
      let x = xs[j] + ox2
      let y = sy(xs[j])
      let s = 15 * u * (1 + i.hover * 0.08)
      let a = sin(t * 0.9 + j * 1.9) * 0.045 + ((j * 7) % 5 - 2) * 0.022 + (i.pop != 0 ? sin(i.pop * 16) * 0.22 * i.pop : 0.0)
      let kk = clamp(i.k)
      c.save()
      c.translate(x, y)
      c.rotate(a)
      c.shadowColor = "rgba(30,15,50,.28)"
      c.shadowBlur = 9 * u
      c.shadowOffsetY = 4 * u
      c.fillStyle = shade(p, "#fffdf8", 0.2)
      rr(c, -s * 1.22, 5 * u, s * 2.44, s * 2.92, 1.6 * u)
      c.fill()
      c.shadowColor = "transparent"
      c.save()
      c.translate(0, 5 * u + s * 1.22)
      c.beginPath()
      c.rect(-s, -s, s * 2, s * 2)
      c.clip()
      c.fillStyle = p.night != 0 ? "#4a4478" : "#b9b0c4"
      c.fillRect(-s, -s, s * 2, s * 2)
      c.fillStyle = "rgba(255,255,255,.12)"
      c.beginPath()
      c.moveTo(-s, s)
      c.lineTo(s, -s)
      c.lineTo(s, -s * 0.3)
      c.lineTo(-s * 0.3, s)
      c.fill()
      if kk > 0.01 {
        c.globalAlpha = kk
        photo(c, s, j)
        c.globalAlpha = 1
        if kk < 1 {
          c.fillStyle = rgba("#fff4e0", (1 - kk) * 0.6)
          c.fillRect(-s, -s, s * 2, s * 2)
        }
      }
      c.restore()
      c.fillStyle = shade(p, "#e2a15c", 0.25)
      rr(c, -2.4 * u, -4 * u, 4.8 * u, 13 * u, 1.6 * u)
      c.fill()
      c.restore()
      i.x = x - a * s
      i.y = y + s * 1.5
      i.r = 24 * u
      if i.k > 0.4 && p.night > 0.4 { glow(c, i.x, i.y, 40 * u, "#ffdba6", 0.16 * kk) }
      if i.pop != 0 {
        glow(c, i.x, i.y, 62 * u * (1.3 - i.pop), "#fff6e0", i.pop * 0.7)
        for q in stride(from: 0.0, to: 8, by: 1) {
          let b = q / 8 * TAU + j
          let d = lerp(48, 12, i.pop) * u
          let X2 = i.x + cos(b) * d
          let Y2 = i.y + sin(b) * d - (1 - i.pop) * 8 * u
          c.save()
          c.translate(X2, Y2)
          c.rotate(b)
          c.globalAlpha = i.pop
          c.fillStyle = ["#ff8f7a", "#ffd166", "#a98bf0"][q % 3]
          c.beginPath()
          c.moveTo(0, -4 * u)
          c.quadraticCurveTo(0.8 * u, -0.8 * u, 4 * u, 0)
          c.quadraticCurveTo(0.8 * u, 0.8 * u, 0, 4 * u)
          c.quadraticCurveTo(-0.8 * u, 0.8 * u, -4 * u, 0)
          c.quadraticCurveTo(-0.8 * u, -0.8 * u, 0, -4 * u)
          c.fill()
          c.restore()
        }
      }
    }
    blit(f, plant)
    // All done: the disco ball comes out
    if f.fin > 0.01 {
      let x = w * 0.5
      let y = lerp(-40, 34, f.fin) * u
      for i in stride(from: 0.0, to: 26, by: 1) {
        let a = i * 2.4 + t * 0.35
        let d = (0.16 + (i * 0.618 % 1) * 0.62) * w * 0.62
        glow(c, x + cos(a) * d, h * 0.42 + sin(a * 1.3) * h * 0.4, (13 + i % 4 * 5) * u, ["#ffd6f0", "#fff0b8", "#bfe3ff", "#d9c6ff"][i % 4], 0.62 * f.fin)
      }
      c.strokeStyle = rgba("#6a617c", 0.8)
      c.lineWidth = 1.4 * u
      c.beginPath()
      c.moveTo(x, -20)
      c.lineTo(x, y)
      c.stroke()
      circle(c, x, y, 17 * u)
      c.fillStyle = lg(c, x - 17 * u, y - 17 * u, x + 17 * u, y + 17 * u, "#ffffff", "#b9b3dc", "#6d64a6")
      c.fill()
      c.save()
      c.clip()
      for r in stride(from: -4.0, through: 4, by: 1) {
        for q in stride(from: -4.0, through: 4, by: 1) {
          let b = sin(t * 3 + q * 2.1 + r * 3.3)
          c.fillStyle = b > 0.6 ? rgba("#ffffff", 0.9) : rgba("#4a4290", 0.12)
          c.fillRect(x + (q * 4 + ((t * 5) % 4) - 2) * u, y + r * 4 * u, 3.2 * u, 3.2 * u)
        }
      }
      c.restore()
      glow(c, x, y, 52 * u, "#ffffff", 0.4 * f.fin)
    }
  })
})
// ── Small things kept together ──
private final class Room {
  var draw: (Frame) -> Void
  init(draw: @escaping (Frame) -> Void) {
    self.draw = draw
  }
}
private final class Note {
  var x: Double
  var y: Double
  var a: Double
  var g: Double
  init(x: Double, y: Double, a: Double, g: Double) {
    self.x = x
    self.y = y
    self.a = a
    self.g = g
  }
}
