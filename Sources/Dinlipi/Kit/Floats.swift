import SwiftUI
@testable import Core
// ── What floats above the page: sheets, small menus and messages ──
/// Keys go to whatever was opened last. Each one gets a say, newest first, until one of them uses it.
final class KeyStack { static let shared = KeyStack(); final class Ear { var f: (NSEvent) -> Bool = { _ in false }; var modal = false, deep = 0 }; private(set) var ears: [Ear] = []
  func add(_ e: Ear) { ears.append(e) }; func drop(_ e: Ear) { ears.removeAll { $0 === e } }
  /// True while a sheet or menu is open.
  var busy: Bool { ears.contains { $0.modal } }
  /// What's on top hears a key first, and its own parts hear it before it does.
  func take(_ e: NSEvent) -> Bool { let l = ears.enumerated().sorted { a, b in a.element.deep != b.element.deep ? a.element.deep > b.element.deep : a.element.modal != b.element.modal ? !a.element.modal : a.offset > b.offset }.map(\.element); for k in l { if k.f(e) { return true }; if k.modal { return false } }; return false } }
private struct Keys_: ViewModifier { let modal: Bool, up: Int, f: (NSEvent) -> Bool; @Environment(\.layer) private var layer; @State private var ear = KeyStack.Ear()
  func set() { ear.f = f; ear.modal = modal; ear.deep = layer + up }
  func body(content: Content) -> some View { set(); return content.onAppear { KeyStack.shared.add(ear) }.onDisappear { KeyStack.shared.drop(ear) } } }
enum KeyCode { static let esc: UInt16 = 53, ret: UInt16 = 36, down: UInt16 = 125, up: UInt16 = 126, left: UInt16 = 123, right: UInt16 = 124, enter: UInt16 = 76, space: UInt16 = 49 }
extension View { func keys(modal: Bool = false, _ f: @escaping (NSEvent) -> Bool) -> some View { modifier(Keys_(modal: modal, up: modal ? 1 : 0, f: f)) } }

struct Float_: Identifiable { enum Kind { case sheet(dim: Color), full, pop(Anchor<CGRect>, pad: Bool, width: Double?, label: String) }; let id: String, kind: Kind, close: () -> Void, view: AnyView }
struct Floats: PreferenceKey { static let defaultValue: [Float_] = []; static func reduce(value: inout [Float_], nextValue: () -> [Float_]) { value += nextValue() } }
extension View {
  /// Opens something over the whole window while `on` is true.
  func sheet<V: View>(_ on: Bool, close: @escaping () -> Void, full: Bool = false, dim: Color? = nil, @ViewBuilder _ v: @escaping () -> V) -> some View { modifier(Opens(on: on, close: close, full: full, dim: dim, v: v)) }
  func sheet<V: View>(_ on: Binding<Bool>, full: Bool = false, dim: Color? = nil, @ViewBuilder _ v: @escaping (@escaping () -> Void) -> V) -> some View { let c = { on.wrappedValue = false }; return modifier(Opens(on: on.wrappedValue, close: c, full: full, dim: dim, v: { v(c) })) }
  func sheet<X, V: View>(for x: Binding<X?>, full: Bool = false, dim: Color? = nil, @ViewBuilder _ v: @escaping (X, @escaping () -> Void) -> V) -> some View { let c = { x.wrappedValue = nil }; return modifier(Opens(on: x.wrappedValue != nil, close: c, full: full, dim: dim, v: { SheetFor(x: x.wrappedValue) { v($0, c) } })) }
  /// The place floating things are shown. Sheets have one of their own, so one can open from another.
  func floor() -> some View { overlayPreferenceValue(Floats.self) { l in FloatLayer(list: l) }.transformPreference(Floats.self) { $0 = [] } }
}
private struct SheetFor<X, V: View>: View { let x: X?; @ViewBuilder let v: (X) -> V; var body: some View { if let x { v(x) } } }
private struct Opens<V: View>: ViewModifier { let on: Bool, close: () -> Void, full: Bool, dim: Color?, v: () -> V; @State private var id = UUID().uuidString
  func body(content: Content) -> some View { content.background { if on { Color.clear.frame(width: 0, height: 0).preference(key: Floats.self, value: [Float_(id: id, kind: full ? .full : .sheet(dim: dim ?? ok(0.2, 0.05, T.h, 0.42)), close: close, view: AnyView(v()))]) } } } }
/// How the sheet itself wants to be closed, for when that's done by a click outside or Esc. Some keep what was half done.
final class Closer { var f: (() -> Void)? }
private struct CloserKey: EnvironmentKey { static let defaultValue = Closer() }
private struct LayerKey: EnvironmentKey { static let defaultValue = 0 }
extension EnvironmentValues { var closer: Closer { get { self[CloserKey.self] } set { self[CloserKey.self] = newValue } }
  /// How many sheets and menus down this is.
  var layer: Int { get { self[LayerKey.self] } set { self[LayerKey.self] = newValue } } }
