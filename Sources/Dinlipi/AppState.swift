import SwiftUI
@testable import Core
@testable import Pictures
let PAGES: [(id: String, name: String)] = [("today", "Today"), ("calendar", "Calendar"), ("meals", "Meals"), ("home", "Home"), ("work", "Work"), ("study", "Study"), ("money", "Money"), ("library", "Library"), ("wellbeing", "Wellbeing"), ("goals", "Goals"), ("journal", "Journal"), ("notes", "Notes")]
struct Clock_: Codable, Equatable { var kind: SessionKind, refId: String?, label: String, total: Double, left: Double, startedAt: Double? }
struct WorkAt: Equatable { var tab = "board", meeting: String?, mine = false }
@Observable final class UI { var page = "today" { didSet { if note != nil { note = nil } } }; /** The page of notes that's open, over whichever page it was opened from. */ var note: String?; /** The subject that's picked in Study. */ var subject: String?; var day = today(); var min = minuteOf(now()); var tod: String?; var add = false; var timer: Clock_?; var calDay: ISO?; var party = 0; var book: String?; var meals = "week"; var recipe: String?; /** The recipe being cooked, step by step. */ var cooking: String?; var ahead = false; /** The day being looked back on, in the evening. */ var evening: ISO?; var tell = false; var work = WorkAt(); var top = 0; /** Scrolls the page a little, while a card is held near its edge. */ var nudge = Nudge(); /** How tall the timeline is while its edge is held. */ var dayTall: Double? }
struct Nudge: Equatable { var by = 0.0, n = 0 }
let ui = UI()
func go(_ p: String) { if ui.page == p { if ui.note != nil { ui.note = nil } else { ui.top += 1 } } else { ui.page = p } }
/// The pages that are turned on, in order.
var pagesNow: [(id: String, name: String)] { let off = S.settings.hidden; let o = S.settings.order ?? []; return allPages.filter { !off.contains($0.id) } }
/// Every page, in the order it's been put in. One added since then sits next to its usual neighbour.
var allPages: [(id: String, name: String)] { guard let o = S.settings.order else { return PAGES }; var l = o.compactMap { id in PAGES.first { $0.id == id } }; for (i, p) in PAGES.enumerated() where !l.contains(where: { $0.id == p.id }) { let at = i == 0 ? 0 : (l.firstIndex { $0.id == PAGES[i - 1].id } ?? l.count - 1) + 1; l.insert(p, at: at) }; return l }
func isOn(_ p: String) -> Bool { !S.settings.hidden.contains(p) }
func goPersonal() { go("work"); ui.work = WorkAt(mine: true) }
func goKitchen() { go("meals"); ui.meals = "kitchen" }
func goRecipes() { go("meals"); ui.meals = "recipes" }
func setTimer(_ t: Clock_?) { ui.timer = t; Saver.keep("timer", t) }
/// Moves the clock on. A hand-picked time of day lasts until the real one next changes.
func tick() { let n = now(), day = iso(n), min = minuteOf(n); if day == ui.day && min == ui.min { return }; let c = S.settings.city, moved = todAt(ui.day, ui.min, c) != todAt(day, min, c); if ui.day != day { ui.day = day }; ui.min = min; if moved { ui.tod = nil } }
var tod: String { ui.tod ?? (S.settings.tod == "auto" ? todAt(ui.day, ui.min, S.settings.city) : S.settings.tod) }
var sceneId: String { let p = S.settings; return p.scene == "auto" || (p.sceneDay != nil && p.sceneDay != ui.day) || SCENES[p.scene] == nil ? sceneFor(ui.day) : p.scene }
/// Colours follow the day's place, and the light follows the sun.
func setLook() { let sc = SCENES[sceneId]!, ap = S.settings.appearance, dark = ap == "dark" || (ap == "auto" && tod == "night"), cool = sc.hue > 180 && sc.hue < 320, th = themeNow(), y = S.settings.style, h = th.map { dark ? $0.dark ?? $0.h : $0.h } ?? (dark ? (cool ? 250 + (sc.hue - 180) / 4 : 298) : sc.hue), a = th?.a ?? sc.accent, k = th?.k ?? 1, j = th?.j ?? 1, r = y?.corners == "neat" ? 0.62 : y?.corners == "crisp" ? 0.28 : 1.0, voice = Voice(rawValue: y?.letters ?? "") ?? .serif, black = y?.black == true; let calm = S.settings.motion == "reduced" || (S.settings.motion != "full" && NSWorkspace.shared.accessibilityDisplayShouldReduceMotion)
  if T.calm != calm { T.calm = calm }; if T.r != r { T.r = r }; if T.voice != voice { T.voice = voice }; if T.h != h || T.a != a || T.k != k || T.j != j || T.black != black || T.dark != dark { let f = { T.h = h; T.a = a; T.k = k; T.j = j; T.black = black; T.dark = dark }; if store.ready && !calm { withAnimation(.easeInOut(duration: 0.35), f) } else { f() }; NSApp?.appearance = NSAppearance(named: dark ? .darkAqua : .aqua) } }
