import Foundation
// ── Days off ──
/// A day that isn't measured. Whatever gets done still counts for you; nothing left undone counts against you.
func isOff(_ s: Planner, _ d: ISO) -> Bool { s.off[d] ?? s.settings.offDays.contains(dow(d)) }
/// The next day after this one that isn't off.
func nextOn(_ s: Planner, _ d: ISO) -> ISO { var x = addDays(d, 1), i = 0; while i < 90 && isOff(s, x) { x = addDays(x, 1); i += 1 }; return x }
/// Picked for this day, or picked for a day off just before it and still open.
func pickedFor(_ s: Planner, _ t: Todo, _ d: ISO) -> Bool { guard let f = t.focus else { return false }; return f == d || (f < d && !isOff(s, d) && isOff(s, f) && nextOn(s, f) == d) }
/// How often a weekly habit is expected in the seven days from here: less when some were taken off.
private func weekNeed(_ s: Planner, _ times: Int, _ from: ISO) -> Int { var off = 0, extra = 0; for i in 0..<7 { let d = addDays(from, i); if isOff(s, d) { off += 1; if !s.settings.offDays.contains(dow(d)) { extra += 1 } } }; return min(jsRound(Double(times * (7 - extra)) / 7), 7 - off) }

// ── Habits ──
func habitValue(_ s: Planner, _ h: Habit, _ d: ISO) -> Double {
  switch h.link { case .water: return s.water[d] ?? 0; case .sleep: return s.sleep[d]?.hours ?? 0; case .reading: return s.reading[d] ?? 0; case .focus: return focusMinutes(s, d) + (s.habitLog[d]?[h.id] ?? 0); case .journal: return journalHas(s, d) || (s.habitLog[d]?[h.id] ?? 0) != 0 ? 1 : 0; case nil: return s.habitLog[d]?[h.id] ?? 0 }
}
func journalHas(_ s: Planner, _ d: ISO) -> Bool { guard let j = s.journal[d] else { return false }; return !j.text.trim.isEmpty || j.good.contains { !$0.trim.isEmpty } }
func habitTarget(_ s: Planner, _ h: Habit) -> Double { h.link == .water ? s.profile.waterGoal : h.link == .sleep ? s.profile.sleepGoal : h.kind == .check ? 1 : h.target }
func habitDone(_ s: Planner, _ h: Habit, _ d: ISO) -> Bool { habitValue(s, h, d) >= habitTarget(s, h) - 1e-6 }
func isDue(_ h: Habit, _ d: ISO) -> Bool { h.createdAt <= d && (h.schedule.isWeekly || h.schedule.onDays.contains(dow(d))) }
func habitsFor(_ s: Planner, _ d: ISO) -> [Habit] { s.habits.filter { $0.archived != true && isDue($0, d) } }
struct Streak: Equatable { let n: Int, weeks: Bool; var unit: String { weeks ? "w" : "d" } }
func streak(_ s: Planner, _ h: Habit, _ today: ISO) -> Streak {
  let first = firstLog(s, h, today)
  if h.schedule.isWeekly {
    let times = h.schedule.perWeek; var w = weekStart(today), n = 0
    func met(_ w: ISO) -> Int? { let c = (0..<7).filter { habitDone(s, h, addDays(w, $0)) }.count, need = weekNeed(s, times, w); return c > 0 && c >= need ? 1 : need == 0 ? 0 : nil }
    n += met(w) ?? 0; w = addDays(w, -7); while addDays(w, 6) >= first, let m = met(w) { n += m; w = addDays(w, -7) }; return Streak(n: n, weeks: true)
  }
  var d = today, n = 0, pass = Pass(); if habitDone(s, h, d) { n += 1; pass.did() }; d = addDays(d, -1); let days = h.schedule.onDays
  while d >= first { if days.contains(dow(d)) { if habitDone(s, h, d) { n += 1; pass.did() } else if !isOff(s, d) && !pass.forgives() { break } }; d = addDays(d, -1) }; return Streak(n: n, weeks: false)
}
/// One missed day is forgiven, and another once six more have been kept. Two in a row still end a streak.
private struct Pass { private var since = 6; mutating func did() { since += 1 }; mutating func forgives() -> Bool { if since < 6 { return false }; since = 0; return true } }
private func firstLog(_ s: Planner, _ h: Habit, _ today: ISO) -> ISO {
  var m = h.createdAt; func look<V>(_ x: [ISO: V]) { for k in x.keys where k < m { m = k } }
  switch h.link { case .water: look(s.water); case .sleep: look(s.sleep); case .reading: look(s.reading); case .journal: look(s.journal); look(s.habitLog); default: look(s.habitLog) }
  if h.link == .focus { for x in s.sessions where x.date < m { m = x.date } }; return m > today ? today : m
}
/// Days in a row with at least half of that day's habits done. Days off are stepped over, and a missed one is forgiven.
func overallStreak(_ s: Planner, _ today: ISO) -> Int { var n = 0, d = today, pass = Pass(); if (dayRate(s, d) ?? 0) >= 0.5 { n += 1; pass.did() }; d = addDays(d, -1); for _ in 0..<3650 { let x = dayRate(s, d); if let x, x >= 0.5 { n += 1; pass.did() } else if x != nil ? !pass.forgives() : !isOff(s, d) { break }; d = addDays(d, -1) }; return n }
/// Share of the day's habits done; nil when there was nothing planned yet, or on a day off unless most got done anyway.
func dayRate(_ s: Planner, _ d: ISO) -> Double? {
  let hs = s.habits.filter { $0.archived != true && ($0.schedule.isWeekly ? $0.createdAt <= d : isDue($0, d)) }, daily = hs.filter { !$0.schedule.isWeekly }, wk = hs.filter { $0.schedule.isWeekly && habitDone(s, $0, d) }.count
  let total = daily.count + wk, r: Double? = total > 0 ? Double(daily.filter { habitDone(s, $0, d) }.count + wk) / Double(total) : hs.isEmpty ? nil : 0
  return r != nil && r! < 0.5 && isOff(s, d) ? nil : r
}
/// The book in hand: whichever one being read was started most recently.
func currentBook(_ s: Planner) -> Book? { var best: Book?; for b in s.books where b.status == .reading { if best == nil || (b.startedAt ?? "") > (best!.startedAt ?? "") { best = b } }; return best }

