import SwiftUI
import AppKit
@testable import Core
@testable import Links
@testable import Pictures
// ── Pictures the app keeps or fetches: recipe photos and book covers ──
/// Pictures already opened, so a page of them doesn't read the disk again.
private let kept: NSCache<NSString, CGImage> = { let c = NSCache<NSString, CGImage>(); c.totalCostLimit = 160 << 20; return c }()
private func hold(_ k: String, _ i: CGImage?) -> CGImage? { if let i { kept.setObject(i, forKey: k as NSString, cost: i.width * i.height * 4) }; return i }
/// Fills its box with a picture. `x` and `y` say which part to keep when it doesn't fit, as in the photo's settings.
struct Fill: View { let i: CGImage; var x = 50.0, y = 50.0
  var body: some View { GeometryReader { g in let w = Double(i.width), h = Double(i.height), k = max(g.size.width / w, g.size.height / h), W = w * k, H = h * k; Image(decorative: i, scale: 1).resizable().interpolation(.high).frame(width: W, height: H).offset(x: (g.size.width - W) * x / 100, y: (g.size.height - H) * y / 100) }.clipped() } }
/// A picture that arrives in its own time, with something to show until then, or instead.
struct Loads<E: View>: View { let key: String; var x = 50.0, y = 50.0; let get: @Sendable () async -> Data?; var most = 1800; @ViewBuilder let none: () -> E; @State private var pic: CGImage?; @State private var got = ""
  var body: some View { ZStack { if got == key || kept.object(forKey: key as NSString) != nil, let p = got == key ? pic : kept.object(forKey: key as NSString) { Fill(i: p, x: x, y: y) } else { none() } }
    .task(id: key) { if let p = kept.object(forKey: key as NSString) { pic = p; got = key; return }; let g = get, m = most; let i = await Task.detached { await g().flatMap { picture($0, m) } }.value; if Task.isCancelled { return }; pic = hold(key, i); got = key } } }
/// A recipe photo, by its name on disk.
struct PhotoView<E: View>: View { let p: Photo; var most = 1200; @ViewBuilder let none: () -> E
  var body: some View { let id = p.id, shelf = Mac.shelf; Loads(key: "p\(most):\(id)", x: p.x, y: p.y, get: { shelf.read(id) }, most: most, none: none) } }
/// A book's real cover.
struct CoverView<E: View>: View { let n: Int; var small = false; @ViewBuilder let none: () -> E
  var body: some View { let n = n, small = small, c = Mac.covers; Loads(key: "c\(small ? "s" : ""):\(n)", get: { try? await c.picture(n, small: small) }, most: 1000, none: none) } }
// ── Book covers ──
/// Only the title, author and language leave this Mac, and only while the switch in Settings is on.
@MainActor func canFind() -> Bool { S.settings.bookCovers && Mac.bookWeb }
func wantOf(_ title: String, _ author: String, _ lang: String) -> WantBook { WantBook(title: title.trim, author: author.trim, lang: lang) }
private var tried = Set<String>(), filling = false
/// Books already on the shelf get their real cover, one at a time. A book given a drawn cover (0) is left alone.
@MainActor func fillCovers() { if filling { return }; filling = true; later { defer { filling = false }
  func sig(_ b: Book) -> String { "\(b.title)|\(b.author)|\(b.lang)" }
  while canFind(), !S.profile.sample, let b = S.books.first(where: { $0.cover == nil && !tried.contains(sig($0)) }) { let k = sig(b); tried.insert(k)
    guard let id = try? await Mac.covers.match(wantOf(b.title, b.author, b.lang)) else { DispatchQueue.main.asyncAfter(deadline: .now() + 600) { tried.remove(k); fillCovers() }; return }
    if id > 0 { update { p in for i in p.books.indices where p.books[i].cover == nil && sig(p.books[i]) == k { p.books[i].cover = id } } }; await rest(700) } } }