func greeting(_ min: Int, _ tod: String, _ picked: Bool) -> String { picked ? ["morning": "Good morning", "noon": "Good afternoon"][tod] ?? "Good evening" : min < 240 ? "Still up" : min < 720 ? "Good morning" : min < 1020 ? "Good afternoon" : "Good evening" }
func copyText(_ t: String, _ said: String) { if TEST { Tests.copied = t; return toast(said, icon: "copy") }; NSPasteboard.general.clearContents(); if NSPasteboard.general.setString(t, forType: .string) { toast(said, icon: "copy") } else { toast("Could not copy that") } }
// ── The focus timer ──
private var secs: Double { Date().timeIntervalSince1970 }
func leftNow(_ t: Clock_) -> Double { max(0, t.startedAt.map { t.left - (secs - $0) } ?? t.left) }
func startTimer(_ kind: SessionKind, _ label: String, _ minutes: Double, _ refId: String? = nil) { finishTimer(false); setTimer(Clock_(kind: kind, refId: refId, label: label, total: minutes * 60, left: minutes * 60, startedAt: secs)) }
func pauseTimer() { guard var t = ui.timer else { return }; if t.startedAt == nil { t.startedAt = secs } else { t.left = leftNow(t); t.startedAt = nil }; setTimer(t) }
/// Ends the timer and keeps whatever time was spent, down to a minute.
func finishTimer(_ complete: Bool) { guard let t = ui.timer else { return }; let spent = complete ? t.total / 60 : (t.total - leftNow(t)) / 60; setTimer(nil)
  if spent >= 1 { update { $0.logSession(t.kind, t.label, spent, t.refId) }; let m = jsRound(spent); toast(complete ? "\(t.label): \(m) minutes done" : "\(m) minute\(m == 1 ? "" : "s") saved", icon: "clock"); if complete { notify(t.label, "\(m) minutes done. Well earned.") } } }
func clock(_ s: Double) -> String { let x = Int(s.rounded(.up)), h = x / 3600, m = x % 3600 / 60; return "\(h > 0 ? "\(h):\(p2(m))" : "\(m)"):\(p2(x % 60))" }
/// Shows the running timer, twice a second while it runs. With `only`, it ticks just for the timer that belongs to that thing.
struct WithTimer<V: View>: View { var only: String?; @ViewBuilder let v: (Clock_?, Double, Bool) -> V; var body: some View { let t = ui.timer, on = t?.startedAt != nil; TimelineView(.periodic(from: .now, by: on && (only == nil || t?.refId == only) ? 0.5 : 3600)) { _ in v(t, t.map(leftNow) ?? 0, on) } } }
/// Whether the pictures move. They do while the app is in use, and stop soon after it's left alone, behind another app or out of sight. Stopped, the app does next to nothing.
@Observable final class Pace { enum Level { case full, sleep }; private(set) var level = Level.full; private(set) var gap = 1.0 / 30; @ObservationIgnored private var touched = Date.distantFuture.timeIntervalSince1970; @ObservationIgnored private var hidden = false; @ObservationIgnored private var timer: Timer?
  private static let naps = !TEST || ENV["DINLIPI_NAP"] == "1"
  func wake() { touched = secs; if level != .full { mark() } }
  func seen(_ v: Bool) { hidden = !v; touched = secs; mark() }
  func mark() { let low = ProcessInfo.processInfo.isLowPowerModeEnabled, rest = !(NSApp.isActive || TEST) ? 2.0 : low ? 5 : 20, l: Level = hidden || (Pace.naps && secs - touched > rest) ? .sleep : .full, g = low ? 0.05 : 1.0 / 30; if l != level { level = l }; if g != gap { gap = g }
    if l == .sleep { timer?.invalidate(); timer = nil } else if timer == nil && touched < 1e11 { timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in pace.mark() }; timer?.tolerance = 0.5 } }
  func start() { touched = secs; mark() } }
let pace = Pace()
