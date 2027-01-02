import Foundation
// Pages: long notes with headings, lists, pictures and pages inside them. A topic or a task can have one, and any page can hold more.
/// How a stretch of words looks. `at` and `n` count the way the Mac's own text does.
struct Bit: Codable, Equatable { var at: Int; var n: Int; var b: Bool? = nil; var i: Bool? = nil; var u: Bool? = nil; var s: Bool? = nil; var c: Bool? = nil; /** The hue of the marker pen, and of the letters. */ var hi: Double? = nil; var ink: Double? = nil; var link: String? = nil
  var plain: Bool { b == nil && i == nil && u == nil && s == nil && c == nil && hi == nil && ink == nil && link == nil } }
/// One block of a page. `k` is p, h1, h2, h3, bullet, number, todo, quote, callout, code, image, page or line.
struct Para: Codable, Equatable { var k: String = "p"; var t: String = ""; var m: [Bit]? = nil; /** How far in it sits. */ var n: Int? = nil; var done: Bool? = nil; var pic: Photo? = nil; /** A picture's width: 1 small, 2 medium, full without it. */ var size: Int? = nil; /** The page it opens. */ var page: String? = nil
  var isThing: Bool { PARA_THINGS.contains(k) } }
let PARA_THINGS = ["image", "page", "line"], PARA_LISTS = ["bullet", "number", "todo"], PARA_KINDS = ["p", "h1", "h2", "h3", "bullet", "number", "todo", "quote", "callout", "code", "image", "page", "line"]
/// `topic` or `task` says whose page it is. A page inside another has a `parent` instead.
struct NotePage: Codable, Equatable, Identifiable { var id: String; var title: String = ""; var topic: String? = nil; var task: String? = nil; var parent: String? = nil; var body: [Para] = []; var icon: String? = nil; var hue: Double = 265; var cover: Photo? = nil; /** A plain colour across the top, when there's no picture. */ var band: Double? = nil; var letters: String? = nil; var wide: Bool? = nil; var small: Bool? = nil; var updatedAt: Int = 0
  /// Nobody has put anything on it.
  var blank: Bool { icon == nil && cover == nil && band == nil && !body.contains { $0.isThing || !$0.t.trim.isEmpty } } }
