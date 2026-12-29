import SwiftUI
import QuartzCore
@testable import Core
@testable import Pictures
typealias Food = Core.Food
// ── Small things the cards share ──
/// Each thing in a list, with its place.
@ViewBuilder func each<X: Identifiable, V: View>(_ l: [X], @ViewBuilder _ v: @escaping (Int, X) -> V) -> some View { ForEach(Array(l.enumerated()), id: \.element.id) { v($0.offset, $0.element) } }
/// The same, when what makes each one itself has to be said.
@ViewBuilder func each<X, I: Hashable, V: View>(_ l: [X], by: @escaping (X) -> I, @ViewBuilder _ v: @escaping (Int, X) -> V) -> some View { ForEach(Array(l.enumerated().map { One_(i: $0.offset, x: $0.element, id: by($0.element)) })) { v($0.i, $0.x) } }
private struct One_<X, I: Hashable>: Identifiable { let i: Int, x: X, id: I }
extension View {
  /// One line of a list, with a hairline between it and the one above.
  func li(_ i: Int, _ pad: Double = 9) -> some View { padding(.vertical, pad).padding(.top, i > 0 ? 1 : 0).frame(maxWidth: .infinity, alignment: .leading).rule(i > 0) }
  /// Only there while the pointer is near.
  func quiet(_ over: Bool) -> some View { opacity(over ? 1 : 0).animation(T.calm ? nil : .easeOut(duration: 0.15), value: over) }
}
// ── The pointer ──
/// Where the tests' pretend pointer is. Real hovering follows the real mouse, which may be busy with something else.
@Observable final class Pointer { static let shared = Pointer(); var at: CGPoint? }
private struct Pretended: ViewModifier { let f: (HoverPhase) -> Void; @State private var on = false
  func body(content: Content) -> some View { content.background { GeometryReader { g in let r = g.frame(in: .global); Color.clear.onChange(of: Pointer.shared.at) { _, p in if let p, r.contains(p) { on = true; f(.active(CGPoint(x: p.x - r.minX, y: p.y - r.minY))) } else if on { on = false; f(.ended) } } } } } }
extension View {
  @ViewBuilder func points(_ f: @escaping (HoverPhase) -> Void) -> some View { if TEST { modifier(Pretended(f: f)) } else { onContinuousHover(perform: f) } }
  @ViewBuilder func hovers(_ f: @escaping (Bool) -> Void) -> some View { if TEST && !Smooth.real { modifier(Pretended { if case .active = $0 { f(true) } else { f(false) } }) } else { onHover(perform: f) } }
}
/// Tells what's in it whether the pointer's over it.
struct Hov<V: View>: View { @ViewBuilder let v: (Bool) -> V; @State private var over = false; var body: some View { v(over).contentShape(Rectangle()).hovers { over = $0 } } }
/// Whether the card it's in was given a height by hand. Lists then use all the room there is.
private struct SizedKey: EnvironmentKey { static let defaultValue = false }
extension EnvironmentValues { var sized: Bool { get { self[SizedKey.self] } set { self[SizedKey.self] = newValue } } }
/// What's in a card of a set height: as it is when it fits, and scrolling when it doesn't.
struct Fit<V: View>: View { let v: V; init(@ViewBuilder _ v: () -> V) { self.v = v() }; var body: some View { ViewThatFits(in: .vertical) { VStack(alignment: .leading, spacing: 0) { v }; Roll { VStack(alignment: .leading, spacing: 0) { v } } } } }
/// As tall as what's in it, up to a point. After that it scrolls.
struct Upto<V: View>: View { let most: Double, v: V; @Environment(\.sized) private var sized; init(_ most: Double, @ViewBuilder _ v: () -> V) { self.most = most; self.v = v() }
  private struct Cap: Layout { let most: Double
    func sizeThatFits(proposal p: ProposedViewSize, subviews s: Subviews, cache: inout ()) -> CGSize { let z = s[0].sizeThatFits(ProposedViewSize(width: p.width, height: nil)); return CGSize(width: p.width.flatMap { $0.isFinite ? $0 : nil } ?? z.width, height: min(z.height, most)) }
    func placeSubviews(in b: CGRect, proposal: ProposedViewSize, subviews s: Subviews, cache: inout ()) { s[0].place(at: b.origin, proposal: ProposedViewSize(b.size)) } }
  var body: some View { Cap(most: sized ? .infinity : most) { ScrollView { v.frame(maxWidth: .infinity, alignment: .leading) }.scrollBounceBehavior(.basedOnSize) } } }
/// Fills the card it's in and scrolls there. The last lines fade while there's more below.
struct Roll<V: View>: View { let v: V; @State private var more = false; init(@ViewBuilder _ v: () -> V) { self.v = v() }
  /// How tall a card with one of these is, however long its list gets.
  static var tall: Double { 400 }
  var body: some View { ScrollView { v.frame(maxWidth: .infinity, alignment: .leading) }.scrollBounceBehavior(.basedOnSize).onScrollGeometryChange(for: Bool.self) { $0.contentSize.height - $0.visibleRect.maxY > 4 } action: { more = $1 }
      .mask { VStack(spacing: 0) { Color.black; LinearGradient(colors: [.black, .black.opacity(more ? 0 : 1)], startPoint: .top, endPoint: .bottom).frame(height: 34) } } } }
