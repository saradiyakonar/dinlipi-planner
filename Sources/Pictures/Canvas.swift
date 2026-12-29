import CoreGraphics
import CoreText
import Foundation
// A canvas with the same few commands the scenes were first drawn with, on top of Core Graphics. The top left is 0, 0 and y goes down.
/// A colour, written the way it's written everywhere else in the planner: "#ff9a3a" or "rgba(40,10,30,.28)".
struct Col: Hashable, ExpressibleByStringLiteral, Paint { var r: Double, g: Double, b: Double, a = 1.0
  init(_ r: Double, _ g: Double, _ b: Double, _ a: Double = 1) { self.r = r; self.g = g; self.b = b; self.a = a }
  init(stringLiteral s: String) { self.init(s) }
  private static var known: [String: Col] = [:]
  /// The same few colours are asked for on every frame, so what they mean is kept.
  static func of(_ s: String) -> Col { if pthread_main_np() == 0 { return Col(s) }; if let c = known[s] { return c }; let c = Col(s); if known.count > 4000 { known = [:] }; known[s] = c; return c }
  init(_ s: String) {
    let u = Array(s.utf8); if u.first == 35 { func h(_ i: Int) -> Double { let c = u[i]; return Double(c <= 57 ? c - 48 : (c | 32) - 87) }; if u.count < 7 { self.init(h(1) * 17, h(2) * 17, h(3) * 17); return }; self.init(h(1) * 16 + h(2), h(3) * 16 + h(4), h(5) * 16 + h(6), u.count > 8 ? (h(7) * 16 + h(8)) / 255 : 1); return }
    if s == "transparent" { self.init(0, 0, 0, 0); return }
    let n = s.split { !"0123456789.-".contains($0) }.compactMap { Double($0) }; precondition(s.hasPrefix("rgb") && n.count > 2, "not a colour: \(s)"); self.init(n[0], n[1], n[2], n.count > 3 ? n[3] : 1) }
  func a(_ x: Double) -> Col { Col(r, g, b, x) }
  var cg: CGColor { CGColor(colorSpace: srgb, components: [r / 255, g / 255, b / 255, a])! }
  static func hsl(_ h: Double, _ s: Double, _ l: Double, _ a: Double) -> Col { let s = s / 100, l = l / 100, k = s * min(l, 1 - l); func f(_ n: Double) -> Double { let q = (n + h / 30).truncatingRemainder(dividingBy: 12), m = q < 0 ? q + 12 : q; return 255 * (l - k * max(-1, min(m - 3, 9 - m, 1))) }; return Col(f(0), f(8), f(4), a) }
}
let srgb = CGColorSpace(name: CGColorSpace.sRGB)!
/// What a shape can be filled with.
protocol Paint {}
extension String: Paint {}
final class Gradient: Paint { let from: CGPoint, to: CGPoint, r0: Double, r1: Double, radial: Bool; private var stops: [(Double, Col)]
  init(_ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double, _ s: [(Double, Col)] = []) { from = CGPoint(x: x0, y: y0); to = CGPoint(x: x1, y: y1); r0 = 0; r1 = 0; radial = false; stops = s }
  init(_ x0: Double, _ y0: Double, _ r0: Double, _ x1: Double, _ y1: Double, _ r1: Double, _ s: [(Double, Col)] = []) { from = CGPoint(x: x0, y: y0); to = CGPoint(x: x1, y: y1); self.r0 = max(0, r0); self.r1 = max(0, r1); radial = true; stops = s }
  func addColorStop(_ q: Double, _ c: String) { stops.append((q, Col.of(c))); made = nil }
  private var made: CGGradient?
  var cg: CGGradient { if let m = made { return m }; let l = stops.count == 1 ? stops + stops : stops; let m = CGGradient(colorSpace: srgb, colorComponents: l.flatMap { [$0.1.r / 255, $0.1.g / 255, $0.1.b / 255, $0.1.a] }, locations: l.map { CGFloat($0.0) }, count: l.count)!; made = m; return m }
}
/// A tile repeated in both directions.
final class Tile: Paint { let img: CGImage, scale: Double; init(_ i: CGImage, _ s: Double = 1) { img = i; scale = s } }
enum Mode { case over, lighter, overlay, atop, softLight, out, multiply, screen
  var cg: CGBlendMode { switch self { case .over: .normal; case .lighter: .plusLighter; case .overlay: .overlay; case .atop: .sourceAtop; case .softLight: .softLight; case .out: .destinationOut; case .multiply: .multiply; case .screen: .screen } } }