// ── Recipe photos ──
func keepPhoto(_ d: Data, by: String = "", page: String = "") async throws -> Photo { let s = Mac.shelf; return try await Task.detached { try s.add(d, by: by, page: page) }.value }
/// An illustration, saved the same way as a photo so it can be moved about, backed up and shown like one.
func keepPainting(_ i: CGImage) async throws -> Photo { let s = Mac.shelf; return try await Task.detached { guard let j = jpeg(i, 0.93) else { throw Why("not drawn") }; return Photo(id: try s.keep(j)) }.value }
func takePhoto(_ n: Int) async throws -> Photo { let g = try await Mac.photos.take(n); return try await keepPhoto(g.bytes, by: g.by, page: g.page) }
/// Nothing back means the link has no picture. It throws when the link can't be reached.
func linkPhoto(_ u: String) async throws -> Photo? { guard let g = try await Mac.photos.link(u) else { return nil }; return try await keepPhoto(g.bytes, by: g.by, page: g.page) }
func asLink(_ t: String) -> String? { let s = t.trim; if let m = rx(#"\bhttps?:\/\/\S+"#, "i").match(s) { return m.all }; return rx(#"^www\.\S+\.\S+$"#, "i").test(s) ? "https://" + s : nil }
/// What was dropped or pasted: a picture itself, or the address of one dragged out of a web page.
enum Carried { case pic(Data, String = ""), link(String) }
func carried(_ b: NSPasteboard) -> Carried? {
  if let l = b.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL], !l.isEmpty { return l.first { rx(#"\.(heic|heif|jpe?g|png|webp|gif|avif|tiff?)$"#, "i").test($0.lastPathComponent) }.flatMap { u in (try? Data(contentsOf: u)).map { .pic($0, u.lastPathComponent) } } }
  if let h = b.string(forType: .html), let m = rx(#"<img[^>]+src=["']([^"']+)"#, "i").match(h), let s = m[1]?.replacingOccurrences(of: "&amp;", with: "&"), rx("^(https?:|data:image)", "i").test(s) { return s.hasPrefix("data:") ? (try? Data(contentsOf: URL(string: s)!)).map { .pic($0) } : .link(s) }
  for t in [NSPasteboard.PasteboardType.png, .tiff, .init("public.jpeg"), .init("public.heic")] { if let d = b.data(forType: t) { return .pic(d) } }
  if let u = b.string(forType: .URL) ?? b.string(forType: .string), let l = asLink(u) { return .link(l) }; return nil }
// ── Nudges ──
struct Ping { let key: String, title: String, body: String }
/// Everything worth a nudge at this minute. Keys make sure each is only ever sent once.
func pings(_ s: Planner, _ day: ISO, _ min: Int) -> [Ping] { var o: [Ping] = []; let n = s.settings.notify, off = isOff(s, day), on = { (p: String) in !s.settings.hidden.contains(p) }
  if n.events && on("calendar") { for e in eventsOn(s, day) { if off && e.area == .work && (e.repeat != .none || e.out?.repeats == true) { continue }; if let st = e.start, min >= st - 10, min < st + 1 { let m = st - min; o.append(Ping(key: "e:\(e.id):\(day)", title: e.title, body: m > 0 ? "In \(m) minute\(m == 1 ? "" : "s"), at \(fmtTime(st))." : "Starting now.")) } } }
  if n.plan == true && !off { for b in s.plans[day]?.blocks ?? [] where min >= b.start && min < b.start + 2 && b.what != .rest && blockLives(s, b) && !blockDone(s, b, day) { o.append(Ping(key: "p:\(b.id):\(b.start):\(day)", title: blockTitle(s, b, day), body: "Until \(fmtTime(b.end)).")) } }
  if n.events && min >= 540 && min < 1260 { for m in marksNear(s, day) { let d = markOn(m, day), k = diffDays(day, d); if k == m.ahead || k == 0 { o.append(Ping(key: "m:\(m.id):\(d):\(k)", title: m.kind == .birthday ? "\(m.name): birthday \(k == 0 ? "today" : relLow(d, day))" : m.name, body: k == 0 ? "It’s today." : "In \(plural(k, "day")), on \(fmtLong(d)).")) } } }
  if n.bills && on("money") && min >= 540 && min < 1260 { let t = addDays(day, 1); for x in duesIn(s, ym(day)) + (ym(t) != ym(day) ? duesIn(s, ym(t)) : []) where !x.paid && (x.date == day || x.date == t) { o.append(Ping(key: "b:\(x.id):\(x.date):\(day)", title: "\(x.name) is due \(x.date == day ? "today" : "tomorrow")", body: inr(x.amount))) } }
  if n.water && !off && min >= 660 && min <= 1200 && min % 120 < 2 { let have = s.water[day] ?? 0, g = s.habits.first { $0.link == .water }.map { habitTarget(s, $0) } ?? s.profile.waterGoal; if have < g * Double(min - 480) / 780 { o.append(Ping(key: "w:\(day):\(min / 120)", title: "Time for some water", body: "\(Core.num(have)) of \(Core.num(g)) glasses so far.")) } }
  return o }
func sendPings() { let seen: [String] = Saver.kept("pinged") ?? [], fresh = pings(S, ui.day, ui.min).filter { !seen.contains($0.key) }; if fresh.isEmpty { return }; for p in fresh { notify(p.title, p.body) }; Saver.keep("pinged", Array((seen + fresh.map(\.key)).suffix(200))) }
