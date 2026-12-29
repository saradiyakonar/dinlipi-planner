@testable import Core
import CoreGraphics
import Foundation
// The last step of a painting: its edges frayed the way a dry brush does it, then the paper's grain over it all.
typealias Rand = () -> Double
func rand(_ seed: Double) -> Rand { rng(fmod(fmod(seed * 2654435761, 4294967296) + 4294967296, 4294967296)) }
private let lock = NSLock(); nonisolated(unsafe) private var hues: [String: (Double, Double, Double)] = [:]
private func hslOf(_ s: String) -> (Double, Double, Double) {
  lock.lock(); defer { lock.unlock() }; if let v = hues[s] { return v }; let c = Col(s), r = c.r / 255, g = c.g / 255, b = c.b / 255, hi = max(r, g, b), lo = min(r, g, b), l = (hi + lo) / 2, d = hi - lo, s1 = d == 0 ? 0 : d / (1 - abs(2 * l - 1))
  let h = d == 0 ? 0 : hi == r ? fmod((g - b) / d + 6, 6) : hi == g ? (b - r) / d + 2 : (r - g) / d + 4; let v = (h * 60, s1 * 100, l * 100); hues[s] = v; return v }
/// The same colour, a little lighter or darker (l), warmer or cooler (h), or see-through (a).
func tint(_ hex: String, _ l: Double = 0, _ h: Double = 0, _ a: Double = 1, _ s: Double = 0) -> Col { let (H, S, L) = hslOf(hex); func t(_ x: Double) -> Double { (x * 10).rounded() / 10 }; return Col.hsl(t(H + h), t(max(0, min(100, S + s))), t(max(0, min(100, L + l))), min(1, max(0, (a * 100).rounded() / 100))) }
/// The same colour, so much of the way to white, or to black when `l` is below nothing.
func tint2(_ hex: String, _ l: Double) -> String { mix(hex, l > 0 ? "#ffffff" : "#000000", abs(l) / 100) }
private let paper: Tile = { let r = rand(7), S = 256, raw = (0..<S * S).map { _ in Double(Float(r())) }; return Tile(greys(S) { i in let X = i % S, Y = i / S; func g(_ dx: Int, _ dy: Int) -> Double { raw[((Y + dy + S) % S) * S + (X + dx + S) % S] }; return (g(0, 0) * 2 + g(1, 0) + g(-1, 0) + g(0, 1) + g(0, -1)) / 6 * 255 }) }()
/// Smooth noise as the SVG standard sets it out, so a seed frays the same edges as before.
private struct Noise { var lat = [Int](repeating: 0, count: 514), gx = [[Float]](repeating: [Float](repeating: 0, count: 514), count: 2), gy = [[Float]](repeating: [Float](repeating: 0, count: 514), count: 2)
  init(_ seed: Int) { var s = seed <= 0 ? -(seed % 2147483646) + 1 : min(seed, 2147483646); func next() -> Int { let r = 16807 * (s % 127773) - 2836 * (s / 127773); s = r <= 0 ? r + 2147483647 : r; return s }
    for k in 0..<4 { for i in 0..<256 { lat[i] = i; let a = Double(next() % 512 - 256) / 256, b = Double(next() % 512 - 256) / 256, m = max(1e-12, (a * a + b * b).squareRoot()); if k < 2 { gx[k][i] = Float(a / m); gy[k][i] = Float(b / m) } } }
    for i in stride(from: 255, to: 0, by: -1) { let j = next() % 256; lat.swapAt(i, j) }; for i in 0..<258 { lat[256 + i] = lat[i]; for k in 0..<2 { gx[k][256 + i] = gx[k][i]; gy[k][256 + i] = gy[k][i] } } }
}
/// Bends the picture a little this way and that. Rows are shared out between the Mac's cores.
private func fray(_ p: Pic, _ k: Double, _ seed: Int) -> Pic {
  let out = Pic(Double(p.width), Double(p.height)), n = Noise(seed), f = Float((0.045 / k * 10000).rounded() / 10000), scale = Float((7 * k * 100).rounded() / 100), W = p.width, H = p.height, rs = p.bits.bytesPerRow / 4, rd = out.bits.bytesPerRow / 4
  nonisolated(unsafe) let src = p.bits.data!.assumingMemoryBound(to: UInt32.self), dst = out.bits.data!.assumingMemoryBound(to: UInt32.self)
  n.lat.withUnsafeBufferPointer { lat in n.gx[0].withUnsafeBufferPointer { gx0 in n.gy[0].withUnsafeBufferPointer { gy0 in n.gx[1].withUnsafeBufferPointer { gx1 in n.gy[1].withUnsafeBufferPointer { gy1 in
    nonisolated(unsafe) let lat = lat, gx0 = gx0, gy0 = gy0, gx1 = gx1, gy1 = gy1
    DispatchQueue.concurrentPerform(iterations: (H + 31) / 32) { part in for y in part * 32..<min(H, part * 32 + 32) { for x in 0..<W {
      var a: Float = 0, b: Float = 0, vx = Float(x) * f, vy = Float(y) * f, ratio: Float = 1
      for _ in 0..<3 { let tx = vx + 4096, ty = vy + 4096, ix = Int(tx), iy = Int(ty), bx0 = ix & 255, bx1 = (ix + 1) & 255, by0 = iy & 255, by1 = (iy + 1) & 255, rx0 = tx - Float(ix), rx1 = rx0 - 1, ry0 = ty - Float(iy), ry1 = ry0 - 1, i = lat[bx0], j = lat[bx1], b00 = lat[i + by0], b10 = lat[j + by0], b01 = lat[i + by1], b11 = lat[j + by1], sx = rx0 * rx0 * (3 - 2 * rx0), sy = ry0 * ry0 * (3 - 2 * ry0)
        let u0 = rx0 * gx0[b00] + ry0 * gy0[b00], v0 = rx1 * gx0[b10] + ry0 * gy0[b10], u1 = rx0 * gx0[b01] + ry1 * gy0[b01], v1 = rx1 * gx0[b11] + ry1 * gy0[b11], p0 = u0 + sx * (v0 - u0), p1 = u1 + sx * (v1 - u1); a += (p0 + sy * (p1 - p0)) / ratio
        let w0 = rx0 * gx1[b00] + ry0 * gy1[b00], z0 = rx1 * gx1[b10] + ry0 * gy1[b10], w1 = rx0 * gx1[b01] + ry1 * gy1[b01], z1 = rx1 * gx1[b11] + ry1 * gy1[b11], q0 = w0 + sx * (z0 - w0), q1 = w1 + sx * (z1 - w1); b += (q0 + sy * (q1 - q0)) / ratio; vx *= 2; vy *= 2; ratio *= 2 }
      let sx = x + Int((scale * a / 2).rounded(.toNearestOrAwayFromZero)), sy = y + Int((scale * b / 2).rounded(.toNearestOrAwayFromZero)); dst[y * rd + x] = sx >= 0 && sy >= 0 && sx < W && sy < H ? src[sy * rs + sx] : 0 } } } } } } } }
  return out }
