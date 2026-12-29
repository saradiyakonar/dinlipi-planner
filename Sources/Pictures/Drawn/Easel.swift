@testable import Core
import Foundation
// Paints a recipe from above, here on the Mac. The name and the ingredients decide what's on the plate, and the seed decides the plate, the cloth and where everything lies.
typealias Side = String
final class Painting {
  var name: String
  var items: [String]
  var `as`: String
  var seed: Double
  var dish: String?
  init(name: String, items: [String], as: String, seed: Double, dish: String? = nil) {
    self.name = name
    self.items = items
    self.`as` = `as`
    self.seed = seed
    self.dish = dish
  }
}
let SIZE: [String: [Double]] = [
  "card": [960.0, 1200.0],
  "cover": [1680.0, 600.0]
]
private let POTS: [String] = ["#2f4a6b", "#b8432f", "#3b3a40", "#2f6a5c", "#d08a2e", "#7a2f3f"]
/// The colour of what's in the bowl or the glass, or of the icing.
func sauceOf(_ dish: String, _ name: String, _ items: [String]) -> String {
  let n = name.toLowerCase()
  let t = ("\(n) \(items.join(" "))").toLowerCase()
  func first(_ l: [(Rx, String)], _ or: String) -> String {
    for (r, v) in l { if r.test(n) { return v } }
    for (r, v) in l { if r.test(t) { return v } }
    return or
  }
  if dish == "coffee" {
    return first([(rx(#"matcha"#), "#a3b85a"), (rx(#"hot choc|cocoa|mocha"#), "#7a4a2e"), (rx(#"\btea\b|chai|\bcha\b"#), "#c98a4c"), (rx(#"espresso|black"#), "#4a2a1a")], "#b07a4c")
  }
  if ["shake", "icecream", "pudding", "cake", "cupcake", "donut", "cookie", "brownie", "pancake", "pie", "loaf"].contains(dish) {
    return first([(rx(#"matcha|pista|green|spinach|mint|kiwi|avocado"#), "#b4cc7a"), (rx(#"choc(?!\w* ?chip)|cocoa|brownie|nutella|mocha|oreo"#), dish == "shake" ? "#8a5a3c" : "#5b3322"), (rx(#"mango|orange|pineapple"#), "#f4b23c"), (rx(#"straw|raspb|rose|red velvet|watermelon|beet"#), "#ee8f9f"), (rx(#"blueb|berry|grape|jamun|purple"#), "#9a86c4"), (rx(#"coffee|caramel|tiramisu|nolen|jaggery|gur\b"#), "#d5a468"), (rx(#"lemon|banana|turmeric|saffron|kesar"#), "#f9dc86")], "#fdf1dc")
  }
  if dish == "jar" {
    return first([(rx(#"pesto|mint|coriander|green"#), "#7a9f3e"), (rx(#"mango|honey|marmalade|orange|peanut|hummus|apricot"#), "#e2a23a"), (rx(#"oat|granola|parfait|muesli|yog"#), "#f6ead0"), (rx(#"blueb|grape|plum"#), "#5b4a8a"), (rx(#"chil|pickle|achar"#), "#b8401f")], "#c4362c")
  }
  if dish == "pasta" || dish == "pizza" {
    return first([(rx(#"pesto|spinach"#), "#7f9f3e"), (rx(#"tomato|arrab|bologn|marinara|red"#), "#c8371f"), (rx(#"white|alfredo|carbonara|mac\b|macaroni|cheese|mushroom|cream"#), "#f7e3ae")], "#c8371f")
  }
  return first([(rx(#"palak|saag|spinach|green|pesto|mint|hariyali"#), "#6f8f38"), (rx(#"coconut|korma|malai|white|rezala|moilee|mushroom|potato leek|posto"#), "#ecd29a"), (rx(#"dal|daal|lentil|mustard|shorshe|turmeric|yellow|corn|kadhi|sambar|pumpkin|khich|carrot|miso|pho|clear"#), "#e3a52f"), (rx(#"kosha|black|beef|mutton|bhuna|chole|rajma|bean"#), "#8a4220"), (rx(#"tomato|butter|makhani|laal|red|tikka|rogan|vindaloo|chil"#), "#d05a26")], dish == "ramen" ? "#d99a45" : "#cf7a2a")
}
/// Far enough from the cloth's colour to stand out on it.
private func apart(_ a: String, _ b: String) -> Bool {
  return (({ (x: [Double], y: [Double]) -> Double in return hypotOf(x.mapI { (v: Double, i: Double) -> Double in return v - y[i] }) }))(hex(a), hex(b)) > 62
}
private final class Thing {
  var r: Double
  var put: (Brush) -> Void
  var long: Bool?
  init(r: Double, put: @escaping (Brush) -> Void, long: Bool? = nil) {
    self.r = r
    self.put = put
    self.long = long
  }
}
func illustrate(_ a: Painting, _ width: Double = 1800) -> Pic {
  let name = a.name
  let items = a.items
  let seed = a.seed
  let `as` = a.`as`
  let dish = a.dish ?? guessKind(name, items)
  let got3 = SIZE[`as`]!
  let W = got3[0]
  let H = got3[1]
  let k = width / W
  let cv = canvas(rnd(W * k), rnd(H * k))
  let c = cv.c
  c.scale(k, k)
  let r: () -> Double = rand(seed * 31 + 7)
  let g = Brush(c, r)
  let same = Brush(c, rand(seed * 17 + 3))
  let G = GROUNDS[((seed % GROUNDS.len) + GROUNDS.len) % GROUNDS.len]
  let id: String = PAINT[dish] != nil ? dish : "pot"
  let inside = bitsIn(name, items, id)
  let round = guessBits(name, items, id)
  // Choices a card and a cover of the same seed share, so the two match.
  cloth(g, G, same.pick(G.kinds), W, H)
  let seen = WARES.filter { (w: Ware) -> Bool in return apart(w.base, G.col) }
  let tinted = seen.filter { (w: Ware) -> Bool in return w.deep == true }
  let got4 = same.mix(seen)
  let w1 = got4[0]
  let w2 = got4[1]
  let S: Plating = Plating(g: g, name: name, in: inside, ware: ["momo", "pudding", "icecream", "donut"].contains(id) || same.r() < 0.15 ? same.pick(tinted) : w1, pot: same.pick(POTS.filter { (p: String) -> Bool in return apart(p, G.col) }), sauce: sauceOf(id, name, items))
  let cover = `as` == "cover"
  // The dish is the big thing. On a card it sits near the middle, and on a cover it can be to one side.
  let size: Double = cover ? g.n(0.8, 0.88) : g.n(1.06, 1.17)
  let hx: Double = cover ? W * g.pick([0.3, 0.5, 0.5, 0.7]) + g.n(-30, 30) : W / 2 + g.n(-70, 70)
  let hy: Double = cover ? H / 2 + g.n(-24, 24) : H / 2 + g.n(-46, 46)
  let hr = 425 * size
  let drink = id == "coffee" || id == "shake"
  let sweet = isSweet(id, name)
  // What lies round it: the recipe's own ingredients, then a napkin, cutlery and so on.
  let raw = g.mix(round.filter { (x: String) -> Bool in return FOOD[x] != nil }).slice(0, cover ? 6.0 : 4.0).map { (x: String) -> Thing in return (Thing(r: ["prawn", "fish", "corn"].contains(x) ? 112.0 : 78.0, put: { (g: Brush) -> Void in (FOOD[x]!.raw ?? FOOD[x]!.bit)(g) })) }
  let cols = same.pick([["#f5ead4", "#d8642f"], ["#f4eada", "#3a6ea5"], ["#e9b949", "#fbf1d8"], ["#d9705a", "#f8e6cf"], ["#6f9a86", "#f3ead2"]])
  let chop = ["noodles", "ramen", "momo", "sushi"].contains(id)
  let eat: [(Brush, String) -> Void] = chop ? [spoon] : drink ? [spoon] : sweet ? [fork, spoon] : [fork, g.pick([knife, spoon])]
  let metal = same.pick(["#cfd4d6", "#d9b65c"])
  let set: Thing = Thing(r: 165, put: { (g: Brush) -> Void in
    napkin(g, cols[0], cols[1])
    eat.forEachI { (f: @escaping (Brush, String) -> Void, i: Double) -> Void in g.at((i - (eat.len - 1) / 2) * 72, -6, 0.98, g.n(-0.04, 0.04), { () -> Void in f(g, metal) }) }
  }, long: true)
  let cup: Thing = Thing(r: 96, put: { (g: Brush) -> Void in
    let d = g.pick(sweet ? ["#fbf4e4", "#b98a5a", "#f2b7bf"] : ["#8a2436", "#f3cf63", "#dfeef0", "#ee9a4a"])
    glass(g, d, 88, d == "#8a2436" ? nil : { () -> Void in
      for q5 in g.strew(3, 40, 44) {
        let x = q5[0]
        let y = q5[1]
        g.at(x, y, 0.8, g.n(0, 3), { () -> Void in ice(g) })
      }
      if d == "#f3cf63" || d == "#dfeef0" { g.at(20, 14, 0.66, 1, { () -> Void in FOOD["lemon"]!.raw!(g) }) }
    })
    if d != "#8a2436" && d != "#fbf4e4" && d != "#b98a5a" { g.at(0, 0, 0.88, g.n(-1.4, -0.4), { () -> Void in straw(g) }) }
  })
  let bloom: Thing = Thing(r: 60, put: { (g: Brush) -> Void in g.at(0, 0, 1.2, 0, { () -> Void in sprigFlower(g) }) })
  let second: Thing = Thing(r: 275, put: { (g: Brush) -> Void in g.at(0, 0, 0.68, g.n(0, 1), { () -> Void in helping(Plating(g: S.g, name: S.name, in: S.`in`, ware: w2, pot: S.pot, sauce: S.sauce), id) }) })
  var things: [Thing] = []
  if cover { things.push(second) }
  if r() < 0.8 { things.push(set) }
  if !drink { things.push(cup) }
  things.push(all: raw)
  if sweet || drink { things.push(bloom) } else if inside.contains("spice") || ["curry", "biryani", "dal", "pot"].contains(id) { if r() < 0.6 { things.push(Thing(r: 60, put: spice)) } } else if r() < 0.3 { things.push(bloom) }
  var placed: [Placed] = [Placed(x: hx, y: hy, r: hr)]
  for t in things {
    var best: Best? = nil
    for i in stride(from: 0.0, to: 160, by: 1) {
      let out: Double = t.r > 120 ? t.r * 0.42 : 8.0
      let p: [Double] = [g.n(-out, W + out), g.n(-out, H + out)]
      let room = minOf(placed.map { (q: Placed) -> Double in return hypot(q.x - p[0], q.y - p[1]) - q.r - t.r })
      if room < (t.r > 120 ? -34.0 : -4.0) { continue }
      let cut = max(0, t.r - p[0], t.r - p[1], p[0] + t.r - W, p[1] + t.r - H) / t.r
      let s = -cut * 1.4 - abs(room - 26) / 320 + g.n(0, 0.35)
      if best == nil || s > best!.s { best = Best(p: p, s: s) }
    }
    if best == nil { continue }
    let got6 = best!.p
    let x = got6[0]
    let y = got6[1]
    placed.push(Placed(x: x, y: y, r: t.r))
    g.at(x, y, 1, t.long == true ? g.pick([-0.18, 0.14, 0.3]) + g.n(-0.08, 0.08) : g.n(-0.9, 0.9), { () -> Void in t.put(g) })
  }
  // Leaves and crumbs where there's still room.
  for i in stride(from: 0.0, to: (cover ? 26.0 : 16.0), by: 1) {
    let x = g.n(0, W)
    let y = g.n(0, H)
    if placed.every { (q: Placed) -> Bool in return hypot(q.x - x, q.y - y) > q.r + 14 } {
      if sweet { g.dabs([[x, y], [x + 14, y + 9]], ["#8a5430", "#f3dcae", "#fff6e4"], 11, 7) } else {
        placed.push(Placed(x: x, y: y, r: 24))
        g.at(x, y, g.n(0.5, 0.7), g.n(0, 6), { () -> Void in FOOD["leaf"]!.bit(g) })
      }
    }
  }
  g.at(hx, hy, size, g.pick([0.0, 0.0, Double.pi, 1.2, -1.2]) + g.n(-0.45, 0.45), { () -> Void in PAINT[id]!(S) })
  return finish(cv, k, seed, G.col)
}
// ── Small things kept together ──
private final class Placed {
  var x: Double
  var y: Double
  var r: Double
  init(x: Double, y: Double, r: Double) {
    self.x = x
    self.y = y
    self.r = r
  }
}
private final class Best {
  var p: [Double]
  var s: Double
  init(p: [Double], s: Double) {
    self.p = p
    self.s = s
  }
}
