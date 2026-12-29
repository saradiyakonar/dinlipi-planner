import Foundation
/// What Today starts with. The order is the order on the page.
let TODAY = ["late", "tasks", "goals", "bazaar", "meals", "kitchen", "house", "upcoming", "stories", "money", "library", "sleep", "water", "mood", "countdown", "breathe", "tree"]
/// Today used to open with habits. A planner from then keeps the rest of its order, and gains what's new.
private let TODAY_WAS = ["stories", "habits", "water", "schedule", "tasks", "meals", "mood", "money", "library", "sleep", "tree", "breathe", "countdown", "consistency", "balance", "goals"]
private let TODAY_2 = ["late", "tasks", "goals", "bazaar", "meals", "upcoming", "stories", "money", "library", "sleep", "water", "mood", "countdown", "breathe", "tree"]
/// The kitchen and the house came later. They go in after the meals or the bazaar list, and the rest stays as it was arranged.
func bringUp(_ s: inout Planner) { let v = s.settings.layout ?? 0; if v >= 3 { return }; if v < 2 { bringUp2(&s) }; s.settings.layout = 3; var t = s.settings.today; if t == TODAY { return }; let add = ["kitchen", "house"].filter { !t.contains($0) }; t.insert(contentsOf: add, at: (t.lastIndex { $0 == "meals" || $0 == "bazaar" } ?? t.count - 1) + 1); s.settings.today = t }
private func bringUp2(_ s: inout Planner) { let TODAY = TODAY_2; s.settings.layout = 2; let t = s.settings.today; if t == TODAY { return }; if t == TODAY_WAS { s.settings.today = TODAY; return }
  let lead = ["late"] + t.filter { $0 == "tasks" }, gone = ["habits", "consistency", "schedule", "bazaar"] + lead, rest = t.filter { !gone.contains($0) }; s.settings.today = lead + rest.prefix(1) + ["bazaar"] + rest.dropFirst() }
struct HabitIdea { let key: String, habit: Habit }
private func h(_ key: String, _ name: String, _ icon: String, _ hue: Double, _ area: Area, _ kind: HabitKind = .check, _ target: Double = 1, _ unit: String = "", step: Double = 1, _ sch: Schedule = .on([0, 1, 2, 3, 4, 5, 6]), link: HabitLink? = nil) -> HabitIdea { HabitIdea(key: key, habit: Habit(id: "", name: name, icon: icon, hue: hue, kind: kind, target: target, unit: unit, step: step, schedule: sch, area: area, createdAt: "", link: link)) }
/// Offered on first run and in the add-habit sheet.
let HABIT_IDEAS: [HabitIdea] = [
  h("water", "Drink water", "droplet", 235, .body, .count, 8, "glasses", link: .water), h("sleep", "Sleep", "moon", 280, .body, .count, 8, "hours", step: 0.5, link: .sleep), h("read", "Read", "book", 40, .mind, .count, 20, "pages", step: 5, link: .reading),
  h("workout", "Work out", "dumbbell", 20, .body, .timer, 40, "min", .weekly(4)), h("walk", "Get outside", "footprints", 110, .body, .timer, 30, "min"), h("stretch", "Stretch", "flower", 155, .body, .timer, 10, "min"), h("skincare", "Skincare", "sparkle", 350, .body), h("vitamins", "Vitamins", "pill", 60, .body),
  h("focus", "Deep work", "laptop", 255, .work, .count, 90, "min", step: 15, link: .focus), h("study", "Study", "graduation", 300, .study, .timer, 45, "min", .on([0, 1, 2, 3, 4, 5])), h("side", "Side project", "zap", 85, .work, .timer, 30, "min", .weekly(3)), h("plants", "Water the plants", "sprout", 140, .home, .weekly(3)),
  h("friends", "Text a friend back", "smile", 330, .people), h("family", "Call home", "phone", 10, .people, .weekly(3)), h("journal", "Journal", "pen", 75, .mind, link: .journal), h("cook", "Cook, don’t order", "utensils", 45, .home, .weekly(3)), h("nospend", "No-spend day", "wallet", 145, .home, .weekly(2)),
  h("photo", "One good photo", "camera", 195, .mind), h("tidy", "Clear the chair", "broom", 215, .home, .timer, 10, "min"), h("noscroll", "No scrolling in bed", "phoneoff", 265, .mind),
]
private func h(_ key: String, _ name: String, _ icon: String, _ hue: Double, _ area: Area, _ sch: Schedule) -> HabitIdea { h(key, name, icon, hue, area, .check, 1, "", sch) }
let STARTERS = ["water", "sleep", "read", "workout", "skincare", "plants", "focus", "friends", "journal"]