// ── Points and the tree ──
func xpByDay(_ s: Planner) -> [ISO: Double] {
  var o: [ISO: Double] = [:]; func add(_ d: ISO?, _ n: Double) { if let d, !d.isEmpty { o[d, default: 0] += n } }
  let days = Set(s.habitLog.keys).union(s.water.keys).union(s.sleep.keys).union(s.reading.keys).union(s.journal.keys).union(s.sessions.map(\.date)); var focus: [ISO: Double] = [:]; for x in s.sessions where x.kind == .work || x.kind == .study { focus[x.date, default: 0] += x.minutes }
  for h in s.habits { let t = habitTarget(s, h) - 1e-6; for d in days { let v = h.link == .focus ? (focus[d] ?? 0) + (s.habitLog[d]?[h.id] ?? 0) : habitValue(s, h, d); if v >= t { add(d, 10) } } }
  for (d, j) in s.journal where (j.mood ?? 0) != 0 || journalHas(s, d) { add(d, 20) }
  for t in s.tasks where t.done { add(t.doneAt, 5) }; for x in s.sessions { add(x.date, min(60, Double(jsRound(x.minutes / 5) * 2))) }
  for (d, m) in s.meals { for x in m.values where x.eaten { add(d, 2) } }; for b in s.books where b.status == .finished { add(b.finishedAt, 50) }; for g in s.goals { add(g.doneAt, 60) }; return o
}
private var xpKept: (rev: Int, v: [ISO: Double]) = (0, [:])
func xpMemo(_ s: Planner) -> [ISO: Double] { if s.rev > 0 && s.rev == xpKept.rev { return xpKept.v }; let v = xpByDay(s); if s.rev > 0 { xpKept = (s.rev, v) }; return v }
func totalXp(_ s: Planner) -> Double { xpMemo(s).values.reduce(0, +) }
func levelAt(_ n: Int) -> Double { Double(50 * (n - 1) + 15 * (n - 1) * (n - 1)) }
let STAGES: [(Int, String)] = [(1, "Seed"), (2, "Sprout"), (3, "Seedling"), (5, "Young tree"), (7, "In leaf"), (9, "First buds"), (12, "In bloom"), (16, "Full canopy"), (22, "Old friend")]
struct Level { let n: Int, base: Double, next: Double, stage: String, nextStage: String?, t: Double }
func levelOf(_ xp: Double) -> Level { var n = 1; while levelAt(n + 1) <= xp { n += 1 }; return Level(n: n, base: levelAt(n), next: levelAt(n + 1), stage: STAGES.last { $0.0 <= n }!.1, nextStage: STAGES.first { $0.0 > n }?.1, t: (xp - levelAt(n)) / (levelAt(n + 1) - levelAt(n))) }

