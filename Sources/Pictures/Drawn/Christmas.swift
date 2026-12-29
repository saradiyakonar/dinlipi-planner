@testable import Core
import Foundation
private final class P {
  var sky: [String]
  var far: String
  var walls: [String]
  var trim: String
  var road: [String]
  var walk: String
  var win: String
  var winOff: String
  var fog: String
  var tree: [String]
  var night: Double
  init(sky: [String], far: String, walls: [String], trim: String, road: [String], walk: String, win: String, winOff: String, fog: String, tree: [String], night: Double) {
    self.sky = sky
    self.far = far
    self.walls = walls
    self.trim = trim
    self.road = road
    self.walk = walk
    self.win = win
    self.winOff = winOff
    self.fog = fog
    self.tree = tree
    self.night = night
  }
}
private let PAL: [String: P] = [
  "morning": P(sky: ["#a8c3e2", "#dcd9e6", "#f8dcc8", "#fbe8d2"], far: "#c3c4d8", walls: ["#e9c7a2", "#d99a86", "#e8dcc4", "#c9b2c4", "#e3b98c"], trim: "#fff6e6", road: ["#a8a4b4", "#807d92"], walk: "#d6cabc", win: "#8fa6bd", winOff: "#7d93ad", fog: "#fff0e0", tree: ["#4f9270", "#2f6d55"], night: 0),
  "noon": P(sky: ["#6db0e6", "#aad4ef", "#e2f0f2", "#f8f2de"], far: "#b9cbe0", walls: ["#f2cf9f", "#e2a084", "#f2e6ca", "#d3bccb", "#eec38c"], trim: "#fffaf0", road: ["#a9a9b8", "#7f8096"], walk: "#dfd4c4", win: "#8db4cf", winOff: "#7ba0be", fog: "#ffffff", tree: ["#47976a", "#27704f"], night: 0),
  "evening": P(sky: ["#2b2a68", "#6f4a90", "#d9788a", "#ffb780"], far: "#6d5590", walls: ["#7d5878", "#74466c", "#8a6a84", "#62507e", "#805a70"], trim: "#c598a6", road: ["#4a3a62", "#2e2648"], walk: "#6b4f72", win: "#ffd489", winOff: "#4c3a66", fog: "#ffb9a2", tree: ["#2f6a5c", "#1c4848"], night: 0.7),
  "night": P(sky: ["#0a1030", "#18224f", "#32386f", "#5b4f85"], far: "#2a2f62", walls: ["#3a3768", "#352c5c", "#444072", "#2d3064", "#3c3462"], trim: "#6f6a9e", road: ["#262648", "#15162f"], walk: "#34315a", win: "#ffd07c", winOff: "#232450", fog: "#8a7fc0", tree: ["#1f5450", "#113639"], night: 1)
]
private let STARC: [String] = ["#ff5a5f", "#ffd35a", "#5fd3c2", "#ff9ac1", "#fff3d6", "#8fb8ff", "#ff9548"]
/// The paper star every window in Bow Barracks hangs out in December.
private func paperStar(_ c: C, _ x: Double, _ y: Double, _ s: Double, _ k: Double, _ col: String, _ a: Double, _ night: Double) {
  let g = clamp(k)
  if g > 0.02 {
    glow(c, x, y, 62 * s, col, g * (0.3 + 0.32 * night))
    glow(c, x, y, 26 * s, "#fff0c4", g * 0.55)
  }
  c.save()
  c.translate(x, y)
  c.rotate(a)
  c.scale(s, s)
  let R = 19.0
  let q = 7.8
  let on = mix(col, "#ffffff", 0.3)
  let off = mix(col, night > 0.5 ? "#2c2c58" : "#9a94ae", night > 0.5 ? 0.7 : 0.45)
  for i in stride(from: 0.0, to: 5, by: 1) {
    let A = i / 5 * TAU - Double.pi / 2
    let B = A + TAU / 10
    let D = A - TAU / 10
    for (e, f1, f2) in [(D, mix(off, on, g), mix(off, mix(col, "#fff4d0", 0.62), g)), (B, mix(mix(off, "#2a1a3a", 0.22), mix(col, "#5a1030", 0.06), g), mix(off, mix(col, "#fff0c0", 0.4), g))] {
      c.beginPath()
      c.moveTo(0, 0)
      c.lineTo(cos(A) * R, sin(A) * R)
      c.lineTo(cos(e) * q, sin(e) * q)
      c.closePath()
      let gr = c.createRadialGradient(0, 0, 1, 0, 0, R)
      gr.addColorStop(0, f2)
      gr.addColorStop(1, f1)
      c.fillStyle = gr
      c.fill()
    }
  }
  c.fillStyle = rgba("#fff8e0", 0.28 + 0.6 * g)
  for i in stride(from: 0.0, to: 5, by: 1) {
    let A = i / 5 * TAU - Double.pi / 2
    circle(c, cos(A) * 9.4, sin(A) * 9.4, 1.35)
    c.fill()
    circle(c, cos(A) * 13.4, sin(A) * 13.4, 0.85)
    c.fill()
  }
  c.strokeStyle = rgba(col, 0.9)
  c.lineWidth = 1
  for d in [-1.5, 1.5] {
    c.beginPath()
    c.moveTo(d, 7)
    c.quadraticCurveTo(d * 2 - a * 8, 18, d - a * 16, 27)
    c.stroke()
  }
  c.restore()
}
func taxi(_ c: C, _ x: Double, _ y: Double, _ s: Double, _ dir: Double, _ night: Double, _ t: Double) {
  c.save()
  c.translate(x, y)
  c.scale(s * dir, s)
  let Y = mix("#ffc928", "#a8743c", night * 0.42)
  let D = mix("#e0a016", "#7a4c38", night * 0.45)
  c.fillStyle = "rgba(10,8,30,.3)"
  ell(c, 0, 1, 46, 4)
  c.fill()
  c.translate(0, sin(t * 9) * 0.25)
  c.beginPath()
  c.moveTo(-45, -8)
  c.quadraticCurveTo(-47, -21, -36, -23)
  c.lineTo(-25, -24)
  c.quadraticCurveTo(-17, -40, -4, -40.5)
  c.quadraticCurveTo(12, -41, 18, -25)
  c.quadraticCurveTo(37, -24, 43, -17)
  c.quadraticCurveTo(46, -12, 44, -6)
  c.lineTo(-44, -6)
  c.closePath()
  c.fillStyle = lg(c, 0, -40, 0, -5, mix(Y, "#ffffff", 0.16), Y, D)
  c.fill()
  c.fillStyle = mix("#2f6fb0", "#1d2c5c", night * 0.5)
  c.fillRect(-44.6, -15.6, 88.6, 2.8)
  c.fillStyle = night > 0.4 ? "#ffdf9e" : "#bfe0ee"
  c.beginPath()
  c.moveTo(-21, -25)
  c.quadraticCurveTo(-15, -36.5, -5, -37)
  c.lineTo(-4, -25)
  c.closePath()
  c.fill()
  c.beginPath()
  c.moveTo(-1, -37)
  c.quadraticCurveTo(9, -37, 14, -25)
  c.lineTo(-1, -25)
  c.closePath()
  c.fill()
  c.strokeStyle = rgba(D, 0.9)
  c.lineWidth = 0.9
  c.beginPath()
  c.moveTo(-2.5, -25)
  c.lineTo(-2.5, -8)
  c.stroke()
  c.fillStyle = "#f4f1ec"
  rr(c, -9, -45, 14, 5, 1.6)
  c.fill()
  c.fillStyle = "#f7f3e8"
  rr(c, 39, -12, 7, 3.2, 1.4)
  c.fill()
  rr(c, -47, -12, 6, 3.2, 1.4)
  c.fill()
  for q in [-27.0, 27.0] {
    circle(c, q, -5, 7.4)
    c.fillStyle = "#23212e"
    c.fill()
    circle(c, q, -5, 3.3)
    c.fillStyle = "#d5d6de"
    c.fill()
  }
  circle(c, 42, -18.5, 2.4)
  c.fillStyle = "#fff6d0"
  c.fill()
  c.restore()
  if night > 0.3 {
    glow(c, x + 43 * s * dir, y - 18 * s, 26 * s, "#ffe9b0", 0.6 * night)
    c.save()
    c.translate(x + 88 * s * dir, y - 3 * s)
    c.scale(1, 0.22)
    glow(c, 0, 0, 62 * s, "#ffe3a0", 0.34 * night)
    c.restore()
    glow(c, x - 45 * s * dir, y - 14 * s, 11 * s, "#ff4a3a", 0.55 * night)
  }
}
let christmas: Scene = Scene(id: "christmas", name: "Park Street at Christmas", place: "Christmas lights in Kolkata", noun: ["star", "stars"], verb: "lit", finale: "Every star is lit. Park Street is glowing.", hue: 300, accent: 340, ink: [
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
  let st = stars(r, 130, w, h * 0.4)
  let gy = h * 0.835
  var wins: [[Double]] = []
  var roofs: [[Double]] = []
  let fw = Fireworks(["#ff6b7f", "#ffd166", "#6ee7d2", "#8fb4ff", "#fff1b8"])
  let tx = w * 0.572
  let chX = w * 0.45
  let L0 = k.layer(0, { (c: C) -> Void in sky(c, w, h, p.sky, 0.82) })
  let L1 = k.layer(4, { (c: C) -> Void in
    let q: () -> Double = rng(4)
    c.fillStyle = p.far
    do {
      var x = -40.0
      while x < w + 60 {
        let W = (40 + q() * 50) * u
        let H = (78 + q() * 60) * u
        c.fillStyle = p.far
        c.fillRect(x, gy - H, W + 1, H)
        if q() < 0.4 { c.fillRect(x + W * 0.3, gy - H - 10 * u, W * 0.22, 11 * u) }
        for a in stride(from: 9.0, to: W / u - 6, by: 11) {
          for b in stride(from: 10.0, to: H / u - 20, by: 15) {
            if q() < (p.night > 0.3 ? 0.4 : 0.75) {
              c.fillStyle = p.night > 0.3 ? rgba(p.win, 0.42) : rgba(p.winOff, 0.4)
              c.fillRect(x + a * u, gy - H + b * u, 4 * u, 6 * u)
            }
          }
        }
        x += W
      }
    }
    let X = chX
    let B = gy
    let T = mix(p.far, p.walls[2], 0.3)
    c.fillStyle = lg(c, X - 40 * u, 0, X + 40 * u, 0, T, mix(T, p.far, 0.6))
    c.fillRect(X - 110 * u, B - 92 * u, 220 * u, 92 * u)
    c.beginPath()
    c.moveTo(X - 116 * u, B - 92 * u)
    c.lineTo(X - 78 * u, B - 128 * u)
    c.lineTo(X + 78 * u, B - 128 * u)
    c.lineTo(X + 116 * u, B - 92 * u)
    c.fill()
    c.fillRect(X - 25 * u, B - 196 * u, 50 * u, 196 * u)
    c.fillRect(X - 28 * u, B - 158 * u, 56 * u, 4 * u)
    c.fillRect(X - 28 * u, B - 198 * u, 56 * u, 5 * u)
    for d in [-24.0, -8.0, 8.0, 24.0] {
      let big = abs(d) > 20
      c.beginPath()
      c.moveTo(X + (d - 3.6) * u, B - 197 * u)
      c.lineTo(X + d * u, B - (big ? 228.0 : 211.0) * u)
      c.lineTo(X + (d + 3.6) * u, B - 197 * u)
      c.fill()
    }
    for q2 in [[-11.0, 186.0, 8.0, 24.0], [11.0, 186.0, 8.0, 24.0], [0.0, 146.0, 13.0, 34.0]] {
      let a = q2[0]
      let b = q2[1]
      let W = q2[2]
      let H = q2[3]
      c.fillStyle = p.night > 0.3 ? rgba("#ffcf80", 0.85) : rgba(p.winOff, 0.7)
      c.beginPath()
      c.moveTo(X + (a - W / 2) * u, B - (b - H) * u)
      c.lineTo(X + (a - W / 2) * u, B - (b - H * 0.35) * u)
      c.quadraticCurveTo(X + (a - W / 2) * u, B - (b - H * 0.1) * u, X + a * u, B - b * u)
      c.quadraticCurveTo(X + (a + W / 2) * u, B - (b - H * 0.1) * u, X + (a + W / 2) * u, B - (b - H * 0.35) * u)
      c.lineTo(X + (a + W / 2) * u, B - (b - H) * u)
      c.fill()
    }
    c.fillStyle = lg(c, 0, gy - 90 * u, 0, gy, rgba(p.fog, 0), rgba(p.fog, 0.46))
    c.fillRect(-60, gy - 90 * u, w + 120, 92 * u)
  })
  var signs: [Sign] = []
  let NAMES: [String] = ["Bakery", "Boi & Cha", "Music World", "Tea Room", "Confectioner", "Jazz Club", "Sweets", "Rolls", "Flowers", "Old Records"]
  let L2 = k.layer(10, { (c: C) -> Void in
    let q: () -> Double = rng(17)
    var n = 0.0
    func block(_ x: Double, _ W: Double, _ fl: Double) {
      let H = (fl * 38 + 40) * u
      let y = gy - H
      let col = p.walls[n % 5]
      let tr = mix(p.trim, col, 0.2)
      c.fillStyle = lg(c, 0, y, 0, gy, mix(col, "#ffffff", 0.07), mix(col, "#2a1a40", 0.16))
      c.fillRect(x, y, W + 1, H)
      c.fillStyle = tr
      c.fillRect(x - 2 * u, y - 5 * u, W + 4 * u, 6 * u)
      c.fillRect(x, gy - 46 * u, W, 3 * u)
      let kind = n % 3
      if kind == 0 {
        c.beginPath()
        c.moveTo(x + W * 0.3, y - 4 * u)
        c.quadraticCurveTo(x + W * 0.5, y - 34 * u, x + W * 0.7, y - 4 * u)
        c.fill()
        c.fillStyle = col
        circle(c, x + W * 0.5, y - 11 * u, 5 * u)
        c.fill()
      } else if kind == 1 {
        for a in stride(from: 4.0, to: W / u - 3, by: 8) {
          c.beginPath()
          c.roundRect(x + a * u, y - 16 * u, 3.6 * u, 12 * u, 2 * u)
          c.fill()
        }
        c.fillRect(x, y - 18 * u, W, 3 * u)
      } else {
        c.beginPath()
        c.moveTo(x + 4 * u, y - 4 * u)
        c.quadraticCurveTo(x + 4 * u, y - 30 * u, x + 22 * u, y - 32 * u)
        c.quadraticCurveTo(x + 40 * u, y - 30 * u, x + 40 * u, y - 4 * u)
        c.fill()
        c.fillRect(x + 21 * u, y - 44 * u, 2 * u, 13 * u)
      }
      roofs.push([x, y - 2 * u, W])
      let m = max(2, floor(W / (27 * u)))
      for b in stride(from: 0.0, to: fl, by: 1) {
        for a in stride(from: 0.0, to: m, by: 1) {
          let X = x + (a + 0.5) * W / m
          let Y = y + (13 + b * 38) * u
          let on = p.night > 0.3 && q() < 0.66
          c.fillStyle = tr
          c.beginPath()
          c.roundRect(X - 8.5 * u, Y - 2.5 * u, 17 * u, 27 * u, [8.5 * u, 8.5 * u, 0.0, 0.0])
          c.fill()
          c.fillStyle = on ? p.win : p.winOff
          c.beginPath()
          c.roundRect(X - 6.2 * u, Y, 12.4 * u, 22 * u, [6.2 * u, 6.2 * u, 0.0, 0.0])
          c.fill()
          c.fillStyle = tr
          c.fillRect(X - 0.6 * u, Y, 1.2 * u, 22 * u)
          c.fillRect(X - 6 * u, Y + 9 * u, 12 * u, 1.1 * u)
          if on { wins.push([X, Y + 10 * u, q()]) }
          if b == fl - 1 && kind != 1 {
            c.strokeStyle = mix(p.winOff, "#101030", 0.4)
            c.lineWidth = u
            c.strokeRect(X - 9 * u, Y + 17 * u, 18 * u, 7 * u)
            for z in stride(from: -7.0, to: 9, by: 3.5) {
              c.beginPath()
              c.moveTo(X + z * u, Y + 17 * u)
              c.lineTo(X + z * u, Y + 24 * u)
              c.stroke()
            }
          }
        }
      }
      // Shopfront with a striped awning
      let lit = p.night > 0.3
      c.fillStyle = lit ? lg(c, 0, gy - 36 * u, 0, gy, "#ffe3a6", "#f6a85c") : mix(p.winOff, "#ffffff", 0.18)
      c.fillRect(x + 7 * u, gy - 31 * u, W - 14 * u, 31 * u)
      c.fillStyle = mix(p.walls[(n + 1) % 5], "#1c1430", 0.42)
      for a in stride(from: 0.0, through: 3, by: 1) { c.fillRect(x + 7 * u + (W - 16 * u) * a / 3, gy - 31 * u, 2 * u, 31 * u) }
      let aw = ["#d8434e", "#2f8f7a", "#e0a02c", "#4a6fc0", "#c04a86"][n % 5]
      do {
        var a = 0.0
        var s = 0.0
        while a < W - 8 * u {
          defer { a += 9 * u; s += 1 }
          c.fillStyle = mix(s % 2 != 0 ? "#fff4e2" : aw, "#2a2048", p.night * 0.36)
          let e = min(9 * u, W - 8 * u - a)
          c.beginPath()
          c.moveTo(x + 4 * u + a, gy - 36 * u)
          c.lineTo(x + 4 * u + a + e, gy - 36 * u)
          c.lineTo(x + 4 * u + a + e, gy - 25 * u)
          c.arc(x + 4 * u + a + e / 2, gy - 25 * u, e / 2, 0, Double.pi)
          c.fill()
        }
      }
      signs.push(Sign(x: x + W / 2, y: gy - 45 * u, w: W, s: NAMES[n % 10], col: aw))
      if lit { wins.push([x + W / 2, gy - 12 * u, 2.0]) }
      n += 1
    }
    var x = -14 * u
    let seq: [Double] = [118.0, 96.0, 132.0]
    for a in seq {
      block(x, a * u, n == 1 ? 3.0 : 2.0)
      x += a * u
    }
    x = w * 0.625
    var i = 0.0
    while x < w + 20 {
      let a = [104.0, 128.0, 98.0, 120.0, 110.0][after(&i, 1) % 5]
      block(x, a * u, i % 2 != 0 ? 3.0 : 2.0)
      x += a * u
    }
    let mid0 = seq.reduce(-14.0) { (a: Double, b: Double) -> Double in return a + b } * u
    let gap = w * 0.625 - mid0
    if gap > 260 * u {
      var z = mid0
      var j = 0.0
      let lim = chX - 62 * u
      while z + 60 * u < lim {
        let a = min(104 * u, lim - z)
        block(z, a, after(&j, 1) % 2 != 0 ? 2.0 : 1.0)
        z += a
      }
    }
  })
  let L3 = k.layer(14, { (c: C) -> Void in
    c.fillStyle = p.walk
    c.fillRect(-60, gy - 1, w + 120, 13 * u)
    c.fillStyle = rgba("#ffffff", 0.14)
    c.fillRect(-60, gy - 1, w + 120, 2 * u)
    c.fillStyle = lg(c, 0, gy + 11 * u, 0, h, p.road[0], p.road[1])
    c.fillRect(-60, gy + 11 * u, w + 120, h)
    c.strokeStyle = rgba("#e8e6f4", p.night != 0 ? 0.24 : 0.6)
    c.lineWidth = 1.5 * u
    for y in [gy + 21 * u, gy + 25 * u] {
      c.beginPath()
      c.moveTo(-60, y)
      c.lineTo(w + 60, y)
      c.stroke()
    }
    c.fillStyle = rgba("#fff3d0", p.night != 0 ? 0.34 : 0.75)
    for x in stride(from: -40.0, to: w + 40, by: 64 * u) { c.fillRect(x, gy + 39 * u, 32 * u, 2.4 * u) }
  })
  let mist = r() * 9
  let tram = Tram(col: mix("#e8e2cf", "#4c4474", p.night * 0.5), band: mix("#2f7f8f", "#24305f", p.night * 0.4))
  func drawTree(_ c: C, _ t: Double, _ X: Double, _ fin: Double) {
    let B = gy + 4 * u
    let H = 142 * u
    c.fillStyle = mix("#6b4632", "#1c1430", p.night * 0.5)
    c.fillRect(X - 5 * u, B - 16 * u, 10 * u, 16 * u)
    rr(c, X - 15 * u, B - 9 * u, 30 * u, 13 * u, 2)
    c.fillStyle = mix("#c8404a", "#3a1c48", p.night * 0.4)
    c.fill()
    if p.night != 0 { glow(c, X, B - H * 0.5, 110 * u, "#ffd9a0", 0.17 * p.night + fin * 0.14) }
    for i in stride(from: 0.0, to: 6, by: 1) {
      let y = B - 14 * u - i * H * 0.137
      let W = (54 - i * 8) * u
      let hh = H * 0.27
      c.beginPath()
      c.moveTo(X, y - hh)
      c.bezierCurveTo(X + W * 0.24, y - hh * 0.4, X + W * 0.62, y - hh * 0.1, X + W, y)
      for j in stride(from: 0.0, to: 6, by: 1) {
        let a = X + W - (j + 0.5) * W / 3
        let b = X + W - (j + 1) * W / 3
        c.quadraticCurveTo(a, y + 7 * u, b, y)
      }
      c.bezierCurveTo(X - W * 0.62, y - hh * 0.1, X - W * 0.24, y - hh * 0.4, X, y - hh)
      c.fillStyle = lg(c, X - W, y - hh, X + W, y, mix(p.tree[0], "#ffffff", 0.05), p.tree[0], p.tree[1])
      c.fill()
    }
    let q: () -> Double = rng(6)
    for i in stride(from: 0.0, to: 54, by: 1) {
      let e = q()
      let W = lerp(46, 4, e) * u
      let x = X + (q() * 2 - 1) * W
      let y = B - 18 * u - e * H * 0.86
      let col = STARC[i % 7]
      let b = 0.5 + 0.5 * sin(t * (1.6 + q()) + i * 2.4)
      if i % 6 == 0 {
        circle(c, x, y, 3.1 * u)
        c.fillStyle = mix(col, "#2a2050", p.night * 0.12)
        c.fill()
        circle(c, x - u, y - u, u)
        c.fillStyle = "rgba(255,255,255,.7)"
        c.fill()
      } else {
        glow(c, x, y, 6.5 * u, col, (0.28 + 0.5 * p.night) * b)
        circle(c, x, y, 1.15 * u)
        c.fillStyle = mix(col, "#ffffff", 0.5)
        c.fill()
      }
    }
    let sy = B - 14 * u - H * 0.96
    glow(c, X, sy, (44 + 26 * fin + 4 * sin(t * 2)) * u, "#ffe08a", 0.42 + fin * 0.4)
    if fin != 0 {
      c.save()
      c.translate(X, sy)
      c.rotate(t * 0.12)
      c.globalCompositeOperation = .lighter
      c.fillStyle = rgba("#ffe9a8", 0.2 * fin)
      for i in stride(from: 0.0, to: 8, by: 1) {
        c.rotate(TAU / 8)
        c.beginPath()
        c.moveTo(0, 0)
        c.lineTo(-4 * u, -92 * u)
        c.lineTo(4 * u, -92 * u)
        c.fill()
      }
      c.restore()
    }
    c.save()
    c.translate(X, sy)
    c.scale(1 + fin * 0.12, 1 + fin * 0.12)
    c.beginPath()
    for i in stride(from: 0.0, to: 10, by: 1) {
      let a = i / 10 * TAU - Double.pi / 2
      let R = (i % 2 != 0 ? 4.4 : 10.5) * u
      c.lineTo(cos(a) * R, sin(a) * R)
    }
    c.closePath()
    c.fillStyle = "#ffe38a"
    c.fill()
    c.restore()
  }
  return Runtime(draw: { (f: Frame) -> Void in
    let c = f.c
    let t = f.t
    let dt = f.dt
    blit(f, L0)
    if p.night > 0.3 { drawStars(c, st, t, p.night) }
    if tod == "night" || tod == "evening" { moon(c, w * 0.6, h * 0.14, 15 * u, k.phase) } else { sun(c, w * 0.61, h * (tod == "noon" ? 0.17 : 0.27), 18 * u, "#fffbea", "#ffdf90", "#ffe8b4", t, 0.4) }
    if f.fin != 0 {
      fw.step(dt, w, h, u, p.night != 0 ? 0.8 : 1.6)
      fw.draw(c, u)
    }
    blit(f, L1)
    if p.night != 0 { glow(c, chX - f.px * 4, gy - 120 * u, 120 * u, "#ffc27a", 0.2 * p.night) }
    blit(f, L2)
    if p.night != 0 {
      for q3 in wins {
        let x = q3[0]
        let y = q3[1]
        let q = q3[2]
        glow(c, x - f.px * 10, y - f.py * 4, (q > 1 ? 58.0 : 21.0) * u, "#ffb95e", p.night * (q > 1 ? 0.34 : 0.27))
      }
    }
    c.textAlign = "center"
    c.textBaseline = "middle"
    for s in signs {
      let X = s.x - f.px * 10
      let Y = s.y - f.py * 4
      c.font = "\(num(11.5 * u))px \"Instrument Serif\", serif"
      let W = c.measureText(s.s).width + 15 * u
      rr(c, X - W / 2, Y - 7.4 * u, W, 14.8 * u, 4 * u)
      c.fillStyle = mix(s.col, "#1c1434", 0.42 + p.night * 0.2)
      c.fill()
      c.fillStyle = "#ffeec4"
      c.fillText(s.s, X, Y + 0.6 * u)
      if p.night != 0 { glow(c, X, Y, W * 0.6, s.col, 0.18 * p.night) }
    }
    for q4 in roofs {
      let x = q4[0]
      let y = q4[1]
      let W = q4[2]
      bulbs(c, x - f.px * 10, y - f.py * 4, x + W - f.px * 10, y - f.py * 4, 9 * u, rnd(W / (8.4 * u)), ["#ffd166", "#ff6b81", "#6ee7c8", "#9ab8ff"], t, u, max(0.22, p.night), "#241c3c", 1.4)
    }
    blit(f, L3)
    drawTree(c, t, tx - f.px * 13, f.fin)
    let span = w + 420 * u
    let X = ((t * 24 * u + w * 0.3) % span) - 200 * u - f.px * 14
    let Y = gy + 19 * u - f.py * 6
    c.save()
    c.translate(X, Y)
    c.scale(1.02 * u, 1.02 * u)
    for o in [0.0, -88.0] {
      c.save()
      c.translate(o, 0)
      c.fillStyle = "rgba(10,8,30,.25)"
      ell(c, 0, 1, 44, 3)
      c.fill()
      rr(c, -41, -50, 82, 46, 6)
      c.fillStyle = tram.col
      c.fill()
      c.fillStyle = tram.band
      rr(c, -41, -23, 82, 19, 3)
      c.fill()
      rr(c, -43, -54, 86, 6, 3)
      c.fill()
      c.fillStyle = p.night > 0.3 ? "#ffe0a0" : "#b9d6e4"
      for i in stride(from: 0.0, to: 6, by: 1) {
        rr(c, -36 + i * 12.4, -44, 9.4, 17, 1.6)
        c.fill()
      }
      c.fillStyle = "#fff1cf"
      c.fillRect(-41, -25, 82, 1.6)
      c.fillStyle = "#1d1a2c"
      for q in [-24.0, 24.0] {
        circle(c, q, -2.6, 4)
        c.fill()
      }
      c.restore()
    }
    c.strokeStyle = rgba("#1d1a2c", 0.8)
    c.lineWidth = 1.2
    c.beginPath()
    c.moveTo(-6, -54)
    c.lineTo(-24, -76)
    c.stroke()
    c.restore()
    if p.night != 0 {
      glow(c, X, Y - 34 * u, 62 * u, "#ffd28a", 0.3 * p.night)
      glow(c, X - 90 * u, Y - 34 * u, 62 * u, "#ffd28a", 0.3 * p.night)
      glow(c, X + 43 * u, Y - 14 * u, 30 * u, "#fff0c0", 0.5 * p.night)
    }
    let s2 = w + 260 * u
    taxi(c, s2 - 120 * u - ((t * 40 * u + w * 0.38) % s2) - f.px * 18, gy + 41 * u - f.py * 7, 0.9 * u, -1, p.night, t)
    taxi(c, ((t * 52 * u + w * 0.55) % (s2 * 1.35)) - 130 * u - f.px * 20, gy + 54 * u - f.py * 8, 1.04 * u, 1, p.night, t + 2)
    // Stars strung over the street
    let n = f.items.len
    let seg = max(2, rnd(n / 4))
    func wire(_ q: Double) -> [Double] {
      let e = (q * seg) % 1
      return [q * w - f.px * 17, h * 0.35 + 4 * e * (1 - e) * 27 * u + sin(t * 0.7 + q * 8) * 1.3 * u - f.py * 6]
    }
    for i in stride(from: 0.0, to: seg, by: 1) {
      let x0 = i / seg * w - f.px * 17
      let x1 = (i + 1) / seg * w - f.px * 17
      bulbs(c, x0, h * 0.35 - f.py * 6, x1, h * 0.35 - f.py * 6, 27 * u, rnd((x1 - x0) / (13 * u)), ["#fff0c0", "#ffd98a"], t, u, max(0.3, p.night), p.night != 0 ? "#1c1836" : "#8a7f94", 1.5)
    }
    f.items.forEachI { (i: Item, j: Double) -> Void in
      let q = (j + 0.5) / n
      let got5 = wire(q)
      let x = got5[0]
      let y = got5[1]
      let dr = (18 + (j * 37 % 3) * 11) * u
      let a = sin(t * 1.05 + j * 1.6) * 0.08 + (i.pop != 0 ? sin(i.pop * 20) * 0.26 * i.pop : 0.0)
      let X2 = x + sin(a) * -dr
      let Y2 = y + dr
      c.strokeStyle = rgba(p.night != 0 ? "#cfc8ee" : "#6d6480", 0.55)
      c.lineWidth = 0.9 * u
      c.beginPath()
      c.moveTo(x, y)
      c.lineTo(X2, Y2)
      c.stroke()
      paperStar(c, X2, Y2 + 13 * u, 1.04 * u * (1 + i.hover * 0.1 + i.pop * 0.12), i.k * (1 + (0.05 + f.fin * 0.1) * sin(t * 2.6 + j)), STARC[j % 7], a, p.night)
      i.x = X2
      i.y = Y2 + 13 * u
      i.r = 22 * u
      if i.pop != 0 {
        glow(c, i.x, i.y, 82 * u * (1.35 - i.pop), STARC[j % 7], i.pop * 0.75)
        for z in stride(from: 0.0, to: 8, by: 1) {
          let b = z / 8 * TAU + j
          let d = (1 - i.pop) * 50 * u
          glow(c, i.x + cos(b) * d, i.y + sin(b) * d, 4.5 * u, "#fff0c4", i.pop)
        }
      }
    }
    c.fillStyle = lg(c, 0, gy - 46 * u, 0, gy + 30 * u, rgba(p.fog, 0), rgba(p.fog, 0.16), rgba(p.fog, 0))
    c.fillRect(0, gy - 46 * u, w, 76 * u)
  }, click: { (x: Double, y: Double) -> Void in if y < h * 0.5 { fw.burst(x, y, fw.cols[floor(chance() * 5)], u) } })
})
// ── Small things kept together ──
private final class Christma {
  var click: (Double, Double) -> Void
  var draw: (Frame) -> Void
  init(click: @escaping (Double, Double) -> Void, draw: @escaping (Frame) -> Void) {
    self.click = click
    self.draw = draw
  }
}
private final class Sign {
  var x: Double
  var y: Double
  var w: Double
  var s: String
  var col: String
  init(x: Double, y: Double, w: Double, s: String, col: String) {
    self.x = x
    self.y = y
    self.w = w
    self.s = s
    self.col = col
  }
}
private final class Tram {
  var col: String
  var band: String
  init(col: String, band: String) {
    self.col = col
    self.band = band
  }
}
