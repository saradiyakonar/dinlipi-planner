import SwiftUI
import UserNotifications
@testable import Core
@testable import Links
/// The planner's window. Test runs treat it as the one in use, without ever taking the keyboard from anything else.
final class PlannerWindow: NSWindow { private var watched = false; override var canBecomeKey: Bool { true }; override var canBecomeMain: Bool { true }; override var isKeyWindow: Bool { TEST || super.isKeyWindow }
  /// Puts the three round buttons where the sidebar leaves room for them.
  func placeButtons() { if !watched, let v = standardWindowButton(.closeButton) { watched = true; v.postsFrameChangedNotifications = true; NotificationCenter.default.addObserver(forName: NSView.frameDidChangeNotification, object: v, queue: nil) { [weak self] n in if let v = n.object as? NSView, v.frame.origin != NSPoint(x: 18, y: 17) { DispatchQueue.main.async { self?.placeButtons() } } } }
    guard !styleMask.contains(.fullScreen), let c = standardWindowButton(.closeButton), let bar = c.superview, let box = bar.superview else { return }; let tall = c.frame.height + 34; var f = box.frame; f.size.height = tall; f.origin.y = frame.height - tall; box.frame = f; var x = 18.0; for k in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] { if let b = standardWindowButton(k) { b.setFrameOrigin(NSPoint(x: x, y: 17)); x += 20 } } } }
/// Keeps the drawing the size of the window, and bigger or smaller when zoomed.
private struct Zoomed: View { @State private var z = Zoom.shared
  var body: some View { GeometryReader { g in let k = z.k, w = g.size.width / k, h = g.size.height / k; AppView().frame(width: w, height: h).scaleEffect(k, anchor: .topLeading).onChange(of: CGSize(width: w, height: h), initial: true) { _, v in if T.w != v.width { T.w = v.width }; if T.tall != v.height { T.tall = v.height } } }.ignoresSafeArea() } }