extension View { /// A card that stays the same height, with its list scrolling inside.
  func rollCard() -> some View { frame(height: Roll<EmptyView>.tall) } }
/// The lines of a small list on a card.
struct Lines<V: View>: View { let v: V; init(@ViewBuilder _ v: () -> V) { self.v = v() }; var body: some View { Upto(268) { VStack(spacing: 0) { v } }.padding(.vertical, -6) } }
/// Tells what's inside how wide it may be.
struct Wide<V: View>: View { var w0 = 700.0; @ViewBuilder let v: (Double) -> V; @State private var w = 0.0; init(_ w0: Double = 700, @ViewBuilder _ v: @escaping (Double) -> V) { self.w0 = w0; self.v = v }
  var body: some View { v(w > 0 ? w : w0).frame(minWidth: 0, maxWidth: .infinity, alignment: .leading).onGeometryChange(for: Double.self) { $0.size.width } action: { w = $0 } } }
/// The dark label that says what's under the pointer in a chart.
struct HoverTip: View { let t: String; init(_ t: String) { self.t = t }; var body: some View { Text(t).num(12.5, 520).fg(T.bg).one().fixedSize().padding(.horizontal, 9).padding(.vertical, 4).background(RoundedRectangle(cornerRadius: 9).fill(T.ink)).allowsHitTesting(false).accessibilityHidden(true) } }
struct TipAt: Equatable { var x: Double, y: Double, t: String }
extension View { func hoverTip(_ p: TipAt?, _ lo: Double, _ hi: Double) -> some View { overlay(alignment: .topLeading) { if let p { HoverTip(p.t).alignmentGuide(.leading) { d in d.width / 2 - min(max(p.x, lo), hi) }.alignmentGuide(.top) { d in d.height - p.y + 8 } } } } }
/// A drawing written down once, at any size. It's given a pen that already knows the scale.
struct Vec: View { let w: Double, h: Double, x: Double, y: Double, f: (inout GraphicsContext) -> Void
  init(_ w: Double, _ h: Double, x: Double = 0, y: Double = 0, _ f: @escaping (inout GraphicsContext) -> Void) { self.w = w; self.h = h; self.x = x; self.y = y; self.f = f }
  var body: some View { Canvas { g, z in let k = min(z.width / w, z.height / h); g.translateBy(x: (z.width - w * k) / 2, y: (z.height - h * k) / 2); g.scaleBy(x: k, y: k); g.translateBy(x: -x, y: -y); f(&g) }.accessibilityHidden(true) } }