enum NotDinlipi: Error { case file }
private typealias Obj = [String: Any]
/// Fits saved or imported data to the current shape. Throws if it isn't a Dinlipi file at all.
func readPlanner(_ data: Data) throws -> Planner {
  guard var raw = try JSONSerialization.jsonObject(with: data) as? Obj, let prof = raw["profile"] as? Obj, raw["habits"] is [Any] else { throw NotDinlipi.file }
  let base = try JSONSerialization.jsonObject(with: JSONEncoder().encode(Planner())) as! Obj
  for (k, d) in base { let v = raw[k]
    if d is [Any] { raw[k] = (v as? [Any])?.filter { ($0 as? Obj)?["id"] is String } ?? d } else if let d = d as? Obj { raw[k] = v is Obj ? (k == "profile" || k == "settings" ? d.merging(k == "profile" ? prof : v as! Obj) { $1 } : v!) : d } else if v == nil || v is NSNull { raw[k] = d } }
  if raw["board"] == nil { raw["board"] = [Any]() }
  var set = raw["settings"] as! Obj; let kept = (raw["settings"] as? Obj)?["notify"] as? Obj ?? [:]; set["notify"] = ["events": true, "water": false, "bills": true].merging(kept.compactMapValues { $0 as? Bool }) { $1 }
  if !(set["today"] is [Any]) { set["today"] = TODAY }; if !(set["links"] is Obj) { set["links"] = Obj() }; if set["bookCovers"] as? Bool == nil { set["bookCovers"] = true }; for k in ["scene", "tod", "appearance", "motion"] where !(set[k] is String) { set[k] = "auto" }; if !(set["city"] is String) { set["city"] = "kolkata" }; raw["settings"] = set
  var s = try JSONDecoder().decode(Planner.self, from: JSONSerialization.data(withJSONObject: raw))
  s.settings.offDays = (0...6).filter { s.settings.offDays.contains($0) }; s.settings.hidden = s.settings.hidden.filter { $0 != "today" && $0 != "settings" }; s.settings.today = s.settings.today.unique
  bringUp(&s); s.plans = s.plans.filter { isISO($0.key) }
  for k in s.off.keys where !isISO(k) { s.off[k] = nil }
  func days<V>(_ d: [ISO: V]) -> [ISO: V] { d.filter { isISO($0.key) } }
  s.habitLog = days(s.habitLog); s.water = days(s.water); s.sleep = days(s.sleep); s.journal = days(s.journal); s.meals = days(s.meals); s.reading = days(s.reading)
  for (d, j) in s.journal where j.good.count != 3 { s.journal[d]!.good = (0..<3).map { j.good.at($0) ?? "" } }
  func pct(_ p: Photo?, _ raw: Any?) -> Photo? { guard var p, !p.id.isEmpty, let r = raw as? Obj else { return nil }; func f(_ k: String) -> Double { guard let v = r[k] as? Double, v >= 0, v <= 100 else { return 50 }; return v }; p.x = f("x"); p.y = f("y"); return p }
  let was = Dictionary((raw["recipes"] as? [Obj] ?? []).map { ($0["id"] as? String ?? "", $0) }, uniquingKeysWith: { a, _ in a })
  s.recipes = s.recipes.map { r in var r = r; let o = was[r.id]; r.made = r.made.filter { isISO($0.date) }.map { var m = $0; if m.id.isEmpty { m.id = uid() }; return m }; if !(o?["hue"] is Double) { r.hue = 45 }; r.card = pct(r.card, o?["card"]); r.cover = pct(r.cover, o?["cover"]); return r }
  return s
}
func writePlanner(_ s: Planner) -> Data { let e = JSONEncoder(); e.outputFormatting = [.withoutEscapingSlashes, .sortedKeys]; return try! e.encode(s) }

