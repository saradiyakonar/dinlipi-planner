import SwiftUI
@testable import Core
@testable import Links
enum Acc: String, Codable { case work, mine }
enum Part_: String { case pulsar, github, calendar }
/// What came back from the connected places. Remembered between openings so it's there at once, and kept out of the planner itself.
@Observable final class Desk { var box: Inbox?; var heat: [Acc: Heat] = [:]; var repos: [Acc: [Repo]] = [:]; var own: [Repo]?
  /// What GitHub said.
  var hub: [RepoWork] = []
  /// What git on this Mac said.
  var local: [LocalWork] = []
  /// Both together, which is what everything shows.
  var feed: [RepoWork] = []
  /// Every repo found on this Mac, or nothing before it has looked.
  var here: [String]?
  var nogit = false; var cals: [Cal] = []; var allowed: String?
  /// Goes up whenever the calendar's events change.
  var v = 0
  /// Waiting for Google to send what's new.
  var asking = false
  var claude: ClaudeState?; var busy: Set<Part_> = []; var at: [Part_: Double] = [:]; var why: [Part_: String] = [:] }
let desk = Desk()
private struct KeptDesk: Codable { var heatW: Heat?, heatM: Heat?, reposW: [Repo]?, reposM: [Repo]?, own: [Repo]?, hub: [RepoWork]?, pulsar: Double?, github: Double? }
private func keepDesk() { Saver.keep("links", KeptDesk(heatW: desk.heat[.work], heatM: desk.heat[.mine], reposW: desk.repos[.work], reposM: desk.repos[.mine], own: desk.own, hub: desk.hub, pulsar: desk.at[.pulsar], github: desk.at[.github])) }
/// Called once the database is open.
func openDesk() { guard let k = Saver.kept("links", KeptDesk.self) else { desk.box = Saver.kept("inbox"); return }; desk.heat[.work] = k.heatW; desk.heat[.mine] = k.heatM; desk.repos[.work] = k.reposW; desk.repos[.mine] = k.reposM; desk.own = k.own; desk.hub = k.hub ?? []; desk.feed = desk.hub; desk.at[.pulsar] = k.pulsar; desk.at[.github] = k.github; desk.box = Saver.kept("inbox") }
func whyOf(_ e: Error) -> String { (e as? Why)?.why ?? "other" }
/// What went wrong, and what to do about it.
func sayWhy(_ part: Part_, _ w: String) -> String {
  let name = part == .github ? "GitHub" : part == .pulsar ? "Pulsar" : "your calendars"
  switch w {
  case "offline": return "Couldn’t reach \(name). Check your internet and try again."
  case "nogh": return "GitHub’s command line tool isn’t on this Mac. Use a key instead."
  case "signedout": return part == .github ? "GitHub has signed this Mac out. Connect it again in Settings." : "Pulsar didn’t accept the key. Connect it again in Settings."
  case "switched": return "This Mac now signs in to GitHub as someone else. Connect it again in Settings."
  case "sshno": return "GitHub didn’t know any SSH key on this Mac. Add yours on GitHub under SSH keys, then try again."
  case "sshhost": return "This Mac hasn’t met GitHub over SSH yet. Run ssh -T git@github.com once in Terminal, then try again."
  case "badkey": return "\(name) didn’t accept that key. Check it was copied whole."
  case "nokey": return "There’s no Pulsar key on this Mac. Paste one instead."
  case "nolock": return "The Mac’s keychain is locked, so the key can’t be kept safely."
  case "missing": return "There’s no GitHub account with that name."
  case "denied": return "GitHub won’t let this account see that."
  case "busy": return "\(name) asked to slow down. Try again in a few minutes."
  case "noaccess": return "Dinlipi isn’t allowed to see your calendars yet."
  case "refused": return "That calendar didn’t accept the change."
  case "gone": return "That event isn’t there any more. It may have been moved or deleted."
  case "noclaude": return "Claude Code isn’t on this Mac yet. Install it, or paste the command where you use it."
  case "claudefail": return "Claude Code didn’t take it. Copy the command and run it in Terminal instead."
  case "invite": return "Other people are invited, so change this one in Google Calendar."
  default: return "Something went wrong with \(name). Try again in a moment."
  }
}
/// Starts something that waits, back on the main thread each time it has an answer.
@discardableResult func later(_ f: @escaping @MainActor () async -> Void) -> Task<Void, Never> { Task { @MainActor in await f() } }
func rest(_ ms: Int) async { try? await Task.sleep(for: .milliseconds(ms)) }
private func acct(_ slot: Acc) -> Acct? { (slot == .work ? S.settings.links.work : S.settings.links.mine).map { Acct(slot: slot.rawValue, how: $0.how, login: $0.login, host: $0.host ?? "") } }
@MainActor @discardableResult private func runPart(_ part: Part_, _ f: @MainActor () async throws -> Void) async -> Bool {
  if desk.busy.contains(part) { return false }; desk.busy.insert(part); var bad: String?; do { try await f() } catch { bad = whyOf(error) }
  desk.busy.remove(part); desk.why[part] = bad; if bad == nil { desk.at[part] = Double(ms(now())) }; keepDesk(); return bad == nil }