func hx(_ s: String, _ a: Double = 1) -> Color { let n = Int(s.dropFirst(), radix: 16) ?? 0, q = s.count == 4 ? [(n >> 8 & 15) * 17, (n >> 4 & 15) * 17, (n & 15) * 17] : [n >> 16 & 255, n >> 8 & 255, n & 255]; return Color(.sRGB, red: Double(q[0]) / 255, green: Double(q[1]) / 255, blue: Double(q[2]) / 255, opacity: a) }
/// How much room words take, in one line.
func lineOf(_ s: String, _ f: CTFont, _ c: CGColor) -> (CTLine, Double) { let l = CTLineCreateWithAttributedString(NSAttributedString(string: s, attributes: [.init(kCTFontAttributeName as String): f, .init(kCTForegroundColorAttributeName as String): c])); return (l, CTLineGetTypographicBounds(l, nil, nil, nil)) }
extension GraphicsContext {
  /// Words in a drawing. `end` says which part of them sits at the point: 0 the start, 0.5 the middle, 1 the end. They're centred up and down, or stand on the line with `base`.
  func words(_ s: String, _ f: CTFont, _ c: Color, _ x: Double, _ y: Double, end: Double = 0, base: Bool = false) { let (l, w) = lineOf(s, f, NSColor(c).cgColor), up = base ? 0 : (CTFontGetAscent(f) - CTFontGetDescent(f)) / 2; withCGContext { g in g.saveGState(); g.translateBy(x: x - w * end, y: y + up); g.scaleBy(x: 1, y: -1); g.textMatrix = .identity; g.textPosition = .zero; CTLineDraw(l, g); g.restoreGState() } }
  func circ(_ x: Double, _ y: Double, _ r: Double, _ c: Color) { fill(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(c)) }
  func oval(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double, _ c: Color) { fill(Path(ellipseIn: CGRect(x: x - rx, y: y - ry, width: rx * 2, height: ry * 2)), with: .color(c)) }
  func hoop(_ x: Double, _ y: Double, _ r: Double, _ c: Color, _ w: Double, dash: [Double] = []) { stroke(Path(ellipseIn: CGRect(x: x - r, y: y - r, width: r * 2, height: r * 2)), with: .color(c), style: StrokeStyle(lineWidth: w, lineCap: dash.isEmpty ? .butt : .round, dash: dash.map { CGFloat($0) })) }
  func shape(_ d: String, _ c: Color) { fill(svg(d), with: .color(c)) }
  func pen(_ d: String, _ c: Color, _ w: Double, cap: CGLineCap = .round, join: CGLineJoin = .miter, dash: [Double] = []) { stroke(svg(d), with: .color(c), style: StrokeStyle(lineWidth: w, lineCap: cap, lineJoin: join, dash: dash.map { CGFloat($0) })) }
  func box(_ x: Double, _ y: Double, _ w: Double, _ h: Double, _ r: Double, _ c: Color) { fill(Path(roundedRect: CGRect(x: x, y: y, width: w, height: h), cornerRadius: r), with: .color(c)) }
  /// Draws moved, turned and sized, then puts the pen back.
  func at(_ x: Double, _ y: Double, turn: Double = 0, size: Double = 1, _ f: (GraphicsContext) -> Void) { var g = self; g.translateBy(x: x, y: y); if turn != 0 { g.rotate(by: .degrees(turn)) }; if size != 1 { g.scaleBy(x: size, y: size) }; f(g) }
}
/// The moving top of a tile's colour. The system slides it, so it costs the app nothing.
struct Wave: NSViewRepresentable { let c: Color, still: Bool
  final class V: NSView { let s = CAShapeLayer(); var still = false; override var isFlipped: Bool { true }; override func hitTest(_ p: NSPoint) -> NSView? { nil }
    override init(frame: NSRect) { super.init(frame: frame); wantsLayer = true; layer!.masksToBounds = true; s.anchorPoint = .zero; layer!.addSublayer(s) }; required init?(coder: NSCoder) { nil }
    override func layout() { super.layout(); let w = bounds.width, h = bounds.height, k = w / 120, p = CGMutablePath(); CATransaction.begin(); CATransaction.setDisableActions(true); p.move(to: CGPoint(x: 0, y: h * 8 / 14)); for i in 0..<8 { let x = Double(i) * 30 * k; p.addQuadCurve(to: CGPoint(x: x + 30 * k, y: h * 8 / 14), control: CGPoint(x: x + 15 * k, y: i % 2 == 0 ? 0 : h * 16 / 14)) }; p.addLine(to: CGPoint(x: 240 * k, y: h)); p.addLine(to: CGPoint(x: 0, y: h)); p.closeSubpath(); s.path = p; s.position = .zero; CATransaction.commit(); go() }
    override func viewDidMoveToWindow() { super.viewDidMoveToWindow(); go() }
    func go() { s.removeAnimation(forKey: "w"); guard !still, bounds.width > 0, window != nil else { return }; let a = CABasicAnimation(keyPath: "transform.translation.x"); a.fromValue = 0; a.toValue = -bounds.width / 2; a.duration = 3.4; a.repeatCount = .infinity; a.isRemovedOnCompletion = false; s.add(a, forKey: "w") } }
  func makeNSView(context: Context) -> V { V() }
  func updateNSView(_ v: V, context: Context) { CATransaction.begin(); CATransaction.setDisableActions(true); v.s.fillColor = NSColor(c).cgColor; CATransaction.commit(); let q = still || pace.level != .full; if v.still != q { v.still = q; v.go() } } }
/// A box for a number, which the up and down keys nudge.
struct NumIn: View { let label: String, value: Double; var lo = 0.0, hi = 2000.0, step = 1.0, h = 40.0, ph = ""; let set: (Double?) -> Void; @State private var t: String?
  init(_ label: String, _ v: Double, _ lo: Double = 0, _ hi: Double = 2000, step: Double = 1, h: Double = 40, ph: String = "", _ set: @escaping (Double?) -> Void) { self.label = label; value = v; self.lo = lo; self.hi = hi; self.step = step; self.h = h; self.ph = ph; self.set = set }
  private func nudge(_ d: Double) { let n = min(hi, max(lo, value + d * step)); t = Core.num(n); set(n) }
  var body: some View { Inp(Binding(get: { t ?? (value.isNaN || value == 0 && !ph.isEmpty ? "" : Core.num(value)) }, set: { v in let q = String(v.filter { $0.isNumber || $0 == "." }.prefix(12)); t = q; set(Double(q)) }), ph, label: label, max: 12, h: h).onKeyPress(.upArrow) { nudge(1); return .handled }.onKeyPress(.downArrow) { nudge(-1); return .handled } } }
/// How long ago, in a word or two.
func ago(_ at: Double) -> String { let m = max(0, jsRound((Double(ms(now())) - at) / 60000)); return m < 1 ? "just now" : m < 60 ? "\(m) min ago" : m < 1440 ? "\(m / 60) h ago" : "\(m / 1440) day\(m < 2880 ? "" : "s") ago" }
extension Array where Element == String? { /// What's there, with commas between.
  var said: String { compactMap { $0 }.filter { !$0.isEmpty }.joined(separator: ", ") } }
/// The day an online date falls on here.
func dayAt(_ s: String) -> ISO { parseStamp(s).map { iso($0) } ?? "" }
/// A soft oval of light.
func soft(_ c: Color, _ r: Double) -> RadialGradient { RadialGradient(colors: [c, c.opacity(0)], center: .center, startRadius: 0, endRadius: r) }
