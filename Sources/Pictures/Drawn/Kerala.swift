@testable import Core
import Foundation
private final class P {
  var sky: [String]
  var water: [String]
  var far: [String]
  var palmFar: String
  var trunk: String
  var leaf: String
  var leaf2: String
  var shore: [String]
  var glint: String
  var cloud: (String, String, Double)
  var hull: String
  var thatch: [String]
  var night: Double
  var egret: String
  var shade: String
  init(sky: [String], water: [String], far: [String], palmFar: String, trunk: String, leaf: String, leaf2: String, shore: [String], glint: String, cloud: (String, String, Double), hull: String, thatch: [String], night: Double, egret: String, shade: String) {
    self.sky = sky
    self.water = water
    self.far = far
    self.palmFar = palmFar
    self.trunk = trunk
    self.leaf = leaf
    self.leaf2 = leaf2
    self.shore = shore
    self.glint = glint
    self.cloud = cloud
    self.hull = hull
    self.thatch = thatch
    self.night = night
    self.egret = egret
    self.shade = shade
  }
}
private let PAL: [String: P] = [
  "morning": P(sky: ["#8ec5e8", "#cfe3ea", "#ffe3c4", "#ffd3a8"], water: ["#ffdcb8", "#b8d8d6", "#6fb0ae"], far: ["#9cc3b4", "#7fb09a"], palmFar: "#5f9a83", trunk: "#8a6a50", leaf: "#3f8f63", leaf2: "#5fae6d", shore: ["#6db56c", "#35805a"], glint: "#fff8e6", cloud: ("#ffffff", "#ffe0cf", 0.95), hull: "#6b4330", thatch: ["#d9a767", "#b07a45"], night: 0, egret: "#ffffff", shade: "#c5d2de"),
  "noon": P(sky: ["#3f9fe0", "#7cc4f0", "#c9ebf4", "#e8f7ee"], water: ["#b9e6e6", "#58b8bd", "#268f9c"], far: ["#8fd0ac", "#5fb489"], palmFar: "#3f9a70", trunk: "#91704f", leaf: "#2f9450", leaf2: "#63b84f", shore: ["#6cc258", "#2d8a4a"], glint: "#ffffff", cloud: ("#ffffff", "#dcf0fa", 1.0), hull: "#6f4129", thatch: ["#e0b06c", "#b98249"], night: 0, egret: "#ffffff", shade: "#bfd3dc"),
  "evening": P(sky: ["#3d3f86", "#a35d95", "#f5806a", "#ffc271"], water: ["#ffb774", "#c86d7c", "#4c3f78"], far: ["#7a5a86", "#574a78"], palmFar: "#46396a", trunk: "#3a2a48", leaf: "#28304f", leaf2: "#3b3f60", shore: ["#3a4a5e", "#1f2b44"], glint: "#ffe3ad", cloud: ("#ffc7a0", "#a8609a", 0.9), hull: "#33203a", thatch: ["#8e5a52", "#5f3c4c"], night: 0.4, egret: "#fff0e4", shade: "#d3a7ac"),
  "night": P(sky: ["#081230", "#132653", "#24467c", "#3f6a96"], water: ["#3a6690", "#1c3b68", "#0b1c40"], far: ["#1f3f62", "#17304f"], palmFar: "#122a48", trunk: "#101f38", leaf: "#123240", leaf2: "#1d4a50", shore: ["#17393f", "#0a1f2c"], glint: "#cfe3ff", cloud: ("#5f7db4", "#34507f", 0.5), hull: "#1c1626", thatch: ["#5a4436", "#3a2c30"], night: 1, egret: "#e4ecfa", shade: "#90a4c8")
]
/// A great egret. fly 1 = flapping, 0 = standing.
private func egret(_ c: C, _ x: Double, _ y: Double, _ s: Double, _ fly: Double, _ t: Double, _ face: Double, _ p: P) {
  c.save()
  c.translate(x, y)
  c.scale(face * s, s)
  c.lineCap = "round"
  c.lineJoin = "round"
  let w = p.egret
  if fly > 0.5 {
    let a = sin(t * 8.5)
    c.strokeStyle = "#4a4238"
    c.lineWidth = 1.3
    c.beginPath()
    c.moveTo(-9, 2)
    c.lineTo(-24, 5)
    c.moveTo(-9, 3)
    c.lineTo(-23, 7)
    c.stroke()
    c.fillStyle = p.shade
    c.beginPath()
    c.moveTo(-6, 0)
    c.quadraticCurveTo(-2, -19 * a - 4, -14, -29 * a - 2)
    c.quadraticCurveTo(7, -20 * a, 8, 0)
    c.fill()
    c.fillStyle = w
    ell(c, 0, 1, 13, 5, -0.06)
    c.fill()
    c.strokeStyle = w
    c.lineWidth = 3.4
    c.beginPath()
    c.moveTo(10, -1)
    c.bezierCurveTo(18, 4, 16, -8, 21, -6)
    c.stroke()
    circle(c, 21.5, -6, 2.7)
    c.fill()
    c.fillStyle = "#f0a92e"
    c.beginPath()
    c.moveTo(23.5, -7.2)
    c.lineTo(33, -4.8)
    c.lineTo(23.5, -5)
    c.fill()
    c.fillStyle = w
    c.beginPath()
    c.moveTo(-7, 1)
    c.quadraticCurveTo(-4, -22 * a - 4, -10, -36 * a - 2)
    c.quadraticCurveTo(13, -24 * a, 8, 1)
    c.fill()
  } else {
    let b = sin(t * 0.7 + x) * 0.6
    c.strokeStyle = "#3f3a36"
    c.lineWidth = 1.5
    c.beginPath()
    c.moveTo(-1, 0)
    c.lineTo(-1.5, -17)
    c.moveTo(3.4, 0)
    c.lineTo(2.6, -17)
    c.stroke()
    c.fillStyle = w
    c.beginPath()
    c.moveTo(9, -27)
    c.bezierCurveTo(6, -14, -8, -13, -18, -15)
    c.bezierCurveTo(-12, -23, -2, -33, 9, -27)
    c.fill()
    c.fillStyle = p.shade
    c.beginPath()
    c.moveTo(4, -24)
    c.bezierCurveTo(0, -16, -9, -15, -18, -15)
    c.bezierCurveTo(-10, -20, -3, -25, 4, -24)
    c.fill()
    c.strokeStyle = w
    c.lineWidth = 3.4
    c.beginPath()
    c.moveTo(7, -26)
    c.bezierCurveTo(17, -31 + b, 3, -39 + b, 10, -47 + b)
    c.stroke()
    circle(c, 10.6, -47.4 + b, 2.9)
    c.fill()
    c.fillStyle = "#f0a92e"
    c.beginPath()
    c.moveTo(12.6, -48.8 + b)
    c.lineTo(22.5, -45.4 + b)
    c.lineTo(12.6, -46 + b)
    c.fill()
    c.fillStyle = "#26262e"
    circle(c, 11.6, -48.1 + b, 0.65)
    c.fill()
  }
  c.restore()
}
let kerala: Scene = Scene(id: "kerala", name: "Kerala backwaters", place: "A kettuvallam drifting near Alappuzha", noun: ["egret", "egrets"], verb: "home", finale: "Every egret has come home.", hue: 185, accent: 188, ink: [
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
  let hz = h * 0.56
  let st = stars(r, 170, w, h * 0.5)
  let ff = made(14) { _ in r() }
  let f1: (Double) -> Double = wave(3, 5 * u, w * 0.5)
  let f2: (Double) -> Double = wave(9, 8 * u, w * 0.8)
  let glints = made(90) { (_: Double) -> [Double] in return [r() * w, sqrt(r()), r() * TAU, 0.5 + r()] }
  let sunX = w * 0.6
  let L0 = k.layer(0, { (c: C) -> Void in sky(c, w, h, p.sky, 0.6) })
  let L1 = k.layer(4, { (c: C) -> Void in
    c.beginPath()
    c.rect(-60, -60, w + 120, hz + 62)
    c.clip()
    hill(c, w, h, { (x: Double) -> Double in return hz - 12 * u + f1(x) }, lg(c, 0, hz - 20 * u, 0, hz, p.far[0], p.far[1]))
    let q: () -> Double = rng(6)
    for i in stride(from: 0.0, to: 62, by: 1) {
      let x = q() * w * 1.08 - w * 0.04
      palm(c, x, hz + 2 * u, (24 + q() * 30) * u, (q() - 0.5) * 12 * u, 0, mix(p.palmFar, p.far[0], 0.2), mix(p.palmFar, p.far[0], q() * 0.45), p.palmFar, false)
    }
  })
  let W = k.layer(2, { (c: C) -> Void in
    c.fillStyle = lg(c, 0, hz, 0, h, stop(nil, p.water[0]), stop(0.38, p.water[1]), stop(nil, p.water[2]))
    c.fillRect(-60, hz, w + 120, h)
    c.save()
    c.beginPath()
    c.rect(-60, hz, w + 120, 60 * u)
    c.clip()
    c.globalAlpha = 0.3
    c.fillStyle = lg(c, 0, hz, 0, hz + 44 * u, p.palmFar, rgba(p.palmFar, 0))
    c.fillRect(-60, hz, w + 120, 44 * u)
    c.restore()
  })
  let L3 = k.layer(16, { (c: C) -> Void in
    hill(c, w, h, { (x: Double) -> Double in return h * 0.93 + f2(x) - 24 * u * exp(-((x / w - 0) ** 2) * 26) - 34 * u * exp(-((x / w - 1) ** 2) * 22) }, lg(c, 0, h * 0.8, 0, h, p.shore[0], p.shore[1]))
    grass(c, rng(3), w, { (x: Double) -> Double in return h * 0.935 + f2(x) - 24 * u * exp(-((x / w) ** 2) * 26) - 34 * u * exp(-((x / w - 1) ** 2) * 22) }, rnd(w / 8), mix(p.shore[0], "#e8ffb0", p.night > 0.3 ? 0.1 : 0.3), 11 * u, 0.7)
  })
  let net = k.layer(8, { (c: C) -> Void in
    let x = w * 0.13
    let y = hz + 16 * u
    let col = mix(p.trunk, p.hull, 0.4)
    c.strokeStyle = col
    c.lineCap = "round"
    c.lineWidth = 2.6 * u
    let P2: [Double] = [x + 60 * u, y - 72 * u]
    c.beginPath()
    c.moveTo(x, y)
    c.lineTo(P2[0], P2[1])
    c.moveTo(x + 22 * u, y)
    c.lineTo(P2[0], P2[1])
    c.moveTo(x + 10 * u, y)
    c.lineTo(x - 34 * u, y - 62 * u)
    c.lineTo(P2[0], P2[1])
    c.stroke()
    c.lineWidth = 1.5 * u
    let co: [[Double]] = [[38.0, -14.0], [104.0, -20.0], [90.0, -2.0], [30.0, 3.0]]
    for q1 in co {
      let a = q1[0]
      let b = q1[1]
      c.beginPath()
      c.moveTo(P2[0], P2[1])
      c.quadraticCurveTo(P2[0] + (a - 60) * 0.7 * u, y + (b - 52) * u, x + a * u, y + b * u)
      c.stroke()
    }
    c.beginPath()
    c.moveTo(x + 38 * u, y - 14 * u)
    c.quadraticCurveTo(x + 68 * u, y + 16 * u, x + 104 * u, y - 20 * u)
    c.quadraticCurveTo(x + 92 * u, y - 4 * u, x + 90 * u, y - 2 * u)
    c.quadraticCurveTo(x + 60 * u, y + 20 * u, x + 30 * u, y + 3 * u)
    c.closePath()
    c.fillStyle = rgba(p.glint, 0.16)
    c.fill()
    c.lineWidth = 0.6 * u
    c.stroke()
    c.fillStyle = col
    c.fillRect(x - 12 * u, y - 2 * u, 46 * u, 3 * u)
    for q in [-8.0, 8.0, 28.0] { c.fillRect(x + q * u, y, 2 * u, 16 * u) }
  })
  let cl = [0.0, 1.0, 2.0, 3.0].map { (i: Double) -> Drift in
    return (Drift(img: cloud(40 + i, 230, p.cloud.0, p.cloud.1), w: (170 + i * 36) * u, x: w * (0.12 + i * 0.31), y: h * (0.03 + (i % 3) * 0.08), v: 2.6 + i * 0.9, a: p.cloud.2))
  }
  func thatch(_ c: C) {
    let T = p.thatch
    c.fillStyle = p.hull
    c.beginPath()
    c.moveTo(-104, -13)
    c.quadraticCurveTo(-92, 9, -56, 10)
    c.lineTo(62, 10)
    c.quadraticCurveTo(94, 9, 108, -20)
    c.quadraticCurveTo(84, -5, 58, -5)
    c.lineTo(-60, -5)
    c.quadraticCurveTo(-88, -5, -104, -13)
    c.fill()
    c.strokeStyle = rgba("#ffe0ab", 0.4)
    c.lineWidth = 1
    c.beginPath()
    c.moveTo(-90, -1)
    c.quadraticCurveTo(0, 5, 92, -4)
    c.stroke()
    func roof(_ x: Double, _ l: Double, _ H: Double) {
      c.beginPath()
      c.moveTo(x, -4)
      c.lineTo(x, -H * 0.45)
      c.quadraticCurveTo(x + 2, -H, x + l * 0.22, -H)
      c.lineTo(x + l * 0.78, -H)
      c.quadraticCurveTo(x + l - 2, -H, x + l, -H * 0.45)
      c.lineTo(x + l, -4)
      c.closePath()
      c.fillStyle = lg(c, 0, -H, 0, -4, mix(T[0], "#ffffff", 0.16), T[0], T[1])
      c.fill()
      c.save()
      c.clip()
      c.strokeStyle = rgba(p.hull, 0.24)
      c.lineWidth = 0.9
      for i in stride(from: 0.0, to: 9, by: 1) {
        c.beginPath()
        c.moveTo(x, -H + i * 5.2 + 3)
        c.quadraticCurveTo(x + l / 2, -H + i * 5.2 - 1, x + l, -H + i * 5.2 + 3)
        c.stroke()
      }
      for i in stride(from: 1.0, to: 6, by: 1) {
        c.beginPath()
        c.moveTo(x + l * i / 6, -H)
        c.lineTo(x + l * i / 6, 0)
        c.stroke()
      }
      c.restore()
    }
    roof(-54, 52, 36)
    roof(-6, 58, 42)
    c.fillStyle = p.night > 0.3 ? "#ffd689" : mix(p.hull, "#8fc0c8", 0.35)
    for x in [-42.0, -24.0, 8.0, 28.0] {
      c.beginPath()
      c.roundRect(x, -23, 11, 12, [5.5, 5.5, 1.0, 1.0])
      c.fill()
    }
    c.strokeStyle = p.hull
    c.lineWidth = 1.7
    c.beginPath()
    for x in [58.0, 70.0, 82.0] {
      c.moveTo(x, -5)
      c.lineTo(x, -23)
    }
    c.moveTo(53, -24)
    c.lineTo(86, -24)
    c.stroke()
    c.fillStyle = T[1]
    c.beginPath()
    c.moveTo(50, -24)
    c.quadraticCurveTo(70, -33, 90, -23)
    c.closePath()
    c.fill()
  }
  return Runtime(draw: { (f: Frame) -> Void in
    let c = f.c
    let t = f.t
    blit(f, L0)
    if p.night > 0.3 { drawStars(c, st, t, p.night) }
    let moonY = h * 0.17
    if tod == "night" { moon(c, sunX, moonY, 17 * u, k.phase) } else if tod == "evening" { sun(c, sunX, hz - 24 * u, 25 * u, "#fff3cf", "#ffb35c", "#ff8a5a", t, 0.4) } else { sun(c, sunX, h * (tod == "noon" ? 0.17 : 0.32), 20 * u, "#fffbe6", "#ffdb75", "#ffe3a0", t, 0.5) }
    drawDrift(c, cl, t, w, -f.px * 2)
    if p.night < 0.7 { birds(c, w * 0.42 + sin(t * 0.04) * 120, h * 0.24, t, rgba(p.night != 0 ? "#3a2550" : "#3b5a6b", 0.6), 6, 0.9 * u) }
    blit(f, W)
    blit(f, L1)
    // Light on the water: a broken path below the sun, then scattered glints
    for i in stride(from: 0.0, to: 26, by: 1) {
      let q = i / 26
      let y = hz + (h - hz) * q ** 1.3 + 2 * u
      let wd = (10 + 62 * q) * u * (0.55 + 0.45 * sin(t * 1.4 + i * 2.1))
      let x = sunX + sin(t * 0.8 + i * 1.7) * (4 + 15 * q) * u - f.px * 3
      c.fillStyle = rgba(tod == "night" ? "#dfeaff" : p.glint, (tod == "noon" ? 0.32 : 0.5) * (1 - q * 0.65))
      ell(c, x, y, max(1, wd), (0.9 + q * 1.4) * u)
      c.fill()
    }
    for q2 in glints {
      let x = q2[0]
      let q = q2[1]
      let a = q2[2]
      let s = q2[3]
      let y = hz + (h - hz) * q * q
      let b = sin(t * s * 1.6 + a)
      if b > 0 {
        c.fillStyle = rgba(p.glint, 0.34 * b)
        ell(c, ((x + t * 3 * s) % w), y, (5 + 13 * q) * u, 0.8 * u)
        c.fill()
      }
    }
    blit(f, net)
    let span = w + 320 * u
    let bx = ((t * 6.5 * u + w * 0.36) % span) - 150 * u - f.px * 9
    let by = hz + 34 * u + sin(t * 0.8) * 1.2 * u
    c.save()
    c.translate(bx, by)
    c.scale(1.12 * u, 1.12 * u)
    c.save()
    c.scale(1, -0.55)
    c.translate(0, -19)
    c.globalAlpha = 0.24
    thatch(c)
    c.restore()
    c.rotate(sin(t * 0.7) * 0.006)
    thatch(c)
    c.restore()
    c.fillStyle = rgba(p.glint, 0.4)
    for i in stride(from: 0.0, to: 4, by: 1) {
      ell(c, bx - (100 + i * 24) * u, by + (11 + i * 1.5) * u, (15 + i * 6) * u, 0.9 * u)
      c.fill()
    }
    if p.night > 0.3 {
      for x in [-37.0, -19.0, 14.0, 34.0] { glow(c, bx + x * 1.12 * u, by - 19 * u, 24 * u, "#ffc061", 0.42 * p.night) }
      glow(c, bx + 78 * u, by - 27 * u, 40 * u, "#ffd286", 0.6)
      glow(c, bx, by + 20 * u, 90 * u, "#ffb050", 0.16)
    }
    let n = f.items.len
    let xs = spread(n, w * 0.15, w * 0.85, 12)
    let stand = f.items.mapI { (_: Item, j: Double) -> Double in return h * (0.83 + 0.065 * sin(j * 2.3)) }
    f.items.forEachI { (i: Item, j: Double) -> Void in
      let q = clamp(i.k)
      let S = u * (0.86 + (j * 7 % 4) * 0.05) * (1 + i.hover * 0.07)
      let gx = xs[j] - f.px * 13
      let gy = stand[j]
      if q < 0.02 {
        i.x = gx
        i.y = gy - 10 * u
        i.r = 17 * u
        c.strokeStyle = rgba(p.glint, 0.5 + i.hover * 0.4)
        c.lineWidth = 1.1 * u
        for s in [0.0, 0.5] {
          let e = (t * 0.28 + j * 0.21 + s) % 1
          c.globalAlpha = 1 - e
          ell(c, gx, gy, (4 + 20 * e) * u, (1.4 + 5.4 * e) * u)
          c.stroke()
        }
        c.globalAlpha = 1
        c.strokeStyle = p.leaf
        c.lineWidth = 1.6 * u
        for d in [-3.0, 0.0, 3.0] {
          c.beginPath()
          c.moveTo(gx + d * u, gy)
          c.quadraticCurveTo(gx + d * u, gy - 10 * u, gx + d * 2 * u + sin(t + j) * u, gy - (15 + abs(d)) * u)
          c.stroke()
        }
        return
      }
      let e = 1 - (1 - q) ** 2
      let fromX = gx + (j % 2 != 0 ? 1.0 : -1.0) * w * 0.34
      let x = lerp(fromX, gx, e)
      let y = gy - sin(Double.pi * (0.5 + q / 2)) * h * 0.52 * (1 - q * 0)
      let face: Double = j % 2 != 0 ? -1.0 : 1.0
      let land = q > 0.94
      if land {
        c.save()
        c.globalAlpha = 0.22
        c.translate(0, gy * 2)
        c.scale(1, -1)
        egret(c, gx, gy, S, 0, t + j, face, p)
        c.restore()
        c.strokeStyle = rgba(p.glint, 0.5)
        c.lineWidth = u
        let o = (t * 0.33 + j * 0.3) % 1
        c.globalAlpha = 1 - o
        ell(c, gx, gy, (6 + 18 * o) * u, (1.8 + 5 * o) * u)
        c.stroke()
        c.globalAlpha = 1
      }
      if p.night > 0.6 { glow(c, x, y - 22 * S, 36 * u, "#bcd4ff", 0.2) }
      egret(c, land ? gx : x, land ? gy : y, S, land ? 0.0 : 1.0, t + j * 0.6, face, p)
      i.x = land ? gx : x
      i.y = (land ? gy : y) - 24 * S
      i.r = 22 * u
      if i.pop != 0 && land {
        for s in stride(from: 0.0, to: 6, by: 1) {
          let a = -Double.pi * (s + 0.5) / 6
          let d = (1 - i.pop) * 32 * u
          circle(c, gx + cos(a) * d, gy + sin(a) * d * 0.6 + (1 - i.pop) ** 2 * 14 * u, 1.7 * u)
          c.fillStyle = rgba(p.glint, i.pop)
          c.fill()
        }
      }
    }
    if f.fin != 0 {
      c.globalAlpha = f.fin
      for i in stride(from: 0.0, to: 9, by: 1) {
        let q = (t * 0.032 + i * 0.03) % 1.2 - 0.1
        egret(c, w * q + (i % 3) * 16, h * (0.3 + 0.03 * sin(i * 2)) + abs(i - 4) * 7 * u, 0.42 * u, 1, t + i * 0.3, 1, p)
      }
      c.globalAlpha = 1
    }
    blit(f, L3)
    let sw = sin(t * 0.7) * 0.025 + sin(t * 1.7) * 0.012
    let ox = -f.px * 19
    palm(c, w * 0.022 + ox, h * 0.97, h * 0.6, 34 * u, sw, p.trunk, p.leaf, p.leaf2)
    palm(c, w * 0.955 + ox, h * 0.98, h * 0.86, -44 * u, -sw, p.trunk, p.leaf, p.leaf2)
    palm(c, w * 0.99 + ox, h, h * 0.62, -10 * u, sw * 1.2, p.trunk, p.leaf2, p.leaf)
    if p.night > 0.5 { fireflies(c, ff, t, w, h * 0.7, h * 0.95, "#ffe48a") }
  })
})
// ── Small things kept together ──
private final class Kerala {
  var draw: (Frame) -> Void
  init(draw: @escaping (Frame) -> Void) {
    self.draw = draw
  }
}