private struct FloatLayer: View { let list: [Float_]
  var body: some View { GeometryReader { g in ZStack { ForEach(list) { f in One(f: f, g: g).zIndex(1) } }.frame(width: g.size.width, height: g.size.height).animation(T.calm ? nil : .out(0.26), value: list.map(\.id)) } }
  struct One: View { let f: Float_, g: GeometryProxy; @Environment(\.layer) private var layer; @State private var own = Closer()
    private func shut() { (own.f ?? f.close)() }
    var body: some View { switch f.kind {
      case .sheet(let dim): ZStack { dim.contentShape(Rectangle()).onTapGesture { shut() }.accessibilityHidden(true).transition(.opacity); f.view.transition(.asymmetric(insertion: .offset(y: 16).combined(with: .scale(scale: 0.975)).combined(with: .opacity), removal: .offset(y: 8).combined(with: .scale(scale: 0.985)).combined(with: .opacity))).environment(\.closer, own) }.floor().environment(\.layer, layer + 1).transition(.opacity.combined(with: AnyTransition(LetGo()))).accessibilityElement(children: .contain).accessibilityAddTraits(store.toasts.isEmpty ? .isModal : []).keys(modal: true) { e in if e.keyCode == KeyCode.esc { shut(); return true }; return false }
      case .full: f.view.floor().environment(\.layer, layer + 1).transition(.opacity.combined(with: AnyTransition(LetGo()))).accessibilityElement(children: .contain).accessibilityAddTraits(store.toasts.isEmpty ? .isModal : []).keys(modal: true) { e in if e.keyCode == KeyCode.esc { f.close(); return true }; return false }
      case .pop(let a, let pad, let width, let label): let r = g[a]; ZStack(alignment: .topLeading) { Color.clear.contentShape(Rectangle()).onTapGesture { f.close() }.accessibilityHidden(true)
        PopSpot(at: r) { f.view.padding(pad ? 18 : 7).frame(width: width.map { min($0, g.size.width - 24) }).plate(18, T.card, T.lift).round(18).accessibilityElement(children: .contain).accessibilityLabel(label) } }.floor().environment(\.layer, layer + 1).transition(.offset(y: -7).combined(with: .opacity).combined(with: AnyTransition(LetGo()))).keys(modal: true) { e in if e.keyCode == KeyCode.esc { f.close(); return true }; return false } } } } }
/// Puts a small menu under its button, or above when there's no room.
private struct PopSpot: Layout { let at: CGRect
  func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize { proposal.replacingUnspecifiedDimensions() }
  func placeSubviews(in b: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) { let lim = ProposedViewSize(width: nil, height: b.height - 24); for s in subviews { let z = s.sizeThatFits(lim); var x = at.maxX - z.width, y = at.maxY + 8; if x < 12 { x = min(at.minX, b.width - z.width - 12) }; if y + z.height > b.height - 12 { let up = at.minY - z.height - 8; y = max(12, up > 12 ? up : b.height - z.height - 12) }; s.place(at: CGPoint(x: b.minX + max(12, x), y: b.minY + y), anchor: .topLeading, proposal: lim) } } }
/// A button that opens a small panel by itself.
struct Pop<B: View, V: View>: View { let label: String; var pad = false; var width: Double?; let button: (Bool, @escaping () -> Void) -> B, content: (@escaping () -> Void) -> V; @State private var open = false; @State private var id = UUID().uuidString
  init(_ label: String, pad: Bool = false, width: Double? = nil, @ViewBuilder button: @escaping (Bool, @escaping () -> Void) -> B, @ViewBuilder content: @escaping (@escaping () -> Void) -> V) { self.label = label; self.pad = pad; self.width = width; self.button = button; self.content = content }
  var body: some View { button(open) { open.toggle() }.background { if open { Color.clear.anchorPreference(key: Floats.self, value: .bounds) { a in [Float_(id: id, kind: .pop(a, pad: pad, width: width, label: label), close: { open = false }, view: AnyView(content { open = false }))] } } } } }
struct MI: Identifiable { let label: String; var icon: String?; var bad = false; /// Words above it, where a new group starts.
  var head: String?; let on: () -> Void; var id: String { label }; init(_ l: String, _ icon: String? = nil, bad: Bool = false, head: String? = nil, _ on: @escaping () -> Void) { label = l; self.icon = icon; self.bad = bad; self.head = head; self.on = on } }
