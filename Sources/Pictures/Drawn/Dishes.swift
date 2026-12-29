@testable import Core
import Foundation
// Every kind of dish, painted from above. Each one is drawn round the middle and is about 400 from the middle to the edge.
private let GOLD: [String] = ["#eab04a", "#f1c266", "#dc9a35", "#f4d08a"]
final class Plating {
  var g: Brush
  var name: String
  var `in`: [String]
  var ware: Ware
  var pot: String
  var sauce: String
  init(g: Brush, name: String, in: [String], ware: Ware, pot: String, sauce: String) {
    self.g = g
    self.name = name
    self.`in` = `in`
    self.ware = ware
    self.pot = pot
    self.sauce = sauce
  }
}
typealias Cook = (Plating) -> Void
private let HIDDEN: [String] = ["garlic", "ginger", "onion", "oil", "flour", "milk", "butter", "rice", "honey", "spice", "bread"]
private func has(_ S: Plating, _ x: String) -> Bool { S.`in`.contains(x) }
private func n(_ S: Plating, _ r: Rx) -> Bool { r.test(S.name.toLowerCase()) }
/// Puts what's in the recipe into the dish: big pieces first, then the small things sprinkled on.
private func pieces(_ S: Plating, _ R: Double, _ o: ThingBit = ThingBit()) {
  let g = S.g
  let skip = o.skip ?? HIDDEN
  let k = o.k ?? 1
  let more = o.more ?? 1
  let l = (S.`in`.filter { (x: String) -> Bool in return FOOD[x] != nil && (FOOD[x]!.many ?? 0) != 0 && !skip.contains(x) }).slice(0, o.max ?? 5)
  let use: [String] = l.some { (x: String) -> Bool in return FOOD[x]!.dust != true } ? l : (l + (((o.or ?? [])).filter { (x: String) -> Bool in return !l.contains(x) }))
  var big = use.filter { (x: String) -> Bool in return FOOD[x]!.dust != true }
  let share: Double = big.len > 3 ? 0.65 : big.len == 1 ? 1.35 : 1.0
  var spots: [[Double]] = []
  for x in big.sortBy { (a: String, b: String) -> Double in return or((FOOD[b]!.size ?? Double.nan) - (FOOD[a]!.size ?? Double.nan), 0) } {
    let f = FOOD[x]!
    let size = (f.size ?? 1) * k
    let many = max(1, rnd(f.many! * share * more * (R / 280) ** 2))
    let small = f.many! > 13
    let at = g.strew(many, R - 34 * size, small ? 24 * size : 74 * size, small ? [] : spots)
    if !small { spots.push(all: at) }
    for q1 in at {
      let u = q1[0]
      let v = q1[1]
      g.at(u, v, size * g.n(0.88, 1.1), x == "paneer" || x == "egg" ? g.n(-0.6, 0.6) : g.n(0, TAU), { () -> Void in
        f.bit(g)
        if !(o.sunk ?? "").isEmpty && !small && g.r() < 0.75 { g.wax(g.arc(34, g.n(0, 6), g.n(7, 9)), o.sunk!, 20, WaxLook(dry: 0.4, a: 0.62, m: 5)) }
      })
    }
  }
  for x in use.filter { (x: String) -> Bool in return FOOD[x]!.dust == true && x != "leaf" } {
    for q2 in g.strew(rnd(FOOD[x]!.many! * more), R - 30, 60) {
      let u = q2[0]
      let v = q2[1]
      g.at(u, v, (FOOD[x]!.size ?? 1) * k, g.n(0, TAU), { () -> Void in FOOD[x]!.bit(g) })
    }
  }
}
private func herbs(_ S: Plating, _ R: Double, _ many: Double = 34, _ leaves: Double? = nil) {
  let leaves = leaves ?? (has(S, "leaf") ? 4.0 : 0.0)
  let g = S.g
  flecks(g, g.strew(many, R, 15))
  for q3 in g.strew(leaves, R * 0.7, 80) {
    let x = q3[0]
    let y = q3[1]
    g.at(x, y, g.n(0.75, 1), g.n(0, TAU), { () -> Void in leaf(g, g.pick(["#3f8a44", "#2f7a3a", "#5a9d4a"])) })
  }
}
// ── What dishes are made of ──
/// Rice is thousands of small strokes.
private func rice(_ g: Brush, _ R: Double, _ cols: [String], _ many: Double = 1500) {
  func spots(_ n: Double, _ r: Double) -> [[Double]] {
    return made(n) { (_: Double) -> [Double] in
      let a = g.r() * TAU
      let d = sqrt(g.r()) * r
      return [cos(a) * d, sin(a) * d]
    }
  }
  g.dabs(spots(many * 0.5, R), cols.map { (c: String) -> String in return tint2(c, -20) }, 19, 8)
  g.dabs(spots(many * 0.8, R), cols, 18, 7)
  g.dabs(spots(many * 0.25, R * 0.97), [tint2(cols[0], 45)], 15, 5)
}
/// Long noodles in loose swirls, each with its own outline.
private func strands(_ g: Brush, _ R: Double, _ col: String, _ line: String, _ w: Double = 15, _ many: Double = 1) {
  func loop(_ x: Double, _ y: Double, _ r: Double, _ turns: Double) -> [[Double]] {
    let a = g.n(0, TAU)
    let way: Double = g.r() < 0.5 ? -1.0 : 1.0
    let sq = g.n(0.62, 1)
    let tilt = g.n(0, 3)
    var p: [[Double]] = []
    for i in stride(from: 0.0, through: turns * 9, by: 1) {
      let t = a + way * i / 9 * TAU
      let d = r * (1 - 0.62 * i / (turns * 9)) + g.n(-5, 5)
      let u = cos(t) * d
      let v = sin(t) * d * sq
      p.push([x + u * cos(tilt) - v * sin(tilt), y + u * sin(tilt) + v * cos(tilt)])
    }
    return p
  }
  func lay(_ p: [[Double]]) {
    let c = tint2(col, g.n(-8, 16))
    g.wax(p, line, w + 6, WaxLook(dry: 0.03, v: 4, m: 4))
    g.wax(p, c, w, WaxLook(dry: 0.06, v: 5, m: 5))
    g.wax(p.map { (p0: [Double]) -> [Double] in
      let a = p0[0]
      let b = p0[1]
      return [a - w * 0.14, b - w * 0.14]
    }, tint2(col, 50), w * 0.24, WaxLook(dry: 0.5, a: 0.7, m: 1))
  }
  for i in stride(from: 0.0, to: 15 * many, by: 1) {
    let a = i / (15 * many) * TAU + g.n(-0.2, 0.2)
    let d = R * g.n(0.55, 0.72)
    lay(loop(cos(a) * d, sin(a) * d, R * g.n(0.24, 0.34), g.n(1, 1.7)))
  }
  for i in stride(from: 0.0, to: 12 * many, by: 1) {
    let got4 = g.strew(1, R * 0.52, 0)[0]
    let x = got4[0]
    let y = got4[1]
    lay(loop(x, y, R * g.n(0.24, 0.4), g.n(1.1, 2.1)))
  }
  for i in stride(from: 0.0, to: 5 * many, by: 1) {
    let a = g.n(0, TAU)
    let b = a + g.n(1.6, 2.6)
    let d = R * 0.86
    lay([[cos(a) * d, sin(a) * d], [cos((a + b) / 2) * R * g.n(0, 0.5), sin((a + b) / 2) * R * g.n(0, 0.5)], [cos(b) * d, sin(b) * d]])
  }
}
/// Thick sauce spooned over, lumpy and shiny.
private func splat(_ g: Brush, _ R: Double, _ col: String, _ x: Double = 0, _ y: Double = 0, _ lumps: Double = 11) {
  let p = g.shape(made(16) { (i: Double) -> [Double] in
    let a = i / 16 * TAU
    let d = R * g.n(0.74, 1.1)
    return [x + cos(a) * d, y + sin(a) * d]
  })
  g.drop(p, 5, 7, 0.24)
  g.body(p, col, R, BodyLook(n: 26, v: 9, w: 0.17, x: x, y: y))
  for q5 in g.strew(lumps, R * 0.72, R * 0.24) {
    let u = q5[0]
    let v = q5[1]
    let r = R * g.n(0.1, 0.17)
    let q = g.blob(r, r * 0.85, 0.12, x + u, y + v)
    g.body(q, tint2(col, g.n(-14, 14)), r, BodyLook(n: 4, x: x + u, y: y + v))
    g.shade(q, tint2(col, -30), -4, -5, 0.4)
    g.wax([[x + u - r * 0.4, y + v - r * 0.35], [x + u + r * 0.2, y + v - r * 0.45]], tint2(col, 48), 5, WaxLook(a: 0.75, m: 2))
  }
}
/// The top of a gravy or a soup: swirled strokes, and drops of oil.
private func gravy(_ g: Brush, _ R: Double, _ col: String, _ oil: String? = nil, _ cream: Bool = false) {
  let oil = oil ?? tint2(col, -22)
  for i in stride(from: 0.0, to: 46, by: 1) {
    let a = g.n(0, TAU)
    let d = R * sqrt(g.r()) * 0.98
    g.wax(g.arc(d, a, a + g.n(0.5, 1.3)), tint2(col, g.n(-11, 13)), g.n(12, 30), WaxLook(dry: 0.5, a: 0.5, m: 4))
  }
  for q6 in g.strew(24, R * 0.95, 26) {
    let x = q6[0]
    let y = q6[1]
    let r = g.n(5, 14)
    g.c.fillStyle = tint(oil, 0, 0, 0.6)
    g.c.fill(g.blob(r, r * 0.8, 0.12, x, y))
    g.wax([[x - r * 0.5, y - r * 0.4], [x, y - r * 0.6]], tint2(col, 55), 3, WaxLook(a: 0.8, m: 1))
  }
  if cream {
    let a = g.n(0, TAU)
    let p: [[Double]] = made(24) { (i: Double) -> [Double] in
      let t = a + i / 24 * TAU * 2.1
      let d = R * (0.12 + i / 24 * 0.62)
      return [cos(t) * d, sin(t) * d]
    }
    g.wax(p, "#fff4dc", 13, WaxLook(dry: 0.2, a: 0.92))
  }
}
private func sesame(_ g: Brush, _ l: [[Double]]) { g.dabs(l, ["#fdf0cf", "#f3dba4"], 11, 6) }
/// Something round and baked or fried: brown at the edge, paler on top.
private func bun(_ g: Brush, _ r: Double, _ col: String, _ ry: Double? = nil, _ rough: Double = 0.03) -> Path2D {
  let ry = ry ?? r
  let p = g.blob(r, ry, rough)
  g.drop(p, r * 0.07 + 4, r * 0.09 + 5, 0.26)
  g.body(p, tint2(col, -22), r, BodyLook(n: 14, v: 7))
  let q = g.blob(r * 0.9, ry * 0.9, rough, -r * 0.025, -r * 0.03)
  g.body(q, col, r * 0.85, BodyLook(n: 22, v: 7, w: 0.15))
  g.wax(g.arc(r * 0.62, 3.3, 4.9, 0, 0, ry * 0.62), tint2(col, 45), r * 0.1, WaxLook(dry: 0.5, a: 0.6))
  return p
}
private func crumbs(_ g: Brush, _ col: String, _ R: Double, _ many: Double = 26) {
  for q7 in g.strew(many, R, 20) {
    let x = q7[0]
    let y = q7[1]
    g.fill(g.blob(g.n(2.5, 7), g.n(2.5, 6), 0.2, x, y), tint(col, g.n(-9, 9)))
  }
}
private func dip(_ g: Brush, _ col: String, _ seeds: String? = nil) {
  bowlOf(g, "#fbf6ea", col, g.pick(["#3a6ea5", "#b8362c", "#2f7a5a"]), { () -> Void in
    g.wax([[-30.0, 6.0], [-8.0, -18.0], [18.0, -4.0], [6.0, 18.0], [-12.0, 8.0]], tint2(col, 26), 11, WaxLook(a: 0.6))
    if !(seeds ?? "").isEmpty { g.dabs(g.strew(24, 48, 8), [seeds!], 7, 4) }
  })
}
private func chip(_ g: Brush, _ l: Double, _ w: Double, _ col: String) {
  let p = g.slab([[-l, -w], [l, -w * 0.9], [l + 2, w], [-l, w * 0.95]], 2.5)
  g.drop(p, 5, 7, 0.24)
  g.body(p, col, l, BodyLook(dir: 0, n: 8, w: 0.12))
  g.wax([[-l * 0.8, -w * 0.4], [l * 0.7, -w * 0.45]], tint2(col, 45), w * 0.4, WaxLook(a: 0.8, m: 2))
  for s in [-1.0, 1.0] { g.wax([[s * l * 0.94, -w * 0.7], [s * l * 0.95, w * 0.7]], "#b9722a", w * 0.42, WaxLook(a: 0.75, m: 2)) }
}
private func fries(_ g: Brush, _ R: Double, _ many: Double = 34) {
  for q8 in g.strew(many, R, R * 0.17).entries() {
    let i = q8.0
    let x = q8.1[0]
    let y = q8.1[1]
    g.at(x, y, 1, g.n(0, 3.1), { () -> Void in chip(g, g.n(70, 105), 13, GOLD[i % 4]) })
  }
}
/// Whipped cream or icing, piped from the outside in.
private func swirl(_ g: Brush, _ r: Double, _ col: String) {
  for q9 in [[0.72, 0.42], [0.42, 0.4], [0.12, 0.34]] {
    let d = q9[0]
    let k = q9[1]
    let m = max(3, rnd(d * 13))
    for i in stride(from: 0.0, to: m, by: 1) {
      let a = i / m * TAU + d * 3
      let x = cos(a) * r * d
      let y = sin(a) * r * d
      let q = g.blob(r * k * 0.72, r * k * 0.6, 0.06, x, y)
      g.body(q, tint2(col, g.n(-4, 12)), r * k * 0.6, BodyLook(n: 4, v: 4, x: x, y: y))
      g.shade(q, tint2(col, -34), -r * 0.05, -r * 0.05, 0.35)
    }
  }
}
private func sprinkles(_ g: Brush, _ l: [[Double]]) { g.dabs(l, ["#e2574c", "#3f8fb5", "#f4c542", "#5aa35a", "#f7f2e4"], 15, 6) }
/// What goes on top. Fruit and nuts before chocolate, which doesn't show up on chocolate.
private func topOf(_ S: Plating, _ l: [String]) -> String? {
  return S.`in`.find { (x: String) -> Bool in return x != "chocolate" && l.contains(x) } ?? (l.contains("chocolate") && S.`in`.contains("chocolate") && S.sauce != "#5b3322" ? "chocolate" : nil)
}
private let SWEET: [String] = ["strawberry", "blueberry", "mango", "banana", "apple", "nut", "chocolate", "coconut", "orange", "pomegranate", "peanut"]
private func grains(_ S: Plating) -> [String] {
  return n(S, rx(#"schez|szech|tomato|chilli|mexican|jollof"#)) ? ["#e8913f", "#d9682f", "#f0b25a"] : n(S, rx(#"paella|biry|lemon|khich|risotto|tehri|saffron|turmeric|polao"#)) || has(S, "seafood") ? ["#f2b632", "#f7cc5a", "#e39a22", "#fbe3a0"] : n(S, rx(#"egg|fried|soy"#)) ? ["#ecc98a", "#f6e0b0", "#d9a860"] : ["#fbf4df", "#f3e4bd", "#fffdf3", "#e9d3a0"]
}
// ── The dishes ──
let PAINT: [String: (Plating) -> Void] = [
  "pasta": { (S: Plating) -> Void in
    let g = S.g
    plate(g, S.ware)
    let R = 288.0
    let pale = tint2(S.sauce, -30)
    let tubes = n(S, rx(#"penne|macaroni|\bmac\b|rigatoni|ravioli|gnocchi|fusilli|lasagn|shell"#))
    if n(S, rx(#"lasagn"#)) {
      g.at(0, 0, 1, g.n(-0.4, 0.4), { () -> Void in
        let p = g.slab([[-190.0, -170.0], [180.0, -180.0], [196.0, 170.0], [-184.0, 184.0]], 10)
        g.drop(p, 14, 18, 0.3)
        g.body(p, "#e9b04a", 190, BodyLook(n: 40, v: 10, w: 0.12))
        g.within(p, { () -> Void in
          for q10 in g.strew(9, 190, 80) {
            let x = q10[0]
            let y = q10[1]
            splat(g, g.n(36, 60), "#c43a22", x, y, 4)
          }
          for q11 in g.strew(12, 200, 60) {
            let x = q11[0]
            let y = q11[1]
            g.body(g.blob(g.n(20, 40), g.n(16, 30), 0.12, x, y), "#f9e6b4", 26, BodyLook(n: 4, x: x, y: y))
            g.wax([[x - 12, y], [x + 12, y + 4]], "#b8702a", 8, WaxLook(a: 0.6))
          }
        })
      })
    } else if tubes {
      let round = n(S, rx(#"ravioli|gnocchi"#))
      for q12 in (g.strew(46, R * 0.92, 42) + g.strew(26, R * 0.66, 46)) {
        let x = q12[0]
        let y = q12[1]
        g.at(x, y, 1, g.n(0, TAU), { () -> Void in
          if round {
            let p = g.shape([[-36.0, -24.0], [0.0, -31.0], [36.0, -24.0], [40.0, 0.0], [36.0, 24.0], [0.0, 31.0], [-36.0, 24.0], [-40.0, 0.0]])
            g.drop(p, 4, 5, 0.24)
            g.body(p, "#f1cf86", 34, BodyLook(n: 6))
            g.ink([[-18.0, -9.0], [0.0, -12.0], [18.0, -8.0]], "#c08a3a", 3, 0.7)
          } else {
            let p = g.slab([[-44.0, -15.0], [38.0, -15.0], [48.0, 13.0], [-36.0, 15.0]], 2)
            g.drop(p, 4, 6, 0.26)
            g.body(p, "#efc05c", 40, BodyLook(dir: 0, n: 6))
            for y in [-7.0, 0.0, 7.0] { g.ink([[-36.0, y], [38.0, y]], "#c98c2e", 2.2, 0.6) }
            g.fill(g.blob(6, 11, 0.05, 41, 0), "#8f5a1c")
          }
        })
      }
      for q13 in g.strew(9, R * 0.8, 90) {
        let x = q13[0]
        let y = q13[1]
        splat(g, g.n(24, 44), S.sauce, x, y, 3)
      }
    } else {
      g.body(g.blob(R * 0.97, R * 0.97, 0.04), "#d99a35", R, BodyLook(n: 24))
      strands(g, R * 1.04, "#f7c653", "#9a5a1e", 15, 1.15)
    }
    if !(n(S, rx(#"aglio|olio"#))) && !(n(S, rx(#"lasagn"#))) && !tubes {
      splat(g, 138, S.sauce, g.n(-26, 26), g.n(-26, 26), 17)
      for q14 in g.strew(6, R * 0.8, 120) {
        let x = q14[0]
        let y = q14[1]
        splat(g, g.n(12, 26), S.sauce, x, y, 1)
      }
    }
    pieces(S, R * 0.72, ThingBit(skip: (HIDDEN + ["cheese", "chilli"]), k: 0.88, more: 0.8))
    g.dabs(g.strew(26, R * 0.86, 24), ["#fcefc9", "#f6dfa4", "#fff8e2"], 27, 9)
    herbs(S, R * 0.9, 26, 3)
    if has(S, "chilli") { g.dabs(g.strew(20, R * 0.8, 20), ["#cf3322"], 11, 6) }
    if g.r() < 0.6 { g.dabs(g.strew(9, 385, 60).filter { (p: [Double]) -> Bool in return hypotOf(p) > 296 }, [pale], 13, 9) }
  },
  "noodles": { (S: Plating) -> Void in
    let g = S.g
    if g.r() < 0.5 { plate(g, S.ware) } else { bowl(g, S.ware, "#9a5524", 385) }
    let R = 292.0
    g.body(g.blob(R * 0.97, R * 0.97, 0.03), "#b06a2a", R, BodyLook(n: 20))
    strands(g, R * 1.05, n(S, rx(#"chil|schez|spicy"#)) ? "#ec9a44" : "#efc066", "#85451c", 14, 1.4)
    pieces(S, R * 0.82, { let or_15: [String]? = ["pepper", "carrot", "leaf"]; let skip_15: [String]? = ((HIDDEN.filter { (x: String) -> Bool in return x != "onion" }) + ["chilli"]); return ThingBit(skip: skip_15, or: or_15) }())
    if has(S, "chilli") {
      for q16 in g.strew(8, R * 0.8, 50) {
        let x = q16[0]
        let y = q16[1]
        g.at(x, y, 0.7, g.n(0, 6), { () -> Void in FOOD["chilli"]!.bit(g) })
      }
    }
    herbs(S, R * 0.85, 30, 0)
    sesame(g, g.strew(36, R * 0.85, 16))
    g.at(300, -10, 1, 0.5, { () -> Void in chopsticks(g) })
  },
  "ramen": { (S: Plating) -> Void in
    let g = S.g
    bowl(g, S.ware, S.sauce, 400, { () -> Void in
      gravy(g, 324, S.sauce)
      g.at(-20, 30, 1, 0, { () -> Void in strands(g, 262, "#f7dc9a", "#b0752e", 14, 1.1) })
    })
    let side = (S.`in`.filter { (x: String) -> Bool in return !(((["egg"] + HIDDEN + ["leaf", "chilli", "greenchilli", "oil"])).contains(x)) && (FOOD[x]?.many ?? 0) != 0 }).slice(0, 3)
    let l: [String] = side.len != 0 ? side : ["mushroom", "corn"]
    l.forEachI { (x: String, i: Double) -> Void in
      let a = 3.6 + i * 1.15
      g.at(cos(a) * 200, sin(a) * 200, 1, 0, { () -> Void in
        for q17 in g.strew(FOOD[x]!.many! > 13 ? 16.0 : 4.0, 72, FOOD[x]!.many! > 13 ? 21.0 : 52.0) {
          let u = q17[0]
          let v = q17[1]
          g.at(u, v, FOOD[x]!.size ?? 1, g.n(0, 6), { () -> Void in FOOD[x]!.bit(g) })
        }
      })
    }
    if has(S, "egg") {
      for q18 in [[178.0, 82.0], [118.0, 172.0]] {
        let x = q18[0]
        let y = q18[1]
        g.at(x, y, 1.45, g.n(-0.5, 0.5), { () -> Void in halfEgg(g) })
      }
    }
    for i in stride(from: 0.0, to: 6, by: 1) {
      g.at(-215 + i * 14, 120 + i * 24, 1.15, -0.4 + i * 0.09, { () -> Void in leaf(g, "#4b9147", 52, 18) })
    }
    for q19 in g.strew(16, 270, 40) {
      let x = q19[0]
      let y = q19[1]
      g.at(x, y, 0.5, 0, { () -> Void in FOOD["greenchilli"]!.bit(g) })
    }
    if has(S, "chilli") { g.dabs(g.strew(30, 290, 20), ["#c9301f"], 10, 7) }
    g.at(330, 30, 1.05, 0.42, { () -> Void in chopsticks(g) })
  },
  "biryani": { (S: Plating) -> Void in
    let g = S.g
    let sea = has(S, "seafood") || has(S, "prawn")
    let cols = grains(S)
    let big = sea || n(S, rx(#"paella"#)) || g.r() < 0.6
    let R: Double = big ? 336.0 : 282.0
    if big { pan(g, S.pot, tint2(cols[0], -12), 385) } else {
      plate(g, S.ware)
      g.body(g.blob(R * 0.97, R * 0.95, 0.05), tint2(cols[0], -12), R, BodyLook(n: 20))
    }
    rice(g, R, cols, big ? 2500.0 : 1900.0)
    if big { g.dabs(g.strew(34, 400, 20).filter { (p: [Double]) -> Bool in return hypotOf(p) > 350 }, cols, 18, 8) }
    if n(S, rx(#"biry|polao"#)) {
      g.dabs(g.strew(70, R * 0.9, 14), ["#d8601f", "#f08a24"], 18, 7)
      g.dabs(g.strew(46, R * 0.88, 18), ["#7a3b1c", "#94491f"], 28, 8)
    }
    if sea {
      let at = g.strew(7, R * 0.62, 150)
      at.slice(0, 5).forEach { (p0: [Double]) -> Void in
        let x = p0[0]
        let y = p0[1]
        g.at(x, y, 0.98, atan2(y, x) + g.n(-0.7, 0.7), { () -> Void in bigPrawn(g) })
      }
      (g.strew(8, R * 0.86, 100, at.map { (p0: [Double]) -> [Double] in
        let x = p0[0]
        let y = p0[1]
        return [x, y]
      })).forEach { (p0: [Double]) -> Void in
        let x = p0[0]
        let y = p0[1]
        g.at(x, y, 0.95, g.n(0, 6), { () -> Void in mussel(g) })
      }
      pieces(Plating(g: S.g, name: S.name, in: (["seafood"] + (S.`in`.filter { (x: String) -> Bool in return !(["seafood", "prawn"].contains(x)) })), ware: S.ware, pot: S.pot, sauce: S.sauce), R * 0.9, ThingBit(or: ["peas"], k: 0.8, more: 0.6))
    } else {
      pieces(S, R * 0.85, { let or_20: [String]? = ["peas", "carrot", "nut"]; let skip_20: [String]? = HIDDEN.filter { (x: String) -> Bool in return x != "onion" || !(n(S, rx(#"biry"#))) }; return ThingBit(skip: skip_20, or: or_20) }())
    }
    herbs(S, R * 0.95, 46, 3)
    if n(S, rx(#"biry|polao"#)) { g.at(R * 0.5, -R * 0.45, 0.8, 0.4, { () -> Void in spice(g) }) }
    if sea || has(S, "lemon") {
      for a in [0.5, 3.4] { g.at(cos(a) * R * 0.78, sin(a) * R * 0.78, 1.25, a + 1.57, { () -> Void in FOOD["lemon"]!.bit(g) }) }
    }
  },
  "dal": { (S: Plating) -> Void in
    let g = S.g
    let plain = n(S, rx(#"soup|broth|bisque|chowder|shorba"#))
    bowl(g, S.ware, S.sauce, 400, { () -> Void in gravy(g, 324, S.sauce, tint2(S.sauce, -28), plain || has(S, "milk")) })
    pieces(S, 262, ThingBit(or: plain ? ["bread"] : ["tomato"], more: 0.8, sunk: S.sauce))
    if !plain {
      g.wax(g.arc(110, 0.4, 4.6, 10, 0, 86), "#c4501f", 26, WaxLook(dry: 0.4, a: 0.6))
      g.dabs(g.strew(44, 180, 15), ["#4a2a16", "#6d3d1c"], 11, 5)
      for q21 in g.strew(3, 120, 90) {
        let x = q21[0]
        let y = q21[1]
        g.at(x, y, 0.85, g.n(-0.7, 0.7), { () -> Void in FOOD["chilli"]!.raw!(g) })
      }
    }
    herbs(S, 265, 38, 4)
  },
  "curry": { (S: Plating) -> Void in
    let g = S.g
    let k = g.r()
    func top() { gravy(g, 330, S.sauce, tint2(S.sauce, -26), has(S, "milk") || n(S, rx(#"butter|korma|makhani|malai"#))) }
    if k < 0.5 { pan(g, S.pot, S.sauce, 380, top) } else { bowl(g, S.ware, S.sauce, 400, top) }
    pieces(S, 292, ThingBit(or: ["potato", "tomato", "peas"], k: 1.08, sunk: S.sauce))
    herbs(S, 285, 40, 3)
    if has(S, "coconut") { g.dabs(g.strew(26, 260, 26), ["#fffaf0"], 22, 5) }
  },
  "salad": { (S: Plating) -> Void in
    let g = S.g
    bowl(g, S.ware, "#6b8d3c", 395, { () -> Void in
      for q22 in ((g.strew(26, 330, 66) + g.strew(18, 250, 70))).entries() {
        let i = q22.0
        let x = q22.1[0]
        let y = q22.1[1]
        g.at(x, y, g.n(1.25, 1.8), g.n(0, TAU), { () -> Void in
          if i % 3 != 0 { leaf(g, g.pick(["#6fa142", "#8fbb52", "#4f8a3c", "#a9cc6a"]), 58, 32) } else {
            let p = g.shape(made(14) { (j: Double) -> [Double] in
              let a = j / 14 * TAU
              let d = g.n(36, 60)
              return [cos(a) * d, sin(a) * d]
            })
            g.drop(p, 4, 5, 0.18)
            g.body(p, g.pick(["#9cc75a", "#7fb04a", "#b9d67c"]), 50, BodyLook(n: 10, v: 9))
            g.ink([[-40.0, 8.0], [0.0, 0.0], [40.0, -10.0]], "#dfeeb0", 5, 0.8)
          }
        })
      }
    })
    pieces(S, 292, ThingBit(skip: ["garlic", "ginger", "oil", "flour", "milk", "honey", "butter", "spice", "leaf", "rice"], or: ["tomato", "cucumber", "onion"], more: 1.2, max: 7))
    herbs(S, 290, 20, 0)
    g.dabs(g.strew(20, 280, 30), ["#3a2a20"], 5, 5)
  },
  "pizza": { (S: Plating) -> Void in
    let g = S.g
    let R = 335.0
    g.at(0, 0, 1, g.n(-0.3, 0.3), { () -> Void in board(g, 730, 700) })
    let p = g.blob(R, R, 0.02)
    g.drop(p, 13, 17, 0.32)
    g.body(p, "#d9994a", R, BodyLook(n: 44, v: 9, w: 0.1))
    for q23 in g.strew(22, R * 0.97, 70).filter { (q: [Double]) -> Bool in return hypotOf(q) > R * 0.87 } {
      let x = q23[0]
      let y = q23[1]
      g.body(g.blob(g.n(10, 24), g.n(8, 16), 0.15, x, y), "#8f4f1f", 14, BodyLook(n: 3, x: x, y: y, a: 0.4))
    }
    g.body(g.blob(R * 0.86, R * 0.86, 0.03), "#c93e22", R * 0.8, BodyLook(n: 40, v: 7, w: 0.12))
    for q24 in g.strew(20, R * 0.77, 76) {
      let x = q24[0]
      let y = q24[1]
      let r = g.n(30, 56)
      let q = g.blob(r, r * 0.85, 0.12, x, y)
      g.body(q, "#fbe9b6", r, BodyLook(n: 7, v: 6, x: x, y: y))
      g.wax([[x - r * 0.4, y], [x + r * 0.3, y + 5]], "#dc9440", 9, WaxLook(dry: 0.6, a: 0.5))
    }
    pieces(S, R * 0.76, { let or_25: [String]? = ["tomato"]; let skip_25: [String]? = (HIDDEN.filter { (x: String) -> Bool in return x != "onion" }).concat("cheese"); let k_25: Double? = 0.95; let more_25: Double? = 1.1; return ThingBit(skip: skip_25, or: or_25, k: k_25, more: more_25) }())
    for q26 in g.strew(6, R * 0.62, 120) {
      let x = q26[0]
      let y = q26[1]
      g.at(x, y, 1.05, g.n(0, 6), { () -> Void in leaf(g, "#3a7d3a", 46, 24) })
    }
    for i in stride(from: 0.0, to: 3, by: 1) {
      let a = i / 3 * Double.pi + 0.3
      g.ink([[cos(a) * R, sin(a) * R], [g.n(-3, 3), g.n(-3, 3)], [-cos(a) * R, -sin(a) * R]], "#7d3617", 5, 0.65)
    }
  },
  "burger": { (S: Plating) -> Void in
    let g = S.g
    plate(g, S.ware)
    g.at(110, 40, 1, 0, { () -> Void in fries(g, 150, 24) })
    g.at(-95, -40, 1, 0, { () -> Void in
      let l = g.shape(made(34) { (i: Double) -> [Double] in
        let a = i / 34 * TAU
        let d: Double = i % 2 != 0 ? 190.0 : 212.0
        return [cos(a) * d + 12, sin(a) * d + 16]
      })
      g.drop(l, 9, 12, 0.3)
      g.body(l, "#7fb049", 190, BodyLook(n: 36, v: 10, w: 0.09))
      for a in [0.3, 1.5, 2.8] { g.at(cos(a) * 156 + 8, sin(a) * 156 + 12, 1.15, 0, { () -> Void in FOOD["tomato"]!.bit(g) }) }
      g.body(g.slab([[-160.0, -30.0], [-20.0, -186.0], [186.0, 10.0], [30.0, 190.0]], 6), "#f3b93a", 130, BodyLook(n: 12))
      g.body(g.blob(172, 170, 0.04, 6, 9), "#6d3a20", 160, BodyLook(n: 26))
      _ = bun(g, 164, "#dd9340")
      sesame(g, g.strew(46, 128, 19))
    })
    g.at(205, -150, 0.95, 0, { () -> Void in dip(g, "#c9341f") })
  },
  "taco": { (S: Plating) -> Void in
    let g = S.g
    let roll = n(S, rx(#"roll|wrap|burrito|kathi|frankie|shawarma|enchilada"#))
    plate(g, S.ware)
    let fill = S.`in`.filter { (x: String) -> Bool in return (FOOD[x]?.many ?? 0) != 0 && !(["oil", "flour", "milk", "rice", "butter", "garlic", "ginger", "honey", "spice", "bread"].contains(x)) }
    let l: [String] = fill.len != 0 ? fill : ["pepper", "corn", "onion", "avocado"]
    for (i, y) in ((roll ? [-125.0, 25.0, 175.0] : [-168.0, -8.0, 152.0])).entries() {
      g.at(g.n(-16, 16), y, roll ? 1.0 : 1.02, g.n(-0.1, 0.1) - (roll ? 0.35 : 0.1), { () -> Void in
        if roll {
          let p = g.shape([[-210.0, -46.0], [-120.0, -56.0], [120.0, -56.0], [196.0, -50.0], [204.0, 0.0], [196.0, 50.0], [120.0, 58.0], [-120.0, 58.0], [-210.0, 48.0], [-218.0, 0.0]], 3)
          g.drop(p, 10, 14, 0.3)
          g.body(p, "#ecc98c", 200, BodyLook(dir: 0, n: 26, v: 7, w: 0.08))
          for q28 in g.strew(16, 170, 40) {
            let x = q28[0]
            let yy = q28[1]
            g.fill(g.blob(g.n(6, 15), g.n(4, 9), 0.2, x, yy * 0.27), tint("#a9662c", g.n(-5, 8), 0, 0.7))
          }
          let w = g.shape([[-222.0, -56.0], [-40.0, -66.0], [-54.0, 0.0], [-40.0, 68.0], [-222.0, 58.0]], 3)
          g.body(w, "#f8efdc", 90, BodyLook(n: 8, v: 3, x: -130))
          g.within(w, { () -> Void in
            for j in stride(from: 0.0, to: 8, by: 1) {
              g.wax([[-222 + j * 26, -70.0], [-226 + j * 26, 0.0], [-222 + j * 26, 70.0]], S.ware.deep == true ? "#c9532d" : S.ware.a, 11, WaxLook(dry: 0.2))
            }
          })
          g.edge([[-222.0, -56.0], [-130.0, -64.0], [-40.0, -66.0], [-54.0, 0.0], [-40.0, 68.0], [-130.0, 64.0], [-222.0, 58.0], [-228.0, 0.0]], tint2(S.ware.rim, -15), 5, 0.8)
          g.at(196, 0, 0.62, 0, { () -> Void in
            g.fill(g.blob(46, 82, 0.03), "#7a4a24")
            g.within(g.blob(42, 77, 0.03), { () -> Void in
              g.c.fillStyle = "#7fae4a"
              g.c.fillRect(-60, -100, 120, 200)
              for q29 in g.strew(9, 74, 26).entries() {
                let j = q29.0
                let u = q29.1[0]
                let v = q29.1[1]
                g.at(u * 0.55, v, 0.62, g.n(0, 6), { () -> Void in (FOOD[l[j % l.len]]!).bit(g) })
              }
            })
          })
        } else {
          func sh(_ dy: Double, _ c: String) -> Path2D {
            return g.shape([[-215.0, dy], [-150.0, dy - 44], [0.0, dy - 60], [150.0, dy - 44], [215.0, dy], [150.0, dy + 26], [0.0, dy + 34], [-150.0, dy + 26]], 4)
          }
          let a = sh(-14, "")
          let b = g.shape([[-206.0, 6.0], [-110.0, 0.0], [0.0, 6.0], [110.0, 0.0], [206.0, 6.0], [186.0, 58.0], [120.0, 104.0], [0.0, 122.0], [-120.0, 104.0], [-186.0, 58.0]], 4)
          g.drop(b, 10, 14, 0.3)
          g.body(a, "#e0a243", 200, BodyLook(dir: 0, n: 16))
          for j in stride(from: 0.0, to: 9, by: 1) {
            g.at(-172 + j * 43, g.n(-20, -4), 0.95, g.n(0, 6), { () -> Void in leaf(g, g.pick(["#7fb049", "#5f9a3f", "#a5ca62"]), 44, 26) })
          }
          for j in stride(from: 0.0, to: 11, by: 1) {
            let x = l[(j + i) % l.len]
            g.at(-165 + j * 33, g.n(-18, 8), min(0.85, (FOOD[x]!.size ?? 1) * 0.72), g.n(0, 6), { () -> Void in FOOD[x]!.bit(g) })
          }
          g.body(b, "#efb857", 200, BodyLook(dir: 0, n: 22, w: 0.09))
          for q30 in g.strew(24, 160, 34) {
            let x = q30[0]
            let yy = q30[1]
            g.fill(g.blob(g.n(4, 11), g.n(3, 7), 0.2, x, 58 + yy * 0.22), tint("#b56f28", 0, 0, 0.75))
          }
          g.wax([[-198.0, 10.0], [-100.0, 6.0], [0.0, 11.0], [100.0, 6.0], [198.0, 10.0]], "#fbdc98", 8, WaxLook(a: 0.8))
        }
      })
    }
    herbs(S, 270, 16, 0)
    if !(has(S, "egg")) { g.at(268, 214, 1.15, -0.7, { () -> Void in FOOD["lime"]!.bit(g) }) }
  },
  "sandwich": { (S: Plating) -> Void in
    let g = S.g
    if g.r() < 0.5 { plate(g, S.ware) } else { g.at(0, 0, 1, -0.06, { () -> Void in board(g, 780, 620) }) }
    let l = S.`in`.filter { (x: String) -> Bool in return (FOOD[x]?.many ?? 0) != 0 && !(["bread", "oil", "flour", "butter", "milk", "garlic", "honey", "rice", "spice"].contains(x)) }
    let top: [String] = l.len != 0 ? l : ["tomato", "cheese", "leaf"]
    let av = top[0] == "avocado"
    let sweet = SWEET.contains(top[0]) || n(S, rx(#"french"#))
    for q31 in [[-118.0, -66.0, -0.16], [112.0, 72.0, 0.12]] {
      let x = q31[0]
      let y = q31[1]
      let t = q31[2]
      g.at(x, y, 1.02, t, { () -> Void in
        let o: [[Double]] = [[-128.0, -66.0], [-156.0, -128.0], [-86.0, -176.0], [0.0, -168.0], [86.0, -176.0], [156.0, -128.0], [128.0, -66.0], [136.0, 0.0], [130.0, 150.0], [0.0, 160.0], [-130.0, 150.0], [-136.0, 0.0]]
        let p = g.shape(o, 4)
        g.drop(p, 13, 17, 0.32)
        g.body(p, "#b06e30", 170, BodyLook(n: 26))
        let q = g.shape(o.map { (p0: [Double]) -> [Double] in
          let a = p0[0]
          let b = p0[1]
          return [a * 0.89, b * 0.89 - 3]
        }, 4)
        g.body(q, "#f0cd92", 140, BodyLook(n: 30, v: 7, w: 0.12))
        g.dabs(g.strew(40, 120, 16), ["#d9a45e", "#fbe6bd"], 9, 6)
        g.within(q, { () -> Void in
          if av { splat(g, 116, "#a9c559", 0, 4, 20) } else if sweet { splat(g, 104, "#fdf3dc", 0, 0, 0) } else { splat(g, 110, has(S, "cheese") ? "#f7d98c" : "#f6edd8", 0, 0, 0) }
          let r: [String] = av ? top.slice(1) : top
          for z in ((r.len != 0 ? r : av ? ["chilli"] : [])).slice(0, 4) {
            for q32 in g.strew(min(8, ceil(FOOD[z]!.many! * 0.7)), 104, z == "egg" ? 90.0 : 48.0) {
              let u = q32[0]
              let v = q32[1]
              g.at(u, v, FOOD[z]!.size ?? 1, g.n(0, 6), { () -> Void in FOOD[z]!.bit(g) })
            }
          }
        })
        if has(S, "egg") && !sweet { g.at(0, 6, 1.12, g.n(0, 6), { () -> Void in friedEgg(g) }) }
        g.dabs(g.strew(28, 110, 16), ["#3a2a20", "#c23a24"], 5, 5)
        if !sweet { flecks(g, g.strew(12, 110, 30)) }
      })
    }
  },
  "momo": { (S: Plating) -> Void in
    let g = S.g
    let plain = n(S, rx(#"idli"#))
    let brown = n(S, rx(#"pan.?fried|kothey|gyoza|tandoori|kachori"#))
    plate(g, S.ware)
    let spots: [[Double]] = plain ? [[-140.0, -110.0], [40.0, -160.0], [-170.0, 80.0], [20.0, 40.0]] : [[-170.0, -110.0], [-20.0, -178.0], [-196.0, 60.0], [-50.0, -14.0], [-110.0, 184.0], [62.0, 176.0]]
    for q33 in spots {
      let x = q33[0]
      let y = q33[1]
      g.at(x, y, plain ? 1.25 : 1.12, g.n(0, 6), { () -> Void in
        let r = 82.0
        let p = g.blob(r, r * (plain ? 1.0 : 0.94), 0.025)
        g.drop(p, 10, 13, 0.27)
        g.body(p, plain ? "#fbf7ec" : "#f6e8cd", r, BodyLook(n: 20, v: 4))
        g.shade(p, "#a9854e", -11, -13, 0.42)
        g.edge(g.ring(r * 0.99, r * (plain ? 0.99 : 0.93), 0.015), plain ? "#cbbd98" : "#b98f56", 4, 0.75)
        if brown { g.wax(g.arc(56, 0.4, 3), "#c27a34", 34, WaxLook(dry: 0.5, a: 0.7)) }
        if plain { g.dabs(g.strew(26, 66, 14), ["#e2d9c2"], 5, 5) } else {
          for i in stride(from: 0.0, to: 12, by: 1) {
            let a = i / 12 * TAU
            g.ink([[cos(a) * 11, sin(a) * 11], [cos(a + 0.3) * 38, sin(a + 0.3) * 38], [cos(a + 0.42) * 66, sin(a + 0.42) * 66]], "#a87a3e", 5, 0.8)
          }
          g.body(g.blob(13, 12, 0.14), "#e7cf9f", 11, BodyLook(n: 3))
        }
      })
    }
    g.at(178, plain ? -10.0 : 22.0, 1.24, 0, { () -> Void in dip(g, plain ? "#f4efdc" : "#c93a1e", plain ? "#4d7a35" : "#f4d08a") })
    if plain { g.at(150, 196, 1, 0, { () -> Void in dip(g, "#dc8a2c", "#8e3a16") }) }
    herbs(S, 260, 16, 0)
    if !plain {
      sesame(g, g.strew(26, 250, 26))
      g.at(330, -120, 0.95, 0.35, { () -> Void in chopsticks(g) })
    }
  },
  "samosa": { (S: Plating) -> Void in
    let g = S.g
    let tri = n(S, rx(#"samosa|singara"#))
    let long = n(S, rx(#"spring roll|croquette|nugget"#))
    if g.r() < 0.6 { plate(g, S.ware) } else { g.at(0, 0, 1.12, 0.05, { () -> Void in paper(g) }) }
    if tri {
      for q34 in [[-140.0, -110.0, 0.2], [40.0, -150.0, 2.3], [-160.0, 90.0, 1.2], [10.0, 40.0, 0.5], [-30.0, 205.0, 2.9]] {
        let x = q34[0]
        let y = q34[1]
        let t = q34[2]
        g.at(x, y, 1.12, t, { () -> Void in
          let p = g.shape([[0.0, -104.0], [26.0, -72.0], [98.0, 58.0], [80.0, 80.0], [0.0, 88.0], [-80.0, 80.0], [-98.0, 58.0], [-26.0, -72.0]], 4)
          g.drop(p, 11, 15, 0.3)
          g.body(p, "#d1893a", 96, BodyLook(n: 26, v: 10, w: 0.15))
          g.body(g.shape([[0.0, -98.0], [20.0, -60.0], [8.0, 70.0], [-78.0, 72.0], [-88.0, 56.0]], 3), "#e4a852", 70, BodyLook(n: 14, v: 8, x: -30))
          g.ink([[0.0, -96.0], [14.0, -20.0], [8.0, 78.0]], "#94541c", 5, 0.8)
          g.dabs(g.strew(16, 66, 16), ["#a9632a", "#f3cc85"], 10, 7)
        })
      }
    } else {
      for q35 in g.strew(long ? 13.0 : 20.0, 232, long ? 82.0 : 76.0) {
        let x = q35[0]
        let y = q35[1]
        g.at(x, y, 1.05, g.n(0, 6), { () -> Void in
          if long {
            let p = g.shape([[-88.0, -26.0], [0.0, -32.0], [88.0, -26.0], [94.0, 0.0], [88.0, 28.0], [0.0, 32.0], [-88.0, 28.0], [-94.0, 0.0]], 3)
            g.drop(p, 9, 12, 0.28)
            g.body(p, "#d8923c", 86, BodyLook(n: 18, v: 9))
            g.wax([[-66.0, -13.0], [60.0, -13.0]], "#f2c883", 9, WaxLook(dry: 0.5))
            g.ink([[-60.0, -22.0], [-30.0, 24.0]], "#9d5a20", 3.4, 0.6)
          } else {
            let p = g.shape(made(13) { (i: Double) -> [Double] in
              let a = i / 13 * TAU
              let d = g.n(40, 60)
              return [cos(a) * d, sin(a) * d]
            })
            g.drop(p, 8, 10, 0.28)
            g.body(p, "#cf8230", 54, BodyLook(n: 16, v: 12))
            g.dabs(g.strew(16, 42, 11), ["#f0bd66", "#8c4716", "#f7d694"], 15, 8)
            g.wax(g.arc(28, 1, 3.4), g.pick(["#d9b0c0", "#f3dca0", "#7a9b46"]), 6, WaxLook(a: 0.7))
          }
        })
      }
    }
    g.at(188, 62, 1.24, 0, { () -> Void in dip(g, n(S, rx(#"mint|green"#)) ? "#6d9a3c" : g.pick(["#c93a1e", "#6d9a3c", "#8a3a1c"]), "#f0d9a8") })
    g.at(170, 200, 1, 0.4, { () -> Void in FOOD["greenchilli"]!.raw!(g) })
    herbs(S, 260, 16, 2)
  },
  "roti": { (S: Plating) -> Void in
    let g = S.g
    let puff = n(S, rx(#"luchi|puri"#))
    let flaky = n(S, rx(#"paratha|porota|lachha|naan|kulcha"#))
    let tri = n(S, rx(#"naan"#))
    plate(g, S.ware)
    func one(_ r: Double) {
      let p: Path2D = tri ? g.shape([[-r * 0.5, -r], [r * 0.35, -r * 0.95], [r * 0.85, -r * 0.1], [r * 0.7, r * 0.8], [-r * 0.05, r], [-r * 0.8, r * 0.55], [-r * 0.85, -r * 0.3]], 7) : g.blob(r, r * 0.97, 0.025)
      g.drop(p, 9, 12, 0.28)
      g.body(p, puff ? "#f3d597" : "#ebc684", r, BodyLook(n: 34, v: 7, w: 0.13))
      g.within(p, { () -> Void in
        if flaky && !tri {
          for i in stride(from: 1.0, to: 6, by: 1) { g.wax(g.arc(r * i / 6, i, i + g.n(3.4, 5.4)), "#b87a34", 8, WaxLook(dry: 0.4, a: 0.65)) }
        }
        for q36 in g.strew(puff ? 5.0 : 17.0, r * 0.88, r * 0.24) {
          let x = q36[0]
          let y = q36[1]
          let k = g.n(8, 25)
          g.body(g.blob(k, k * 0.7, 0.18, x, y), "#9c5a24", k, BodyLook(n: 3, x: x, y: y, a: 0.5))
          g.wax([[x - k * 0.5, y - 3], [x + k * 0.4, y]], "#6d3713", k * 0.35, WaxLook(a: 0.6))
        }
      })
      if puff { g.wax(g.arc(r * 0.6, 3.3, 4.8), "#fdf0c8", 16, WaxLook(a: 0.7)) }
    }
    for q37 in puff ? [[-140.0, -120.0, 138.0], [70.0, -150.0, 134.0], [-150.0, 110.0, 136.0], [-16.0, 20.0, 142.0]] : [[-96.0, -92.0, 206.0], [-20.0, -34.0, 204.0], [-92.0, 46.0, 208.0]] {
      let x = q37[0]
      let y = q37[1]
      let r = q37[2]
      g.at(x, y, 1, g.n(0, 6), { () -> Void in one(r) })
    }
    g.at(172, puff ? 140.0 : 150.0, 1.75, 0, { () -> Void in
      bowlOf(g, S.ware.base, S.sauce, S.ware.rim, { () -> Void in
        gravy(g, 58, S.sauce)
        for q38 in g.strew(4, 34, 28) {
          let u = q38[0]
          let v = q38[1]
          g.at(u, v, 0.36, g.n(0, 6), { () -> Void in
            (FOOD[S.`in`.find { (x: String) -> Bool in return ["potato", "paneer", "chicken", "chickpeas", "egg", "peas"].contains(x) } ?? "potato"]!).bit(g)
          })
        }
        flecks(g, g.strew(9, 46, 14), 0.7)
      })
    })
    if !puff { g.at(-100, 36, 1.2, 0.3, { () -> Void in FOOD["butter"]!.bit(g) }) }
    herbs(S, 220, 10, 0)
  },
  "dosa": { (S: Plating) -> Void in
    let g = S.g
    if g.r() < 0.5 { plate(g, S.ware, 415) } else {
      let p = g.shape([[-420.0, 20.0], [-380.0, -230.0], [-100.0, -290.0], [220.0, -280.0], [420.0, -170.0], [430.0, 60.0], [330.0, 250.0], [0.0, 290.0], [-330.0, 240.0]], 5)
      g.drop(p, 12, 16)
      g.body(p, "#4d8b43", 400, BodyLook(dir: 1.45, n: 60, v: 8, w: 0.06))
      g.wax([[-420.0, 10.0], [0.0, -6.0], [430.0, 0.0]], "#8fbf62", 17)
      for i in stride(from: -9.0, through: 9, by: 1) { g.ink([[i * 44, 0.0], [i * 44 + 20, -270.0]], "#3b7336", 2.6, 0.5) }
    }
    g.at(0, 34, 1, -0.34, { () -> Void in
      let p = g.shape([[-372.0, -58.0], [-190.0, -96.0], [60.0, -112.0], [300.0, -104.0], [384.0, -74.0], [392.0, 10.0], [372.0, 84.0], [180.0, 112.0], [-60.0, 104.0], [-260.0, 78.0], [-380.0, 44.0], [-392.0, -8.0]], 5)
      g.drop(p, 14, 19, 0.32)
      g.body(p, "#eeb65c", 340, BodyLook(dir: 0.05, n: 60, v: 8, w: 0.06))
      g.within(p, { () -> Void in
        for q39 in g.strew(170, 392, 13).map { (p0: [Double]) -> [Double] in
          let x = p0[0]
          let y = p0[1]
          return [x, y * 0.3]
        } {
          let x = q39[0]
          let y = q39[1]
          g.fill(g.blob(g.n(3, 11), g.n(2, 7), 0.2, x, y), tint("#b4651f", g.n(-6, 12), 0, 0.62))
        }
        for i in stride(from: 0.0, to: 26, by: 1) {
          let x = g.n(-350, 330)
          let y = g.n(-96, 92)
          g.wax([[x, y], [x + 40, y + g.n(-7, 7)], [x + g.n(70, 130), y]], g.pick(["#d98f38", "#f9d68c", "#cf7f2c"]), g.n(8, 18), WaxLook(dry: 0.6, a: 0.5))
        }
      })
      let f = g.shape([[-376.0, -52.0], [-190.0, -92.0], [60.0, -108.0], [300.0, -100.0], [380.0, -70.0], [330.0, -24.0], [150.0, 4.0], [-60.0, 20.0], [-250.0, 26.0], [-384.0, 16.0]], 5)
      g.drop(f, 5, 12, 0.26)
      g.body(f, "#e3a044", 330, BodyLook(dir: 0.05, n: 50, v: 8, w: 0.05))
      g.within(f, { () -> Void in
        for q40 in g.strew(110, 390, 15).map { (p0: [Double]) -> [Double] in
          let x = p0[0]
          let y = p0[1]
          return [x, y * 0.17 - 38]
        } {
          let x = q40[0]
          let y = q40[1]
          g.fill(g.blob(g.n(3, 10), g.n(2, 6), 0.2, x, y), tint("#a4571a", g.n(-6, 10), 0, 0.6))
        }
        g.wax([[-350.0, -54.0], [-190.0, -84.0], [60.0, -98.0], [330.0, -84.0]], "#fbdc98", 17, WaxLook(dry: 0.5, a: 0.7))
      })
      g.ink([[-384.0, 14.0], [-250.0, 25.0], [-60.0, 20.0], [150.0, 4.0], [330.0, -24.0], [380.0, -68.0]], "#8f4d18", 6, 0.7)
      for q41 in [[392.0, -34.0], [402.0, 4.0], [394.0, 42.0], [424.0, -14.0], [428.0, 26.0], [454.0, 6.0]] {
        let x = q41[0]
        let y = q41[1]
        g.at(x, y, 0.62, g.n(0, 6), { () -> Void in FOOD["potato"]!.bit(g) })
      }
      flecks(g, g.strew(7, 34, 12).map { (p0: [Double]) -> [Double] in
        let x = p0[0]
        let y = p0[1]
        return [x + 418, y + 6]
      }, 0.7)
    })
    g.at(-190, -178, 1.12, 0, { () -> Void in dip(g, "#f6f1e0", "#4d7a35") })
    g.at(-24, -218, 1.12, 0, { () -> Void in dip(g, "#cf6a24", "#8e3a16") })
    g.at(196, 206, 1.2, 0, { () -> Void in dip(g, "#dd9a33", "#b0401c") })
  },
  "omelette": { (S: Plating) -> Void in
    let g = S.g
    let sh = n(S, rx(#"shakshuka"#))
    let om = n(S, rx(#"omel|frittata|scrambl|bhurji"#))
    pan(g, S.pot, sh ? "#c63d20" : om ? "#4a4344" : "#3f3a3d", 372, { () -> Void in if sh { gravy(g, 330, "#cf4323", "#8f2413") } }, true)
    if sh { pieces(S, 280, ThingBit(skip: (HIDDEN + ["egg"]), or: ["pepper", "onion"])) }
    if om {
      let p = g.shape([[-262.0, -60.0], [-150.0, -214.0], [70.0, -240.0], [240.0, -120.0], [262.0, 50.0], [140.0, 214.0], [-90.0, 236.0], [-246.0, 120.0]], 6)
      g.drop(p, 10, 13, 0.3)
      g.body(p, "#f4c54e", 250, BodyLook(n: 60, v: 9, w: 0.14))
      g.wax(g.arc(228, 0.3, 4.6), "#c9812b", 18, WaxLook(dry: 0.6, a: 0.55))
      g.dabs(g.strew(30, 210, 26), ["#fae3a0", "#e09c36"], 28, 13)
      pieces(S, 210, ThingBit(skip: ((HIDDEN.filter { (x: String) -> Bool in return x != "onion" }) + ["egg"]), or: ["tomato", "onion"], k: 0.8))
    } else {
      for q42 in g.pick([[[-110.0, -90.0], [100.0, -30.0], [-40.0, 130.0]], [[-90.0, -60.0], [96.0, 70.0]]]) {
        let x = q42[0]
        let y = q42[1]
        g.at(x, y, 1.45, g.n(0, 6), { () -> Void in friedEgg(g) })
      }
    }
    herbs(S, 260, 36, 2)
    g.dabs(g.strew(44, 250, 14), ["#2f2522"], 5, 5)
  },
  "kebab": { (S: Plating) -> Void in
    let g = S.g
    let l = S.`in`.filter { (x: String) -> Bool in return ["chicken", "paneer", "prawn", "fish", "mushroom", "sausage", "potato", "broccoli"].contains(x) }
    let main = l.get(0) ?? (n(S, rx(#"chicken|mutton|lamb|seekh"#)) ? "chicken" : n(S, rx(#"paneer|veg"#)) ? "paneer" : "mushroom")
    let mid: [String] = (["pepper", "onion"] + ((has(S, "tomato") ? ["tomato"] : [])))
    plate(g, S.ware)
    for (i, y) in [-150.0, -50.0, 52.0, 152.0].entries() {
      g.at(g.n(-12, 12), y, 1, -0.32 + g.n(-0.04, 0.04), { () -> Void in
        g.wax([[-345 + i * 6, 0.0], [0.0, 0.0], [330 - i * 12, 0.0]], "#c99b5e", 11, WaxLook(dry: 0.05))
        for j in stride(from: 0.0, to: 7, by: 1) {
          let x = -216 + j * 70
          g.at(x, g.n(-4, 4), j % 2 != 0 ? 0.92 : 1.08, j % 2 != 0 ? g.n(-0.3, 0.3) : g.n(-0.5, 0.5), { () -> Void in
            (FOOD[j % 2 != 0 ? mid[(j + i) % mid.len] : main]!).bit(g)
            if j % 2 == 0 { for d in [-12.0, 8.0] { g.wax([[-26.0, d], [24.0, d - 6]], "#5a2a12", 6, WaxLook(dry: 0.5, a: 0.6)) } }
          })
        }
      })
    }
    g.at(206, -196, 1.1, 0, { () -> Void in dip(g, n(S, rx(#"satay"#)) ? "#c48138" : "#8fb258", "#f3ecd2") })
    for a in [2.5, 2.9] { g.at(cos(a) * 246, sin(a) * 246 + 40, 1.15, a, { () -> Void in FOOD["lemon"]!.bit(g) }) }
    herbs(S, 260, 24, 3)
  },
  "fishplate": { (S: Plating) -> Void in
    let g = S.g
    let piece = n(S, rx(#"salmon|tuna|fillet|steak|fry\b|chips"#))
    plate(g, S.ware, 415)
    for i in stride(from: 0.0, to: 8, by: 1) {
      g.at(g.n(-190, 190), g.n(-130, 130), 1.6, g.n(0, 6), { () -> Void in leaf(g, g.pick(["#5f9a3f", "#7fb049", "#3f8a44"]), 60, 26) })
    }
    if piece {
      for q44 in [[-70.0, -70.0, -0.35], [60.0, 84.0, -0.28]] {
        let x = q44[0]
        let y = q44[1]
        let t = q44[2]
        g.at(x, y, 1, t, { () -> Void in
          let p = g.shape([[-200.0, 0.0], [-150.0, -72.0], [40.0, -86.0], [190.0, -46.0], [206.0, 14.0], [120.0, 66.0], [-90.0, 80.0], [-180.0, 52.0]], 5)
          g.drop(p, 12, 16, 0.3)
          g.body(p, "#ef936a", 190, BodyLook(dir: 1.2, n: 36, v: 9, w: 0.09))
          g.within(p, { () -> Void in
            for i in stride(from: 0.0, to: 9, by: 1) {
              g.wax([[-170 + i * 42, -90.0], [-140 + i * 42, 0.0], [-172 + i * 42, 90.0]], "#fad0b4", 9, WaxLook(dry: 0.35))
            }
          })
          for i in [-1.0, 0.0, 1.0] { g.wax([[i * 90 - 30, -60.0], [i * 90 + 30, 60.0]], "#a94a24", 15, WaxLook(dry: 0.5, a: 0.6)) }
        })
      }
    } else {
      for q45 in [[-86.0, 1.72], [92.0, 1.6]] {
        let y = q45[0]
        let k = q45[1]
        g.at(0, y, k, -0.16, { () -> Void in fish(g) })
      }
    }
    for q46 in [[-60.0, -4.0], [44.0, 10.0], [140.0, -16.0]] {
      let x = q46[0]
      let y = q46[1]
      g.at(x, y, 1, g.n(0, 6), { () -> Void in lemon(g) })
    }
    pieces(S, 250, ThingBit(skip: (HIDDEN + ["fish", "lemon"]), more: 0.6))
    herbs(S, 260, 40, 3)
    if n(S, rx(#"mustard|shorshe"#)) { g.dabs(g.strew(60, 230, 12), ["#e3a81f", "#6b4a16"], 8, 7) }
  },
  "cookie": { (S: Plating) -> Void in
    let g = S.g
    plate(g, S.ware)
    for q47 in [[-150.0, -130.0], [40.0, -178.0], [186.0, -40.0], [-190.0, 60.0], [-10.0, 10.0], [140.0, 150.0], [-60.0, 190.0]] {
      let x = q47[0]
      let y = q47[1]
      g.at(x, y, 1, g.n(0, 6), { () -> Void in
        _ = bun(g, 96, S.sauce == "#5b3322" ? "#7a4a2e" : "#dba25a", 93, 0.045)
        let t: String = S.`in`.contains("chocolate") ? "chocolate" : topOf(S, SWEET) ?? "chocolate"
        for q48 in g.strew(t == "chocolate" ? 8.0 : 6.0, 66, 34) {
          let u = q48[0]
          let v = q48[1]
          g.at(u, v, 0.55, g.n(0, 6), { () -> Void in FOOD[t]!.bit(g) })
        }
        g.dabs(g.strew(16, 78, 18), ["#b57a34", "#f0c98a"], 9, 6)
      })
    }
    crumbs(g, "#c08542", 280)
  },
  "brownie": { (S: Plating) -> Void in
    let g = S.g
    let pale = n(S, rx(#"blondie|barfi|burfi"#))
    let col: String = pale ? "#efd3a0" : n(S, rx(#"halwa"#)) ? "#d98232" : "#5a3020"
    g.at(0, 0, 1.18, -0.05, { () -> Void in paper(g, 640, 560) })
    let t = topOf(S, SWEET.filter { (x: String) -> Bool in return x != "chocolate" }) ?? (pale ? "nut" : "")
    for i in stride(from: 0.0, to: 3, by: 1) {
      for j in stride(from: 0.0, to: 3, by: 1) {
        g.at(-196 + i * 196 + g.n(-7, 7), -178 + j * 178 + g.n(-7, 7), 1, g.n(-0.07, 0.07), { () -> Void in
          let p = g.slab([[-86.0, -78.0], [84.0, -80.0], [88.0, 78.0], [-85.0, 80.0]], 5)
          g.drop(p, 11, 14, 0.3)
          g.body(p, col, 84, BodyLook(n: 30, v: 8, w: 0.14))
          g.shade(p, col, -8, -9, 0.45)
          for k in stride(from: 0.0, to: 5, by: 1) {
            let x = g.n(-60, 50)
            let y = g.n(-60, 60)
            g.ink([[x, y], [x + g.n(10, 30), y + g.n(-16, 16)], [x + g.n(30, 50), y + g.n(-10, 10)]], tint2(col, pale ? -26.0 : 30.0), 3.4, 0.7)
          }
          if !t.isEmpty {
            for q49 in g.strew(4, 58, 44) {
              let u = q49[0]
              let v = q49[1]
              g.at(u, v, 0.72 * (FOOD[t]!.size ?? 1), g.n(0, 6), { () -> Void in FOOD[t]!.bit(g) })
            }
          }
          g.dabs(g.strew(10, 66, 22), ["#fff8ea"], 5, 5)
        })
      }
    }
    crumbs(g, col, 330)
  },
  "loaf": { (S: Plating) -> Void in
    let g = S.g
    g.at(0, 0, 1.08, -0.1, { () -> Void in
      if g.r() < 0.55 { board(g, 740, 480) } else { g.at(0, 0, 1.12, 0, { () -> Void in paper(g, 640, 400) }) }
      let col: String = n(S, rx(#"choc"#)) ? "#5e321d" : "#b0672a"
      let p = g.shape([[-300.0, -96.0], [-200.0, -130.0], [0.0, -138.0], [70.0, -126.0], [82.0, 0.0], [70.0, 130.0], [0.0, 140.0], [-200.0, 132.0], [-300.0, 98.0], [-318.0, 0.0]], 5)
      g.drop(p, 14, 19, 0.32)
      g.body(p, col, 190, BodyLook(dir: 0.1, n: 56, v: 10, w: 0.11, x: -120))
      g.wax([[-280.0, 0.0], [-180.0, -14.0], [-80.0, 10.0], [50.0, -4.0]], tint2(col, 48), 34, WaxLook(dry: 0.4))
      g.wax([[-280.0, -8.0], [-180.0, -22.0], [-80.0, 0.0], [50.0, -14.0]], tint2(col, -28), 7, WaxLook(a: 0.7))
      let t: String? = topOf(S, ["banana", "nut", "chocolate", "blueberry", "lemon", "orange", "apple"])
      if !(t ?? "").isEmpty && t! != "banana" {
        for q50 in g.strew(13, 120, 46) {
          let u = q50[0]
          let v = q50[1]
          g.at(-120 + u * 1.3, v * 0.8, 0.7, g.n(0, 6), { () -> Void in FOOD[t!]!.bit(g) })
        }
      }
      if t == "banana" { for u in [-230.0, -150.0, -70.0, 10.0] { g.at(u, g.n(-8, 8), 1.4, 0, { () -> Void in FOOD["banana"]!.bit(g) }) } }
      for q51 in [[158.0, 0.05], [262.0, 0.2]] {
        let x = q51[0]
        let tt = q51[1]
        g.at(x, g.n(-10, 20), 1, tt, { () -> Void in
          let q = g.shape([[-46.0, -112.0], [0.0, -126.0], [46.0, -112.0], [54.0, 0.0], [48.0, 112.0], [0.0, 120.0], [-48.0, 112.0], [-54.0, 0.0]], 3)
          g.drop(q, 11, 14, 0.3)
          g.body(q, tint2(col, -12), 100, BodyLook(n: 12))
          g.body(g.shape([[-36.0, -100.0], [0.0, -112.0], [36.0, -100.0], [42.0, 0.0], [38.0, 100.0], [0.0, 106.0], [-38.0, 100.0], [-42.0, 0.0]], 3), n(S, rx(#"choc"#)) ? "#8a5433" : "#f0cf93", 90, BodyLook(n: 20, v: 6, w: 0.12))
          g.dabs(g.strew(26, 86, 16).map { (p0: [Double]) -> [Double] in
            let u = p0[0]
            let v = p0[1]
            return [u * 0.4, v]
          }, n(S, rx(#"choc"#)) ? ["#4e2a18"] : ["#c99a58", "#7a4a22"], 8, 6)
        })
      }
    })
    crumbs(g, "#c99250", 320)
  },
  "cupcake": { (S: Plating) -> Void in
    let g = S.g
    if g.r() < 0.5 { plate(g, S.ware) } else { g.at(0, 0, 1.1, 0, { () -> Void in board(g, 760, 660) }) }
    let plain = n(S, rx(#"muffin"#))
    let t: String? = topOf(S, SWEET)
    let papers: [String] = [S.ware.a, S.ware.b, "#e8879a", "#5f9aa8"]
    for q52 in ((([[-140.0, -140.0], [120.0, -160.0], [-180.0, 90.0], [40.0, 30.0], [190.0, 120.0], [-40.0, 230.0]])).slice(0, 5)).entries() {
      let i = q52.0
      let x = q52.1[0]
      let y = q52.1[1]
      g.at(x, y, 1.05, g.n(0, 6), { () -> Void in
        let c = papers[i % 4]
        let l = made(40) { (k: Double) -> [Double] in
          let a = k / 40 * TAU
          let d: Double = k % 2 != 0 ? 98.0 : 110.0
          return [cos(a) * d, sin(a) * d]
        }
        let p = g.slab(l, 1.5)
        g.drop(p, 11, 14, 0.3)
        g.body(p, c, 100, BodyLook(n: 10))
        for k in stride(from: 0.0, to: 20, by: 1) {
          let a = k / 20 * TAU
          g.ink([[cos(a) * 82, sin(a) * 82], [cos(a) * 106, sin(a) * 106]], tint2(c, 42), 4, 0.8)
        }
        if plain {
          _ = bun(g, 90, S.sauce == "#5b3322" ? "#7a4a2e" : "#d99a4c", 88, 0.05)
          for q53 in g.strew(7, 62, 32) {
            let u = q53[0]
            let v = q53[1]
            g.at(u, v, 0.6, g.n(0, 6), { () -> Void in (FOOD[t ?? "chocolate"]!).bit(g) })
          }
        } else {
          swirl(g, 94, i % 2 != 0 ? "#fdf3e2" : S.sauce)
          if i % 2 == 0 || (t ?? "").isEmpty { sprinkles(g, g.strew(18, 76, 18)) }
          if !(t ?? "").isEmpty { g.at(0, -4, 0.95 * min(1, FOOD[t!]!.size ?? 1), 0, { () -> Void in FOOD[t!]!.bit(g) }) }
        }
      })
    }
  },
  "cake": { (S: Plating) -> Void in
    let g = S.g
    let R = 268.0
    plate(g, S.ware)
    let cut = 0.62
    let p = Path2D()
    let l = g.arc(R, 0.9 + cut, 0.9 + TAU)
    p.moveTo(0, 0)
    for q54 in l {
      let x = q54[0]
      let y = q54[1]
      p.lineTo(x + g.n(-2, 2), y + g.n(-2, 2))
    }
    p.closePath()
    g.drop(p, 16, 21, 0.32)
    g.body(p, S.sauce, R, BodyLook(n: 80, v: 5, w: 0.12))
    g.within(p, { () -> Void in
      for i in stride(from: 0.0, to: 26, by: 1) {
        let a = g.n(0, TAU)
        let d = g.n(20, R * 0.9)
        g.wax(g.arc(d, a, a + g.n(0.6, 1.5)), tint2(S.sauce, g.n(4, 26)), g.n(9, 18), WaxLook(dry: 0.5, a: 0.6))
      }
    })
    let crumb: String = n(S, rx(#"choc|black forest"#)) || S.sauce == "#5b3322" ? "#5a3020" : n(S, rx(#"red velvet"#)) ? "#a82c2c" : n(S, rx(#"carrot|coffee|tiramisu"#)) ? "#b0733a" : "#efc67c"
    for a in [0.9, 0.9 + cut] { g.wax([[cos(a) * 16, sin(a) * 16], [cos(a) * R * 0.97, sin(a) * R * 0.97]], crumb, 21, WaxLook(dry: 0.25)) }
    g.at(cos(0.9 + cut / 2) * 128, sin(0.9 + cut / 2) * 128, 1, 0.9 + cut / 2, { () -> Void in
      let q = g.shape([[-108.0, 0.0], [90.0, -72.0], [106.0, 0.0], [90.0, 72.0]], 4)
      g.drop(q, 10, 13, 0.28)
      g.body(q, crumb, 90, BodyLook(n: 18))
      g.body(g.shape([[-92.0, -4.0], [84.0, -64.0], [98.0, -4.0], [84.0, 56.0]], 3), S.sauce == "#5b3322" ? "#7a4a30" : S.sauce, 80, BodyLook(n: 12))
      g.at(66, -4, 0.8, 0, { () -> Void in swirl(g, 38, "#fff6e4") })
    })
    let t: String? = topOf(S, SWEET.concat("lemon"))
    let m = 15.0
    for i in stride(from: 0.0, to: m, by: 1) {
      let a = 0.9 + cut + 0.16 + i / m * (TAU - cut - 0.1)
      g.at(cos(a) * R * 0.84, sin(a) * R * 0.84, 1, a, { () -> Void in
        swirl(g, 31, "#fff6e4")
        if !(t ?? "").isEmpty && i % 2 == 0 { g.at(0, 0, 0.55 * min(1, FOOD[t!]!.size ?? 1), 0, { () -> Void in FOOD[t!]!.bit(g) }) }
      })
    }
    if !(t ?? "").isEmpty {
      for q55 in g.strew(9, R * 0.5, 62).filter { (p0: [Double]) -> Bool in
        let x = p0[0]
        let y = p0[1]
        let a = (atan2(y, x) + TAU) % TAU
        return a < 0.75 || a > 0.95 + cut
      } {
        let x = q55[0]
        let y = q55[1]
        g.at(x, y, (FOOD[t!]!.size ?? 1) * 1.05, g.n(0, 6), { () -> Void in FOOD[t!]!.bit(g) })
      }
    } else {
      g.dabs(g.strew(34, R * 0.55, 22).filter { (p0: [Double]) -> Bool in
        let x = p0[0]
        let y = p0[1]
        let a = (atan2(y, x) + TAU) % TAU
        return a < 0.75 || a > 0.95 + cut
      }, ["#7a4a2e", "#fff6e2"], 17, 7)
    }
  },
  "pancake": { (S: Plating) -> Void in
    let g = S.g
    let w = n(S, rx(#"waffle"#))
    plate(g, S.ware)
    for q56 in [[26.0, 30.0, 232.0], [-14.0, 10.0, 226.0], [8.0, -10.0, 220.0]] {
      let x = q56[0]
      let y = q56[1]
      let r = q56[2]
      g.at(x, y, 1, g.n(0, 6), { () -> Void in
        if !w { _ = bun(g, r, "#dc9c4a", r * 0.98, 0.02) } else {
          let p = g.blob(r, r, 0.015)
          g.drop(p, 12, 16, 0.28)
          g.body(p, "#d89640", r, BodyLook(n: 40, w: 0.1))
          g.within(p, { () -> Void in
            for i in stride(from: -5.0, through: 5, by: 1) {
              for j in stride(from: -5.0, through: 5, by: 1) {
                let q = g.slab([[i * 46 - 16, j * 46 - 16], [i * 46 + 16, j * 46 - 16], [i * 46 + 16, j * 46 + 16], [i * 46 - 16, j * 46 + 16]], 2)
                g.fill(q, tint("#a86422", g.n(-5, 5)))
                g.ink([[i * 46 - 14, j * 46 + 15], [i * 46 + 14, j * 46 + 15]], "#f0c078", 4, 0.7)
              }
            }
          })
        }
      })
    }
    let s = g.shape(made(13) { (i: Double) -> [Double] in
      let a = i / 13 * TAU
      let d: Double = i % 4 == 0 ? g.n(150, 196) : g.n(112, 142)
      return [cos(a) * d, sin(a) * d]
    })
    g.body(s, n(S, rx(#"choc"#)) ? "#5a2f1c" : "#b9661c", 130, BodyLook(n: 26, v: 9))
    g.wax(g.arc(84, 3.2, 4.9), "#f3bd6a", 12, WaxLook(a: 0.75))
    let t = (S.`in`.filter { (x: String) -> Bool in return SWEET.contains(x) }).slice(0, 2)
    for x in t.len != 0 ? t : ["blueberry", "strawberry"] {
      for q57 in g.strew(x == "blueberry" ? 10.0 : 5.0, 118, x == "blueberry" ? 34.0 : 60.0) {
        let u = q57[0]
        let v = q57[1]
        g.at(u, v, (FOOD[x]!.size ?? 1) * 1.05, g.n(0, 6), { () -> Void in FOOD[x]!.bit(g) })
      }
    }
    g.at(4, -8, 1.5, 0.3, { () -> Void in FOOD["butter"]!.bit(g) })
    g.dabs(g.strew(6, 380, 90).filter { (p: [Double]) -> Bool in return hypotOf(p) > 280 }, ["#b9661c"], 12, 9)
  },
  "donut": { (S: Plating) -> Void in
    let g = S.g
    let j = n(S, rx(#"jalebi"#))
    plate(g, S.ware)
    if j {
      for q58 in g.strew(7, 200, 128) {
        let x = q58[0]
        let y = q58[1]
        g.at(x, y, 1, g.n(0, 6), { () -> Void in
          let p: [[Double]] = made(30) { (i: Double) -> [Double] in
            let t = i / 30 * TAU * 3
            let d = 18 + i * 2.7
            return [cos(t) * d + g.n(-4, 4), sin(t) * d + g.n(-4, 4)]
          }
          g.wax(p, "#a8440c", 23, WaxLook(dry: 0.02))
          g.wax(p, "#ee8a1e", 16, WaxLook(dry: 0.05))
          g.wax(p.map { (p0: [Double]) -> [Double] in
            let a = p0[0]
            let b = p0[1]
            return [a - 2, b - 3]
          }, "#fbd08a", 4, WaxLook(dry: 0.4, m: 2))
        })
      }
    } else {
      for q59 in (([[-142.0, -120.0], [96.0, -150.0], [-120.0, 130.0], [138.0, 92.0]])).entries() {
        let i = q59.0
        let x = q59.1[0]
        let y = q59.1[1]
        g.at(x, y, 1.05, g.n(0, 6), { () -> Void in
          let plain = n(S, rx(#"vada"#))
          let ice: String = plain ? "#c98238" : [S.sauce, "#5b3322", "#f2a0b0", "#fdf1dc"][i % 4]
          let p = g.blob(126, 124, 0.02)
          g.drop(p, 12, 16, 0.3)
          g.body(p, "#d69343", 120, BodyLook(n: 26))
          if !plain {
            let q = g.shape(made(20) { (k: Double) -> [Double] in
              let a = k / 20 * TAU
              let d = g.n(98, 115)
              return [cos(a) * d, sin(a) * d]
            })
            g.body(q, ice, 105, BodyLook(n: 26, v: 5, w: 0.13))
            g.wax(g.arc(74, 3.2, 4.8), tint2(ice, 55), 13, WaxLook(a: 0.75))
          } else { g.dabs(g.strew(30, 105, 22), ["#8c4716", "#f0c07a"], 14, 8) }
          g.body(g.blob(40, 38, 0.04), "#b87730", 36, BodyLook(n: 5))
          g.fill(g.blob(31, 30, 0.04), S.ware.base)
          g.shade(g.blob(31, 30, 0.02), "#7a5a30", 7, 9, 0.5)
          if !plain {
            let at = g.strew(34, 104, 17).filter { (q: [Double]) -> Bool in return hypotOf(q) > 50 }
            if i % 2 != 0 {
              for q60 in at.slice(0, 9) {
                let u = q60[0]
                let v = q60[1]
                g.at(u, v, 0.42, g.n(0, 6), { () -> Void in FOOD["nut"]!.bit(g) })
              }
            } else { sprinkles(g, at) }
          }
        })
      }
    }
  },
  "icecream": { (S: Plating) -> Void in
    let g = S.g
    bowl(g, S.ware, tint2(S.ware.base, S.ware.deep == true ? -22.0 : -14.0), 385)
    let t: String? = topOf(S, SWEET)
    let cols: [String] = [S.sauce, S.sauce == "#fdf1dc" ? "#f7e3b4" : "#fbeecb", has(S, "chocolate") && S.sauce != "#5b3322" ? "#7a4a30" : tint2(S.sauce, S.sauce == "#fdf1dc" ? -8.0 : 34.0)]
    for q61 in (([[-96.0, -80.0], [118.0, -44.0], [-10.0, 118.0]])).entries() {
      let i = q61.0
      let x = q61.1[0]
      let y = q61.1[1]
      g.at(x, y, 1, g.n(0, 6), { () -> Void in
        let r = 148.0
        let p = g.shape(made(22) { (k: Double) -> [Double] in
          let a = k / 22 * TAU
          let d = g.n(136, 160)
          return [cos(a) * d, sin(a) * d]
        })
        g.drop(p, 11, 15, 0.28)
        g.body(p, tint2(cols[i], -9), r, BodyLook(n: 20))
        g.body(g.blob(r * 0.86, r * 0.86, 0.03), cols[i], r * 0.8, BodyLook(n: 34, v: 6, w: 0.13))
        g.shade(g.blob(r * 0.86, r * 0.86, 0.02), tint2(cols[i], -40), -13, -16, 0.3)
        for k in stride(from: 0.0, to: 6, by: 1) {
          g.wax(g.arc(g.n(30, 110), 3 + g.n(-0.4, 0.4), 4.6), tint2(cols[i], 45), 9, WaxLook(dry: 0.5, a: 0.55))
        }
      })
    }
    for x in !(t ?? "").isEmpty ? [t!] : ["strawberry"] {
      for q62 in g.strew(7, 210, 90) {
        let u = q62[0]
        let v = q62[1]
        g.at(u, v, FOOD[x]!.size ?? 1, g.n(0, 6), { () -> Void in FOOD[x]!.bit(g) })
      }
    }
    g.wax([[-190.0, -110.0], [-70.0, -40.0], [20.0, -100.0], [110.0, 10.0], [190.0, -20.0]], n(S, rx(#"caramel|mango"#)) ? "#d98a24" : "#5b2f1c", 17, WaxLook(dry: 0.1))
    g.at(196, -196, 1.15, 0.8, { () -> Void in
      let p = g.slab([[-150.0, -27.0], [150.0, -27.0], [150.0, 27.0], [-150.0, 27.0]], 3)
      g.drop(p, 9, 12, 0.3)
      g.body(p, "#dba55c", 130, BodyLook(dir: 0, n: 16, w: 0.08))
      for i in stride(from: -5.0, through: 5, by: 1) { g.ink([[i * 27 - 14, -25.0], [i * 27 + 14, 25.0]], "#a86c2c", 3, 0.7) }
    })
  },
  "pudding": { (S: Plating) -> Void in
    let g = S.g
    let balls = n(S, rx(#"gulab|rosogolla|rasgulla|rasmalai|ladd"#))
    let dark = n(S, rx(#"gulab"#))
    let dry = n(S, rx(#"ladd|sandesh"#))
    let flan = n(S, rx(#"caramel|flan|creme"#))
    if flan {
      plate(g, S.ware)
      g.body(g.blob(262, 258, 0.04), "#b3621b", 250, BodyLook(n: 30))
      let p = g.blob(200, 198, 0.012)
      g.drop(p, 13, 17, 0.3)
      g.body(p, "#f1c25a", 190, BodyLook(n: 30))
      g.body(g.blob(166, 164, 0.02), "#a8551a", 160, BodyLook(n: 34, v: 9))
      g.wax(g.arc(118, 3.2, 4.9), "#f2bd6c", 18, WaxLook(a: 0.8))
    } else if dry { plate(g, S.ware) } else {
      bowl(g, S.ware, balls && dark ? "#c9791f" : S.sauce, 385, { () -> Void in
        if balls && dark { gravy(g, 312, "#cf8226", "#f3c46a") } else {
          for i in stride(from: 0.0, to: 40, by: 1) {
            let a = g.n(0, 6)
            let d = g.n(10, 300)
            g.wax(g.arc(d, a, a + g.n(0.5, 1.3)), tint2(S.sauce, g.n(-7, 22)), g.n(14, 28), WaxLook(dry: 0.5, a: 0.5))
          }
        }
      })
    }
    if balls {
      for q63 in g.strew(7, dry ? 200.0 : 190.0, 146) {
        let x = q63[0]
        let y = q63[1]
        g.at(x, y, 0.86, 0, { () -> Void in
          let c: String = dark ? "#7a3514" : dry ? "#e9a030" : "#fbf5e6"
          let p = g.blob(84, 82, 0.02)
          g.drop(p, 9, 12, 0.27)
          g.body(p, c, 80, BodyLook(n: 24, v: 7))
          g.shade(p, tint2(c, -40), -11, -13, 0.35)
          g.wax(g.arc(48, 3.2, 4.7), tint2(c, 60), 11, WaxLook(a: 0.75))
        })
      }
    }
    let t = (S.`in`.filter { (x: String) -> Bool in return SWEET.contains(x) }).slice(0, 3)
    for x in t.len != 0 ? t : ["nut"] {
      for q64 in g.strew(min(16, FOOD[x]!.many! + 6), flan ? 150.0 : 250.0, 54) {
        let u = q64[0]
        let v = q64[1]
        g.at(u, v, (FOOD[x]!.size ?? 1) * 0.95, g.n(0, 6), { () -> Void in FOOD[x]!.bit(g) })
      }
    }
    g.dabs(g.strew(26, 220, 20), ["#7fa04a", "#c9562a"], 13, 5)
  },
  "pie": { (S: Plating) -> Void in
    let g = S.g
    let R = 320.0
    let t: String? = topOf(S, SWEET)
    let fill: String = n(S, rx(#"quiche"#)) ? "#f3cf6b" : t == "blueberry" ? "#4a3a78" : t == "strawberry" ? "#c22f3a" : t == "mango" ? "#f0a02a" : t == "chocolate" ? "#5a3020" : n(S, rx(#"pumpkin"#)) ? "#c9702a" : "#d08a34"
    let w = 58.0
    g.drop(g.blob(R * 1.1, R * 1.1, 0.01), 15, 20, 0.3)
    g.body(g.blob(R * 1.1, R * 1.1, 0.01), S.ware.a, R, BodyLook(n: 20))
    let edge = g.shape(made(56) { (i: Double) -> [Double] in
      let a = i / 56 * TAU
      let d = R * (i % 2 != 0 ? 1.04 : 0.98)
      return [cos(a) * d, sin(a) * d]
    })
    g.body(edge, "#dea04e", R, BodyLook(n: 40, v: 8, w: 0.1))
    let q = g.blob(R * 0.85, R * 0.85, 0.01)
    g.body(q, fill, R * 0.8, BodyLook(n: 40, v: 8, w: 0.12))
    g.within(q, { () -> Void in
      if !(t ?? "").isEmpty {
        for q65 in g.strew(20, R * 0.8, 62) {
          let u = q65[0]
          let v = q65[1]
          g.at(u, v, FOOD[t!]!.size ?? 1, g.n(0, 6), { () -> Void in FOOD[t!]!.bit(g) })
        }
      }
      if !(n(S, rx(#"tart|quiche|crumble|pumpkin|choc"#))) {
        for v in [0.0, 1.0] {
          for i in stride(from: -2.0, through: 2, by: 1) {
            let o = i * 116
            let p: [[Double]] = v != 0 ? [[o, -R], [o + g.n(-4, 4), 0.0], [o, R]] : [[-R, o], [0.0, o + g.n(-4, 4)], [R, o]]
            g.wax(p.map { (p0: [Double]) -> [Double] in
              let x = p0[0]
              let y = p0[1]
              return [x + 6, y + 8]
            }, "#3a2018", w, WaxLook(dry: 0, a: 0.24))
            g.wax(p, "#e3aa58", w, WaxLook(dry: 0.08, v: 7))
            g.wax(p.map { (p0: [Double]) -> [Double] in
              let x = p0[0]
              let y = p0[1]
              return [x - 9, y - 9]
            }, "#f8d79a", 9, WaxLook(dry: 0.5, a: 0.8))
          }
        }
      } else if n(S, rx(#"crumble"#)) {
        for q66 in g.strew(80, R * 0.8, 26) {
          let x = q66[0]
          let y = q66[1]
          g.body(g.blob(g.n(12, 26), g.n(10, 20), 0.16, x, y), "#dfa95c", 18, BodyLook(n: 3, x: x, y: y))
        }
      } else if n(S, rx(#"quiche"#)) { pieces(S, R * 0.72, ThingBit(or: ["tomato", "broccoli"])) }
    })
    for i in stride(from: 0.0, to: 40, by: 1) {
      let a = i / 40 * TAU
      g.ink([[cos(a) * R * 0.88, sin(a) * R * 0.88], [cos(a + 0.04) * R * 0.99, sin(a + 0.04) * R * 0.99]], "#a5641f", 5, 0.65)
    }
  },
  "coffee": { (S: Plating) -> Void in
    let g = S.g
    plate(g, S.ware, 395)
    g.at(0, 0, 1, g.n(-0.7, 0.2), { () -> Void in
      let l: [[Double]] = [[196.0, -46.0], [292.0, -58.0], [318.0, 0.0], [292.0, 58.0], [196.0, 46.0]]
      g.wax(l.map { (p0: [Double]) -> [Double] in
        let x = p0[0]
        let y = p0[1]
        return [x + 12, y + 15]
      }, "#2a2026", 32, WaxLook(dry: 0, a: 0.3))
      g.wax(l, S.ware.a, 33, WaxLook(dry: 0.05))
      g.wax(l.map { (p0: [Double]) -> [Double] in
        let x = p0[0]
        let y = p0[1]
        return [x - 4, y - 5]
      }, tint2(S.ware.a, 45), 8, WaxLook(a: 0.7))
    })
    let p = g.blob(224, 222, 0.012)
    g.drop(p, 17, 22, 0.32)
    g.body(p, S.ware.a, 210, BodyLook(n: 24, v: 5))
    g.body(g.blob(204, 202, 0.012), S.ware.base, 200, BodyLook(n: 10, v: 3))
    let q = g.blob(180, 178, 0.012)
    g.body(q, S.sauce, 170, BodyLook(n: 34, v: 6, w: 0.13))
    g.within(q, { () -> Void in
      let m = tint2("#fff3dc", 0)
      if n(S, rx(#"latte|capp|flat|matcha|mocha|hot choc|cocoa|coffee"#)) && !(n(S, rx(#"black|espresso|\btea\b"#))) {
        for i in stride(from: 0.0, to: 5, by: 1) {
          let y = 74 - i * 36
          let w = 40 + i * 19
          g.wax([[-w, y - w * 0.42], [-w * 0.45, y + 5], [0.0, y + 17], [w * 0.45, y + 5], [w, y - w * 0.42]], m, 17, WaxLook(dry: 0.12))
        }
        g.wax([[0.0, 106.0], [0.0, 20.0], [0.0, -104.0]], S.sauce, 7, WaxLook(a: 0.8))
      } else {
        for i in stride(from: 0.0, to: 8, by: 1) {
          g.wax(g.arc(g.n(50, 160), g.n(0, 6), g.n(6.6, 7.4)), tint2(S.sauce, 30), 9, WaxLook(dry: 0.5, a: 0.55))
        }
        if n(S, rx(#"masala|chai"#)) { g.at(16, 12, 0.85, 0, { () -> Void in spice(g) }) }
      }
    })
    g.shade(q, tint2(S.sauce, -50), 11, 14, 0.4)
    for q67 in [[-266.0, 150.0, 0.6], [-196.0, 236.0, 0.25]] {
      let x = q67[0]
      let y = q67[1]
      let t = q67[2]
      g.at(x, y, 1, t, { () -> Void in
        let b = g.slab([[-72.0, -40.0], [70.0, -42.0], [73.0, 40.0], [-70.0, 42.0]], 4)
        g.drop(b, 9, 12, 0.3)
        g.body(b, "#dba35a", 66, BodyLook(n: 18))
        g.dabs([[-40.0, -18.0], [0.0, -20.0], [40.0, -18.0], [-40.0, 18.0], [0.0, 20.0], [40.0, 17.0], [-20.0, 0.0], [20.0, 0.0]], ["#a5682c"], 6, 7)
        g.edge([[-58.0, -28.0], [56.0, -30.0], [58.0, 28.0], [-56.0, 30.0]], "#b87a38", 3.5, 0.7)
      })
    }
  },
  "shake": { (S: Plating) -> Void in
    let g = S.g
    let t: String? = topOf(S, SWEET.concat("lemon", "lime", "avocado", "carrot", "cucumber", "beet"))
    func one(_ r: Double, _ i: Double) {
      glass(g, S.sauce, r, { () -> Void in
        let k = r / 100
        if n(S, rx(#"iced|juice|lemonade|mojito|cooler|cocktail|mocktail|punch|sharbat"#)) {
          for q68 in g.strew(5, r * 0.58, r * 0.5) {
            let x = q68[0]
            let y = q68[1]
            g.at(x, y, k, g.n(0, 3), { () -> Void in ice(g) })
          }
        } else {
          g.wax(made(22) { (j: Double) -> [Double] in
            let a = j / 22 * TAU * 2 + i
            let d = r * (0.1 + j / 22 * 0.62)
            return [cos(a) * d, sin(a) * d]
          }, tint2(S.sauce, 40), 13 * k, WaxLook(dry: 0.3, a: 0.75))
        }
      })
      if n(S, rx(#"boba|bubble"#)) {
        for q69 in g.strew(13, r * 0.6, 24) {
          let x = q69[0]
          let y = q69[1]
          g.fill(g.blob(12, 12, 0.03, x, y), "#2d1a18")
        }
      }
      if !(t ?? "").isEmpty {
        for q70 in g.strew(t! == "blueberry" ? 6.0 : 3.0, r * 0.42, r * 0.4).entries() {
          let j = q70.0
          let x = q70.1[0]
          let y = q70.1[1]
          g.at(x, y, min(1.2, FOOD[t!]!.size ?? 1) * r / 160, j * 2, { () -> Void in (t! == "lemon" ? lemon : t! == "lime" ? lime : FOOD[t!]!.bit)(g) })
        }
      }
      g.at(r * 0.34, -r * 0.4, r / 170, -0.7, { () -> Void in
        leaf(g, "#4b9a45", 56, 27)
        g.at(26, 34, 0.9, 1, { () -> Void in leaf(g, "#2f7a3a", 52, 25) })
      })
      g.at(0, 0, 1, -0.9 + i * 0.6, { () -> Void in
        g.wax([[r * 0.1, r * 0.2], [r * 0.75, r * 0.2], [r * 1.65, r * 0.2]], "#fbf3e2", r * 0.13, WaxLook(dry: 0.02))
        for j in stride(from: 0.0, to: 9, by: 1) {
          g.wax([[r * (0.16 + j * 0.17), r * 0.14], [r * (0.21 + j * 0.17), r * 0.26]], "#cf3a34", r * 0.06, WaxLook(dry: 0.05, m: 3))
        }
      })
    }
    plate(g, S.ware, 390)
    g.at(-88, -74, 1, 0, { () -> Void in one(210, 0) })
    g.at(190, 178, 1, 0, { () -> Void in one(158, 2) })
  },
  "jar": { (S: Plating) -> Void in
    let g = S.g
    if g.r() < 0.6 { plate(g, S.ware, 400) } else { g.at(0, 0, 1.05, -0.08, { () -> Void in board(g, 760, 640) }) }
    let p = g.blob(262, 260, 0.01)
    g.drop(p, 17, 23, 0.32)
    g.body(p, "#dfe9e6", 250, BodyLook(n: 14, v: 3))
    g.edge(g.ring(254, 252, 0.008), "#ffffff", 11, 0.9)
    let q = g.blob(222, 220, 0.012)
    g.body(q, S.sauce, 210, BodyLook(n: 44, v: 7, w: 0.13))
    g.within(q, { () -> Void in
      for i in stride(from: 0.0, to: 24, by: 1) {
        let a = g.n(0, 6)
        let d = g.n(20, 210)
        g.wax(g.arc(d, a, a + g.n(0.6, 1.4)), tint2(S.sauce, g.n(-14, 26)), g.n(12, 26), WaxLook(dry: 0.5, a: 0.55))
      }
      if n(S, rx(#"oat|granola|muesli"#)) { g.dabs(g.strew(150, 214, 12), ["#dcb67c", "#c7924e", "#f1dcae"], 21, 12) }
    })
    pieces(S, 190, ThingBit(skip: ["oil", "flour", "milk", "honey", "rice", "garlic", "onion", "butter", "bread", "spice"], or: n(S, rx(#"oat|granola|parfait|muesli"#)) ? ["blueberry", "strawberry"] : [], more: 1.4))
    if n(S, rx(#"pickle|achar|chil|chutney"#)) { g.dabs(g.strew(50, 195, 15), ["#4a2a16", "#c23a1c", "#f0c25a"], 9, 7) }
    g.shade(q, tint2(S.sauce, -50), 14, 18, 0.4)
    g.at(90, 80, 1.5, -0.8, { () -> Void in spoon(g) })
  },
  "fries": { (S: Plating) -> Void in
    let g = S.g
    let pop = n(S, rx(#"popcorn"#))
    if g.r() < 0.5 { plate(g, S.ware) } else { g.at(0, 0, 1.15, 0.06, { () -> Void in paper(g) }) }
    if pop {
      for q71 in g.strew(76, 276, 46) {
        let x = q71[0]
        let y = q71[1]
        g.at(x, y, 1, g.n(0, 6), { () -> Void in
          for q72 in [[-13.0, -7.0], [13.0, -9.0], [1.0, 13.0]] {
            let u = q72[0]
            let v = q72[1]
            let p = g.blob(20, 18, 0.12, u, v)
            g.body(p, g.pick(["#fff7df", "#fbe6ab"]), 18, BodyLook(n: 3, x: u, y: v))
            g.shade(p, "#c98f3a", -4, -5, 0.4)
          }
          g.fill(g.blob(5, 5), "#c0782a")
        })
      }
    } else {
      fries(g, 236, 58)
      fries(g, 170, 26)
    }
    g.dabs(g.strew(46, 250, 18), ["#fffdf5", "#c43a20"], 6, 5)
    herbs(S, 250, 22, 0)
    if !pop {
      g.at(188, 150, 1.3, 0, { () -> Void in dip(g, "#c9341f") })
      g.at(-222, -160, 1.15, 0, { () -> Void in dip(g, "#f8ecc6", "#5c8a3c") })
    }
  },
  "sushi": { (S: Plating) -> Void in
    let g = S.g
    g.at(0, 0, 1.08, -0.08, { () -> Void in
      board(g, 790, 600)
      let l = S.`in`.filter { (x: String) -> Bool in return ["fish", "prawn", "avocado", "cucumber", "carrot", "egg", "mango", "paneer"].contains(x) }
      let cols: [String: String] = [
        "fish": "#f0825c",
        "prawn": "#f59a7c",
        "avocado": "#a9c65a",
        "cucumber": "#6fa045",
        "carrot": "#ee8128",
        "egg": "#f6c64a",
        "mango": "#f8a92a",
        "paneer": "#f5e6c4"
      ]
      let mid: [String] = l.len != 0 ? l : ["cucumber", "avocado", "carrot"]
      for i in stride(from: 0.0, to: 4, by: 1) {
        for j in stride(from: 0.0, to: 2, by: 1) {
          g.at(-262 + i * 128 + g.n(-6, 6), -40 + j * 150 + g.n(-6, 6), 1, g.n(0, 6), { () -> Void in
            let p = g.blob(60, 59, 0.02)
            g.drop(p, 9, 12, 0.3)
            g.body(p, "#26372f", 58, BodyLook(n: 9))
            g.body(g.blob(51, 50, 0.02), "#fbf6e8", 48, BodyLook(n: 5, v: 3))
            g.dabs(g.strew(34, 45, 8), ["#fffdf6", "#ded2b4"], 12, 6)
            mid.slice(0, 3).forEachI { (x: String, k: Double) -> Void in
              let a = k / min(3, mid.len) * TAU
              let d: Double = mid.len > 1 ? 13.0 : 0.0
              let q = g.slab([[-13.0, -12.0], [12.0, -13.0], [13.0, 12.0], [-12.0, 13.0]].map { (p0: [Double]) -> [Double] in
                let u = p0[0]
                let v = p0[1]
                return [u + cos(a) * d, v + sin(a) * d]
              }, 3)
              g.body(q, cols[x]!, 13, BodyLook(n: 3))
            }
          })
        }
      }
      if has(S, "fish") || has(S, "prawn") {
        for i in stride(from: 0.0, to: 3, by: 1) {
          g.at(-230 + i * 170, -200, 1, 0.12, { () -> Void in
            let p = g.blob(76, 42, 0.03, 0, 7)
            g.drop(p, 8, 11, 0.28)
            g.body(p, "#fbf6e8", 70, BodyLook(n: 6))
            g.dabs(g.strew(26, 60, 10).map { (p0: [Double]) -> [Double] in
              let a = p0[0]
              let b = p0[1]
              return [a, b * 0.5 + 12]
            }, ["#e4d8ba"], 12, 6)
            g.body(g.shape([[-84.0, -8.0], [-40.0, -36.0], [40.0, -34.0], [84.0, -6.0], [50.0, 26.0], [-44.0, 26.0]], 2), "#f0825c", 76, BodyLook(dir: 1.2, n: 12))
            for k in stride(from: -2.0, to: 3, by: 1) {
              g.wax([[k * 28 - 8, -26.0], [k * 28 + 8, 0.0], [k * 28 - 4, 22.0]], "#fbcdb4", 6, WaxLook(dry: 0.3))
            }
          })
        }
      }
      g.at(296, 110, 1.05, 0, { () -> Void in bowlOf(g, S.ware.base, "#3a1f18", S.ware.rim) })
      g.at(286, -50, 1, 0, { () -> Void in
        g.body(g.blob(36, 30, 0.12), "#8fb84a", 30, BodyLook(n: 10))
        g.at(-6, 74, 0.8, 0, { () -> Void in g.body(g.blob(40, 30, 0.14), "#f4a8a0", 34, BodyLook(n: 12)) })
      })
    })
    g.at(40, 340, 1.05, 1.5, { () -> Void in chopsticks(g) })
  },
  "veg": { (S: Plating) -> Void in
    let g = S.g
    let l = S.`in`.filter { (x: String) -> Bool in return (FOOD[x]?.many ?? 0) != 0 && !HIDDEN.contains(x) && FOOD[x]!.dust != true && !(["lemon", "lime", "chilli", "greenchilli"].contains(x)) }
    let main: [String] = l.len != 0 ? l : ["pepper", "broccoli", "carrot", "mushroom"]
    let long = main[0] == "okra"
    plate(g, S.ware)
    if long {
      for q73 in ((g.strew(20, 226, 66) + g.strew(15, 180, 62) + g.strew(8, 110, 62))).entries() {
        let i = q73.0
        let x = q73.1[0]
        let y = q73.1[1]
        g.at(x * 1.05, y, 1.42, (i % 5 != 0 ? 0.6 : 2.0) + g.n(-0.6, 0.6), { () -> Void in
          FOOD["okra"]!.raw!(g)
          g.dabs(g.strew(4, 40, 18).map { (p0: [Double]) -> [Double] in
            let a = p0[0]
            let b = p0[1]
            return [a * 1.3, b * 0.25]
          }, ["#e8c78a", "#8a5a26", "#f6e2b0"], 11, 7)
        })
      }
    } else {
      for r in stride(from: 0.0, to: 3, by: 1) {
        for q74 in g.strew([26.0, 22.0, 12.0][r], [240.0, 205.0, 130.0][r], 66).entries() {
          let i = q74.0
          let x = q74.1[0]
          let y = q74.1[1]
          let f = main[i % main.len]
          let small = FOOD[f]!.many! > 13
          for k in stride(from: 0.0, to: (small ? 3.0 : 1.0), by: 1) {
            g.at(x + (small ? g.n(-28, 28) : 0.0), y + (small ? g.n(-28, 28) : 0.0), (FOOD[f]!.size ?? 1) * 1.12, g.n(0, 6), { () -> Void in FOOD[f]!.bit(g) })
          }
        }
      }
    }
    if has(S, "onion") {
      for q75 in g.strew(5, 220, 100) {
        let x = q75[0]
        let y = q75[1]
        g.at(x, y, 0.9, 0, { () -> Void in FOOD["onion"]!.bit(g) })
      }
    }
    herbs(S, 245, 34, 2)
    if has(S, "chilli") {
      for q76 in g.strew(6, 220, 70) {
        let x = q76[0]
        let y = q76[1]
        g.at(x, y, 0.7, 0, { () -> Void in FOOD["chilli"]!.bit(g) })
      }
    }
    g.dabs(g.strew(40, 240, 16), ["#4a2a16", "#f3dda2"], 7, 6)
    if long || g.r() < 0.5 { g.at(206, 148, 1.3, 0, { () -> Void in dip(g, "#f8f0d8", "#5c8a3c") }) }
  },
  "pot": { (S: Plating) -> Void in
    let g = S.g
    pan(g, S.pot, S.sauce, 380, { () -> Void in gravy(g, 330, S.sauce) })
    pieces(S, 292, ThingBit(or: ["potato", "carrot", "peas"], k: 1.08, more: 1.15, max: 6, sunk: S.sauce))
    herbs(S, 285, 42, 3)
    g.at(150, -120, 1.35, 0.75, { () -> Void in spoon(g, "#c99058") })
  }
]
/// A smaller plate for the other side of the table: one helping of the same thing, or what goes with it.
func helping(_ S: Plating, _ id: String) {
  let g = S.g
  if ["pasta", "noodles", "ramen", "salad", "burger", "sandwich", "coffee", "donut", "pudding", "icecream", "pancake", "taco", "momo", "shake", "cookie", "cupcake", "samosa"].contains(id) {
    PAINT[id]!(S)
    return
  }
  if id == "pizza" || id == "fries" {
    PAINT["salad"]!(Plating(g: S.g, name: S.name, in: ["tomato", "cucumber", "olive"].filter { (x: String) -> Bool in return id == "fries" ? x != "olive" : true }, ware: S.ware, pot: S.pot, sauce: S.sauce))
    return
  }
  if id == "roti" {
    PAINT["curry"]!(Plating(g: S.g, name: S.name, in: S.`in`.filter { (x: String) -> Bool in return ["potato", "paneer", "chicken", "peas"].contains(x) }, ware: S.ware, pot: S.pot, sauce: S.sauce))
    return
  }
  if id == "dosa" {
    PAINT["dal"]!(Plating(g: S.g, name: "sambar", in: ["carrot", "tomato"], ware: S.ware, pot: S.pot, sauce: "#dd9a33"))
    return
  }
  plate(g, S.ware)
  if id == "omelette" {
    for q77 in [[-96.0, -70.0, -0.4], [84.0, -34.0, 0.25], [-10.0, 112.0, 1.2]] {
      let x = q77[0]
      let y = q77[1]
      let t = q77[2]
      g.at(x, y, 1.75, t, { () -> Void in FOOD["bread"]!.raw!(g) })
    }
    return
  }
  if ["curry", "dal", "pot", "kebab", "fishplate", "biryani", "veg"].contains(id) {
    let own = id == "biryani"
    let c: [String] = own ? grains(S) : ["#fbf4df", "#f3e4bd", "#fffdf3", "#e9d3a0"]
    g.body(g.blob(212, 196, 0.08), tint2(c[0], -14), 200, BodyLook(n: 16))
    rice(g, 205, c, 900)
    if own { pieces(S, 170, ThingBit(or: ["peas"], more: 1.3)) }
    herbs(S, 190, 22, 2)
    g.at(150, 150, 1.2, 0.8, { () -> Void in FOOD["lemon"]!.bit(g) })
    return
  }
  let x = S.`in`.find { (x: String) -> Bool in return SWEET.contains(x) && !(["chocolate", "nut", "peanut", "coconut"].contains(x)) } ?? topOf(S, ["tomato", "cucumber", "lemon", "lime", "mushroom", "avocado"]) ?? (["cake", "pie", "brownie", "loaf"].contains(id) ? "strawberry" : "tomato")
  for q78 in g.strew(min(20, FOOD[x]!.many! + 8), 215, FOOD[x]!.many! > 13 ? 38.0 : 76.0) {
    let u = q78[0]
    let v = q78[1]
    g.at(u, v, (FOOD[x]!.size ?? 1) * 1.45, g.n(0, 6), { () -> Void in FOOD[x]!.bit(g) })
  }
  herbs(S, 200, 8, 0)
}
// ── Small things kept together ──
private final class ThingBit {
  var skip: [String]?
  var or: [String]?
  var k: Double?
  var more: Double?
  var max: Double?
  var sunk: String?
  init(skip: [String]? = nil, or: [String]? = nil, k: Double? = nil, more: Double? = nil, max: Double? = nil, sunk: String? = nil) {
    self.skip = skip
    self.or = or
    self.k = k
    self.more = more
    self.max = max
    self.sunk = sunk
  }
}
