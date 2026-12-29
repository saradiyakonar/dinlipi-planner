import CryptoKit
import Foundation
@testable import Core
// Reads the repos on this Mac: your own commits on every branch, pushed or not. It only ever asks git questions, and nothing leaves the Mac.
private let SAFE = ["--no-optional-locks", "-c", "core.fsmonitor=false", "-c", "log.showSignature=false", "-c", "core.hooksPath=/dev/null"], SHA = Rx(#"^[\da-f]{7,64}$"#)
/// Never looked into: too big, or the Mac would stop and ask first.
private let SKIP: Set<String> = ["node_modules", "Library", "Applications", "Desktop", "Documents", "Downloads", "Pictures", "Music", "Movies", "Public", "venv", "vendor", "target", "dist", "build"]
/// `owner/name` out of a GitHub address, whichever way it's written.
func hubName(_ url: String) -> String { rx(#"github\.com[^/:]*[/:](?:\d+\/)?([\w.-]+)\/([\w.-]+?)(?:\.git)?\/?$"#, "i").match(url.trim).map { "\($0[1]!)/\($0[2]!)" } ?? "" }
func gitDate(_ s: String) -> String { parseStamp(s).map { isoStamp($0).replacingOccurrences(of: ".000Z", with: "Z") } ?? s }
private struct Spot: Sendable { let dir: String, store: String, on: [(String, String)], name: String }
private struct Found: Sendable { let main: String, commits: [Commit], heads: [String], up: [String], state: [String: String] }
typealias Git = @Sendable ([String]) async throws -> String
/// `git(args)` runs git and gives what it said. `home` is where to look, `known` is folders worth a look wherever they are, and `changed` is told when a commit is made.
actor LocalGit { let git: Git, home: String?, known: @Sendable () -> [String], changed: @Sendable () -> Void
  init(git: @escaping Git, home: String?, known: @escaping @Sendable () -> [String] = { [] }, changed: @escaping @Sendable () -> Void = {}) { self.git = git; self.home = home; self.known = known; self.changed = changed }
  private nonisolated func at(_ dir: String, _ a: String...) async throws -> String { try await git(SAFE + ["-C", dir] + a).trim }
  private nonisolated func soft(_ dir: String, _ a: String...) async -> String { (try? await git(SAFE + ["-C", dir] + a).trim) ?? "" }
  private nonisolated func walk(_ root: String, _ deep: Int = 5) -> [String] {
    let fm = FileManager.default; var out: [String] = [], next = [root], seen = 0
    for _ in 0...deep { if next.isEmpty { break }; var more: [String] = []; for dir in next { seen += 1; if seen > 20000 { return out }; guard let l = try? fm.contentsOfDirectory(at: URL(fileURLWithPath: dir), includingPropertiesForKeys: [.isDirectoryKey, .isSymbolicLinkKey]) else { continue }; if l.contains(where: { $0.lastPathComponent == ".git" }) { out.append(dir); continue }
      for e in l { let n = e.lastPathComponent, v = try? e.resourceValues(forKeys: [.isDirectoryKey, .isSymbolicLinkKey]); if v?.isDirectory == true && v?.isSymbolicLink != true && !n.hasPrefix(".") && !(SKIP.contains(n) && dir == home) && n != "node_modules" && n != "venv" { more.append((dir as NSString).appendingPathComponent(n)) } } }; next = more }
    return out
  }
  /// One entry for each repo. Its worktrees share a history, so they count once.
  private func look(_ folders: [String]) async -> [Spot] {
    let fm = FileManager.default, k = known().filter { f in let r = home.map { f.hasPrefix($0 + "/") ? f.from($0.count + 1) : f } ?? f; return !SKIP.contains(r.parts("/")[0]) && fm.fileExists(atPath: f + "/.git") }, spots = ((home.map { walk($0) } ?? []) + folders.flatMap { walk($0, 4) } + k).unique
    let all = await each(spots) { dir -> Spot? in async let s = self.soft(dir, "rev-parse", "--path-format=absolute", "--git-common-dir"); let urls = await self.soft(dir, "remote", "-v"), store = await s; if store.isEmpty { return nil }; var on: [(String, String)] = []; for l in urls.parts("\n") { let x = rx(#"\s+"#).split(l); if x.count > 1 && !x[1].isEmpty { let u = hubName(x[1]); if let i = on.firstIndex(where: { $0.0 == x[0] }) { on[i].1 = u } else { on.append((x[0], u)) } } }
      let end = (store as NSString).lastPathComponent; return Spot(dir: dir, store: store, on: steady(on.filter { !$0.1.isEmpty }) { ($1.0 == "origin" ? 1 : 0) - ($0.0 == "origin" ? 1 : 0) }, name: ((end == ".git" ? (store as NSString).deletingLastPathComponent : dir) as NSString).lastPathComponent) }
    var seen = Set<String>(); return all.compactMap { $0 }.filter { seen.insert($0.store).inserted }
  }
  private var list: [Spot]?, when = Date.distantPast, key = "", kept: [String: (mark: String, v: Found)] = [:]
  private nonisolated func isIt(_ r: Spot, _ w: String) -> Bool { r.on.isEmpty ? r.name.low == w.low : r.on.contains { $0.1.low == w.low } }
  private func find(_ folders: [String], _ want: [String]) async -> [Spot] { let k = folders.joined(separator: "\n"), old = Date().timeIntervalSince(when); if let l = list, k == key, old <= 600, !(old > 20 && want.contains { w in !l.contains { isIt($0, w) } }), l.allSatisfy({ FileManager.default.fileExists(atPath: $0.store) }) { return l }; let l = await look(folders); list = l; when = Date(); key = k; return l }
  private struct Raw: Sendable { let sha: String, at: String, who: [String], made: String, title: String, body: String }
  private func one(_ r: Spot, _ repo: String, _ since: ISO, _ held: [Core.Ask]) async throws -> Found {
    let refs = try await at(r.dir, "for-each-ref", "--sort=-committerdate", "--format=%(refname)%09%(objectname)%09%(committerdate:short)%09%(symref)", "refs/heads", "refs/remotes"), mark = [refs, repo, since, held.map { $0.sha + ($0.branch ?? "") }.joined(separator: ",")].joined(separator: "\u{1}"); if let had = kept[r.store + repo], had.mark == mark { return had.v }
    let rows = refs.parts("\n").filter { !$0.isEmpty }.map { $0.parts("\t") }; func tail(_ s: String) -> String { s.parts("/").dropFirst(3).joined(separator: "/") }; let far = Set(rows.filter { $0[0].hasPrefix("refs/remotes/") }.map { tail($0[0]) }), names = Set(rows.map { $0[0] }), heads = rows.filter { $0[0].hasPrefix("refs/heads/") }.map { (ref: $0[0], name: $0[0].from(11), day: $0[2]) }
    let from = r.on.first { $0.1.low == repo.low }?.0 ?? "", main = (rows.first { $0[0] == "refs/remotes/\(from.orNil ?? "origin")/HEAD" }?.at(3)).flatMap { tail($0).orNil } ?? ["main", "master"].first { far.contains($0) || names.contains("refs/heads/" + $0) } ?? ""
    let base = (rows.map { $0[0] }.filter { !main.isEmpty && $0.hasPrefix("refs/remotes/") && tail($0) == main } + ["refs/heads/" + main]).unique.filter(names.contains), me = await soft(r.dir, "config", "user.email").low, web = from.isEmpty ? "" : "https://github.com/\(repo)"
    @Sendable func read(_ a: [String]) async throws -> [Raw] { try await git(SAFE + ["-C", r.dir, "log", "--no-merges", "-60", "--since=" + since, "--format=%H%x1f%cI%x1f%ae%x1f%ce%x1f%at%x1f%s%x1f%b%x1e"] + a + ["--"]).trim.parts("\u{1e}").map(\.trim).filter { !$0.isEmpty }.map { let x = $0.parts("\u{1f}"); return Raw(sha: x[0], at: gitDate(x[1]), who: [x[2].low, x[3].low], made: x[4], title: x[5].cut(300), body: (x.at(6) ?? "").trim.cut(1000)) }.filter { me.isEmpty || $0.who.contains(me) } }
    async let u = soft(r.dir, "rev-list", "-2000", "--since=" + since, "--branches", "--not", "--remotes"); let tw = await soft(r.dir, "log", "-5000", "--since=" + since, "--remotes", "--no-merges", "--format=%at%x1f%s"), mine = Set(await u.parts("\n")), pushed = Set(tw.parts("\n"))
    // The same commit can be on GitHub under another number, after a rebase or a cherry-pick. That one's not waiting to be pushed.
    func copy(_ c: Raw) -> Bool { mine.contains(c.sha) && pushed.contains("\(c.made)\u{1f}\(c.title)") }
    // A branch everyone shares only gives what hasn't been pushed. Any other gives what it adds to the main one.
    let recent = heads.filter { $0.day >= since }.prefix(60).map { (name: $0.name, args: [$0.ref, "--not"] + ($0.name == main || isShared($0.name, main) ? ["--remotes"] : base)) }, got = await each(recent) { h in (name: h.name, l: (try? await read(h.args)) ?? []) }.filter { !$0.l.isEmpty }
    // Branches often start from one another. A commit belongs to the smallest branch it's on.
    var seen = Set<String>(), commits: [Commit] = []; for (n, l) in steady(got, { $0.l.count - $1.l.count }) { for x in l where !seen.contains(x.sha) && !copy(x) { seen.insert(x.sha); commits.append(Commit(sha: x.sha, title: x.title, body: x.body, at: x.at, url: !web.isEmpty && !mine.contains(x.sha) ? "\(web)/commit/\(x.sha)" : "", branch: n)) } }
    // Amending or rebasing gives a commit a new number, but it keeps the moment it was first written.
    var made: [String: Raw] = [:], order: [String] = []; for (_, l) in got { for c in l { if made[c.sha] == nil { order.append(c.sha) }; made[c.sha] = c } }; let on = heads.map(\.name).unique, all = order.map { made[$0]! }, dir = r.dir
    let states = await each(held.filter { SHA.test($0.sha) && made[$0.sha] == nil }) { h -> (String, String)? in
      let it = await self.soft(dir, "show", "-s", "--format=%at%x1f%ae%x1f%s", h.sha + "^{commit}"); if it.isEmpty { return nil }; if let b = h.branch?.orNil, !on.contains(b) { return (h.sha, h.sha) }; let on2 = await self.soft(dir, "for-each-ref", "--count=1", "--contains", h.sha, "refs/heads", "refs/remotes"); if !on2.isEmpty { return (h.sha, h.sha) }
      let x = it.parts("\u{1f}"), like = all.filter { $0.made == x[0] && $0.who[0] == x[1].low }; return (h.sha, (like.first { $0.title == x[2] } ?? (like.count == 1 ? like[0] : nil))?.sha ?? "") }
    var state = Dictionary(states.compactMap { $0 }, uniquingKeysWith: { $1 }); for x in held where made[x.sha] != nil { state[x.sha] = x.sha }
    let v = Found(main: main, commits: commits, heads: on.filter { !far.contains($0) }, up: on.filter { far.contains($0) && !web.isEmpty }, state: state); kept[r.store + repo] = (mark, v); return v
  }
  /// Every repo found here, by its name on GitHub.
  func names() async -> [String] { var l = list; if l == nil { l = await find([], []) }; return l!.flatMap { $0.on.map(\.1) }.unique }
  private var watcher: Watcher?
  private func watch(_ stores: [String]) { let l = stores.map { $0 + "/logs" }.filter { FileManager.default.fileExists(atPath: $0) }.sorted(); if l != watcher?.folders ?? [] { watcher = l.isEmpty ? nil : Watcher(l, changed) } }
  /// Your commits in these repos since a day. `held` is commits your tasks hold that weren't on GitHub, to see what became of them.
  func read(repos: [String], since: ISO, folders: [String] = [], held: [String: [Core.Ask]] = [:]) async throws -> (work: [LocalWork], here: [String]) {
    let want = Array(repos.unique.prefix(40)); if !isISO(since) { throw Why("other") }; do { _ = try await git(["--version"]) } catch { throw Why("nogit") }
    let all = await find(Array(folders.filter { $0.hasPrefix("/") }.prefix(20)), want); var used: [String] = [], work: [LocalWork] = []
    for repo in want { let l = all.filter { isIt($0, repo) }; if l.isEmpty { continue }; used += l.map(\.store); let ask = Array((held[repo] ?? []).prefix(200)); var got: [Found] = []; for r in l { if let g = try? await one(r, repo, since, ask) { got.append(g) } }; if got.isEmpty { continue }
      var by: [String: Commit] = [:], order: [String] = [], was: [String: String] = [:]; for c in got.flatMap(\.commits) { if by[c.sha] == nil { order.append(c.sha); by[c.sha] = c } else if !c.url.isEmpty && by[c.sha]!.url.isEmpty { by[c.sha] = c } }
      for x in ask { let s = got.compactMap { $0.state[x.sha] }; if !s.isEmpty && !s.contains(x.sha) { was[x.sha] = s.first { !$0.isEmpty } ?? "" } }; let up = Set(got.flatMap(\.up)); work.append(LocalWork(repo: repo, main: got[0].main, commits: steady(order.map { by[$0]! }) { cmp($1.at, $0.at) }, only: got.flatMap(\.heads).unique.filter { !up.contains($0) }, was: was)) }
    watch(used.unique); return (work, all.map { $0.on.first?.1 ?? $0.name }.unique.sorted { $0.localizedCompare($1) == .orderedAscending })
  }
}
/// Says when anything inside some folders changes, until it's let go.
final class Watcher: @unchecked Sendable { let folders: [String]; private final class Said { let f: @Sendable () -> Void; init(_ f: @escaping @Sendable () -> Void) { self.f = f } }; private var stream: FSEventStreamRef?
  init(_ l: [String], _ f: @escaping @Sendable () -> Void) {
    folders = l; var c = FSEventStreamContext(version: 0, info: Unmanaged.passRetained(Said(f)).toOpaque(), retain: nil, release: { Unmanaged<Said>.fromOpaque($0!).release() }, copyDescription: nil)
    stream = FSEventStreamCreate(nil, { _, i, _, _, _, _ in Unmanaged<Said>.fromOpaque(i!).takeUnretainedValue().f() }, &c, l as CFArray, FSEventStreamEventId(kFSEventStreamEventIdSinceNow), 0.4, 0); if let s = stream { FSEventStreamSetDispatchQueue(s, .main); FSEventStreamStart(s) } }
  deinit { if let s = stream { FSEventStreamStop(s); FSEventStreamInvalidate(s); FSEventStreamRelease(s) } }
}