// ── Taking things back ──
/// Puts back only the entries a change touched, so anything done since then is kept.
private func putBack(_ was: Any?, _ then: Any?, _ now: Any?) -> Any? {
  if let W = was as? [Obj], let T = then as? [Obj], let N = now as? [Obj] { func id(_ x: Obj) -> String { x["id"] as? String ?? "" }
    let w = Dictionary(W.map { (id($0), $0) }, uniquingKeysWith: { $1 }), t = Dictionary(T.map { (id($0), $0) }, uniquingKeysWith: { $1 }); var out = N.filter { w[id($0)] != nil || t[id($0)] == nil }.map { x -> Obj in if let a = w[id(x)], let b = t[id(x)], !NSDictionary(dictionary: a).isEqual(to: b) { return a }; return x }
    for (i, x) in W.enumerated() where t[id(x)] == nil && !out.contains(where: { id($0) == id(x) }) { out.insert(x, at: min(i, out.count)) }; return out }
  guard let W = was as? Obj, let T = then as? Obj, var out = now as? Obj else { return was }
  for k in Set(W.keys).union(T.keys) where !alikeAny(W[k], T[k]) { out[k] = W[k] }; return out
}
private func alikeAny(_ a: Any?, _ b: Any?) -> Bool { switch (a, b) { case (nil, nil): return true; case let (x?, y?): return (x as! NSObject).isEqual(y); default: return false } }
/// The planner as it is now, without what happened between `before` and `after`.
func takeBack(_ now: Planner, before: Planner, after: Planner) -> Planner {
  func o(_ s: Planner) -> Obj { (try? JSONSerialization.jsonObject(with: writePlanner(s))) as? Obj ?? [:] }
  let b = o(before), a = o(after); var n = o(now); for k in b.keys where !alikeAny(b[k], a[k]) { n[k] = putBack(b[k], a[k], n[k]) }
  guard let d = try? JSONSerialization.data(withJSONObject: n), var s = try? JSONDecoder().decode(Planner.self, from: d) else { return now }; s.rev = now.rev; return s
}

