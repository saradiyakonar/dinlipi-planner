@testable import Core
import Foundation
private final class P {
  var sky: [String]
  var far: [String]
  var must: [String]
  var dot: String
  var red: [String]
  var green: [String]
  var palash: [String]
  var bark: String
  var hut: [String]
  var cloud: (String, String, Double)
  var night: Double
  var robe: String
  init(sky: [String], far: [String], must: [String], dot: String, red: [String], green: [String], palash: [String], bark: String, hut: [String], cloud: (String, String, Double), night: Double, robe: String) {
    self.sky = sky
    self.far = far
    self.must = must
    self.dot = dot
    self.red = red
    self.green = green
    self.palash = palash
    self.bark = bark
    self.hut = hut
    self.cloud = cloud
    self.night = night
    self.robe = robe
  }
}
private let PAL: [String: P] = [
  "morning": P(sky: ["#8cc4ea", "#d3e6ea", "#fff0cd", "#ffe2ae"], far: ["#a8c9a0", "#86b583"], must: ["#ffdf5e", "#e6b93a"], dot: "#fff3a0", red: ["#d98a5e", "#b05e40"], green: ["#7dbb62", "#3e8a4d"], palash: ["#ff7a2e", "#ee4a24", "#ffb25c"], bark: "#6b4a3a", hut: ["#e9c08f", "#c98d5c", "#b98548"], cloud: ("#ffffff", "#ffeccf", 0.95), night: 0, robe: "#f28a2c"),
  "noon": P(sky: ["#3f9de2", "#86caf2", "#d8f0f2", "#fbf6d6"], far: ["#94cc8f", "#6cb573"], must: ["#ffe24a", "#efc02c"], dot: "#fff7a8", red: ["#e2925e", "#bd6540"], green: ["#80c653", "#379047"], palash: ["#ff7426", "#f04420", "#ffb452"], bark: "#70503c", hut: ["#f3cb98", "#d59a64", "#c4904e"], cloud: ("#ffffff", "#e2f1fa", 1.0), night: 0, robe: "#f58a24"),
  "evening": P(sky: ["#4b4690", "#a7629a", "#f98a68", "#ffd083"], far: ["#8a6a86", "#665678"], must: ["#e0a24e", "#a86f4c"], dot: "#ffd98a", red: ["#a35a58", "#6f3d50"], green: ["#4f7a58", "#28504c"], palash: ["#ff6f3c", "#e0402e", "#ffa866"], bark: "#3a2638", hut: ["#b9846f", "#8a5a5c", "#7f5548"], cloud: ("#ffc6a2", "#b0709e", 0.85), night: 0.45, robe: "#e07a34"),
  "night": P(sky: ["#0b1134", "#1d2860", "#3b4488", "#6b6ba2"], far: ["#2c3b70", "#22305e"], must: ["#4f5478", "#363c64"], dot: "#a9a878", red: ["#3f3258", "#2a2446"], green: ["#1e4448", "#0f2a34"], palash: ["#e2603c", "#b63c38", "#f29a66"], bark: "#161430", hut: ["#4f4a72", "#3a375e", "#403858"], cloud: ("#6f7db4", "#424f88", 0.4), night: 1, robe: "#a8603c")
]
/// One palash cluster: curved orange claws around a dark calyx.
private func palash(_ c: C, _ x: Double, _ y: Double, _ s: Double, _ k: Double, _ a: Double, _ p: P, _ t: Double) {
  c.save()
  c.translate(x, y)
  c.rotate(a + sin(t) * 0.05)
  let g = clamp(k)
  c.fillStyle = mix(p.bark, "#3d2a20", 0.3)
  if g < 0.04 {
    for i in stride(from: -2.0, through: 2, by: 1) {
      ell(c, i * 4 * s, 6 * s - abs(i) * 1.6 * s, 2.7 * s, 4.6 * s, i * 0.2)
      c.fillStyle = mix(p.bark, "#7a5a3a", 0.35)
      c.fill()
    }
    c.restore()
    return
  }
  let o = outBack(g, 1.5)
  for i in stride(from: 0.0, to: 9, by: 1) {
    let b = (i - 4) * 0.36
    let l = (17 + (i * 7 % 4)) * s * o
    let w = 5.6 * s * o
    let q = i % 2
    c.save()
    c.rotate(b)
    c.translate(0, 2 * s)
    c.beginPath()
    c.moveTo(-w * 0.45, 0)
    c.bezierCurveTo(-w * 1.05, l * 0.42, -w * 0.5, l * 0.9, w * 0.55, l * 1.08)
    c.bezierCurveTo(w * 0.35, l * 0.72, w * 0.95, l * 0.36, w * 0.45, 0)
    c.closePath()
    c.fillStyle = lg(c, 0, 0, 0, l, stop(nil, p.palash[1]), stop(0.55, p.palash[q != 0 ? 0.0 : 1.0]), stop(nil, p.palash[2]))
    c.fill()
    c.restore()
    c.save()
    c.rotate(b)
    ell(c, 0, 1.6 * s, 2.5 * s, 3.4 * s)
    c.fillStyle = mix(p.bark, "#2c1a1c", 0.4)
    c.fill()
    c.restore()
  }
  c.restore()
}
let shantiniketan: Scene = Scene(id: "shantiniketan", name: "Shantiniketan", place: "Palash, mustard and red earth in Birbhum", noun: ["palash bloom", "palash blooms"], verb: "out", finale: "The whole branch is on fire with palash.", hue: 60, accent: 30, ink: [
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
  let st = stars(r, 160, w, h * 0.5)
  let ff = made(18) { _ in r() }
  let w0: (Double) -> Double = wave(6, 9 * u, w * 0.6)
  let w1: (Double) -> Double = wave(14, 7 * u, w * 0.8)
  let w2: (Double) -> Double = wave(22, 9 * u, w * 0.9)
  func y0(_ x: Double) -> Double { h * 0.56 + w0(x) }
  func y1(_ x: Double) -> Double { h * 0.65 + w1(x) }
  func y2(_ x: Double) -> Double { h * 0.82 + w2(x) }
  func nt(_ x: String, _ a: Double = 0.6) -> String { p.night > 0.3 ? mix(x, tod == "night" ? "#1b2352" : "#5a3358", a * (tod == "night" ? 1.0 : 0.5)) : x }
  let L0 = k.layer(0, { (c: C) -> Void in sky(c, w, h, p.sky, 0.66) })
  let hx = w * 0.7
  let L1 = k.layer(5, { (c: C) -> Void in
    hill(c, w, h, y0, lg(c, 0, h * 0.52, 0, h * 0.75, p.far[0], p.far[1]))
    let q: () -> Double = rng(9)
    for i in stride(from: 0.0, to: 46, by: 1) {
      let x = q() * w * 1.06 - 30
      let s = (15 + q() * 20) * u
      if i % 6 == 0 {
        palm(c, x, y0(x) + 3 * u, s * 2.1, (q() - 0.5) * 6, 0, mix(p.far[1], p.bark, 0.3), p.far[1], mix(p.far[1], p.green[1], 0.4), false)
      } else {
        tree(c, q, x, y0(x) + 4 * u, s, mix(p.far[1], p.bark, 0.4), i % 5 == 1 ? [mix(p.palash[1], p.far[0], 0.4), mix(p.palash[0], p.far[0], 0.35)] : [mix(p.far[1], p.green[1], 0.4), p.far[1]])
      }
    }
  })
  let L2 = k.layer(10, { (c: C) -> Void in
    hill(c, w, h, y1, lg(c, 0, h * 0.62, 0, h * 0.86, p.must[0], p.must[1]))
    let q: () -> Double = rng(19)
    for i in stride(from: 0.0, to: 1500, by: 1) {
      let e = q() ** 0.7
      let x = q() * (w + 60) - 30
      let y = y1(x) + e * h * 0.2
      c.globalAlpha = 0.5 + q() * 0.5
      c.fillStyle = q() < 0.72 ? p.dot : q() < 0.6 ? p.green[0] : p.must[1]
      circle(c, x, y, (0.7 + e * 1.6) * u)
      c.fill()
    }
    c.globalAlpha = 1
    // The red khoai path
    c.beginPath()
    c.moveTo(w * 0.6, y1(w * 0.6) + 1)
    c.bezierCurveTo(w * 0.56, h * 0.73, w * 0.66, h * 0.76, w * 0.52, h * 0.86)
    c.lineTo(w * 0.3, h * 1.1)
    c.lineTo(w * 0.66, h * 1.1)
    c.bezierCurveTo(w * 0.68, h * 0.86, w * 0.74, h * 0.76, w * 0.614, y1(w * 0.614) + 1)
    c.fillStyle = lg(c, 0, h * 0.64, 0, h, p.red[0], p.red[1])
    c.fill()
    // Mud house with alpona
    let x = hx
    let y = y1(x) + 27 * u
    c.fillStyle = rgba("#2a1a2a", 0.18)
    ell(c, x + 6 * u, y + 3 * u, 74 * u, 6 * u)
    c.fill()
    c.fillStyle = lg(c, x - 56 * u, 0, x + 56 * u, 0, p.hut[0], p.hut[1])
    c.fillRect(x - 54 * u, y - 40 * u, 108 * u, 41 * u)
    c.fillStyle = nt("#a8432f")
    c.fillRect(x - 58 * u, y - 6 * u, 116 * u, 8 * u)
    c.fillStyle = tod == "night" || tod == "evening" ? "#ffce7a" : nt("#5b3428")
    rr(c, x - 10 * u, y - 31 * u, 19 * u, 26 * u, 2)
    c.fill()
    c.fillStyle = tod == "morning" || tod == "noon" ? "#54687a" : "#ffce7a"
    rr(c, x + 25 * u, y - 29 * u, 14 * u, 12 * u, 2)
    c.fill()
    rr(c, x - 41 * u, y - 29 * u, 14 * u, 12 * u, 2)
    c.fill()
    c.strokeStyle = nt("#fffaf0", 0.45)
    c.lineWidth = 1.1 * u
    for ax in [-34.0, 32.0] {
      for i in stride(from: 0.0, to: 6, by: 1) {
        c.save()
        c.translate(x + ax * u, y - 11 * u)
        c.rotate(i / 6 * TAU)
        c.beginPath()
        c.arc(2.6 * u, 0, 1.7 * u, 0, TAU)
        c.stroke()
        c.restore()
      }
    }
    c.beginPath()
    for i in stride(from: -54.0, to: 54, by: 9) {
      c.moveTo(x + i * u, y - 1.5 * u)
      c.quadraticCurveTo(x + (i + 4.5) * u, y - 6 * u, x + (i + 9) * u, y - 1.5 * u)
    }
    c.stroke()
    c.beginPath()
    c.moveTo(x - 74 * u, y - 34 * u)
    c.quadraticCurveTo(x - 44 * u, y - 60 * u, x - 31 * u, y - 71 * u)
    c.quadraticCurveTo(x, y - 78 * u, x + 31 * u, y - 71 * u)
    c.quadraticCurveTo(x + 44 * u, y - 60 * u, x + 74 * u, y - 34 * u)
    c.quadraticCurveTo(x, y - 45 * u, x - 74 * u, y - 34 * u)
    c.fillStyle = lg(c, 0, y - 76 * u, 0, y - 34 * u, mix(p.hut[2], "#fff0c0", 0.22), p.hut[2])
    c.fill()
    c.save()
    c.clip()
    c.strokeStyle = rgba(mix(p.hut[2], "#3a2410", 0.45), 0.36)
    c.lineWidth = 0.9 * u
    for i in stride(from: -76.0, to: 78, by: 5) {
      c.beginPath()
      c.moveTo(x + i * 0.44 * u, y - 76 * u)
      c.lineTo(x + i * u, y - 32 * u)
      c.stroke()
    }
    c.restore()
    let qq: () -> Double = rng(3)
    tree(c, qq, w * 0.795, y1(w * 0.795) + 23 * u, 92 * u, p.bark, [nt("#b93420", 0.3), p.palash[1], p.palash[0]], p.palash[2])
    tree(c, qq, w * 0.09, y1(w * 0.09) + 19 * u, 82 * u, p.bark, [p.green[1], mix(p.green[0], p.green[1], 0.5), p.green[0]])
    palm(c, w * 0.635, y1(w * 0.635) + 20 * u, 116 * u, 10 * u, 0, p.bark, p.green[1], p.green[0])
  })
  let L3 = k.layer(18, { (c: C) -> Void in
    c.save()
    c.beginPath()
    c.rect(-60, 0, w + 120, h + 60)
    hill(c, w, h, { (x: Double) -> Double in return y2(x) + 34 * u * exp(-(((x / w - 0.53) / 0.13) ** 2)) }, lg(c, 0, h * 0.8, 0, h, p.green[0], p.green[1]))
    c.restore()
    grass(c, rng(41), w, { (x: Double) -> Double in return y2(x) + 34 * u * exp(-(((x / w - 0.53) / 0.13) ** 2)) }, rnd(w / 7), mix(p.green[0], "#eaffb0", p.night > 0.4 ? 0.08 : 0.3), 10 * u, 0.65)
  })
  // The great branch across the top
  let main: [[Double]] = [[w * 1.03, h * 0.5], [w * 0.95, h * 0.27], [w * 0.82, h * 0.17], [w * 0.66, h * 0.13], [w * 0.5, h * 0.065], [w * 0.36, h * 0.02]]
  let twig: [[[Double]]] = [[[w * 0.9, h * 0.215], [w * 0.88, h * 0.33], [w * 0.83, h * 0.42]], [[w * 0.74, h * 0.155], [w * 0.71, h * 0.25], [w * 0.65, h * 0.315]], [[w * 0.58, h * 0.1], [w * 0.56, h * 0.2], [w * 0.5, h * 0.27]], [[w * 0.965, h * 0.31], [w * 0.985, h * 0.42], [w * 0.955, h * 0.54]]]
  let spots: [[Double]] = [[0.955, 0.555, 0.2], [0.83, 0.435, 0.3], [0.65, 0.33, 0.3], [0.5, 0.285, 0.35], [0.74, 0.175, -0.1], [0.58, 0.115, 0.0], [0.885, 0.27, 0.1], [0.44, 0.06, 0.1], [0.695, 0.262, 0.1], [0.545, 0.215, 0.1], [0.8, 0.185, 0.0], [0.97, 0.34, 0.1], [0.865, 0.37, -0.1], [0.655, 0.14, 0.0], [0.505, 0.08, 0.0], [0.925, 0.25, 0.0], [0.385, 0.035, 0.1], [0.61, 0.285, 0.4]]
  let L4 = k.layer(13, { (c: C) -> Void in
    c.lineCap = "round"
    c.strokeStyle = p.bark
    for (l, a, b) in [(main, 11.0, 2.4)] {
      for i in stride(from: 0.0, to: l.len - 1, by: 1) {
        c.lineWidth = lerp(a, b, i / (l.len - 1)) * u
        curve(c, l.slice(max(0, i - 0), i + 2))
        c.stroke()
      }
      c.lineWidth = 3.4 * u
      curve(c, l)
      c.stroke()
    }
    for q in twig {
      c.lineWidth = 3.1 * u
      curve(c, q)
      c.stroke()
    }
    c.strokeStyle = rgba("#ffffff", 0.09)
    c.lineWidth = 1.4 * u
    curve(c, main.map { (p0: [Double]) -> [Double] in
      let x = p0[0]
      let y = p0[1]
      return [x, y - 2.4 * u]
    })
    c.stroke()
  })
  let cl = [0.0, 1.0, 2.0].map { (i: Double) -> Drift in
    return (Drift(img: cloud(100 + i, 230, p.cloud.0, p.cloud.1), w: (150 + i * 36) * u, x: w * (0.1 + i * 0.34), y: h * (0.22 + (i % 2) * 0.1), v: 2.6 + i, a: p.cloud.2))
  }
  let pet = made(12) { (_: Double) -> [Double] in return [r() * w, r() * h, r() * TAU, 0.5 + r()] }
  return Runtime(draw: { (f: Frame) -> Void in
    let c = f.c
    let t = f.t
    let dt = f.dt
    blit(f, L0)
    if p.night > 0.3 { drawStars(c, st, t, p.night) }
    if tod == "night" { moon(c, w * 0.34, h * 0.27, 17 * u, k.phase) } else if tod == "evening" { sun(c, w * 0.42, h * 0.46, 25 * u, "#fff4cf", "#ffb45a", "#ff935c", t, 0.4) } else { sun(c, w * 0.42, h * (tod == "noon" ? 0.22 : 0.33), 19 * u, "#fffbe4", "#ffda6a", "#ffe59c", t, 0.5) }
    drawDrift(c, cl, t, w, -f.px * 2)
    if p.night < 0.7 { birds(c, w * 0.32 + sin(t * 0.05) * 70, h * 0.4, t, rgba("#4a4a5a", 0.55), 5, 0.8 * u) }
    blit(f, L1)
    blit(f, L2)
    if p.night != 0 {
      glow(c, hx - f.px * 10, y1(hx) + 9 * u, 60 * u, "#ffb554", 0.42 * p.night)
      glow(c, hx + 32 * u - f.px * 10, y1(hx) + 4 * u, 26 * u, "#ffc56b", 0.3 * p.night)
    }
    // A Baul walking home, singing
    let e = (t * 0.011 + 0.2) % 1
    let bx = lerp(w * 0.585, w * 0.44, e) + sin(e * 5) * 12 * u - f.px * 13
    let by = lerp(h * 0.7, h * 0.98, e ** 1.3) - f.py * 5
    let bs = lerp(0.5, 1.12, e) * u
    let fa = min(1, e * 12, (1 - e) * 12)
    c.save()
    c.globalAlpha = fa
    c.translate(bx, by)
    c.scale(bs, bs)
    let st2 = sin(t * 4.4)
    c.strokeStyle = nt("#7a4a32")
    c.lineCap = "round"
    c.lineWidth = 2.6
    c.beginPath()
    c.moveTo(-2, -8)
    c.lineTo(-2 + st2 * 4, 0)
    c.moveTo(2, -8)
    c.lineTo(2 - st2 * 4, 0)
    c.stroke()
    c.translate(0, abs(st2) * -1.2)
    c.fillStyle = p.robe
    c.beginPath()
    c.moveTo(-4, -31)
    c.quadraticCurveTo(-9, -16, -8.6 - st2, -5)
    c.quadraticCurveTo(0, -3, 8.6 - st2, -5)
    c.quadraticCurveTo(9, -16, 4, -31)
    c.closePath()
    c.fill()
    c.fillStyle = nt("#c23b2c", 0.4)
    c.fillRect(-6.6, -19, 13.2, 2.2)
    c.fillStyle = nt("#8a5638", 0.5)
    circle(c, 0, -35, 4.1)
    c.fill()
    c.fillStyle = mix(p.robe, "#ffffff", 0.2)
    ell(c, 0, -38.6, 5.1, 3.1, -0.1)
    c.fill()
    circle(c, 3.8, -41, 2.2)
    c.fill()
    c.strokeStyle = nt("#3a2420")
    c.lineWidth = 1.5
    c.beginPath()
    c.moveTo(1, -39)
    c.moveTo(-4, -28)
    c.quadraticCurveTo(-13, -30, -12, -41)
    c.stroke()
    c.strokeStyle = p.robe
    c.lineWidth = 3.4
    c.beginPath()
    c.moveTo(-3, -28)
    c.quadraticCurveTo(-9, -27, -11.6, -35)
    c.stroke()
    c.strokeStyle = nt("#a8702f", 0.4)
    c.lineWidth = 1.6
    c.beginPath()
    c.moveTo(-14.6, -36)
    c.lineTo(-12.5, -56)
    c.lineTo(-9.4, -36)
    c.stroke()
    c.fillStyle = nt("#c98a3f", 0.4)
    circle(c, -12, -33.4, 4)
    c.fill()
    c.restore()
    if e > 0.05 && e < 0.95 {
      for i in stride(from: 0.0, to: 3, by: 1) {
        let q = (t * 0.32 + i / 3) % 1
        c.fillStyle = rgba(p.night > 0.4 ? "#ffe3a8" : "#a8432f", sin(q * Double.pi) * 0.75 * fa)
        let nx = bx - (15 + q * 22) * bs + sin(t * 2 + i) * 4
        let ny = by - (56 + q * 34) * bs
        ell(c, nx, ny, 2.5 * bs, 1.9 * bs, -0.4)
        c.fill()
        c.fillRect(nx + 1.7 * bs, ny - 9 * bs, 1.1 * bs, 9 * bs)
      }
    }
    blit(f, L3)
    blit(f, L4)
    let X = -f.px * 13
    let Y = -f.py * 5
    f.items.forEachI { (i: Item, j: Double) -> Void in
      let q = spots[j % spots.len]
      let x = q[0] * w + X
      let y = q[1] * h + Y + sin(t * 0.9 + j) * 1.2 * u
      let s = u * (1.02 + (j * 5 % 3) * 0.05) * (1 + i.hover * 0.1)
      if p.night > 0.4 && i.k > 0.05 { glow(c, x, y + 10 * u, 44 * u, "#ff8a4a", 0.28 * i.k * p.night) }
      palash(c, x, y, s, i.k, q[2], p, t * 1.1 + j)
      i.x = x
      i.y = y + 9 * u
      i.r = 20 * u
      if i.pop != 0 {
        glow(c, x, y + 8 * u, 62 * u * (1.35 - i.pop), "#ffb067", i.pop * 0.7)
        for z in stride(from: 0.0, to: 8, by: 1) {
          let a = z / 8 * TAU + j
          let d = (1 - i.pop) * 42 * u
          ell(c, x + cos(a) * d, y + 8 * u + sin(a) * d + (1 - i.pop) ** 2 * 36 * u, 4 * u, 1.8 * u, a + t)
          c.fillStyle = rgba(p.palash[z % 3], i.pop)
          c.fill()
        }
      }
    }
    let np = 4 + rnd(f.fin * 8)
    for i in stride(from: 0.0, to: np, by: 1) {
      var q = pet[i]
      if dt != 0 {
        q[0] -= dt * 9 * u * q[3]
        q[1] += dt * 15 * u * q[3]
        q[2] += dt * 1.2
        if q[1] > h + 8 || q[0] < -8 {
          q[0] = w * (0.4 + chance() * 0.62)
          q[1] = h * 0.12
        }
      }
      c.fillStyle = rgba(p.palash[i % 3], 0.85)
      ell(c, q[0] + sin(t * 1.4 + i) * 7 * u, q[1], 4 * u, 1.9 * u * abs(cos(q[2])) + 0.5, q[2])
      c.fill()
    }
    if p.night > 0.4 { fireflies(c, ff, t, w, h * 0.66, h * 0.95, "#ffe48a", p.night) }
  })
})
// ── Small things kept together ──
private final class Shantiniketan {
  var draw: (Frame) -> Void
  init(draw: @escaping (Frame) -> Void) {
    self.draw = draw
  }
}
