@testable import Core
import Foundation
private final class P {
  var sky: [String]
  var fort: [String]
  var dune: [[String]]
  var rim: String
  var night: Double
  var cloud: (String, String, Double)
  var camel: String
  var cloth: [String]
  var pole: String
  init(sky: [String], fort: [String], dune: [[String]], rim: String, night: Double, cloud: (String, String, Double), camel: String, cloth: [String], pole: String) {
    self.sky = sky
    self.fort = fort
    self.dune = dune
    self.rim = rim
    self.night = night
    self.cloud = cloud
    self.camel = camel
    self.cloth = cloth
    self.pole = pole
  }
}
private let PAL: [String: P] = [
  "morning": P(sky: ["#9cc6e8", "#e3dfe4", "#ffdcbb", "#ffcf9f"], fort: ["#e8b98e", "#c98f6c"], dune: [["#f5cfa0", "#e2ab78"], ["#f3bf86", "#d6945e"], ["#eeb074", "#c47a48"]], rim: "#fff0d0", night: 0, cloud: ("#ffffff", "#ffe2cc", 0.8), camel: "#9a5f3c", cloth: ["#d9406a", "#f2a93b", "#2f8f9d"], pole: "#7b4a30"),
  "noon": P(sky: ["#4aa3e2", "#8fcbf0", "#d8eef2", "#fbf2dc"], fort: ["#eec592", "#d39f6a"], dune: [["#fbdca6", "#eebb7c"], ["#f9cf8e", "#e3a663"], ["#f5c17a", "#d48e4c"]], rim: "#fffbe6", night: 0, cloud: ("#ffffff", "#e4f1f8", 0.9), camel: "#a4683f", cloth: ["#e0365f", "#f5ac2c", "#218a9c"], pole: "#85502f"),
  "evening": P(sky: ["#40357e", "#94508f", "#ef6f5c", "#ffb863"], fort: ["#8f4f66", "#643a62"], dune: [["#c9706a", "#98506a"], ["#a9566a", "#6f3c62"], ["#7f4365", "#4a2b52"]], rim: "#ffca8a", night: 0.5, cloud: ("#ffb089", "#a2588c", 0.8), camel: "#3a2142", cloth: ["#d9406a", "#f2a93b", "#3f8fa5"], pole: "#33203e"),
  "night": P(sky: ["#0a0e30", "#1c1f58", "#43357c", "#7a4c86"], fort: ["#3b3168", "#2a2453"], dune: [["#4a3f7c", "#34306a"], ["#38315f", "#272350"], ["#28244c", "#181637"]], rim: "#8f86c9", night: 1, cloud: ("#8179b8", "#4b4585", 0.38), camel: "#141230", cloth: ["#b83a68", "#cf8f3a", "#2f7690"], pole: "#17132f")
]
private let GLASS: [String] = ["#ff5d73", "#ffb52e", "#3fc7b4", "#5aa2ff", "#c97bff", "#ff8a3c", "#8bd450"]
private func camel(_ c: C, _ x: Double, _ y: Double, _ s: Double, _ t: Double, _ col: String, _ cloth: String, _ rider: Bool) {
  c.save()
  c.translate(x, y)
  c.scale(s, s)
  c.fillStyle = col
  c.strokeStyle = c.fillStyle
  c.lineCap = "round"
  c.lineJoin = "round"
  for q1 in [[-10.0, 0.0], [-7.0, 2.6], [9.0, 1.5], [12.0, 4.1]] {
    let lx = q1[0]
    let ph = q1[1]
    let a = sin(t * 2.6 + ph) * 0.32
    let kx = lx + sin(a) * 9
    let ky = -14.0 + 0.5
    let fx = kx + sin(a - 0.25 * (cos(t * 2.6 + ph) + 1)) * 11
    c.lineWidth = 3
    c.beginPath()
    c.moveTo(lx, -23)
    c.lineTo(kx, ky)
    c.stroke()
    c.lineWidth = 2
    c.beginPath()
    c.moveTo(kx, ky)
    c.lineTo(fx, -max(0, cos(t * 2.6 + ph)) * 2.4)
    c.stroke()
  }
  let b = sin(t * 5.2) * 0.7
  c.translate(0, b)
  c.beginPath()
  c.moveTo(-15, -25)
  c.bezierCurveTo(-15, -34, -8, -33, -5, -39)
  c.bezierCurveTo(-2, -45, 3, -44, 5, -37)
  c.bezierCurveTo(8, -33, 13, -33, 15, -29)
  c.bezierCurveTo(15, -22, 8, -19, 0, -20)
  c.bezierCurveTo(-8, -19, -15, -20, -15, -25)
  c.fill()
  c.lineWidth = 4.4
  c.beginPath()
  c.moveTo(13, -28)
  c.bezierCurveTo(21, -23, 20, -36, 23, -42)
  c.stroke()
  ell(c, 26, -43, 5, 2.7, 0.2)
  c.fill()
  c.lineWidth = 1.2
  c.beginPath()
  c.moveTo(-15, -27)
  c.quadraticCurveTo(-19, -23, -18, -17)
  c.stroke()
  c.fillStyle = cloth
  c.beginPath()
  c.moveTo(-8, -34)
  c.quadraticCurveTo(0, -46, 8, -34)
  c.lineTo(9, -25)
  c.lineTo(-9, -25)
  c.closePath()
  c.fill()
  c.fillStyle = "#ffd98a"
  for i in stride(from: -8.0, through: 8, by: 4) {
    circle(c, i, -24.6, 0.9)
    c.fill()
  }
  if rider {
    c.fillStyle = mix(cloth, "#ffffff", 0.65)
    ell(c, 0, -49, 4, 6.4)
    c.fill()
    c.fillStyle = mix(col, "#7a4a32", 0.5)
    circle(c, 0.8, -57, 2.7)
    c.fill()
    c.fillStyle = "#f0553a"
    ell(c, 0.4, -59.6, 4.1, 2.4, -0.15)
    c.fill()
  }
  c.restore()
}
/// A mirror-work lantern of coloured glass.
func lantern(_ c: C, _ x: Double, _ y: Double, _ s: Double, _ k: Double, _ col: String, _ a: Double, _ night: Double) {
  let g = clamp(k)
  c.save()
  c.translate(x, y)
  c.rotate(a)
  c.scale(s, s)
  c.strokeStyle = rgba("#5b3a2a", 0.8)
  c.lineWidth = 1
  c.beginPath()
  c.moveTo(0, -4)
  c.lineTo(0, 6)
  c.stroke()
  if g > 0.02 {
    glow(c, 0, 20, 52, col, g * (0.3 + night * 0.35))
    glow(c, 0, 20, 24, "#ffe6b0", g * 0.6)
  }
  c.fillStyle = mix("#c79347", "#5a4a6a", night * 0.4)
  c.beginPath()
  c.moveTo(-6.5, 11)
  c.quadraticCurveTo(0, 0, 6.5, 11)
  c.closePath()
  c.fill()
  circle(c, 0, 5, 1.9)
  c.fill()
  c.beginPath()
  c.moveTo(-6.5, 11)
  c.bezierCurveTo(-15, 16, -14, 26, -5.5, 31)
  c.lineTo(5.5, 31)
  c.bezierCurveTo(14, 26, 15, 16, 6.5, 11)
  c.closePath()
  c.fillStyle = lg(c, -12, 10, 12, 32, mix(mix(col, "#4a4266", 0.62), col, g), mix(mix(col, "#2f2a4c", 0.72), mix(col, "#fff0c0", 0.55), g))
  c.fill()
  c.save()
  c.clip()
  c.strokeStyle = rgba("#ffe7b8", 0.3 + g * 0.45)
  c.lineWidth = 0.9
  for q in [-7.0, -2.4, 2.4, 7.0] {
    c.beginPath()
    c.moveTo(q * 0.6, 10)
    c.quadraticCurveTo(q * 1.8, 21, q * 0.6, 32)
    c.stroke()
  }
  c.beginPath()
  c.moveTo(-15, 21)
  c.lineTo(15, 21)
  c.stroke()
  c.fillStyle = rgba("#fff6da", 0.25 + 0.65 * g)
  for q2 in [[-7.5, 17.0], [0.0, 16.0], [7.5, 17.0], [-4.5, 25.5], [4.5, 25.5]] {
    let p = q2[0]
    let q = q2[1]
    c.beginPath()
    c.moveTo(p, q - 2.2)
    c.lineTo(p + 1.7, q)
    c.lineTo(p, q + 2.2)
    c.lineTo(p - 1.7, q)
    c.fill()
  }
  c.restore()
  c.fillStyle = mix("#c79347", "#5a4a6a", night * 0.4)
  rr(c, -6, 30.4, 12, 2.6, 1.2)
  c.fill()
  c.strokeStyle = mix(col, "#ffd98a", 0.4)
  c.lineWidth = 1.2
  for q in [-2.4, 0.0, 2.4] {
    c.beginPath()
    c.moveTo(q, 33)
    c.lineTo(q * 1.3 - a * 9, 41)
    c.stroke()
  }
  c.restore()
}
let rajasthan: Scene = Scene(id: "rajasthan", name: "Thar desert", place: "Jaisalmer fort above the dunes", noun: ["lantern", "lanterns"], verb: "lit", finale: "Every lantern is lit. The desert is glowing.", hue: 40, accent: 32, ink: [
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
  let st = stars(r, 260, w, h * 0.72)
  let puffs = Puffs()
  let sp = Puffs()
  let d0: (Double) -> Double = wave(5, 11 * u, w * 0.7)
  let d1: (Double) -> Double = wave(13, 15 * u, w * 0.85)
  let d2: (Double) -> Double = wave(29, 14 * u, w * 0.9)
  func y0(_ x: Double) -> Double { h * 0.62 + d0(x) }
  func y1(_ x: Double) -> Double { h * 0.73 + d1(x) }
  func y2(_ x: Double) -> Double { h * 0.88 + d2(x) }
  let milky = r() * 9
  let L0 = k.layer(0, { (c: C) -> Void in
    sky(c, w, h, p.sky, 0.7)
    if p.night > 0.8 {
      c.save()
      c.translate(w * 0.62, h * 0.18)
      c.rotate(-0.32)
      let q: () -> Double = rng(3)
      for i in stride(from: 0.0, to: 46, by: 1) {
        glow(c, (q() - 0.5) * w * 0.9, (q() - 0.5) * h * 0.22, (30 + q() * 60) * u, i % 3 != 0 ? "#8a86e0" : "#d59ad6", 0.05)
      }
      c.fillStyle = "#fff"
      for i in stride(from: 0.0, to: 300, by: 1) {
        c.globalAlpha = q() * 0.55
        circle(c, (q() - 0.5) * w, (q() + q() - 1) * h * 0.13, q() * 0.8)
        c.fill()
      }
      c.restore()
    }
  })
  let fx = w * 0.5
  let fw = 250 * u
  var wins: [[Double]] = []
  let L1 = k.layer(5, { (c: C) -> Void in
    let by = h * 0.68
    let F = lg(c, 0, by - 118 * u, 0, by, p.fort[0], p.fort[1])
    c.fillStyle = F
    let q: () -> Double = rng(8)
    c.beginPath()
    c.moveTo(fx - fw * 0.72, by)
    c.quadraticCurveTo(fx - fw * 0.5, by - 42 * u, fx - fw * 0.44, by - 44 * u)
    c.lineTo(fx + fw * 0.44, by - 44 * u)
    c.quadraticCurveTo(fx + fw * 0.52, by - 40 * u, fx + fw * 0.74, by)
    c.fill()
    for i in stride(from: 0.0, to: 9, by: 1) {
      let x = fx - fw * 0.42 + i * fw * 0.105
      let H = (24 + (i % 2) * 5) * u
      c.fillStyle = lg(c, x - 13 * u, 0, x + 13 * u, 0, p.fort[0], p.fort[1])
      c.beginPath()
      c.moveTo(x - 14 * u, by - 34 * u)
      c.lineTo(x - 11 * u, by - 44 * u - H)
      c.lineTo(x + 11 * u, by - 44 * u - H)
      c.lineTo(x + 14 * u, by - 34 * u)
      c.fill()
      for j in stride(from: -2.0, through: 2, by: 1) {
        c.beginPath()
        c.arc(x + j * 4.6 * u, by - 44 * u - H, 2.2 * u, Double.pi, 0)
        c.fill()
      }
    }
    c.fillStyle = F
    let T: [[Double]] = [[-0.24, 34.0, 54.0], [-0.1, 44.0, 78.0], [0.05, 58.0, 62.0], [0.21, 40.0, 86.0], [0.33, 26.0, 50.0]]
    for q3 in T {
      let a = q3[0]
      let W = q3[1]
      let H = q3[2]
      let x = fx + a * fw
      c.fillStyle = lg(c, x - W * u / 2, 0, x + W * u / 2, 0, mix(p.fort[0], "#ffffff", 0.08), p.fort[1])
      c.fillRect(x - W / 2 * u, by - (44 + H) * u, W * u, H * u + 6)
      let nn: Double = W > 50 ? 3.0 : 2.0
      for i in stride(from: 0.0, to: nn, by: 1) {
        let dx = x + (i - (nn - 1) / 2) * 15 * u
        let dy = by - (44 + H) * u
        c.fillRect(dx - 6 * u, dy - 9 * u, 1.7 * u, 9 * u)
        c.fillRect(dx + 4.3 * u, dy - 9 * u, 1.7 * u, 9 * u)
        c.beginPath()
        c.moveTo(dx - 7.4 * u, dy - 8.6 * u)
        c.bezierCurveTo(dx - 6 * u, dy - 18 * u, dx - 1 * u, dy - 17 * u, dx, dy - 23 * u)
        c.bezierCurveTo(dx + 1 * u, dy - 17 * u, dx + 6 * u, dy - 18 * u, dx + 7.4 * u, dy - 8.6 * u)
        c.fill()
      }
      for i in stride(from: 0.0, to: 2 + floor(H / 28), by: 1) {
        for j in stride(from: 0.0, to: nn, by: 1) {
          let X = x + (j - (nn - 1) / 2) * 14 * u
          let Y = by - (44 + H - 11 - i * 18) * u
          if Y > by - 50 * u { continue }
          c.fillStyle = rgba(mix(p.fort[1], "#3a1c3a", 0.45), 0.62)
          c.beginPath()
          c.roundRect(X - 2.8 * u, Y - 4.5 * u, 5.6 * u, 9 * u, [2.8 * u, 2.8 * u, 0.0, 0.0])
          c.fill()
          if q() < 0.66 { wins.push([X, Y]) }
        }
      }
      c.fillStyle = F
    }
    hill(c, w, h, y0, lg(c, 0, h * 0.58, 0, h * 0.86, p.dune[0][0], p.dune[0][1]))
  })
  func shade(_ c: C, _ y: @escaping (Double) -> Double, _ col: [String], _ seed: Double, _ n: Double) {
    hill(c, w, h, y, lg(c, 0, h * 0.66, 0, h, col[0], col[1]))
    c.save()
    c.beginPath()
    c.moveTo(-60, h + 60)
    for x in stride(from: -60.0, through: w + 60, by: 8) { c.lineTo(x, y(x)) }
    c.lineTo(w + 60, h + 60)
    c.clip()
    let q: () -> Double = rng(seed)
    for i in stride(from: 0.0, to: 3, by: 1) {
      let x = w * (0.1 + i * 0.34 + q() * 0.1)
      let l = w * (0.2 + q() * 0.12)
      c.beginPath()
      c.moveTo(x, y(x) - 2)
      c.bezierCurveTo(x + l * 0.2, y(x) + 34 * u, x + l * 0.6, y(x + l) + 20 * u, x + l, y(x + l) + 74 * u)
      c.lineTo(x - l * 0.2, h + 60)
      c.bezierCurveTo(x - l * 0.02, y(x) + 70 * u, x - l * 0.05, y(x) + 30 * u, x, y(x) - 2)
      c.fillStyle = rgba(mix(col[1], "#4a1f4a", 0.25), 0.34)
      c.fill()
    }
    c.lineWidth = 1 * u
    for i in stride(from: 0.0, to: n, by: 1) {
      c.strokeStyle = rgba(i % 2 != 0 ? p.rim : mix(col[1], "#5a2a4a", 0.4), 0.15)
      c.beginPath()
      for x in stride(from: -60.0, through: w + 60, by: 12) {
        let Y = y(x) + (8 + i * 6.4) * u + sin(x / (44 * u) + i * 0.9 + sin(x / (170 * u)) * 2) * 1.9 * u
        if x < -50 { c.moveTo(x, Y) } else { c.lineTo(x, Y) }
      }
      c.stroke()
    }
    c.restore()
    c.strokeStyle = rgba(p.rim, 0.55)
    c.lineWidth = 1.4 * u
    c.beginPath()
    for x in stride(from: -60.0, through: w + 60, by: 8) { if x < -50 { c.moveTo(x, y(x)) } else { c.lineTo(x, y(x)) } }
    c.stroke()
  }
  let tents: [[Double]] = [[0.8, 1.0], [0.872, 0.82]]
  let L2 = k.layer(10, { (c: C) -> Void in shade(c, y1, p.dune[1], 4, 7) })
  let L3 = k.layer(20, { (c: C) -> Void in
    shade(c, y2, p.dune[2], 9, 7)
    for q4 in tents {
      let a = q4[0]
      let s = q4[1]
      let x = a * w
      let y = y2(x) + 7 * u
      let S = 44 * u * s
      let a1 = mix("#fff0dc", "#3a2c66", p.night * 0.55)
      let b1 = mix("#d9485f", "#3a2c66", p.night * 0.45)
      c.beginPath()
      c.moveTo(x - S, y)
      c.quadraticCurveTo(x - S * 0.35, y - S * 0.62, x, y - S * 1.16)
      c.quadraticCurveTo(x + S * 0.35, y - S * 0.62, x + S, y)
      c.closePath()
      c.fillStyle = a1
      c.fill()
      c.save()
      c.clip()
      c.fillStyle = b1
      for i in stride(from: -3.0, through: 3, by: 2) {
        c.beginPath()
        c.moveTo(x, y - S * 1.2)
        c.lineTo(x + i * S * 0.3 - S * 0.14, y)
        c.lineTo(x + i * S * 0.3 + S * 0.15, y)
        c.fill()
      }
      c.fillStyle = p.night > 0.3 ? "#ffcb73" : mix(p.camel, "#40202a", 0.4)
      c.beginPath()
      c.moveTo(x, y - S * 0.72)
      c.quadraticCurveTo(x - S * 0.08, y - S * 0.3, x - S * 0.25, y)
      c.lineTo(x + S * 0.25, y)
      c.quadraticCurveTo(x + S * 0.08, y - S * 0.3, x, y - S * 0.72)
      c.fill()
      c.restore()
      c.strokeStyle = p.pole
      c.lineWidth = 1.4 * u
      c.beginPath()
      c.moveTo(x, y - S * 1.12)
      c.lineTo(x, y - S * 1.4)
      c.stroke()
      c.fillStyle = "#f2a93b"
      c.beginPath()
      c.moveTo(x, y - S * 1.4)
      c.lineTo(x + S * 0.26, y - S * 1.32)
      c.lineTo(x, y - S * 1.24)
      c.fill()
    }
    let q: () -> Double = rng(12)
    for q5 in [[0.045, 78.0], [0.958, 62.0]] {
      let a = q5[0]
      let S = q5[1]
      let x = a * w
      let y = y2(x) + 16 * u
      let g = mix("#7d9a58", "#1d2144", p.night * 0.82)
      let t0 = mix("#7a4e33", "#141030", p.night * 0.8)
      c.strokeStyle = t0
      c.lineCap = "round"
      c.lineWidth = 4 * u
      c.beginPath()
      c.moveTo(x, y)
      c.quadraticCurveTo(x + 5 * u, y - S * 0.3 * u, x - 2 * u, y - S * 0.6 * u)
      c.stroke()
      c.lineWidth = 2 * u
      for d in [-26.0, -12.0, 14.0, 28.0] {
        c.beginPath()
        c.moveTo(x + 1 * u, y - S * 0.42 * u)
        c.quadraticCurveTo(x + d * 0.4 * u, y - S * 0.62 * u, x + d * u, y - S * (0.8 - abs(d) * 0.003) * u)
        c.stroke()
      }
      for i in stride(from: 0.0, to: 46, by: 1) {
        let A = q() * TAU
        let D = sqrt(q())
        ell(c, x + cos(A) * D * 40 * u, y - S * 0.86 * u + sin(A) * D * 12 * u, (4 + q() * 7) * u, (2 + q() * 2.4) * u)
        c.fillStyle = i % 3 != 0 ? g : mix(g, "#e6f0a0", p.night > 0.4 ? 0.08 : 0.3)
        c.fill()
      }
    }
    for i in stride(from: 0.0, to: 9, by: 1) {
      let x = q() * w
      let y = y2(x) + (12 + q() * 22) * u
      c.strokeStyle = mix("#9aa35c", "#201c44", p.night * 0.8)
      c.lineWidth = 1.2 * u
      for j in stride(from: -3.0, through: 3, by: 1) {
        c.beginPath()
        c.moveTo(x, y)
        c.quadraticCurveTo(x + j * 1.6 * u, y - 6 * u, x + j * 3.4 * u, y - (11 - abs(j)) * u)
        c.stroke()
      }
    }
  })
  let cl = [0.0, 1.0, 2.0].map { (i: Double) -> Drift in
    return (Drift(img: cloud(60 + i, 240, p.cloud.0, p.cloud.1, 0.7), w: (170 + i * 40) * u, x: w * (0.16 + i * 0.38), y: h * (0.05 + i * 0.05), v: 2, a: p.cloud.2))
  }
  var smoke = 0.0
  var shoot = 5.0
  var sx = 0.0
  var sy = 0.0
  var sa = 0.0
  return Runtime(draw: { (f: Frame) -> Void in
    let c = f.c
    let t = f.t
    let dt = f.dt
    blit(f, L0)
    if p.night > 0.3 { drawStars(c, st, t, p.night) }
    if tod == "night" {
      moon(c, w * 0.79, h * 0.2, 17 * u, k.phase)
      if dt != 0 {
        shoot -= dt
        if shoot < 0 {
          shoot = 7 + chance() * 9
          sx = w * (0.35 + chance() * 0.4)
          sy = h * 0.06
          sa = 1
        }
      }
      if sa > 0 {
        sa -= dt * 1.1
        let q = 1 - sa
        let X = sx - q * 240 * u
        let Y = sy + q * 84 * u
        c.strokeStyle = lg(c, X, Y, X + 82 * u, Y - 28 * u, rgba("#ffffff", 0.9 * max(0, sa)), "rgba(255,255,255,0)")
        c.lineWidth = 1.7 * u
        c.beginPath()
        c.moveTo(X, Y)
        c.lineTo(X + 82 * u, Y - 28 * u)
        c.stroke()
      }
    } else if tod == "evening" { sun(c, w * 0.68, h * 0.5, 30 * u, "#fff1c4", "#ffae52", "#ff7f50", t, 0.35) } else { sun(c, w * 0.74, h * (tod == "noon" ? 0.17 : 0.3), 21 * u, "#fffbe6", "#ffd564", "#ffdf96", t, 0.55) }
    drawDrift(c, cl, t, w, -f.px * 2)
    if p.night < 0.8 { birds(c, w * 0.4 + sin(t * 0.05) * 80, h * 0.26, t, rgba("#5a3a4a", 0.6), 4, 0.9 * u) }
    blit(f, L1)
    if p.night > 0.3 {
      for i in stride(from: 0.0, to: wins.len, by: 1) {
        let got6 = wins[i]
        let x = got6[0]
        let y = got6[1]
        let X = x - f.px * 5
        let Y = y - f.py * 2
        c.fillStyle = rgba("#ffd27a", 0.92 * p.night)
        c.beginPath()
        c.roundRect(X - 2.4 * u, Y - 4 * u, 4.8 * u, 8 * u, [2.4 * u, 2.4 * u, 0.0, 0.0])
        c.fill()
        glow(c, X, Y, 13 * u, "#ffae4d", 0.4 * p.night * (0.85 + 0.15 * sin(t * 3 + i * 2)))
      }
    }
    blit(f, L2)
    let span = w + 300 * u
    for i in stride(from: 0.0, to: 4, by: 1) {
      let x = w + 90 * u - ((t * 7.5 * u + w * 0.62 - i * 62 * u + span * 4) % span)
      c.save()
      c.translate(x - f.px * 10, y1(x) + 1.5 * u - f.py * 4)
      c.scale(-1, 1)
      camel(c, 0, 0, 0.82 * u, t + i * 0.8, p.camel, p.cloth[i % 3], i == 0 || i == 2)
      c.restore()
    }
    blit(f, L3)
    for q7 in tents {
      let a = q7[0]
      let s = q7[1]
      if p.night > 0.3 { glow(c, a * w - f.px * 20, y2(a * w) - 8 * u, 56 * u * s, "#ffb554", 0.34 * p.night) }
    }
    // Campfire
    let cx = w * 0.728 - f.px * 20
    let cy = y2(w * 0.728) + 13 * u - f.py * 8
    if p.night != 0 {
      glow(c, cx, cy - 6 * u, (96 + 6 * sin(t * 8)) * u, "#ff8d3a", 0.5 * p.night)
      smoke -= dt
      if dt != 0 && smoke < 0 {
        smoke = 0.13
        sp.add(Puff(x: cx + (chance() - 0.5) * 8 * u, y: cy - 12 * u, vx: (chance() - 0.5) * 14 * u, vy: -(32 + chance() * 28) * u, r: 1.8 * u, a: 0.95, life: 1.5, col: "#ffb14a"))
      }
    } else {
      smoke -= dt
      if dt != 0 && smoke < 0 {
        smoke = 0.5
        puffs.add(Puff(x: cx, y: cy - 8 * u, vx: 5 * u, vy: -12 * u, r: 5 * u, a: 0.3, life: 4, col: "#e9e0da"))
      }
    }
    c.strokeStyle = mix("#6b4028", "#1a1230", p.night * 0.4)
    c.lineWidth = 3.4 * u
    c.lineCap = "round"
    for q8 in [[-10.0, 8.0], [10.0, -8.0]] {
      let a = q8[0]
      let b = q8[1]
      c.beginPath()
      c.moveTo(cx + a * u, cy)
      c.lineTo(cx + b * u, cy - 5 * u)
      c.stroke()
    }
    for (s, col) in [(1.0, "#ff7a2c"), (0.66, "#ffb63e"), (0.36, "#fff0b0")] {
      let H = (21 + 4 * sin(t * 9 + s * 5) + 2 * sin(t * 17)) * s * u
      let W = 8 * s * u
      let sw = sin(t * 6 + s * 3) * 3 * u * s
      c.beginPath()
      c.moveTo(cx - W, cy - 3 * u)
      c.bezierCurveTo(cx - W * 1.2, cy - H * 0.5, cx + sw * 0.4, cy - H * 0.6, cx + sw, cy - H - 3 * u)
      c.bezierCurveTo(cx + W * 0.5, cy - H * 0.6, cx + W * 1.3, cy - H * 0.4, cx + W, cy - 3 * u)
      c.quadraticCurveTo(cx, cy + 2 * u, cx - W, cy - 3 * u)
      c.fillStyle = col
      c.fill()
    }
    sp.step(dt)
    sp.draw(c, 0.2, true)
    puffs.step(dt)
    puffs.draw(c, 4)
    // Lanterns on two swagged ropes between poles
    let n = f.items.len
    let posts: [Double] = [-0.02, 0.33, 0.66, 1.02]
    let sag = 40 * u
    let top = h * 0.36
    func rope(_ q: Double) -> [Double] {
      var i = 0.0
      while i < 2 && q > posts[i + 1] { i += 1 }
      let e = (q - posts[i]) / (posts[i + 1] - posts[i])
      return [q * w - f.px * 15, top + (i == 1 ? 6.0 : 0.0) * u + 4 * e * (1 - e) * sag + sin(t * 0.8 + q * 9) * 1.5 * u - f.py * 5]
    }
    c.lineCap = "round"
    for a in [0.33, 0.66] {
      let got10 = rope(a)
      let x = got10[0]
      let y = got10[1]
      c.strokeStyle = p.pole
      c.lineWidth = 3.8 * u
      c.beginPath()
      c.moveTo(x, y - 7 * u)
      c.lineTo(x, y2(a * w) + 14 * u)
      c.stroke()
      c.fillStyle = "#d9a44a"
      circle(c, x, y - 9 * u, 3.4 * u)
      c.fill()
    }
    c.strokeStyle = mix(p.pole, "#caa27a", 0.2)
    c.lineWidth = 1.5 * u
    curve(c, made(49) { (i: Double) -> [Double] in return rope(-0.02 + i / 48 * 1.04) })
    c.stroke()
    for i in stride(from: 0.0, to: 52, by: 1) {
      let got11 = rope((i + 0.5) / 52)
      let x = got11[0]
      let y = got11[1]
      c.fillStyle = ["#e8476a", "#f6b83c", "#3aa6a0", "#f5efe0"][i % 4]
      c.beginPath()
      c.moveTo(x - 3.6 * u, y)
      c.lineTo(x + 3.6 * u, y)
      c.lineTo(x + sin(t * 2 + i) * 1.4 * u, y + 8 * u)
      c.fill()
    }
    f.items.forEachI { (i: Item, j: Double) -> Void in
      var q = lerp(0.05, 0.95, n > 1 ? j / (n - 1) : 0.5)
      for a in [0.33, 0.66] { if abs(q - a) < 0.018 { q = a + (q < a ? -0.024 : 0.024) } }
      let got12 = rope(q)
      let x = got12[0]
      let y = got12[1]
      let a = sin(t * 1.1 + j * 1.3) * 0.055 + (i.pop != 0 ? sin(i.pop * 18) * 0.22 * i.pop : 0.0)
      let s = 1 * u * (1 + i.hover * 0.1)
      lantern(c, x, y + 5 * u, s, i.k * (1 + 0.05 * sin(t * 5 + j) + f.fin * 0.12 * sin(t * 2.5 + j * 0.8)), GLASS[j % 7], a, p.night)
      i.x = x
      i.y = y + 26 * u
      i.r = 21 * u
      if i.pop != 0 { glow(c, i.x, i.y, 74 * u * (1.4 - i.pop), GLASS[j % 7], i.pop * 0.75) }
      if p.night != 0 && i.k > 0.05 {
        let gy = y2(x) + 26 * u
        c.save()
        c.translate(x, gy)
        c.scale(1, 0.26)
        glow(c, 0, 0, 56 * u, GLASS[j % 7], 0.26 * i.k * p.night)
        c.restore()
      }
    }
    if f.fin != 0 {
      for i in stride(from: 0.0, to: 14, by: 1) {
        let q = (i * 0.618) % 1
        let e = (t * 0.035 + q) % 1
        let x = w * (0.08 + 0.86 * ((i * 0.381) % 1)) + sin(t * 0.4 + i) * 14
        let y = lerp(h * 0.9, -h * 0.05, e)
        let a = f.fin * sin(e * Double.pi) ** 0.6
        glow(c, x, y, 26 * u, "#ff9d45", 0.55 * a)
        c.globalAlpha = a
        c.fillStyle = lg(c, 0, y - 9 * u, 0, y + 7 * u, "#ff9a4a", "#ffe9a6")
        c.beginPath()
        c.moveTo(x - 5 * u, y + 7 * u)
        c.quadraticCurveTo(x - 8.5 * u, y - 8 * u, x, y - 10 * u)
        c.quadraticCurveTo(x + 8.5 * u, y - 8 * u, x + 5 * u, y + 7 * u)
        c.fill()
        c.globalAlpha = 1
      }
    }
  })
})
// ── Small things kept together ──
private final class Rajasthan {
  var draw: (Frame) -> Void
  init(draw: @escaping (Frame) -> Void) {
    self.draw = draw
  }
}
