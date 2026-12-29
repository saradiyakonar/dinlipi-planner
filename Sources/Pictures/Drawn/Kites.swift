@testable import Core
import Foundation
private final class P {
  var sky: [String]
  var far: String
  var walls: [String]
  var shade: String
  var water: String
  var win: String
  var night: Double
  var cloud: (String, String, Double)
  var steel: String
  init(sky: [String], far: String, walls: [String], shade: String, water: String, win: String, night: Double, cloud: (String, String, Double), steel: String) {
    self.sky = sky
    self.far = far
    self.walls = walls
    self.shade = shade
    self.water = water
    self.win = win
    self.night = night
    self.cloud = cloud
    self.steel = steel
  }
}
private let PAL: [String: P] = [
  "morning": P(sky: ["#7fbce8", "#c5e0ee", "#ffe9cd", "#ffd9ae"], far: "#b9c6d6", walls: ["#e6b98f", "#d99680", "#ecd6b0", "#c7a7a8", "#a9bfae"], shade: "#8a5a58", water: "#cfe0e2", win: "#75849c", night: 0, cloud: ("#ffffff", "#ffe6d4", 0.95), steel: "#8f9fb8"),
  "noon": P(sky: ["#3d9be2", "#83c8f3", "#cfeaf5", "#eff8ee"], far: "#b5cfe2", walls: ["#f0c391", "#e59f82", "#f6e2b6", "#d3b0b0", "#aeccb6"], shade: "#94605a", water: "#bfe0ea", win: "#6f8fae", night: 0, cloud: ("#ffffff", "#dff0fa", 1.0), steel: "#8aa5c2"),
  "evening": P(sky: ["#453f88", "#a05c98", "#f4816c", "#ffc77c"], far: "#8b6494", walls: ["#8f5f76", "#7c4a6c", "#a0748a", "#6c5284", "#665a80"], shade: "#3e2350", water: "#f0a07c", win: "#ffcf80", night: 0.55, cloud: ("#ffc2a0", "#ad6799", 0.85), steel: "#64497c"),
  "night": P(sky: ["#0a1132", "#1a2558", "#2f3f7e", "#55609a"], far: "#27346a", walls: ["#30346a", "#292a5a", "#3a3e74", "#262f60", "#2c3866"], shade: "#141636", water: "#4a5c96", win: "#ffcf80", night: 1, cloud: ("#7382b8", "#46548f", 0.4), steel: "#1d2852")
]
private let KC: [[String]] = [["#ff4d5e", "#ffd23f"], ["#2bb3a3", "#fff1c9"], ["#ff9f1c", "#e0286b"], ["#5b6cf0", "#ffd6e4"], ["#e0286b", "#ffe066"], ["#24a0e0", "#ff7a4d"], ["#8bc34a", "#7b3fb0"]]
func kite(_ c: C, _ x: Double, _ y: Double, _ s: Double, _ a: Double, _ col: [String], _ t: Double, _ dim: Double) {
  c.save()
  c.translate(x, y)
  c.rotate(a)
  c.scale(s, s)
  let A = mix(col[0], "#26306a", dim)
  let B = mix(col[1], "#26306a", dim)
  c.beginPath()
  c.moveTo(0, -21)
  c.quadraticCurveTo(9, -10, 19, 0)
  c.lineTo(0, 21)
  c.lineTo(-19, 0)
  c.quadraticCurveTo(-9, -10, 0, -21)
  c.closePath()
  c.fillStyle = A
  c.fill()
  c.save()
  c.clip()
  c.fillStyle = B
  c.fillRect(0, -22, 20, 22)
  c.fillRect(-20, 0, 20, 22)
  circle(c, 0, 0, 6.4)
  c.fillStyle = A
  c.fill()
  circle(c, 0, 0, 3.2)
  c.fillStyle = B
  c.fill()
  c.fillStyle = "rgba(255,255,255,.16)"
  c.beginPath()
  c.moveTo(0, -21)
  c.lineTo(-19, 0)
  c.lineTo(0, 21)
  c.fill()
  c.restore()
  c.strokeStyle = "rgba(60,30,30,.55)"
  c.lineWidth = 0.9
  c.beginPath()
  c.moveTo(0, -21)
  c.lineTo(0, 21)
  c.moveTo(-19, 0)
  c.quadraticCurveTo(0, -14, 19, 0)
  c.stroke()
  c.fillStyle = A
  c.beginPath()
  c.moveTo(0, 19)
  c.lineTo(-6 + sin(t * 7) * 1.4, 28)
  c.lineTo(6 + sin(t * 7 + 1) * 1.4, 28)
  c.closePath()
  c.fill()
  c.restore()
}
let kites: Scene = Scene(id: "kites", name: "Rooftop kites", place: "North Kolkata roofs and the Howrah Bridge", noun: ["kite", "kites"], verb: "flying", finale: "The whole sky is yours.", hue: 230, accent: 25, ink: [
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
  let hy = h * 0.69
  let L0 = k.layer(0, { (c: C) -> Void in sky(c, w, h, p.sky, 0.75) })
  let L1 = k.layer(4, { (c: C) -> Void in
    let q: () -> Double = rng(5)
    c.fillStyle = mix(p.far, p.sky[3], 0.35)
    do {
      var x = -40.0
      while x < w + 60 {
        let W = (20 + q() * 40) * u
        let H = (12 + q() * 38) * u
        c.fillRect(x, hy - H, W + 1, H + 4)
        x += W
      }
    }
    c.fillStyle = lg(c, 0, hy, 0, h * 0.86, p.water, mix(p.water, p.far, 0.5))
    c.fillRect(-60, hy, w + 120, h)
    // Howrah Bridge: cantilever truss
    let X = w * 0.57
    let W = min(w * 0.23, 270 * u)
    let T = 104 * u
    let y = hy + 2 * u
    let deck = y - 21 * u
    func top(_ d: Double) -> Double {
      let a = abs(d)
      return a > 0.52 ? lerp(T, 26 * u, clamp((a - 0.52) / 0.48)) : lerp(38 * u, T, (a / 0.52) ** 1.7)
    }
    c.strokeStyle = p.steel
    c.lineCap = "round"
    func P(_ d: Double) -> [Double] { [X + d * W, y - top(d)] }
    c.lineWidth = 2.8 * u
    c.beginPath()
    for i in stride(from: -20.0, through: 20, by: 1) {
      let got1 = P(i / 20)
      let a = got1[0]
      let b = got1[1]
      if i == -20 { c.moveTo(a, b) } else { c.lineTo(a, b) }
    }
    c.stroke()
    c.lineWidth = 3.4 * u
    c.beginPath()
    c.moveTo(X - W * 1.25, deck)
    c.lineTo(X + W * 1.25, deck)
    c.stroke()
    c.lineWidth = 1 * u
    c.beginPath()
    for i in stride(from: -20.0, to: 20, by: 1) {
      let got2 = P(i / 20)
      let a = got2[0]
      let b = got2[1]
      let got3 = P((i + 1) / 20)
      let a2 = got3[0]
      let b2 = got3[1]
      c.moveTo(a, b)
      c.lineTo(a, deck)
      if i % 2 != 0 {
        c.moveTo(a, b)
        c.lineTo(a2, deck)
      } else {
        c.moveTo(a, deck)
        c.lineTo(a2, b2)
      }
    }
    c.stroke()
    for d in [-0.52, 0.52] {
      c.lineWidth = 5 * u
      c.beginPath()
      c.moveTo(X + d * W, y - T)
      c.lineTo(X + d * W, y + 5 * u)
      c.stroke()
    }
  })
  var people: [[Double]] = []
  let L2 = k.layer(11, { (c: C) -> Void in
    let q: () -> Double = rng(23)
    var n = 0.0
    do {
      var x = -34 * u
      while x < w + 40 {
        let W = (86 + q() * 82) * u
        let H = (36 + q() * 50 - 24 * exp(-((((x + W / 2) / w - 0.57) / 0.2) ** 2))) * u
        let y = h * 0.92 - H
        let col = p.walls[n % 5]
        c.fillStyle = lg(c, 0, y, 0, h, col, mix(col, p.shade, 0.4))
        c.fillRect(x, y, W + 1, h)
        c.fillStyle = mix(col, "#ffffff", p.night != 0 ? 0.08 : 0.34)
        c.fillRect(x - 1.5 * u, y - 3 * u, W + 3 * u, 5 * u)
        for a in stride(from: 3.0, to: W / u - 3, by: 7.5) {
          c.beginPath()
          c.roundRect(x + a * u, y - 14 * u, 3.4 * u, 12 * u, 1.6 * u)
          c.fill()
        }
        c.fillRect(x, y - 16 * u, W, 3 * u)
        if n % 3 == 0 {
          let X = x + W * 0.72
          c.fillStyle = mix("#2d3340", p.shade, 0.3)
          rr(c, X - 15 * u, y - 39 * u, 30 * u, 23 * u, 4 * u)
          c.fill()
          c.fillRect(X - 11 * u, y - 43 * u, 22 * u, 5 * u)
          c.strokeStyle = rgba("#ffffff", 0.12)
          c.lineWidth = u
          for i in stride(from: 1.0, to: 4, by: 1) {
            c.beginPath()
            c.moveTo(X - 15 * u, y - (17 + i * 5.4) * u)
            c.lineTo(X + 15 * u, y - (17 + i * 5.4) * u)
            c.stroke()
          }
        } else if n % 3 == 1 {
          let X = x + W * 0.7
          c.fillStyle = mix(col, p.shade, 0.18)
          c.fillRect(X - 19 * u, y - 44 * u, 38 * u, 42 * u)
          c.fillStyle = p.night != 0 ? p.win : mix(p.shade, col, 0.2)
          c.fillRect(X - 6 * u, y - 32 * u, 12 * u, 28 * u)
          c.fillStyle = mix(col, "#ffffff", p.night != 0 ? 0.06 : 0.25)
          c.fillRect(X - 22 * u, y - 47 * u, 44 * u, 4 * u)
        } else {
          let X = x + W * 0.8
          c.strokeStyle = mix(p.shade, "#000000", 0.15)
          c.lineWidth = 1.3 * u
          c.beginPath()
          c.moveTo(X, y - 14 * u)
          c.lineTo(X, y - 54 * u)
          for e in [-48.0, -42.0, -36.0] {
            c.moveTo(X - 10 * u, y + e * u)
            c.lineTo(X + 10 * u, y + e * u)
          }
          c.stroke()
        }
        people.push([x + W * 0.3, y - 2 * u, n])
        let m = floor(W / (25 * u))
        for a in stride(from: 0.0, to: m, by: 1) {
          for b in stride(from: 0.0, to: 3, by: 1) {
            let X = x + (a + 0.5) * W / m
            let Y = y + (15 + b * 27) * u
            let z = q()
            let on = p.night > 0.3 && z < 0.62
            c.fillStyle = mix("#2f7a68", p.shade, 0.35)
            c.fillRect(X - 9 * u, Y - 7 * u, 18 * u, 15 * u)
            c.fillStyle = on ? p.win : mix(p.win, p.shade, p.night > 0.3 ? 0.86 : 0.2)
            c.fillRect(X - 4.5 * u, Y - 7 * u, 9 * u, 15 * u)
            if on { wins.push([X, Y]) }
          }
        }
        x += W
        n += 1
      }
    }
    // Washing on a line
    c.strokeStyle = rgba(p.shade, 0.6)
    c.lineWidth = u
  })
  let cl = [0.0, 1.0, 2.0, 3.0].map { (i: Double) -> Drift in
    return (Drift(img: cloud(140 + i, 220, p.cloud.0, p.cloud.1), w: (150 + i * 34) * u, x: w * (0.08 + i * 0.29), y: h * (0.05 + (i % 3) * 0.12), v: 3 + i, a: p.cloud.2 * 0.9))
  }
  let far = made(9) { (i: Double) -> [Double] in return [0.3 + r() * 0.68, 0.08 + r() * 0.42, r() * 7, i] }
  return Runtime(draw: { (f: Frame) -> Void in
    let c = f.c
    let t = f.t
    blit(f, L0)
    if p.night > 0.3 { drawStars(c, st, t, p.night) }
    if tod == "night" { moon(c, w * 0.8, h * 0.18, 17 * u, k.phase) } else if tod == "evening" { sun(c, w * 0.57, hy - 14 * u, 24 * u, "#fff3cc", "#ffb45a", "#ff8c5e", t, 0.4) } else { sun(c, w * 0.8, h * (tod == "noon" ? 0.18 : 0.25), 20 * u, "#fffbe6", "#ffd96a", "#ffe29c", t, 0.5) }
    drawDrift(c, cl, t, w, -f.px * 2)
    if p.night < 0.8 { birds(c, w * 0.36 + sin(t * 0.07) * 90, h * 0.42, t, rgba("#4a4a6a", 0.55), 6, 0.8 * u) }
    blit(f, L1)
    c.fillStyle = rgba("#ffffff", p.night != 0 ? 0.16 : 0.42)
    for i in stride(from: 0.0, to: 22, by: 1) {
      let x = ((i * 0.618 % 1) * w + t * 3) % w
      let b = sin(t * 1.3 + i * 2)
      if b > 0 {
        ell(c, x, hy + (6 + (i % 5) * 7) * u, (6 + i % 4 * 4) * u * b, 0.8 * u)
        c.fill()
      }
    }
    let bx = ((t * 5 * u + w * 0.3) % (w + 120 * u)) - 60 * u
    let by = hy + 15 * u
    c.fillStyle = mix(p.shade, p.steel, 0.3)
    c.beginPath()
    c.moveTo(bx - 22 * u, by - 4 * u)
    c.quadraticCurveTo(bx, by + 8 * u, bx + 24 * u, by - 6 * u)
    c.quadraticCurveTo(bx, by + u, bx - 22 * u, by - 4 * u)
    c.fill()
    c.beginPath()
    c.arc(bx - 3 * u, by - 1 * u, 8 * u, Double.pi, 0)
    c.fill()
    if p.night > 0.3 {
      for i in stride(from: -18.0, through: 18, by: 1) {
        glow(c, w * 0.57 + i / 20 * min(w * 0.23, 270 * u) - f.px * 4, hy - 20 * u - f.py * 2, 8 * u, i % 2 != 0 ? "#ffcf7a" : "#c9a2ff", 0.6 * p.night)
      }
    }
    for q4 in far {
      let a = q4[0]
      let b = q4[1]
      let z = q4[2]
      let i = q4[3]
      kite(c, a * w + sin(t * 0.5 + z) * 16 * u - f.px * 5, b * h + sin(t * 0.8 + z * 2) * 9 * u, 0.24 * u, sin(t + z) * 0.3, KC[i % 7], t, p.night * 0.45 + 0.1)
    }
    blit(f, L2)
    if p.night != 0 {
      for q5 in wins {
        let x = q5[0]
        let y = q5[1]
        glow(c, x - f.px * 11, y - f.py * 4, 16 * u, "#ffb554", 0.28 * p.night)
      }
    }
    let n = f.items.len
    let roofs = people.filter { (q: [Double]) -> Bool in return q[0] > w * 0.02 && q[0] < w * 0.98 }
    var hands: [[Double]] = []
    let used = roofs.slice(0, max(1, min(roofs.len, n)))
    used.forEachI { (p0: [Double], i: Double) -> Void in
      let x = p0[0]
      let y = p0[1]
      let z = p0[2]
      let X = x - f.px * 11
      let Y = y - f.py * 4
      let S = 0.92 * u
      let tug = sin(t * 2.2 + i * 2) * 1.6
      let sk = mix("#7a4a34", "#1a1a3c", p.night * 0.55)
      let sh = mix(["#e0476b", "#2b9fb0", "#f2b03c", "#7a5cd0", "#4caf6d"][z % 5], "#20265a", p.night * 0.55)
      c.strokeStyle = mix("#3a4668", "#12143a", p.night * 0.6)
      c.lineCap = "round"
      c.lineWidth = 3.6 * S
      c.beginPath()
      c.moveTo(X - 2.6 * S, Y - 10 * S)
      c.lineTo(X - 4 * S, Y)
      c.moveTo(X + 2 * S, Y - 10 * S)
      c.lineTo(X + 3.4 * S, Y)
      c.stroke()
      rr(c, X - 5 * S, Y - 26 * S, 10 * S, 17 * S, 3.6 * S)
      c.fillStyle = sh
      c.fill()
      c.strokeStyle = sk
      c.lineWidth = 2.6 * S
      c.beginPath()
      c.moveTo(X + 3 * S, Y - 23 * S)
      c.lineTo(X + (10 + tug) * S, Y - (29 - tug) * S)
      c.moveTo(X - 3 * S, Y - 23 * S)
      c.quadraticCurveTo(X + 2 * S, Y - 18 * S, X + 8 * S, Y - 21 * S)
      c.stroke()
      circle(c, X + 0.6 * S, Y - 30.5 * S, 4.4 * S)
      c.fillStyle = sk
      c.fill()
      c.beginPath()
      c.arc(X + 0.2 * S, Y - 31.4 * S, 4.7 * S, Double.pi * 0.95, Double.pi * 1.95)
      c.fillStyle = mix("#241a22", "#0c0e28", p.night * 0.5)
      c.fill()
      hands.push([X + (10 + tug) * S, Y - (29 - tug) * S])
    }
    f.items.forEachI { (i: Item, j: Double) -> Void in
      let q = lerp(0.06, 0.95, n > 1 ? j / (n - 1) : 0.6)
      let up = clamp(i.k)
      let e = outBack(up, 1.1)
      let hs: [Double] = hands.len != 0 ? hands.fold { (a: [Double], b: [Double]) -> [Double] in return abs(b[0] - q * w) < abs(a[0] - q * w) ? b : a } : [q * w, h * 0.8]
      let fy = h * (0.45 - (q > 0.33 ? 0.24 : 0.02) * (0.5 + 0.5 * sin(j * 2.6 + 1)))
      let dr = f.fin * 26 * u
      let tx = q * w + sin(t * 0.6 + j * 1.7) * (15 * u + dr) - f.px * 16
      let ty = fy + sin(t * 0.95 + j * 2.1) * (9 * u + dr * 0.4) - f.py * 8
      let roof: [Double] = roofs.len != 0 ? roofs.fold { (a: [Double], b: [Double]) -> [Double] in return abs(b[0] - q * w) < abs(a[0] - q * w) ? b : a } : [q * w, h * 0.8]
      let rx = q * w - f.px * 12
      let ry = roof[1] - 9 * u
      let x = lerp(rx, tx, e)
      let y = lerp(ry, ty, e)
      let a = lerp(j % 2 != 0 ? 0.5 : -0.5, sin(t * 0.95 + j * 2.1 + 0.8) * 0.26 + 0.1, up)
      if up > 0.03 {
        c.strokeStyle = rgba(p.night > 0.5 ? "#dfe6ff" : p.night != 0 ? "#ffe6d0" : "#5a4a5a", 0.42 * up)
        c.lineWidth = 0.8 * u
        c.beginPath()
        c.moveTo(hs[0], hs[1])
        c.quadraticCurveTo(lerp(hs[0], x, 0.6), lerp(hs[1], y, 0.3) + 16 * u, x, y)
        c.stroke()
      }
      if p.night > 0.4 && up > 0.2 { glow(c, x, y, 40 * u, KC[j % 7][0], 0.24 * up * p.night) }
      kite(c, x, y, u * lerp(0.62, 1, up) * (1 + i.hover * 0.12 + i.pop * 0.15), a, KC[j % 7], t + j, p.night * 0.2 + (1 - up) * 0.1)
      i.x = x
      i.y = y
      i.r = 23 * u
      if i.pop != 0 { glow(c, x, y, 66 * u * (1.35 - i.pop), KC[j % 7][1], i.pop * 0.6) }
    }
  })
})
// ── Small things kept together ──
private final class Kite {
  var draw: (Frame) -> Void
  init(draw: @escaping (Frame) -> Void) {
    self.draw = draw
  }
}