@Observable final class Zoom { static let shared = Zoom(); var n = 0 { didSet { Saver.keep("zoom", n) } }; var k: Double { pow(1.2, Double(n) / 2) } }
final class Host: NSObject, NSApplicationDelegate, NSWindowDelegate, UNUserNotificationCenterDelegate { var win: PlannerWindow!; private var quitting = false, lock: Int32 = -1
  private struct Box: Codable { var x: Double, y: Double, w: Double, h: Double }
  func applicationDidFinishLaunching(_ n: Notification) {
    guard alone() else { DistributedNotificationCenter.default().postNotificationName(.init(knock(Mac.dir) + ".show"), object: nil, deliverImmediately: true); NSApp.terminate(nil); return }
    do { try begin() } catch { let a = NSAlert(); a.messageText = "Your planner couldn’t be opened"; a.informativeText = "Nothing in it was changed. Check that your disk has space and that nothing else is using it, then open Dinlipi again."; NSLog("Dinlipi could not open: \(error)"); if !QUIET { a.runModal() }; exit(1) } }
  /// Only one copy uses a planner at a time. A second one brings the first to the front.
  private func alone() -> Bool { try? FileManager.default.createDirectory(at: Mac.dir, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700]); lock = Darwin.open(Mac.dir.appendingPathComponent("open.lock").path, O_CREAT | O_RDWR | O_CLOEXEC, 0o600); return lock < 0 || flock(lock, LOCK_EX | LOCK_NB) == 0 }
  private func begin() throws { let k = try Keeper(Mac.dir); Saver.keeper = k; var s = try k.load(), came = false; if let o = Mac.older, let was = try k.bringOver(from: o) { s = was; came = true }
    let old = s.settings.layout == nil && s.profile.onboarded; if s.profile.onboarded, (s.settings.layout ?? 0) < 3, Saver.kept("news", String.self) == nil { Saver.keep("news", "kitchen") }; bringUp(&s); store.s = s; ui.day = today(); ui.min = minuteOf(now()); ui.timer = Saver.kept("timer"); Zoom.shared.n = Saver.kept("zoom") ?? 0; openDesk(); if let p = s.settings.start, isOn(p), PAGES.contains(where: { $0.id == p }) { ui.page = p }; setLook(); store.ready = true; if old { update { _ in } }; Menus.set(); open(); if let t = k.note { toast(t) } else if came && s.profile.onboarded { toast("Your planner is all here", sub: "Brought over from the older app, which still has its own copy.", icon: "check") }
    pace.start(); Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in tick() }.tolerance = 1
    NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .leftMouseDown, .rightMouseDown, .mouseMoved, .scrollWheel, .leftMouseDragged]) { e in pace.wake(); if e.type == .keyDown && self.keys(e) { return nil }; if e.type == .leftMouseDown { self.leave(e) }; return e }
    let box = Unmanaged.passUnretained(self).toOpaque(); CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), box, { _, _, _, _, _ in DispatchQueue.main.async { takeClaude() } }, knock(Mac.dir) as CFString, nil, .deliverImmediately)
    DistributedNotificationCenter.default().addObserver(forName: .init(knock(Mac.dir) + ".show"), object: nil, queue: .main) { _ in self.show() }
    NSWorkspace.shared.notificationCenter.addObserver(forName: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification, object: nil, queue: .main) { _ in setLook() }
    if Bundle.main.bundleIdentifier != nil && !TEST { UNUserNotificationCenter.current().delegate = self }; if TEST { Driver.start(win) } }
  /// Sheets and menus have first say. The page's own shortcuts wait until they're closed.
  private func keys(_ e: NSEvent) -> Bool { if KeyStack.shared.take(e) { return true }; guard e.modifierFlags.contains(.command), !e.modifierFlags.contains(.option), !KeyStack.shared.busy, S.profile.onboarded, e.charactersIgnoringModifiers == "k" || e.charactersIgnoringModifiers == "j" else { return false }; if e.charactersIgnoringModifiers == "j" { ui.tell = true } else { ui.add = true }; return true }
  /// The Mac's own screen, which is the only one tests may use.
  static var laptop: NSScreen? { NSScreen.screens.first { CGDisplayIsBuiltin(($0.deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID) ?? 0) != 0 } ?? NSScreen.main }
  private func open() {
    let home = Host.laptop, b: Box? = Saver.kept("window"); var f = NSRect(x: 0, y: 0, width: 1440, height: 920), placed = false
    if let b, b.w > 900, b.h > 600 { f.size = NSSize(width: b.w, height: b.h); let r = NSRect(x: b.x, y: b.y, width: b.w, height: b.h); if NSScreen.screens.contains(where: { r.minX < $0.frame.maxX - 80 && r.maxX > $0.frame.minX + 80 && r.maxY <= $0.frame.maxY + 10 && r.maxY > $0.frame.minY + 80 }) { f.origin = r.origin; placed = true } }
    if QUIET, let v = home?.visibleFrame { f.size.width = min(f.width, v.width); f.size.height = min(f.height, v.height); f.origin = NSPoint(x: v.minX, y: v.maxY - f.height); placed = true }
    win = PlannerWindow(contentRect: f, styleMask: [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView], backing: .buffered, defer: false); win.title = "Dinlipi"; win.titleVisibility = .hidden; win.titlebarAppearsTransparent = true; win.titlebarSeparatorStyle = .none; win.isReleasedWhenClosed = false; win.minSize = NSSize(width: 1080, height: 700); win.delegate = self; win.collectionBehavior = [.fullScreenPrimary]; win.tabbingMode = .disallowed; win.backgroundColor = NSColor(T.bg); win.acceptsMouseMovedEvents = true
    let v = NSHostingView(rootView: Zoomed()); v.sizingOptions = []; v.safeAreaRegions = []; win.contentView = v; if !placed { win.center(); if let s = (win.screen ?? home)?.visibleFrame, win.frame.height > s.height || win.frame.width > s.width { win.setFrame(win.frame.intersection(s), display: true) } }; win.placeButtons(); show() }
  /// Clicking anywhere else finishes with the box being typed in, so what was typed is kept.
  private func leave(_ e: NSEvent) { guard e.window === win, let t = win.firstResponder as? NSTextView, !(t is PageText) else { return }; let box: NSView = t.isFieldEditor ? (t.delegate as? NSView ?? t) : (t.enclosingScrollView ?? t); if !box.convert(box.bounds, to: nil).insetBy(dx: -14, dy: -11).contains(e.locationInWindow) { win.makeFirstResponder(nil) } }
  func show() { guard win != nil else { return }; if win.isMiniaturized { win.deminiaturize(nil) }; if QUIET { win.orderFrontRegardless() } else { win.makeKeyAndOrderFront(nil); NSApp.activate() }; pace.seen(true) }
  private func keep() { if win.isMiniaturized || win.styleMask.contains(.fullScreen) { return }; let f = win.frame; Saver.keep("window", Box(x: f.minX, y: f.minY, w: f.width, h: f.height)) }
  /// Closing the window keeps the planner in the Dock, so reminders still arrive.
  func windowShouldClose(_ w: NSWindow) -> Bool { keep(); if win.styleMask.contains(.fullScreen) { win.toggleFullScreen(nil); hideNext = true } else { win.orderOut(nil); pace.seen(false) }; return false }
  private var hideNext = false
  func windowDidExitFullScreen(_ n: Notification) { win.placeButtons(); if hideNext { hideNext = false; win.orderOut(nil); pace.seen(false) } }
  func windowDidResize(_ n: Notification) { win.placeButtons() }
  func windowDidEndLiveResize(_ n: Notification) { keep() }; func windowDidMove(_ n: Notification) { win.placeButtons() }
  func windowDidBecomeKey(_ n: Notification) { win.placeButtons() }; func windowDidResignKey(_ n: Notification) { win.placeButtons() }
  func windowDidMiniaturize(_ n: Notification) { pace.seen(false) }; func windowDidDeminiaturize(_ n: Notification) { pace.seen(true) }
  func windowDidChangeOcclusionState(_ n: Notification) { if !TEST { pace.seen(win.occlusionState.contains(.visible)) } }
  func applicationDidBecomeActive(_ n: Notification) { pace.wake(); tick(); cameBack() }
  func applicationShouldHandleReopen(_ a: NSApplication, hasVisibleWindows v: Bool) -> Bool { show(); return false }
  func applicationShouldTerminateAfterLastWindowClosed(_ a: NSApplication) -> Bool { false }
  func applicationWillTerminate(_ n: Notification) { if Saver.keeper != nil { if win != nil { keep() }; Saver.now() } }
  func userNotificationCenter(_ c: UNUserNotificationCenter, willPresent n: UNNotification) async -> UNNotificationPresentationOptions { [.banner, .sound] }
  func userNotificationCenter(_ c: UNUserNotificationCenter, didReceive r: UNNotificationResponse) async { let o = r.notification.request.content.userInfo as? [String: String] ?? [:]; await MainActor.run { tapped(o) } }
  /// A notification was pressed.
  func tapped(_ o: [String: String]) { show(); if let d = o["evening"] { lookBack(d) } }
}
/// The bar at the top of the screen. Only pages that are turned on are in it, numbered in the order they appear.
final class Menus: NSObject, NSMenuItemValidation { static let one = Menus()
  private func item(_ t: String, _ k: String = "", _ act: Selector, _ data: String? = nil, mods: NSEvent.ModifierFlags = .command, to: AnyObject? = nil) -> NSMenuItem { let i = NSMenuItem(title: t, action: act, keyEquivalent: k); i.keyEquivalentModifierMask = mods; i.representedObject = data; i.target = to; return i }
  private func mine(_ t: String, _ id: String, _ k: String = "", mods: NSEvent.ModifierFlags = .command) -> NSMenuItem { item(t, k, #selector(pick(_:)), id, mods: mods, to: self) }
  static func set() { let m = NSMenu(), o = one, line = { NSMenuItem.separator() }
    func top(_ t: String, _ l: [NSMenuItem]) -> NSMenu { let s = NSMenu(title: t); l.forEach(s.addItem); let i = NSMenuItem(title: t, action: nil, keyEquivalent: ""); i.submenu = s; m.addItem(i); return s }
    _ = top("Dinlipi", [o.item("About Dinlipi", "", #selector(NSApplication.orderFrontStandardAboutPanel(_:))), line(), o.mine("Settings…", "go:settings", ","), line(), o.item("Hide Dinlipi", "h", #selector(NSApplication.hide(_:))), o.item("Hide Others", "h", #selector(NSApplication.hideOtherApplications(_:)), mods: [.command, .option]), o.item("Show All", "", #selector(NSApplication.unhideAllApplications(_:))), line(), o.item("Quit Dinlipi", "q", #selector(NSApplication.terminate(_:)))])
    _ = top("File", [o.mine("Quick add…", "add", "n"), o.mine("Tell or ask Dinlipi…", "tell", "j"), o.mine("The week ahead", "ahead"), o.mine("How today went", "evening"), line(), o.mine("Save a copy…", "export"), o.mine("Show planner files", "files"), line(), o.item("Close", "w", #selector(NSWindow.performClose(_:)))])
    _ = top("Edit", [o.item("Undo", "z", Selector(("undo:"))), o.item("Redo", "z", Selector(("redo:")), mods: [.command, .shift]), line(), o.item("Cut", "x", #selector(NSText.cut(_:))), o.item("Copy", "c", #selector(NSText.copy(_:))), o.item("Paste", "v", #selector(NSText.paste(_:))), o.item("Delete", "", #selector(NSText.delete(_:))), o.item("Select All", "a", #selector(NSText.selectAll(_:)))])
    // Home came later. Until the pages are put in an order of their own, the others keep the numbers they've always had.
    let nums = S.settings.order == nil ? pagesNow.filter { $0.id != "home" } + pagesNow.filter { $0.id == "home" } : pagesNow
    _ = top("Go", pagesNow.flatMap { p in let i = nums.firstIndex { $0.id == p.id } ?? 99; return [o.mine(p.name, "go:" + p.id, i < 9 ? "\(i + 1)" : i == 9 ? "0" : "")] + (p.id == "meals" ? [o.mine("Recipes", "recipes"), o.mine("Kitchen", "kitchen")] : p.id == "work" ? [o.mine("Personal projects", "personal")] : []) })
    _ = top("View", [o.mine("Actual Size", "zoom0", "0", mods: [.command, .shift]), o.mine("Zoom In", "zoom+", "+"), o.mine("Zoom Out", "zoom-", "-"), line(), o.item("Enter Full Screen", "f", #selector(NSWindow.toggleFullScreen(_:)), mods: [.command, .control])])
    let w = top("Window", [o.item("Minimize", "m", #selector(NSWindow.performMiniaturize(_:))), o.item("Zoom", "", #selector(NSWindow.performZoom(_:))), line(), o.item("Bring All to Front", "", #selector(NSApplication.arrangeInFront(_:)))]); NSApp.mainMenu = m; NSApp.windowsMenu = w }
  func validateMenuItem(_ i: NSMenuItem) -> Bool { let id = i.representedObject as? String ?? ""; return id.hasPrefix("zoom") || id == "files" || S.profile.onboarded && !KeyStack.shared.busy }
  @objc func pick(_ i: NSMenuItem) { Menus.run(i.representedObject as? String ?? "") }
  static func run(_ id: String) { switch id { case "add": host.show(); ui.add = true; case "tell": host.show(); ui.tell = true; case "ahead": host.show(); ui.ahead = true; case "evening": host.show(); lookBack(ui.day); case "kitchen": host.show(); goKitchen(); case "export": exportNow(); case "files": if !TEST { NSWorkspace.shared.open(Mac.dir) }; case "recipes": host.show(); goRecipes(); case "personal": host.show(); goPersonal(); case "zoom0": Zoom.shared.n = 0; case "zoom+": Zoom.shared.n = min(6, Zoom.shared.n + 1); case "zoom-": Zoom.shared.n = max(-4, Zoom.shared.n - 1); default: if id.hasPrefix("go:") { host.show(); go(id.from(3)) } } } }
let host = Host()