// ── Pulsar ──
@MainActor @discardableResult func syncPulsar() async -> Bool { await runPart(.pulsar) {
  guard let p = S.settings.links.pulsar else { return }; let raw = try await Mac.pulsar.pull(how: p.how, id: p.id, since: addDays(today(), -60)), box = toInbox(raw, me: p.id, at: today()); if S.settings.links.pulsar?.id != p.id { return }
  desk.box = box; let nums = Dictionary(box.items.compactMap { i in i.pr.map { (i.ref, $0) } }, uniquingKeysWith: { $1 }); if S.tasks.contains(where: { t in t.ref.flatMap { nums[$0] }.map { $0 != t.pr } ?? false }) { update { d in for i in d.tasks.indices { if let r = d.tasks[i].ref, let n = nums[r] { d.tasks[i].pr = n } } } }; Saver.keep("inbox", box) } }
// ── GitHub ──
/// Which sign-in to use for which repos: a personal project goes through the personal account when there is one.
private func splitRepos() -> [Acc: [String]] { let s = S, w = s.settings.links.work != nil, m = s.settings.links.mine != nil; var out: [Acc: [String]] = [.work: [], .mine: []]
  for p in s.projects { for r in p.repos ?? [] { let slot: Acc? = p.personal == true ? (m ? .mine : w ? .work : nil) : (w ? .work : m ? .mine : nil); if let slot, !out[.work]!.contains(r), !out[.mine]!.contains(r) { out[slot]!.append(r) } } }; return out }
func plural(_ n: Int, _ one: String) -> String { "\(n) \(one)\(n == 1 ? "" : "s")" }
/// Puts what GitHub said under the right tasks, and says so if anything new landed.
@discardableResult func fileAll() -> Int {
  let s = S; if s.profile.sample { return 0 }; let l = worth(s, matchCode(s, desk.feed, today()).filed); if l.isEmpty { return 0 }
  let fresh = l.filter(\.fresh), moved = l.filter { $0.to != nil }, was = Dictionary(moved.map { f in (f.task, s.tasks.by(f.task)?.status) }, uniquingKeysWith: { $1 }); update { $0.putFiled(l) }; if fresh.isEmpty && moved.isEmpty { return 0 }
  let rev = Set(moved.filter { $0.to == .review }.map(\.task)).count, dn = Set(moved.filter { $0.to == .doing }.map(\.task)).count
  toast(fresh.isEmpty ? "Your board moved on" : "\(plural(fresh.count, "thing")) from \(fresh.contains { !$0.code.url.isEmpty } ? "GitHub" : "this Mac") filed under your tasks", sub: [rev > 0 ? "\(plural(rev, "task")) moved to In review" : "", dn > 0 ? "\(plural(dn, "task")) moved to Doing" : ""].filter { !$0.isEmpty }.joined(separator: ", ").orNil, icon: "pr", undo: { update { d in for f in fresh { d.takeOff(f.code.id, f.task) }; for (id, st) in was { d.tasks.edit(id) { if !$0.done { $0.status = st } } } } }); return fresh.count
}
func looseNow() -> [Loose] { matchCode(S, desk.feed, today()).loose }
private enum Got { case heat(Acc, String, Result<Heat, Error>), all(Acc, String, Result<[Repo], Error>), work(Result<[RepoWork], Error>), own(String, Result<[Repo], Error>) }
private func tried<V>(_ f: () async throws -> V) async -> Result<V, Error> { do { return .success(try await f()) } catch { return .failure(error) } }
@MainActor @discardableResult func syncGithub() async -> Bool { await runPart(.github) {
  let l = [Acc.work, .mine].compactMap { k in acct(k).map { (k, $0) } }; if l.isEmpty { return }; let want = splitRepos(), since = addDays(today(), -60), hub = Mac.github; var bad: [String] = [], feeds: [RepoWork] = []; func same(_ k: Acc, _ login: String) -> Bool { acct(k)?.login == login }
  await withTaskGroup(of: Got.self) { g in
    for (k, a) in l { let repos = want[k]!; g.addTask { .heat(k, a.login, await tried { try await hub.heat(a) }) }; g.addTask { .all(k, a.login, await tried { try await hub.all(a) }) }; if !repos.isEmpty { g.addTask { .work(await tried { try await hub.activity(a, repos, since: since) }) } }; if k == .mine { g.addTask { .own(a.login, await tried { try await hub.mine(a) }) } } }
    for await x in g { do { switch x { case .heat(let k, let n, let r): let v = try r.get(); if same(k, n) { desk.heat[k] = v }; case .all(let k, let n, let r): let v = try r.get(); if same(k, n) { desk.repos[k] = v }; case .work(let r): feeds += try r.get(); case .own(let n, let r): let v = try r.get(); if same(.mine, n) { desk.own = v } } } catch { bad.append(whyOf(error)) } } }
  // A repo that couldn't be read this time keeps what it last said.
  let old = desk.hub; desk.hub = (want[.work]! + want[.mine]!).unique.compactMap { r in let n = feeds.first { $0.repo == r }, o = old.first { $0.repo == r }; if let n, n.why == nil { return n }; if var o { o.why = n?.why; return o }; return n }
  desk.feed = joinWork(desk.hub, desk.local); fileAll(); if let b = bad.first { throw Why(b) } } }
