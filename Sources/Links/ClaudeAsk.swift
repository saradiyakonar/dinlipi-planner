import Foundation
@testable import Core
/// Asks the Claude Code already signed in on this Mac, and gets an answer in a fixed shape. It's given no tools, no files and no settings, so all it can do is answer, and nothing is kept of the conversation.
struct ClaudeAsk: Sendable { let bin: String?; var model = "claude-sonnet-5-6"
  /// What was asked goes in through the door, never on the command line, where other programs could read it.
  func ask(_ role: String, _ text: String, _ shape: [String: Any], effort: String = "low", timeout: Double = 150) async throws -> Json {
    guard let bin else { throw Why("noclaude") }
    let args = ["-p", "--model", model, "--effort", effort, "--safe-mode", "--tools", "", "--strict-mcp-config", "--setting-sources", "", "--no-session-persistence", "--system-prompt", role, "--output-format", "json", "--json-schema", String(decoding: data(shape), as: UTF8.self)]
    // Left alone, a planner opened from a terminal would hand Claude that terminal's own settings.
    var env = ProcessInfo.processInfo.environment.filter { !$0.key.hasPrefix("CLAUDE") && !$0.key.hasPrefix("ANTHROPIC") }; env["PATH"] = [URL(fileURLWithPath: bin).deletingLastPathComponent().path, "/opt/homebrew/bin", "/usr/local/bin", "/usr/bin", "/bin"].joined(separator: ":")
    let out: String; do { out = try await run(bin, args, input: text, env: env, timeout: timeout) } catch let e as Ran { throw Why(e.missing ? "noclaude" : e.err.contains("timed out") ? "claudeslow" : ClaudeAsk.reason(e.out + e.err)) }
    guard let j = (try? json(Data(out.utf8))) as? Json else { throw Why("claudeodd") }; if j["is_error"] as? Bool == true { throw Why(ClaudeAsk.reason(j.s("result"))) }
    if let a = j["structured_output"] as? Json { return a }; if let a = (try? json(Data(j.s("result").utf8))) as? Json { return a }; throw Why("claudeodd") }
  static func reason(_ s: String) -> String { let t = s.low; return t.contains("/login") || t.contains("api key") || t.contains("authentication") || t.contains("oauth") ? "claudeout" : t.contains("limit") || t.contains("overloaded") ? "claudefull" : t.contains("network") || t.contains("connect") || t.contains("enotfound") || t.contains("resolve") ? "claudeoff" : "claudeodd" } }
