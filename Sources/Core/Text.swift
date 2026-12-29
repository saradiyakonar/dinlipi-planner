import Foundation
/// Rounds halves up, the way the planner always has.
func jsRound(_ x: Double) -> Int { x.isFinite ? Int((x + 0.5).rounded(.down)) : 0 }
func round2(_ x: Double) -> Double { ((x * 100) + 0.5).rounded(.down) / 100 }
/// 5 rather than 5.0.
func num(_ x: Double) -> String { x == x.rounded() && abs(x) < 1e15 ? String(Int(x)) : "\(x)" }
func p2(_ n: Int) -> String { n < 10 && n >= 0 ? "0\(n)" : "\(n)" }
extension String {
  var trim: String { trimmingCharacters(in: .whitespacesAndNewlines.union(CharacterSet(charactersIn: "\u{FEFF}"))) }
  /// At most this many characters, never splitting one.
  func cut(_ n: Int) -> String { count > n ? String(prefix(n)) : self }
  var low: String { lowercased() }
  /// Capital first letter; the rest is left alone.
  var cap: String { isEmpty ? self : prefix(1).uppercased() + dropFirst() }
  func parts(_ s: String) -> [String] { components(separatedBy: s) }
  var orNil: String? { isEmpty ? nil : self }
  func from(_ i: Int) -> String { String(dropFirst(i)) }
}
extension Array where Element: Hashable { var unique: [Element] { var s = Set<Element>(); return filter { s.insert($0).inserted } } }
extension Array { func at(_ i: Int) -> Element? { indices.contains(i) ? self[i] : nil } }
extension Sequence { func sum(_ f: (Element) -> Double) -> Double { reduce(0) { $0 + f($1) } } }

/// A pattern. Letters, digits and word edges mean the plain English ones, and the end means the very end.
final class Rx: @unchecked Sendable {
  struct Hit { let text: NSString; let r: NSTextCheckingResult
    var range: NSRange { r.range }; var all: String { text.substring(with: r.range) }
    subscript(_ i: Int) -> String? { let x = r.range(at: i); return x.location == NSNotFound ? nil : text.substring(with: x) } }
  private let re: NSRegularExpression
  init(_ p: String, _ flags: String = "") { var o: NSRegularExpression.Options = []; if flags.contains("i") { o.insert(.caseInsensitive) }; if flags.contains("m") { o.insert(.anchorsMatchLines) }; re = try! NSRegularExpression(pattern: Rx.plain(p, flags.contains("m")), options: o) }
  private static func plain(_ p: String, _ multi: Bool) -> String {
    var o = "", inSet = false, i = p.startIndex; let W = "A-Za-z0-9_"
    while i < p.endIndex { let c = p[i]; i = p.index(after: i)
      if c == "\\", i < p.endIndex { let n = p[i]; i = p.index(after: i)
        switch n { case "w": o += inSet ? W : "[\(W)]"; case "W": o += "[^\(W)]"; case "d": o += inSet ? "0-9" : "[0-9]"; case "D": o += "[^0-9]"; case "b" where !inSet: o += "(?:(?<=[\(W)])(?![\(W)])|(?<![\(W)])(?=[\(W)]))"; default: o += "\\" + String(n) }; continue }
      if inSet { if c == "]" { inSet = false; o.append(c) } else if c == "[" { o += "\\[" } else { o.append(c) } } else if c == "[" { inSet = true; o.append(c); if i < p.endIndex, p[i] == "^" { o.append("^"); i = p.index(after: i) } } else if c == "$" && !multi { o += "\\z" } else { o.append(c) } }
    return o
  }
  func test(_ s: String) -> Bool { re.firstMatch(in: s, range: NSRange(location: 0, length: (s as NSString).length)) != nil }
  func match(_ s: String) -> Hit? { let n = s as NSString; return re.firstMatch(in: s, range: NSRange(location: 0, length: n.length)).map { Hit(text: n, r: $0) } }
  func all(_ s: String) -> [Hit] { let n = s as NSString; return re.matches(in: s, range: NSRange(location: 0, length: n.length)).map { Hit(text: n, r: $0) } }
  /// Every match, with $1 for what a bracket caught.
  func sub(_ s: String, _ w: String) -> String { re.stringByReplacingMatches(in: s, range: NSRange(location: 0, length: (s as NSString).length), withTemplate: w) }
  func sub(_ s: String, _ f: (Hit) -> String) -> String { let n = s as NSString; var o = "", at = 0; for h in all(s) { o += n.substring(with: NSRange(location: at, length: h.range.location - at)) + f(h); at = h.range.location + h.range.length }; return o + n.substring(from: at) }
  func subFirst(_ s: String, _ f: (Hit) -> String) -> String { guard let h = match(s) else { return s }; return (s as NSString).replacingCharacters(in: h.range, with: f(h)) }
  func split(_ s: String) -> [String] { let n = s as NSString; var o: [String] = [], at = 0; for h in all(s) where h.range.length > 0 { o.append(n.substring(with: NSRange(location: at, length: h.range.location - at))); at = h.range.location + h.range.length }; o.append(n.substring(from: at)); return o }
  private static var kept: [String: Rx] = [:]; private static let lock = NSLock()
  static func of(_ p: String, _ f: String) -> Rx { lock.lock(); defer { lock.unlock() }; let k = f + "/" + p; if let r = kept[k] { return r }; if kept.count > 1200 { kept = [:] }; let r = Rx(p, f); kept[k] = r; return r }
}
/// Patterns are kept once made, so writing them in place costs nothing.
func rx(_ p: String, _ f: String = "") -> Rx { Rx.of(p, f) }

/// The same row of numbers every time for the same seed.
final class Rng { private var a: UInt32
  init(_ seed: Int) { a = UInt32(truncatingIfNeeded: seed) }
  convenience init(_ seed: Double) { self.init(Int(seed)) }
  func callAsFunction() -> Double { a = a &+ 0x6d2b79f5; var t = (a ^ (a >> 15)) &* (1 | a); t = (t &+ ((t ^ (t >> 7)) &* (61 | t))) ^ t; return Double(t ^ (t >> 14)) / 4294967296 }
}
func uid() -> String { String(UUID().uuidString.lowercased().prefix(13)) }
