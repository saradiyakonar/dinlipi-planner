import SwiftUI
@testable import Core
@testable import Pictures
/// What a small drawing is given each time.
struct F { let c: C, w: Double, h: Double, t: Double, dt: Double, calm: Bool, dark: Bool }
private final class Beat { var last: Date?, t = 0.0
  func step(_ d: Date) -> Double { guard let l = last else { last = d; return 0 }; let dt = min(0.05, max(0, d.timeIntervalSince(l))); last = d; t += dt; return dt } }
/// Runs whatever's inside only while it can be seen, the app is in use, and there's something to show.
struct Ticking<V: View>: View { var on = true; @ViewBuilder let v: (Date) -> V; @State private var seen = true
  var body: some View { TimelineView(.animation(minimumInterval: pace.gap, paused: !on || T.calm || !seen || pace.level == .sleep)) { v($0.date) }.onScrollVisibilityChange(threshold: 0.01) { seen = $0 } } }
/// A small picture. It moves for a moment when the planner changes, and while the pointer's on it; `lively` ones never stop. With motion reduced it draws settled stills.
struct Draw: View { var label = ""; var opaque = false, lively = false; let f: (F) -> Void; @State private var beat = Beat(); @State private var over = false; @State private var stir = true
  init(_ label: String = "", opaque: Bool = false, lively: Bool = false, _ f: @escaping (F) -> Void) { self.label = label; self.opaque = opaque; self.lively = lively; self.f = f }
  var body: some View { let calm = T.calm, dark = T.dark, rev = S.rev; Ticking(on: lively || over || stir) { d in Canvas(opaque: opaque) { g, z in let dt = calm ? 0 : beat.step(d); g.withCGContext { f(F(c: C($0), w: z.width, h: z.height, t: calm ? 1 : beat.t, dt: dt, calm: calm, dark: dark)) } } }
    .hovers { over = $0 }.task(id: rev) { if lively || calm { return }; stir = true; try? await Task.sleep(for: .seconds(3)); if !Task.isCancelled { stir = false } }
    .accessibilityHidden(label.isEmpty).accessibilityElement().accessibilityLabel(label) } }
/// A picture that doesn't move.
struct Still: View { let f: (F) -> Void; init(_ f: @escaping (F) -> Void) { self.f = f }; var body: some View { let dark = T.dark; Canvas { g, z in g.withCGContext { f(F(c: C($0), w: z.width, h: z.height, t: 1, dt: 0, calm: true, dark: dark)) } }.accessibilityHidden(true) } }
/// Small things built from views, which move while the pointer's on them.
struct Moving<V: View>: View { @State private var beat = Beat(); @State private var over = false; @ViewBuilder let v: (Double) -> V; var body: some View { let calm = T.calm; Ticking(on: over) { d in let _ = beat.step(d); v(calm ? 0 : beat.t) }.contentShape(Rectangle()).hovers { over = $0 } } }
extension Pictures.Pic { var view: Image { image.map { Image(decorative: $0, scale: 2) } ?? Image(systemName: "photo") } }
