import CryptoKit
import Foundation
import ImageIO
import UniformTypeIdentifiers
@testable import Core
// Photos for recipes. They come from your own files, from a link you give, or from three free photo collections.
// Only the words searched for are sent, and only when search is pressed.
private func bare(_ s: String) -> String { rx(#"[^\p{L}\p{M}\p{N}]+"#).sub(rx(#"[’']s\b"#).sub(rx("[\u{300}-\u{36f}]").sub(s.decomposedStringWithCompatibilityMapping, "").low, ""), " ").trim }
private let FILLER = Set("the and with for from my our best easy quick simple homemade recipe style maa ma mom mum mama didu dida thakuma nani dadi amma a an of in on no ever".parts(" "))
/// "Maa's easy banana bread" is a search for banana bread.
func photoWords(_ s: String) -> [String] { let w = bare(s).parts(" ").filter { !$0.isEmpty }, k = w.filter { !FILLER.contains($0) }; return k.isEmpty ? w : k }
private func stem(_ w: String) -> String { rx("(es|s)$").sub(rx("(ies|y)$").sub(w, "i"), "") }
private func entity(_ s: String) -> String {
  func ch(_ n: UInt32?) -> String { n.flatMap(Unicode.Scalar.init).map { String(Character($0)) } ?? "" }
  var t = rx(#"&#(\d+);"#).sub(s) { ch(UInt32($0[1]!)) }; t = rx(#"&#x([\da-f]+);"#, "i").sub(t) { ch(UInt32($0[1]!, radix: 16)) }; for (a, b) in [("&quot;", "\""), ("&apos;", "’"), ("&lsquo;", "’"), ("&rsquo;", "’"), ("&lt;", "<"), ("&gt;", ">"), ("&nbsp;", " "), ("&amp;", "&")] { t = t.replacingOccurrences(of: a, with: b) }; return t }
private func textOf(_ s: Any?) -> String { rx(#"\s+"#).sub(entity(rx("<[^>]*>").sub(s as? String ?? "", "")), " ").trim }
func webUrl(_ s: Any?) -> URL? { guard let s = s as? String, let u = URL(string: s), ["http", "https"].contains(u.scheme?.low ?? ""), u.host?.isEmpty == false else { return nil }; return u }
/// The kinds of picture the planner can open. A web page or anything else is turned away.
func isPicture(_ d: Data?) -> Bool { guard let d, d.count > 60 else { return false }; let b = [UInt8](d.prefix(12)); func at(_ i: Int, _ s: String) -> Bool { Array(b[i..<(i + s.utf8.count)]) == Array(s.utf8) }; return (b[0] == 0xff && b[1] == 0xd8) || b.starts(with: [0x89, 0x50, 0x4e, 0x47]) || at(0, "GIF8") || (at(0, "RIFF") && at(8, "WEBP")) || at(4, "ftyp") }
/// The picture a web page says stands for it.
func pageImage(_ html: String, _ at: String) -> String? {
  var seen: [String: String] = [:]; for m in rx(#"<meta\b[^>]*>"#, "i").all(html) { func a(_ n: String) -> String { rx("\\b\(n)\\s*=\\s*(?:\"([^\"]*)\"|'([^']*)'|([^\\s>]+))", "i").match(m.all).map { $0[1] ?? $0[2] ?? $0[3] ?? "" } ?? "" }; let k = (a("property").orNil ?? a("name")).low, v = entity(a("content")).trim; if !v.isEmpty && seen[k] == nil { seen[k] = v } }
  for k in ["og:image:secure_url", "og:image", "og:image:url", "twitter:image", "twitter:image:src"] { if let s = seen[k], let u = URL(string: s, relativeTo: URL(string: at)), let w = webUrl(u.absoluteString) { return w.absoluteString } }; return nil
}
struct FoundPhoto: Codable, Equatable, Sendable, Identifiable { var n: Int, title: String, by: String, wide: Bool; var id: Int { n } }
struct GotPhoto: Equatable, Sendable { var bytes: Data, by: String, page: String }
private struct Pic: Sendable { var title: String, thumb: String, full: String, by: String, page: String, wide: Bool }
private let BIG = 30_000_000, ID = Rx("^[0-9a-f]{24}$")
/// Opens a picture at a sensible size and saves it as a JPEG, which also drops the place and camera details phones hide in photos.
func tidyPhoto(_ d: Data, _ max: Int = 1800, _ quality: Double = 0.87) -> Data? { picture(d, max).flatMap { jpeg($0, quality) } }
func picture(_ d: Data, _ max: Int) -> CGImage? { guard let s = CGImageSourceCreateWithData(d as CFData, nil), let z = sizeOf(d) else { return nil }; return CGImageSourceCreateThumbnailAtIndex(s, 0, [kCGImageSourceCreateThumbnailFromImageAlways: true, kCGImageSourceCreateThumbnailWithTransform: true, kCGImageSourceShouldCacheImmediately: true, kCGImageSourceThumbnailMaxPixelSize: min(Double(max), Swift.max(z.width, z.height))] as CFDictionary) }
func jpeg(_ i: CGImage, _ quality: Double) -> Data? {
  guard let c = CGContext(data: nil, width: i.width, height: i.height, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { return nil }; let r = CGRect(x: 0, y: 0, width: i.width, height: i.height); c.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1)); c.fill(r); c.interpolationQuality = .high; c.draw(i, in: r)
  let out = NSMutableData(); guard let m = c.makeImage(), let o = CGImageDestinationCreateWithData(out, UTType.jpeg.identifier as CFString, 1, nil) else { return nil }; CGImageDestinationAddImage(o, m, [kCGImageDestinationLossyCompressionQuality: quality] as CFDictionary); return CGImageDestinationFinalize(o) ? out as Data : nil }
/// Where the pictures are kept: each is a file named after what's in it, so the same one is never kept twice.
struct PhotoShelf: Sendable { let dir: URL
  func file(_ id: String) -> URL { dir.appendingPathComponent("photos/\(id).jpg") }
  static func name(_ d: Data) -> String { SHA256.hash(data: d).map { String(format: "%02x", $0) }.joined().cut(24) }
  func keep(_ d: Data) throws -> String { if !isPicture(d) || d.count > BIG { throw Why("not a picture") }; let id = PhotoShelf.name(d), f = file(id); if !FileManager.default.fileExists(atPath: f.path) { try FileManager.default.createDirectory(at: f.deletingLastPathComponent(), withIntermediateDirectories: true); try d.write(to: f, options: .atomic) }; return id }
  func read(_ id: String) -> Data? { ID.test(id) ? try? Data(contentsOf: file(id)) : nil }
  /// Opened, tidied and kept, ready to put on a recipe.
  func add(_ d: Data, by: String = "", page: String = "") throws -> Photo { guard let j = tidyPhoto(d) else { throw Why("not a picture") }; return Photo(id: try keep(j), by: by.orNil, page: page.orNil) }
  private func used(_ s: Json) -> [String] { (s.l("recipes").flatMap { [$0.o("card").s("id"), $0.o("cover").s("id")] } + s.l("pages").flatMap { p in [p.o("cover").s("id")] + p.l("body").map { $0.o("pic").s("id") } }).filter(ID.test).unique }
  // Backups carry the pictures inside them.
  func pack(_ d: Data) -> Data { guard var s = (try? json(d)) as? Json else { return d }; var p: [String: String] = [:]; for id in used(s) { if let b = read(id) { p[id] = b.base64EncodedString() } }; if p.isEmpty { return d }; s["photos"] = p; return (try? JSONSerialization.data(withJSONObject: s, options: [.prettyPrinted, .withoutEscapingSlashes])) ?? d }
  func unpack(_ d: Data) -> Data { guard var s = (try? json(d)) as? Json, let p = s["photos"] as? Json else { return d }; for (id, v) in p { if let b = Data(base64Encoded: v as? String ?? ""), ID.test(id), PhotoShelf.name(b) == id { _ = try? keep(b) } }; s["photos"] = nil; return data(s) }
}
actor PhotoFinder { let fetch: Fetch, meals: String, open: String, commons: String, wait: Double, patience: Double
  init(fetch: @escaping Fetch, base: String? = nil, wait: Double = 1.3, patience: Double = 3.5) { self.fetch = fetch; self.wait = wait; self.patience = patience; meals = base.map { $0 + "/meals" } ?? "https://www.themealdb.com/api/json/v1/1/search.php"; open = base.map { $0 + "/open" } ?? "https://api.openverse.org/v1/images/"; commons = base.map { $0 + "/commons" } ?? "https://commons.wikimedia.org/w/api.php" }
  private func get(_ u: String, _ secs: Double = 9) async throws -> Reply { let r = try await fetch(WebAsk(url: u, headers: ["User-Agent": "RecipePhotos/1.0"], timeout: secs)); if !r.ok { throw Why("status \(r.status)") }; if r.body.count > BIG { throw Why("too big") }; return r }
  private func ask(_ u: String) async throws -> Json { try json(try await get(u).body) as? Json ?? [:] }
  private var found: [Int: Pic] = [:], memo: [String: [FoundPhoto]] = [:], small: [Int: Data] = [:], last = 0
  private func fits(_ x: Json) -> Bool { let w = Double(x.n("width")), h = Double(x.n("height")); return w >= 480 && h >= 320 && w / h < 2.6 && w / h > 0.45 }
  private func wide(_ x: Json) -> Bool { Double(x.n("width")) >= Double(x.n("height")) * 1.2 }
  private func fromMeals(_ q: String) async throws -> [Pic] {
    func go(_ t: String) async throws -> [Json] { try await ask("\(meals)?\(query([("s", t)]))").l("meals") }; let w = photoWords(q); var l = try await go(w.joined(separator: " ")); if l.isEmpty && w.count > 1 { l = Array(try await go(w.last!).prefix(30)) }
    return l.filter { !$0.s("strMeal").isEmpty && webUrl($0["strMealThumb"]) != nil }.map { Pic(title: $0.s("strMeal"), thumb: $0.s("strMealThumb") + "/medium", full: $0.s("strMealThumb"), by: "TheMealDB", page: "https://www.themealdb.com/meal/" + ("\($0["idMeal"] ?? "")".addingPercentEncoding(withAllowedCharacters: .alphanumerics) ?? ""), wide: false) } }
  private func fromOpen(_ q: String) async throws -> [Pic] { try await ask("\(open)?\(query([("q", photoWords(q).joined(separator: " ")), ("page_size", "20"), ("mature", "false")]))").l("results").filter { $0.s("source") != "wikimedia" && webUrl($0["url"]) != nil && webUrl($0["thumbnail"]) != nil && fits($0) }.map { x in let l = x.s("license"); return Pic(title: x.s("title"), thumb: x.s("thumbnail"), full: x.s("url"), by: [textOf(x["creator"]), l.isEmpty ? "" : l == "cc0" || l == "pdm" ? "public domain" : "CC " + l.uppercased()].filter { !$0.isEmpty }.joined(separator: ", "), page: webUrl(x["foreign_landing_url"])?.absoluteString ?? "", wide: wide(x)) } }
  private func fromCommons(_ q: String, _ tries: Int = 3) async throws -> [Pic] {
    // It turns people away for a second or two when it's busy.
    let d: Json; do { d = try await ask("\(commons)?\(query([("action", "query"), ("format", "json"), ("generator", "search"), ("gsrnamespace", "6"), ("gsrlimit", "24"), ("gsrsearch", photoWords(q).joined(separator: " ") + " filetype:bitmap"), ("prop", "imageinfo"), ("iiprop", "url|size|mime|extmetadata"), ("iiurlwidth", "500"), ("iiextmetadatafilter", "Artist|LicenseShortName")]))"); if d["error"] != nil { throw Why("busy") } } catch let e as Why where tries > 1 && rx("^(busy|status)").test(e.why) { try await Task.sleep(for: .seconds(Double(4 - tries) * wait)); return try await fromCommons(q, tries - 1) }
    let pages = d.o("query").o("pages").values.compactMap { $0 as? Json }.sorted { $0.n("index") < $1.n("index") }
    return pages.compactMap { p in guard let i = p.l("imageinfo").first, rx("^image/(jpeg|png|webp)$").test(i.s("mime")), webUrl(i["url"]) != nil, fits(i) else { return nil }; let t = webUrl(i["thumburl"]) != nil ? i.s("thumburl") : i.s("url"), m = i.o("extmetadata"); return Pic(title: rx(#"\.\w+$"#).sub(rx("^File:").sub(p.s("title"), ""), ""), thumb: t, full: i.n("width") > 1920 && t.contains("/500px-") ? t.replacingOccurrences(of: "/500px-", with: "/1920px-") : i.s("url"), by: [textOf(m.o("Artist")["value"]).cut(60), textOf(m.o("LicenseShortName")["value"])].filter { !$0.isEmpty }.joined(separator: ", "), page: webUrl(i["descriptionurl"])?.absoluteString ?? "", wide: wide(i)) } }
  private struct Ranked { var out: [Pic] = [], seen = Set<String>() }
  private func rank(_ got: [Result<[Pic], Error>?], _ w: [String]) -> Ranked {
    func score(_ x: Pic) -> Double { let t = photoWords(x.title).map(stem); return Double(w.filter { k in t.contains { $0 == k || (k.count > 3 && $0.hasPrefix(k)) } }.count) / Double(w.count) }
    var r = Ranked(), ranks: [[(Int, [Pic])]] = [[], []]; for (s, g) in got.enumerated() { for x in (try? g?.get()) ?? [] { let v = score(x); if v == 0 || (s == 0 && v < 0.5) || r.seen.contains(x.full) { continue }; r.seen.insert(x.full); let k = v == 1 ? 0 : 1; if let i = ranks[k].firstIndex(where: { $0.0 == s }) { ranks[k][i].1.append(x) } else { ranks[k].append((s, [x])) } } }
    for m in ranks { var i = 0; while m.contains(where: { $0.1.count > i }) { for (_, l) in m where l.count > i { r.out.append(l[i]) }; i += 1 } }; return r }
  /// All three are asked at once. What names the whole dish comes first, taken in turn from each so no one source fills the page.
  func find(_ q: String) async throws -> [FoundPhoto] {
    let w = photoWords(q).map(stem).filter { !$0.isEmpty }; if w.isEmpty { return [] }; let key = w.joined(separator: " "); if let m = memo[key] { return m }
    var got = [Result<[Pic], Error>?](repeating: nil, count: 3); let (feed, put) = AsyncStream<(Int, Result<[Pic], Error>)?>.makeStream()
    let jobs = [Task { put.yield((0, await catching { try await self.fromMeals(q) })) }, Task { put.yield((1, await catching { try await self.fromOpen(q) })) }, Task { put.yield((2, await catching { try await self.fromCommons(q) })) }], clock = Task { [patience] in try? await Task.sleep(for: .seconds(patience)); put.yield(nil) }; defer { clock.cancel(); jobs.forEach { $0.cancel() } }
    // One slow source shouldn't hold up what the others already found.
    var late = false; for await x in feed { if let (k, r) = x { got[k] = r } else { late = true }; if got.allSatisfy({ $0 != nil }) || (late && !rank(got, w).out.isEmpty) { break } }
    let slow = got.contains { $0 == nil }; var r = rank(got, w), down: Error? = slow ? Why("slow") : nil; for case .failure(let e)? in got { down = down ?? e }; if got.allSatisfy({ if case .failure? = $0 { return true }; return false }) { throw down! }
    // "Smoky roast pumpkin soup" may be too exact. "Pumpkin soup" isn't.
    if r.out.count < 6 && w.count > 2 && !(slow && !r.out.isEmpty) { for m in (try? await find(photoWords(q).suffix(2).joined(separator: " "))) ?? [] { if let x = found[m.n], !r.seen.contains(x.full) { r.seen.insert(x.full); r.out.append(x) } } }
    if r.out.isEmpty, let down { throw down }
    let out = r.out.prefix(30).map { x -> FoundPhoto in last += 1; found[last] = x; return FoundPhoto(n: last, title: x.title.cut(120), by: x.by, wide: x.wide) }; if down == nil { memo[key] = out }; return out }
  /// The small picture in the results.
  func thumb(_ n: Int) async -> Data? { if let d = small[n] { return d }; guard let x = found[n], let d = try? await get(x.thumb, 15).body, isPicture(d) else { return nil }; if small.count > 240 { small.removeValue(forKey: small.keys.min()!) }; small[n] = d; return d }
  /// The full picture, once it's been chosen.
  func take(_ n: Int) async throws -> GotPhoto { guard let x = found[n] else { throw Why("gone") }; var b = try? await get(x.full, 25).body; if !isPicture(b) { b = await thumb(n) }; guard let b, isPicture(b) else { throw Why("no picture") }; return GotPhoto(bytes: b, by: x.by, page: x.page) }
  /// A link to a picture, or to a page that has one.
  func link(_ s: String) async throws -> GotPhoto? {
    let t = s.trim; if let m = rx(#"^data:image\/[\w.+-]+;base64,([A-Za-z0-9+/=\s]+)$"#).match(t) { guard let b = Data(base64Encoded: m[1]!, options: .ignoreUnknownCharacters), isPicture(b) else { return nil }; return GotPhoto(bytes: b, by: "", page: "") }
    guard let u = webUrl(rx(#"^[a-z][\w+.-]*:"#, "i").test(t) ? t : "https://" + t), let h = u.host, h.contains(".") else { return nil }; let by = rx(#"^www\."#).sub(h, ""), r = try await get(u.absoluteString, 15); if isPicture(r.body) { return GotPhoto(bytes: r.body, by: by, page: u.absoluteString) }
    if !r.type.contains("html") { return nil }; guard let p = pageImage(String(decoding: r.body.prefix(3_000_000), as: UTF8.self), r.url.orNil ?? u.absoluteString) else { return nil }; let c = try await get(p, 25).body; return isPicture(c) ? GotPhoto(bytes: c, by: by, page: u.absoluteString) : nil }
}
func catching<T: Sendable>(_ f: @Sendable () async throws -> T) async -> Result<T, Error> { do { return .success(try await f()) } catch { return .failure(error) } }
