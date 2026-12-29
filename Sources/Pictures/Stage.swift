@testable import Core
import CoreGraphics
import Foundation
let SCENES: [String: Scene] = ["pond": pond, "darjeeling": darjeeling, "kerala": kerala, "rajasthan": rajasthan, "monsoon": monsoon, "shantiniketan": shantiniketan, "diwali": diwali, "christmas": christmas, "kites": kites, "holi": holi, "eid": eid, "durga": durga, "room": room]
let SCENE_ORDER = ["pond", "darjeeling", "kerala", "rajasthan", "monsoon", "shantiniketan", "diwali", "christmas", "kites", "holi", "eid", "durga", "room"]
struct ItemIn: Equatable { var id: String, label: String, sub: String, done: Bool }
/// Runs one scene: sizing, item springs, crossfades. Whoever shows it says when to draw.
final class Stage {
  private(set) var w = 0.0, h = 0.0, dpr = 1.0; private var run: Runtime?; private(set) var scene: Scene?; private(set) var tod = "morning"
  private(set) var items: [Item] = []; var t = 40.0; private var mx = 0.0, my = 0.0, inside = false, px = 0.0, py = 0.0; private(set) var fin = 0.0; private var finT = 99.0; var calm = false; private var phase = 0.5
  private var snap: Pic?, fade = 0.0, arr = 1.0, fresh = true; private(set) var hovered: String?; var onHover: (Item?) -> Void = { _ in }
  /// True while one picture is still turning into the next, which wants every frame.
  var turning: Bool { fade > 0 }
  func size(_ w: Double, _ h: Double, _ dpr: Double = 2) { if w < 10 || h < 10 || (w == self.w && h == self.h && dpr == self.dpr) { return }; self.w = w; self.h = h; self.dpr = dpr; build(false) }
  func set(_ scene: Scene, _ tod: String, _ phase: Double) { if scene === self.scene && tod == self.tod && abs(phase - self.phase) < 0.01 { return }; let had = run != nil; if had && w > 0 && !calm { let p = Pic(rnd(w * dpr), rnd(h * dpr), opaque: true); draw(p.c, 0, at: dpr); snap = p }; self.scene = scene; self.tod = tod; self.phase = phase; if w > 0 { build(had && !calm) } }
  func setItems(_ list: [ItemIn]) {
    items = list.map { x in if let o = items.first(where: { $0.id == x.id }) { if !o.done && x.done { o.pop = 1 }; o.label = x.label; o.sub = x.sub; o.done = x.done; return o }; return Item(id: x.id, label: x.label, sub: x.sub, done: x.done, k: fresh && x.done ? 1 : 0, v: 0, pop: 0, x: -999, y: -999, r: 24, hover: 0) }
    if fresh && !list.isEmpty { fresh = false; fin = list.allSatisfy(\.done) ? 1 : 0 }; if calm { settle() } }
  private func build(_ fading: Bool) {
    if fading { fade = 1; arr = 0 } else { snap = nil; fade = 0 }; run?.dispose?(); guard let scene else { return }
    let W = w, H = h, D = dpr; run = scene.make(Kit(w: W, h: H, u: H / 340, tod: tod, r: rng(Double(scene.id.count * 977 + 13)), dpr: D, layer: { depth, paint in let p = Pic((W + PAD * 2) * D, (H + PAD * 2) * D); p.c.save(); p.c.scale(D, D); p.c.translate(PAD, PAD); paint(p.c); p.c.restore(); return Layer(depth: depth, img: p) }, phase: phase)); if calm { settle() } }
  /// Still picture for reduced motion: everything where it ends up.
  func settle() { for i in items { i.k = Number(i.done); i.v = 0; i.pop = 0 }; fade = 0; arr = 1; snap = nil; fin = !items.isEmpty && items.allSatisfy(\.done) ? 1 : 0; finT = 99 }
  func pointer(_ x: Double, _ y: Double, _ inside: Bool) {
    mx = x; my = y; self.inside = inside; var best: Item?, bd = 1e9; if inside { for i in items { let d = hypot(x - i.x, y - i.y); if d < max(20, i.r) + 6 && d < bd { bd = d; best = i } } }; if best?.id != hovered { hovered = best?.id; onHover(best) } }
  func click(_ x: Double, _ y: Double) { run?.click?(x, y) }
  /// Moves everything on by `dt` and draws it. `at` is how many dots there are to a point when the canvas isn't already scaled.
  func paint(_ c: C, _ dt: Double, at: Double = 1) {
    if run == nil || w == 0 { return }; t += dt; let all = !items.isEmpty && items.allSatisfy(\.done)
    for i in items { let tgt = Number(i.done), st = 46.0, dp = 11.5, h = dt / 2; for _ in 0..<2 { i.v += ((tgt - i.k) * st - i.v * dp) * h; i.k += i.v * h }; i.k = clamp(i.k, 0, 1.12); if abs(tgt - i.k) < 0.002 && abs(i.v) < 0.01 { i.k = tgt; i.v = 0 }; i.pop = max(0, i.pop - dt / 1.1); i.hover += (Number(hovered == i.id) - i.hover) * min(1, dt * 12) }
    if all && fin == 0 && dt > 0 { finT = 0 }; fin += (Number(all) - fin) * min(1, dt * 1.6); if !all && fin < 0.01 { fin = 0 }; finT += dt
    let tx = inside ? (mx / w - 0.5) * 2 : 0, ty = inside ? (my / h - 0.5) * 2 : 0, e = 1 - exp(-dt * 3.2); if !calm { px += (tx - px) * e; py += (ty - py) * e }
    arr = min(1, arr + dt / 1.5); draw(c, dt, at: at)
    if fade > 0 { fade -= dt / 0.85; let a = clamp(fade); if let snap { c.save(); c.scale(at, at); c.globalAlpha = a * a * (3 - 2 * a); c.drawImage(snap, 0, 0, w, h); c.restore() }; if fade <= 0 { snap = nil } } }
  private func draw(_ c: C, _ dt: Double, at: Double) {
    guard let run else { return }; let up = clamp((arr - 0.3) / 0.7); c.save(); c.scale(at, at); arrive.k = 1 - (1 - up) ** 3
    run.draw(Frame(c: c, t: t, dt: dt, w: w, h: h, u: h / 340, px: px, py: py, mx: mx, my: my, inside: inside, items: items, fin: fin, finT: finT, calm: calm, phase: phase)); arrive.k = 1; grain(c, w, h, 0.032); c.restore() }
  deinit { run?.dispose?() }
}
