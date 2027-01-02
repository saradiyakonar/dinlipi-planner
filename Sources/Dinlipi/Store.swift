import SwiftUI
@testable import Core
struct Toast: Identifiable { let id: Int, text: String; var sub: String?, icon: String?; var undo: (() -> Void)? }
@Observable final class Store { var s = Planner(); var ready = false; var toasts: [Toast] = []; var saveError = false }
let store = Store()
/// The planner as it is right now.
var S: Planner { store.s }
/// Every change goes through here, so it's drawn and saved.
func update(_ f: (inout Planner) -> Void) { var p = store.s; f(&p); put(p) }
private func put(_ p: Planner) { var p = p; bringUp(&p); p.rev = store.s.rev + 1; store.s = p; Saver.soon() }
func replaceAll(_ s: Planner) { put(s) }
private var tid = 0
func toast(_ text: String, sub: String? = nil, icon: String? = nil, undo: (() -> Void)? = nil) { tid += 1; let id = tid; store.toasts = store.toasts.suffix(2) + [Toast(id: id, text: text, sub: sub, icon: icon, undo: undo)]; DispatchQueue.main.asyncAfter(deadline: .now() + (undo == nil ? 3.4 : 7)) { dismiss(id) } }
func dismiss(_ id: Int) { if store.toasts.contains(where: { $0.id == id }) { store.toasts.removeAll { $0.id == id } } }
/// Makes a change that can be taken back. Anything done since then is kept.
func undoable(_ text: String, sub: String? = nil, icon: String? = nil, _ f: (inout Planner) -> Void) { let before = S; update(f); let after = S; toast(text, sub: sub, icon: icon) { put(takeBack(S, before: before, after: after)) } }
/// Keeps the planner in its SQLite file, a moment after the last change.
enum Saver {
  nonisolated(unsafe) static var keeper: Keeper!; static let line = DispatchQueue(label: "dinlipi.save"); private static var dirty = false, job: DispatchWorkItem?, taken: [Int64] = []
  static func soon(taking n: [Int64] = [], after: Double = 0.35) { dirty = true; taken += n; job?.cancel(); let j = DispatchWorkItem { go() }; job = j; DispatchQueue.main.asyncAfter(deadline: .now() + after, execute: j) }
  private static func go() { guard dirty, store.ready else { return }; dirty = false; let s = S, t = taken; taken = []; line.async { var good = true; do { try keeper.save(s, taken: t) } catch { good = false; NSLog("Dinlipi could not save: \(error)") }; DispatchQueue.main.async { if !good { taken = t + taken; soon(after: 4) }; if store.saveError == good { store.saveError = !good } } } }
  /// Before the app closes: waits until everything is safely on the disk.
  static func now() { Pen.open?.flush(); job?.cancel(); let s = S, t = taken, need = dirty && store.ready; dirty = false; taken = []; line.sync { if need { do { try keeper.save(s, taken: t) } catch { NSLog("Dinlipi could not save: \(error)") } } } }
  static func keep<V: Encodable>(_ k: String, _ v: V?) { line.async { keeper.db.keep(k, v) } }
  static func notes() -> [(id: Int64, change: Change?)] { line.sync { (try? keeper.db.notes()) ?? [] } }
  static func kept<V: Decodable>(_ k: String, _ t: V.Type = V.self) -> V? { line.sync { keeper.db.kept(k, t) } }
}
