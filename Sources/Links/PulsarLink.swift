import Foundation
@testable import Core
// Reads Pulsar over its MCP address: my open tasks and recent meeting notes. The four tools below are the only ones it can call, and they only read.
private let READ: Set<String> = ["list_projects", "list_people", "list_tasks", "list_meetings"]
/// The answers can arrive as plain JSON or as an event stream that stays open, so it stops at the reply it was waiting for.
func eventReply(_ d: Data, _ id: Int) -> Json? { for p in rx(#"\r?\n\r?\n"#).split(String(decoding: d, as: UTF8.self) + "\n\n") { let t = rx(#"\r?\n"#).split(p).filter { $0.hasPrefix("data:") }.map { let x = $0.from(5); return x.hasPrefix(" ") ? x.from(1) : x }.joined(separator: "\n"); if !t.isEmpty, let j = (try? json(Data(t.utf8))) as? Json, (j["id"] as? NSNumber)?.intValue == id { return j } }; return nil }
func unwrapTool(_ x: Json?) throws -> Any? {
  if x?["isError"] as? Bool == true { throw Why(rx("unauthor|token|sign", "i").test(String(decoding: data(x?["content"] ?? ""), as: UTF8.self)) ? "signedout" : "other") }
  if let s = x?["structuredContent"], !(s is NSNull) { if s is [Any] { return s }; let r = (s as? Json)?["result"]; return r == nil || r is NSNull ? s : r }
  let l = (x?.l("content") ?? []).filter { $0.s("type") == "text" }.compactMap { try? json(Data($0.s("text").utf8)) }; return l.count == 1 ? (l[0] as? Json)?["result"] ?? l[0] : l
}
/// `claude()` gives the address and key Claude Code has on this Mac, read only when it's needed and never copied.
struct PulsarDesk: @unchecked Sendable { let fetch: Fetch, keys: Keys; var claude: () -> (url: String, auth: String)? = { nil }; var home = "https://pulsar.nextneural.ai/mcp"
  private func origin(_ u: String) -> String { let c = URLComponents(string: u); return "\(c?.scheme ?? "")://\(c?.host ?? ""):\(c?.port ?? 0)" }
  private func auth(_ how: String) throws -> (url: String, head: String) { if how == "claude" { guard let c = claude(), origin(c.url) == origin(home) else { throw Why("nokey") }; return (c.url, c.auth) }; guard let k = keys.get("pulsar") else { throw Why("nokey") }; return (home, "Bearer " + k) }
  private actor Call { let url: String, head: String, fetch: Fetch; var sid: String?, ver: String?, n = 0; init(_ u: String, _ h: String, _ f: @escaping Fetch) { url = u; head = h; fetch = f }
    private func post(_ method: String, _ params: Json?, note: Bool = false) async throws -> Json? {
      if !note { n += 1 }; let id = n; var b: Json = ["jsonrpc": "2.0", "method": method]; if !note { b["id"] = id }; if let params { b["params"] = params }; var h = ["authorization": head, "accept": "application/json, text/event-stream", "content-type": "application/json"]; if let sid { h["mcp-session-id"] = sid }; if let ver { h["mcp-protocol-version"] = ver }
      let r: Reply; do { r = try await fetch(WebAsk(url: url, method: "POST", headers: h, body: data(b), timeout: 60, until: { d in note || eventReply(d, id) != nil }, follow: false)) } catch { throw Why("offline") }
      if r.status == 401 || r.status == 403 { throw Why("signedout") }; if !r.ok { throw Why(r.status == 429 ? "busy" : "other") }; sid = sid ?? r.headers["mcp-session-id"]; if note { return nil }
      guard let j = r.type.contains("event-stream") ? eventReply(r.body, id) : (try? json(r.body)) as? Json, j["error"] == nil else { throw Why("other") }; return j["result"] as? Json
    }
    func hi() async throws { ver = try await post("initialize", ["protocolVersion": "2025-06-18", "capabilities": Json(), "clientInfo": ["name": "Dinlipi", "version": "1.0.0"]])?["protocolVersion"] as? String; _ = try await post("notifications/initialized", nil, note: true) }
    func tool(_ t: String, _ a: Json = [:]) async throws -> [Json] { if !READ.contains(t) { throw Why("other") }; return (try unwrapTool(try await post("tools/call", ["name": t, "arguments": a])) as? [Any])?.compactMap { $0 as? Json } ?? [] }
  }
  private func open(_ how: String) async throws -> Call { let (u, h) = try auth(how), c = Call(u, h, fetch); try await c.hi(); return c }
  private func projects(_ c: Call) async throws -> [PulsarProject] { try await c.tool("list_projects").filter { $0["key"] is String }.map { PulsarProject(key: $0.s("key"), name: $0["name"] as? String ?? $0.s("key"), aliases: $0["aliases"] as? [String] ?? []) } }
  /// Whether Claude Code on this Mac has a Pulsar key. Says yes or no, nothing more.
  func has() -> Bool { (try? auth("claude")) != nil }
  /// Checks the key works, and lists everyone so the right person can be chosen.
  func connect(how: String, key: String = "") async throws -> [Person] {
    if how != "key" { return try await people("claude") }; let k = rx(#"^Bearer\s+"#, "i").sub(key.trim, ""); if !rx(#"^\S{8,4000}$"#).test(k) { throw Why("badkey") }; let was = keys.get("pulsar"); try keys.set("pulsar", k)
    do { return try await people("key") } catch { if let was { try? keys.set("pulsar", was) } else { keys.drop("pulsar") }; throw (error as? Why)?.why == "signedout" ? Why("badkey") : error }
  }
  func people(_ how: String) async throws -> [Person] { let c = try await open(how), ps = try await projects(c); var all: [String: Person] = [:]; for l in await each(ps, 6, { p in (try? await c.tool("list_people", ["project": p.key])) ?? [] }) { for x in l where !x.s("id").isEmpty { all[x.s("id")] = Person(id: x.s("id"), name: x.s("name"), email: x.s("email")) } }; return all.values.sorted { $0.name.localizedCompare($1.name) == .orderedAscending } }
  func forget() { keys.drop("pulsar") }
  /// Everything open that's mine, every open reference (so finished ones can be noticed), and meetings since a day with what others took on.
  func pull(how: String, id: String, since: ISO) async throws -> Pull {
    let c = try await open(how), ps = try await projects(c); async let t = c.tool("list_tasks", ["status": "open"]); let met = await each(ps, 6) { p in try? await c.tool("list_meetings", ["project": p.key]) }, tasks = try await t
    let meetings = met.compactMap { $0 }.flatMap { $0 }.filter { !$0.s("id").isEmpty && $0.s("held_on") >= since }, kept = Set(meetings.map { $0.s("id") }); func who(_ t: Json) -> String { t.o("assignee").s("id") }
    return Pull(projects: ps, missed: zip(ps, met).filter { $1 == nil }.map { $0.0.name }, open: tasks.map { $0.s("ref") }.filter { !$0.isEmpty }, tasks: tasks.filter { who($0) == id }, meetings: meetings, others: tasks.filter { kept.contains($0.s("meeting_id")) && who($0) != id }.map { ($0.s("meeting_id"), $0.o("assignee").s("name").orNil ?? $0.s("assignee_label").orNil ?? "Someone", $0.s("title")) })
  }
}