func finish(_ src: Pic, _ k: Double, _ seed: Double, _ back: String) -> Pic {
  let w = Double(src.width), h = Double(src.height), out = Pic(w, h), x = out.c; x.fillStyle = back; x.fillRect(0, 0, w, h); x.drawImage(fray(src, k, Int(fmod(seed, 97))), 0, 0)
  x.save(); x.scale(k * 1.5, k * 1.5); x.fillStyle = paper; x.globalCompositeOperation = .softLight; x.globalAlpha = 0.36; x.fillRect(0, 0, w / (k * 1.5), h / (k * 1.5)); x.restore(); return out }
extension Brush {
  func within(_ p: Path2D, _ f: () -> Void) { c.save(); c.clip(p); f(); c.restore() }
  func fill(_ p: Path2D, _ col: Paint) { c.fillStyle = col; c.fill(p) }
  /// However a thing is turned, the light still comes from the top left of the picture.
  private func lit(_ dx: Double, _ dy: Double) -> (Double, Double) { let m = c.getTransform(), t = -atan2(m.b, m.a); return (dx * cos(t) - dy * sin(t), dx * sin(t) + dy * cos(t)) }
  /// Shade along one side.
  func shade(_ p: Path2D, _ col: String, _ x: Double, _ y: Double, _ a: Double = 0.35) { let (dx, dy) = lit(x, y); within(p) { let P = Path2D(); P.rect(-4000, -4000, 8000, 8000); P.addPath(p, CGAffineTransform(translationX: -dx, y: -dy)); c.fillStyle = tint(col, -16, -6, a); c.fill(P, "evenodd") } }
  /// A hard-edged shadow, the way it's done with paint.
  func drop(_ p: Path2D, _ x: Double, _ y: Double, _ a: Double = 0.24) { let (dx, dy) = lit(x, y); c.save(); c.translate(dx, dy); c.fillStyle = Col(30, 22, 30, a); c.fill(p); c.restore() }
}
