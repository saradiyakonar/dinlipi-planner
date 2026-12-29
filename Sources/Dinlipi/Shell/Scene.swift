import SwiftUI
@testable import Core
@testable import Pictures
/// A picture that's been painted once, with how far along it is. Painting one from nothing takes a tenth of a second, so the big one on Today and the small one on every other page are each painted once and shared.
final class Painted { let s = Stage(); var last: Date?; func step(_ d: Date) -> Double { defer { last = d }; return min(0.05, max(0, last.map { d.timeIntervalSince($0) } ?? 0)) }
  static let big = Painted(), small = Painted()
  /// Gets the small one ready while nothing else is going on, so the first page you open doesn't wait for it.
  static func ready() { let b = big.s; guard b.w > 0, small.s.scene == nil, let d = SCENES[sceneId] else { return }; small.s.calm = T.calm; small.s.size(b.w, PageHero<EmptyView>.tall, b.dpr); small.s.set(d, tod, moonTonight(ui.day).phase) } }
/// The living picture. Runs only while it can be seen.
struct SceneView<V: View>: View { let items: [ItemIn]; var pick: ((String) -> Void)?; var small = false, r = 28.0; let v: V
  init(_ items: [ItemIn], small: Bool = false, r: Double = 28, pick: ((String) -> Void)? = nil, @ViewBuilder _ v: () -> V) { self.items = items; self.small = small; self.r = r; self.pick = pick; hold = small ? .small : .big; self.v = v() }
  private let hold: Painted; @State private var hover: String?; @State private var over = false; @State private var bub = CGSize.zero; @State private var tips = 0
  var body: some View { let def = SCENES[sceneId]!, td = tod, ink = def.ink[td] ?? "light", light = ink == "light", st = hold.s, calm = T.calm, phase = moonTonight(ui.day).phase, sc = NSScreen.main?.backingScaleFactor ?? 2
    ZStack(alignment: .topLeading) {
      Ticking { d in ZStack(alignment: .topLeading) { Canvas(opaque: true) { g, z in let dt = calm ? 0 : hold.step(d); st.size(z.width, z.height, sc); st.calm = calm; st.set(def, td, phase); st.setItems(items); if calm { st.settle() }; g.withCGContext { st.paint(C($0), dt) } }
        if let it = st.items.first(where: { $0.id == hover }), !it.label.isEmpty { let _ = d, x = max(8, min(st.w - bub.width - 8, it.x - bub.width / 2)), y = it.y - it.r - bub.height - 8
          VStack(alignment: .leading, spacing: 0) { Text(it.label).t(13, 580, lh: 1.3); if !it.sub.isEmpty { Text(it.sub).t(12, 460, lh: 1.3).fg(ok(0.45, 0.04, 280)) } }.fg(ok(0.27, 0.05, 280)).fixedSize().padding(.horizontal, 12).padding(.vertical, 7).plate(13, ok(0.995, 0.004, 90), [Shade(col: ok(0.2, 0.08, 280, 0.6), blur: 26, y: 10, spread: 10)]).onGeometryChange(for: CGSize.self) { $0.size } action: { bub = $0 }.offset(x: x, y: y < 8 ? it.y + it.r + 8 : y).allowsHitTesting(false).accessibilityHidden(true) } } }
      .accessibilityElement().accessibilityLabel("\(def.name). \(def.place).").accessibilityAddTraits(.isImage)
      Veil(light: true, small: small).opacity(light ? 1 : 0); Veil(light: false, small: small).opacity(light ? 0 : 1)
      Color.clear.contentShape(Rectangle()).points { p in if case .active(let q) = p { st.pointer(q.x, q.y, !over) } else { st.pointer(0, 0, false) }; if hover != st.hovered { hover = st.hovered } }.gesture(SpatialTapGesture().onEnded { e in st.pointer(e.location.x, e.location.y, true); st.click(e.location.x, e.location.y); if let h = st.hovered, let pick { pick(h) } }).pointerStyle(hover != nil && pick != nil ? .link : .default).accessibilityHidden(true)
      v.environment(\.overScene) { over = $0 } }.onDisappear { hold.s.pointer(0, 0, false) }
      .fg(light ? ok(0.985, 0.012, 90) : ok(0.26, 0.05, 270)).background(T.card).round(r).background { if r > 0 { Plate_(shape: RoundedRectangle(cornerRadius: r), fill: T.card, shades: T.shade) } }.animation(calm ? nil : .easeInOut(duration: 0.7), value: light).clipped(antialiased: false).when(r > 0) { $0 } } }
struct Veil: View { let light: Bool, small: Bool
  private func g(_ s: [(Double, Double)], _ c: (Double) -> Color) -> Gradient { Gradient(stops: s.map { .init(color: c($0.1), location: $0.0) }) }
  private func blob(_ w: Double, _ h: Double, _ rx: Double, _ ry: Double, _ low: Bool, _ s: Gradient) -> some View { EllipticalGradient(gradient: s, center: .center, startRadiusFraction: 0, endRadiusFraction: 0.5).frame(width: w * rx * 2, height: h * ry * 2).position(x: 0, y: low ? h : 0) }
  var body: some View { let dim: (Double) -> Color = { ok(0.2, 0.06, 280, $0) }, pale: (Double) -> Color = { ok(1, 0.01, 90, $0) }
    GeometryReader { z in let w = z.size.width, h = z.size.height
      ZStack { if small { light ? blob(w, h, 0.62, 1.3, true, g([(0, 0.66), (0.45, 0.4), (1, 0)], dim)) : blob(w, h, 0.62, 1.3, true, g([(0, 0.86), (0.45, 0.62), (1, 0)], pale)) } else if light { blob(w, h, 0.9, 1.2, false, g([(0, 0.46), (0.52, 0), (1, 0)], dim)); LinearGradient(gradient: g([(0, 0.26), (0.34, 0), (1, 0)], dim), startPoint: .top, endPoint: .bottom) } else { blob(w, h, 0.64, 1.05, false, g([(0, 0.84), (0.45, 0.62), (0.78, 0), (1, 0)], pale)); LinearGradient(gradient: g([(0, 0.3), (0.3, 0), (1, 0)], pale), startPoint: .top, endPoint: .bottom) } } }.allowsHitTesting(false).accessibilityHidden(true) } }
private struct OverScene: EnvironmentKey { static let defaultValue: (Bool) -> Void = { _ in } }
extension EnvironmentValues { var overScene: (Bool) -> Void { get { self[OverScene.self] } set { self[OverScene.self] = newValue } } }
