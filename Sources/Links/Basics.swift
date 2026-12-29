import Foundation
@testable import Core
// The outside world: GitHub, Pulsar, git, the Mac's calendar, book covers and recipe photos. Everything that reaches out is passed in, so checks can use pretend ones.
/// What went wrong, as one of a few plain reasons.
struct Why: Error, Equatable { let why: String; init(_ w: String) { why = w } }
struct Reply { var status = 200; var body = Data(); var type = ""; var headers: [String: String] = [:]; var url = "" ; var ok: Bool { (200..<300).contains(status) } }
struct WebAsk { var url: String; var method = "GET"; var headers: [String: String] = [:]; var body: Data? = nil; var timeout: Double = 20; /** Stop reading as soon as this says the answer is complete. */ var until: ((Data) -> Bool)? = nil; var follow = true }
typealias Fetch = @Sendable (WebAsk) async throws -> Reply
private final class NoFollow: NSObject, URLSessionTaskDelegate { func urlSession(_ s: URLSession, task: URLSessionTask, willPerformHTTPRedirection r: HTTPURLResponse, newRequest n: URLRequest) async -> URLRequest? { nil } }
/// The real internet. No cookies are kept or sent.
let web: URLSession = { let c = URLSessionConfiguration.ephemeral; c.httpShouldSetCookies = false; c.httpCookieAcceptPolicy = .never; c.urlCache = nil; return URLSession(configuration: c) }()
let fetchWeb: Fetch = { a in
  guard let u = URL(string: a.url) else { throw URLError(.badURL) }; var q = URLRequest(url: u, timeoutInterval: a.timeout); q.httpMethod = a.method; q.httpBody = a.body; for (k, v) in a.headers { q.setValue(v, forHTTPHeaderField: k) }
  let d: Data, r: URLResponse; if let done = a.until { let (bytes, x) = try await web.bytes(for: q, delegate: a.follow ? nil : NoFollow()); var all = Data(); for try await b in bytes { all.append(b); if b == 10 && done(all) { break } }; d = all; r = x } else { (d, r) = try await web.data(for: q, delegate: a.follow ? nil : NoFollow()) }
  let h = r as! HTTPURLResponse; return Reply(status: h.statusCode, body: d, type: h.value(forHTTPHeaderField: "content-type") ?? "", headers: Dictionary(h.allHeaderFields.compactMap { k, v in (k as? String).map { ($0.lowercased(), "\(v)") } }, uniquingKeysWith: { $1 }), url: h.url?.absoluteString ?? a.url) }
func json(_ d: Data) throws -> Any { try JSONSerialization.jsonObject(with: d, options: .fragmentsAllowed) }
func data(_ x: Any) -> Data { (try? JSONSerialization.data(withJSONObject: x, options: .fragmentsAllowed)) ?? Data() }
func query(_ q: [(String, String)]) -> String { let ok = CharacterSet(charactersIn: "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_.*"); return q.map { "\($0)=\($1.addingPercentEncoding(withAllowedCharacters: ok)!)" }.joined(separator: "&") }
struct Ran: Error { let code: Int32, out: String, err: String, missing: Bool }
/// Runs a program and gives back what it printed. It never goes through a shell.
func run(_ bin: String, _ args: [String], input: String = "", env: [String: String]? = nil, timeout: Double = 45) async throws -> String {
  try await withCheckedThrowingContinuation { (c: CheckedContinuation<String, Error>) in DispatchQueue.global(qos: .userInitiated).async {
    let p = Process(), i = Pipe(), o = Pipe(), e = Pipe(); p.executableURL = URL(fileURLWithPath: bin); p.arguments = args; if let env { p.environment = env }; p.standardInput = i; p.standardOutput = o; p.standardError = e
    do { try p.run() } catch { c.resume(throwing: Ran(code: -1, out: "", err: "", missing: true)); return }
    let stop = DispatchWorkItem { p.terminate() }; DispatchQueue.global().asyncAfter(deadline: .now() + timeout, execute: stop); var err = Data(); let g = DispatchGroup(); g.enter(); DispatchQueue.global().async { err = e.fileHandleForReading.readDataToEndOfFile(); g.leave() }
    signal(SIGPIPE, SIG_IGN); try? i.fileHandleForWriting.write(contentsOf: Data(input.utf8)); try? i.fileHandleForWriting.close(); let out = o.fileHandleForReading.readDataToEndOfFile(); g.wait(); p.waitUntilExit(); stop.cancel()
    let s = String(decoding: out, as: UTF8.self); if p.terminationStatus == 0 && p.terminationReason == .exit { c.resume(returning: s) } else { c.resume(throwing: Ran(code: p.terminationStatus, out: s, err: String(decoding: err, as: UTF8.self) + (p.terminationReason == .exit ? "" : " timed out"), missing: false)) } } }
}
/// Runs `f` over a list, a few at a time, and keeps the order.
func each<T: Sendable, R: Sendable>(_ l: [T], _ n: Int = 6, _ f: @escaping @Sendable (T) async throws -> R) async rethrows -> [R] {
  try await withThrowingTaskGroup(of: (Int, R).self) { g in var out = [R?](repeating: nil, count: l.count), i = 0; while i < min(n, l.count) { let k = i; g.addTask { (k, try await f(l[k])) }; i += 1 }; while let (k, r) = try await g.next() { out[k] = r; if i < l.count { let k = i; g.addTask { (k, try await f(l[k])) }; i += 1 } }; return out.map { $0! } }
}
/// The keys pasted in, kept in the Mac's keychain. They never go into the planner, so a backup doesn't carry one.
protocol Keys: Sendable { func get(_ k: String) -> String?; func set(_ k: String, _ v: String) throws; func drop(_ k: String) }
struct Keychain: Keys { var service = "Dinlipi Swift"
  private func q(_ k: String) -> [CFString: Any] { [kSecClass: kSecClassGenericPassword, kSecAttrService: service, kSecAttrAccount: k] }
  func get(_ k: String) -> String? { var o: CFTypeRef?; guard SecItemCopyMatching(q(k).merging([kSecReturnData: true]) { $1 } as CFDictionary, &o) == errSecSuccess, let d = o as? Data else { return nil }; return String(data: d, encoding: .utf8) }
  func set(_ k: String, _ v: String) throws { let d = [kSecValueData: Data(v.utf8)] as CFDictionary; var r = SecItemUpdate(q(k) as CFDictionary, d); if r == errSecItemNotFound { r = SecItemAdd(q(k).merging([kSecValueData: Data(v.utf8), kSecAttrLabel: "Dinlipi"]) { $1 } as CFDictionary, nil) }; if r != errSecSuccess { throw Why("nolock") } }
  func drop(_ k: String) { SecItemDelete(q(k) as CFDictionary) } }
/// Only in memory, for checks.
final class PretendKeys: Keys, @unchecked Sendable { private var m: [String: String] = [:], l = NSLock(); func get(_ k: String) -> String? { l.withLock { m[k] } }; func set(_ k: String, _ v: String) { l.withLock { m[k] = v } }; func drop(_ k: String) { l.withLock { m[k] = nil } } }
