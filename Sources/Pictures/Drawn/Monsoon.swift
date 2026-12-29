@testable import Core
import Foundation
private final class P {
  var sky: [String]
  var wall: [String]
  var trim: String
  var shut: [String]
  var dark: String
  var floor: [String]
  var water: [String]
  var rain: String
  var leaf: [String]
  var cloud: [String]
  var night: Double
  var lamp: Double
  init(sky: [String], wall: [String], trim: String, shut: [String], dark: String, floor: [String], water: [String], rain: String, leaf: [String], cloud: [String], night: Double, lamp: Double) {
    self.sky = sky
    self.wall = wall
    self.trim = trim
    self.shut = shut
    self.dark = dark
    self.floor = floor
    self.water = water
    self.rain = rain
    self.leaf = leaf
    self.cloud = cloud
    self.night = night
    self.lamp = lamp
  }
}
private let PAL: [String: P] = [
  "morning": P(sky: ["#8fa6b8", "#b9c9d0", "#e3e2d6"], wall: ["#f3d9a4", "#dba96c"], trim: "#fdf3dc", shut: ["#4e9a83", "#35705f"], dark: "#6d5140", floor: ["#b85c46", "#8f4238"], water: ["#b9c8c4", "#6d8f94", "#48707c"], rain: "#ffffff", leaf: ["#4d9b5c", "#77bd68", "#2f7547"], cloud: ["#dfe7ea", "#9fb1bf"], night: 0, lamp: 0.25),
  "noon": P(sky: ["#7d98ad", "#a9c0cc", "#d6e2df"], wall: ["#f8dda0", "#e2b06a"], trim: "#fff8e4", shut: ["#3f9a86", "#2a6f62"], dark: "#75563f", floor: ["#c4644a", "#9a4838"], water: ["#c6d8d6", "#6fa0a4", "#457c86"], rain: "#ffffff", leaf: ["#4aa758", "#80c962", "#2b7d45"], cloud: ["#eef3f3", "#a9bcc6"], night: 0, lamp: 0),
  "evening": P(sky: ["#4b4a72", "#86708f", "#d99f8d"], wall: ["#c9967f", "#94637a"], trim: "#ecc9b0", shut: ["#3a6f72", "#28505c"], dark: "#3d2a42", floor: ["#7d4252", "#573048"], water: ["#c99a98", "#74688c", "#453f68"], rain: "#ffe6d6", leaf: ["#3a7058", "#5a9068", "#264f47"], cloud: ["#a28fa6", "#5f587e"], night: 0.5, lamp: 0.8),
  "night": P(sky: ["#0e1530", "#1c2748", "#33416a"], wall: ["#3f4672", "#2b3158"], trim: "#6b74a6", shut: ["#254a5c", "#193547"], dark: "#141a36", floor: ["#2c2a4c", "#1d1d3a"], water: ["#4b5e92", "#23315c", "#121b3c"], rain: "#cfdcff", leaf: ["#1d4648", "#2c5f58", "#12302f"], cloud: ["#3b4774", "#222b52"], night: 1, lamp: 1)
]
func boat(_ c: C, _ x: Double, _ y: Double, _ s: Double, _ a: Double, _ col: String, _ night: Double) {
  c.save()
  c.translate(x, y)
  c.rotate(a)
  c.scale(s, s)
  let w = mix("#ffffff", "#8796d0", night * 0.5)
  let d = mix("#d3dbe2", "#5a68a4", night * 0.6)
  let T = mix(col, "#5a68a8", night * 0.4)
  c.beginPath()
  c.moveTo(0, -25)
  c.lineTo(-11, -3)
  c.lineTo(0, 0)
  c.closePath()
  c.fillStyle = w
  c.fill()
  c.beginPath()
  c.moveTo(0, -25)
  c.lineTo(11, -3)
  c.lineTo(0, 0)
  c.closePath()
  c.fillStyle = d
  c.fill()
  c.beginPath()
  c.moveTo(-23, -8)
  c.lineTo(0, 0)
  c.lineTo(23, -8)
  c.lineTo(13, 6)
  c.lineTo(-13, 6)
  c.closePath()
  c.fillStyle = T
  c.fill()
  c.beginPath()
  c.moveTo(0, 0)
  c.lineTo(23, -8)
  c.lineTo(13, 6)
  c.lineTo(2, 6)
  c.closePath()
  c.fillStyle = rgba("#26304f", 0.14)
  c.fill()
  c.beginPath()
  c.moveTo(-23, -8)
  c.lineTo(0, 0)
  c.lineTo(-10, 6)
  c.lineTo(-13, 6)
  c.closePath()
  c.fillStyle = rgba("#ffffff", 0.4)
  c.fill()
  c.restore()
}
private let PAPER: [String] = ["#fff4d8", "#ffc9b8", "#bfe3dc", "#ffe08a", "#cfd4ff", "#f6bcd2", "#d7ecb0"]
let monsoon: Scene = Scene(id: "monsoon", name: "Rainy courtyard", place: "Rain in an old North Kolkata courtyard", noun: ["paper boat", "paper boats"], verb: "afloat", finale: "Every boat is sailing. And there is a rainbow.", hue: 205, accent: 178, ink: [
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
  let wl = h * 0.685
  let drops = made(rnd(w / 9)) { (_: Double) -> Drop in return (Drop(x: r() * (w + 200) - 60, y: r() * h, z: 0.4 + r() * 0.6, l: 0.7 + r() * 0.6)) }
  var rings: [Ring] = []
  var wins: [[Double]] = []
  let ry = h * 0.2
  let L0 = k.layer(0, { (c: C) -> Void in sky(c, w, h, p.sky, 0.4) })
  func arch(_ c: C, _ x: Double, _ y: Double, _ W: Double, _ H: Double) {
    c.beginPath()
    c.moveTo(x - W / 2, y)
    c.lineTo(x - W / 2, y - H + W * 0.42)
    c.bezierCurveTo(x - W / 2, y - H + W * 0.1, x - W * 0.2, y - H, x, y - H)
    c.bezierCurveTo(x + W * 0.2, y - H, x + W / 2, y - H + W * 0.1, x + W / 2, y - H + W * 0.42)
    c.lineTo(x + W / 2, y)
    c.closePath()
  }
  let bays = max(7, rnd(w / (122 * u)))
  let bw = w / bays
  let y1 = h * 0.445
  let L1 = k.layer(6, { (c: C) -> Void in
    c.fillStyle = lg(c, 0, ry, 0, wl, p.wall[0], p.wall[1])
    c.fillRect(-60, ry, w + 120, wl - ry + 4)
    let q: () -> Double = rng(4)
    // damp patches and old plaster
    for i in stride(from: 0.0, to: 26, by: 1) {
      let x = q() * w
      let y = ry + q() * (wl - ry)
      let R = (14 + q() * 40) * u
      c.fillStyle = rg0(c, x, y, R, rgba(i % 3 != 0 ? mix(p.wall[1], "#6b4a3a", 0.3) : p.trim, 0.2))
      c.fillRect(x - R, y - R, R * 2, R * 2)
    }
    c.fillStyle = p.trim
    c.fillRect(-60, ry - 5 * u, w + 120, 8 * u)
    c.fillStyle = rgba(p.dark, 0.18)
    c.fillRect(-60, ry + 3 * u, w + 120, 4 * u)
    for x in stride(from: -50.0, to: w + 60, by: 13 * u) {
      c.fillStyle = p.trim
      c.beginPath()
      c.roundRect(x, ry - 21 * u, 5 * u, 16 * u, 2.4 * u)
      c.fill()
    }
    c.fillRect(-60, ry - 24 * u, w + 120, 5 * u)
    for i in stride(from: 0.0, to: bays, by: 1) {
      let x = (i + 0.5) * bw
      // Upper floor: louvred khorkhori shutters
      let W = 46 * u
      let H = 54 * u
      let yb = y1 - 8 * u
      c.fillStyle = p.trim
      arch(c, x, yb + 3 * u, W + 12 * u, H + 9 * u)
      c.fill()
      let open = i % 3 == 1
      c.fillStyle = open && p.lamp > 0.2 ? lg(c, 0, yb - H, 0, yb, "#ffd98f", "#f2a95c") : p.dark
      arch(c, x, yb, W, H)
      c.fill()
      if open { wins.push([x, yb - H * 0.45]) }
      for s in [-1.0, 1.0] {
        let a: Double = open ? (s < 0 ? x - W / 2 - 15 * u : x + W / 2 - 1 * u) : (s < 0 ? x - W / 2 : x)
        let ww: Double = open ? 16 * u : W / 2
        c.save()
        if !open {
          arch(c, x, yb, W, H)
          c.clip()
        }
        c.fillStyle = lg(c, a, 0, a + ww, 0, p.shut[0], p.shut[1])
        c.fillRect(a, yb - H + (open ? 8 * u : 0.0), ww, H)
        c.strokeStyle = rgba(p.shut[1], 0.9)
        c.lineWidth = u
        for y in stride(from: yb - H + 11 * u, to: yb - 3 * u, by: 4 * u) {
          c.beginPath()
          c.moveTo(a + 2.5 * u, y)
          c.lineTo(a + ww - 2.5 * u, y)
          c.stroke()
        }
        c.strokeStyle = rgba("#ffffff", 0.16)
        c.strokeRect(a + 1, yb - H + (open ? 8 * u : 0.0), ww - 2, H)
        c.restore()
      }
      // Ground floor: arches
      let A = 86 * u
      let G = 72 * u
      c.fillStyle = p.trim
      arch(c, x, wl, A + 12 * u, G + 9 * u)
      c.fill()
      c.fillStyle = lg(c, 0, wl - G, 0, wl, mix(p.dark, p.wall[1], 0.12), mix(p.dark, p.wall[1], 0.42))
      arch(c, x, wl, A, G)
      c.fill()
      c.save()
      arch(c, x, wl, A, G)
      c.clip()
      c.fillStyle = lg(c, 0, wl - 14 * u, 0, wl, p.floor[0], p.floor[1])
      c.fillRect(x - A, wl - 13 * u, A * 2, 14 * u)
      if i % 2 != 0 {
        c.fillStyle = rgba(p.shut[1], 0.9)
        rr(c, x - 15 * u, wl - 56 * u, 30 * u, 44 * u, 2)
        c.fill()
        c.fillStyle = rgba("#000000", 0.2)
        c.fillRect(x - 0.8 * u, wl - 56 * u, 1.6 * u, 44 * u)
      }
      c.restore()
      c.fillStyle = lg(c, (i) * bw - 9 * u, 0, i * bw + 9 * u, 0, p.trim, mix(p.trim, p.wall[1], 0.5))
      c.fillRect(i * bw - 7.5 * u, wl - G + 8 * u, 15 * u, G - 8 * u)
      rr(c, i * bw - 12 * u, wl - G + 2 * u, 24 * u, 8 * u, 2)
      c.fill()
      rr(c, i * bw - 11 * u, wl - 8 * u, 22 * u, 8 * u, 2)
      c.fill()
    }
    // Cast-iron balcony
    c.fillStyle = p.trim
    c.fillRect(-60, y1 + 3 * u, w + 120, 6 * u)
    c.fillStyle = rgba(p.dark, 0.25)
    c.fillRect(-60, y1 + 9 * u, w + 120, 3.5 * u)
    c.strokeStyle = mix(p.shut[1], "#1c2430", 0.45)
    c.lineWidth = 1.2 * u
    c.beginPath()
    c.moveTo(-60, y1 - 17 * u)
    c.lineTo(w + 60, y1 - 17 * u)
    for x in stride(from: -50.0, to: w + 60, by: 11 * u) {
      c.moveTo(x, y1 + 3 * u)
      c.lineTo(x, y1 - 17 * u)
      c.moveTo(x + 8 * u, y1 - 7 * u)
      c.arc(x + 5.5 * u, y1 - 7 * u, 2.8 * u, 0, TAU)
    }
    c.stroke()
    // A sari left out to dry, and the cat who doesn't care
    let sx = w * 0.29
    for (a, col, b) in [(0.0, "#e0476b", "#ffd36b"), (48.0, "#f6f0e4", "#d8323f"), (92.0, "#3f8fa5", "#f8e3b0")] {
      c.beginPath()
      c.moveTo(sx + a * u, y1 - 18 * u)
      c.lineTo(sx + (a + 34) * u, y1 - 18 * u)
      c.quadraticCurveTo(sx + (a + 37) * u, y1 + 8 * u, sx + (a + 32) * u, y1 + 36 * u)
      c.quadraticCurveTo(sx + (a + 16) * u, y1 + 30 * u, sx + (a + 1) * u, y1 + 37 * u)
      c.quadraticCurveTo(sx + (a - 3) * u, y1 + 8 * u, sx + a * u, y1 - 18 * u)
      c.fillStyle = mix(col, "#262f5e", p.night * 0.55)
      c.fill()
      c.strokeStyle = mix(b, "#262f5e", p.night * 0.5)
      c.lineWidth = 3 * u
      c.beginPath()
      c.moveTo(sx + (a + 32) * u, y1 + 32 * u)
      c.quadraticCurveTo(sx + (a + 16) * u, y1 + 26 * u, sx + (a + 1) * u, y1 + 33 * u)
      c.stroke()
    }
  })
  let cx = w * 0.587
  let W = k.layer(3, { (c: C) -> Void in
    c.fillStyle = lg(c, 0, wl, 0, h, stop(nil, p.water[0]), stop(0.4, p.water[1]), stop(nil, p.water[2]))
    c.fillRect(-60, wl, w + 120, h)
    c.fillStyle = rgba(p.floor[0], 0.2)
    c.fillRect(-60, wl, w + 120, h)
    c.save()
    c.globalAlpha = 0.22
    for i in stride(from: 0.0, to: bays, by: 1) {
      let x = (i + 0.5) * bw
      c.fillStyle = p.dark
      c.save()
      c.translate(0, wl * 2)
      c.scale(1, -1)
      arch(c, x, wl, 86 * u, 66 * u)
      c.fill()
      c.restore()
      c.fillStyle = p.trim
      c.fillRect(i * bw - 7 * u, wl, 14 * u, 60 * u)
    }
    c.restore()
    c.fillStyle = lg(c, 0, wl, 0, wl + 10 * u, rgba(p.dark, 0.4), rgba(p.dark, 0))
    c.fillRect(-60, wl, w + 120, 10 * u)
  })
  let T = k.layer(9, { (c: C) -> Void in
    let y = wl + 24 * u
    let pot = mix("#c8674a", "#3a2c58", p.night * 0.55)
    let lip = mix("#e08a66", "#4a3a68", p.night * 0.5)
    c.fillStyle = rgba(p.dark, 0.25)
    ell(c, cx, y + 2 * u, 36 * u, 5 * u)
    c.fill()
    func frond(_ a: Double, _ l: Double, _ col: String) {
      let sx = cx
      let sy = y - 42 * u
      let ex = sx + cos(a) * l
      let ey = sy + sin(a) * l + l * 0.16
      let qx = sx + cos(a) * l * 0.5
      let qy = sy + sin(a) * l * 0.95
      c.strokeStyle = col
      c.lineCap = "round"
      c.lineWidth = 1.8 * u
      c.beginPath()
      c.moveTo(sx, sy)
      c.quadraticCurveTo(qx, qy, ex, ey)
      c.stroke()
      for i in stride(from: 3.0, to: 15, by: 1) {
        let e = i / 15
        let v = 1 - e
        let bx = v * v * sx + 2 * v * e * qx + e * e * ex
        let by = v * v * sy + 2 * v * e * qy + e * e * ey
        let d = atan2(2 * v * (qy - sy) + 2 * e * (ey - qy), 2 * v * (qx - sx) + 2 * e * (ex - qx))
        let n = 17 * u * sin(Double.pi * (0.2 + e * 0.72))
        for s in [-1.0, 1.0] {
          ell(c, bx + cos(d + s * 0.85) * n * 0.6, by + sin(d + s * 0.85) * n * 0.6, n * 0.66, 2.1 * u, d + s * 0.85)
          c.fillStyle = col
          c.fill()
        }
      }
    }
    for q2 in [[-2.75, 58.0, 1.0], [-0.4, 60.0, 1.0], [-2.3, 70.0, 0.0], [-0.85, 72.0, 0.0], [-1.9, 78.0, 2.0], [-1.25, 80.0, 2.0], [-1.57, 84.0, 1.0]] {
      let a = q2[0]
      let l = q2[1]
      let i = q2[2]
      frond(a, l * u, p.leaf[i])
    }
    c.fillStyle = lg(c, cx - 26 * u, 0, cx + 26 * u, 0, lip, pot)
    c.beginPath()
    c.moveTo(cx - 26 * u, y - 42 * u)
    c.lineTo(cx + 26 * u, y - 42 * u)
    c.lineTo(cx + 19 * u, y)
    c.lineTo(cx - 19 * u, y)
    c.fill()
    c.fillStyle = lip
    rr(c, cx - 30 * u, y - 47 * u, 60 * u, 10 * u, 3 * u)
    c.fill()
  })
  let L4 = k.layer(20, { (c: C) -> Void in
    func leaf(_ x: Double, _ y: Double, _ l: Double, _ a: Double, _ col: String) {
      c.save()
      c.translate(x, y)
      c.rotate(a)
      c.beginPath()
      c.moveTo(0, 0)
      c.bezierCurveTo(l * 0.2, -l * 0.2, l * 0.72, -l * 0.22, l, l * 0.06)
      c.bezierCurveTo(l * 0.7, l * 0.16, l * 0.25, l * 0.17, 0, 0)
      c.fillStyle = lg(c, 0, -l * 0.2, 0, l * 0.16, mix(col, "#e8ffb8", p.night != 0 ? 0.06 : 0.22), col)
      c.fill()
      c.strokeStyle = rgba(p.leaf[1], 0.65)
      c.lineWidth = 1.5 * u
      c.beginPath()
      c.moveTo(0, 0)
      c.quadraticCurveTo(l * 0.5, -l * 0.05, l * 0.97, l * 0.05)
      c.stroke()
      c.lineWidth = 0.7 * u
      for i in stride(from: 1.0, to: 12, by: 1) {
        let e = i / 12
        c.beginPath()
        c.moveTo(l * e, -l * 0.035 * sin(e * 3))
        c.lineTo(l * (e + 0.05), -l * 0.17 * sin(e * 2.9))
        c.moveTo(l * e, -l * 0.035 * sin(e * 3))
        c.lineTo(l * (e + 0.05), l * 0.115 * sin(e * 2.9))
        c.stroke()
      }
      c.restore()
    }
    let q: () -> Double = rng(6)
    for q3 in [[w + 6 * u, -1.0], [-8 * u, 1.0]] {
      let x = q3[0]
      let s = q3[1]
      for i in stride(from: 0.0, to: 6, by: 1) {
        let a = -Double.pi / 2 + s * (0.12 + i * 0.24)
        leaf(x, h + 16 * u, (124 + q() * 46 - i * 9) * u * (s > 0 ? 0.76 : 1.0), a, p.leaf[i % 3])
      }
    }
  })
  let cl = [0.0, 1.0, 2.0, 3.0].map { (i: Double) -> Drift in return (Drift(img: cloud(80 + i, 320, p.cloud[0], p.cloud[1], 0.72), w: (290 + i * 40) * u, x: w * (i * 0.29), y: -h * 0.13, v: 5 + i, a: 0.85)) }
  var flash = 0.0
  var nextF = 9.0
  return Runtime(draw: { (f: Frame) -> Void in
    let c = f.c
    let t = f.t
    let dt = f.dt
    let heavy = 1 - f.fin * 0.75
    blit(f, L0)
    drawDrift(c, cl, t, w, -f.px)
    if f.fin != 0 && p.night < 0.7 {
      let R = w * 0.4
      c.save()
      c.globalAlpha = 0.42 * f.fin
      ["#ff6b6b", "#ffa94d", "#ffe066", "#69db7c", "#4dabf7", "#7a6ff0"].forEachI { (q: String, i: Double) -> Void in
        c.strokeStyle = q
        c.lineWidth = 6 * u
        c.beginPath()
        c.arc(w * 0.66, h * 0.2 + R - 60 * u, R - i * 6 * u, Double.pi * 1.1, Double.pi * 1.9)
        c.stroke()
      }
      c.restore()
    }
    if tod == "night" && dt != 0 {
      nextF -= dt
      if nextF < 0 {
        flash = 1
        nextF = 14 + chance() * 14
      }
    }
    if flash > 0 {
      flash -= dt * 0.9
      c.fillStyle = rgba("#aab8ff", 0.2 * max(0, sin(flash * Double.pi)))
      c.fillRect(0, 0, w, ry + 4)
    }
    blit(f, W)
    blit(f, L1)
    if p.lamp > 0.2 {
      for q4 in wins {
        let x = q4[0]
        let y = q4[1]
        glow(c, x - f.px * 6, y - f.py * 2, 60 * u, "#ffb861", 0.42 * p.lamp * (0.95 + 0.05 * sin(t * 3 + x)))
      }
    }
    // The cat on the balcony
    let kx = w * 0.755 - f.px * 6
    let ky = y1 - 17 * u - f.py * 2
    let cc = mix("#f0953f", "#2b2f58", p.night * 0.6)
    c.fillStyle = cc
    ell(c, kx, ky - 5 * u, 11 * u, 5.4 * u)
    c.fill()
    circle(c, kx + 11 * u, ky - 9 * u, 4.7 * u)
    c.fill()
    for s in [-1.0, 1.0] {
      c.beginPath()
      c.moveTo(kx + (11 + s * 4) * u, ky - 10 * u)
      c.lineTo(kx + (11 + s * 3.4) * u, ky - 16.5 * u)
      c.lineTo(kx + (11 + s * 0.4) * u, ky - 13 * u)
      c.fill()
    }
    c.strokeStyle = cc
    c.lineWidth = 2.6 * u
    c.lineCap = "round"
    c.beginPath()
    c.moveTo(kx - 10 * u, ky - 3 * u)
    c.quadraticCurveTo(kx - 17 * u, ky + 4 * u, kx - (12 + 3 * sin(t * 1.3)) * u, ky + 14 * u)
    c.stroke()
    c.strokeStyle = rgba("#2a1c1c", 0.8)
    c.lineWidth = 0.8 * u
    for s in [-1.0, 1.0] {
      c.beginPath()
      c.arc(kx + (11 + s * 1.9) * u, ky - 9.4 * u, 1.1 * u, 0, Double.pi)
      c.stroke()
    }
    blit(f, T)
    // Rings where rain lands
    if dt != 0 {
      let n = 2.4 * heavy
      for i in stride(from: 0.0, to: n, by: 1) {
        if chance() < 0.6 && rings.len < 90 {
          let q = chance()
          rings.push(Ring(x: chance() * w, y: lerp(wl + 5 * u, h, q), a: 0, s: 0.45 + q * 0.75))
        }
      }
    }
    c.lineWidth = 0.9 * u
    for q in rings {
      q.a += dt * 1.7
      let e = q.a
      if e < 1 {
        c.strokeStyle = rgba(p.rain, 0.5 * (1 - e))
        ell(c, q.x, q.y, (2 + 15 * e) * q.s * u, (0.7 + 4.6 * e) * q.s * u)
        c.stroke()
        if e < 0.25 {
          c.fillStyle = rgba(p.rain, 0.7)
          circle(c, q.x, q.y - e * 24 * q.s * u, 1 * u)
          c.fill()
        }
      }
    }
    for i in stride(from: rings.len - 1, through: 0, by: -1) { if rings[i].a >= 1 { rings.splice(i, 1) } }
    let n = f.items.len
    let xs = spread(n, w * 0.07, w * 0.94, 17)
    let order = (f.items.mapI { (i: Item, j: Double) -> Order in return (Order(i: i, j: j, y: h * (0.795 + 0.125 * ((j * 0.618) % 1)))) }).sortBy { (a: Order, b: Order) -> Double in return a.y - b.y }
    for q5 in order {
      let i = q5.i
      let j = q5.j
      let y = q5.y
      let q = clamp(i.k)
      let bob = sin(t * 1.5 + j * 1.8) * 1.7 * u
      let a = sin(t * 1.1 + j * 2.2) * 0.07
      let S = lerp(0.62, 1.12, (y / h - 0.79) / 0.13) * u * (1 + i.hover * 0.08)
      let sail = f.fin * sin(t * 0.3 + j) * 12 * u
      let x = xs[j] + sin(t * 0.21 + j * 1.4) * 8 * u + sail - f.px * 12
      i.r = 24 * u
      if q < 0.03 {
        i.x = x
        i.y = y - 3 * u
        c.save()
        c.translate(x, y + bob * 0.5)
        c.rotate(a * 0.6 + (j % 2 != 0 ? 0.16 : -0.14))
        c.fillStyle = rgba(p.dark, 0.16)
        c.fillRect(-9 * S, -4.4 * S, 20 * S, 11 * S)
        c.fillStyle = mix(PAPER[j % 7], "#6b78b4", p.night * 0.6)
        c.globalAlpha = 0.85
        c.beginPath()
        c.moveTo(-12 * S, -5 * S)
        c.lineTo(9 * S, -7 * S)
        c.lineTo(12 * S, 4 * S)
        c.lineTo(-9 * S, 6 * S)
        c.closePath()
        c.fill()
        c.strokeStyle = rgba(p.dark, 0.25)
        c.lineWidth = 0.8 * u
        c.beginPath()
        c.moveTo(-1.5 * S, -6 * S)
        c.lineTo(1.5 * S, 5 * S)
        c.stroke()
        c.restore()
        continue
      }
      let drop = (1 - q) * -46 * u
      c.save()
      c.globalAlpha = 0.22 * q
      c.translate(x, y + 7 * S)
      c.scale(1, -0.6)
      boat(c, 0, 0, S, -a, PAPER[j % 7], p.night)
      c.restore()
      c.fillStyle = rgba(p.dark, 0.16 * q)
      ell(c, x, y + 6.5 * S, 20 * S, 3 * S)
      c.fill()
      boat(c, x, y + bob + drop, S * lerp(0.7, 1, q), a + (1 - q) * 0.5, PAPER[j % 7], p.night)
      i.x = x
      i.y = y - 6 * S
      if p.night > 0.4 { glow(c, x, y - 4 * S, 40 * u, "#ffd9a0", 0.2 * q * p.night) }
      if i.pop > 0.985 && dt != 0 { rings.push(Ring(x: x, y: y + 5 * u, a: 0, s: 2.6), Ring(x: x, y: y + 5 * u, a: -0.25, s: 3.4)) }
    }
    // Rain
    c.lineCap = "round"
    for d in drops {
      if dt != 0 {
        d.y += (560 + 420 * d.z) * u * dt
        d.x -= 74 * u * d.z * dt
        if d.y > h * (0.62 + d.z * 0.42) {
          d.y = -20 - chance() * 60
          d.x = chance() * (w + 160)
        }
      }
      c.strokeStyle = rgba(p.rain, (0.12 + 0.24 * d.z) * heavy)
      c.lineWidth = (0.6 + 0.8 * d.z) * u
      c.beginPath()
      c.moveTo(d.x, d.y)
      c.lineTo(d.x + 2.1 * u * d.l, d.y - 16 * u * d.l * (0.6 + d.z))
      c.stroke()
    }
    blit(f, L4)
    for i in stride(from: 0.0, to: 5, by: 1) {
      let q = (t * 0.42 + i * 0.23) % 1
      let x = w - (40 + i * 30) * u - f.px * 20
      let y0 = h * (0.56 + 0.07 * (i % 3))
      if q > 0.45 {
        c.fillStyle = rgba(p.rain, 0.75)
        ell(c, x, y0 + (q - 0.45) ** 2 * h * 1.3, 1.3 * u, 2.1 * u)
        c.fill()
      }
    }
  }, click: { (x: Double, y: Double) -> Void in if y > wl { rings.push(Ring(x: x, y: y, a: 0, s: 2.4)) } })
})
private func rg0(_ c: C, _ x: Double, _ y: Double, _ R: Double, _ col: String) -> Gradient {
  let g = c.createRadialGradient(x, y, 0, x, y, R)
  g.addColorStop(0, col)
  g.addColorStop(1, col.replace(rx(#"[\d.]+\)$"#), "0)"))
  return g
}
// ── Small things kept together ──
private final class Monsoon {
  var click: (Double, Double) -> Void
  var draw: (Frame) -> Void
  init(click: @escaping (Double, Double) -> Void, draw: @escaping (Frame) -> Void) {
    self.click = click
    self.draw = draw
  }
}
private final class Drop {
  var x: Double
  var y: Double
  var z: Double
  var l: Double
  init(x: Double, y: Double, z: Double, l: Double) {
    self.x = x
    self.y = y
    self.z = z
    self.l = l
  }
}
private final class Ring {
  var x: Double
  var y: Double
  var a: Double
  var s: Double
  init(x: Double, y: Double, a: Double, s: Double) {
    self.x = x
    self.y = y
    self.a = a
    self.s = s
  }
}
private final class Order {
  var i: Item
  var j: Double
  var y: Double
  init(i: Item, j: Double, y: Double) {
    self.i = i
    self.j = j
    self.y = y
  }
}
