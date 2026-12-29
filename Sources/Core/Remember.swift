import Foundation
// ── Dates to remember: birthdays, renewals, papers that run out ──
enum RemindKind: String, Fallback, CaseIterable { case birthday, renewal, paper, warranty, other; static let fallback = RemindKind.other
  var name: String { switch self { case .birthday: "Birthday"; case .renewal: "Renewal"; case .paper: "Document"; case .warranty: "Warranty"; case .other: "Something else" } }
  /// How many days before it's worth knowing: time to buy a present, or to stand in a queue.
  var ahead: Int { switch self { case .birthday: 7; case .renewal: 7; case .paper: 60; case .warranty: 14; case .other: 3 } }
  var every: Int? { self == .birthday || self == .renewal ? 12 : nil } }
/// `on` is one time it falls, `every` is in months, and `seen` is the last time that's been dealt with.
struct Remind: Codable, Equatable, Identifiable { var id: String; var kind: RemindKind; var name: String; var on: ISO; var every: Int? = nil; var ahead: Int; var note: String? = nil; var seen: ISO? = nil; var addedAt: ISO }
/// The time that matters now. One that comes round again waits a little for a tick (a birthday doesn't), then moves on. Always counted from the first, so the 31st stays the 31st.
func markOn(_ m: Remind, _ day: ISO) -> ISO { guard let e = m.every, e > 0 else { return m.on }; let floor = max(addDays(day, m.kind == .birthday ? 0 : -14), m.seen.map { addDays($0, 1) } ?? "", min(m.addedAt, day)); if m.on >= floor { return m.on }
  var i = max(0, ((yearOf(floor) - yearOf(m.on)) * 12 + monthOf(floor) - monthOf(m.on)) / e - 1); while addMonths(m.on, i * e) < floor { i += 1 }; return addMonths(m.on, i * e) }
func markOpen(_ m: Remind, _ day: ISO) -> Bool { m.seen.map { markOn(m, day) > $0 } ?? true }
/// What's near enough to know about, soonest first.
func marksNear(_ s: Planner, _ day: ISO) -> [Remind] { s.marks.filter { markOpen($0, day) && addDays(markOn($0, day), -$0.ahead) <= day }.sorted { (markOn($0, day), $0.name) < (markOn($1, day), $1.name) } }
func markSaid(_ m: Remind, _ day: ISO) -> String { let d = markOn(m, day), n = diffDays(day, d); if m.seen == d { return "Done" }; return n < 0 ? "\(-n) day\(n == -1 ? "" : "s") ago" : n < 7 ? relDay(d, day) : n < 60 ? "In \(n) days, \(fmtShort(d))" : yearOf(d) == yearOf(day) ? fmtShort(d) : fmtFull(d) }
func roundSaid(_ months: Int?) -> String { switch months { case nil: "Just once"; case 1: "Every month"; case 3: "Every three months"; case 6: "Twice a year"; case 12: "Every year"; case let n?: "Every \(n) months" } }

// ── Lists to tick through, and use again ──
struct ListItem: Codable, Equatable, Identifiable { var id: String; var text: String; var done = false }
struct Ticks: Codable, Equatable, Identifiable { var id: String; var name: String; var items: [ListItem]; var hue: Double; var addedAt: ISO }
extension Planner {
  mutating func addTo(_ list: String, _ lines: [String]) { lists.edit(list) { l in for t in lines.map({ $0.trim.cut(120) }) where !t.isEmpty && !l.items.contains(where: { $0.text.low == t.low }) { l.items.append(ListItem(id: uid(), text: t)) } } } }
let LIST_ROLE = """
You write a short, practical checklist for one person living in Bengal, India. You get JSON: "for" is what the list is for, in their words. "have" is already on it: don't repeat those. Give 6 to 18 things, each two to six words, in the order they'd be done or packed, and only what really fits what they said, its weather and its length. No headings, no numbers, no emoji, no exclamation marks, no dashes.
"""
let LIST_SHAPE = obj(["items": arr(STR)])
func listAsk(_ about: String, have: [String], _ day: ISO) -> String { jsonLine(["for": about.trim.cut(400), "have": have.prefix(60).map { $0.cut(120) }, "month": MONTHS[monthOf(day) - 1]] as [String: Any]) }
func readList(_ j: [String: Any]) -> [String]? { let l = (j["items"] as? [String] ?? []).map { rx(#"^[\s•*·–—-]+"#).sub($0, "").trim.cut(120) }.filter { !$0.isEmpty }.unique; return l.isEmpty ? nil : Array(l.prefix(30)) }

// ── Things the day could have in it ──
/// Short suggestions for a day's plan, made from what's really waiting.
func dayHints(_ s: Planner, _ day: ISO) -> [String] { var o: [String] = []
  if let x = useSoon(s, day).first(where: { stockGood($0, day) }) { o.append(x.left == true ? "Finish the \(x.name.low)" : "Cook something with \(x.name.low)") }
  for m in marksNear(s, day).prefix(1) { o.append(m.kind == .birthday ? "Something for \(m.name)" : "Sort out \(m.name)") }
  for c in caresFor(s, day).prefix(2) { o.append(c.kind == .plant ? "Water the \(c.name.low)" : c.name) }
  if let b = currentBook(s) { o.append("An hour with \(b.title)") }
  if let g = s.goals.first(where: { g in g.doneAt == nil && g.steps.contains { !$0.done } }), let t = g.steps.first(where: { !$0.done }) { o.append(t.title) }
  return Array(o.map { $0.cut(48) }.unique.prefix(6)) }
