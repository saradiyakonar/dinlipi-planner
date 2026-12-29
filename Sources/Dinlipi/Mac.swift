import UniformTypeIdentifiers
import SwiftUI
import UserNotifications
@testable import Core
@testable import Links
/// Test runs stay on the laptop's own screen, out of the Dock, never take focus, and never reach the internet.
let TEST = CommandLine.arguments.contains("--dinlipi-test"), QUIET = TEST || ENV["DINLIPI_QUIET"] == "1"
let ENV = ProcessInfo.processInfo.environment, NAME = "Dinlipi"
/// Everything outside the planner itself: the web, the keychain, git, the calendar and Claude Code.
enum Mac {
  static let e = TEST ? ENV : [:], home = NSHomeDirectory(), custom = ENV["DINLIPI_DATA"]
  /// This version keeps its own folder, so the older app's planner is never touched.
  static let dir = custom.map { URL(fileURLWithPath: $0) } ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0].appendingPathComponent("Dinlipi Swift")
  static let older: URL? = custom == nil ? dir.deletingLastPathComponent().appendingPathComponent("Dinlipi") : ENV["DINLIPI_OLDER"].map { URL(fileURLWithPath: $0) }
  private static func web(_ pretend: String?) -> Fetch { TEST && pretend == nil ? { _ in throw Why("offline") } : fetchWeb }
  static let keys: Keys = TEST ? PretendKeys() : Keychain()
  static var gh: String? { TEST ? e["DINLIPI_GH"] : Bins.gh }
  static let github = GitHub(gh: { a, i in guard let b = gh else { throw Why("nogh") }; return try await run(b, a, input: i, env: ENV.merging(["GH_PROMPT_DISABLED": "1", "NO_COLOR": "1", "GH_NO_UPDATE_NOTIFIER": "1"]) { $1 }) }, fetch: web(e["DINLIPI_GITHUB"]), keys: keys, base: e["DINLIPI_GITHUB"] ?? "https://api.github.com", ssh: sshHub)
  /// GitHub through this Mac's own ssh keys. ssh itself does the signing in, so no key is ever read here.
  private static let quiet = ENV.merging(["GIT_TERMINAL_PROMPT": "0", "LC_ALL": "C", "GIT_SSH_COMMAND": "ssh -o BatchMode=yes -o ConnectTimeout=15"]) { $1 }
  static let sshHub = SshHub(ssh: { a in guard let b = TEST ? e["DINLIPI_SSH"] : "/usr/bin/ssh" else { throw Why("sshno") }; return try await run(b, a, env: quiet, timeout: 25) }, git: { a in guard let b = TEST ? e["DINLIPI_SSHGIT"] : Bins.git else { throw Why("nogit") }; return try await run(b, a, env: quiet, timeout: 120) }, fetch: web(e["DINLIPI_SSHWEB"]),
    config: { TEST ? e["DINLIPI_SSHCONFIG"] ?? "" : (try? String(contentsOfFile: home + "/.ssh/config", encoding: .utf8)) ?? "" }, dir: dir.appendingPathComponent("repos"), here: { await git.names() }, name: fullName, site: e["DINLIPI_SSHWEB"] ?? "https://github.com", api: e["DINLIPI_SSHWEB"] ?? "https://api.github.com")
  static var claudeFile: URL? { TEST ? e["DINLIPI_CLAUDE"].map { URL(fileURLWithPath: $0) } : URL(fileURLWithPath: home + "/.claude.json") }
  private static func claudeJson() -> Json { claudeFile.flatMap { try? json(Data(contentsOf: $0)) as? Json } ?? [:] }
  /// Claude Code's own Pulsar key, read only when it's needed and never kept.
  static let pulsar = PulsarDesk(fetch: web(e["DINLIPI_PULSAR"]), keys: keys, claude: { let m = claudeJson().o("mcpServers").o("pulsar"); guard let h = m.o("headers").first(where: { $0.key.low == "authorization" })?.value as? String, !m.s("url").isEmpty else { return nil }; return (m.s("url"), h) }, home: e["DINLIPI_PULSAR"] ?? "https://pulsar.nextneural.ai/mcp")
  static let calendar: CalendarHelper = TEST ? Pretend(bin: e["DINLIPI_CAL"]) : MacCalendar()
  static let git = LocalGit(git: realGit, home: TEST ? e["DINLIPI_HOME"] : home, known: { TEST ? [] : Array(claudeJson().o("projects").keys) }, changed: { DispatchQueue.main.async { syncLocal() } })
  // Two lines on purpose: tests/twins.py says why.
  static let bookWeb = !TEST || e["DINLIPI_COVERS"] != nil
  static let photoWeb = !TEST || e["DINLIPI_PHOTOS"] != nil
  static let covers = Covers(fetch: web(e["DINLIPI_COVERS"]), dir: dir, base: e["DINLIPI_COVERS"]), photos = PhotoFinder(fetch: web(e["DINLIPI_PHOTOS"]), base: e["DINLIPI_PHOTOS"]), shelf = PhotoShelf(dir: dir)
  static let app = Bundle.main.executablePath ?? CommandLine.arguments[0]
  static var claude: ClaudeSetup { ClaudeSetup(bin: TEST ? e["DINLIPI_CLAUDE_BIN"] : Bins.claude, settings: claudeFile ?? URL(fileURLWithPath: "/dev/null"), app: app, data: custom) }
  /// The Claude that helps with planning. Tests bring a pretend one.
  static let ask = ClaudeAsk(bin: TEST ? e["DINLIPI_ASK"] : Bins.claude)
  /// The pretend calendar tests use, which speaks the same few words.
  private struct Said<R: Decodable>: Decodable { let v: R?, error: String? }
  struct Pretend: CalendarHelper { let bin: String?
    private func ask<A: Encodable, R: Decodable>(_ c: String, _ a: A?, _ r: R.Type) async throws -> R { guard let bin else { throw Why("nohelper") }; let i = try a.map { String(decoding: try JSONEncoder().encode($0), as: UTF8.self) } ?? "", o = try JSONDecoder().decode(Said<R>.self, from: Data(try await run(bin, [c], input: i).utf8)); if let w = o.error { throw Why(w) }; guard let v = o.v else { throw Why("nohelper") }; return v }
    private struct Span: Encodable { let from: ISO, to: ISO, cals: [String] }
    func status() async -> String { (try? await ask("status", nil as Int?, String.self)) ?? "ask" }; func allow() async -> String { (try? await ask("allow", nil as Int?, String.self)) ?? "ask" }; func refresh() async throws { _ = try await ask("refresh", nil as Int?, Bool.self) }
    func calendars() async throws -> [Cal] { try await ask("calendars", nil as Int?, [Cal].self) }; func events(from: ISO, to: ISO, cals: [String]) async throws -> [RawEv] { cals.isEmpty ? [] : try await ask("events", Span(from: from, to: to, cals: cals), [RawEv].self) }
    func add(_ i: AddEvent) async throws { _ = try await ask("add", i, Bool.self) }; func change(_ i: ChangeEvent) async throws { _ = try await ask("change", i, Bool.self) }; func remove(_ i: ChangeEvent) async throws { _ = try await ask("remove", i, Bool.self) } }
  /// A picture from the person's own files.
  static func pickPhoto() -> URL? { if TEST { Tests.asked += 1; if let f = Tests.files { return f.first }; return ENV["DINLIPI_FILE"].map { URL(fileURLWithPath: $0) } }; let p = NSOpenPanel(); p.allowedContentTypes = [.image]; p.prompt = "Use this"; return p.runModal() == .OK ? p.url : nil }
  static func pickPhotos() -> [URL] { if TEST { Tests.asked += 1; if let f = Tests.files { return f }; return ENV["DINLIPI_FILE"].map { $0.split(separator: "|").map { URL(fileURLWithPath: String($0)) } } ?? [] }; let p = NSOpenPanel(); p.allowedContentTypes = [.image]; p.allowsMultipleSelection = true; p.prompt = "Add"; return p.runModal() == .OK ? p.urls : [] }
  static func pickFolder() -> String? { if TEST { Tests.asked += 1; return e["DINLIPI_PICK"] }; let p = NSOpenPanel(); p.canChooseDirectories = true; p.canChooseFiles = false; p.message = "Pick the folder your repos are in"; p.prompt = "Look here"; return p.runModal() == .OK ? p.url?.path : nil }
  /// The name this Mac belongs to.
  static var fullName: String { TEST ? "" : NSFullUserName().trim }
  static func settings(_ pane: String) { if TEST { Tests.opened.append(pane) } else if let u = URL(string: "x-apple.systempreferences:" + pane) { NSWorkspace.shared.open(u) } }
}
/// Opens a web address in the browser. Nothing but http and https.
func openLink(_ s: String?) { guard let s, let u = URL(string: s), ["http", "https"].contains(u.scheme?.low ?? "") else { return }; if TEST { Tests.opened.append(u.absoluteString) } else { NSWorkspace.shared.open(u) } }
/// A note from the Mac's Notification Centre. Pressing it opens the window, and whatever it's about.
func notify(_ title: String, _ body: String, opens: [String: String] = [:]) { if TEST { Tests.pings.append([title, body]); if !opens.isEmpty { Tests.tap = opens }; return }; guard Bundle.main.bundleIdentifier != nil else { return }; let c = UNUserNotificationCenter.current(); c.requestAuthorization(options: [.alert, .sound]) { yes, _ in guard yes else { return }; let n = UNMutableNotificationContent(); n.title = title; n.body = body; n.sound = .default; n.userInfo = opens; c.add(UNNotificationRequest(identifier: UUID().uuidString, content: n, trigger: nil)) } }
/// What the app would have sent out, for tests to look at.
enum Tests { static var opened: [String] = [], pings: [[String]] = [], tap: [String: String] = [:], copied = "", files: [URL]?, plate: [String] = [], story = 0.0
  /// Whether every card on Today is in place.
  static var filled = true
  /// How often it asked for a file or a place to save one.
  static var asked = 0
  /// A clipboard of their own, so yours is left alone.
  static let board = NSPasteboard(name: .init("dinlipi-test-\(getpid())"))
  /// Every place a picture can be dropped, and where it is.
  static var spots: [UUID: (at: CGRect, take: (NSPasteboard) -> Void)] = [:] }
/// Hides the words on a story, so the picture behind them can be measured.
@Observable final class Bare { static let it = Bare(); var on = false }
/// What was copied, wherever it was copied from.
var clip: NSPasteboard { TEST ? Tests.board : .general }
extension View { /// Lets the tests drop things here.
  @ViewBuilder func dropSpot(_ f: @escaping (NSPasteboard) -> Void) -> some View { if TEST { modifier(DropSpot(f: f)) } else { self } } }
private struct DropSpot: ViewModifier { let f: (NSPasteboard) -> Void; @State private var id = UUID(); @State private var at = CGRect.zero
  func body(content: Content) -> some View { if Tests.spots[id] != nil { Tests.spots[id] = (at, f) }; return content.onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { at = $0; Tests.spots[id] = ($0, f) }.onDisappear { Tests.spots[id] = nil } } }
