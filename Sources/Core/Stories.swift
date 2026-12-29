import Foundation
private let EACH = 5
func shuffled<T>(_ l: [T], _ seed: Int) -> [T] { let r = Rng(seed); var a = l; for i in stride(from: a.count - 1, to: 0, by: -1) { a.swapAt(i, Int(r() * Double(i + 1))) }; return a }
/// Days run in pairs. The second day of each pair is drawn first, then the first day avoids both its neighbours, so nothing shows up two days running.
private func second(_ k: Int) -> [Moment] { Array(shuffled(MOMENTS, k * 7919 + 13).prefix(EACH)) }
func storiesFor(_ d: ISO) -> [Moment] { let n = diffDays("2026-01-01", d), k = Int((Double(n) / 2).rounded(.down)), a = second(k), dom = dayOf(d), pay = dom >= 28 || dom <= 5 ? [PAYDAY] : []; if n - k * 2 != 0 { return a + pay }; let near = Set((a + second(k - 1)).map(\.key)); return shuffled(MOMENTS.filter { !near.contains($0.key) }, k * 104729 + 5).prefix(EACH) + pay }
func momentBy(_ key: String) -> Moment? { key == PAYDAY.key ? PAYDAY : MOMENTS.first { $0.key == key } }
struct Planned: Equatable { let id: String, title: String, date: ISO, start: Int?, end: Int? }
/// When a story would land in the week, if it were added now.
func planned(_ m: Moment, _ day: ISO, _ min: Int, _ city: String) -> Planned {
  func at(_ d: ISO) -> Int? { switch m.plan.at { case nil: return nil; case .clock(let n): return n; case .rise(let o): return jsRound(Double(sunTimes(d, city).rise + o) / 5) * 5; case .set(let o): return jsRound(Double(sunTimes(d, city).set + o) / 5) * 5 } }
  var date = planDay(m.plan.when, day), start = at(date); if let s = start, date == day, s <= min { date = planDay(.tomorrow, day); start = at(date) }
  return Planned(id: "st-\(m.key)-\(date)", title: m.plan.title, date: date, start: start, end: start.map { Swift.min(1439, $0 + m.plan.len) })
}
// ── Which picture a day gets ──
let SCENE_IDS = ["pond", "darjeeling", "kerala", "rajasthan", "monsoon", "shantiniketan", "diwali", "christmas", "kites", "holi", "eid", "durga", "room"], TODS = ["morning", "noon", "evening", "night"]
/// The everyday places. Each round shows all of them once in a new order, never the same one twice running.
let DAILY = ["pond", "darjeeling", "shantiniketan", "kerala", "monsoon", "rajasthan", "kites", "room"]
private func round(_ n: Int) -> [String] { shuffled(DAILY, n * 7919 + 17) }
/// Festivals and the Christmas week have a picture of their own.
func special(_ d: ISO) -> String? { festivalsOn(d).lazy.compactMap(\.scene).first ?? (["12-23", "12-24", "12-25", "12-26", "12-31", "01-01"].contains(d.from(5)) ? "christmas" : nil) }
private func everyday(_ d: ISO) -> String { let N = DAILY.count, n = diffDays("2026-01-01", d), k = Int((Double(n) / Double(N)).rounded(.down)), i = n - k * N; var a = round(k); if i < 2 && a[0] == round(k - 1)[N - 1] { a.swapAt(0, 1) }; return a[i] }
private let sceneMemo = Memo<ISO, String> { d in
  if let own = special(d) { return own }
  // An ordinary day beside a festival with the same picture steps aside for it.
  let y = addDays(d, -1), t = addDays(d, 1), before = special(y), after = special(t), e = everyday(d); if e != before && e != after { return e }; let no = [e, before ?? everyday(y), after ?? everyday(t)], left = DAILY.filter { !no.contains($0) }; return e == before ? left[0] : left.last!
}
func sceneFor(_ d: ISO) -> String { sceneMemo(d) }
/// Follows the real sun in the chosen city.
func todAt(_ d: ISO, _ min: Int, _ city: String) -> String { let s = sunTimes(d, city); return min < s.rise - 30 || min >= s.set + 60 ? "night" : min < 660 ? "morning" : min < 960 ? "noon" : "evening" }
