@testable import Core
import Foundation
// Works out what a recipe is from its name and ingredients, so its picture shows the right food. The lists are in Drawn/DishKinds.swift.
/// The last word usually says what it is: "banana bread pudding" is a pudding, and "egg fried rice" is rice.
private func last(_ t: String, _ r: Rx) -> Int { r.all(t).map { $0.r.range.location + $0.r.range.length }.max() ?? -1 }
/// What kind of dish it is, going by its name first and then by the ingredients. A sauce only counts when there's nothing else, so spaghetti in tomato sauce is pasta.
func guessKind(_ name: String, _ items: [String] = []) -> String {
  let most = DISH_KINDS.dropLast(), hits = most.filter { $0.find.test(name) }.map { ($0, last(name, $0.find)) }, best = Array(hits).sortBy { a, b in let j = Number(a.0.id == "jar") - Number(b.0.id == "jar"); return j != 0 ? j : Double(b.1 - a.1) }.first?.0
  return (best ?? most.first { ["noodles", "pasta"].contains($0.id) && $0.find.test(items.joined(separator: " ")) } ?? DISH_KINDS.last!).id }
/// A jar of jam is sweet, and a jar of pickle isn't.
func isSweet(_ dish: String, _ name: String) -> Bool { DISH_KINDS.first { $0.id == dish }?.sweet == true || (dish == "jar" && !rx("pickle|achar|chutney|pesto|hummus|sauce|chil|dip", "i").test(name)) }
/// The ingredients that are really in it, the ones in the name first.
func bitsIn(_ name: String, _ items: [String], _ dish: String) -> [String] {
  func of(_ t: String) -> [String] { let l = t.lowercased(); return FIND.filter { $0.0.test(l) }.map(\.1) }
  let l = (of(name) + items.compactMap { of($0).first }).filter { !($0 == "bread" && (dish == "loaf" || dish == "sandwich")) }, uniq = l.unique, pantry = ["oil", "flour"]; return uniq.filter { !pantry.contains($0) } + uniq.filter { pantry.contains($0) } }
/// The ingredients to paint round it. A short list is filled up with everyday ones.
func guessBits(_ name: String, _ items: [String], _ dish: String) -> [String] {
  let main = bitsIn(name, items, dish), extra = dish == "coffee" || dish == "shake" ? ["milk", "honey", "nut", "chocolate"] : isSweet(dish, name) ? ["milk", "butter", "strawberry", "flour", "honey"] : ["tomato", "leaf", "garlic", "chilli", "onion", "lemon"]; return main.count >= 3 ? main : Array((main + extra.filter { !main.contains($0) }).prefix(5)) }
