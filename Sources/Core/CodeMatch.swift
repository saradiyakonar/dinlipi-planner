import Foundation
/// What GitHub says I did in one repo.
struct Pr: Codable, Equatable { var n: Int, title: String, url: String; var state = PrState.open; var branch: String, body: String, at: String, made: String, commits: Int, lines: [String]; var log: [Line]? = nil }
struct Commit: Codable, Equatable { var sha: String, title: String, body: String, at: String, url: String, branch: String }
/// `only` is branches that are only on this Mac.
struct RepoWork: Codable, Equatable { var repo: String; var main: String? = nil; var prs: [Pr] = []; var commits: [Commit] = []; var why: String? = nil; var only: [String]? = nil }
/// What git on this Mac says I did in one repo. A commit with no url hasn't been pushed. `was` is where a commit went when it was amended or rebased, or '' if it's gone.
struct LocalWork: Codable, Equatable { var repo: String, main: String; var commits: [Commit] = []; var only: [String] = []; var was: [String: String] = [:] }
struct Repo: Codable, Equatable, Identifiable { var repo: String, name: String, about: String, url: String; var `private` = false, fork = false, old = false; var at: String, stars: Int, lang: String, color: String; var id: String { repo } }
/// Something that hasn't found its task. `guess` is only a hint.
struct Loose: Codable, Equatable, Identifiable { var code: Code, words: String; var guess: String? = nil; var id: String { code.id } }
// ── The short code that ties a branch to a task ──
func taskCode(_ t: Todo) -> String { t.ref ?? "DL-" + t.id.prefix(5) }
private func plain(_ s: String) -> String { rx("^-+|-+$").sub(rx("[^a-z0-9]+").sub(s.low.decomposedStringWithCompatibilityMapping, "-"), "") }
func branchFor(_ t: Todo) -> String { var s = plain(taskCode(t)); for x in plain(t.title).parts("-") where !x.isEmpty { if s.count + x.count > 48 { break }; s += "-" + x }; return s }
func mentions(_ text: String, _ code: String) -> Bool { rx("(?<![a-z0-9])" + plain(code).parts("-").joined(separator: "[-_ ]?") + "(?![a-z0-9])", "i").test(text) }
// ── How alike two names are ──
private let DULL = Set("a an the to for of in on at by and or with from into is be it its as that this fix fixes fixed fixing add adds added adding feature features feat bug bugs bugfix chore change changes changed update updates updated wip merge pull request branch main master develop dev staging hotfix release refactor new make use build implement create support issue task work".parts(" "))
private let wordsMemo = Memo<String, [String]> { s in rx(#"[^\p{L}\p{N}]+"#).split(rx("([a-z])([A-Z])").sub(s, "$1 $2").low).filter { $0.count > 1 && !DULL.contains($0) && !rx(#"^\d+$"#).test($0) }.map { $0.count > 4 ? rx("(ing|ed|es|s)$").sub($0, "") : $0 }.unique }
func wordsOf(_ s: String) -> [String] { wordsMemo(s) }
/// 0 to 1. Two different words have to agree before it counts for much.
func alike(_ a: String, _ b: String) -> Double { let A = wordsOf(a), B = wordsOf(b), n = A.filter(B.contains).count; if n == 0 { return 0 }; let dice = 2 * Double(n) / Double(A.count + B.count), inside = Double(n) / Double(min(A.count, B.count)); return n < 2 ? dice * 0.5 : max(dice, n > 2 ? inside * 0.85 : 0) }
private let SURE = 0.62, CLEAR = 0.15, HINT = 0.24, KEEP = 40
private func dayAt(_ at: String) -> ISO { parseStamp(at).map { iso($0) } ?? "" }
/// Branches everyone shares. A commit there stands by itself.
private let SHARED = Rx("^(main|master|develop|development|dev|staging|stage|prod|production|release|test|qa)$", "i")
func isShared(_ b: String, _ main: String?) -> Bool { b == main || SHARED.test(b) }
struct Piece { var code: Code, names: [String], text: String, made: String, log: [Line] }
private func newest(_ l: [Line]) -> [Line] { steady(l) { cmp($1.at, $0.at) } }
/// The credits git adds at the bottom aren't part of what was done.
func tidyBody(_ b: String?) -> String { (b ?? "").parts("\n").filter { !rx(#"^\s*(co-authored-by|signed-off-by|reviewed-by|change-id|claude-session):|generated with \[?claude"#, "i").test($0) }.joined(separator: "\n").trim.cut(600) }
private func line(_ l: Line) -> Line { Line(sha: l.sha, title: l.title, body: tidyBody(l.body).orNil, at: l.at, url: l.url?.orNil) }
private func line(_ c: Commit) -> Line { line(Line(sha: c.sha, title: c.title, body: c.body, at: c.at, url: c.url)) }
private func bySha(_ l: [Line]) -> [Line] { var o: [Line] = [], at: [String: Int] = [:]; for x in l { if let i = at[x.sha] { o[i] = x } else { at[x.sha] = o.count; o.append(x) } }; return o }
/// GitHub and this Mac together. A commit both know about counts once, and GitHub's word on it wins, because it has the link.
func joinWork(_ hub: [RepoWork], _ local: [LocalWork]) -> [RepoWork] { hub.map { r in local.first { $0.repo.low == r.repo.low }.map { both(r, $0) } ?? r } + local.filter { l in !hub.contains { $0.repo.low == l.repo.low } }.map { both(RepoWork(repo: $0.repo), $0) } }
private func both(_ r: RepoWork, _ l: LocalWork) -> RepoWork {
  let main = r.main?.orNil ?? l.main, known = Set(r.commits.map(\.sha) + r.prs.flatMap { ($0.log ?? []).map(\.sha) }); var prs = r.prs, commits = r.commits
  for b in l.commits.map(\.branch).unique {
    func live(_ p: Pr) -> Bool { p.state == .open || p.state == .draft }
    let mine = l.commits.filter { $0.branch == b }, p = isShared(b, main) ? nil : steady(r.prs.filter { $0.branch == b }) { live($0) != live($1) ? (live($0) ? -1 : 1) : $0.made < $1.made ? 1 : -1 }.first, there = p != nil ? p!.log ?? [] : r.commits.filter { $0.branch == b }.map { Line(sha: $0.sha, title: $0.title, at: $0.at) }
    // After a rebase both have the same commit under two numbers, so only what's here more times than there is new.
    var spare: [String: Int] = [:]; for c in mine { spare[c.title, default: 0] += 1 }; for c in there where spare[c.title] != nil { spare[c.title]! -= 1 }
    let more = mine.filter { c in if known.contains(c.sha) { return false }; if let p, live(p) ? !c.url.isEmpty && p.commits > there.count : c.at <= p.at { return false }; let n = spare[c.title]!; if n < 1 { return false }; spare[c.title] = n - 1; return true }; if more.isEmpty { continue }
    if let p, let i = prs.firstIndex(of: p) { prs[i].commits += more.count; prs[i].lines += more.map(\.title); prs[i].log = more.map { Line(sha: $0.sha, title: $0.title, body: $0.body, at: $0.at, url: $0.url) } + there } else { commits += more }
  }
  let seen = Set(r.commits.map(\.branch)); var o = r; o.main = main; o.prs = prs; o.commits = steady(commits) { cmp($1.at, $0.at) }; o.only = l.only.filter { !seen.contains($0) }; return o
}
struct Ask: Codable, Equatable { var sha: String; var branch: String? = nil }
/// Commits under tasks that aren't on GitHub, so git can say what became of them.
func unpushed(_ s: Planner) -> [String: [Ask]] { var out: [String: [Ask]] = [:]; for c in s.tasks.flatMap({ $0.code ?? [] }) { for l in c.kind == .commit ? (c.url.isEmpty ? [Ask(sha: c.id.from(2))] : []) : (c.log ?? []).filter({ $0.url?.orNil == nil }).map({ Ask(sha: $0.sha, branch: c.branch) }) where out[c.repo]?.contains(where: { $0.sha == l.sha }) != true { out[c.repo, default: []].append(l) } }; return out }
extension Planner {
  /// Follows commits that were amended or rebased, and lets go of ones that were thrown away.
  mutating func follow(_ local: [LocalWork]) {
    for r in local where !r.was.isEmpty { let by = Dictionary(r.commits.map { ($0.sha, line($0)) }, uniquingKeysWith: { $1 }); for i in tasks.indices where tasks[i].code?.contains(where: { $0.repo == r.repo }) == true { let all = tasks[i].code!; var seen = Set<String>()
      let next = all.flatMap { c -> [Code] in if c.repo != r.repo { return [c] }
        if c.kind == .commit { guard let to = r.was[c.id.from(2)] else { return [c] }; guard var n = by[to], !all.contains(where: { $0.id == "c:" + to }) else { return [] }; if c.log?.first?.sure == true { n.sure = true }; var x = c; x.id = "c:" + to; x.title = n.title; x.at = n.at; x.url = n.url ?? ""; x.log = [n]; return [x] }
        guard let was = c.log else { return [c] }; let log = was.flatMap { l -> [Line] in guard let to = r.was[l.sha] else { return [l] }; guard var n = by[to] else { return [] }; if l.sure == true { n.sure = true }; return [n] }.filter { seen.insert(c.id + $0.sha).inserted }; var x = c; x.log = log.isEmpty ? nil : log; return [x] }
      tasks[i].code = next.isEmpty ? nil : next } }
  }
}
func urlPart(_ s: String) -> String { s.addingPercentEncoding(withAllowedCharacters: CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.!~*'()")) ?? s }
func branchPath(_ b: String) -> String { b.parts("/").map(urlPart).joined(separator: "/") }
/// Pull requests, branches that have no pull request yet, and commits made straight to the main branch.
func unitsOf(_ r: RepoWork) -> [Piece] {
  let web = "https://github.com/" + r.repo, heads = Set(r.prs.map(\.branch)); var by: [String: [Commit]] = [:], order: [String] = []
  var out = r.prs.map { p in Piece(code: Code(id: "pr:\(r.repo)#\(p.n)", kind: .pr, repo: r.repo, branch: p.branch, n: p.n, title: p.title, url: p.url, state: p.state, at: p.at, commits: p.commits), names: [p.title, p.branch], text: ([p.title, p.branch, p.body] + p.lines + (p.log ?? []).map { $0.body ?? "" }).joined(separator: "\n"), made: p.made, log: newest((p.log ?? []).map(line))) }
  for c in r.commits { if !c.branch.isEmpty && !isShared(c.branch, r.main) && !heads.contains(c.branch) { if by[c.branch] == nil { order.append(c.branch) }; by[c.branch, default: []].append(c) } else if isShared(c.branch, r.main) || !heads.contains(c.branch) { out.append(Piece(code: Code(id: "c:" + c.sha, kind: .commit, repo: r.repo, title: c.title, url: c.url, at: c.at), names: [c.title], text: c.title + "\n" + c.body, made: c.at, log: [line(c)])) } }
  for b in order { let l = by[b]!, at = l.map(\.at).max() ?? ""; out.append(Piece(code: Code(id: "br:\(r.repo)@\(b)", kind: .branch, repo: r.repo, branch: b, title: b, url: r.only?.contains(b) == true ? "" : "\(web)/tree/\(branchPath(b))", at: at, commits: l.count), names: [b] + (l.count < 4 ? l.map(\.title) : []), text: ([b] + l.flatMap { [$0.title, $0.body] }).joined(separator: "\n"), made: at, log: newest(l.map(line)))) }
  return out
}
private func linked(_ t: Todo, _ c: Code) -> Bool {
  if c.url.isEmpty { return false }; let l = ((t.links ?? []) + [t.note]).joined(separator: "\n").low, u = c.url.low; if c.kind == .commit { guard let i = u.lastIndex(of: "/") else { return false }; return l.contains(u[...i] + u[u.index(after: i)...].prefix(7)) }
  var from = l.startIndex; while let r = l.range(of: u, range: from..<l.endIndex) { let n = r.upperBound < l.endIndex ? String(l[r.upperBound]) : ""; if !rx(#"[\w-]"#).test(n) { return true }; from = l.index(after: r.lowerBound) }; return false
}
private func sameBranch(_ c: Code, _ repo: String, _ b: String?) -> Bool { c.kind != .commit && b?.isEmpty == false && c.repo == repo && c.branch == b }
/// The commits in a unit that are for each of its tasks. One task has all of them. Several keep their own, and what nobody claimed stays unclaimed.
private func share(_ s: Planner, _ u: Piece, _ tasks: [Todo], _ was: (Todo) -> Code?) -> [[Line]] {
  func off(_ t: Todo, _ l: Line) -> Bool { s.codeOff["\(t.id)|c:\(l.sha)"] == true }; let by = Dictionary(u.log.map { ($0.sha, $0) }, uniquingKeysWith: { $1 }), names = Dictionary(u.log.map { ($0.title, $0) }, uniquingKeysWith: { $1 })
  // A rebase gives a commit a new number, so it's found again by its message.
  let again = tasks.map { t -> [Line] in let old = was(t)?.log ?? [], had = Set(old.map(\.sha)); return old.map { l in var n = by[l.sha] ?? (names[l.title].flatMap { had.contains($0.sha) ? nil : $0 } ?? l); if l.body?.orNil != nil && n.body?.orNil == nil { n.body = l.body }; if l.sure == true { n.sure = true }; return n } }
  let told = tasks.enumerated().map { i, t -> [Line] in let mine = again[i].filter { $0.sure == true }, have = Set(mine.map(\.sha)); return mine + u.log.filter { !have.contains($0.sha) && !off(t, $0) && mentions("\($0.title)\n\($0.body ?? "")", taskCode(t)) }.map { var l = $0; l.sure = true; return l } }
  return tasks.enumerated().map { i, t in let taken = Set(told.flatMap { $0 }.map(\.sha)), rest = (tasks.count == 1 || u.code.kind == .commit ? u.log + again[i] : again[i]).filter { l in !off(t, l) && (u.code.kind == .commit ? !told[i].contains { $0.sha == l.sha } : !taken.contains(l.sha)) }; return Array(newest(bySha(told[i] + rest)).prefix(KEEP)) }
}
struct Filed: Codable, Equatable { var task: String, code: Code, fresh: Bool; var to: Status? = nil }
struct Matched { var filed: [Filed] = [], loose: [Loose] = [] }
/// Works out which task each thing belongs to. Changes nothing itself.
func matchCode(_ s: Planner, _ repos: [RepoWork], _ today: ISO) -> Matched {
  var filed: [Filed] = [], loose: [Loose] = []; let units = repos.map { r in (r: r, of: Set(s.projects.filter { $0.repos?.contains { $0.low == r.repo.low } == true }.map(\.id)), l: unitsOf(r)) }
  let held = Set(s.tasks.flatMap { ($0.code ?? []).filter { $0.kind != .commit }.flatMap { ($0.log ?? []).map(\.sha) } })
  for (r, of, l) in units { for u in l { let id = u.code.id
    // Merged here without a pull request: its task has it already, as part of the branch.
    if u.code.kind == .commit && held.contains(u.log[0].sha) && !s.tasks.contains(where: { $0.code?.contains { $0.id == id } == true }) { continue }
    func off(_ t: Todo) -> Bool { s.codeOff["\(t.id)|\(id)"] == true }; func had(_ t: Todo) -> Code? { t.code?.first { $0.id == id } ?? (u.code.kind == .pr ? t.code?.first { $0.kind == .branch && sameBranch($0, r.repo, u.code.branch) } : nil) }
    func inside(_ t: Todo) -> Bool { t.projectId.map(of.contains) == true }; let old = s.tasks.filter { had($0) != nil }
    func elsewhere(_ t: Todo) -> Bool { units.contains { x in x.r.repo != r.repo && t.projectId.map(x.of.contains) == true && x.r.prs.contains { $0.n == t.pr } } }
    var hits: [(t: Todo, how: String)] = []; for t in s.tasks where !off(t) { if mentions(u.text, taskCode(t)) { hits.append((t, "code")) } else if linked(t, u.code) || (u.code.kind == .pr && t.pr != nil && t.pr == u.code.n && inside(t) && !elsewhere(t)) { hits.append((t, "link")) } }
    var guess: String?
    if hits.isEmpty && old.isEmpty {
      let score = steady(s.tasks.filter { t in inside(t) && !off(t) && !(t.done && t.doneAt != nil && t.doneAt! < addDays(dayAt(u.made), -3)) }.map { t in (t: t, v: u.names.map { alike($0, t.title) }.max() ?? 0) }) { cmp($1.v, $0.v) }
      if let a = score.first { if a.v >= SURE && a.v - (score.at(1)?.v ?? 0) >= CLEAR { hits = [(a.t, "name")] } else if a.v >= HINT { guess = a.t.id } } }
    for t in old where !hits.contains(where: { $0.t.id == t.id }) { hits.append((t, had(t)!.how)) }
    if hits.isEmpty { if s.codeOff[id] != true { var c = u.code; c.how = "hand"; c.log = u.log.isEmpty ? nil : Array(u.log.prefix(KEEP)); loose.append(Loose(code: c, words: u.names.joined(separator: " "), guess: guess)) }; continue }
    let logs = share(s, u, hits.map(\.t), had), some = hits.count > 1 && logs.contains { !$0.isEmpty }
    for (i, h) in hits.enumerated() { let t = h.t, was = t.code?.first { $0.id == id }, up = t.code?.contains { $0.kind == .branch && sameBranch($0, r.repo, u.code.branch) } == true, log = logs[i], recent = dayAt(u.code.at) >= addDays(today, -14), st = t.status
      let to: Status? = t.done || st == .stuck || !recent ? nil : u.code.state == .open && was?.state != .open && st != .review && (!some || !log.isEmpty) ? .review : was == nil && !up && st == nil && (u.code.kind == .branch || u.code.state == .draft) ? .doing : nil
      var c = u.code; c.how = was?.how ?? h.how; c.log = log.isEmpty ? nil : log; filed.append(Filed(task: t.id, code: c, fresh: was == nil && !up, to: to)) } } }
  return Matched(filed: filed, loose: steady(loose) { $0.code.at < $1.code.at ? 1 : $0.code.at > $1.code.at ? -1 : 0 })
}
/// Whether filing would change anything, so a quiet sync doesn't rewrite the planner for nothing.
func worth(_ s: Planner, _ l: [Filed]) -> [Filed] { l.filter { f in guard f.to == nil, let c = s.tasks.by(f.task)?.code?.by(f.code.id) else { return true }; return c.state != f.code.state || c.title != f.code.title || c.url != f.code.url || c.at != f.code.at || c.commits != f.code.commits || c.log != f.code.log } }
extension Planner {
  mutating func putFiled(_ l: [Filed]) { for f in l { tasks.edit(f.task) { t in let rest = (t.code ?? []).filter { $0.id != f.code.id && !(f.code.kind == .pr && $0.kind == .branch && $0.repo == f.code.repo && $0.branch == f.code.branch) }; t.code = steady(rest + [f.code]) { cmp($1.at, $0.at) }; if let to = f.to { t.status = to } } } }
  /// Files something by hand, wherever it was before.
  mutating func fileUnder(_ c: Code, _ task: String) { codeOff[c.id] = nil; codeOff["\(task)|\(c.id)"] = nil; var x = c; x.how = "hand"; putFiled([Filed(task: task, code: x, fresh: true)]) }
  /// Takes something off a task, for good.
  mutating func takeOff(_ id: String, _ task: String) { tasks.edit(task) { t in if t.code != nil { t.code!.drop(id); if t.code!.isEmpty { t.code = nil } } }; codeOff["\(task)|\(id)"] = true }
  /// Moves a task between the board's columns.
  mutating func setStatus(_ id: String, _ to: Status, _ day: ISO) { tasks.edit(id) { t in if to == .done { if !t.done { t.doneAt = day }; t.done = true; return }; t.done = false; t.doneAt = nil; t.status = to == .todo ? nil : to } }
  mutating func notYet(_ t: Todo) { codeOff[doneKey(t)] = true }
  /// Says exactly which tasks a branch is for, and which of its commits go with which.
  mutating func setTasks(_ c: Code, _ ids: [String], _ who: [String: [String]], _ lines: [Line]) {
    for t in tasks where !ids.contains(t.id) && t.code?.by(c.id) != nil { takeOff(c.id, t.id) }; codeOff[c.id] = nil; let sole = ids.count == 1
    for id in ids { guard let t = tasks.by(id) else { continue }; let was = t.code?.by(c.id); func mine(_ l: Line) -> Bool { sole || who[l.sha]?.contains(id) == true }
      let log = Array(lines.filter(mine).map { l in var x = l; if !sole { x.sure = true }; return x }.prefix(KEEP)); codeOff["\(id)|\(c.id)"] = nil
      for l in lines { if mine(l) { codeOff["\(id)|c:\(l.sha)"] = nil } else if was?.log?.contains(where: { $0.sha == l.sha }) == true { codeOff["\(id)|c:\(l.sha)"] = true } }
      var x = c; x.how = was?.how ?? "hand"; x.log = log.isEmpty ? nil : log; putFiled([Filed(task: id, code: x, fresh: was == nil)]) }
  }
}
private func doneKey(_ t: Todo) -> String { "done|\(t.id)|\(t.code?.first { $0.kind == .pr }?.id ?? "undefined")" }
// ── Several tasks on one branch ──
/// Everything that's the same branch or pull request, whichever task it's looked at from.
func onBranch(_ s: Planner, _ id: String) -> [Todo] { s.tasks.filter { $0.code?.contains { $0.id == id } == true } }
/// Every commit known on it: what GitHub says, and what its tasks hold.
func allLines(_ s: Planner, _ c: Code, _ u: [Line] = []) -> [Line] { newest(bySha(onBranch(s, c.id).flatMap { $0.code!.by(c.id)!.log ?? [] } + (c.log ?? []) + u).map { var l = $0; l.sure = nil; return l }) }
/// The one already on GitHub's list, or already under a task, for a branch of this name.
func findBranch(_ s: Planner, _ repos: [RepoWork], _ repo: String, _ branch: String) -> Code? { steady((repos.first { $0.repo.low == repo.low }.map(unitsOf) ?? []).filter { $0.code.branch == branch }) { cmp($1.code.at, $0.code.at) }.first?.code ?? steady(s.tasks.flatMap { $0.code ?? [] }.filter { sameBranch($0, repo, branch) }) { cmp($1.at, $0.at) }.first }
func newBranch(_ repo: String, _ branch: String, _ at: String) -> Code { Code(id: "br:\(repo)@\(branch)", kind: .branch, repo: repo, branch: branch, title: branch, url: "", at: at) }
/// A name git accepts, close to what was typed.
func branchName(_ t: String) -> String { var s = rx(#"[^\w./-]+"#).sub(t.trim.decomposedStringWithCompatibilityMapping, "-"); for (a, b) in [(#"\.{2,}"#, "."), (#"\/{2,}"#, "/"), ("-{2,}", "-"), (#"^[-./]+|[-./]+$"#, "")] { s = rx(a).sub(s, b) }; return rx(#"\.lock$"#, "i").sub(s, "").cut(100) }
/// The task a commit's message sounds most like, out of the ones on its branch.
func soundsLike(_ l: Line, _ tasks: [Todo]) -> String? { let by = steady(tasks.map { t in (id: t.id, v: mentions("\(l.title)\n\(l.body ?? "")", taskCode(t)) ? 2 : alike(l.title, t.title)) }) { cmp($1.v, $0.v) }; guard let a = by.first, a.v >= HINT, a.v - (by.at(1)?.v ?? 0) >= CLEAR else { return nil }; return a.id }
/// On a branch where the others have commits, a task with none of its own hasn't shipped.
private func idle(_ s: Planner, _ c: Code) -> Bool { c.log?.isEmpty != false && onBranch(s, c.id).contains { $0.code!.by(c.id)!.log?.isEmpty == false } }
/// Open tasks whose pull requests have all landed.
func landed(_ s: Planner) -> [Todo] { s.tasks.filter { t in guard !t.done, let all = t.code else { return false }; let p = all.filter { $0.kind == .pr && $0.state != .closed }; return !p.isEmpty && p.allSatisfy { $0.state == .merged && !idle(s, $0) } && !all.contains { $0.kind == .branch } && s.codeOff[doneKey(t)] != true } }
/// Repos whose name starts like the project's, most recently used first.
func repoGuess(_ p: Project, _ l: [Repo]) -> [String] { let names = [p.name, p.key ?? ""].map { rx("[^a-z0-9]").sub($0.low, "") }.filter { $0.count > 2 }; return l.filter { r in let parts = rx("[-_.]+").split(r.name.low), whole = parts.joined(); return !r.old && names.contains { n in parts[0] == n || whole == n || (n.count > 4 && whole.hasPrefix(n)) } }.map(\.repo) }
let STATES: [PrState: (label: String, hue: Double)] = [.draft: ("Draft", 260), .open: ("Open", 155), .merged: ("Merged", 300), .closed: ("Closed", 20)]
/// How many commits are this task's own. A branch it shares says how many it has in all, which isn't the same thing.
func ownCommits(_ s: Planner, _ c: Code) -> Int { if c.kind == .commit { return 1 }; let n = c.log?.count ?? 0; return (n == 0 || n >= KEEP) && onBranch(s, c.id).count < 2 ? max(n, c.commits ?? 0) : n }
/// Says what's still only on this Mac.
func waitingSaid(_ c: Code) -> String { let n = (c.log ?? []).filter { $0.url?.orNil == nil }.count; return c.url.isEmpty ? "not on GitHub yet" : c.kind != .commit && n > 0 ? "\(n) not pushed yet" : "" }
func sayCommits(_ n: Int) -> String { "\(n) commit\(n == 1 ? "" : "s")" }
func codeName(_ c: Code) -> String { c.kind == .pr ? "#\(c.n ?? 0) \(c.title)" : c.title }
