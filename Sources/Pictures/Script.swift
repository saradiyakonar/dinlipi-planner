@testable import Core
import Foundation
// The small words the pictures are written with. Everything is a Double, so a place in a list can be one too.
infix operator **: Power
precedencegroup Power {
  higherThan: MultiplicationPrecedence
  associativity: right
}
func ** (_ a: Double, _ b: Double) -> Double { b == 2 ? a * a : b == 3 ? a * a * a : pow(a, b) }
func % (_ a: Double, _ b: Double) -> Double { fmod(a, b) }
func bits(_ a: Double, _ op: String, _ b: Double) -> Double { let x = Int(a), y = Int(b); return Double(op == "&" ? x & y : op == "|" ? x | y : op == "^" ? x ^ y : op == "<<" ? x << y : x >> y) }
/// A number nobody can guess. Checks put a fixed run of numbers here instead.
nonisolated(unsafe) var chance: () -> Double = { Double.random(in: 0..<1) }
func Number(_ b: Bool) -> Double { b ? 1 : 0 }
func or(_ a: Double, _ b: Double) -> Double { a == 0 || a.isNaN ? b : a }
func or(_ a: String, _ b: String) -> String { a.isEmpty ? b : a }
func rnd(_ x: Double) -> Double { (x + 0.5).rounded(.down) }
/// Gives a number, then moves it on; and the other way round.
func after(_ x: inout Double, _ by: Double) -> Double { let v = x; x += by; return v }
func before(_ x: inout Double, _ by: Double) -> Double { x += by; return x }
func sign(_ a: Double) -> Double { a > 0 ? 1 : a < 0 ? -1 : 0 }
func maxOf(_ l: [Double]) -> Double { l.max() ?? -.infinity }
func minOf(_ l: [Double]) -> Double { l.min() ?? .infinity }
func hypotOf(_ l: [Double]) -> Double { l.reduce(0) { $0 + $1 * $1 }.squareRoot() }
func made<T>(_ n: Double, _ f: (Double) -> T) -> [T] { var out: [T] = []; let k = max(0, Int(n)); out.reserveCapacity(k); for i in 0..<k { out.append(f(Double(i))) }; return out }
extension Double { func toFixed(_ n: Double) -> String { String(format: "%.\(Int(n))f", self) } }
extension Array {
  subscript(_ i: Double) -> Element { get { self[Int(i)] } set { self[Int(i)] = newValue } }
  /// Nothing, when the list has run out.
  func get(_ i: Double) -> Element? { i >= 0 && Int(i) < count ? self[Int(i)] : nil }
  var len: Double { get { Double(count) } set { let n = Int(newValue); if n < count { removeLast(count - n) } } }
  mutating func push(_ x: Element...) { append(contentsOf: x) }
  mutating func push(all: [Element]) { append(contentsOf: all) }
  @discardableResult mutating func pop() -> Element? { popLast() }
  @discardableResult mutating func shift() -> Element? { isEmpty ? nil : removeFirst() }
  mutating func unshift(_ x: Element...) { insert(contentsOf: x, at: 0) }
  mutating func splice(_ i: Double, _ n: Double) { let a = Swift.max(0, Swift.min(count, Int(i))); removeSubrange(a..<Swift.min(count, a + Int(n))) }
  func mapI<T>(_ f: (Element, Double) -> T) -> [T] { var i = -1.0; return map { i += 1; return f($0, i) } }
  func forEachI(_ f: (Element, Double) -> Void) { for (i, x) in enumerated() { f(x, Double(i)) } }
  func filterI(_ f: (Element, Double) -> Bool) -> [Element] { var i = -1.0; return filter { i += 1; return f($0, i) } }
  func concat(_ l: [Element]) -> [Element] { self + l }
  func concat(_ x: Element...) -> [Element] { self + x }
  func fold(_ f: (Element, Element) -> Element) -> Element { dropFirst().reduce(self[0], f) }
  func some(_ f: (Element) -> Bool) -> Bool { contains(where: f) }
  func every(_ f: (Element) -> Bool) -> Bool { allSatisfy(f) }
  func everyI(_ f: (Element, Double) -> Bool) -> Bool { var i = -1.0; return allSatisfy { i += 1; return f($0, i) } }
  func find(_ f: (Element) -> Bool) -> Element? { first(where: f) }
  func findIndex(_ f: (Element) -> Bool) -> Double { firstIndex(where: f).map { Double($0) } ?? -1 }
  func entries() -> [(Double, Element)] { enumerated().map { (Double($0.offset), $0.element) } }
  func slice(_ a: Double = 0, _ b: Double? = nil) -> [Element] { let n = Double(count), s = a < 0 ? Swift.max(0, n + a) : Swift.min(a, n), e = b.map { $0 < 0 ? Swift.max(0, n + $0) : Swift.min($0, n) } ?? n; return s < e ? Array(self[Int(s)..<Int(e)]) : [] }
  /// Sorts just as the older app did, step for step, so that "no telling which comes first" ends the same way too.
  func sortBy(_ f: (Element, Element) -> Double) -> [Element] {
    if count < 2 { return self }; var a = self, run = 2
    if f(a[1], a[0]) < 0 { while run < count && f(a[run], a[run - 1]) < 0 { run += 1 }; a.replaceSubrange(0..<run, with: Array(a[0..<run].reversed())) } else { while run < count && f(a[run], a[run - 1]) >= 0 { run += 1 } }
    for i in run..<Swift.max(run, count) { let x = a[i]; var lo = 0, hi = i; while lo < hi { let m = (lo + hi) / 2; if f(x, a[m]) < 0 { hi = m } else { lo = m + 1 } }; a.remove(at: i); a.insert(x, at: lo) }; return a
  }
  func join(_ s: String = ",") -> String where Element == String { joined(separator: s) }
}
/// Works something out the first time it's asked for, then keeps it.
func once<T>(_ f: @escaping () -> T) -> () -> T { var v: T?; return { if let v { return v }; let x = f(); v = x; return x } }
extension String { func replace(_ r: Rx, _ w: String) -> String { r.subFirst(self) { _ in w } }; func toLowerCase() -> String { lowercased() } }
