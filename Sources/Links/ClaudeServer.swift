import CryptoKit
import Foundation
import notify
@testable import Core
// Dinlipi's MCP server. Claude Code starts it and talks to it over stdin and stdout, one line of JSON at a time.
// It reads the planner and git, and never changes either: what it wants done is left as a note in the planner's file, which the app picks up.
private let KNOWN = ["2025-11-25", "2025-06-18", "2025-03-26", "2024-11-05"], REF = Rx(#"^(?!-)[\w./~^@{}+-]{1,200}$"#)
/// How the server tells the app there's something waiting. Each planner folder has its own name for it.
func knock(_ dir: URL) -> String { "app.dinlipi.claude." + SHA256.hash(data: Data(dir.standardizedFileURL.path.utf8)).prefix(6).map { String(format: "%02x", $0) }.joined() }
struct FolderGit: RepoHere { let git: Git; var root: String, repo: String, web: String, branch: String, main: String, base: String, pushed: Bool
  /// Only ever asks git questions. Nothing when the folder isn't in a repo.
  static func at(_ folder: String, _ git: @escaping Git) async -> FolderGit? {
    @Sendable func soft(_ a: String...) async -> String { (try? await git(["--no-optional-locks", "-C", folder] + a).trim) ?? "" }; let root = await soft("rev-parse", "--show-toplevel"); if root.isEmpty { return nil }
    async let b = soft("branch", "--show-current"), u = soft("remote", "get-url", "origin"), h = soft("symbolic-ref", "--short", "refs/remotes/origin/HEAD"), l = soft("for-each-ref", "--format=%(refname:short)", "refs/heads/main", "refs/heads/master", "refs/remotes/origin/main", "refs/remotes/origin/master"), s = soft("rev-parse", "--path-format=absolute", "--git-common-dir")
    let branch = await b, hub = hubName(await u), names = (await l).parts("\n").filter { !$0.isEmpty }, base = (await h).orNil ?? names.first { $0.hasPrefix("origin/") } ?? names.first ?? "", store = await s as NSString
    // A worktree's folder has its own name, so the repo is named after the folder that holds its history.
    let name = ((store.lastPathComponent == ".git" ? store.deletingLastPathComponent : root) as NSString).lastPathComponent, up = branch.isEmpty ? "" : await soft("rev-parse", "--verify", "--quiet", "refs/remotes/origin/\(branch)")
    return FolderGit(git: git, root: root, repo: hub.orNil ?? name, web: hub.isEmpty ? "" : "https://github.com/\(hub)", branch: branch, main: rx("^origin/").sub(base, "").orNil ?? "main", base: base, pushed: !up.isEmpty) }
  private func run(_ a: [String]) async throws -> String { try await git(["--no-optional-locks", "-C", root] + a).trim }
  private func read(_ a: [String]) async throws -> [Line] {
    let out = try await run(["log", "-60", "--format=%H%x1f%cI%x1f%s%x1f%b%x1e"] + a), home = web.isEmpty ? [] : Set(((try? await run(["rev-list", "-500", "HEAD", "--not", "--remotes"])) ?? "").parts("\n"))
    return out.parts("\u{1e}").map(\.trim).filter { !$0.isEmpty }.map { let x = $0.parts("\u{1f}"); return Line(sha: x[0], title: x[2].cut(300), body: tidyBody(x.at(3) ?? "").orNil, at: gitDate(x[1]), url: !web.isEmpty && !home.contains(x[0]) ? "\(web)/commit/\(x[0])" : nil) } }
  func log(_ refs: [String]) async throws -> [Line] {
    var out: [Line] = []; for r in refs { if !REF.test(r) { throw Say(text: "“\(r)” isn’t a commit.") }; do { out += try await read([r.contains("..") ? "--no-merges" : "--no-walk", "--end-of-options", r, "--"]) } catch { throw Say(text: "git can’t find “\(r)” in \(root).") } }
    var seen = Set<String>(); return steady(out.filter { seen.insert($0.sha).inserted }) { cmp($1.at, $0.at) } }
  func ahead() async throws -> [Line] { (try? await read(!branch.isEmpty && !base.isEmpty && branch != main ? ["--no-merges", "--end-of-options", "\(base)..HEAD", "--"] : ["--no-merges", "-10", "HEAD", "--"])) ?? [] }
}
/// What the tools see of the planner: what's saved, with anything still waiting already done.
final class ServerEnv: ToolEnv { let dir: URL, started: String, run: Git; private var db: Database?
  init(_ dir: URL, started: String, git: @escaping Git) { self.dir = dir; self.started = started; run = git }
  private func open() -> Database? { let f = dir.appendingPathComponent("planner.sqlite").path; if !FileManager.default.fileExists(atPath: f) { db = nil; return nil }; if db == nil { db = try? Database(f) }; return db }
  // Notes first: one that's picked up in between is then in the planner already, and making a change twice does nothing.
  func planner() -> Planner? { guard let d = open(), !d.empty, let l = try? d.notes(), var s = try? d.load() else { return nil }; for n in l { if let c = n.change { s.apply(c, Core.today()) } }; return s }
  func drop(_ c: Change) throws { guard let d = open() else { throw Say(text: "Dinlipi has no planner on this Mac yet. Open the app once first.") }; try d.leave(c); notify_post(knock(dir)) }
  func git(_ folder: String?) async throws -> RepoHere? { await FolderGit.at(URL(fileURLWithPath: folder ?? ".", relativeTo: URL(fileURLWithPath: started, isDirectory: true)).standardizedFileURL.path, run) }
  func today() -> ISO { Core.today() }; func now() -> Int { ms(Core.now()) }; func uid() -> String { Core.uid() }
}
struct RpcError: Error { let code: Int, text: String }
func answerClaude(_ method: String, _ p: Json, _ env: ToolEnv) async throws -> Json {
  switch method {
  case "initialize": let v = p.s("protocolVersion"); return ["protocolVersion": KNOWN.contains(v) ? v : KNOWN[0], "capabilities": ["tools": Json(), "prompts": Json()], "serverInfo": ["name": "dinlipi", "title": "Dinlipi", "version": "2.0.0"], "instructions": ABOUT]
  case "ping": return [:]
  case "tools/list": return ["tools": TOOLS.map(\.schema)]
  case "tools/call": func say(_ t: String, _ bad: Bool) -> Json { var o: Json = ["content": [["type": "text", "text": t]]]; if bad { o["isError"] = true }; return o }; do { let r = try await callTool(p.s("name"), p.o("arguments"), env); return say(r.text, r.bad) } catch { return say("Something went wrong: \(error)", true) }
  case "prompts/list": return ["prompts": [["name": "fix", "title": "Fix tasks from my planner", "description": "Work on tasks from Dinlipi, with each commit filed under its task.", "arguments": [["name": "tasks", "description": "Codes or titles. Leave it out to choose from a list.", "required": false]]]]]
  case "prompts/get": if p.s("name") != "fix" { throw RpcError(code: -32602, text: "No such prompt") }; return ["description": "Fix tasks from my planner", "messages": [["role": "user", "content": ["type": "text", "text": FIX(p.o("arguments")["tasks"] as? String)]]]]
  default: throw RpcError(code: -32601, text: "Method not found") }
}
/// One at a time, in the order they came: attaching a commit must see the task that was added just before.
func serveClaude(_ dir: URL, git: @escaping Git) async {
  let e = ProcessInfo.processInfo.environment, env = ServerEnv(dir, started: e["CLAUDE_PROJECT_DIR"] ?? FileManager.default.currentDirectoryPath, git: git)
  func send(_ m: Json) { FileHandle.standardOutput.write(((try? JSONSerialization.data(withJSONObject: m.merging(["jsonrpc": "2.0"]) { $1 }, options: .withoutEscapingSlashes)) ?? Data()) + Data("\n".utf8)) }
  while let l = readLine() { if l.trim.isEmpty { continue }; guard let m = try? json(Data(l.utf8)) else { send(["id": NSNull(), "error": ["code": -32700, "message": "Not JSON"]]); continue }; guard let m = m as? Json, let id = m["id"], let k = m["method"] as? String else { continue }
    do { send(["id": id, "result": try await answerClaude(k, m.o("params"), env)]) } catch let x as RpcError { send(["id": id, "error": ["code": x.code, "message": x.text]]) } catch { send(["id": id, "error": ["code": -32603, "message": "\(error)"]]) } }
}
/// Whether Claude Code has Dinlipi's tools, whether it's on this Mac at all, and the command that adds them by hand.
struct ClaudeState: Equatable, Sendable { var on: Bool, cli: Bool, line: String }
/// Adds and removes Dinlipi's tools in Claude Code, using Claude Code's own command.
struct ClaudeSetup: Sendable { let bin: String?, settings: URL, app: String, data: String?
  private func args() -> [String] { ["mcp", "add", "--scope", "user", "dinlipi"] + (data.map { ["--env", "DINLIPI_DATA=" + $0] } ?? []) + ["--", app, "claude-tools"] }
  private func quote(_ a: String) -> String { rx("^[A-Za-z0-9_@%+=:,./-]+$").test(a) ? a : "'\(a.replacingOccurrences(of: "'", with: "'\\''"))'" }
  func has() -> ClaudeState { let m = ((try? json(Data(contentsOf: settings))) as? Json ?? [:]).o("mcpServers").o("dinlipi"); return ClaudeState(on: m.s("command") == app && (m["args"] as? [String])?.last == "claude-tools", cli: bin != nil, line: (["claude"] + args()).map(quote).joined(separator: " ")) }
  private func go(_ a: [String]) async throws { guard let bin else { throw Why("noclaude") }; var e = ProcessInfo.processInfo.environment; e["PATH"] = "\((bin as NSString).deletingLastPathComponent):/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:\(e["PATH"] ?? "")"; _ = try await run(bin, a, env: e, timeout: 30) }
  func add() async throws -> ClaudeState { try? await go(["mcp", "remove", "--scope", "user", "dinlipi"]); do { try await go(args()) } catch { throw (error as? Why) ?? Why("claudefail") }; return has() }
  func remove() async throws -> ClaudeState { do { try await go(["mcp", "remove", "--scope", "user", "dinlipi"]) } catch let e as Why { throw e } catch { if has().on { throw Why("claudefail") } }; return has() }
}
/// Where the Mac keeps the tools Dinlipi asks things of.
enum Bins { static let home = NSHomeDirectory(); private static func first(_ l: [String]) -> String? { l.first { FileManager.default.isExecutableFile(atPath: $0) } }
  static var gh: String? { first(["/opt/homebrew/bin/gh", "/usr/local/bin/gh", home + "/.local/bin/gh", home + "/bin/gh", "/usr/bin/gh", "/opt/local/bin/gh"]) }
  static var claude: String? { first([".local/bin/claude", ".claude/local/claude", ".npm-global/bin/claude", ".bun/bin/claude"].map { home + "/" + $0 } + ["/opt/homebrew/bin/claude", "/usr/local/bin/claude"]) }
  /// The Mac's own git asks to install developer tools when there are none, so it's only used once they're there.
  static var git: String? { first(["/opt/homebrew/bin/git", "/usr/local/bin/git", "/Library/Developer/CommandLineTools/usr/bin/git", "/Applications/Xcode.app/Contents/Developer/usr/bin/git"]) }
}
let realGit: Git = { a in guard let b = Bins.git else { throw Why("nogit") }; return try await run(b, a, env: ProcessInfo.processInfo.environment.merging(["GIT_TERMINAL_PROMPT": "0", "LC_ALL": "C"]) { $1 }, timeout: 20) }