// ── Git on this Mac ──
private var digging: Task<Void, Never>?, digAgain = false
/// Reads your own commits out of the repos on this Mac, so they show up before they're pushed.
@discardableResult func syncLocal() -> Task<Void, Never> {
  if let d = digging { digAgain = true; return d }
  let t = later {
    do { let s = S; if !s.profile.sample { let repos = s.projects.flatMap { $0.repos ?? [] }.unique, r = try await Mac.git.read(repos: repos, since: addDays(today(), -60), folders: s.settings.links.folders ?? [], held: unpushed(s)); if desk.here != r.here { desk.here = r.here }; desk.nogit = false; if r.work != desk.local { desk.local = r.work; desk.feed = joinWork(desk.hub, r.work) }; if r.work.contains(where: { !$0.was.isEmpty }) { update { $0.follow(r.work) } }; fileAll() } } catch { desk.nogit = whyOf(error) == "nogit" }
    digging = nil; if digAgain { digAgain = false; syncLocal() } }
  digging = t; return t
}
/// Lets you point at a folder Dinlipi wouldn't look in by itself.
@MainActor func addFolder() async { guard let f = Mac.pickFolder() else { return }; let was = desk.here?.count ?? 0; update { $0.settings.links.folders = (($0.settings.links.folders ?? []) + [f]).unique }; await syncLocal().value; while let d = digging { await d.value }; let n = (desk.here?.count ?? 0) - was; toast(n > 0 ? "Found \(plural(n, "more repo")) there" : "No new repos in that folder", icon: n > 0 ? "repo" : nil) }
// ── The Mac's calendars ──
private var calFrom = "", calTo = ""
private func publish(_ raw: [RawEv]) { outside = toEvents(raw, desk.cals, S.settings.links.calendar?.cals ?? [:]); store.s.rev += 1; desk.v += 1 }
@MainActor @discardableResult func syncCalendar() async -> Bool { await runPart(.calendar) {
  guard let c = S.settings.links.calendar else { outside = [:]; store.s.rev += 1; desk.v += 1; return }
  let ok = await Mac.calendar.status(); desk.allowed = ok; if ok != "yes" { publish([]); throw Why("noaccess") }
  let d = today(); if calFrom.isEmpty || addDays(d, -62) < calFrom { calFrom = addDays(d, -62) }; if calTo.isEmpty || addDays(d, 370) > calTo { calTo = addDays(d, 370) }; desk.cals = try await Mac.calendar.calendars(); publish(try await Mac.calendar.events(from: calFrom, to: calTo, cals: Array(c.cals.keys))) } }
@MainActor private func calFree() async { for _ in 0..<100 where desk.busy.contains(.calendar) { await rest(50) } }
/// What the Refresh button does. The Mac needs a few seconds to hear back from Google, so this waits for that and then reads everything again.
@MainActor func refreshCalendar(_ said: Bool = false) async {
  if S.settings.links.calendar == nil || desk.asking { return }; desk.asking = true; var bad: String?
  do { try await Mac.calendar.refresh() } catch { bad = whyOf(error) }; await calFree(); await syncCalendar(); desk.asking = false
  bad = desk.why[.calendar] ?? bad; if let bad, desk.why[.calendar] == nil { desk.why[.calendar] = bad }; if said { if let bad { toast(sayWhy(.calendar, bad)) } else { toast("Your calendars are up to date", icon: "calendar") } } }
