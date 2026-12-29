@testable import Core
import Foundation
private final class P {
  var sky: [String]
  var far: [String]
  var water: [String]
  var bank: [String]
  var kash: [String]
  var stalk: String
  var bark: String
  var cloud: (String, String, Double)
  var night: Double
  var cloth: [String]
  init(sky: [String], far: [String], water: [String], bank: [String], kash: [String], stalk: String, bark: String, cloud: (String, String, Double), night: Double, cloth: [String]) {
    self.sky = sky
    self.far = far
    self.water = water
    self.bank = bank
    self.kash = kash
    self.stalk = stalk
    self.bark = bark
    self.cloud = cloud
    self.night = night
    self.cloth = cloth
  }
}
private let PAL: [String: P] = [
  "morning": P(sky: ["#5aa9e6", "#a8d6f0", "#e8f2ea", "#fff0cf"], far: ["#a5cdb0", "#7fb592"], water: ["#d8ecee", "#8fc3d2"], bank: ["#a6c977", "#5f9a58"], kash: ["#ffffff", "#e8dcc8"], stalk: "#4f8444", bark: "#5f4a3e", cloud: ("#ffffff", "#e9f1f8", 1.0), night: 0, cloth: ["#d8323f", "#ffd35a", "#fff3da"]),
  "noon": P(sky: ["#2b8fe0", "#6fbef2", "#bfe4f6", "#eaf6ee"], far: ["#93d0a0", "#66b680"], water: ["#c2e6f0", "#64b3d4"], bank: ["#a4d06a", "#56a052"], kash: ["#ffffff", "#ebe0cc"], stalk: "#3f8a3e", bark: "#664e40", cloud: ("#ffffff", "#e2f0fa", 1.0), night: 0, cloth: ["#dd3040", "#ffd34f", "#fff6e0"]),
  "evening": P(sky: ["#4a4494", "#a5609c", "#f9896c", "#ffd187"], far: ["#7f6a8c", "#5f5478"], water: ["#ffc08a", "#8a6496"], bank: ["#6d7a5c", "#394c50"], kash: ["#ffe6cf", "#c79a98"], stalk: "#a9a07a", bark: "#352640", cloud: ("#ffcba6", "#b070a0", 0.9), night: 0.55, cloth: ["#c23046", "#f0b44c", "#f6d8c0"]),
  "night": P(sky: ["#0a1236", "#1c2a66", "#35488e", "#6473ac"], far: ["#2a3c70", "#20305c"], water: ["#4f67a0", "#1d2f62"], bank: ["#26465a", "#122a3c"], kash: ["#dfe6fb", "#8792c0"], stalk: "#5f8a9c", bark: "#141530", cloud: ("#7f8ec4", "#4c5c98", 0.5), night: 1, cloth: ["#a82c4c", "#e8ac4c", "#c9b8cc"])
]
/// A plume of kash, the grass that means Pujo is near.
private func plume(_ c: C, _ x: Double, _ y: Double, _ s: Double, _ k: Double, _ sw: Double, _ p: P, _ seed: Double) {
  let g = clamp(k)
  let H = lerp(26, 78, g) * s
  let tx = x + sw * H * 0.4 + 5 * s
  let ty = y - H
  let cx = x + sw * H * 0.06
  let cy = y - H * 0.55
  c.strokeStyle = p.stalk
  c.lineWidth = 1.7 * s
  c.lineCap = "round"
  c.beginPath()
  c.moveTo(x, y)
  c.quadraticCurveTo(cx, cy, tx, ty)
  c.stroke()
  for d in [-1.0, 1.0] {
    c.beginPath()
    c.moveTo(x, y)
    c.quadraticCurveTo(x + d * 5 * s, y - 16 * s, x + (d * 15 + sw * 10) * s, y - (25 + d * 5) * s)
    c.stroke()
  }
  if g < 0.05 {
    ell(c, tx, ty, 1.9 * s, 6 * s, 0.2)
    c.fillStyle = mix(p.stalk, p.kash[0], 0.35)
    c.fill()
    return
  }
  let r: () -> Double = rng(seed)
  let L = 40 * s * g
  c.save()
  c.lineCap = "round"
  for i in stride(from: 0.0, to: 54, by: 1) {
    let e = i / 54
    let q = 1 - e
    let px = (1 - q * 0.5) ** 2 * tx + 2 * (1 - q * 0.5) * q * 0.5 * cx + (q * 0.5) ** 2 * x
    let py = (1 - q * 0.5) ** 2 * ty + 2 * (1 - q * 0.5) * q * 0.5 * cy + (q * 0.5) ** 2 * y
    let d: Double = i % 2 != 0 ? 1.0 : -1.0
    let l = L * (0.12 + 0.3 * sin((e * 0.9 + 0.07) * Double.pi)) * (0.75 + r() * 0.5)
    let a = -Double.pi / 2 + d * (0.36 + r() * 0.42) + sw * 1.1
    c.strokeStyle = rgba(i % 4 != 0 ? p.kash[0] : p.kash[1], 0.5 + r() * 0.35)
    c.lineWidth = (1.1 + r() * 1.5) * s
    c.beginPath()
    c.moveTo(px, py)
    c.quadraticCurveTo(px + cos(a) * l * 0.6, py + sin(a) * l * 0.6, px + cos(a) * l + sw * 7 * s, py + sin(a) * l + 2.4 * s)
    c.stroke()
  }
  c.restore()
}
let durga: Scene = Scene(id: "durga", name: "Autumn river", place: "White grass by the river in Pujo week", noun: ["kash plume", "kash plumes"], verb: "in flower", finale: "The whole field is white. Go out tonight.", hue: 210, accent: 15, ink: [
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
  let w0: (Double) -> Double = wave(5, 7 * u, w * 0.6)
  let w1: (Double) -> Double = wave(19, 9 * u, w * 0.8)
  let hy = h * 0.6
  func yb(_ x: Double) -> Double { h * 0.76 + w1(x) - 14 * u * exp(-(((x / w - 0.76) / 0.16) ** 2)) }
  let PX = w * 0.76
  func nt(_ x: String, _ a: Double = 0.5) -> String { mix(x, tod == "evening" ? "#4a2a5a" : "#1a2356", p.night * a) }
  let L0 = k.layer(0, { (c: C) -> Void in sky(c, w, h, p.sky, 0.72) })
  let L1 = k.layer(4, { (c: C) -> Void in
    c.save()
    c.beginPath()
    c.rect(-60, 0, w + 120, hy + 1)
    c.clip()
    hill(c, w, h, { (x: Double) -> Double in return hy - 8 * u + w0(x) }, lg(c, 0, hy - 16 * u, 0, hy, p.far[0], p.far[1]))
    let q: () -> Double = rng(8)
    for i in stride(from: 0.0, to: 56, by: 1) {
      let x = q() * w * 1.05 - 20
      tree(c, q, x, hy + 1 * u, (13 + q() * 20) * u, mix(p.far[1], p.bark, 0.4), [mix(p.far[1], p.bank[1], 0.4), p.far[1]])
    }
    c.restore()
    c.fillStyle = lg(c, 0, hy, 0, h * 0.86, p.water[0], p.water[1])
    c.fillRect(-60, hy, w + 120, h)
  })
  let L2 = k.layer(11, { (c: C) -> Void in
    hill(c, w, h, yb, lg(c, 0, h * 0.72, 0, h, p.bank[0], p.bank[1]))
    let y = yb(PX) + 9 * u
    let X = PX
    let got1 = p.cloth
    let red = got1[0]
    let gold = got1[1]
    let cream = got1[2]
    // The pandal: a cloth temple with the ekchala inside
    c.fillStyle = rgba("#1a1030", 0.18)
    ell(c, X, y + 2 * u, 128 * u, 7 * u)
    c.fill()
    c.fillStyle = lg(c, X - 110 * u, 0, X + 110 * u, 0, cream, mix(cream, red, 0.22))
    c.fillRect(X - 108 * u, y - 88 * u, 216 * u, 90 * u)
    for i in stride(from: 0.0, to: 12, by: 1) {
      c.fillStyle = i % 2 != 0 ? red : mix(cream, "#ffffff", 0.3)
      let a = X - 108 * u + i * 18 * u
      c.beginPath()
      c.moveTo(a, y - 90 * u)
      c.lineTo(a + 18 * u, y - 90 * u)
      c.lineTo(a + 18 * u, y - 76 * u)
      c.quadraticCurveTo(a + 9 * u, y - 64 * u, a, y - 76 * u)
      c.fill()
    }
    func sp(_ x: Double, _ b: Double, _ s: Double, _ H: Double) {
      c.fillStyle = lg(c, x - s, 0, x + s, 0, mix(red, "#ffffff", 0.12), red, mix(red, "#2a0a30", 0.3))
      c.beginPath()
      c.moveTo(x - s, b)
      c.bezierCurveTo(x - s * 1.02, b - H * 0.55, x - s * 0.36, b - H * 0.86, x, b - H)
      c.bezierCurveTo(x + s * 0.36, b - H * 0.86, x + s * 1.02, b - H * 0.55, x + s, b)
      c.fill()
      c.strokeStyle = gold
      c.lineWidth = 1.5 * u
      for d in [-0.5, 0.0, 0.5] {
        c.beginPath()
        c.moveTo(x + d * s, b)
        c.quadraticCurveTo(x + d * s * 1.1, b - H * 0.6, x, b - H)
        c.stroke()
      }
      c.fillStyle = gold
      circle(c, x, b - H - 4 * u, 4 * u)
      c.fill()
      c.fillRect(x - 0.8 * u, b - H - 17 * u, 1.6 * u, 14 * u)
      c.beginPath()
      c.moveTo(x, b - H - 17 * u)
      c.lineTo(x + 12 * u, b - H - 13 * u)
      c.lineTo(x, b - H - 9 * u)
      c.fillStyle = red
      c.fill()
    }
    c.fillStyle = gold
    c.fillRect(X - 114 * u, y - 94 * u, 228 * u, 6 * u)
    sp(X - 80 * u, y - 93 * u, 23 * u, 44 * u)
    sp(X + 80 * u, y - 93 * u, 23 * u, 44 * u)
    sp(X, y - 93 * u, 42 * u, 78 * u)
    func ar(_ W: Double, _ H: Double) {
      c.beginPath()
      c.moveTo(X - W, y)
      c.lineTo(X - W, y - H * 0.5)
      c.bezierCurveTo(X - W, y - H * 0.84, X - W * 0.34, y - H * 0.94, X, y - H)
      c.bezierCurveTo(X + W * 0.34, y - H * 0.94, X + W, y - H * 0.84, X + W, y - H * 0.5)
      c.lineTo(X + W, y)
      c.closePath()
    }
    c.fillStyle = gold
    ar(53 * u, 86 * u)
    c.fill()
    c.fillStyle = lg(c, 0, y - 84 * u, 0, y, p.night != 0 ? "#fff0b8" : "#ffe6a6", p.night != 0 ? "#ff9f50" : "#f2a860")
    ar(47 * u, 80 * u)
    c.fill()
    // Ma, in silhouette against her chalchitra
    let cy = y - 38 * u
    c.fillStyle = mix("#b3243a", "#5a1030", p.night * 0.3)
    c.beginPath()
    c.arc(X, cy + 8 * u, 33 * u, Double.pi, 0)
    c.lineTo(X + 33 * u, y - 6 * u)
    c.lineTo(X - 33 * u, y - 6 * u)
    c.fill()
    c.strokeStyle = gold
    c.lineWidth = 1.5 * u
    c.beginPath()
    c.arc(X, cy + 8 * u, 33 * u, Double.pi, 0)
    c.stroke()
    for i in stride(from: 0.0, through: 12, by: 1) {
      let a = Double.pi + i / 12 * Double.pi
      circle(c, X + cos(a) * 28 * u, cy + 8 * u + sin(a) * 28 * u, 1.5 * u)
      c.fillStyle = gold
      c.fill()
    }
    c.strokeStyle = "#f7c98a"
    c.lineCap = "round"
    c.lineWidth = 1.9 * u
    for i in stride(from: 0.0, to: 5, by: 1) {
      for s in [-1.0, 1.0] {
        let a = -0.95 + i * 0.42
        let ex = X + s * cos(a) * 20 * u
        let ey = cy + 6 * u + sin(a) * 18 * u
        c.beginPath()
        c.moveTo(X + s * 4 * u, cy + 8 * u)
        c.quadraticCurveTo(X + s * 13 * u, cy + (5 + i * 2) * u, ex, ey)
        c.stroke()
      }
    }
    c.fillStyle = "#ffd98f"
    c.beginPath()
    c.moveTo(X - 6 * u, cy + 5 * u)
    c.lineTo(X + 6 * u, cy + 5 * u)
    c.lineTo(X + 10 * u, y - 8 * u)
    c.lineTo(X - 10 * u, y - 8 * u)
    c.fillStyle = "#e8405a"
    c.fill()
    c.fillStyle = "#f9cf94"
    ell(c, X, cy - 1 * u, 4.8 * u, 5.8 * u)
    c.fill()
    c.fillStyle = gold
    c.beginPath()
    c.moveTo(X - 7 * u, cy - 4 * u)
    c.lineTo(X - 5 * u, cy - 13 * u)
    c.lineTo(X, cy - 20 * u)
    c.lineTo(X + 5 * u, cy - 13 * u)
    c.lineTo(X + 7 * u, cy - 4 * u)
    c.quadraticCurveTo(X, cy - 8 * u, X - 7 * u, cy - 4 * u)
    c.fill()
    for (dx, col) in [(-23.0, "#f0a03c"), (23.0, "#5fa8d0")] {
      c.fillStyle = col
      c.beginPath()
      c.moveTo(X + (dx - 3) * u, cy + 16 * u)
      c.lineTo(X + (dx + 3) * u, cy + 16 * u)
      c.lineTo(X + (dx + 5) * u, y - 7 * u)
      c.lineTo(X + (dx - 5) * u, y - 7 * u)
      c.fill()
      circle(c, X + dx * u, cy + 12 * u, 3.4 * u)
      c.fillStyle = "#f9cf94"
      c.fill()
      c.fillStyle = gold
      c.beginPath()
      c.moveTo(X + (dx - 3.6) * u, cy + 10 * u)
      c.lineTo(X + dx * u, cy + 3 * u)
      c.lineTo(X + (dx + 3.6) * u, cy + 10 * u)
      c.fill()
    }
    c.fillStyle = nt("#a8432f")
    c.fillRect(X - 60 * u, y - 5 * u, 120 * u, 8 * u)
    for d in [-81.0, 81.0] {
      c.fillStyle = gold
      rr(c, X + (d - 15) * u, y - 48 * u, 30 * u, 34 * u, 3 * u)
      c.fill()
      c.fillStyle = red
      c.save()
      c.translate(X + d * u, y - 31 * u)
      for i in stride(from: 0.0, to: 8, by: 1) {
        c.rotate(TAU / 8)
        ell(c, 7 * u, 0, 5 * u, 2.4 * u)
        c.fill()
      }
      c.restore()
    }
    let q: () -> Double = rng(4)
    for i in stride(from: 0.0, to: 130, by: 1) {
      let x = q() * w * 1.04 - 20
      if abs(x - X) < 128 * u { continue }
      plume(c, x, yb(x) + (4 + q() * 14) * u, (0.2 + q() * 0.17) * u, 1, (q() - 0.3) * 0.5, p, i + 50)
    }
  })
  let L3 = k.layer(20, { (c: C) -> Void in hill(c, w, h, { (x: Double) -> Double in return h * 0.955 + w0(x) * 0.6 }, lg(c, 0, h * 0.93, 0, h, p.bank[1], mix(p.bank[1], "#10283a", 0.3))) })
  let cl = [0.0, 1.0, 2.0, 3.0, 4.0].map { (i: Double) -> Drift in
    return (Drift(img: cloud(230 + i, 240, p.cloud.0, p.cloud.1), w: (150 + (i * 41 % 90)) * u, x: w * (0.05 + i * 0.235), y: h * (0.03 + (i % 3) * 0.12), v: 4 + i, a: p.cloud.2))
  }
  let sp: [[Double]] = [made(5) { (i: Double) -> Double in return i }]
  let dhaki: [[Double]] = [[-152.0, 0.0], [-176.0, 1.0]]
  return Runtime(draw: { (f: Frame) -> Void in
    let c = f.c
    let t = f.t
    blit(f, L0)
    if p.night > 0.3 { drawStars(c, st, t, p.night) }
    if tod == "night" { moon(c, w * 0.52, h * 0.19, 18 * u, k.phase) } else if tod == "evening" { sun(c, w * 0.45, hy - 18 * u, 25 * u, "#fff3cc", "#ffb45a", "#ff8f62", t, 0.4) } else { sun(c, w * 0.52, h * (tod == "noon" ? 0.18 : 0.26), 19 * u, "#fffbe6", "#ffdb70", "#ffe6a6", t, 0.5) }
    drawDrift(c, cl, t, w, -f.px * 2)
    if p.night < 0.8 { birds(c, w * 0.4 + sin(t * 0.06) * 100, h * 0.36, t, rgba("#3f5a7a", 0.55), 5, 0.9 * u) }
    blit(f, L1)
    c.fillStyle = rgba("#ffffff", p.night != 0 ? 0.18 : 0.5)
    for i in stride(from: 0.0, to: 30, by: 1) {
      let b = sin(t * 1.2 + i * 2.3)
      if b > 0 {
        ell(c, ((i * 0.618 % 1) * w + t * 4) % w, hy + (5 + (i % 6) * 9) * u, (6 + i % 5 * 4) * u * b, 0.8 * u)
        c.fill()
      }
    }
    // Nouka with a patched sail
    let bx = ((t * 6 * u + w * 0.2) % (w + 180 * u)) - 90 * u
    let by = hy + 25 * u + sin(t) * u
    c.save()
    c.translate(bx, by)
    c.scale(u, u)
    c.fillStyle = nt("#5a3828", 0.6)
    c.beginPath()
    c.moveTo(-40, -9)
    c.quadraticCurveTo(-18, 8, 2, 8)
    c.quadraticCurveTo(26, 8, 46, -13)
    c.quadraticCurveTo(20, 0, 0, 0)
    c.quadraticCurveTo(-22, 0, -40, -9)
    c.fill()
    c.fillStyle = nt("#c99a5c", 0.6)
    c.beginPath()
    c.arc(-10, 1, 12, Double.pi, 0)
    c.fill()
    c.strokeStyle = nt("#5a3828", 0.6)
    c.lineWidth = 1.7
    c.beginPath()
    c.moveTo(8, 2)
    c.lineTo(8, -56)
    c.stroke()
    let bl = 5 + sin(t * 0.8) * 2
    c.beginPath()
    c.moveTo(8, -54)
    c.quadraticCurveTo(26 + bl, -34, 9, -11)
    c.lineTo(-10, -13)
    c.quadraticCurveTo(-5 + bl, -34, -9, -52)
    c.closePath()
    c.fillStyle = nt("#e8674a", 0.5)
    c.fill()
    c.fillStyle = nt("#fff0cc", 0.5)
    c.fillRect(-3 + bl * 0.5, -42, 9, 10)
    c.fillStyle = nt("#5a3828", 0.6)
    circle(c, -31, -20, 3)
    c.fill()
    c.fillRect(-33, -17, 4.4, 11)
    c.restore()
    blit(f, L2)
    let X = PX - f.px * 11
    let Y = yb(PX) + 9 * u - f.py * 4
    if p.night != 0 {
      glow(c, X, Y - 40 * u, 150 * u, "#ffc068", 0.42 * p.night)
      glow(c, X, Y - 36 * u, 60 * u, "#fff0b8", 0.34 * p.night)
    }
    for s in [-1.0, 1.0] {
      bulbs(c, X, Y - 172 * u, X + s * 114 * u, Y - 92 * u, 18 * u, 18, ["#ffd166", "#ff6b81", "#6ee7c8", "#9ab8ff"], t, u, max(0.25, p.night), "#3a2440", 1.6)
      bulbs(c, X + s * 114 * u, Y - 92 * u, X + s * 190 * u, Y - 20 * u, 14 * u, 13, ["#ffe0a0", "#ff9ac1"], t, u, max(0.25, p.night), "#3a2440", 1.5)
    }
    for q3 in dhaki {
      let d = q3[0]
      let i = q3[1]
      let x = X + d * u
      let y = Y + 6 * u
      let hop = abs(sin(t * 4 + i)) * 2.4 * u
      let S = 0.92 * u
      let b = sin(t * 13 + i * 2)
      c.save()
      c.translate(x, y - hop)
      c.scale(S, S)
      c.strokeStyle = nt("#7a4a34")
      c.lineWidth = 3
      c.lineCap = "round"
      c.beginPath()
      c.moveTo(-3, -11)
      c.lineTo(-4, hop / S)
      c.moveTo(3, -11)
      c.lineTo(5, hop / S)
      c.stroke()
      c.fillStyle = nt("#fff6e6", 0.45)
      rr(c, -6, -29, 12, 20, 4)
      c.fill()
      c.fillStyle = nt("#7a4a34")
      circle(c, 0, -34, 4.6)
      c.fill()
      c.fillStyle = nt("#d8323f", 0.35)
      ell(c, 0, -37, 5, 2.5)
      c.fill()
      c.save()
      c.translate(8, -20)
      c.rotate(-0.42)
      c.fillStyle = nt("#b5302e", 0.4)
      rr(c, -10, -8, 21, 16, 5)
      c.fill()
      c.fillStyle = nt("#fbe8c4", 0.4)
      ell(c, 11, 0, 3, 8)
      c.fill()
      for q in stride(from: 0.0, to: 7, by: 1) {
        c.strokeStyle = nt("#ffffff", 0.35)
        c.lineWidth = 2
        c.beginPath()
        c.moveTo(-9, -8)
        c.quadraticCurveTo(-13 - q, -15 - q * 2 + b, -19 + q * 3, -21 - q + b)
        c.stroke()
      }
      c.restore()
      c.strokeStyle = nt("#7a4a34")
      c.lineWidth = 2.5
      c.beginPath()
      c.moveTo(2, -26)
      c.lineTo(13, -27 + b * 3)
      c.moveTo(13, -27 + b * 3)
      c.lineTo(20, -23 + b * 3)
      c.stroke()
      c.restore()
    }
    let xs = spread(f.items.len, w * 0.04, w * 0.95, 14)
    f.items.forEachI { (i: Item, j: Double) -> Void in
      let x = xs[j] - f.px * 18
      let y = h * (0.945 + 0.018 * sin(j * 2.7)) - f.py * 8
      let s = u * (0.98 + (j * 7 % 4) * 0.05) * (1 + i.hover * 0.06)
      let sw = 0.24 + sin(t * 1.15 - x * 0.006) * 0.16 + (i.pop != 0 ? sin(i.pop * 14) * 0.2 * i.pop : 0.0)
      let H = lerp(26, 78, clamp(i.k)) * s
      if p.night > 0.4 && i.k > 0.1 { glow(c, x + sw * H * 0.4, y - H * 0.8, 42 * u, "#cfdcff", 0.24 * i.k) }
      plume(c, x, y, s, i.k, sw, p, j * 7 + 3)
      i.x = x + sw * H * 0.3
      i.y = y - H * 0.8
      i.r = 23 * u
      if i.pop != 0 {
        glow(c, i.x, i.y, 58 * u * (1.35 - i.pop), "#ffffff", i.pop * 0.55)
        for q in stride(from: 0.0, to: 9, by: 1) {
          let a = q / 9 * TAU + j
          let d = (1 - i.pop) * 52 * u
          ell(c, i.x + cos(a) * d + (1 - i.pop) * 30 * u, i.y + sin(a) * d * 0.7, 2.6 * u, 1.1 * u, a)
          c.fillStyle = rgba(p.kash[0], i.pop)
          c.fill()
        }
      }
    }
    let m = 9 + rnd(f.fin * 26)
    for i in stride(from: 0.0, to: m, by: 1) {
      let q = i * 0.618 % 1
      let x = ((q * w + t * (13 + i % 5 * 5) * u) % (w + 30)) - 15
      let y = h * (0.35 + 0.55 * (i * 0.381 % 1)) + sin(t * 0.9 + i * 2) * 11 * u
      ell(c, x, y, 2.6 * u, 0.9 * u, 0.4 + sin(t + i) * 0.5)
      c.fillStyle = rgba(p.kash[0], 0.65)
      c.fill()
    }
    blit(f, L3)
  })
})
// ── Small things kept together ──
private final class Durga {
  var draw: (Frame) -> Void
  init(draw: @escaping (Frame) -> Void) {
    self.draw = draw
  }
}
