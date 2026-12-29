@testable import Core
import Foundation
private final class P {
  var sky: [String]
  var far: [String]
  var ground: [String]
  var bark: String
  var leaf: [String]
  var clay: [String]
  var thatch: String
  var cloud: (String, String, Double)
  var night: Double
  init(sky: [String], far: [String], ground: [String], bark: String, leaf: [String], clay: [String], thatch: String, cloud: (String, String, Double), night: Double) {
    self.sky = sky
    self.far = far
    self.ground = ground
    self.bark = bark
    self.leaf = leaf
    self.clay = clay
    self.thatch = thatch
    self.cloud = cloud
    self.night = night
  }
}
private let PAL: [String: P] = [
  "morning": P(sky: ["#9cc4ee", "#dcd3ee", "#ffdfe0", "#ffe9c8"], far: ["#b9cfae", "#97bd8c"], ground: ["#f3d29a", "#d79f6c"], bark: "#6f4e40", leaf: ["#4e9a5e", "#7fc06a"], clay: ["#d07a4c", "#9f5034"], thatch: "#c79452", cloud: ("#ffffff", "#ffdfe6", 0.95), night: 0),
  "noon": P(sky: ["#5ab0ea", "#aadaf4", "#e6f1f4", "#fff4d6"], far: ["#a4d494", "#7cbd7c"], ground: ["#f8dca2", "#e2ac72"], bark: "#76523f", leaf: ["#48a457", "#8bce60"], clay: ["#dc8450", "#aa5836"], thatch: "#d6a35c", cloud: ("#ffffff", "#f0ecfa", 1.0), night: 0),
  "evening": P(sky: ["#54489a", "#b3659f", "#fb8b7e", "#ffcf8e"], far: ["#93708e", "#74597e"], ground: ["#b57a70", "#7e4c62"], bark: "#3c2840", leaf: ["#3f6a5c", "#5e8a62"], clay: ["#a55a4c", "#6e3648"], thatch: "#92624e", cloud: ("#ffcbb0", "#b878a4", 0.85), night: 0.45),
  "night": P(sky: ["#0d1236", "#242a66", "#46498e", "#7a6ca6"], far: ["#34427a", "#283468"], ground: ["#4a4170", "#2f2a52"], bark: "#18152f", leaf: ["#1c4248", "#2c5a56"], clay: ["#6e4258", "#432846"], thatch: "#4c3f5e", cloud: ("#7a83bc", "#4a5394", 0.45), night: 1)
]
private let GULAL: [String] = ["#ff3d7f", "#ffc21a", "#19b8a6", "#8b4dff", "#ff7a1a", "#3f8cff", "#6fcf3a"]
let holi: Scene = Scene(id: "holi", name: "Holi", place: "Gulal in a village courtyard", noun: ["colour", "colours"], verb: "in the air", finale: "All the colours are out. Happy Holi!", hue: 340, accent: 350, ink: [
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
  let st = stars(r, 140, w, h * 0.5)
  let w0: (Double) -> Double = wave(8, 9 * u, w * 0.7)
  let w1: (Double) -> Double = wave(17, 6 * u, w * 0.9)
  func y0(_ x: Double) -> Double { h * 0.57 + w0(x) }
  func y1(_ x: Double) -> Double { h * 0.69 + w1(x) }
  let puffs = Puffs()
  var acc: [Double] = []
  let L0 = k.layer(0, { (c: C) -> Void in sky(c, w, h, p.sky, 0.72) })
  func nt(_ x: String, _ a: Double = 0.5) -> String { mix(x, "#241f52", p.night * a) }
  let L1 = k.layer(5, { (c: C) -> Void in
    hill(c, w, h, y0, lg(c, 0, h * 0.52, 0, h * 0.76, p.far[0], p.far[1]))
    let q: () -> Double = rng(12)
    for i in stride(from: 0.0, to: 42, by: 1) {
      let x = q() * w * 1.05 - 20
      let s = (15 + q() * 22) * u
      if i % 5 != 0 { tree(c, q, x, y0(x) + 4 * u, s, mix(p.far[1], p.bark, 0.4), [mix(p.far[1], p.leaf[0], 0.45), p.far[1]]) } else { palm(c, x, y0(x) + 3 * u, s * 2.2, 3, 0, mix(p.far[1], p.bark, 0.4), p.far[1], mix(p.far[1], p.leaf[0], 0.4), false) }
    }
  })
  var lit: [[Double]] = []
  let L2 = k.layer(11, { (c: C) -> Void in
    hill(c, w, h, y1, lg(c, 0, h * 0.66, 0, h, p.ground[0], p.ground[1]))
    let q: () -> Double = rng(2)
    let H: [[String]] = [["#ff8fb0", "#e8628f"], ["#ffd36b", "#eaa93c"], ["#7fd6cb", "#4baea6"], ["#c6a4f4", "#9a74dc"], ["#ffab7a", "#ec8050"]]
    [[0.055, 92.0, 0.0], [0.185, 78.0, 1.0], [0.68, 84.0, 3.0], [0.8, 100.0, 2.0], [0.93, 82.0, 4.0]].forEach { (p0: [Double]) -> Void in
      let a = p0[0]
      let S = p0[1]
      let i = p0[2]
      let x = a * w
      let y = y1(x) + 12 * u
      let s = S * u
      let wall = H[i].map { (z: String) -> String in return nt(z, 0.62) }
      c.fillStyle = lg(c, x - s * 0.5, 0, x + s * 0.5, 0, wall[0], wall[1])
      c.fillRect(x - s * 0.48, y - s * 0.5, s * 0.96, s * 0.52)
      c.fillStyle = nt("#ffffff", 0.7)
      c.fillRect(x - s * 0.5, y - s * 0.05, s, s * 0.07)
      c.fillStyle = p.night > 0.3 ? "#ffd27c" : nt("#7c4a3a")
      rr(c, x - s * 0.1, y - s * 0.38, s * 0.2, s * 0.34, 2)
      c.fill()
      lit.push([x, y - s * 0.2])
      c.strokeStyle = nt("#ffffff", 0.5)
      c.lineWidth = 1.3 * u
      for d in [-0.3, 0.3] {
        for j in stride(from: 0.0, to: 8, by: 1) {
          c.save()
          c.translate(x + d * s, y - s * 0.24)
          c.rotate(j / 8 * TAU)
          c.beginPath()
          c.moveTo(1.5 * u, 0)
          c.quadraticCurveTo(4.5 * u, -2.6 * u, 8 * u, 0)
          c.quadraticCurveTo(4.5 * u, 2.6 * u, 1.5 * u, 0)
          c.stroke()
          c.restore()
        }
      }
      c.beginPath()
      c.moveTo(x - s * 0.64, y - s * 0.42)
      c.quadraticCurveTo(x - s * 0.34, y - s * 0.72, x - s * 0.24, y - s * 0.84)
      c.quadraticCurveTo(x, y - s * 0.93, x + s * 0.24, y - s * 0.84)
      c.quadraticCurveTo(x + s * 0.34, y - s * 0.72, x + s * 0.64, y - s * 0.42)
      c.quadraticCurveTo(x, y - s * 0.52, x - s * 0.64, y - s * 0.42)
      c.fillStyle = lg(c, 0, y - s * 0.9, 0, y - s * 0.4, mix(p.thatch, "#fff3cc", 0.25), p.thatch)
      c.fill()
      c.save()
      c.clip()
      c.strokeStyle = rgba(mix(p.thatch, "#2f1a0c", 0.5), 0.34)
      c.lineWidth = 0.9 * u
      for j in stride(from: -14.0, through: 14, by: 1) {
        c.beginPath()
        c.moveTo(x + j * s * 0.02, y - s * 0.92)
        c.lineTo(x + j * s * 0.046, y - s * 0.4)
        c.stroke()
      }
      c.restore()
    }
    tree(c, q, w * 0.42, y1(w * 0.42) + 10 * u, 124 * u, p.bark, [nt("#b8432c", 0.4), nt("#f0602c", 0.4), nt("#ff8a3c", 0.36)], nt("#ffc46b", 0.3))
    palm(c, w * 0.74, y1(w * 0.74) + 8 * u, 128 * u, -14 * u, 0, p.bark, p.leaf[0], p.leaf[1])
    // powder already on the ground
    for i in stride(from: 0.0, to: 60, by: 1) {
      let x = q() * w
      let y = lerp(h * 0.77, h * 0.99, q())
      let R = (10 + q() * 34) * u
      c.save()
      c.translate(x, y)
      c.scale(1, 0.28)
      glow(c, 0, 0, R, GULAL[i % 7], 0.32)
      c.restore()
    }
    c.strokeStyle = rgba(nt("#ffffff", 0.35), 0.75)
    c.lineWidth = 1.5 * u
    let ax = w * 0.555
    let ay = h * 0.79
    c.save()
    c.translate(ax, ay)
    c.scale(1, 0.3)
    for i in stride(from: 0.0, to: 12, by: 1) {
      c.rotate(TAU / 12)
      c.beginPath()
      c.moveTo(10 * u, 0)
      c.quadraticCurveTo(30 * u, -14 * u, 52 * u, 0)
      c.quadraticCurveTo(30 * u, 14 * u, 10 * u, 0)
      c.stroke()
      circle(c, 62 * u, 0, 3 * u)
      c.stroke()
    }
    c.beginPath()
    c.arc(0, 0, 72 * u, 0, TAU)
    c.stroke()
    c.restore()
  })
  let L3 = k.layer(20, { (c: C) -> Void in grass(c, rng(9), w, { (_: Double) -> Double in return h + 2 }, rnd(w / 14), mix(p.leaf[0], p.ground[1], 0.3), 15 * u, 0.8) })
  let cl = [0.0, 1.0, 2.0, 3.0].map { (i: Double) -> Drift in
    return (Drift(img: cloud(170 + i, 220, p.cloud.0, p.cloud.1), w: (160 + i * 34) * u, x: w * (0.1 + i * 0.29), y: h * (0.05 + (i % 2) * 0.14), v: 2.6 + i, a: p.cloud.2))
  }
  func bunt(_ c: C, _ t: Double, _ px: Double) {
    for s in stride(from: 0.0, to: 3, by: 1) {
      let x0 = w * (s / 3) - px
      let x1 = w * ((s + 1) / 3) - px
      let y = h * 0.43
      c.strokeStyle = rgba(p.bark, 0.6)
      c.lineWidth = u
      c.beginPath()
      for i in stride(from: 0.0, through: 16, by: 1) {
        let q = i / 16
        c.lineTo(lerp(x0, x1, q), y + 4 * q * (1 - q) * 24 * u)
      }
      c.stroke()
      for i in stride(from: 0.0, to: 13, by: 1) {
        let q = (i + 0.5) / 13
        let x = lerp(x0, x1, q)
        let Y = y + 4 * q * (1 - q) * 24 * u
        c.fillStyle = nt(GULAL[(i + s) % 7], 0.3)
        c.beginPath()
        c.moveTo(x - 6 * u, Y)
        c.lineTo(x + 6 * u, Y)
        c.lineTo(x + sin(t * 2 + i) * 2.4 * u, Y + 13 * u)
        c.fill()
      }
    }
  }
  return Runtime(draw: { (f: Frame) -> Void in
    let c = f.c
    let t = f.t
    let dt = f.dt
    blit(f, L0)
    if p.night > 0.3 { drawStars(c, st, t, p.night) }
    if tod == "night" { moon(c, w * 0.6, h * 0.17, 21 * u, k.phase) } else if tod == "evening" { sun(c, w * 0.58, h * 0.47, 25 * u, "#fff3cc", "#ffb45e", "#ff9266", t, 0.4) } else { sun(c, w * 0.6, h * (tod == "noon" ? 0.17 : 0.28), 19 * u, "#fffbe6", "#ffda72", "#ffe3a4", t, 0.5) }
    drawDrift(c, cl, t, w, -f.px * 2)
    blit(f, L1)
    blit(f, L2)
    if p.night != 0 {
      for q1 in lit {
        let x = q1[0]
        let y = q1[1]
        glow(c, x - f.px * 11, y - f.py * 4, 46 * u, "#ffb554", 0.42 * p.night)
      }
    }
    bunt(c, t, f.px * 13)
    let xs = spread(f.items.len, w * 0.05, w * 0.95, 16)
    let ys = f.items.mapI { (_: Item, j: Double) -> Double in return h * (0.885 + 0.045 * sin(j * 2.4)) }
    f.items.forEachI { (i: Item, j: Double) -> Void in
      if acc.len <= j { acc.push(chance()) }
      let g = clamp(i.k)
      let x = xs[j] - f.px * 17
      let y = ys[j] - f.py * 7
      if g > 0.3 && dt != 0 {
        acc[j] += dt * (2.4 + f.fin * 2.6)
        while acc[j] > 1 {
          acc[j] -= 1
          let s = chance()
          puffs.add(Puff(x: x + (s - 0.5) * 12 * u, y: y - 17 * u, vx: (chance() - 0.32) * 24 * u, vy: -(30 + chance() * 30) * u * (1 + f.fin * 0.5), r: (7 + chance() * 6) * u, a: 0.44, life: 2.7 + chance() * 1.4, col: GULAL[j % 7]))
        }
      }
      if i.pop > 0.97 && dt != 0 {
        for q in stride(from: 0.0, to: 12, by: 1) {
          let a = -Double.pi * (0.15 + 0.7 * chance())
          let d = (70 + chance() * 80) * u
          puffs.add(Puff(x: x, y: y - 16 * u, vx: cos(a) * d, vy: sin(a) * d, r: (9 + chance() * 8) * u, a: 0.55, life: 1.9 + chance(), col: GULAL[j % 7]))
        }
      }
    }
    puffs.step(dt)
    puffs.draw(c, 3)
    f.items.forEachI { (i: Item, j: Double) -> Void in
      let x = xs[j] - f.px * 17
      let y = ys[j] - f.py * 7
      let s = u * (1 + i.hover * 0.09)
      let g = clamp(i.k)
      let col = GULAL[j % 7]
      c.save()
      c.translate(x, y)
      c.scale(s, s)
      c.fillStyle = "rgba(60,20,40,.2)"
      ell(c, 0, 8, 22, 4)
      c.fill()
      c.beginPath()
      c.moveTo(-19, -13)
      c.bezierCurveTo(-23, 1, -13, 9, 0, 9)
      c.bezierCurveTo(13, 9, 23, 1, 19, -13)
      c.closePath()
      c.fillStyle = lg(c, -20, 0, 20, 0, mix(p.clay[0], "#ffffff", 0.12), p.clay[0], p.clay[1])
      c.fill()
      c.strokeStyle = rgba("#fff3dc", 0.75 - p.night * 0.3)
      c.lineWidth = 1.3
      c.beginPath()
      for q in stride(from: -16.0, to: 16, by: 5.4) {
        c.moveTo(q, -4)
        c.lineTo(q + 2.7, -8)
        c.lineTo(q + 5.4, -4)
      }
      c.stroke()
      ell(c, 0, -13, 20, 4.6)
      c.fillStyle = mix(p.clay[0], "#ffffff", 0.16)
      c.fill()
      ell(c, 0, -13, 17, 3.4)
      c.fillStyle = p.clay[1]
      c.fill()
      let H = lerp(3, 16, g)
      c.beginPath()
      c.moveTo(-16.5, -13)
      c.bezierCurveTo(-11, -13 - H * 0.5, -6, -13 - H * 1.16, 0, -13 - H * 1.16)
      c.bezierCurveTo(6, -13 - H * 1.16, 11, -13 - H * 0.5, 16.5, -13)
      c.quadraticCurveTo(0, -8.8, -16.5, -13)
      c.fillStyle = lg(c, 0, -13 - H * 1.2, 0, -10, mix(mix(col, "#ffffff", 0.32), p.clay[1], (1 - g) * 0.45), mix(mix(col, "#7a1040", 0.08), p.clay[1], (1 - g) * 0.45))
      c.fill()
      c.restore()
      if p.night > 0.4 && g != 0 { glow(c, x, y - 18 * u, 34 * u, col, 0.3 * g) }
      i.x = x
      i.y = y - 8 * u
      i.r = 23 * u
      if i.pop != 0 { glow(c, x, y - 18 * u, 60 * u * (1.35 - i.pop), col, i.pop * 0.55) }
    }
    blit(f, L3)
  }, click: { (x: Double, y: Double) -> Void in
    let col = GULAL[floor(chance() * 7)]
    for i in stride(from: 0.0, to: 16, by: 1) {
      let a = chance() * TAU
      let d = chance() * 60 * u
      puffs.add(Puff(x: x, y: y, vx: cos(a) * d, vy: sin(a) * d - 10 * u, r: (8 + chance() * 10) * u, a: 0.5, life: 1.8 + chance(), col: col))
    }
  })
})
// ── Small things kept together ──
private final class Holi {
  var click: (Double, Double) -> Void
  var draw: (Frame) -> Void
  init(click: @escaping (Double, Double) -> Void, draw: @escaping (Frame) -> Void) {
    self.click = click
    self.draw = draw
  }
}
