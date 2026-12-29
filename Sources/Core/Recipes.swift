import Foundation
/// One line each. Bullets and step numbers pasted from a website are dropped; amounts like "2 eggs" are not.
func readLines(_ t: String, steps: Bool = false) -> [String] {
  rx(#"\r?\n"#).split(t).map { l in let x = rx(#"^[•●▪◦‣▢☐□*·–—-]+\s*"#).sub(l.trim, ""); return (steps ? rx(#"^step\s+\d{1,2}\s+"#, "i").sub(rx(#"^(?:step\s*)?\d{1,2}\s*[.):]\s*(?=\S)"#, "i").sub(x, ""), "") : rx(#"^\d{1,2}[.)]\s+(?=\D)"#).sub(x, "")).trim }.filter { !$0.isEmpty && !(steps && rx(#"^(?:step\s*)?\d{1,2}[.):]?$"#, "i").test($0)) }
}
private func one(_ w: String) -> String { rx(#"([^s])s$"#).sub(rx("ies$").sub(rx("oes$").sub(w, "o"), "i"), "$1") }
private func flat(_ t: String) -> String { t.parts(" ").map(one).joined(separator: " ") }
private let SHOP = steady(STALLS.flatMap { s in s.items.map { (name: $0, stall: s.name, key: flat($0)) } }) { $1.key.count - $0.key.count }
private let AMOUNT = Set("cup cups tbsp tbsps tsp tsps teaspoon teaspoons tablespoon tablespoons g gm gms gram grams kg ml l litre litres liter liters oz lb lbs clove cloves inch piece pieces pinch pinches bunch bunches handful handfuls small medium large big fresh of a an the some few half quarter about around packet packets pack packs can cans tin tins jar slice slices sprig sprigs stick sticks cube cubes whole ripe heaped level dash drizzle splash knob block one two three four five six and to x".parts(" "))
private let PREP = Set("chopped sliced grated minced diced crushed peeled boiled finely roughly thinly softened melted cubed beaten sifted cold warm room deseeded slit julienned toasted roasted cooked washed soaked optional extra more plus freshly".parts(" "))
private let SHELF = Rx(#"\b(powder|paste|sauce|oil|stock|seeds?|flour|ketchup|dried|essence|extract|vinegar|noodles?|pasta|coconut milk|peanut butter)$"#), HOME = Rx("^((hot|warm|cold|boiling|ice|iced|pasta) )*(water|salt|ice)$")
struct Want: Equatable { let name: String, group: String }
/// "2 tbsp mustard oil, for frying" is mustard oil. Water and salt don't need buying.
func toBuy(_ line: String) -> Want? {
  var t = rx(#"\([^)]*\)"#).sub(line.low, " "); t = rx("[,;:]| – | - ").split(t)[0]; t = rx(#"\s(to taste|for .*|as needed|as required|or .*|if .*|at room.*)$"#).subFirst(t) { _ in "" }; let all = rx(#"\s+"#).split(rx("[*\"“”]").sub(t, " ").trim).filter { !$0.isEmpty }; var i = 0
  while i < all.count && (rx(#"^[\d¼½¾⅓⅔⅛.,/–-]+[a-z]{0,5}$"#).test(all[i]) || AMOUNT.contains(all[i].hasSuffix(".") ? String(all[i].dropLast()) : all[i])) { i += 1 }
  let left = all.dropFirst(i).filter { !PREP.contains($0) }, name = (!left.isEmpty ? Array(left) : all.suffix(1).filter { rx(#"\p{L}"#).test($0) && !rx(#"^\d"#).test($0) }).joined(separator: " ").cut(60); if name.isEmpty || HOME.test(name) { return nil }
  let k = flat(name), hit = SHELF.test(name) ? nil : SHOP.first { k == $0.key || k.hasSuffix(" " + $0.key) }; return Want(name: hit != nil && k == hit!.key ? hit!.name : name, group: hit?.stall ?? STALLS[3].name)
}
/// What this week's bazaar list doesn't have yet.
func missing(_ s: Planner, _ items: [String], _ day: ISO, _ week: ISO) -> [Want] {
  var have = Set(bazaarList(s, day).flatMap { $0.items.map { flat($0.name) } } + (s.bazaar[week]?.extra ?? []).map { flat($0.name.low) }), out: [Want] = []
  for l in items { if let b = toBuy(l), have.insert(flat(b.name)).inserted { out.append(b) } }; return out
}
/// One name for a thing however it was written: "Onions" and "onion".
func stockKey(_ t: String) -> String { flat(t.trim.low) }
/// 25 min, or 1 hr 10 min.
func fmtMins(_ m: Int) -> String { rx(#"(\d)m\b"#).sub(rx(#"(\d)h\b"#).sub(fmtDur(Double(m)), "$1 hr"), "$1 min") }
func lastMade(_ r: Recipe) -> ISO { r.made.map(\.date).max() ?? "" }
/// Newest first, by when it was last made or added.
func byRecent(_ l: [Recipe]) -> [Recipe] { steady(l) { a, b in let x = lastMade(a).orNil ?? a.addedAt, y = lastMade(b).orNil ?? b.addedAt; return x != y ? cmp(y, x) : a.addedAt < b.addedAt ? 1 : -1 } }
struct Cooked { let r: Recipe, m: Made }
/// Every time something was cooked, newest first.
func kitchenLog(_ rs: [Recipe]) -> [Cooked] { steady(rs.flatMap { r in r.made.map { Cooked(r: r, m: $0) } }) { cmp($1.m.date, $0.m.date) } }
/// "Riya's banana bread" is looked up as banana bread: better photos, and the name stays home. "Shepherd's pie" is left alone.
func dishName(_ t: String) -> String { rx(#"^(?:\S+\s+){0,2}?\S+[’']s?\s+(\S+\s+\S.*)$"#).match(t.trim)?[1] ?? t.trim }
private func key(_ t: String) -> String { rx("[’']").sub(t.trim.low, "") }
func recipeFor(_ rs: [Recipe], _ names: [String]) -> Recipe? { let k = Set(names.map(key)); return rs.first { k.contains(key($0.name)) } }
func timesSaid(_ n: Int) -> String { n == 1 ? "once" : n == 2 ? "twice" : "\(n) times" }
