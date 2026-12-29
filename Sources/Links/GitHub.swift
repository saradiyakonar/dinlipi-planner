import Foundation
@testable import Core
// Reads GitHub: repos, pull requests, commits and the contributions calendar. It only ever asks questions; nothing here can change anything.
private let LOGIN = Rx(#"^[a-z\d](?:[a-z\d-]{0,38})$"#, "i"), NAME = Rx(#"^[\w.-]{1,100}\/[\w.-]{1,100}$"#)
/// Turns whatever went wrong into one of a few plain reasons.
func reasonOf(_ t: String) -> String {
  rx("ENOTFOUND|ENETUNREACH|ECONNREFUSED|EAI_AGAIN|ETIMEDOUT|INTERNET_DISCONNECTED|error connecting|no such host|network|dial tcp|timed? ?out", "i").test(t) ? "offline" : rx("not logged|auth login|bad credentials|401|requires authentication", "i").test(t) ? "signedout" : rx("rate limit|abuse|429", "i").test(t) ? "busy" : rx(#"could not resolve to a (user|repository)|404"#, "i").test(t) ? "missing" : rx("403|forbidden|saml|resource not accessible", "i").test(t) ? "denied" : "other"
}
private func history(_ n: Int) -> String { "history(first:\(n),since:$since,author:{id:$id}){nodes{oid messageHeadline messageBody committedDate url parents{totalCount} associatedPullRequests(first:3){nodes{number}}}}" }
private let ACTIVITY = """
query($o:String!,$n:String!,$id:ID!,$since:GitTimestamp!,$q:String!){
  repository(owner:$o,name:$n){nameWithOwner defaultBranchRef{name target{...on Commit{\(history(60))}}} refs(refPrefix:"refs/heads/",first:15,orderBy:{field:TAG_COMMIT_DATE,direction:DESC}){nodes{name target{...on Commit{\(history(20))}}}}}
  search(query:$q,type:ISSUE,first:50){nodes{...on PullRequest{number title url state isDraft headRefName body createdAt updatedAt mergedAt commits(last:40){totalCount nodes{commit{oid messageHeadline messageBody committedDate url parents{totalCount}}}}}}}}
"""
private let REPO = "nameWithOwner name description url isPrivate isFork isArchived pushedAt stargazerCount primaryLanguage{name color}"
struct Acct: Equatable, Sendable { var slot: String, how: String, login: String = "", host: String = "" }
struct Heat: Codable, Equatable, Sendable { var login: String, total: Int, days: [HeatDay] }
struct HeatDay: Codable, Equatable, Sendable { var date: ISO, n: Int }
extension Dictionary where Key == String, Value == Any { func s(_ k: String) -> String { self[k] as? String ?? "" }; func o(_ k: String) -> Json { self[k] as? Json ?? [:] }; func l(_ k: String) -> [Json] { (self[k] as? [Any])?.compactMap { $0 as? Json } ?? [] }; func n(_ k: String) -> Int { (self[k] as? NSNumber)?.intValue ?? 0 }; func b(_ k: String) -> Bool { self[k] as? Bool ?? false } }
private func repoOf(_ r: Json) -> Repo { let c = r.o("primaryLanguage").s("color"); return Repo(repo: r.s("nameWithOwner"), name: r.s("name"), about: r.s("description"), url: r.s("url"), private: r.b("isPrivate"), fork: r.b("isFork"), old: r.b("isArchived"), at: r.s("pushedAt"), stars: r.n("stargazerCount"), lang: r.o("primaryLanguage").s("name"), color: rx(#"^#[\da-f]{3,8}$"#, "i").test(c) ? c : "") }
/// `gh(args, stdin)` runs GitHub's own tool, which holds the sign-in, so the key never passes through here.
struct GitHub: @unchecked Sendable { let gh: (([String], String) async throws -> String)?; let fetch: Fetch, keys: Keys; var base = "https://api.github.com"; var ssh: SshHub? = nil
  private func ask(_ a: Acct, _ q: String, _ v: Json = [:]) async throws -> Json {
    let body = data(["query": q, "variables": v]), j: Json
    if a.how == "key" { guard let key = keys.get("github:" + a.slot) else { throw Why("signedout") }; let r: Reply; do { r = try await fetch(WebAsk(url: base + "/graphql", method: "POST", headers: ["authorization": "Bearer " + key, "content-type": "application/json", "user-agent": "Dinlipi"], body: body, timeout: 30)) } catch { throw Why("offline") }
      if !r.ok { throw Why(r.status >= 500 ? "other" : reasonOf("\(r.status) " + String(decoding: r.body.prefix(300), as: UTF8.self))) }; j = (try? json(r.body)) as? Json ?? [:]
    } else { guard let gh else { throw Why("nogh") }; var out: String; do { out = try await gh(["api", "graphql", "--input", "-"], String(decoding: body, as: UTF8.self)) } catch let e as Ran { out = e.out; if !out.trim.hasPrefix("{") { throw Why(e.missing ? "nogh" : reasonOf(e.err)) } }; j = (try? json(Data(out.utf8))) as? Json ?? [:] }
    guard let d = j["data"] as? Json, d.isEmpty || d.values.contains(where: { !($0 is NSNull) }) else { throw Why(reasonOf(j.l("errors").map { $0.s("type") + " " + $0.s("message") }.joined(separator: " "))) }; return d
  }
  private func own(_ a: Acct) -> Bool { a.how != "name" }
  /// The Mac's sign-in can be switched to someone else. Better to say so than to show the wrong person's work.
  private func me(_ a: Acct) async throws -> Json { let v = try await ask(a, "{viewer{id login name}}").o("viewer"); if !a.login.isEmpty && v.s("login").low != a.login.low { throw Why("switched") }; return v }
  func connect(slot: String, how: String, key: String = "", login: String = "", host: String = "") async throws -> Account {
    if !["work", "mine"].contains(slot) { throw Why("other") }
    if how == "key" { let k = key.trim; if !rx(#"^[\w-]{20,300}$"#).test(k) { throw Why("badkey") }; let was = keys.get("github:" + slot); try keys.set("github:" + slot, k); do { return Account(login: try await me(Acct(slot: slot, how: how)).s("login"), how: how) } catch { if let was { try? keys.set("github:" + slot, was) } else { keys.drop("github:" + slot) }; throw (error as? Why)?.why == "signedout" ? Why("badkey") : error } }
    if how == "ssh" { guard let ssh else { throw Why("sshno") }; return Account(login: try await ssh.who(host.orNil ?? "github.com"), how: how, host: host.orNil ?? "github.com") }
    if how == "name" { let n = rx(#"\/.*$"#).sub(rx(#"^@|^(https?:\/\/)?(www\.)?github\.com\/"#, "i").sub(login.trim, ""), ""); if !LOGIN.test(n) { throw Why("missing") }; let u = try await ask(Acct(slot: slot, how: how), "query($l:String!){user(login:$l){login}}", ["l": n]).o("user").s("login"); if u.isEmpty { throw Why("missing") }; return Account(login: u, how: how) }
    return Account(login: try await me(Acct(slot: slot, how: "gh")).s("login"), how: "gh")
  }
  func forget(_ slot: String) { keys.drop("github:" + slot) }
  private func user(_ a: Acct, _ q: String) async throws -> Json { if own(a) { _ = try await me(a); return try await ask(a, "{viewer{\(q)}}").o("viewer") }; return try await ask(a, "query($l:String!){user(login:$l){\(q)}}", ["l": a.login]).o("user") }
  /// A year of contributions, one number a day.
  func heat(_ a: Acct) async throws -> Heat { if a.how == "ssh", let ssh { return try await ssh.heat(a) }; let c = try await user(a, "contributionsCollection{contributionCalendar{totalContributions weeks{contributionDays{date contributionCount}}}}").o("contributionsCollection").o("contributionCalendar"); return Heat(login: a.login, total: c.n("totalContributions"), days: c.l("weeks").flatMap { $0.l("contributionDays").map { HeatDay(date: $0.s("date"), n: $0.n("contributionCount")) } }) }
  /// Someone's own repos, latest first.
  func mine(_ a: Acct) async throws -> [Repo] { if a.how == "ssh", let ssh { return try await ssh.repos(a, all: false) }; return try await user(a, "repositories(first:100,ownerAffiliations:[OWNER],orderBy:{field:PUSHED_AT,direction:DESC}){nodes{\(REPO)}}").o("repositories").l("nodes").map(repoOf) }
  /// Every repo the account can work in, to choose from.
  func all(_ a: Acct) async throws -> [Repo] { if a.how == "ssh", let ssh { return try await ssh.repos(a, all: true) }; if !own(a) { return try await mine(a) }; return try await user(a, "repositories(first:100,affiliations:[OWNER,ORGANIZATION_MEMBER,COLLABORATOR],ownerAffiliations:[OWNER,ORGANIZATION_MEMBER,COLLABORATOR],orderBy:{field:PUSHED_AT,direction:DESC}){nodes{\(REPO)}}").o("repositories").l("nodes").map(repoOf) }
  /// My pull requests and commits in these repos since a day. One repo failing doesn't lose the others.
  func activity(_ a: Acct, _ repos: [String], since: ISO) async throws -> [RepoWork] { if a.how == "ssh", let ssh { return try await ssh.activity(a, repos, since: since) }
    let l = Array(repos.unique.filter(NAME.test).prefix(40)), who = own(a) ? try await me(a) : try await ask(a, "query($l:String!){user(login:$l){id login}}", ["l": a.login]).o("user"), id = who.s("id"), login = who.s("login")
    let out = await each(l, 4) { repo -> RepoWork in await one(a, repo, id, login, since) }; if !out.isEmpty && out.allSatisfy({ $0.why == "offline" }) { throw Why("offline") }; return out
  }
  private func one(_ a: Acct, _ repo: String, _ id: String, _ login: String, _ since: ISO) async -> RepoWork {
    let p = repo.parts("/"), d: Json; do { d = try await ask(a, ACTIVITY, ["o": p[0], "n": p[1], "id": id, "since": since + "T00:00:00Z", "q": "repo:\(repo) is:pr author:\(login) updated:>=\(since)"]) } catch { return RepoWork(repo: repo, why: (error as? Why)?.why ?? "other") }
    guard let r = d["repository"] as? Json else { return RepoWork(repo: repo, why: "missing") }
    var seen: [String: (c: Commit, main: Bool, prs: [Int])] = [:], order: [String] = []
    func body(_ c: Json) -> String { c.s("messageBody").cut(1000) }
    func add(_ b: String, _ t: Json, _ main: Bool) { for c in t.o("history").l("nodes") where c.o("parents").n("totalCount") < 2 { let oid = c.s("oid"); if let was = seen[oid] { if was.main && !main { seen[oid]!.c.branch = b }; continue }; order.append(oid); seen[oid] = (Commit(sha: oid, title: c.s("messageHeadline"), body: body(c), at: c.s("committedDate"), url: c.s("url"), branch: b), main, c.o("associatedPullRequests").l("nodes").map { $0.n("number") }) } }
    let main = r.o("defaultBranchRef").s("name"); add(main, r.o("defaultBranchRef").o("target"), true); for b in r.o("refs").l("nodes") where b.s("name") != main { add(b.s("name"), b.o("target"), false) }
    var held = Set<String>(); let prs = d.o("search").l("nodes").filter { $0.n("number") > 0 }.map { p -> Pr in let cs = p.o("commits").l("nodes").map { $0.o("commit") }, m = p["mergedAt"] as? String; held.formUnion(cs.map { $0.s("oid") })
      return Pr(n: p.n("number"), title: p.s("title"), url: p.s("url"), state: m != nil ? .merged : p.s("state") == "CLOSED" ? .closed : p.b("isDraft") ? .draft : .open, branch: p.s("headRefName"), body: p.s("body").cut(4000), at: m ?? p.s("updatedAt"), made: p.s("createdAt"), commits: p.o("commits").n("totalCount"), lines: cs.map { $0.s("messageHeadline") }, log: cs.filter { ($0["parents"] as? Json)?.n("totalCount") ?? 1 < 2 }.map { Line(sha: $0.s("oid"), title: $0.s("messageHeadline"), body: body($0), at: $0["committedDate"] as? String ?? p.s("updatedAt"), url: $0.s("url")) }) }
    let nums = Set(prs.map(\.n)); return RepoWork(repo: repo, main: main, prs: prs, commits: steady(order.map { seen[$0]! }.filter { x in !held.contains(x.c.sha) && !x.prs.contains(where: nums.contains) }.map(\.c)) { cmp($1.at, $0.at) })
  }
}
