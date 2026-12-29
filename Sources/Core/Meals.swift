import Foundation
let SLOTS: [(id: Slot, name: String, time: Int)] = [(.breakfast, "Breakfast", 510), (.lunch, "Lunch", 810), (.chai, "Evening snack", 1050), (.dinner, "Dinner", 1260)]
/// Finding food by how people type it: bhaat, omlette, alu or aloo.
func squash(_ t: String) -> String {
  var k = t.low.decomposedStringWithCanonicalMapping; k = rx("[\u{0300}-\u{036f}’']").sub(k, ""); k = rx(#"[^\p{L}\p{N}]+"#).sub(k, " ").trim
  k = k.replacingOccurrences(of: "aa", with: "a").replacingOccurrences(of: "ee", with: "i").replacingOccurrences(of: "oo", with: "u"); k = rx(#"([a-z])\1+"#).sub(k, "$1")
  return k.replacingOccurrences(of: "ph", with: "f").replacingOccurrences(of: "sh", with: "s").replacingOccurrences(of: "w", with: "v").replacingOccurrences(of: "z", with: "j")
}
/// True when one slip of the finger turns a into b.
func nearWord(_ p: String, _ q: String) -> Bool {
  if p == q { return true }; let a = Array(p.utf16), b = Array(q.utf16), n = a.count, m = b.count; if abs(n - m) > 1 { return false }; var i = 0; while i < n && i < m && a[i] == b[i] { i += 1 }; var j = 0; while j < n - i && j < m - i && a[n - 1 - j] == b[m - 1 - j] { j += 1 }
  let x = n - i - j, y = m - i - j; return (x <= 1 && y <= 1) || (x == 2 && y == 2 && a[i] == b[i + 1] && a[i + 1] == b[i])
}
final class FoodBook { let list: [Food], byId: [String: Food]; var keys: [String: [(f: Food, loose: Bool)]] = [:], order: [String] = [], hay: [String: (name: String, words: [String], other: String)] = [:]
  init(_ dishes: [CustomDish]) {
    list = dishes.map { Food(id: $0.id, name: $0.name, kind: $0.kind, diet: $0.diet, region: "Yours", items: $0.items) } + FOODS; byId = Dictionary(list.map { ($0.id, $0) }, uniquingKeysWith: { $1 })
    func add(_ t: String, _ f: Food, _ loose: Bool) { let k = squash(t); if k.isEmpty { return }; if keys[k] == nil { order.append(k) }; keys[k, default: []].append((f, loose)) }
    for f in list { add(f.name, f, false) }; for f in list { for a in f.aka { add(a, f, false) } }; for f in list { for a in f.loose { add(a, f, true) } }
    for f in list { let n = squash(f.name); hay[f.id] = (n, ([n] + (f.aka + f.loose).map(squash)).joined(separator: " ").parts(" "), squash(([f.region] + f.items).joined(separator: " "))) }
  } }
private var bookKept: (d: [CustomDish], b: FoodBook)?
func foodBook(_ s: Planner) -> FoodBook { if let k = bookKept, k.d == s.dishes { return k.b }; let b = FoodBook(s.dishes); bookKept = (s.dishes, b); return b }
private func lookup(_ s: Planner, _ text: String) -> Part? {
  let b = foodBook(s), k = squash(text), who = s.profile.diet; if k.isEmpty { return nil }; var hit = b.keys[k]
  if hit == nil && k.utf16.count > 4 { for w in b.order where w.utf16.count > 4 { let v = b.keys[w]!; if !v[0].loose && nearWord(k, w) { hit = v; break } } }
  return (hit?.first { allowed($0.f.diet, who) } ?? hit?.first { !$0.loose }).map { Part(name: $0.loose ? text.trim.cap : $0.f.name, id: $0.f.id) }
}
/// Reads "bhat, dal, lau chingri" as three things. Anything it doesn't know stays exactly as you typed it.
func readPlate(_ s: Planner, _ text: String) -> [Part] {
  func one(_ t: String) -> [Part] { if let p = lookup(s, t) { return [p] }; let bits = rx(#"\s+(?:and|with|ar|&)\s+"#, "i").split(t).map(\.trim).filter { !$0.isEmpty }, found = bits.compactMap { lookup(s, $0) }; return bits.count > 1 && found.count == bits.count ? found : [Part(name: t.cap.cut(80))] }
  return mergeParts([], rx(#"[,;+\n]+"#).split(text).map(\.trim).filter { !$0.isEmpty }.flatMap(one))
}
func samePart(_ a: Part, _ b: Part) -> Bool { a.name.low == b.name.low || (a.id?.isEmpty == false && a.id == b.id) }
func mergeParts(_ on: [Part], _ more: [Part]) -> [Part] { more.reduce(on) { a, p in a.contains { samePart($0, p) } ? a : a + [p] } }
private let PLACES = Rx(#"^(Kolkata|Hyderabadi|Lucknowi|Chettinad|Kerala|Goan|Gujarati|Thai|Maggi|Kathi)\b"#)
/// "Bhat, dal and lau chingri"
func plateName(_ ps: [Part]) -> String { let n = ps.enumerated().map { i, p in i > 0 && rx("^[A-Z][a-z]").test(p.name) && !PLACES.test(p.name) && p.id?.hasPrefix("my-") != true ? p.name.prefix(1).lowercased() + p.name.from(1) : p.name }; return n.count < 2 ? n.first ?? "" : n.dropLast().joined(separator: ", ") + " and " + n.last! }
private let FOOD_BY = Dictionary(FOODS.map { ($0.name, $0) }, uniquingKeysWith: { a, _ in a })
private let READY = Dictionary(DISHES.map { ($0.id, $0) }, uniquingKeysWith: { $1 })
private func dishParts(_ d: Dish) -> [Part] { d.parts.map { Part(name: $0, id: FOOD_BY[$0]!.id) } }
/// What's on the plate, for meals planned before plates existed too.
func partsOf(_ s: Planner, _ m: Meal) -> [Part] { if let p = m.parts { return p }; if let id = m.dishId, !id.isEmpty { return READY[id].map(dishParts) ?? [Part(name: m.name, id: id)] }; return readPlate(s, m.name) }
struct OnPlate: Equatable { let key: String, name: String, kind: FoodKind? }
/// The same things, ready to draw.
func onPlate(_ s: Planner, _ ps: [Part]) -> [OnPlate] { ps.map { OnPlate(key: $0.id ?? $0.name, name: $0.name, kind: $0.id.flatMap { foodBook(s).byId[$0]?.kind }) } }
/// The meal to show now: the next one you haven't eaten, giving each two hours before moving on.
func mealNow(_ m: DayMeals, _ min: Int) -> Slot? { let l = SLOTS.filter { m[$0.id] != nil }; return (l.first { !m[$0.id]!.eaten && $0.time + 120 >= min } ?? l.last)?.id }
private func foodsOf(_ s: Planner, _ m: Meal) -> [Food?] { partsOf(s, m).map { $0.id.flatMap { foodBook(s).byId[$0] } } }
/// Veg, egg or non-veg, or nothing when there's something on the plate only you know about.
func dietOf(_ s: Planner, _ m: Meal) -> Diet? { let f = foodsOf(s, m); return f.contains { $0?.diet == .nonveg } ? .nonveg : f.contains { $0 == nil } ? nil : f.contains { $0?.diet == .egg } ? .egg : .veg }
func regionOf(_ s: Planner, _ m: Meal) -> String { let r = Set(foodsOf(s, m).compactMap { $0?.region }.filter { !$0.isEmpty && $0 != "Everywhere" }); return r.count == 1 ? r.first! : "" }
/// Best match first.
func searchFood(_ s: Planner, _ q: String) -> [Food] {
  let b = foodBook(s), k = squash(q), ws = k.parts(" "), who = s.profile.diet; if k.isEmpty { return [] }
  func scan(_ hit: ((name: String, words: [String], other: String), String) -> Int) -> [Food] {
    var out: [(Food, Double)] = []; for (i, f) in b.list.enumerated() where allowed(f.diet, who) { let h = b.hay[f.id]!, c = ws.map { hit(h, $0) }; if c.contains(where: { $0 < 0 }) { continue }; let e = b.keys[k]?.first { $0.f.id == f.id }; let r: Double = h.name == k ? 0 : e.map { !$0.loose } == true ? 1 : h.name.hasPrefix(k) ? 2 : e != nil ? 3 : Double(4 + c.max()!); out.append((f, r - (isUsual(f) ? 0.3 : 0) + Double(i) / 1e4)) }
    return out.sorted { $0.1 < $1.1 }.map(\.0) }
  let found = scan { h, w in h.words.contains { $0.hasPrefix(w) } ? 0 : w.count > 2 && h.words.contains { $0.contains(w) } ? 1 : w.count > 2 && h.other.contains(w) ? 2 : -1 }
  return !found.isEmpty ? found : scan { h, w in h.words.contains { $0.hasPrefix(w) } || (w.count > 3 && h.words.contains { nearWord(w, $0) || nearWord(w, String($0.prefix(w.count))) }) ? 0 : -1 }
}
struct Plate: Equatable, Identifiable { let key: String, name: String, parts: [Part]; var slots: [Slot]; var id: String { key } }
func plateKey(_ ps: [Part]) -> String { ps.map(\.name.low).sorted().joined(separator: "|") }
/// Plates you've put together or eaten, newest first. Meals the app filled in don't count until you've eaten them.
func pastPlates(_ s: Planner, _ max: Int = 40) -> [Plate] {
  var out: [Plate] = [], at: [String: Int] = [:]
  for d in s.meals.keys.sorted(by: >) { for (id, _, _) in SLOTS { guard let m = s.meals[d]![id], !(m.dishId?.isEmpty == false && !m.eaten) else { continue }; let ps = partsOf(s, m); if ps.count < 2 { continue }; let k = plateKey(ps); if let i = at[k] { if !out[i].slots.contains(id) { out[i].slots.append(id) } } else if out.count < max { at[k] = out.count; out.append(Plate(key: k, name: plateName(ps), parts: ps, slots: [id])) } } }
  return out
}
func readyPlates(_ s: Planner, _ slot: Slot) -> [Plate] { DISHES.filter { $0.parts.count > 1 && $0.slots.contains(slot) && allowed($0.diet, s.profile.diet) }.map { d in let p = dishParts(d); return Plate(key: plateKey(p), name: plateName(p), parts: p, slots: d.slots) } }
private let USUAL: [FoodKind: [String]] = [.rice: ["Bhat", "Jeera rice"], .bread: ["Ruti", "Luchi", "Porota"], .dal: ["Musur dal", "Bhaja muger dal", "Cholar dal"], .fry: ["Alu bhaja", "Begun bhaja", "Papad"], .veg: ["Alu posto", "Bandhakopir torkari", "Mushroom"], .fish: ["Macher jhol", "Lau chingri", "Shorshe ilish"], .meat: ["Dimer dalna", "Murgir jhol", "Omelette"], .side: ["Salad", "Tomato chutney", "Curd"], .sweet: ["Mishti doi", "Banana", "Sandesh"], .drink: ["Cha", "Coffee", "Lebu cha"], .breakfast: ["Toast", "Poha", "Oats"], .snack: ["Muri", "Jhalmuri", "Biscuits"], .quick: ["Maggi", "Sandwich"]]
/// The everyday ones, listed first.
func isUsual(_ f: Food) -> Bool { f.kind.map { USUAL[$0]!.contains(f.name) } ?? false }
private let FULL: [Slot: [[FoodKind]]] = [.breakfast: [[.breakfast, .bread, .quick], [.meat], [.sweet], [.drink]], .lunch: [[.rice, .bread], [.dal], [.fry], [.veg], [.fish, .meat], [.side], [.sweet]], .chai: [[.snack, .fry, .quick], [.drink], [.sweet]], .dinner: [[.bread, .rice], [.dal], [.veg], [.meat, .fish], [.side], [.fry], [.sweet]]]
/// What the plate is missing. Things you've eaten with these before come first.
func goesWith(_ s: Planner, _ on: [Part], _ slot: Slot, _ past: [Plate], _ n: Int = 5) -> [Food] {
  let b = foodBook(s), foods = on.map { $0.id.flatMap { b.byId[$0] } }, kinds = foods.map { $0?.kind }, oneBowl = foods.contains { f in f?.kind == .rice && !USUAL[.rice]!.contains(f!.name) && f!.name != "Ghee bhat" && f!.name != "Brown rice" }, cafe = kinds.contains(.quick) && !kinds.contains(.rice) && !kinds.contains(.bread)
  let want = (cafe ? [[.side], [.drink], [.sweet]] : FULL[slot]!).filter { g in !g.contains { kinds.contains($0) } && !(oneBowl && (g[0] == .dal || g[0] == .veg)) }; var seen: [String: Int] = [:]
  for p in past where on.isEmpty ? p.slots.contains(slot) : p.parts.contains(where: { x in on.contains { samePart($0, x) } }) { for x in p.parts { if let id = x.id { seen[id, default: 0] += 1 } } }
  let rows = want.map { g -> [Food] in let usual = g.flatMap { USUAL[$0]! }; func at(_ f: Food) -> Int { usual.firstIndex(of: f.name).map { $0 + 1 } ?? 99 }; return steady(b.list.filter { f in f.kind.map(g.contains) == true && allowed(f.diet, s.profile.diet) && (usual.contains(f.name) || seen[f.id] != nil) }) { let c = (seen[$1.id] ?? 0) - (seen[$0.id] ?? 0); return c != 0 ? c : at($0) - at($1) } }; var out: [Food] = []
  for i in 0..<3 where out.count < n { for r in rows { if let f = r.at(i), out.count < n, !on.contains(where: { $0.id == f.id }) { out.append(f) } } }; return out
}
/// Fills only the empty slots. A mix of home food and quick things, never the same plate twice in a week.
func planWeek(_ s: Planner, _ day: ISO, _ rnd: () -> Double = { Double.random(in: 0..<1) }) -> [ISO: DayMeals] {
  struct Pick { let name: String, dishId: String?, parts: [Part], slots: [Slot], region: String, diet: Diet, key: String; init(_ n: String, _ id: String?, _ p: [Part], _ s: [Slot], _ r: String, _ d: Diet) { name = n; dishId = id; parts = p; slots = s; region = r; diet = d; key = plateKey(p) } }
  let known = Set(DISHES.map { plateKey(dishParts($0)) }); func base(_ i: Slot) -> Part { i == .dinner ? Part(name: "Ruti", id: "ruti") : Part(name: "Bhat", id: "bhat") }
  var pool: [Pick] = s.dishes.flatMap { d in d.slots.map { id in let me = Part(name: d.name, id: d.id), fam = d.kind.map { [.dal, .veg, .fish, .meat].contains($0) } ?? false, ps = fam && (id == .lunch || id == .dinner) ? [base(id), me] : [me]; return Pick(plateName(ps), nil, ps, [id], "Yours", d.diet) } }
  pool += pastPlates(s).filter { !known.contains($0.key) }.map { Pick($0.name, nil, $0.parts, $0.slots, "Yours", dietOf(s, Meal(name: $0.name, parts: $0.parts)) ?? .veg) }
  pool = (pool + DISHES.map { Pick($0.name, $0.id, dishParts($0), $0.slots, $0.region, $0.diet) }).filter { allowed($0.diet, s.profile.diet) }
  var out: [ISO: DayMeals] = [:], used = Set<String>(); for d in weekDays(day) { out[d] = s.meals[d] ?? [:]; for m in out[d]!.values { used.insert(plateKey(partsOf(s, m))) } }
  for d in weekDays(day) where d >= day { let week = dow(d) > 4; for (id, _, _) in SLOTS where out[d]![id] == nil {
    var c = pool.filter { $0.slots.contains(id) }; let fresh = c.filter { !used.contains($0.key) }; if !fresh.isEmpty { c = fresh }; if c.isEmpty { continue }
    func wt(_ x: Pick) -> Double { (x.region == "Yours" ? 5 : x.region == "Bengal" ? 1.9 : x.region == QUICK ? 2.8 : x.region == "Everywhere" ? 1.2 : 1) * (x.diet == .nonveg && id == .lunch ? (week ? 2.6 : 1.4) : 1) }
    var r = rnd() * c.reduce(0) { $0 + wt($1) }, p = c.last!; for x in c { r -= wt(x); if r <= 0 { p = x; break } }; used.insert(p.key); out[d]![id] = Meal(name: p.name, dishId: p.dishId, parts: p.parts, eaten: false) } }
  return out
}
/// What's still to buy this week: not ticked, and not in the kitchen already.
func leftToBuy(_ s: Planner, _ day: ISO) -> [Extra] { let b = s.bazaar[weekStart(day)] ?? Bazaar(); return bazaarList(s, day).flatMap { g in g.items.filter { !b.done.contains($0.name) && !atHome(s, $0.name, day) }.map { Extra(id: $0.name, name: $0.name, group: g.name) } } + b.extra.filter { !b.done.contains($0.id) } }
struct Buy: Equatable { let name: String, `for`: [String] }
struct Stall { let name: String, icon: String, items: [Buy] }
func bazaarList(_ s: Planner, _ day: ISO) -> [Stall] {
  var m: [String: [String]] = [:]; for d in weekDays(day) { for (id, _, _) in SLOTS { if let x = s.meals[d]?[id] { for f in foodsOf(s, x) { if let f { for i in f.items where !(m[i]?.contains(f.name) ?? false) { m[i, default: []].append(f.name) } } } } } }
  let hid = s.bazaar[weekStart(day)]?.hidden ?? [], en = Locale(identifier: "en"); return STALLS.map { st in Stall(name: st.name, icon: st.icon, items: m.filter { !hid.contains($0.key) && stallOf($0.key) == st.name }.map { Buy(name: $0.key, for: $0.value) }.sorted { $0.name.compare($1.name, locale: en) == .orderedAscending }) }
}