// ── Events ──
func occursOn(_ e: Ev, _ d: ISO) -> Bool {
  if d < e.date || (e.until != nil && d > e.until!) || e.skip?.contains(d) == true { return false }; if e.date == d { return true }
  switch e.repeat { case .none: return false; case .daily: return true; case .weekdays: return dow(d) < 5; case .weekly: return diffDays(e.date, d) % 7 == 0; case .monthly: return dayOf(d) == min(dayOf(e.date), daysInMonth(d)); case .yearly: let a = d.from(5), b = e.date.from(5); return a == b || (b == "02-29" && a == "02-28" && daysInMonth(d) == 28) }
}
/// Events that live in the Mac's calendars, by day. They're looked up here so every page sees them, and never saved.
var outside: [ISO: [Ev]] = [:]
func eventsOn(_ s: Planner, _ d: ISO) -> [Ev] { steady(s.events.filter { occursOn($0, d) } + (outside[d] ?? [])) { ($0.start ?? -1) - ($1.start ?? -1) } }
/// Sorts, leaving equals in the order they came.
func steady<T>(_ l: [T], _ f: (T, T) -> Int) -> [T] { l.enumerated().sorted { a, b in let c = f(a.element, b.element); return c != 0 ? c < 0 : a.offset < b.offset }.map(\.element) }
func cmp<T: Comparable>(_ a: T, _ b: T) -> Int { a < b ? -1 : a > b ? 1 : 0 }

// ── Focus and study ──
func focusMinutes(_ s: Planner, _ d: ISO) -> Double { s.sessions.reduce(0) { $0 + ($1.date == d && ($1.kind == .work || $1.kind == .study) ? $1.minutes : 0) } }
/// Days to wait after each successful revision.
let GAPS = [1, 3, 7, 16, 35, 75]
enum Recall: String { case again, good, easy }
func review(_ t: Topic, _ how: Recall, _ today: ISO) -> Topic { var x = t; x.stage = how == .again ? 1 : min(GAPS.count, t.stage + (how == .easy ? 2 : 1)); x.last = today; x.next = addDays(today, GAPS[x.stage - 1]); return x }
func strength(_ t: Topic, _ today: ISO) -> Double { guard t.stage > 0, let l = t.last, let n = t.next else { return 0 }; let gap = Double(max(1, diffDays(l, n))), late = Double(diffDays(n, today)); return max(0.05, Double(t.stage) / Double(GAPS.count) * (late > 0 ? max(0.3, 1 - late / (gap * 3)) : 1)) }