/// A path that can be kept and used again.
final class Path2D { let p = CGMutablePath()
  func moveTo(_ x: Double, _ y: Double) { p.move(to: CGPoint(x: x, y: y)) }
  func lineTo(_ x: Double, _ y: Double) { let q = CGPoint(x: x, y: y); if p.isEmpty { p.move(to: q) } else { p.addLine(to: q) } }
  func bezierCurveTo(_ a: Double, _ b: Double, _ c: Double, _ d: Double, _ x: Double, _ y: Double) { p.addCurve(to: CGPoint(x: x, y: y), control1: CGPoint(x: a, y: b), control2: CGPoint(x: c, y: d)) }
  func quadraticCurveTo(_ a: Double, _ b: Double, _ x: Double, _ y: Double) { p.addQuadCurve(to: CGPoint(x: x, y: y), control: CGPoint(x: a, y: b)) }
  func rect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) { p.addRect(CGRect(x: x, y: y, width: w, height: h)) }
  func arc(_ x: Double, _ y: Double, _ r: Double, _ a: Double, _ b: Double, _ back: Bool = false) { p.addArc(center: CGPoint(x: x, y: y), radius: max(0, r), startAngle: a, endAngle: b, clockwise: back) }
  func addPath(_ q: Path2D, _ t: CGAffineTransform = .identity) { p.addPath(q.p, transform: t) }
  func closePath() { p.closeSubpath() }
}
final class C { let cg: CGContext, base: CGAffineTransform; private var m = CGAffineTransform.identity, plain = true, path = CGMutablePath(), stack: [Kept] = [], now = Kept()
  private struct Kept { var m = CGAffineTransform.identity, fill: Paint = Col(0, 0, 0), stroke: Paint = Col(0, 0, 0), width = 1.0, cap = "butt", join = "miter", alpha = 1.0, mode = Mode.over, dash: [Double] = [], shift = 0.0, shade = Shade() }
  /// `flip` for a bitmap, whose y goes up. A view's own context already has y going down.
  init(_ c: CGContext) { cg = c; base = c.ctm; c.setLineWidth(1); c.interpolationQuality = .medium }
  // ── State ──
  var fillStyle: Paint { get { now.fill } set { now.fill = (newValue as? String).map(Col.of) ?? newValue; if let c = now.fill as? Col { cg.setFillColor(c.cg) } } }
  var strokeStyle: Paint { get { now.stroke } set { now.stroke = (newValue as? String).map(Col.of) ?? newValue; if let c = now.stroke as? Col { cg.setStrokeColor(c.cg) } } }
  var globalAlpha: Double { get { now.alpha } set { if newValue.isFinite && newValue >= 0 && newValue <= 1 { now.alpha = newValue; cg.setAlpha(newValue) } } }
  var globalCompositeOperation: Mode { get { now.mode } set { now.mode = newValue; cg.setBlendMode(newValue.cg) } }
  var lineWidth: Double { get { now.width } set { if newValue > 0 && newValue.isFinite { now.width = newValue; cg.setLineWidth(newValue) } } }
  var lineCap: String { get { now.cap } set { now.cap = newValue; cg.setLineCap(newValue == "round" ? .round : newValue == "square" ? .square : .butt) } }
  var lineJoin: String { get { now.join } set { now.join = newValue; cg.setLineJoin(newValue == "round" ? .round : newValue == "bevel" ? .bevel : .miter) } }
  var lineDashOffset: Double { get { now.shift } set { now.shift = newValue; setLineDash(now.dash) } }
  func setLineDash(_ d: [Double]) { let l = d.count % 2 == 1 ? d + d : d; now.dash = l; cg.setLineDash(phase: now.shift, lengths: l.map { CGFloat($0) }) }
  func save() { now.m = m; stack.append(now); cg.saveGState() }
  func restore() { guard let k = stack.popLast() else { return }; cg.restoreGState(); now = k; m = k.m; plain = m.isIdentity }
  private func turn(_ t: CGAffineTransform) { m = t.concatenating(m); plain = m.isIdentity; if t.a * t.d - t.b * t.c != 0 { cg.concatenate(t) } }
  func translate(_ x: Double, _ y: Double) { turn(CGAffineTransform(translationX: x, y: y)) }
  func scale(_ x: Double, _ y: Double) { turn(CGAffineTransform(scaleX: x, y: y)) }
  func rotate(_ a: Double) { turn(CGAffineTransform(rotationAngle: a)) }
  var font = "10px sans-serif", textAlign = "left", textBaseline = "alphabetic"
  /// A shadow falls the same way whichever way the canvas is turned.
  struct Shade { var col = "transparent", blur = 0.0, x = 0.0, y = 0.0 }
  var shadowColor: String { get { now.shade.col } set { now.shade.col = newValue; shadow() } }
  var shadowBlur: Double { get { now.shade.blur } set { now.shade.blur = newValue; shadow() } }
  var shadowOffsetX: Double { get { now.shade.x } set { now.shade.x = newValue; shadow() } }
  var shadowOffsetY: Double { get { now.shade.y } set { now.shade.y = newValue; shadow() } }
  private func shadow() { let q = now.shade, k = Col.of(q.col); if k.a == 0 || (q.blur == 0 && q.x == 0 && q.y == 0) { cg.setShadow(offset: .zero, blur: 0, color: nil) } else { cg.setShadow(offset: CGSize(width: q.x, height: -q.y), blur: q.blur, color: k.cg) } }
  func createRadialGradient(_ x0: Double, _ y0: Double, _ r0: Double, _ x1: Double, _ y1: Double, _ r1: Double) -> Gradient { Gradient(x0, y0, r0, x1, y1, r1) }
  func createLinearGradient(_ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double) -> Gradient { Gradient(x0, y0, x1, y1) }
  func getTransform() -> CGAffineTransform { m }
  /// Something squashed flat isn't drawn at all.
  private var flat: Bool { abs(m.a * m.d - m.b * m.c) < 1e-12 }
  // ── Paths: points land where the canvas is at that moment ──
  private func pt(_ x: Double, _ y: Double) -> CGPoint { let p = CGPoint(x: x, y: y); return plain ? p : p.applying(m) }
  func beginPath() { path = CGMutablePath() }
  func moveTo(_ x: Double, _ y: Double) { path.move(to: pt(x, y)) }
  func lineTo(_ x: Double, _ y: Double) { let q = pt(x, y); if path.isEmpty { path.move(to: q) } else { path.addLine(to: q) } }
  func quadraticCurveTo(_ a: Double, _ b: Double, _ x: Double, _ y: Double) { let k = pt(a, b); if path.isEmpty { path.move(to: k) }; path.addQuadCurve(to: pt(x, y), control: k) }
  func bezierCurveTo(_ a: Double, _ b: Double, _ c: Double, _ d: Double, _ x: Double, _ y: Double) { let k = pt(a, b); if path.isEmpty { path.move(to: k) }; path.addCurve(to: pt(x, y), control1: k, control2: pt(c, d)) }
  func closePath() { if !path.isEmpty { path.closeSubpath() } }
  func rect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) { path.addRect(CGRect(x: x, y: y, width: w, height: h), transform: m) }
  func arc(_ x: Double, _ y: Double, _ r: Double, _ a: Double, _ b: Double, _ back: Bool = false) { ellipse(x, y, r, r, 0, a, b, back) }
  func ellipse(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ rot: Double, _ a: Double, _ b: Double, _ back: Bool = false) {
    let rx = max(0, rx), ry = max(0, ry), full = back ? a - b >= TAU - 1e-9 : b - a >= TAU - 1e-9
    // A whole circle is a closed shape of its own, but only when nothing is joined on to it.
    if full && path.isEmpty && rot == 0 && a == 0 { path.addEllipse(in: CGRect(x: x - rx, y: y - ry, width: rx * 2, height: ry * 2), transform: m); return }
    var t = CGAffineTransform(translationX: x, y: y); if rot != 0 { t = t.rotated(by: rot) }; if rx != ry || rx == 0 { t = t.scaledBy(x: rx, y: ry); path.addArc(center: .zero, radius: 1, startAngle: a, endAngle: full ? a + (back ? -TAU : TAU) : b, clockwise: back, transform: t.concatenating(m)) } else { path.addArc(center: .zero, radius: rx, startAngle: a, endAngle: full ? a + (back ? -TAU : TAU) : b, clockwise: back, transform: t.concatenating(m)) } }
  func roundRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double) { roundRect(x, y, w, h, [r, r, r, r]) }
  func roundRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ rs: [Double]) {
    let r = rs.count == 1 ? [rs[0], rs[0], rs[0], rs[0]] : rs.count == 2 ? [rs[0], rs[1], rs[0], rs[1]] : rs, k = min(1, abs(w) / max(1e-9, r[0] + r[1], r[3] + r[2]), abs(h) / max(1e-9, r[0] + r[3], r[1] + r[2])), q = r.map { max(0, $0 * k) }, p = CGMutablePath(), e = 0.4477152
    p.move(to: CGPoint(x: x + q[0], y: y)); p.addLine(to: CGPoint(x: x + w - q[1], y: y)); p.addCurve(to: CGPoint(x: x + w, y: y + q[1]), control1: CGPoint(x: x + w - q[1] * e, y: y), control2: CGPoint(x: x + w, y: y + q[1] * e)); p.addLine(to: CGPoint(x: x + w, y: y + h - q[2])); p.addCurve(to: CGPoint(x: x + w - q[2], y: y + h), control1: CGPoint(x: x + w, y: y + h - q[2] * e), control2: CGPoint(x: x + w - q[2] * e, y: y + h))
    p.addLine(to: CGPoint(x: x + q[3], y: y + h)); p.addCurve(to: CGPoint(x: x, y: y + h - q[3]), control1: CGPoint(x: x + q[3] * e, y: y + h), control2: CGPoint(x: x, y: y + h - q[3] * e)); p.addLine(to: CGPoint(x: x, y: y + q[0])); p.addCurve(to: CGPoint(x: x + q[0], y: y), control1: CGPoint(x: x, y: y + q[0] * e), control2: CGPoint(x: x + q[0] * e, y: y)); p.closeSubpath(); path.addPath(p, transform: m) }
  // ── Painting ──
  /// Puts a path into the context without the present turn and scale, which its points already have.
  private func put(_ p: CGPath) { if plain { cg.addPath(p) } else { cg.saveGState(); cg.concatenate(m.inverted()); cg.addPath(p); cg.restoreGState() } }
  private func pour(_ f: Paint) {
    if let g = f as? Gradient { if g.radial { cg.drawRadialGradient(g.cg, startCenter: g.from, startRadius: g.r0, endCenter: g.to, endRadius: g.r1, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]) } else { cg.drawLinearGradient(g.cg, start: g.from, end: g.to, options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]) } }
    else if let t = f as? Tile { let w = Double(t.img.width) * t.scale, h = Double(t.img.height) * t.scale; cg.interpolationQuality = t.scale == 1 ? .none : .medium; cg.draw(t.img, in: CGRect(x: 0, y: 0, width: w, height: h), byTiling: true) } }
  private func paint(_ even: Bool) { if now.fill is Col { cg.fillPath(using: even ? .evenOdd : .winding) } else { cg.saveGState(); cg.clip(using: even ? .evenOdd : .winding); pour(now.fill); cg.restoreGState() } }
  func fill(_ rule: String = "nonzero") { if flat || path.isEmpty { return }; put(path); paint(rule == "evenodd") }
  func fill(_ p: Path2D, _ rule: String = "nonzero") { if flat || p.p.isEmpty { return }; cg.addPath(p.p); paint(rule == "evenodd") }
  private func line() { if now.stroke is Col { cg.strokePath() } else { cg.saveGState(); cg.replacePathWithStrokedPath(); cg.clip(); pour(now.stroke); cg.restoreGState() } }
  func stroke() { if flat || path.isEmpty { return }; put(path); line() }
  func stroke(_ p: Path2D) { if flat || p.p.isEmpty { return }; cg.addPath(p.p); line() }
  func clip(_ rule: String = "nonzero") { if path.isEmpty { cg.clip(to: CGRect.zero); return }; put(path); cg.clip(using: rule == "evenodd" ? .evenOdd : .winding) }
  func clip(_ p: Path2D) { if p.p.isEmpty { cg.clip(to: CGRect.zero); return }; cg.addPath(p.p); cg.clip() }
  func fillRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) { if flat { return }; let r = CGRect(x: x, y: y, width: w, height: h); if now.fill is Col { cg.fill(r) } else { cg.saveGState(); cg.clip(to: r); pour(now.fill); cg.restoreGState() } }
  func strokeRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) { if flat { return }; cg.addRect(CGRect(x: x, y: y, width: w, height: h)); line() }
  func clearRect(_ x: Double, _ y: Double, _ w: Double, _ h: Double) { cg.clear(CGRect(x: x, y: y, width: w, height: h)) }
  func drawImage(_ i: Pic, _ x: Double, _ y: Double) { drawImage(i, x, y, Double(i.width), Double(i.height)) }
  func drawImage(_ i: Pic, _ x: Double, _ y: Double, _ w: Double, _ h: Double) { guard !flat, let g = i.image, w > 0, h > 0 else { return }; cg.saveGState(); cg.translateBy(x: x, y: y + h); cg.scaleBy(x: 1, y: -1); cg.draw(g, in: CGRect(x: 0, y: 0, width: w, height: h)); cg.restoreGState() }
}
/// A picture in memory that can be drawn on, and then drawn with.
final class Pic { let width: Int, height: Int, bits: CGContext; private var made: CGImage?; private(set) lazy var c: C = C(bits)
  init(_ w: Double, _ h: Double, opaque: Bool = false) { width = max(1, Int(w.rounded(.up))); height = max(1, Int(h.rounded(.up))); bits = CGContext(data: nil, width: width, height: height, bitsPerComponent: 8, bytesPerRow: 0, space: srgb, bitmapInfo: (opaque ? CGImageAlphaInfo.noneSkipFirst : .premultipliedFirst).rawValue | CGBitmapInfo.byteOrder32Little.rawValue)!; bits.translateBy(x: 0, y: CGFloat(height)); bits.scaleBy(x: 1, y: -1) }
  /// The picture as it is now. Asking again after more drawing needs `done()` first.
  var image: CGImage? { if let m = made { return m }; made = bits.makeImage(); return made }
  func done() { made = nil }
}
let TAU = Double.pi * 2
