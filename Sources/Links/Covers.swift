import CryptoKit
import Foundation
import ImageIO
@testable import Core
// Real book covers from Open Library, a free public catalogue. Only a book's title, author and language are ever sent.
private let LANGS: [String: (String, String)] = ["english": ("en", "eng"), "bengali": ("bn", "ben"), "hindi": ("hi", "hin"), "tamil": ("ta", "tam"), "malayalam": ("ml", "mal"), "marathi": ("mr", "mar"), "urdu": ("ur", "urd"), "kannada": ("kn", "kan"), "telugu": ("te", "tel"), "odia": ("or", "ori"), "assamese": ("as", "asm"), "punjabi": ("pa", "pan"), "gujarati": ("gu", "guj"), "french": ("fr", "fre"), "spanish": ("es", "spa"), "german": ("de", "ger"), "japanese": ("ja", "jpn"), "korean": ("ko", "kor"), "italian": ("it", "ita"), "portuguese": ("pt", "por"), "russian": ("ru", "rus")]
private func langOf(_ l: String) -> (String, String) { LANGS[l.trim.low] ?? ("en", "eng") }
private func bare(_ s: String) -> String { rx(#"[^\p{L}\p{M}\p{N}]+"#).sub(rx("[’'`.]").sub(rx("[\u{300}-\u{36f}]").sub(s.decomposedStringWithCompatibilityMapping, "").low.replacingOccurrences(of: "&", with: " and "), ""), " ").trim }
private func wordsOf(_ s: String) -> [String] { bare(s).parts(" ").filter { !$0.isEmpty } }
private func coreOf(_ s: String) -> String { rx("^(the|a|an) ").sub(bare(rx("[:(]").split(s)[0]), "").orNil ?? bare(s) }
struct WantBook: Codable, Equatable, Sendable { var title: String, author: String = "", lang: String = "English" }
struct CoverHit: Codable, Equatable, Sendable, Identifiable { var key: String, cover: Int, alt: Int, title: String, author: String, starts = false, pages: Int, hit: Double, match = false; var id: String { key + "\(cover)" } }
/// The same book: titles agree without the subtitle, and the surname does too when both sides have an author.
func sameBook(_ a: WantBook, _ title: String, _ author: String) -> Bool { let t = coreOf(a.title); if t.isEmpty || t != coreOf(title) { return false }; let x = wordsOf(a.author), y = wordsOf(author); return x.isEmpty || y.isEmpty || x.contains { $0.count > 2 && y.contains($0) } || x.joined() == y.joined() }
private let JUNK = Rx(#"^(summary|summaries|study guide|analysis|a? ?readers? guide|sparknotes|workbook|conversations on|notes on)\b|\b(summary of|study guide|collection set|books? set|box(ed)? set|books collection|sparknotes)\b"#), WORK = Rx(#"^/works/OL\d+W$"#)
func sizeOf(_ d: Data) -> CGSize? { guard let s = CGImageSourceCreateWithData(d as CFData, nil), let p = CGImageSourceCopyPropertiesAtIndex(s, 0, nil) as? [CFString: Any], let w = p[kCGImagePropertyPixelWidth] as? Double, let h = p[kCGImagePropertyPixelHeight] as? Double, w > 0, h > 0 else { return nil }; return CGSize(width: w, height: h) }
actor Covers { let fetch: Fetch, dir: URL, api: String, img: String
  init(fetch: @escaping Fetch, dir: URL, base: String? = nil) { self.fetch = fetch; self.dir = dir; api = base ?? "https://openlibrary.org"; img = base ?? "https://covers.openlibrary.org" }
  private var memo: [String: Data] = [:], busy: [String: Task<Data?, Error>] = [:]
  private func get(_ u: String, _ tries: Int = 2) async throws -> Reply { do { let r = try await fetch(WebAsk(url: u, headers: ["User-Agent": "BookCovers/1.0"])); if r.status == 429 || r.status >= 500 { throw Why("busy") }; return r } catch { if tries < 2 || Task.isCancelled { throw error }; try await Task.sleep(for: .milliseconds(1200)); return try await get(u, tries - 1) } }
  private func ask(_ u: String) async throws -> Json { if let d = memo[u] { return try json(d) as? Json ?? [:] }; let r = try await get(u); if !r.ok { throw Why("status \(r.status)") }; let j = try json(r.body); if memo.count > 200 { memo = [:] }; memo[u] = r.body; return j as? Json ?? [:] }
  private static let light = "key,title,author_name,cover_i,number_of_pages_median", full = light + ",editions,editions.title,editions.cover_i,editions.language"
  private func search(_ q: String, _ want: WantBook, _ fields: String = Covers.full) async throws -> [CoverHit] {
    let (two, three) = langOf(want.lang), typed = wordsOf("\(want.title) \(want.author)"), d = try await ask("\(api)/search.json?\(query([("q", q), ("lang", two), ("limit", "20"), ("fields", fields)]))"); var out: [CoverHit] = []; func id(_ x: Any?) -> Int { (x as? NSNumber).map { max(0, $0.intValue) } ?? 0 }
    for x in d.l("docs") {
      // A book first written in the reader's language wears its best-known cover. A translation wears the cover of the edition they can read.
      let e = x.o("editions").l("docs").first, mine = e.map { ($0["language"] as? [String])?.contains(three) ?? true } ?? false, et = e?["title"] as? String ?? "", main = x.s("title"), own = !mine || et.isEmpty || coreOf(et) == coreOf(main), ec = mine ? id(e?["cover_i"]) : 0, xc = id(x["cover_i"]), cover = own ? (xc > 0 ? xc : ec) : (ec > 0 ? ec : xc), alt = own ? ec : 0, title = (mine && !et.isEmpty ? et : main).trim, author = ((x["author_name"] as? [String])?.first ?? "").trim
      if cover == 0 || title.isEmpty || !WORK.test(x.s("key")) || (JUNK.test(bare(title)) && !JUNK.test(bare(want.title))) || (title.contains(" / ") && !want.title.contains("/")) { continue }
      let have = wordsOf("\(title) \(main) \(author)"), hit = Double(typed.filter { w in have.contains { $0.hasPrefix(w) } }.count) / Double(max(1, typed.count)); if hit < 0.65 { continue }
      let h = CoverHit(key: x.s("key"), cover: cover, alt: alt > 0 ? alt : cover, title: title, author: author, starts: coreOf(title).hasPrefix(coreOf(want.title)), pages: id(x["number_of_pages_median"]), hit: hit, match: sameBook(want, title, author) || sameBook(want, main, author)); if !out.contains(where: { $0.cover == cover || (bare($0.title) == bare(title) && bare($0.author) == bare(author)) }) { out.append(h) }
    }
    // Once a title begins with what was typed, looser guesses are only noise.
    let near = out.filter { $0.starts || $0.match }; func odd(_ h: CoverHit) -> Int { three == "eng" && rx(#"[^\p{Script=Latin}\p{P}\p{Z}\p{M}\p{N}]"#).test(h.author) ? 1 : 0 }
    return Array(steady(near.isEmpty ? out : near) { a, b in a.match != b.match ? (a.match ? -1 : 1) : odd(a) != odd(b) ? odd(a) - odd(b) : cmp(b.hit, a.hit) }.prefix(8))
  }
  private func fullOf(_ w: WantBook) -> String { (wordsOf(w.title) + wordsOf(w.author)).joined(separator: " ") }
  /// Books that look like what was typed, even halfway through a word. Two searches run side by side, because asking for editions of half a word is slow: the first to find a title that begins this way wins.
  func find(_ want: WantBook) async throws -> [CoverHit] {
    let t = wordsOf(want.title), a = wordsOf(want.author); if t.isEmpty { return [] }; let q2 = "title:(\(t.joined(separator: " "))*)" + (a.isEmpty ? "" : " author:(\(a.joined(separator: " ")))")
    return try await withThrowingTaskGroup(of: (Int, Result<[CoverHit], Error>).self) { g in
      g.addTask { do { return (0, .success(try await self.search(self.fullOf(want), want))) } catch { return (0, .failure(error)) } }; g.addTask { do { return (1, .success(try await self.search(q2, want, Covers.light))) } catch { return (1, .failure(error)) } }
      var got: [Int: Result<[CoverHit], Error>] = [:]; while let (k, r) = try await g.next() { if case .success(let l) = r, l.contains(where: { $0.starts || $0.match }) { g.cancelAll(); return l }; got[k] = r }
      try Task.checkCancellation(); if case .failure(let e)? = got[0], case .failure? = got[1] { throw e }; return [0, 1].compactMap { try? got[$0]?.get() }.first { !$0.isEmpty } ?? [] }
  }
  /// Every other cover the same book has had, in the reader's language first.
  func editions(_ key: String, _ l: String) async throws -> [Int] { if !WORK.test(key) { return [] }; let three = langOf(l).1; var a: [Int] = [], b: [Int] = []; for e in try await ask("\(api)\(key)/editions.json?limit=200").l("entries") { let c = (e["covers"] as? [Any])?.first.flatMap { ($0 as? NSNumber)?.intValue } ?? 0; if c <= 0 { continue }; let ls = e.l("languages").map { $0.s("key").parts("/").last! }; if ls.contains(three) { a.append(c) } else if ls.isEmpty { b.append(c) } }; return Array((a + b).unique.prefix(18)) }
  nonisolated func file(_ n: Int) -> URL { dir.appendingPathComponent("covers/\(n).jpg") }
  /// The picture itself. The large one is kept on disk, so it is there without the internet next time.
  func picture(_ n: Int, small: Bool = false) async throws -> Data? {
    let k = "\(n)\(small ? "M" : "L")"; if let b = busy[k] { return try await b.value }; let t = Task { () -> Data? in if let b = try? Data(contentsOf: self.file(n)), sizeOf(b) != nil { return b }; let r = try await self.get("\(self.img)/b/id/\(n)-\(small ? "M" : "L").jpg?default=false"); if !r.ok || r.body.count < 800 || r.body.count > 8_000_000 || sizeOf(r.body) == nil { return nil }
      if !small { try FileManager.default.createDirectory(at: self.file(n).deletingLastPathComponent(), withIntermediateDirectories: true); try r.body.write(to: self.file(n), options: .atomic) }; return r.body }
    busy[k] = t; defer { busy[k] = nil }; return try await t.value }
  /// One sure cover for a book already on the shelf. 0 when the catalogue has none, and it throws when it can't be reached.
  func match(_ want: WantBook) async throws -> Int { guard let h = try await search(fullOf(want), want).first(where: \.match) else { return 0 }; var spare = 0, soft = 0; for c in [h.cover, h.alt].unique { guard let b = try await picture(c), let z = sizeOf(b) else { continue }; let r = z.width / z.height; if r > 0.5 && r < 0.85 { if z.height >= 300 { return c }; soft = soft > 0 ? soft : c } else { spare = spare > 0 ? spare : c } }; return soft > 0 ? soft : spare }
}
