import SwiftUI
@testable import Core
@testable import Links
/// What Claude last thought of cooking, kept for the day.
@Observable final class Ideas { var l: [CookIdea] = []; var day: ISO = ""; var said = "" }
let ideas = Ideas()
private struct KeptIdeas: Codable { var day: ISO, l: [CookIdea] }
func ideasNow() -> [CookIdea] { if ideas.day == ui.day { return ideas.l }; if let k: KeptIdeas = Saver.kept("ideas"), k.day == ui.day { return k.l }; return [] }
@MainActor func thinkCook(_ said: String) async { let day = ui.day, q = cookAsk(S, day, said); let got = await askClaude("cook", COOK_ROLE, q.text, COOK_SHAPE) { j -> [CookIdea]? in let l = readCook(j, q); return l.isEmpty ? nil : l }
  if let got { moving { ideas.l = got; ideas.day = day; ideas.said = said }; Saver.keep("ideas", KeptIdeas(day: day, l: got)) } else { toast("No ideas this time", sub: sayClaude(think.why["cook"] ?? "")) } }
/// A recipe written out: from its name alone, or tidied from whatever was pasted.
@MainActor func writeDown(name: String, text: String = "") async -> Written? { let r = await askClaude("recipe", RECIPE_ROLE, recipeAsk(S, name: name, text: text), RECIPE_SHAPE) { readRecipe($0) }; if r == nil { toast("It couldn’t be written down", sub: sayClaude(think.why["recipe"] ?? "")) }; return r }
@MainActor func getRecipe(_ x: CookIdea) async { if let id = x.recipe, S.recipes.by(id) != nil { ui.recipe = id; return }; if let r = recipeFor(S.recipes, [x.name]) { ui.recipe = r.id; return }
  guard let w = await writeDown(name: x.name) else { return }; let id = uid(); update { $0.recipes.append(Recipe(id: id, name: x.name, mins: w.mins, serves: w.serves, items: w.items, steps: w.steps, from: "Claude", note: "", made: [], hue: HUES.randomElement()!, addedAt: ui.day)) }; ui.recipe = id }
func putOn(_ name: String, _ day: ISO, _ slot: Slot) { let was = S.meals[day]?[slot], p = mergeParts(was.map { partsOf(S, $0) } ?? [], recipeFor(S.recipes, [name]).map { [Part(name: $0.name)] } ?? readPlate(S, name)); update { $0.meals[day, default: [:]][slot] = Meal(name: plateName(p), parts: p, eaten: was?.eaten ?? false) }; toast("\(name.cut(40)) is planned", sub: "\(relDay(day, ui.day)), \(slotName(slot).low)", icon: "meals") { update { $0.meals[day, default: [:]][slot] = was } } }
func buyAll(_ l: [String]) { let day = ui.day, n = missing(S, l, day, weekStart(day)).count; if n == 0 { toast("It’s all on the bazaar list already", icon: "basket"); return }; undoable("\(plural(n, "thing")) added to your bazaar list", icon: "basket") { p in l.forEach { p.wantBuy($0, day) } } }

// ── Timers on the stove ──
/// They keep going after the recipe is closed, several at once, and ring wherever you are in the app.
@Observable final class Stove { struct T_: Identifiable, Equatable { let id = uid(); let label: String, ends: Double, total: Double; var rang = false }; var on: [T_] = []
  func start(_ label: String, _ secs: Int) { let t = T_(label: label, ends: Date().timeIntervalSince1970 + Double(secs), total: Double(secs)); moving { on.append(t) }; DispatchQueue.main.asyncAfter(deadline: .now() + Double(secs)) { [weak self] in guard let self, let i = on.firstIndex(where: { $0.id == t.id }) else { return }; on[i].rang = true; NSSound(named: "Glass")?.play(); notify("Time’s up", label); toast("Time’s up: \(label)", icon: "bell") } }
  func stop(_ id: String) { moving { on.removeAll { $0.id == id } } } }
let stove = Stove()

// ── The home ──
@MainActor func thinkCares(_ said: String) async -> [Told]? { await askClaude("cares", CARE_ROLE, careAsk(S, said), CARE_SHAPE) { j -> [Told]? in let l = readCares(j, S, ui.day); return l.isEmpty ? nil : l } }
@MainActor func thinkList(_ about: String, _ have: [String]) async -> [String]? { let r = await askClaude("list", LIST_ROLE, listAsk(about, have: have, ui.day), LIST_SHAPE) { readList($0) }; if r == nil { toast("No suggestions this time", sub: sayClaude(think.why["list"] ?? "")) }; return r }
/// Ticks something round the house, with a way back.
func tick(_ c: Care) { let day = ui.day, done = c.last == day; if done { moving { update { $0.tickCare(c.id, day) } }; return }; moving { undoable(c.kind == .plant ? "\(c.name.cut(40)) had a drink" : "Done: \(c.name.cut(40))", sub: "Next \(relLow(addDays(day, c.every), day))", icon: c.kind == .plant ? "sprout" : "broom") { $0.tickCare(c.id, day) } } }

