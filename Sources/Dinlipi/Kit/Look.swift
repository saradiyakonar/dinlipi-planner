import SwiftUI
@testable import Core
@testable import Links
@testable import Pictures
typealias Gradient = SwiftUI.Gradient
typealias Path = SwiftUI.Path
/// A colour by lightness, strength and hue, the way the whole look is written down.
func ok(_ l: Double, _ c: Double, _ h: Double, _ a: Double = 1) -> Color {
  let r = h * .pi / 180, A = c * cos(r), B = c * sin(r), L = l + 0.3963377774 * A + 0.2158037573 * B, M = l - 0.1055613458 * A - 0.0638541728 * B, S = l - 0.0894841775 * A - 1.291485548 * B, x = L * L * L, y = M * M * M, z = S * S * S
  func g(_ v: Double) -> CGFloat { let a = abs(v), o = a <= 0.0031308 ? 12.92 * a : 1.055 * pow(a, 1 / 2.4) - 0.055; return v < 0 ? -o : o }
  let R = 4.0767416621 * x - 3.3077115913 * y + 0.2309699292 * z, G = -1.2684380046 * x + 2.6097574011 * y - 0.3413193965 * z, U = -0.0041960863 * x - 0.7034186147 * y + 1.707614701 * z
  return Color(nsColor: NSColor(colorSpace: .extendedSRGB, components: [g(R), g(G), g(U), CGFloat(a)], count: 4))
}
/// The colours of the moment. They follow the day's place, and the light follows the sun.
@Observable final class Look {
  var h = 300.0; var a = 340.0; var dark = false; var calm = false; var w = 1440.0; var tall = 920.0
  /// From the theme: how strong the paper and the accent are, how round things are, how titles are written, and whether dark is truly black.
  var k = 1.0; var j = 1.0; var r = 1.0; var voice = Voice.serif; var black = false
  private func d(_ l: (Double, Double), _ k: (Double, Double), _ hue: Double? = nil) -> Color { let q = dark ? k : l; return ok(q.0, q.1 * (hue == nil ? self.k : hue == a ? j : 1), hue ?? h) }
  var bg: Color { d((0.955, 0.018), black ? (0, 0) : (0.205, 0.035)) }; var card: Color { d((0.99, 0.006), black ? (0.17, 0.016) : (0.258, 0.042)) }; var well: Color { d((0.958, 0.014), black ? (0.225, 0.02) : (0.222, 0.038)) }; var line: Color { d((0.89, 0.02), black ? (0.29, 0.025) : (0.345, 0.045)) }; var line2: Color { d((0.8, 0.03), (0.45, 0.05)) }
  var ink: Color { d((0.27, 0.045), (0.955, 0.014)) }; var ink2: Color { d((0.45, 0.04), (0.795, 0.03)) }; var ink3: Color { d((0.5, 0.035), (0.74, 0.035)) }
  var acc: Color { d((0.5, 0.15), (0.82, 0.105), a) }; var accHov: Color { d((0.472, 0.137), (0.836, 0.094), a) }; var accInk: Color { d((0.99, 0.01), (0.22, 0.05), a) }; var accSoft: Color { d((0.93, 0.045), (0.35, 0.07), a) }; var accText: Color { d((0.44, 0.14), (0.86, 0.085), a) }
  var good: Color { d((0.46, 0.1), (0.82, 0.1), 155) }; var bad: Color { d((0.5, 0.17), (0.79, 0.12), 25) }
  /// Four strengths of any hue: a wash, a fill, the full colour, and words on top.
  func tl(_ c: Double, _ k: Double = 1) -> Color { ok(dark ? 0.315 : 0.95, (dark ? 0.04 : 0.035) * k, c) }
  func fl(_ c: Double, _ k: Double = 1) -> Color { ok(dark ? 0.47 : 0.85, (dark ? 0.09 : 0.085) * k, c) }
  func dl(_ c: Double, _ a: Double = 1) -> Color { ok(dark ? 0.72 : 0.55, dark ? 0.13 : 0.14, c, a) }
  func xl(_ c: Double, _ k: Double? = nil) -> Color { ok(dark ? 0.9 : 0.4, k ?? (dark ? 0.05 : 0.1), c) }
}
let T = Look()
/// The app's own easing, and its two springs.
extension Animation {
  static func out(_ d: Double) -> Animation { .timingCurve(0.22, 0.8, 0.24, 1, duration: d) }
  static let snap = Animation.interpolatingSpring(stiffness: 420, damping: 34)
  static let bounce = Animation.spring(response: 0.36, dampingFraction: 0.5)
}
/// Changes something with movement, or at once when motion is reduced.
func moving(_ a: Animation = .snap, _ f: () -> Void) { if T.calm { var t = Transaction(); t.disablesAnimations = true; withTransaction(t, f) } else { withAnimation(a, f) } }
/// One soft shadow. `spread` pulls it in under the thing that casts it.
struct Shade { var col: Color, blur: Double, y: Double, spread: Double = 0 }
extension Look {
  var shade: [Shade] { dark ? [Shade(col: .black.opacity(0.16), blur: 1, y: 1), Shade(col: .black.opacity(0.6), blur: 30, y: 14, spread: 18)] : [Shade(col: ok(0.4, 0.06, h, 0.05), blur: 1, y: 1), Shade(col: ok(0.36, 0.08, h, 0.26), blur: 26, y: 10, spread: 14)] }
  var lift: [Shade] { dark ? [Shade(col: .black.opacity(0.24), blur: 6, y: 2), Shade(col: .black.opacity(0.75), blur: 70, y: 30, spread: 20)] : [Shade(col: ok(0.3, 0.06, h, 0.08), blur: 4, y: 2), Shade(col: ok(0.26, 0.08, h, 0.42), blur: 60, y: 24, spread: 18)] }
}
struct Plate_<S: InsettableShape, F: ShapeStyle>: View { let shape: S, fill: F, shades: [Shade]
  var body: some View { ZStack { ForEach(shades.indices, id: \.self) { i in let q = shades[i]; shape.inset(by: q.spread).fill(T.card).shadow(color: q.col, radius: q.blur / 2, y: q.y).mask { shape.inset(by: -120).overlay { shape.inset(by: 1).blendMode(.destinationOut) }.compositingGroup() } }; shape.fill(fill) }.accessibilityHidden(true).allowsHitTesting(false) }
}
/// Puts words in the middle of their line. Left alone, a Mac sets them down by the size of the letters, which is too low for the serif and too high for the rest.
/// A key to press, in the middle of a sentence: it gets a little box.
struct Key_: TextAttribute { let fill: Color }
private struct Sit: TextRenderer { let dy: Double, room: Double; func draw(layout: Text.Layout, in c: inout GraphicsContext) { c.translateBy(x: 0, y: dy); for l in layout { for r in l { if let k = r[Key_.self] { let b = r.typographicBounds; c.fill(Path(roundedRect: CGRect(x: b.origin.x - 1.5, y: b.origin.y - 12.6, width: b.width + 3, height: 16.5), cornerRadius: 5), with: .color(k.fill)) } }; c.draw(l) } }; /* Room above and below only: any at the sides and long lines run past their edge. */ var displayPadding: EdgeInsets { EdgeInsets(top: room, leading: 0, bottom: room, trailing: 0) } }
extension View {
  /// Words can move themselves down a little, but not up, so titles are shifted whole. Drawing every word with `Sit` instead made macOS stop for a quarter of a second as pages opened.
  @ViewBuilder fileprivate func seat(_ dy: Double) -> some View { if dy >= 0 { baselineOffset(-dy) } else { baselineOffset(0).offset(y: dy) } }
  fileprivate func sat(_ dy: Double) -> some View { seat(dy).alignmentGuide(.firstTextBaseline) { $0[.firstTextBaseline] + dy }.alignmentGuide(.lastTextBaseline) { $0[.lastTextBaseline] + dy } }
  /// For words with keys to press among them.
  func keyed() -> some View { textRenderer(Sit(dy: 0, room: 4)) }
  func plate<F: ShapeStyle>(_ r: Double, _ fill: F, _ s: [Shade] = []) -> some View { background { if s.isEmpty { RoundedRectangle(cornerRadius: r).fill(fill) } else { Plate_(shape: RoundedRectangle(cornerRadius: r), fill: fill, shades: s) } } }
  /// Inter, at a size, a weight and a line height.
  func t(_ size: Double = 14, _ w: Double = 450, lh: Double = 1.5, tab: Bool = false) -> some View { font(Font(Letters.sans(size, w, tab: tab))).kerning(0).lineHeight(.exact(points: size * lh)).sat(size * (lh / 2 + 0.36377 - 1)) }
  func sm(_ w: Double = 450, tab: Bool = false) -> some View { t(12.5, w, lh: 1.45, tab: tab) }
  func num(_ size: Double = 14, _ w: Double = 450, lh: Double = 1.5) -> some View { t(size, w, lh: lh, tab: true) }
  /// For titles and anything with a voice: Instrument Serif, unless another has been picked.
  func s(_ size: Double, lh: Double = 1.2, italic: Bool = false) -> some View { font(Font(T.voice.font(size, italic))).kerning(-0.012 * size).lineHeight(.exact(points: size * lh)).sat(size * (lh / 2 + (T.voice.mid - 1) * T.voice.k)) }
  func fg(_ c: Color) -> some View { foregroundStyle(c) }
  func grow(_ a: Alignment = .leading) -> some View { frame(maxWidth: .infinity, alignment: a) }
  func fillUp(_ a: Alignment = .topLeading) -> some View { frame(maxWidth: .infinity, maxHeight: .infinity, alignment: a) }
  func one() -> some View { lineLimit(1).truncationMode(.tail).allowsTightening(false) }
  /// Grey words in an empty box. The Mac's own ignore the colour they're given, so these are drawn here.
  func hint(_ s: String, _ empty: Bool, _ c: Color = T.ink3, _ a: Alignment = .leading) -> some View { background(alignment: a) { if empty { Text(s).one().foregroundStyle(c).allowsHitTesting(false).accessibilityHidden(true) } } }
  func wraps() -> some View { fixedSize(horizontal: false, vertical: true) }
  func round(_ r: Double) -> some View { clipShape(RoundedRectangle(cornerRadius: r)) }
  func ring(_ r: Double, _ c: Color, _ w: Double) -> some View { overlay { RoundedRectangle(cornerRadius: r).strokeBorder(c, lineWidth: w).allowsHitTesting(false) } }
  /// Its name for VoiceOver, and the small note when the pointer rests on it.
  func say(_ l: String, tip: String? = nil) -> some View { accessibilityLabel(l).help(tip ?? l) }
  @ViewBuilder func when<V: View>(_ c: Bool, @ViewBuilder _ f: (Self) -> V) -> some View { if c { f(self) } else { self } }
  func rule(_ on: Bool = true) -> some View { overlay(alignment: .top) { if on { Rectangle().fill(T.line).frame(height: 1) } } }
}
/// The same, for words themselves. The room they're drawn in reaches above and below their line, and without this it would catch clicks meant for what's there.
extension Text {
  func t(_ size: Double = 14, _ w: Double = 450, lh: Double = 1.5, tab: Bool = false) -> some View { font(Font(Letters.sans(size, w, tab: tab))).kerning(0).lineHeight(.exact(points: size * lh)).sat(size * (lh / 2 + 0.36377 - 1)).contentShape(Rectangle()) }
  func sm(_ w: Double = 450, tab: Bool = false) -> some View { t(12.5, w, lh: 1.45, tab: tab) }
  func num(_ size: Double = 14, _ w: Double = 450, lh: Double = 1.5) -> some View { t(size, w, lh: lh, tab: true) }
  func s(_ size: Double, lh: Double = 1.2, italic: Bool = false) -> some View { font(Font(T.voice.font(size, italic))).kerning(-0.012 * size).lineHeight(.exact(points: size * lh)).sat(size * (lh / 2 + (T.voice.mid - 1) * T.voice.k)).contentShape(Rectangle()) }
}
// ── Icons and little drawings ──
/// Reads the short way of writing a path: M, L, H, V, C, S, Q, T, A and Z, big or small.
func svg(_ d: String) -> Path { svgMemo(d) }
private let svgMemo = Memo<String, Path> { d in
  var p = Path(), i = d.utf8.startIndex; let u = d.utf8; var at = CGPoint.zero, start = CGPoint.zero, last = CGPoint.zero, was: Character = " "
  func skip() { while i < u.endIndex, u[i] == 32 || u[i] == 44 || u[i] == 10 || u[i] == 9 { i = u.index(after: i) } }
  func more() -> Bool { skip(); guard i < u.endIndex else { return false }; let c = u[i]; return (c >= 48 && c <= 57) || c == 45 || c == 43 || c == 46 }
  func n() -> Double { skip(); let s = i; var dot = false, e = false; if i < u.endIndex, u[i] == 45 || u[i] == 43 { i = u.index(after: i) }
    while i < u.endIndex { let c = u[i]; if c >= 48 && c <= 57 {} else if c == 46 && !dot && !e { dot = true } else if (c == 101 || c == 69) && !e { e = true; let k = u.index(after: i); if k < u.endIndex, u[k] == 45 || u[k] == 43 { i = k } } else { break }; i = u.index(after: i) }; return Double(d[s..<i]) ?? 0 }
  func bit() -> Bool { skip(); let c = u[i]; i = u.index(after: i); return c == 49 }
  while true { skip(); guard i < u.endIndex else { break }; let cmd = Character(UnicodeScalar(u[i])); i = u.index(after: i); let rel = cmd.isLowercase; var k = Character(cmd.uppercased())
    if k == "Z" { p.closeSubpath(); at = start; was = "Z"; continue }
    repeat { let o = rel ? at : .zero; func pt() -> CGPoint { let x = n(), y = n(); return CGPoint(x: o.x + x, y: o.y + y) }
      switch k {
      case "M": at = pt(); start = at; p.move(to: at); k = "L"; was = "M"; continue
      case "L": at = pt(); p.addLine(to: at)
      case "H": at.x = o.x + n(); p.addLine(to: at)
      case "V": at.y = o.y + n(); p.addLine(to: at)
      case "C": let a = pt(), b = pt(); at = pt(); p.addCurve(to: at, control1: a, control2: b); last = b
      case "S": let a = was == "C" || was == "S" ? CGPoint(x: 2 * at.x - last.x, y: 2 * at.y - last.y) : at, b = pt(); at = pt(); p.addCurve(to: at, control1: a, control2: b); last = b
      case "Q": let a = pt(); at = pt(); p.addQuadCurve(to: at, control: a); last = a
      case "T": let a = was == "Q" || was == "T" ? CGPoint(x: 2 * at.x - last.x, y: 2 * at.y - last.y) : at; at = pt(); p.addQuadCurve(to: at, control: a); last = a
      case "A": let rx = abs(n()), ry = abs(n()), rot = n() * .pi / 180, big = bit(), sweep = bit(), to = pt(); arcTo(&p, at, to, rx, ry, rot, big, sweep); at = to
      default: return p }
      was = k } while more() }
  return p
}
private func arcTo(_ p: inout Path, _ a: CGPoint, _ b: CGPoint, _ rx0: Double, _ ry0: Double, _ rot: Double, _ big: Bool, _ sweep: Bool) {
  if a == b { return }; if rx0 == 0 || ry0 == 0 { p.addLine(to: b); return }
  let dx = (a.x - b.x) / 2, dy = (a.y - b.y) / 2, x = cos(rot) * dx + sin(rot) * dy, y = -sin(rot) * dx + cos(rot) * dy, over = x * x / (rx0 * rx0) + y * y / (ry0 * ry0), k = over > 1 ? sqrt(over) : 1, rx = rx0 * k, ry = ry0 * k
  let q = max(0, (rx * rx * ry * ry - rx * rx * y * y - ry * ry * x * x) / (rx * rx * y * y + ry * ry * x * x)), m = (big == sweep ? -1 : 1) * sqrt(q), cx1 = m * rx * y / ry, cy1 = -m * ry * x / rx, cx = cos(rot) * cx1 - sin(rot) * cy1 + (a.x + b.x) / 2, cy = sin(rot) * cx1 + cos(rot) * cy1 + (a.y + b.y) / 2
  let t1 = atan2((y - cy1) / ry, (x - cx1) / rx), t2 = atan2((-y - cy1) / ry, (-x - cx1) / rx); var d = t2 - t1; if sweep && d < 0 { d += 2 * .pi } else if !sweep && d > 0 { d -= 2 * .pi }
  p.addRelativeArc(center: .zero, radius: 1, startAngle: .radians(t1), delta: .radians(d), transform: CGAffineTransform(scaleX: rx, y: ry).concatenating(CGAffineTransform(rotationAngle: rot)).concatenating(CGAffineTransform(translationX: cx, y: cy)))
}
struct Icon: View { let n: String; var size = 18.0, w = 1.9, fill = false; init(_ n: String, _ size: Double = 18, w: Double = 1.9, fill: Bool = false) { self.n = n; self.size = size; self.w = w; self.fill = fill }
  var body: some View { let k = size / 24, p = svg(ICONS[n] ?? "M2 12a10 10 0 1 0 20 0a10 10 0 1 0 -20 0z").applying(.init(scaleX: k, y: k)); ZStack { if fill { p.fill() }; p.stroke(style: StrokeStyle(lineWidth: w * k, lineCap: .round, lineJoin: .round)) }.frame(width: size, height: size).accessibilityHidden(true) } }