/// Looking further back or ahead than what's loaded fetches more.
func lookAt(_ d: ISO) { if S.settings.links.calendar == nil || calFrom.isEmpty { return }; let a = addDays(d, -45), b = addDays(d, 45); if a >= calFrom && b <= calTo { return }; if a < calFrom { calFrom = addDays(a, -90) }; if b > calTo { calTo = addDays(b, 90) }; later { await syncCalendar() } }
/// Changes something in a real calendar, then reads it back.
@MainActor @discardableResult func calendarDo(_ said: String, _ f: () async throws -> Void) async -> Bool { do { try await f() } catch { toast(sayWhy(.calendar, whyOf(error))); later { await syncCalendar() }; return false }; await calFree(); await syncCalendar(); toast(said, icon: "calendar"); return true }
// ── Claude ──
func lookClaude() { let c = Mac.claude; later { let v = await Task.detached { c.has() }.value; if desk.claude != v { desk.claude = v } } }
@MainActor func setClaude(_ on: Bool) async -> String? { let c = Mac.claude; do { desk.claude = try await on ? c.add() : c.remove() } catch { return whyOf(error) }; return desk.claude?.on == on ? nil : "claudefail" }
/// Makes the changes Claude left. The notes go in the same save as the changes, so nothing is lost if the app closes halfway.
func takeClaude() { guard store.ready else { return }; let l = Saver.notes(); if l.isEmpty { return }; let c = l.compactMap(\.change), ids = l.map(\.id)
  if c.isEmpty { Saver.soon(taking: ids); return }; let day = today(); var after = S; for x in c { after.apply(x, day) }; let said = sayChanges(after, c)!
  Saver.soon(taking: ids); undoable(said.text, sub: said.sub, icon: "claude") { d in for x in c { d.apply(x, day) } }; Saver.soon(after: 0) }
// ── All of it ──
func connected() -> (pulsar: Bool, github: Bool, calendar: Bool) { let l = S.settings.links; return (l.pulsar != nil, l.work != nil || l.mine != nil, l.calendar != nil) }
@MainActor func syncAll(_ said: Bool = false) async {
  if S.profile.sample { if said { toast("This is sample data", sub: "Clear it first, then sync your own.") }; return }
  let c = connected(), before = S.tasks, box = desk.box?.items.count
  async let a: Bool = c.pulsar ? syncPulsar() : true; async let b: Bool = c.github ? syncGithub() : true; async let l: Void = syncLocal().value; async let k: Void = { if c.calendar { if said { await refreshCalendar() } else { await syncCalendar() } } }(); _ = await (a, b, l, k); if !said { return }
  let bad = [(Part_.pulsar, c.pulsar), (.github, c.github), (.calendar, c.calendar)].first { $0.1 && desk.why[$0.0] != nil }; if let bad { toast(sayWhy(bad.0, desk.why[bad.0]!)) } else if before == S.tasks && box == desk.box?.items.count { toast("Everything’s up to date", icon: "check") } }
/// Quietly, when it's been a while.
func syncIfOld() { let c = connected(); func old(_ p: Part_) -> Bool { Double(ms(now())) - (desk.at[p] ?? 0) > 18e5 }; if S.profile.sample { return }; if c.pulsar && old(.pulsar) { later { await syncPulsar() } }; if c.github && old(.github) { later { await syncGithub() } } }
private var begun = false, looked = 0.0
/// Called once the planner is open, and again when sample data makes way for the real thing.
func startLinks() { if begun { return }; lookClaude(); takeClaude(); if S.profile.sample { return }; begun = true; syncLocal(); later { if S.settings.links.calendar != nil, await Mac.calendar.status() == "ask" { _ = await Mac.calendar.allow() }; await syncCalendar() }; Timer.scheduledTimer(withTimeInterval: 600, repeats: true) { _ in if S.settings.links.calendar != nil { later { await syncCalendar() } } } }
/// The window came forward: see what's new on this Mac.
func cameBack() { guard store.ready else { return }; takeClaude(); lookClaude(); syncLocal(); let t = Date().timeIntervalSince1970; if begun && S.settings.links.calendar != nil && t - looked > 60 { looked = t; later { await syncCalendar() } } }
func setAccount(_ slot: Acc, _ a: Account?) { update { if slot == .work { $0.settings.links.work = a } else { $0.settings.links.mine = a } }; desk.heat[slot] = nil; desk.repos[slot] = nil; if slot == .mine { desk.own = nil }; desk.why[.github] = nil; keepDesk(); if a == nil { Mac.github.forget(slot.rawValue) } }
/// For starting over: forgets every connection and key.
func forgetAll() { setAccount(.work, nil); setAccount(.mine, nil); Mac.pulsar.forget(); outside = [:]; desk.box = nil; desk.hub = []; desk.local = []; desk.feed = []; desk.at = [:]; desk.why = [:]; desk.cals = []; desk.v += 1; Saver.keep("inbox", nil as Inbox?); keepDesk() }
/// Repos changed while a sync may be running, so wait for that one and go again.
func syncAgain() { later { syncLocal(); for _ in 0..<600 where desk.busy.contains(.github) { await rest(100) }; if connected().github { await syncGithub() } } }