// ── Saying anything ──
struct Answered: Equatable { var answer = "", items: [Told] = [], note: String? }
@MainActor func tell(_ text: String) async -> Answered { let day = ui.day, m = splitMoney(text); if m.rest.isEmpty { return Answered(items: m.spends) }
  let q = tellAsk(S, m.rest, day, ui.min); if let r = await askClaude("tell", TELL_ROLE, q.text, TELL_SHAPE, { readTell($0, S, day, keys: q.keys) }) { return Answered(answer: r.answer, items: m.spends + r.items) }
  let why = sayClaude(think.why["tell"] ?? ""); return m.rest.hasSuffix("?") ? Answered(items: m.spends, note: why) : Answered(items: m.spends + tellPlain(S, m.rest, day), note: why + " Sorted by the words instead, so have a look before it goes in.") }

/// What the bar on Today did last, or is doing.
@Observable final class Saying { var text = ""; var said = ""; var did: [Told] = []; /** Where each one really went. */ var went: [String: String] = [:]; var answer = ""; var note = ""; var busy = false }
let saying = Saying()
/// Puts something said straight into the planner, and says where it went. Undo takes all of it back out.
@MainActor func sayIt(_ text: String) async { let t = text.trim, now = ui.day == today() ? ui.min : nil; if t.isEmpty || saying.busy || think.busy.contains("tell") { return }; moving { saying.busy = true; saying.did = []; saying.answer = ""; saying.note = "" }
  let r = await tell(t), day = ui.day, l = r.items; moving { saying.busy = false; saying.said = t; saying.answer = r.answer; saying.note = r.note == nil ? "" : l.isEmpty ? r.note! : "Claude couldn’t be asked, so this went in by simpler rules. Check it’s right."; if saying.text.trim == t { saying.text = "" }
    if !l.isEmpty { let was = S; var next = S; next.take(l, day, now: now)
      undoable(l.count == 1 ? "\(l[0].title.cap.cut(40)): \(toldNow(next, l[0], day).low)" : "\(l.count) things sorted", icon: "sparkle") { $0 = next }
      saying.went = Dictionary(uniqueKeysWithValues: l.map { ($0.id, toldNow(next, $0, day)) }); let rest = toldRest(was, next, l, day); if !rest.isEmpty { saying.note = [saying.note, rest].filter { !$0.isEmpty }.joined(separator: " ") } }; saying.did = l } }

// ── The week and the evening ──
@MainActor func spreadWeek() async { let day = ui.day, n = looseTasks(S, day).count; if n == 0 { return }; let q = spreadAsk(S, day), got = await askClaude("spread", SPREAD_ROLE, q.text, LATE_SHAPE) { readLate($0, q, S, day) }, to = got?.to ?? spreadPlain(S, day)
  moving { undoable("\(plural(to.count, "task")) given a day", sub: got == nil ? sayClaude(think.why["spread"] ?? "") + " Spread evenly instead." : got!.say.orNil, icon: "calendar") { p in for (id, n) in got?.mins ?? [:] { p.tasks.edit(id) { if $0.mins == nil { $0.mins = n } } }; for (id, d) in to where p.tasks.by(id)?.done == false { p.sendTo(id, d, now: nowOn(d)) } } } }
@Observable final class Nights { var closed: ISO? }
let nights = Nights()
/// What's left goes to the next working day, and that day gets its plan, so the morning starts ready.
@MainActor func closeDay(_ day: ISO) { let next = nextOn(S, day), left = dayEnd(S, day).left; moving { nights.closed = day }; Saver.keep("dayClosed", day)
  if left.isEmpty { toast("That’s the day done", sub: "Sleep well.", icon: "moon") } else { moving { undoable("That’s the day done", sub: "\(plural(left.count, "task")) moved to \(relLow(next, ui.day)). Sleep well.", icon: "moon") { p in left.forEach { p.sendTo($0.id, next) } } } }
  if (S.plans[next] == nil || S.plans[next]!.loose) && claudeOn && !S.profile.sample { later { await planDay(next, quiet: true) } } }
