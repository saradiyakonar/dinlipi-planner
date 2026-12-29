@testable import Core
import CoreGraphics
import Foundation
// Colour, soft light and grain: the parts of the kit that touch pixels.
func clamp(_ x: Double, _ a: Double = 0, _ b: Double = 1) -> Double { x < a ? a : x > b ? b : x }
/// The same run of numbers for the same seed.
func rng(_ seed: Double) -> () -> Double { var a = UInt32(truncatingIfNeeded: Int(seed)); return { a = a &+ 0x6d2b79f5; var t = (a ^ (a >> 15)) &* (1 | a); t = (t &+ ((t ^ (t >> 7)) &* (61 | t))) ^ t; return Double(t ^ (t >> 14)) / 4294967296 } }
func hex(_ h: String) -> [Double] { let c = Col(h); return [c.r, c.g, c.b] }
func rgba(_ h: String, _ a: Double = 1) -> String { let c = Col(h); return "rgba(\(Int(c.r)),\(Int(c.g)),\(Int(c.b)),\(a))" }
private let digits = Array("0123456789abcdef".utf8)
func mix(_ a: String, _ b: String, _ t: Double) -> String { let x = Col(a), y = Col(b); var u: [UInt8] = [35]; for (p, q) in [(x.r, y.r), (x.g, y.g), (x.b, y.b)] { let v = max(0, min(255, Int((p + (q - p) * t + 0.5).rounded(.down)))); u.append(digits[v >> 4]); u.append(digits[v & 15]) }; return String(decoding: u, as: UTF8.self) }
/// One colour on the way through a gradient, at a place of its own.
struct Stop { let q: Double?, col: String }
func stop(_ q: Double?, _ c: String) -> Stop { Stop(q: q, col: c) }
extension Stop: ExpressibleByStringLiteral { init(stringLiteral s: String) { self.init(q: nil, col: s) } }
private func ramp(_ s: [Stop]) -> [(Double, Col)] { s.enumerated().map { ($1.q ?? Double($0) / Double(max(1, s.count - 1)), Col($1.col)) } }
func lg(_ c: C, _ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, _ s: String...) -> Gradient { Gradient(x0, y0, x1, y1, ramp(s.map { Stop(q: nil, col: $0) })) }
func lg(_ c: C, _ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, all s: [String]) -> Gradient { Gradient(x0, y0, x1, y1, ramp(s.map { Stop(q: nil, col: $0) })) }
func lg(_ c: C, _ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, _ s: Stop...) -> Gradient { Gradient(x0, y0, x1, y1, ramp(s)) }
func rg(_ c: C, _ x: Double, _ y: Double, _ r: Double, _ s: String...) -> Gradient { Gradient(x, y, 0, x, y, r, ramp(s.map { Stop(q: nil, col: $0) })) }
func rg(_ c: C, _ x: Double, _ y: Double, _ r: Double, all s: [String]) -> Gradient { Gradient(x, y, 0, x, y, r, ramp(s.map { Stop(q: nil, col: $0) })) }
func rg(_ c: C, _ x: Double, _ y: Double, _ r: Double, _ s: Stop...) -> Gradient { Gradient(x, y, 0, x, y, r, ramp(s)) }
func canvas(_ w: Double, _ h: Double) -> Pic { Pic(w, h) }
private var glows: [String: Pic] = [:]
/// Soft light, drawn from a kept picture so hundreds cost next to nothing.
func glow(_ c: C, _ x: Double, _ y: Double, _ r: Double, _ color: String, _ a: Double = 1, _ add: Bool = true) {
  if a <= 0.004 || r <= 0 { return }
  let s = glows[color] ?? { let s = Pic(128, 128); s.c.fillStyle = rg(s.c, 64, 64, 64, stop(0, rgba(color, 1)), stop(0.12, rgba(color, 0.72)), stop(0.32, rgba(color, 0.32)), stop(0.6, rgba(color, 0.09)), stop(1, rgba(color, 0))); s.c.fillRect(0, 0, 128, 128); glows[color] = s; return s }()
  let o = c.globalCompositeOperation, ga = c.globalAlpha; if add { c.globalCompositeOperation = .lighter }
  c.globalAlpha = ga * clamp(a); c.drawImage(s, x - r, y - r, r * 2, r * 2); c.globalAlpha = ga; c.globalCompositeOperation = o
}
/// A picture made straight from its pixels: one grey number each.
func greys(_ n: Int, _ f: (Int) -> Double) -> CGImage { var px = [UInt8](); px.reserveCapacity(n * n * 4); for i in 0..<n * n { let v = UInt8(max(0, min(255, f(i).rounded(.toNearestOrEven)))); px.append(contentsOf: [v, v, v, 255]) }; return CGImage(width: n, height: n, bitsPerComponent: 8, bitsPerPixel: 32, bytesPerRow: n * 4, space: srgb, bitmapInfo: CGBitmapInfo(rawValue: CGImageAlphaInfo.noneSkipLast.rawValue), provider: CGDataProvider(data: Data(px) as CFData)!, decode: nil, shouldInterpolate: false, intent: .defaultIntent)! }
private let grainTile: Tile = { let r = rng(9); return Tile(greys(256) { _ in r() * 255 }) }()
func grain(_ c: C, _ w: Double, _ h: Double, _ a: Double = 0.05) { c.save(); c.globalAlpha = a; c.globalCompositeOperation = .overlay; c.fillStyle = grainTile; c.fillRect(-60, -60, w + 120, h + 120); c.restore() }
