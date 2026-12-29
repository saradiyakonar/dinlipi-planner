@testable import Core
import Foundation
private final class P {
  var sky: [String]
  var snowL: String
  var snowS: String
  var rock: String
  var far: [String]
  var mist: String
  var tea: [String]
  var teaDot: String
  var fore: [String]
  var pine: [String]
  var train: Double
  var petal: [String]
  var stem: String
  var cloud: (String, String, Double)
  var night: Double
  init(sky: [String], snowL: String, snowS: String, rock: String, far: [String], mist: String, tea: [String], teaDot: String, fore: [String], pine: [String], train: Double, petal: [String], stem: String, cloud: (String, String, Double), night: Double) {
    self.sky = sky
    self.snowL = snowL
    self.snowS = snowS
    self.rock = rock
    self.far = far
    self.mist = mist
    self.tea = tea
    self.teaDot = teaDot
    self.fore = fore
    self.pine = pine
    self.train = train
    self.petal = petal
    self.stem = stem
    self.cloud = cloud
    self.night = night
  }
}
private let PAL: [String: P] = [
  "morning": P(sky: ["#8fb7e6", "#c3d4ee", "#fbd9c8", "#fde9cf"], snowL: "#ffe9da", snowS: "#a9b1dc", rock: "#8d97c9", far: ["#a9b9dd", "#8fabcf", "#7ca3ae"], mist: "#fff1e4", tea: ["#8cc08a", "#6fae78", "#4f9665"], teaDot: "#3f8258", fore: ["#4d9561", "#2f7450"], pine: ["#3c7f5e", "#5a9c74"], train: 0.15, petal: ["#ff8fa8", "#e8476f", "#ffd9e0"], stem: "#2f6e4a", cloud: ("#ffffff", "#f3d9dc", 0.95), night: 0),
  "noon": P(sky: ["#5aa9e8", "#8fcaf2", "#d3ecf6", "#eef7ee"], snowL: "#ffffff", snowS: "#a8c4e6", rock: "#7f9cc8", far: ["#a4c6e4", "#83b4cf", "#6ba9a4"], mist: "#f3fbff", tea: ["#8ecb74", "#6cb865", "#4aa05a"], teaDot: "#378a4f", fore: ["#4ea457", "#2c8049"], pine: ["#32805a", "#55a472"], train: 0, petal: ["#ff7f9d", "#e23a66", "#ffd4dc"], stem: "#2a7547", cloud: ("#ffffff", "#dcecf8", 1.0), night: 0),
  "evening": P(sky: ["#4c4a8e", "#9a6aa8", "#ee8f86", "#ffc98d"], snowL: "#ffc7a0", snowS: "#7a6aa8", rock: "#66599a", far: ["#8a72ac", "#6f649f", "#58618c"], mist: "#ffc6a4", tea: ["#66906f", "#4d7d65", "#386657"], teaDot: "#2a5549", fore: ["#336452", "#1f4841"], pine: ["#264f4b", "#3b6a5c"], train: 0.7, petal: ["#ff86a0", "#d84470", "#ffcdd2"], stem: "#1f4f41", cloud: ("#ffd9c4", "#b57fae", 0.85), night: 0.45),
  "night": P(sky: ["#0c1236", "#1d2a62", "#38478a", "#5e6aa6"], snowL: "#b9c8f2", snowS: "#45549a", rock: "#37458a", far: ["#33437f", "#283a70", "#203364"], mist: "#8fa3dc", tea: ["#24505a", "#1c444f", "#153742"], teaDot: "#10303a", fore: ["#14353e", "#0c252e"], pine: ["#0e2c38", "#1b4250"], train: 1, petal: ["#ff9db4", "#d95a86", "#ffe3e8"], stem: "#1d4d49", cloud: ("#7f8fce", "#4a5a9c", 0.55), night: 1)
]
/// Kanchenjunga: a broad massif, each peak with a sunlit face, a shaded face and snow gullies.
private func range(_ c: C, _ w: Double, _ y0: Double, _ h: Double, _ p: P, _ seed: Double) {
  let r: () -> Double = rng(seed)
  func jag(_ a: [Double], _ b: [Double], _ n: Double, _ amp: Double) -> [[Double]] {
    if n == 0 { return [a] }
    let m: [Double] = [(a[0] + b[0]) / 2 + (r() - 0.5) * amp * 0.5, (a[1] + b[1]) / 2 + (r() - 0.5) * amp]
    return (jag(a, m, n - 1, amp * 0.52) + jag(m, b, n - 1, amp * 0.52))
  }
  func row(_ pk: [[Double]], _ hh: Double, _ lit: String, _ shade: String, _ base: String, _ fade: Double) {
    var key: [[Double]] = []
    pk.forEachI { (p0: [Double], i: Double) -> Void in
      let x = p0[0]
      let k = p0[1]
      key.push([x * w, y0 - k * hh])
      let n = pk.get(i + 1)
      if n != nil { key.push([lerp(x, n![0], k > n![1] ? 0.6 : 0.4) * w, y0 - min(k, n![1]) * hh * 0.86]) }
    }
    var pts: [[Double]] = []
    var at: [Double] = []
    key.forEachI { (q: [Double], i: Double) -> Void in
      at.push(pts.len)
      let n = key.get(i + 1)
      if n != nil { pts.push(all: jag(q, n!, 3, hh * 0.05)) } else { pts.push(q) }
    }
    c.save()
    c.beginPath()
    c.moveTo(-60, y0 + 60)
    for q1 in pts {
      let x = q1[0]
      let y = q1[1]
      c.lineTo(x, y)
    }
    c.lineTo(w + 60, y0 + 60)
    c.closePath()
    c.fillStyle = lg(c, 0, y0 - hh, 0, y0, stop(nil, shade), stop(0.5, mix(shade, base, 0.45)), stop(nil, base))
    c.fill()
    c.clip()
    for i in stride(from: 0.0, to: key.len, by: 2) {
      let got2 = key[i]
      let x = got2[0]
      let y = got2[1]
      let H = y0 - y
      let foot: [Double] = [x - H * 0.1 + (r() - 0.5) * H * 0.2, y0 + 20]
      let spine = jag([x, y], foot, 4, H * 0.17)
      let end = at[min(at.len - 1, i + 1)]
      let right = pts.slice(at[i], end + 1)
      let last = right[right.len - 1]
      c.beginPath()
      c.moveTo(x, y)
      for q in right { c.lineTo(q[0], q[1]) }
      c.lineTo(last[0] + H * 0.12, y0 + 20)
      c.lineTo(foot[0], foot[1])
      for j in stride(from: spine.len - 1, through: 0, by: -1) { c.lineTo(spine[j][0], spine[j][1]) }
      c.closePath()
      c.fillStyle = lg(c, x, y, x + H * 0.15, y0, stop(nil, lit), stop(0.26, rgba(lit, 0.9)), stop(0.52, rgba(lit, 0.42)), stop(fade, rgba(lit, 0)), stop(nil, rgba(lit, 0)))
      c.fill()
      // gullies on the sunlit side, snow streaks on the shaded one
      for j in stride(from: 0.0, to: 7, by: 1) {
        let q = 0.12 + r() * 0.62
        let sx = x + H * q * (0.12 + r() * 0.42)
        let sy = y + H * q + H * 0.08
        let l = H * (0.08 + r() * 0.16)
        c.beginPath()
        c.moveTo(sx, sy)
        c.quadraticCurveTo(sx + l * 0.1, sy + l * 0.5, sx + l * 0.34, sy + l)
        c.quadraticCurveTo(sx - l * 0.02, sy + l * 0.6, sx, sy)
        c.fillStyle = rgba(shade, 0.5 * (1 - q))
        c.fill()
      }
      for j in stride(from: 0.0, to: 8, by: 1) {
        let q = 0.06 + r() * 0.6
        let sx = x - H * q * (0.12 + r() * 0.5)
        let sy = y + H * q + H * 0.06
        let l = H * (0.07 + r() * 0.15)
        c.beginPath()
        c.moveTo(sx, sy)
        c.quadraticCurveTo(sx - l * 0.02, sy + l * 0.5, sx - l * 0.32, sy + l)
        c.quadraticCurveTo(sx - l * 0.24, sy + l * 0.45, sx, sy)
        c.fillStyle = rgba(lit, 0.6 * (1 - q))
        c.fill()
      }
    }
    c.restore()
  }
  row([[-0.05, 0.42], [0.08, 0.5], [0.2, 0.58], [0.31, 0.66], [0.62, 0.72], [0.76, 0.66], [0.88, 0.56], [1.05, 0.48]], h * 0.92, mix(p.snowL, p.sky[2], 0.42), mix(p.snowS, p.sky[2], 0.45), mix(p.rock, p.sky[2], 0.55), 0.74)
  row([[-0.04, 0.26], [0.045, 0.4], [0.115, 0.36], [0.2, 0.5], [0.275, 0.56], [0.345, 0.72], [0.4, 0.83], [0.455, 0.92], [0.5, 1.0], [0.555, 0.9], [0.605, 0.82], [0.68, 0.62], [0.76, 0.5], [0.84, 0.56], [0.92, 0.42], [1.04, 0.3]], h, p.snowL, p.snowS, mix(p.rock, p.mist, 0.35), 0.8)
}
private func rhodo(_ c: C, _ x: Double, _ y: Double, _ s: Double, _ k: Double, _ sway: Double, _ p: P, _ hover: Double, _ night: Double) {
  let g = clamp(k)
  let H = lerp(20, 56, g) * s * (1 + hover * 0.06)
  let tx = x + sway * H * 0.14
  let ty = y - H
  c.strokeStyle = p.stem
  c.lineCap = "round"
  c.lineWidth = 2.6 * s
  c.beginPath()
  c.moveTo(x, y)
  c.quadraticCurveTo(x + sway * 2, y - H * 0.5, tx, ty)
  c.stroke()
  for q3 in [[0.35, -1.0], [0.5, 1.0], [0.78, -1.0], [0.84, 1.0]] {
    let q = q3[0]
    let d = q3[1]
    let lx = lerp(x, tx, q)
    let ly = lerp(y, ty, q)
    ell(c, lx + d * 7 * s, ly - 3 * s, 8.5 * s * (0.55 + g * 0.5), 3 * s, d * -0.5)
    c.fillStyle = d > 0 ? p.stem : mix(p.stem, "#8fd08a", 0.3)
    c.fill()
  }
  if g < 0.05 {
    ell(c, tx, ty - 3 * s, 3 * s, 5 * s)
    c.fillStyle = p.petal[1]
    c.fill()
    return
  }
  let o = outBack(g, 1.5)
  func f(_ dx: Double, _ dy: Double, _ q: Double, _ a: Double) {
    c.save()
    c.translate(tx + dx * s * o, ty + dy * s * o)
    c.rotate(a)
    for i in stride(from: 0.0, to: 5, by: 1) {
      c.save()
      c.rotate(i / 5 * TAU)
      ell(c, q * s * o * 0.62, 0, q * s * o * 0.56, q * s * o * 0.4)
      c.fillStyle = lg(c, 0, 0, q * s, 0, p.petal[1], p.petal[0])
      c.fill()
      c.restore()
    }
    circle(c, 0, 0, q * 0.2 * s * o)
    c.fillStyle = p.petal[2]
    c.fill()
    c.restore()
  }
  if night != 0 { glow(c, tx, ty, 38 * s * g, "#ffb3c4", 0.28 * night) }
  f(-9, 1, 9, 0.3)
  f(9, 1, 9, 0.9)
  f(-5, -9, 9, 1.4)
  f(6, -9, 9, 0.2)
  f(0, -2, 10.5, 0.7)
}
let darjeeling: Scene = Scene(id: "darjeeling", name: "Darjeeling", place: "Kanchenjunga over the tea gardens", noun: ["rhododendron", "rhododendrons"], verb: "in bloom", finale: "The whole hillside is in bloom.", hue: 160, accent: 158, ink: [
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
  let st = stars(r, 150, w, h * 0.55)
  let puffs = Puffs()
  let ff = made(16) { _ in r() }
  let w1: (Double) -> Double = wave(4, 12 * u, w * 0.7)
  let w2: (Double) -> Double = wave(8, 16 * u, w * 0.62)
  let w3: (Double) -> Double = wave(12, 12 * u, w * 0.9)
  let w4: (Double) -> Double = wave(21, 9 * u, w * 0.8)
  func yA(_ x: Double) -> Double { h * 0.56 + w1(x) }
  func yB(_ x: Double) -> Double { h * 0.63 + w2(x) }
  func yT(_ x: Double) -> Double { h * 0.7 + w3(x) - x / w * 12 * u }
  func yF(_ x: Double) -> Double { h * 0.87 + w4(x) }
  let L0 = k.layer(0, { (c: C) -> Void in sky(c, w, h, p.sky, 0.72) })
  let L1 = k.layer(3, { (c: C) -> Void in
    range(c, w, h * 0.6, h * 0.46, p, 3)
    c.fillStyle = lg(c, 0, h * 0.37, 0, h * 0.58, rgba(p.mist, 0), rgba(p.mist, 0.92))
    c.fillRect(-60, h * 0.36, w + 120, h * 0.3)
  })
  let L2 = k.layer(6, { (c: C) -> Void in
    hill(c, w, h, yA, lg(c, 0, h * 0.5, 0, h * 0.75, p.far[0], rgba(p.far[1], 0.9)))
    c.fillStyle = lg(c, 0, h * 0.54, 0, h * 0.7, rgba(p.mist, 0), rgba(p.mist, 0.55))
    c.fillRect(-60, h * 0.5, w + 120, h * 0.25)
    hill(c, w, h, yB, lg(c, 0, h * 0.58, 0, h * 0.8, p.far[1], p.far[2]))
    let q: () -> Double = rng(5)
    for i in stride(from: 0.0, to: 70, by: 1) {
      let x = q() * w * 1.1 - 40
      pine(c, x, yB(x) + 4 * u, (12 + q() * 14) * u, mix(p.pine[0], p.far[1], 0.45), mix(p.pine[1], p.far[1], 0.5))
    }
    c.fillStyle = lg(c, 0, h * 0.62, 0, h * 0.78, rgba(p.mist, 0), rgba(p.mist, 0.42))
    c.fillRect(-60, h * 0.6, w + 120, h * 0.2)
  })
  let town: [[Double]] = [[0.6, 13.0, 0.0], [0.625, 17.0, 1.0], [0.652, 12.0, 2.0], [0.676, 20.0, 0.0], [0.703, 14.0, 1.0], [0.728, 11.0, 2.0]]
  let L3 = k.layer(11, { (c: C) -> Void in
    hill(c, w, h, yT, lg(c, 0, h * 0.64, 0, h, stop(nil, p.tea[0]), stop(0.45, p.tea[1]), stop(nil, p.tea[2])))
    c.save()
    c.beginPath()
    c.moveTo(-60, h + 60)
    for x in stride(from: -60.0, through: w + 60, by: 8) { c.lineTo(x, yT(x)) }
    c.lineTo(w + 60, h + 60)
    c.clip()
    let q: () -> Double = rng(15)
    for j in stride(from: 0.0, to: 9, by: 1) {
      let d = 9 * u + j * (9 + j * 1.5) * u
      c.strokeStyle = rgba(p.teaDot, 0.5)
      c.lineWidth = (3 + j * 0.8) * u
      c.lineCap = "round"
      c.setLineDash([(4 + j) * u, (3.4 + j * 0.5) * u])
      c.lineDashOffset = q() * 20
      c.beginPath()
      for x in stride(from: -60.0, through: w + 60, by: 12) {
        let y = yT(x) + d + sin(x / (w * 0.13) + j * 0.3) * (3 + j) * u
        if x < -50 { c.moveTo(x, y) } else { c.lineTo(x, y) }
      }
      c.stroke()
      c.strokeStyle = rgba(mix(p.tea[0], "#ffffff", 0.25), 0.34)
      c.lineWidth = (1.2 + j * 0.3) * u
      c.beginPath()
      for x in stride(from: -60.0, through: w + 60, by: 12) {
        let y = yT(x) + d - (1.6 + j * 0.4) * u + sin(x / (w * 0.13) + j * 0.3) * (3 + j) * u
        if x < -50 { c.moveTo(x, y) } else { c.lineTo(x, y) }
      }
      c.stroke()
    }
    c.setLineDash([])
    c.restore()
    let cols: [[String]] = [["#f6efe2", "#c4513f"], ["#e7f0ea", "#4d8f6f"], ["#fbe8cf", "#3f6f9c"]]
    func nt(_ x: String) -> String { mix(x, "#1b2860", p.night * 0.6) }
    for q4 in town {
      let fx = q4[0]
      let s = q4[1]
      let ci = q4[2]
      let x = fx * w
      let y = yT(x) + 5 * u
      let S = s * u
      c.fillStyle = nt(cols[ci][0])
      c.fillRect(x - S * 0.7, y - S, S * 1.4, S * 1.05)
      c.beginPath()
      c.moveTo(x - S * 0.92, y - S * 0.95)
      c.lineTo(x - S * 0.42, y - S * 1.6)
      c.lineTo(x + S * 0.42, y - S * 1.6)
      c.lineTo(x + S * 0.92, y - S * 0.95)
      c.closePath()
      c.fillStyle = nt(cols[ci][1])
      c.fill()
      c.fillStyle = p.night > 0.3 ? "#ffd98a" : nt("#5b6f8c")
      for d in [-0.36, 0.1] { c.fillRect(x + d * S, y - S * 0.68, S * 0.26, S * 0.32) }
    }
    // Little white stupa
    let x = 0.785 * w
    let y = yT(x) + 4 * u
    c.fillStyle = nt("#fbf6ea")
    c.fillRect(x - 15 * u, y - 6 * u, 30 * u, 7 * u)
    c.beginPath()
    c.arc(x, y - 6 * u, 11 * u, Double.pi, 0)
    c.fill()
    c.fillStyle = nt("#f2c14e")
    c.fillRect(x - 4 * u, y - 21 * u, 8 * u, 5 * u)
    c.beginPath()
    c.moveTo(x - 3.4 * u, y - 21 * u)
    c.lineTo(x, y - 38 * u)
    c.lineTo(x + 3.4 * u, y - 21 * u)
    c.fill()
    for q5 in [[0.03, 58.0], [0.065, 74.0], [0.1, 50.0], [0.93, 66.0], [0.965, 82.0], [0.9, 48.0]] {
      let a = q5[0]
      let s = q5[1]
      pine(c, a * w, yT(a * w) + 16 * u, s * u, p.pine[0], p.pine[1])
    }
  })
  func yR(_ x: Double) -> Double { yT(x) + 27 * u + sin(x / (w * 0.13)) * 3 * u }
  let L4 = k.layer(20, { (c: C) -> Void in
    hill(c, w, h, yF, lg(c, 0, h * 0.84, 0, h, p.fore[0], p.fore[1]))
    grass(c, rng(31), w, { (x: Double) -> Double in return yF(x) - 1 }, rnd(w / 9), mix(p.fore[0], "#d8f0a8", p.night != 0 ? 0.12 : 0.35), 8 * u, 0.6)
  })
  let cl = [0.0, 1.0, 2.0, 3.0].map { (i: Double) -> Drift in
    return (Drift(img: cloud(20 + i, 210, p.cloud.0, p.cloud.1), w: (150 + i * 34) * u, x: w * (0.32 + i * 0.27), y: h * (0.05 + (i % 2) * 0.13), v: 2.4 + i, a: p.cloud.2 * 0.85))
  }
  let low = [5.0, 6.0, 7.0].mapI { (i: Double, j: Double) -> Drift in return (Drift(img: cloud(i, 260, p.mist, mix(p.mist, p.far[0], 0.3)), w: 330 * u, x: w * (0.1 + j * 0.4), y: h * 0.46, v: 4 + j, a: 0.5)) }
  let flags: [String] = ["#4a8fd8", "#ffffff", "#e2503f", "#4fae6b", "#f5c64a"]
  var puffT = 0.0
  return Runtime(draw: { (f: Frame) -> Void in
    let c = f.c
    let t = f.t
    let dt = f.dt
    blit(f, L0)
    if p.night > 0.3 { drawStars(c, st, t, p.night) }
    if tod == "night" { moon(c, w * 0.74, h * 0.18, 16 * u, k.phase) } else if tod == "evening" { sun(c, w * 0.7, h * 0.36, 17 * u, "#fff0cf", "#ffb271", "#ff9b66", t, 0.35) } else { sun(c, w * (tod == "noon" ? 0.72 : 0.66), h * (tod == "noon" ? 0.17 : 0.24), 19 * u, "#fffbe8", "#ffdc7a", "#ffe09a", t, 0.55) }
    drawDrift(c, cl.slice(0, 2), t, w, -f.px * 2)
    blit(f, L1)
    drawDrift(c, low, t, w, -f.px * 4)
    drawDrift(c, cl.slice(2), t, w, -f.px * 3)
    blit(f, L2)
    if p.night == 0 { birds(c, w * 0.55 + sin(t * 0.05) * 90, h * 0.27, t, rgba("#3b4a6b", 0.6), 5, 0.9 * u) }
    blit(f, L3)
    if p.night > 0.3 {
      for q6 in town {
        let fx = q6[0]
        let s = q6[1]
        glow(c, fx * w - f.px * 11, yT(fx * w) - 2 * u - f.py * 4, s * 2.1 * u, "#ffc56b", p.night * (0.4 + 0.05 * sin(t * 2 + s)))
      }
    }
    // The toy train
    let ox = -f.px * 13
    let oy = -f.py * 5
    c.strokeStyle = rgba("#5a4032", 0.75)
    c.lineWidth = 1.7 * u
    c.beginPath()
    for x in stride(from: -40.0, through: w + 40, by: 14) { if x < -30 { c.moveTo(x + ox, yR(x) + oy) } else { c.lineTo(x + ox, yR(x) + oy) } }
    c.stroke()
    let span = w + 360 * u
    let X = ((t * 21 * u + w * 0.12) % span) - 130 * u
    let bl = mix("#2f6fb0", "#14255c", p.night * 0.45)
    for i in stride(from: 0.0, to: 5, by: 1) {
      let x = X - i * 31 * u
      let y = yR(x)
      let a = atan2(yR(x + 4) - yR(x - 4), 8)
      c.save()
      c.translate(x + ox, y + oy)
      c.rotate(a)
      c.scale(u, u)
      if i == 0 {
        rr(c, -13, -12, 21, 9, 3)
        c.fillStyle = bl
        c.fill()
        c.fillRect(-14, -18, 10, 15)
        c.fillStyle = "#d4473b"
        c.fillRect(-15.5, -20, 13, 2.6)
        c.fillStyle = "#23304f"
        c.fillRect(3, -19, 3.6, 8)
        ell(c, 4.8, -19, 3.2, 1.3)
        c.fill()
        c.fillStyle = "#f6cf63"
        c.fillRect(-4, -9, 12, 1.4)
        c.fillStyle = p.train > 0.3 ? "#ffe4a0" : "#cfe4f2"
        c.fillRect(-11.5, -15.5, 5, 4.6)
        circle(c, 8.6, -7.6, 1.6)
        c.fill()
      } else {
        rr(c, -13.5, -15, 27, 12, 2)
        c.fillStyle = i % 2 != 0 ? bl : mix("#e9e2cf", "#24306a", p.night * 0.5)
        c.fill()
        c.fillStyle = mix("#c94a3c", "#24306a", p.night * 0.3)
        rr(c, -14.5, -17, 29, 3, 1.4)
        c.fill()
        c.fillStyle = p.train > 0.3 ? "#ffe09a" : "#d9ebf4"
        for q in stride(from: 0.0, to: 4, by: 1) { c.fillRect(-11 + q * 6, -12.2, 4, 4.4) }
      }
      c.fillStyle = "#2a2436"
      for q in [-8.0, 0.0, 7.0] {
        circle(c, q, -1.8, 2.3)
        c.fill()
      }
      c.restore()
      if p.train > 0.3 && i != 0 { glow(c, x + ox, y + oy - 10 * u, 20 * u, "#ffcf7d", 0.24 * p.train) }
      if i == 0 && p.train > 0.3 { glow(c, x + ox + 24 * u, y + oy - 7 * u, 26 * u, "#ffe6ad", 0.5) }
    }
    puffT -= dt
    if dt != 0 && puffT < 0 {
      puffT = 0.24
      if X > -20 && X < w + 60 {
        puffs.add(Puff(x: X + 5 * u, y: yR(X) - 21 * u, vx: -9 * u - chance() * 6, vy: -13 * u - chance() * 6, r: 5 * u, a: 0.62, life: 3.6, col: p.night > 0.6 ? "#aab4de" : "#ffffff"))
      }
    }
    puffs.step(dt)
    c.save()
    c.translate(ox, oy)
    puffs.draw(c, 2.8)
    c.restore()
    blit(f, L4)
    // Prayer flags on one long line
    let x0 = w * 0.79
    let y0 = h * 0.74
    let x1 = w * 1.02
    let y1 = h * 0.36
    func fl(_ q: Double) -> [Double] { [lerp(x0, x1, q) - f.px * 16, lerp(y0, y1, q) + sin(q * Double.pi) * 26 * u + sin(t * 1.1 + q * 5) * 1.6 * u] }
    c.fillStyle = mix("#6b4a35", "#101a40", p.night * 0.5)
    c.fillRect(x0 - 1.5 * u - f.px * 16, y0 - 2 * u, 3 * u, h * 0.2)
    c.strokeStyle = rgba(p.night > 0.5 ? "#c8d2f2" : "#5b5470", 0.7)
    c.lineWidth = 1
    curve(c, made(13) { (i: Double) -> [Double] in return fl(i / 12) })
    c.stroke()
    for i in stride(from: 0.0, to: 17, by: 1) {
      let got7 = fl((i + 0.7) / 17.4)
      let a = got7[0]
      let b = got7[1]
      let fw = 9.5 * u
      let fh = 12 * u
      let s = sin(t * 3 - i * 0.7) * 2.6 * u
      let s2 = sin(t * 3 - i * 0.7 - 0.9) * 3 * u
      c.beginPath()
      c.moveTo(a, b)
      c.lineTo(a + fw, b + 0.4 * u)
      c.quadraticCurveTo(a + fw + s, b + fh * 0.5, a + fw + s2, b + fh)
      c.lineTo(a + s2, b + fh)
      c.quadraticCurveTo(a + s, b + fh * 0.5, a, b)
      c.fillStyle = mix(flags[i % 5], "#26306a", p.night * 0.38)
      c.fill()
    }
    let xs = spread(f.items.len, w * 0.05, w * 0.95, 8)
    f.items.forEachI { (i: Item, j: Double) -> Void in
      let x = xs[j] - f.px * 20
      let y = yF(xs[j]) + (12 + (j * 37 % 22)) * u - f.py * 8
      let s = u * (0.95 + (j * 13 % 5) * 0.05)
      let H = lerp(20, 56, clamp(i.k)) * s
      i.x = x
      i.y = y - H
      i.r = 20 * u
      rhodo(c, x, y, s, i.k, sin(t * 1.2 + j * 0.9) + f.px * 0.5, p, i.hover, p.night)
      if i.pop != 0 {
        glow(c, i.x, i.y, 56 * u * (1.3 - i.pop), "#ffd9e0", i.pop * 0.7)
        for q in stride(from: 0.0, to: 9, by: 1) {
          let a = q / 9 * TAU + j
          let d = (1 - i.pop) * 42 * u
          ell(c, i.x + cos(a) * d, i.y + sin(a) * d + (1 - i.pop) ** 2 * 24 * u, 3 * u, 1.8 * u, a + t)
          c.fillStyle = rgba(p.petal[0], i.pop)
          c.fill()
        }
      }
    }
    if f.fin != 0 {
      for i in stride(from: 0.0, to: 26, by: 1) {
        let q = (i * 0.618) % 1
        let x = ((q * w + t * (12 + i % 5 * 5)) % (w + 40)) - 20
        let y = ((q * 7919 % 1) * h + t * (9 + i % 7 * 2)) % h
        ell(c, x, y + sin(t + i) * 6, 3.4 * u, 2 * u, t * 0.8 + i)
        c.fillStyle = rgba(p.petal[0], 0.75 * f.fin)
        c.fill()
      }
    }
    if p.night > 0.4 { fireflies(c, ff, t, w, h * 0.72, h * 0.95, "#ffe48a", p.night) }
    if tod != "night" {
      let bx = w * 0.4 + sin(t * 0.31) * w * 0.2
      let by = h * 0.78 + sin(t * 0.83) * 16 * u
      let s = abs(sin(t * 9))
      c.save()
      c.translate(bx, by)
      c.rotate(cos(t * 0.31) * 0.4)
      c.fillStyle = "#f08a3c"
      for d in [-1.0, 1.0] {
        ell(c, d * 4 * u * s, -2 * u, 4.4 * u * s + 0.6, 4.4 * u, d * 0.5)
        c.fill()
        ell(c, d * 3 * u * s, 3 * u, 3 * u * s + 0.5, 3 * u, -d * 0.4)
        c.fill()
      }
      c.fillStyle = "#4a2c22"
      ell(c, 0, 0, 0.9 * u, 4.4 * u)
      c.fill()
      c.restore()
    }
  })
})
// ── Small things kept together ──
private final class Darjeeling {
  var draw: (Frame) -> Void
  init(draw: @escaping (Frame) -> Void) {
    self.draw = draw
  }
}
