import Foundation
struct KindInfo { let v: TaskKind, label: String, icon: String, hue: Double }
let KINDS: [KindInfo] = [.init(v: .build, label: "Build", icon: "hammer", hue: 255), .init(v: .bug, label: "Bug", icon: "bug", hue: 20), .init(v: .change, label: "Change", icon: "change", hue: 60), .init(v: .test, label: "Test", icon: "flask", hue: 165), .init(v: .demo, label: "Demo", icon: "demo", hue: 330), .init(v: .research, label: "Research", icon: "telescope", hue: 205)]
func kindOf(_ k: TaskKind?) -> KindInfo? { KINDS.first { $0.v == k } }
let STATUS: [(v: Status, label: String, hue: Double)] = [(.todo, "To do", 255), (.doing, "Doing", 75), (.review, "In review", 305), (.stuck, "Stuck", 15), (.done, "Done", 155)]
func statusOf(_ t: Todo) -> Status { t.done ? .done : t.status ?? .todo }
private let WORDS: [(Rx, TaskKind)] = [(Rx("^(bug|fix)$", "i"), .bug), (Rx("^(build|feature|feat)$", "i"), .build), (Rx("^(change|tweak)$", "i"), .change), (Rx("^(test|qa)$", "i"), .test), (Rx("^demo$", "i"), .demo), (Rx("^(research|explore|spike)$", "i"), .research)]
private func slug(_ s: String) -> String { rx("[^a-z0-9]").sub(s.low, "") }
struct Typed: Equatable { var title: String; var kind: TaskKind? = nil; var projectId: String? = nil; var must = false; var due: ISO? = nil }
/// "bug: login loops #vgm ! tomorrow" becomes a bug in VGM, must do, due tomorrow.
func parseTask(_ input: String, _ projects: [Project], _ today: ISO) -> Typed {
  var s = " " + input.trim + " ", o = Typed(title: "")
  if let k = rx(#"^\s*([a-z]+):\s+"#, "i").match(s), let w = WORDS.first(where: { $0.0.test(k[1]!) }) { o.kind = w.1; s = " " + (s as NSString).substring(from: k.range.length) }
  s = rx(#"\s#([\p{L}\p{N}_-]+)(?=\s)"#).subFirst(s) { m in let t = slug(m[1]!); guard !t.isEmpty, let p = projects.first(where: { slug($0.name) == t }) ?? projects.first(where: { slug($0.name).hasPrefix(t) }) else { return m.all }; o.projectId = p.id; return "" }
  s = rx(#"\s!{1,3}(?=\s)"#).subFirst(s) { _ in o.must = true; return "" }.trim
  // Only a plain day counts as a due date. "Before the 12 pm demo" keeps its words.
  let when = parseWhen(s, today); if let d = when.date, when.start == nil, !when.title.isEmpty { o.due = d; s = when.title }
  o.title = s.orNil ?? input.trim; return o
}
/// "@Arijit send the file" belongs to Arijit. Anything else is mine.
func parseAction(_ t: String) -> (who: String, text: String) { rx(#"^@([\p{L}\p{N}._-]+)[\s,:]+(.+)$"#).match(t.trim).map { ($0[1]!, $0[2]!.trim) } ?? ("", t.trim) }
enum Mark: String { case action, decision, question }
/// While typing notes: "[] do this", "! we decided", "? still open".
func marker(_ line: String) -> (to: Mark, text: String)? { guard let m = rx(#"^\s*(\[\s?\]|todo:|!|decided:|\?|question:)\s*(\S.*)$"#, "i").match(line) else { return nil }; let k = m[1]!.low; return (k.hasPrefix("[") || k == "todo:" ? .action : k == "!" || k == "decided:" ? .decision : .question, m[2]!.trim) }
/// Work, as opposed to life: it has a project that isn't personal, or a kind, or a place on the board.
func isWork(_ s: Planner, _ t: Todo) -> Bool { t.projectId?.isEmpty == false ? s.projects.by(t.projectId)?.personal != true : t.kind != nil || t.shipNote?.isEmpty == false || t.status != nil }
/// Work that got finished, newest first.
func shipped(_ s: Planner) -> [Todo] { steady(s.tasks.filter { $0.done && $0.doneAt?.isEmpty == false && isWork(s, $0) }) { a, b in a.doneAt != b.doneAt ? cmp(b.doneAt!, a.doneAt!) : cmp(a.order, b.order) } }
private func name(_ s: Planner, _ t: Todo) -> String { (s.projects.by(t.projectId).map { $0.name + ": " } ?? "") + t.title }
struct Standup { let last: ISO?, done: [Todo], today: [Todo], now: [Todo], stuck: [Todo] }
func standup(_ s: Planner, _ day: ISO) -> Standup {
  let all = shipped(s), last = all.first { $0.doneAt! < day && diffDays($0.doneAt!, day) <= 4 }?.doneAt, open = s.tasks.filter { !$0.done && isWork(s, $0) }
  let now = steady(open.filter { t in t.status == .doing || t.status == .review || (t.status != .stuck && (pickedFor(s, t, day) || (t.due != nil && t.due! <= day))) }) { $0.priority != $1.priority ? $0.priority - $1.priority : cmp($0.order, $1.order) }
  return Standup(last: last, done: last == nil ? [] : all.filter { $0.doneAt == last }, today: all.filter { $0.doneAt == day }, now: now, stuck: steady(open.filter { $0.status == .stuck }) { cmp($0.order, $1.order) })
}
func lastLabel(_ last: ISO?, _ day: ISO) -> String { last == nil || last == addDays(day, -1) ? "Yesterday" : "On \(DAYS_LONG[dow(last!)])" }
private func list(_ h: String, _ l: [String]) -> [String] { l.isEmpty ? [] : [h] + l.map { "• " + $0 } + [""] }
func standupText(_ s: Planner, _ day: ISO) -> String { let u = standup(s, day); return (list(lastLabel(u.last, day), u.done.map { name(s, $0) }) + list("Today", u.today.map { name(s, $0) + " (done)" } + u.now.map { name(s, $0) + ($0.status == .review ? " (in review)" : "") }) + list("Stuck", u.stuck.map { name(s, $0) + ($0.waiting?.orNil.map { ", waiting on \($0)" } ?? "") })).joined(separator: "\n").trim }
func weekText(_ s: Planner, _ from: ISO, _ projectId: String? = nil) -> String {
  func n(_ t: Todo) -> String { s.projects.by(t.projectId)?.name ?? "Other" }; let l = shipped(s).filter { weekStart($0.doneAt!) == from && (projectId == nil || $0.projectId == projectId) }
  return (["Shipped, week of \(fmtShort(from))", ""] + l.map(n).unique.flatMap { k in list(k, l.filter { n($0) == k }.map { t in t.title + (t.shipNote?.orNil.map { ". " + rx(#"\s*\n\s*"#).sub($0, " ") } ?? "") }) }).joined(separator: "\n").trim
}
func actionsOf(_ s: Planner, _ m: Meeting) -> [Todo] { steady(s.tasks.filter { $0.meetingId == m.id }) { cmp($1.order, $0.order) } }
func meetingText(_ s: Planner, _ m: Meeting) -> String {
  let acts = actionsOf(s, m).map { "\(s.profile.name.orNil ?? "Me"): \($0.title)" } + m.others.map { "\($0.who): \($0.text)" }
  let head = ["\(m.title.orNil ?? "Meeting"), \(fmtShort(m.date))\(m.start.map { ", " + fmtTime($0) } ?? "")"] + (m.people.isEmpty ? [] : ["With " + m.people]) + [""]
  return (head + list("Decisions", m.decisions.map(\.text)) + list("Action items", acts) + list("Open questions", m.questions.filter { !$0.done }.map(\.text)) + (m.notes.trim.isEmpty ? [] : ["Notes", m.notes.trim])).joined(separator: "\n").trim
}
func stampOf(_ at: Int) -> String { let d = Date(timeIntervalSince1970: Double(at) / 1000); return "\(fmtShort(iso(d))), \(fmtTime(minuteOf(d)))" }
// ── The inbox: tasks fetched from a tracker into a file next to the planner, waiting to be chosen. ──
struct InboxItem: Codable, Equatable, Identifiable { var ref: String, title: String, project: String; var status: Status? = nil; var kind: TaskKind? = nil; var note: String? = nil; var from: String? = nil; var waiting: String? = nil; var due: ISO? = nil; var createdAt: ISO? = nil; var key: String? = nil; var priority: Int? = nil; var pr: Int? = nil; /// The meeting it came out of.
  var meet: String? = nil; var id: String { ref } }
struct Theirs: Codable, Equatable { var who: String, text: String }
/// A meeting's notes, waiting to be chosen. `mine` means I was there.
struct MeetIn: Codable, Equatable, Identifiable { var ref: String, title: String, date: ISO; var start: Int? = nil; var project: String; var key: String? = nil; var people: String, mine: Bool, notes: String, decisions: [String], questions: [String], others: [Theirs]; var link: String? = nil; var id: String { ref } }
/// `open` is every reference still open there, whoever has it, and `keys` the projects it covers.
struct Inbox: Codable, Equatable { var source: String, at: ISO, items: [InboxItem]; var meetings: [MeetIn]? = nil; var open: [String]? = nil; var keys: [String]? = nil }
func readInbox(_ d: Data?) -> Inbox? {
  guard let d, let o = try? JSONSerialization.jsonObject(with: d) as? [String: Any], o["items"] is [Any], var b = try? JSONDecoder().decode(Inbox.self, from: d) else { return nil }
  b.items = b.items.filter { !$0.ref.isEmpty && !$0.title.trim.isEmpty }.map { var i = $0; i.title = i.title.trim.cut(200); i.project = i.project.trim.isEmpty ? "Work" : i.project.trim.cut(50); return i }
  if !(o["source"] is String) { b.source = "your tracker" }; b.meetings = (b.meetings ?? []).filter { !$0.ref.isEmpty && isISO($0.date) }; if b.open == nil || b.keys == nil { b.open = nil; b.keys = nil }; return b
}
private let GUESS: [(Rx, TaskKind)] = [(Rx(#"\b(bug|fix|mismatch|broken|error)\b"#, "i"), .bug), (Rx(#"^(test|retest|check|confirm|verify|validate)\b"#, "i"), .test), (Rx(#"^(experiment|explore|research|investigate|map)\b"#, "i"), .research), (Rx(#"^(switch|change|remove|rescale|update|clarify|adjust)\b"#, "i"), .change), (Rx(#"^(build|implement|create|add|make|set up|deploy|ingest|finish|model|integrate|publish|show|flag|use|take)\b"#, "i"), .build), (Rx(#"\bdemo\b"#, "i"), .demo)]
func guessKind(_ t: String) -> TaskKind? { GUESS.first { $0.0.test(t) }?.1 }

// ── What Pulsar hands over. Everything in it was written by other people, so nothing is taken for granted. ──
typealias Json = [String: Any]
struct PulsarProject { let key: String, name: String, aliases: [String] }
struct Pull { var projects: [PulsarProject] = [], missed: [String] = [], open: [String] = [], tasks: [Json] = [], meetings: [Json] = [], others: [(meeting: String, who: String, text: String)] = [] }
private func str(_ x: Any?, _ n: Int = 300) -> String { (x as? String)?.trim.cut(n) ?? "" }
private func localDay(_ x: Any?) -> ISO? { let s = str(x); return isISO(s) ? s : parseStamp(s).map { iso($0) } }
private func line(_ x: Any?) -> String { if let s = x as? String { return s.trim }; guard let o = x as? Json else { return "" }; return line(o["text"] ?? o["title"]) }
private func lines(_ x: Any?) -> [String] { (x as? [Any])?.map(line).filter { !$0.isEmpty }.map { $0.cut(500) } ?? [] }
func toInbox(_ p: Pull, me: String, at: ISO) -> Inbox {
  let met = Dictionary(p.meetings.map { ($0["id"] as? String ?? "", $0) }, uniquingKeysWith: { $1 })
  let items = p.tasks.filter { !str($0["ref"]).isEmpty && !str($0["title"]).isEmpty }.map { t -> InboxItem in
    let m = (t["meeting_id"] as? String).flatMap { met[$0] }, pri = str(t["priority"]), k = t["kind"] as? String; var i = InboxItem(ref: str(t["ref"], 40), title: str(t["title"], 200), project: str(t["project_name"], 50).orNil ?? "Work", key: str(t["project_key"], 20))
    i.status = ["in_progress": .doing, "investigating": .doing, "blocked": .stuck][t["status"] as? String ?? ""]; i.kind = k == "bug" ? .bug : k == "change" ? .change : nil; i.note = str(t["description"], 20000).orNil; i.from = str(m?["title"], 160).orNil ?? str(t["source_label"], 160).orNil
    i.waiting = (str(t["blocked_reason"]).orNil ?? str(t["blocked_on"]).orNil)?.cut(120); i.due = localDay(t["due_date"]); i.createdAt = localDay(t["created_at"]); i.pr = t["pr_number"] as? Int; i.meet = str(t["meeting_id"], 80).orNil; i.priority = ["high", "urgent", "critical"].contains(pri) ? 1 : pri == "low" ? 3 : nil; return i }
  let meets = p.meetings.compactMap { m -> MeetIn? in
    let id = str(m["id"], 80); guard !id.isEmpty, let day = localDay(m["held_on"]) else { return nil }; let who = (m["attendees"] as? [Any])?.compactMap { $0 as? Json } ?? [], s = str(m["summary"], 20000), n = str(m["notes"], 45000), url = str(m["url"], 600)
    return MeetIn(ref: id, title: str(m["title"], 160).orNil ?? "Meeting", date: day, start: parseStamp(str(m["started_at"])).map(minuteOf), project: str(m["project_name"], 50).orNil ?? "Work", key: str(m["project_key"], 20), people: who.map { str($0["name"], 60) }.filter { !$0.isEmpty }.joined(separator: ", ").cut(300), mine: who.contains { $0["user_id"] as? String == me },
      notes: (n.contains(s) || s.isEmpty ? n : [s, n].filter { !$0.isEmpty }.joined(separator: "\n\n")).cut(50000), decisions: lines(m["decisions"]), questions: lines(m["open_questions"]), others: p.others.filter { $0.meeting == id && !str($0.text).isEmpty }.map { Theirs(who: str($0.who, 60).orNil ?? "Someone", text: str($0.text)) }, link: url.hasPrefix("https://") ? url : nil) }
  return Inbox(source: "Pulsar", at: at, items: items, meetings: steady(meets) { cmp($1.date, $0.date) }, open: p.open, keys: p.projects.map(\.key))
}
extension Planner {
  /// The project a name belongs to, made if it's new.
  mutating func projectFor(_ name: String, _ key: String?, hue: ([Double]) -> Double) -> String {
    let k = key?.orNil; if let p = projects.first(where: { k != nil && $0.key == k }) ?? projects.first(where: { $0.name.low == name.low }) { if let k, p.key == nil { projects.edit(p.id) { $0.key = k } }; return p.id }
    let id = uid(); projects.append(Project(id: id, name: name, hue: hue(projects.map(\.hue)), key: k)); return id
  }
  mutating func bringTasks(_ l: [InboxItem], _ at: ISO, hue: ([Double]) -> Double) {
    var n = max(-1, tasks.map(\.order).max() ?? -1) + 1
    for i in l where !tasks.contains(where: { $0.ref == i.ref }) { let p = projectFor(i.project, i.key, hue: hue); tasks.append(Todo(id: uid(), title: i.title, priority: i.priority ?? 2, note: i.note ?? "", createdAt: i.createdAt ?? at, order: n, status: i.status == .todo || i.status == .done ? nil : i.status, kind: i.kind ?? guessKind(i.title), waiting: i.waiting?.orNil, from: i.from?.orNil, ref: i.ref)); n += 1
      let k = tasks.count - 1; tasks[k].projectId = p; tasks[k].due = i.due; tasks[k].pr = i.pr; tasks[k].meetingId = i.meet.flatMap { r in meetings.first { $0.ref == r }?.id } }
  }
  mutating func bringMeetings(_ l: [MeetIn], _ box: Inbox, hue: ([Double]) -> Double) {
    func it(_ t: String) -> Tick { Tick(id: uid(), text: t, done: false) }
    for m in l where !meetings.contains(where: { $0.ref == m.ref }) { let p = projectFor(m.project, m.key, hue: hue), id = uid()
      meetings.append(Meeting(id: id, title: m.title, date: m.date, start: m.start, projectId: p, people: m.people, notes: m.notes, decisions: m.decisions.map(it), questions: m.questions.map(it), others: m.others.map { Owed(id: uid(), text: $0.text, done: false, who: $0.who) }, updatedAt: ms(now()), ref: m.ref, link: m.link))
      let refs = Set(box.items.filter { $0.meet == m.ref }.map(\.ref)); for i in tasks.indices where tasks[i].meetingId == nil && tasks[i].ref.map(refs.contains) == true { tasks[i].meetingId = id } }
  }
}
/// Tasks on the board that Pulsar no longer lists as open.
func finishedThere(_ s: Planner, _ box: Inbox?) -> [Todo] { guard let o = box?.open, !o.isEmpty, let k = box?.keys else { return [] }; let open = Set(o), keys = Set(k); return s.tasks.filter { t in guard let r = t.ref, !r.isEmpty, !t.done, !open.contains(r) else { return false }; return keys.contains(rx(#"-T?\d+$"#).sub(r, "")) && s.inboxDone["done|" + r] != true && s.projects.by(t.projectId)?.personal != true } }
struct Person: Codable, Equatable, Identifiable { var id: String, name: String, email: String }
/// Whoever in the list has the name this Mac belongs to. Only when there's exactly one.
func whoAmI(_ l: [Person], _ names: String...) -> Person? { func f(_ s: String) -> [String] { rx(#"[^\p{L}]+"#).split(s.low).filter { !$0.isEmpty } }; for n in names { let w = f(n); if w.isEmpty { continue }; let same = l.filter { p in let q = f(p.name); return w.allSatisfy(q.contains) }; if same.count == 1 { return same[0] } }; return nil }

/// What today asks for: picked, due, late, or finished today. One that was given a later day waits for it.
func forToday(_ s: Planner, _ day: ISO) -> [Todo] { s.tasks.filter { t in t.done ? t.doneAt == day : pickedFor(s, t, day) || t.due != nil && t.due! <= day && (t.focus ?? "") <= day }.sorted { a, b in a.done != b.done ? !a.done : a.priority != b.priority ? a.priority < b.priority : a.order < b.order } }