extension Planner {
  func page(topic id: String) -> NotePage? { pages.first { $0.topic == id } }
  func page(task id: String) -> NotePage? { pages.first { $0.task == id } }
  func inside(_ id: String) -> [NotePage] { pages.filter { $0.parent == id } }
  /// A topic's page is always called what the topic is, and a task's what the task is.
  func titleOf(_ p: NotePage) -> String { topics.by(p.topic)?.name ?? tasks.by(p.task)?.title ?? p.title }
  /// The way down to a page, from the top one.
  func trail(_ id: String) -> [NotePage] { var o: [NotePage] = [], at = pages.by(id); while let p = at, o.by(p.id) == nil { o.insert(p, at: 0); at = pages.by(p.parent) }; return o }
  /// The page a topic or task has, made now if it's the first time. A task's notes move onto its page.
  mutating func pageOn(topic: String? = nil, task: String? = nil, _ now: Int) -> String? {
    if let t = topics.by(topic) { if let p = page(topic: t.id) { return p.id }; let id = uid(); pages.append(NotePage(id: id, topic: t.id, hue: subjects.by(t.subjectId)?.hue ?? 265, updatedAt: now)); return id }
    if let t = tasks.by(task) { if let p = page(task: t.id) { return p.id }; let id = uid(); pages.append(NotePage(id: id, task: t.id, body: t.note.trim.isEmpty ? [] : readMarks(t.note), hue: projects.by(t.projectId)?.hue ?? 265, updatedAt: now)); return id }; return nil }
  mutating func pageIn(_ parent: String, _ title: String, _ now: Int) -> String { let id = uid(); pages.append(NotePage(id: id, title: title, parent: parent, hue: pages.by(parent)?.hue ?? 265, updatedAt: now)); return id }
  mutating func rename(page id: String, _ t: String, _ now: Int) { guard let p = pages.by(id) else { return }; if p.topic != nil { topics.edit(p.topic) { $0.name = t } } else if p.task != nil { tasks.edit(p.task) { $0.title = t } } else { pages.edit(id) { $0.title = t; $0.updatedAt = now } } }
  /// A task keeps its page's words as its notes too, so searching for them still finds it.
  mutating func write(page id: String, _ body: [Para], _ now: Int) { guard let p = pages.by(id), p.body != body else { return }; pages.edit(id) { $0.body = body; $0.updatedAt = now }; if p.task != nil { let t = markText(body) { id in self.pages.by(id).map(self.titleOf) ?? "" }; tasks.edit(p.task) { $0.note = t.cut(50000) } } }
  /// Takes a page away with everything inside it, and the links to it.
  mutating func drop(page id: String) { guard pages.by(id) != nil else { return }; var gone: Set<String> = [id], more = true; while more { more = false; for p in pages where !gone.contains(p.id) && gone.contains(p.parent ?? "") { gone.insert(p.id); more = true } }
    pages.removeAll { gone.contains($0.id) }; for i in pages.indices where pages[i].body.contains(where: { gone.contains($0.page ?? "") }) { pages[i].body.removeAll { gone.contains($0.page ?? "") } } }
  mutating func drop(task id: String) { if let p = page(task: id) { drop(page: p.id) }; tasks.drop(id) }
  mutating func drop(topic id: String) { if let p = page(topic: id) { drop(page: p.id) }; topics.drop(id) }
  mutating func drop(subject id: String) { for t in topics where t.subjectId == id { drop(topic: t.id) }; subjects.drop(id) }
  /// A page that was opened and left empty isn't kept.
  mutating func tidy(page id: String) { if let p = pages.by(id), p.blank, inside(id).isEmpty, p.parent == nil || p.title.trim.isEmpty { drop(page: id) } }
}
// ── To and from plain words, with the usual marks: #, -, 1., [ ], >, ``` and ** ──
private let HEAD = Rx(#"^(#{1,6})\s+(.*)$"#), TODO_ = Rx(#"^(\s*)(?:[-*+]\s+)?\[( |x|X|)\]\s+(.*)$"#), BULLET = Rx(#"^(\s*)[-*+•]\s+(.*)$"#), NUMBER = Rx(#"^(\s*)\d{1,3}[.)]\s+(.*)$"#), QUOTE = Rx(#"^>\s?(.*)$"#), RULE = Rx(#"^\s*([-*_])(\s*\1){2,}\s*$"#)
private let INLINE: [(Rx, (inout Bit, [String?]) -> Void)] = [(Rx(#"`([^`\n]+)`"#), { b, _ in b.c = true }), (Rx(#"\*\*(?=\S)([^\n]+?)(?<=\S)\*\*"#), { b, _ in b.b = true }), (Rx(#"~~(?=\S)([^\n]+?)(?<=\S)~~"#), { b, _ in b.s = true }), (Rx(#"==(?=\S)([^\n=]+?)(?<=\S)=="#), { b, _ in b.hi = 95 }), (Rx(#"(?<![\w*])\*(?=[^\s*])([^*\n]+?)(?<=[^\s*])\*(?![\w*])"#), { b, _ in b.i = true }), (Rx(#"(?<!!)\[([^\]\n]+)\]\((https?://[^\s)]+)\)"#), { b, m in b.link = m[1] })]
/// Words with their marks turned into how they look.
func readInline(_ s: String) -> (t: String, m: [Bit]) {
  var first: (r: NSRange, g: [String?], set: (inout Bit, [String?]) -> Void, code: Bool)?; let all = s as NSString
  for (i, (rx, set)) in INLINE.enumerated() { if let m = rx.match(s), first == nil || m.range.location < first!.r.location { first = (m.range, [m[1], m.r.numberOfRanges > 2 ? m[2] : nil], set, i == 0) } }
  guard let f = first, let inner = f.g[0] else { return (s, []) }; let a = f.r.location, mid = f.code ? (inner, []) : readInline(inner), n = (mid.0 as NSString).length, rest = readInline(all.substring(from: NSMaxRange(f.r))); var own = Bit(at: a, n: n); f.set(&own, f.g)
  return (all.substring(to: a) + mid.0 + rest.t, flat([own] + mid.1.map { var x = $0; x.at += a; return x }) + rest.m.map { var x = $0; x.at += a + n; return x }) }
/// Looks that lie over each other, cut into a row of stretches that don't.
func flat(_ l: [Bit]) -> [Bit] { let cuts = Set(l.flatMap { [$0.at, $0.at + $0.n] }).sorted(); var o: [Bit] = []; for (a, z) in zip(cuts, cuts.dropFirst()) { var x = Bit(at: a, n: z - a); for b in l where b.at <= a && b.at + b.n >= z { x.b = b.b ?? x.b; x.i = b.i ?? x.i; x.u = b.u ?? x.u; x.s = b.s ?? x.s; x.c = b.c ?? x.c; x.hi = b.hi ?? x.hi; x.ink = b.ink ?? x.ink; x.link = b.link ?? x.link }; if !x.plain { o.append(x) } }; return o }
func readMarks(_ s: String) -> [Para] { var o: [Para] = [], code = false
  func add(_ k: String, _ t: String, _ gap: String = "", done: Bool? = nil) { let (w, m) = readInline(t), n = gap.reduce(0) { $0 + ($1 == "\t" ? 2 : 1) } / 2; o.append(Para(k: k, t: w, m: m.isEmpty ? nil : m, n: n > 0 ? min(6, n) : nil, done: done)) }
  for l in s.replacingOccurrences(of: "\r\n", with: "\n").replacingOccurrences(of: "\r", with: "\n").components(separatedBy: "\n") {
    if l.trim.hasPrefix("```") { code.toggle(); continue }; if code { o.append(Para(k: "code", t: l)); continue }
    if RULE.test(l) { o.append(Para(k: "line")) } else if let m = HEAD.match(l) { add("h\(min(3, m[1]!.count))", m[2] ?? "") } else if let m = TODO_.match(l) { add("todo", m[3] ?? "", m[1] ?? "", done: m[2]?.low == "x" ? true : nil) } else if let m = BULLET.match(l) { add("bullet", m[2] ?? "", m[1] ?? "") } else if let m = NUMBER.match(l) { add("number", m[2] ?? "", m[1] ?? "") } else if let m = QUOTE.match(l) { add("quote", m[1] ?? "") } else { add("p", l) } }
  return o }
/// A page as plain words. Looks are left out; what each line is stays.
func markText(_ l: [Para], _ title: (String) -> String = { _ in "" }) -> String { var o: [String] = [], code = false, nums: [Int: Int] = [:]
  for p in l { if (p.k == "code") != code { o.append("```"); code.toggle() }; let n = p.n ?? 0, gap = String(repeating: "  ", count: n); if p.k != "number" { nums = PARA_LISTS.contains(p.k) ? nums.filter { $0.key < n } : [:] } else { nums = nums.filter { $0.key <= n }; nums[n, default: 0] += 1 }
    switch p.k { case "h1": o.append("# " + p.t); case "h2": o.append("## " + p.t); case "h3": o.append("### " + p.t); case "bullet": o.append(gap + "- " + p.t); case "number": o.append("\(gap)\(nums[n]!). \(p.t)"); case "todo": o.append("\(gap)[\(p.done == true ? "x" : " ")] \(p.t)"); case "quote", "callout": o.append("> " + p.t); case "line": o.append("---"); case "page": o.append(title(p.page ?? "")); case "image": break; default: o.append(p.t) } }
  if code { o.append("```") }; return o.joined(separator: "\n").trim }
/// The first few words on a page, for a list.
func gist(_ p: NotePage) -> String { p.body.lazy.filter { !$0.isThing }.map(\.t.trim).first { !$0.isEmpty } ?? "" }