/// The list inside a menu. Up, down and return work too.
struct MenuList: View { let items: [MI]; var picked: String?; let close: () -> Void; @State private var at = -1
  var body: some View { let rows = VStack(spacing: 0) { ForEach(Array(items.enumerated()), id: \.offset) { i, m in if let h = m.head { Text(h).sm(560).fg(T.ink3).padding(.leading, 11).padding(.top, 8).padding(.bottom, 3).frame(maxWidth: .infinity, alignment: .leading) }; Button { close(); m.on() } label: { HStack(spacing: 10) { if let n = m.icon { Icon(n, 16) }; Text(m.label).one(); Spacer(minLength: 0); if m.label == picked { Icon("check", 14, w: 2.4) } }.t(13.5, 500).fg(m.bad ? T.bad : T.ink).padding(.leading, 11).padding(.trailing, 14).frame(minWidth: 168, minHeight: 36).background(RoundedRectangle(cornerRadius: 12).fill(at == i ? T.well : .clear)).contentShape(Rectangle()) }.buttonStyle(Squash()).hovers { if $0 { at = i } } } }.fixedSize(horizontal: true, vertical: false)
    Group { if items.count > 12 { ScrollViewReader { r in ScrollView { rows }.frame(height: 430).onAppear { if let i = items.firstIndex(where: { $0.label == picked }) { r.scrollTo(i, anchor: .center) } } } } else { rows } }.keys { e in switch e.keyCode { case KeyCode.down: at = (at + 1) % items.count; return true; case KeyCode.up: at = (max(at, 0) - 1 + items.count) % items.count; return true; case KeyCode.ret, KeyCode.enter: guard at >= 0 else { return false }; close(); items[at].on(); return true; default: return false } } } }
struct Dots: View { let label: String, items: [MI?]; var s = false; var c: Color?; init(_ l: String, s: Bool = false, c: Color? = nil, _ i: [MI?]) { label = l; self.s = s; self.c = c; items = i }
  var body: some View { Pop(label) { _, flip in IB("dots", label, s: s, c: c, act: flip) } content: { close in MenuList(items: items.compactMap { $0 }, close: close) } } }
/// A sheet: a title, what's in it, and buttons along the bottom.
struct Sheet<B: View, F: View>: View { let title: String; var w = 480.0; let close: () -> Void; var submit: (() -> Void)?; let inner: B, foot: F; @State private var h: Double = 0; @Environment(\.closer) private var closer
  init(_ title: String, w: Double = 480, close: @escaping () -> Void, submit: (() -> Void)? = nil, @ViewBuilder _ b: () -> B, @ViewBuilder foot: () -> F = { EmptyView() }) { self.title = title; self.w = w; self.close = close; self.submit = submit; inner = b(); self.foot = foot() }
  var body: some View { let max_ = min(780, T.tall - 56), bare = F.self == EmptyView.self; closer.f = close
    return     VStack(spacing: 0) { HStack(spacing: 12) { Text(title).s(25, lh: 1.12).grow().accessibilityAddTraits(.isHeader); IB("x", "Close", act: close) }.padding(EdgeInsets(top: 20, leading: 24, bottom: 10, trailing: 18))
      ScrollView { inner.padding(EdgeInsets(top: 6, leading: 24, bottom: 22, trailing: 24)).grow().onGeometryChange(for: Double.self) { $0.size.height } action: { h = $0 } }.scrollBounceBehavior(.basedOnSize).frame(maxHeight: h == 0 ? 10 : h).layoutPriority(0)
      if !bare { HStack(spacing: 10) { foot }.frame(maxWidth: .infinity, alignment: .trailing).padding(EdgeInsets(top: 13, leading: 24, bottom: 20, trailing: 24)).rule() } }
      .frame(width: min(w, T.w - 48)).frame(maxHeight: max_).fixedSize(horizontal: false, vertical: h + 170 < max_).plate(26, T.card, T.lift).round(26).onSubmit(of: .text) { submit?() }.accessibilityElement(children: .contain).accessibilityLabel(title) } }
// ── Messages at the bottom ──
/// Something on its way out no longer gets in the way of a click.
struct LetGo: Transition { func body(content: Content, phase: TransitionPhase) -> some View { content.allowsHitTesting(phase != .didDisappear) } }
struct Toasts: View { var body: some View { VStack(spacing: 8) { ForEach(store.toasts) { t in HStack(spacing: 12) { if let i = t.icon { Icon(i, 17) }; VStack(alignment: .leading, spacing: 0) { Text(t.text).t(13.5, 520); if let s = t.sub { Text(s).t(12.5).opacity(0.84) } }.wraps().padding(.trailing, t.undo == nil ? 8 : 0); if let u = t.undo { Button { u(); dismiss(t.id) } label: { Text("Undo").t(13.5, 600).padding(.horizontal, 12).frame(height: 28).background(Capsule().fill(T.dark ? Color.black.opacity(0.1) : .white.opacity(0.16))) }.buttonStyle(Squash()) } }
    .fg(T.dark ? ok(0.26, 0.05, T.h) : ok(0.97, 0.01, T.h)).padding(EdgeInsets(top: 8, leading: 18, bottom: 8, trailing: 10)).frame(minHeight: 44).plate(22, T.dark ? ok(0.94, 0.015, T.h) : ok(0.28, 0.05, T.h), T.lift).transition(.asymmetric(insertion: .offset(y: 24).combined(with: .scale(scale: 0.94)).combined(with: .opacity), removal: .scale(scale: 0.94).combined(with: .opacity)).combined(with: AnyTransition(LetGo()))).accessibilityElement(children: .contain) } }.frame(maxWidth: 620).padding(.bottom, S.profile.sample && S.profile.onboarded ? 84 : 22).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom).animation(T.calm ? nil : .snap, value: store.toasts.map(\.id)) } }
