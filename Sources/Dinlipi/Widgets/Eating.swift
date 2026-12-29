import SwiftUI
@testable import Core
@Observable final class Foods { var said: [ISO: FoodSaid] = [:] }
let foods = Foods()
private func foodKey(_ d: ISO) -> String { "food:" + d }
/// Food is looked at from eight in the evening. Before that, the last finished day is the one to see.
func foodDay() -> ISO { ui.min >= 1200 ? ui.day : addDays(ui.day, -1) }
/// Words about the day, if they're about what's on the plate now.
private func foodSaid(_ a: Ate) -> FoodSaid? { foods.said[a.day].flatMap { $0.plate == a.plate ? $0 : nil } }
@MainActor func lookAtFood(_ day: ISO, again: Bool = false) async { for i in 0..<7 { let d = addDays(day, -i); if foods.said[d] == nil, let k: FoodSaid = Saver.kept(foodKey(d)) { foods.said[d] = k } }
  let a = ateOn(S, day, now: nowOn(day)); if a.thin || foodSaid(a) != nil && !again { return }; let got = await askClaude(foodKey(day), FOOD_ROLE, foodAsk(S, day, now: nowOn(day)), FOOD_SHAPE) { readFoodSaid($0, a.plate) }; if let got { moving { foods.said[day] = got }; Saver.keep(foodKey(day), got) } }

/// How the day's food went in a few words, or nothing when there's too little to go on.
func ateLine(_ day: ISO) -> String? { let a = ateOn(S, day, now: nowOn(day)); if a.thin { return nil }; switch (foodSaid(a) ?? foodPlain(S, day, now: nowOn(day))).how { case .good: return "You ate well."; case .mostly: return "You ate mostly well."; case .gaps: return "A few gaps in what you ate."; case .unsure: return nil } }
/// How the day's food looks, the way a kind nutritionist would put it.
struct EatingCard: View { let day: ISO; /** Part of a sheet, rather than a card of its own. */ var inSheet = false
  private let LOOK: [FoodGroup: Double] = [.protein: 25, .veg: 150, .fruit: 350, .grain: 85, .dairy: 230]
  var body: some View { let s = S, now = nowOn(day), week = ateWeek(s, day, now: now), a = week.last!, kept = foodSaid(a), said = kept ?? foodPlain(s, day, now: now), busy = think.busy.contains(foodKey(day)), loose = a.had.filter { !$0.meal.eaten }
    let words = VStack(alignment: .leading, spacing: 18) {
        Text(said.head).t(15.5, 540).wraps()
        Rows(min: inSheet ? 130 : 150, inSheet ? 14 : 20, 14, fit: true) { ForEach(FoodGroup.allCases, id: \.self) { group($0, week, said) } }
        if !said.good.isEmpty || !said.more.isEmpty || !said.next.isEmpty { Rows(min: 240, 28, 18, fit: true) { part("What was good", "check", 150, said.good); part("Short today", "clock", 60, said.more); part(a.later.isEmpty ? "Try next" : "For dinner", "meals", 25, said.next.isEmpty ? [] : [said.next]) } }
        if !said.week.isEmpty { Text(said.week).t().fg(T.ink2).wraps() }
        if !loose.isEmpty { VStack(alignment: .leading, spacing: 4) { Text("Counted, though not ticked").sm(560).fg(T.ink2); ForEach(loose, id: \.slot) { x in HStack(spacing: 8) { Text("\(x.meal.name)").t().one(); Text(SLOTS.first { $0.id == x.slot }!.name).sm().fg(T.ink3); Btn("Had it", .ghost, small: true) { update { $0.meals[day]?[x.slot]?.eaten = true } }; Btn("Didn’t have it", .ghost, small: true) { moving { undoable("\(x.meal.name.cut(40)) taken off", icon: "meals") { $0.meals[day]?[x.slot] = nil } } }; Spacer(minLength: 0) } } } }
        Text(kept == nil && !a.thin ? (think.why[foodKey(day)].map { sayClaude($0) + " " } ?? "") + "A simple look, from the names of your meals." : "From the names of your meals, not how much you had. A friendly guide, not medical advice.").sm().fg(T.ink3).wraps() }
    let again = HStack(spacing: 6) { if busy { Text("Looking at your meals…").sm().fg(T.ink2) } else if claudeOn && !a.thin { Btn(kept != nil ? "Look again" : "Ask Claude", .ghost, small: true, icon: "sparkle") { later { await lookAtFood(day, again: true) } } } }
    Group { if inSheet { VStack(alignment: .leading, spacing: 12) { HStack(spacing: 10) { Text("How you ate").s(20).accessibilityAddTraits(.isHeader); Text(said.title).t(13).fg(T.ink2).one(); Spacer(minLength: 0); again }.frame(minHeight: 30); words }.accessibilityElement(children: .contain).accessibilityLabel("How you ate") } else { Card("How you ate", sub: "\(relDay(day, ui.day)), \(said.title.low)") { words } right: { again } } }
      .task(id: "\(a.plate)\(day)\(store.ready)\(s.profile.sample)") { guard store.ready, !s.profile.sample, s.profile.onboarded else { return }; try? await Task.sleep(for: .seconds(2)); if !Task.isCancelled { await lookAtFood(day) } } }
  /// One food group: whether today had it, and a dot for each of the last seven days.
  private func group(_ g: FoodGroup, _ week: [Ate], _ said: FoodSaid) -> some View { let has = week.map { a in a.had.isEmpty ? nil : (a.day == day ? said.groups : foodSaid(a)?.groups ?? FoodGroup.allCases.filter(a.groups.contains)).contains(g) }, on = has.last! == true, n = has.filter { $0 == true }.count, of = has.filter { $0 != nil }.count, c = LOOK[g]!
    return VStack(alignment: .leading, spacing: 7) { HStack(spacing: 6) { Icon(on ? "check" : "x", 14).fg(on ? T.dl(c) : T.ink3); Text(g.name).t(14, 580).fg(on ? T.ink : T.ink2).one() }; HStack(spacing: 5) { ForEach(has.indices, id: \.self) { i in Circle().fill(has[i] == true ? T.dl(c) : .clear).overlay { Circle().strokeBorder(has[i] == true ? .clear : has[i] == nil ? T.line2.opacity(0.5) : T.line2, lineWidth: 1.5) }.frame(width: 9, height: 9) } }; Text("\(n) of \(plural(of, "day"))").sm().fg(T.ink2) }.grow().accessibilityElement(children: .ignore).accessibilityLabel("\(g.name): \(on ? "had" : "not") \(relLow(day, ui.day)), \(n) of the last \(plural(of, "day"))") }
  @ViewBuilder private func part(_ t: String, _ i: String, _ hue: Double, _ l: [String]) -> some View { if !l.isEmpty { VStack(alignment: .leading, spacing: 7) { HStack(spacing: 7) { Icon(i, 15).fg(T.dl(hue)); Text(t).t(14, 600) }.accessibilityAddTraits(.isHeader); ForEach(l, id: \.self) { Text($0).t().wraps() } }.grow() } } }