// ── The everyday changes ──
extension Planner {
  mutating func log(_ day: ISO, _ id: String, _ v: Double) { if v > 0 { habitLog[day, default: [:]][id] = round2(v) } else { habitLog[day]?[id] = nil; if habitLog[day]?.isEmpty == true { habitLog[day] = nil } } }
  mutating func setWater(_ day: ISO, _ n: Double) { let v = max(0, min(30, jsRound(n))); water[day] = v > 0 ? Double(v) : nil }
  mutating func setSleep(_ day: ISO, hours: Double? = nil, bed: Int? = nil) { var x = sleep[day] ?? Sleep(hours: 0); if let hours { x.hours = hours }; if let bed { x.bed = bed }; sleep[day] = x }
  /// Sets how much of a habit is done, writing to the place that owns it (water, sleep, reading…).
  mutating func setHabit(_ h: Habit, _ day: ISO, _ n: Double) {
    let v = max(0, n)
    switch h.link { case .water: setWater(day, v); case .sleep: if v > 0 { setSleep(day, hours: min(16, v)) } else { sleep[day] = nil }
    case .reading: let diff = Int(v - (reading[day] ?? 0)), b = currentBook(self); reading[day] = v > 0 ? v : nil; books.edit(b?.id) { $0.page = max(0, min($0.pages - 1, $0.page + diff)) }
    case .focus: log(day, h.id, v - (habitValue(self, h, day) - (habitLog[day]?[h.id] ?? 0))); case .journal: log(day, h.id, v > 0 ? 1 : 0); case nil: log(day, h.id, v) }
  }
  mutating func bumpHabit(_ h: Habit, _ day: ISO, _ dir: Double = 1) { let v = habitValue(self, h, day), t = habitTarget(self, h); setHabit(h, day, h.kind == .count ? v + dir * h.step : dir < 0 || v >= t ? 0 : t) }
  mutating func setOff(_ day: ISO, _ on: Bool) { off[day] = on == settings.offDays.contains(dow(day)) ? nil : on }
  /// Changes the usual days off from today on. Days already gone keep what they were.
  mutating func setOffDays(_ days: [Int], _ today: ISO) { let s = self; var x = s.habits.reduce(today) { min($0, $1.createdAt) }, i = 0; while x < today && i < 3650 { let was = isOff(s, x); off[x] = was == days.contains(dow(x)) ? nil : was; x = addDays(x, 1); i += 1 }; settings.offDays = days.sorted() }
  /// Moves the bookmark. Pages read count towards the day; reaching the end finishes the book. True when it's finished.
  @discardableResult mutating func readTo(_ id: String, _ page: Double, _ day: ISO) -> Bool {
    guard let b = books.by(id) else { return false }; let p = max(0, min(b.pages, jsRound(page))), diff = p - b.page; if diff == 0 && b.status == .reading { return false }
    books.edit(id) { x in x.page = p; if x.status == .want { x.status = .reading; x.startedAt = day }; if p >= x.pages { x.status = .finished; x.finishedAt = day } else if x.status == .finished { x.status = .reading; x.finishedAt = nil } }
    if diff != 0 { let r = max(0, (reading[day] ?? 0) + Double(diff)); reading[day] = r > 0 ? r : nil }; return p >= b.pages
  }
  mutating func toggleTask(_ id: String, _ day: ISO) { tasks.edit(id) { $0.done.toggle(); $0.doneAt = $0.done ? day : nil } }
  var topOrder: Double { min(0, tasks.map(\.order).min() ?? 0) - 1 }
  @discardableResult mutating func addTask(_ title: String, _ f: (inout Todo) -> Void = { _ in }) -> String { var t = Todo(id: uid(), title: title.trim, createdAt: Dinlipi_today(), order: topOrder); f(&t); tasks.append(t); return t.id }
  /// Adds a task from one typed line, reading "bug:", "#project", "!" and a day out of it.
  @discardableResult mutating func addWork(_ line: String, _ f: (inout Todo) -> Void = { _ in }) -> String { let p = parseTask(line, projects, Dinlipi_today()); return addTask(p.title) { t in f(&t); if let k = p.kind { t.kind = k }; if let k = p.projectId { t.projectId = k }; if p.must { t.priority = 1 }; if let k = p.due { t.due = k } } }
  @discardableResult mutating func newMeeting(_ f: (inout Meeting) -> Void = { _ in }) -> String { var m = Meeting(id: uid(), date: Dinlipi_today(), updatedAt: ms(now())); f(&m); meetings.append(m); return m.id }
  mutating func logSession(_ kind: SessionKind, _ label: String, _ minutes: Double, _ refId: String? = nil) { let n = now(), day = iso(n), m = jsRound(minutes); if m < 1 { return }; sessions.append(Session(id: uid(), kind: kind, refId: refId, label: label, date: day, at: minuteOf(n), minutes: Double(m))); if kind == .habit, let h = habits.by(refId), h.link == nil { log(day, h.id, (habitLog[day]?[h.id] ?? 0) + Double(m)) } }
  mutating func reviewTopic(_ id: String, _ how: Recall, _ day: ISO) { topics.edit(id) { $0 = review($0, how, day) } }
  /// Paying a bill writes the matching expense, and un-paying removes it.
  mutating func togglePaid(_ due: Due, _ m: String, _ day: ISO) {
    let id = uid(); var gone: String?, found = false; func flip(_ p: inout [String: String]) { found = true; if let t = p[m] { gone = t; p[m] = nil } else { p[m] = id } }
    switch due.kind { case .bill: bills.edit(due.id) { flip(&$0.paid) }; case .sip: sips.edit(due.id) { flip(&$0.paid) }; case .emi: emis.edit(due.id) { flip(&$0.paid) } }; if !found { return }
    if let gone { txns.drop(gone) } else { txns.append(Txn(id: id, amount: due.amount, type: .out, cat: due.cat, mode: .upi, note: due.name, date: ym(day) == m ? day : due.date, src: "\(due.kind.rawValue):\(due.id)")) }
  }
  mutating func deleteTxn(_ id: String) { let t = txns.by(id); txns.drop(id); if t?.src?.isEmpty == false { for i in bills.indices { bills[i].paid = bills[i].paid.filter { $0.value != id } }; for i in sips.indices { sips[i].paid = sips[i].paid.filter { $0.value != id } }; for i in emis.indices { emis[i].paid = emis[i].paid.filter { $0.value != id } } } }
  mutating func putInPot(_ id: String, _ n: Double) { pots.edit(id) { $0.saved = max(0, round2($0.saved + n)) } }
}
/// `today()` under a name that isn't hidden inside the planner's own methods.
func Dinlipi_today() -> ISO { today() }