// ── Money ──
func monthOut(_ s: Planner, _ m: String) -> Double { s.txns.reduce(0) { $0 + ($1.type == .out && $1.date.hasPrefix(m) ? $1.amount : 0) } }
func monthIn(_ s: Planner, _ m: String) -> Double { s.txns.reduce(0) { $0 + ($1.type == .in && $1.date.hasPrefix(m) ? $1.amount : 0) } }
func byCat(_ s: Planner, _ m: String) -> [String: Double] { var o: [String: Double] = [:]; for t in s.txns where t.type == .out && t.date.hasPrefix(m) { o[t.cat, default: 0] += t.amount }; return o }
func dueDate(_ m: String, _ day: Int) -> ISO { "\(m)-\(p2(min(day, daysInMonth(m + "-01"))))" }
func monthsBetween(_ a: ISO, _ b: ISO) -> Int { (yearOf(b) - yearOf(a)) * 12 + monthOf(b) - monthOf(a) }
enum DueKind: String { case bill, sip, emi }
struct Due: Equatable, Identifiable { let kind: DueKind, id: String, name: String, amount: Double, date: ISO, paid: Bool, cat: String; var key: String { kind.rawValue + id } }
/// Everything that leaves the account in a month: bills, SIPs and EMIs.
func duesIn(_ s: Planner, _ m: String) -> [Due] {
  var o = s.bills.map { Due(kind: .bill, id: $0.id, name: $0.name, amount: $0.amount, date: dueDate(m, $0.day), paid: $0.paid[m] != nil, cat: $0.cat) }
  for x in s.sips where m >= ym(x.start) { o.append(Due(kind: .sip, id: x.id, name: x.name, amount: x.amount, date: dueDate(m, x.day), paid: x.paid[m] != nil, cat: "invest")) }
  for e in s.emis { let n = monthsBetween(e.start, m + "-01"); if n >= 0 && (n < e.months || e.paid[m] != nil) { o.append(Due(kind: .emi, id: e.id, name: e.name, amount: e.amount, date: dueDate(m, e.day), paid: e.paid[m] != nil, cat: "emi")) } }
  return steady(o) { cmp($0.date, $1.date) }
}
struct EmiLeft { let left: Int, amount: Double, ends: ISO, gone: Int }
func emiLeft(_ e: Emi, _ day: ISO) -> EmiLeft { let l = max(0, e.months - e.paid.count); return EmiLeft(left: l, amount: Double(l) * e.amount, ends: addMonths(e.start, e.months - 1), gone: monthsBetween(e.start, day)) }

// ── Goals and balance ──
func goalPct(_ g: Goal) -> Double { g.doneAt != nil ? 1 : g.steps.isEmpty ? 0 : Double(g.steps.filter(\.done).count) / Double(g.steps.count) }
struct AreaInfo { let id: Area, name: String, hue: Double }
let AREAS: [AreaInfo] = [.init(id: .body, name: "Body", hue: 20), .init(id: .mind, name: "Mind", hue: 285), .init(id: .work, name: "Work", hue: 250), .init(id: .study, name: "Study", hue: 70), .init(id: .home, name: "Home", hue: 150), .init(id: .people, name: "People", hue: 350)]
func areaOf(_ a: Area) -> AreaInfo { AREAS.first { $0.id == a } ?? AREAS[0] }
struct Balance { let area: AreaInfo, pct: Double, any: Bool }
/// Last seven days of habits, by area.
func balance(_ s: Planner, _ today: ISO) -> [Balance] { AREAS.map { a in
  var due = 0, done = 0
  for h in s.habits where h.archived != true && h.area == a.id { var c = 0, k = 0; for i in 0..<7 { let d = addDays(today, -i); if h.schedule.isWeekly ? h.createdAt <= d : isDue(h, d) { let yes = habitDone(s, h, d); if yes { c += 1 }; if yes || !isOff(s, d) { k += 1 } } }
    if h.schedule.isWeekly { let need = max(weekNeed(s, h.schedule.perWeek, addDays(today, -6)), min(1, c)); due += need; done += min(need, c) } else { due += k; done += c } }
  return Balance(area: a, pct: due > 0 ? Double(done) / Double(due) : 0, any: due > 0) } }
func finishedIn(_ s: Planner, _ y: Int) -> [Book] { s.books.filter { $0.status == .finished && $0.finishedAt?.hasPrefix("\(y)") == true } }

/// Lays widgets out in full rows of twelve. Each goes in the first row with room; whatever is left over is shared out, so there's never a hole.
func rowsOf<T>(_ l: [T], _ span: (T) -> Int) -> [[(w: T, span: Int)]] {
  var rows: [[T]] = []; func size(_ r: [T]) -> Int { r.reduce(0) { $0 + span($1) } }
  for w in l { if let i = rows.firstIndex(where: { size($0) + span(w) <= 12 }) { rows[i].append(w) } else { rows.append([w]) } }
  if let i = rows.firstIndex(where: { size($0) == 4 }) { for k in stride(from: i - 1, through: 0, by: -1) { if rows[k].count > 1, let j = rows[k].lastIndex(where: { span($0) == 4 }) { let w = rows[k].remove(at: j); rows[i].insert(w, at: 0); break } } }
  return rows.map { r in let full = size(r) == 12; return r.map { ($0, full ? span($0) : 12 / r.count) } }
}
