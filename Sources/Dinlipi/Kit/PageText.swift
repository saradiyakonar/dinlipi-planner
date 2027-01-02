import SwiftUI
import AppKit
@testable import Core
@testable import Links
@testable import Pictures
// The words of a page: one text box the Mac lays out itself, where every line knows what kind of block it is.
// What a line is (`pk`, `pn`, `pd`) and how words look (`lB`…) are kept as marks on the text. `dress` turns those into fonts and colours, so a new theme only has to dress it again.
extension NSAttributedString.Key {
  static let pk = Self("dl.k"), pn = Self("dl.n"), pd = Self("dl.done")
  static let lB = Self("dl.b"), lI = Self("dl.i"), lU = Self("dl.u"), lS = Self("dl.s"), lC = Self("dl.c"), lHi = Self("dl.hi"), lInk = Self("dl.ink"), lTo = Self("dl.to")
}
typealias Marks = [NSAttributedString.Key: Any]
private let LINE: [NSAttributedString.Key] = [.pk, .pn, .pd], LOOKS: [NSAttributedString.Key] = [.lB, .lI, .lU, .lS, .lC, .lHi, .lInk, .lTo]
private let BLOCKS = NSPasteboard.PasteboardType("app.dinlipi.blocks"), STEP = 24.0, MARGIN = 26.0
/// How a page is written: which letters, how big, and the colours of the moment.
struct PageLook: Equatable { var letters = "clean", small = false, hue = 265.0; var theme = "\(T.h)|\(T.a)|\(T.k)|\(T.j)|\(T.dark)|\(T.black)"
  func size(_ k: String) -> Double { let s = small ? 0.9 : 1.0; switch k { case "h1": return 29 * s; case "h2": return 22.5 * s; case "h3": return 18 * s; case "code": return 13.5 * s; default: return 15.5 * s } }
  func font(_ k: String, bold: Bool = false, mono: Bool = false) -> NSFont { let z = size(k), head = k.hasPrefix("h"); if k == "code" || mono { return .monospacedSystemFont(ofSize: k == "code" ? z : z * 0.9, weight: bold || head ? .semibold : .regular) }
    switch letters { case "book": let w: NSFont.Weight = bold ? .bold : head ? .semibold : .regular, f = NSFont.systemFont(ofSize: z, weight: w); return f.fontDescriptor.withDesign(.serif).flatMap { NSFont(descriptor: $0, size: z) } ?? f
    case "type": return .monospacedSystemFont(ofSize: z * 0.94, weight: bold ? .bold : head ? .semibold : .regular)
    default: return Letters.sans(z, bold ? 720 : head ? 660 : 440) as NSFont } } }

// ── Pictures, lines and links to other pages ──
private let pics: NSCache<NSString, CGImage> = { let c = NSCache<NSString, CGImage>(); c.totalCostLimit = 120 << 20; return c }()
private var coming = Set<String>()
/// Something on a line of its own that isn't words.
final class Thing: NSTextAttachmentCell { var p: Para; weak var box: PageText?
  init(_ p: Para, _ box: PageText?) { self.p = p; self.box = box; super.init(textCell: "") }; required init(coder: NSCoder) { p = Para(k: "line"); super.init(coder: coder) }
  private func area(_ w: Double) -> NSSize { switch p.k { case "image": guard let q = p.pic, let z = sizeOf(q) else { return NSSize(width: w, height: 120) }; let most = p.size == 1 ? w * 0.4 : p.size == 2 ? w * 0.66 : w, W = min(most, max(z.width, 240)), H = W * z.height / z.width; return H > 860 ? NSSize(width: 860 * W / H, height: 860) : NSSize(width: W, height: H)
    case "page": return NSSize(width: w, height: 42); default: return NSSize(width: w, height: 17) } }
  override func cellFrame(for c: NSTextContainer, proposedLineFragment f: NSRect, glyphPosition: NSPoint, characterIndex: Int) -> NSRect { NSRect(origin: .zero, size: area(max(60, c.size.width - 1))) }
  override func wantsToTrackMouse() -> Bool { false }
  override func draw(withFrame r: NSRect, in v: NSView?, characterIndex i: Int, layoutManager: NSLayoutManager) { guard let g = NSGraphicsContext.current?.cgContext else { return }; let picked = box.map { NSLocationInRange(i, $0.selectedRange()) } ?? false; g.saveGState(); defer { g.restoreGState() }
    switch p.k {
    case "line": NSColor(picked ? T.acc : T.line2).setFill(); NSRect(x: r.minX, y: r.midY - 0.75, width: r.width, height: 1.5).fill()
    case "page": let q = S.pages.by(p.page), hue = q?.hue ?? 265, b = NSBezierPath(roundedRect: r.insetBy(dx: 0.75, dy: 1), xRadius: 12, yRadius: 12); NSColor(T.tl(hue)).setFill(); b.fill(); if picked { NSColor(T.acc).setStroke(); b.lineWidth = 1.5; b.stroke() }
      func icon(_ n: String, _ x: Double, _ s: Double, _ c: Color) { let k = s / 24; g.saveGState(); g.translateBy(x: x, y: r.midY - s / 2); g.scaleBy(x: k, y: k); g.addPath(svg(ICONS[n] ?? "").cgPath); g.setStrokeColor(NSColor(c).cgColor); g.setLineWidth(1.9); g.setLineCap(.round); g.setLineJoin(.round); g.strokePath(); g.restoreGState() }
      icon(q?.icon ?? "page", r.minX + 13, 17, T.xl(hue)); icon("chevR", r.maxX - 28, 15, T.xl(hue)); let st = NSMutableParagraphStyle(); st.lineBreakMode = .byTruncatingTail; let f = Letters.sans(14.5, 580) as NSFont
      NSAttributedString(string: q.map { S.titleOf($0) }?.orNil ?? "Untitled", attributes: [.font: f, .foregroundColor: NSColor(T.ink), .paragraphStyle: st]).draw(with: NSRect(x: r.minX + 40, y: r.midY - 10, width: r.width - 80, height: 20), options: [.usesLineFragmentOrigin, .truncatesLastVisibleLine])
    default: let b = NSBezierPath(roundedRect: r, xRadius: 12, yRadius: 12); guard let id = p.pic?.id else { return }
      if let c = pics.object(forKey: id as NSString) { g.saveGState(); b.addClip(); g.translateBy(x: r.minX, y: r.maxY); g.scaleBy(x: 1, y: -1); g.interpolationQuality = .high; g.draw(c, in: CGRect(origin: .zero, size: r.size)); g.restoreGState() } else { NSColor(T.well).setFill(); b.fill(); load(id) }
      if picked { NSColor(T.acc).setStroke(); b.lineWidth = 3; b.stroke() } } }
  private func load(_ id: String) { if !coming.insert(id).inserted { return }; let shelf = Mac.shelf; later { let i = await Task.detached { shelf.read(id).flatMap { picture($0, 1800) } }.value; coming.remove(id); if let i { pics.setObject(i, forKey: id as NSString, cost: i.width * i.height * 4); self.box?.needsDisplay = true } } }
}

// ── What's drawn behind and beside the words ──
final class PageLayout: NSLayoutManager { weak var box: PageText?
  /// Where a character's line sits, and the height its letters stand on.
  func line(_ c: Int) -> (r: NSRect, base: Double) { let g = glyphIndexForCharacter(at: c), r = lineFragmentRect(forGlyphAt: g, effectiveRange: nil); return (r, r.minY + location(forGlyphAt: g).y) }
  override func drawBackground(forGlyphRange gr: NSRange, at o: NSPoint) { super.drawBackground(forGlyphRange: gr, at: o); guard let box, let s = textStorage, s.length > 0, let w = textContainers.first?.size.width else { return }
    let cr = characterRange(forGlyphRange: gr, actualGlyphRange: nil), look = box.look; var at = box.para(cr.location).location
    while at < min(NSMaxRange(cr), s.length) { var p = box.para(at); let k = box.kind(at), z = look.size(k)
      if ["quote", "callout", "code"].contains(k) { while p.location > 0, box.kind(p.location - 1) == k { p = NSUnionRange(box.para(p.location - 1), p) }; while NSMaxRange(p) < s.length, box.kind(NSMaxRange(p)) == k { p = NSUnionRange(p, box.para(NSMaxRange(p))) }
        let a = line(p.location).base - z * 0.95, b = line(NSMaxRange(p) - 1).base + z * 0.28, r = NSRect(x: 0, y: a, width: w, height: b - a)
        if k == "quote" { NSColor(T.fl(look.hue)).setFill(); NSBezierPath(roundedRect: NSRect(x: 2, y: a - 1, width: 3.5, height: b - a + 2), xRadius: 1.75, yRadius: 1.75).fill() }
        else { NSColor(k == "code" ? T.well : T.tl(look.hue)).setFill(); NSBezierPath(roundedRect: r.insetBy(dx: 0, dy: -12), xRadius: 14, yRadius: 14).fill(); if k == "callout" { icon("bulb", 15, line(p.location).base - z * 0.36, 18, T.xl(look.hue)) } } }
      else if PARA_LISTS.contains(k) { let x = Double(box.depth(at)) * STEP, mid = line(at).base - z * 0.35
        if k == "bullet" { let d = box.depth(at) % 2 == 0, q = NSBezierPath(ovalIn: NSRect(x: x + 8, y: mid - 3, width: 6, height: 6)); NSColor(T.ink2).set(); if d { q.fill() } else { q.lineWidth = 1.4; q.stroke() } }
        else if k == "number" { let t = NSAttributedString(string: "\(box.number(at)).", attributes: [.font: Letters.sans(z * 0.94, 520, tab: true) as NSFont, .foregroundColor: NSColor(T.ink2)]), sz = t.size(); t.draw(at: NSPoint(x: x + MARGIN - 6 - sz.width, y: mid - sz.height / 2)) }
        else { let on = box.done(at), r = NSRect(x: x + 2, y: mid - 8.5, width: 17, height: 17), q = NSBezierPath(roundedRect: r, xRadius: 5.5, yRadius: 5.5); NSColor(on ? T.acc : T.line2).set(); if on { q.fill(); let v = NSBezierPath(); v.move(to: NSPoint(x: r.minX + 4.4, y: r.midY + 0.4)); v.line(to: NSPoint(x: r.minX + 7.4, y: r.midY + 3.4)); v.line(to: NSPoint(x: r.maxX - 4.2, y: r.midY - 3.2)); v.lineWidth = 2; v.lineCapStyle = .round; v.lineJoinStyle = .round; NSColor(T.accInk).setStroke(); v.stroke() } else { q.lineWidth = 1.6; q.stroke() } } }
      at = NSMaxRange(p) }
    // The marker pen, and the little box behind code in a sentence.
    for key in [NSAttributedString.Key.lHi, .lC] { s.enumerateAttribute(key, in: NSIntersectionRange(cr, NSRange(location: 0, length: s.length))) { v, q, _ in guard let v, let c = textContainers.first, box.kind(q.location) != "code" else { return }; let z = look.size(box.kind(q.location)); (key == .lHi ? NSColor(T.fl(v as? Double ?? 95)) : NSColor(T.well)).setFill()
      enumerateEnclosingRects(forGlyphRange: glyphRange(forCharacterRange: q, actualCharacterRange: nil), withinSelectedGlyphRange: NSRange(location: NSNotFound, length: 0), in: c) { r, _ in let g = self.glyphIndex(for: NSPoint(x: r.minX + 1, y: r.midY), in: c), f = self.lineFragmentRect(forGlyphAt: g, effectiveRange: nil), base = f.minY + self.location(forGlyphAt: g).y; NSBezierPath(roundedRect: NSRect(x: r.minX - 2, y: base - z * 0.98, width: r.width + 4, height: z * 1.28), xRadius: 4.5, yRadius: 4.5).fill() } } } }
  private func icon(_ n: String, _ x: Double, _ mid: Double, _ s: Double, _ c: Color) { guard let g = NSGraphicsContext.current?.cgContext else { return }; let k = s / 24; g.saveGState(); g.translateBy(x: x, y: mid - s / 2); g.scaleBy(x: k, y: k); g.addPath(svg(ICONS[n] ?? "").cgPath); g.setStrokeColor(NSColor(c).cgColor); g.setLineWidth(1.9); g.setLineCap(.round); g.setLineJoin(.round); g.strokePath(); g.restoreGState() }
}

// ── What the toolbar knows and does ──
struct BlockPick: Identifiable { let id: String, name: String, icon: String, words: String }
let BLOCK_PICKS = [BlockPick(id: "p", name: "Text", icon: "notesT", words: "plain paragraph words"), BlockPick(id: "h1", name: "Heading 1", icon: "heading", words: "h1 big title"), BlockPick(id: "h2", name: "Heading 2", icon: "heading", words: "h2 medium title"), BlockPick(id: "h3", name: "Heading 3", icon: "heading", words: "h3 small title"), BlockPick(id: "bullet", name: "Bulleted list", icon: "list", words: "points ul"), BlockPick(id: "number", name: "Numbered list", icon: "listN", words: "ol ordered"), BlockPick(id: "todo", name: "Checklist", icon: "steps", words: "todo to-do tick checkbox"), BlockPick(id: "quote", name: "Quote", icon: "quote", words: "citation"), BlockPick(id: "callout", name: "Callout", icon: "bulb", words: "note tip box important"), BlockPick(id: "code", name: "Code", icon: "code", words: "snippet pre")]
let THING_PICKS = [BlockPick(id: "page", name: "Subtopic", icon: "page", words: "page inside sub"), BlockPick(id: "image", name: "Picture", icon: "image", words: "image photo upload"), BlockPick(id: "line", name: "Divider", icon: "minus", words: "line rule separator")]
struct Slash: Equatable { var at: Int, q = "", spot = CGPoint.zero, i = 0
  static func tall(_ n: Int) -> Double { min(290, Double(n) * 34) + 14 } }
/// The pen for one open page. It tells the toolbar what's under the cursor, and keeps what's written.
@Observable final class Pen { let id: String; @ObservationIgnored weak var view: PageText?; @ObservationIgnored var last: [Para]; @ObservationIgnored private var job: DispatchWorkItem?
  var kind = "p"; var on: Set<NSAttributedString.Key> = []; var hi: Double?; var ink: Double?; var link: String?; var thing: Para?; var tall = 200.0; var slash: Slash?
  /// The one that's open, so that closing the app keeps its last words too.
  static weak var open: Pen?
  init(_ id: String) { self.id = id; last = S.pages.by(id)?.body ?? [] }
  var dirty: Bool { job != nil }
  func touched() { job?.cancel(); let j = DispatchWorkItem { [weak self] in self?.flush() }; job = j; DispatchQueue.main.asyncAfter(deadline: .now() + 0.4, execute: j) }
  func flush() { guard job != nil, let view else { return }; job?.cancel(); job = nil; let b = view.paras(); if b == last { return }; last = b; update { $0.write(page: id, b, ms(now())) } }
  var picks: [BlockPick] { let q = (slash?.q ?? "").low; return (BLOCK_PICKS.prefix(4) + THING_PICKS + BLOCK_PICKS.dropFirst(4)).filter { q.isEmpty || $0.name.low.contains(q) || $0.words.contains(q) } }
  /// Chooses from the menu that / opens, and takes the / away again.
  func pick(_ n: Int? = nil) { guard let s = slash, let v = view else { return }; let l = picks, i = n ?? s.i; slash = nil; guard l.indices.contains(i) else { return }; v.cut(NSRange(location: s.at, length: max(0, v.selectedRange().location - s.at))); put(l[i].id) }
  func put(_ k: String) { guard let v = view else { return }; switch k { case "page": subtopic(); return; case "image": if let u = Mac.pickPhoto(), let d = try? Data(contentsOf: u) { picture(.pic(d, u.lastPathComponent)) }; case "line": v.insert(Para(k: "line")); default: v.turn(k) }; v.focus() }
  func look(_ k: NSAttributedString.Key, _ v: Any? = true) { view?.look(k, v); view?.focus() }
  func picture(_ c: Carried?) { later { if let p = await bring(c) { self.view?.insert(Para(k: "image", pic: p)) } } }
  func subtopic(_ t: String = "") { var n = ""; update { n = $0.pageIn(self.id, t, ms(now())) }; view?.insert(Para(k: "page", page: n)); flush(); ui.note = n }
}
/// Opens the page of a topic or a task, making it the first time.
func openPage(topic: String? = nil, task: String? = nil) { Pen.open?.flush(); var id: String?; update { id = $0.pageOn(topic: topic, task: task, ms(now())) }; if let id { ui.note = id } }

// ── The box itself ──
final class PageText: NSTextView, NSTextStorageDelegate, NSTextViewDelegate { let pen: Pen; var look = PageLook(); private var touched_: NSRange?, next: Marks?, past: [([Para], NSRange)] = [], ahead: [([Para], NSRange)] = [], group = "", groupAt = 0.0, busy = false, wasPara = -1
  private let store = NSTextStorage(), lay = PageLayout()
  init(_ pen: Pen, _ look: PageLook) { self.pen = pen; self.look = look; let c = NSTextContainer(size: NSSize(width: 600, height: CGFloat.greatestFiniteMagnitude)); c.lineFragmentPadding = 0; c.widthTracksTextView = true; store.addLayoutManager(lay); lay.addTextContainer(c); super.init(frame: NSRect(x: 0, y: 0, width: 600, height: 200), textContainer: c)
    lay.box = self; store.delegate = self; delegate = self; isRichText = true; importsGraphics = false; allowsUndo = false; usesFontPanel = false; drawsBackground = false; textContainerInset = .zero; isVerticallyResizable = false; isHorizontallyResizable = false; isContinuousSpellCheckingEnabled = !TEST; isAutomaticDashSubstitutionEnabled = false; isAutomaticQuoteSubstitutionEnabled = false; isAutomaticLinkDetectionEnabled = false; isAutomaticTextCompletionEnabled = false; focusRingType = .none; setAccessibilityLabel("Page"); registerForDraggedTypes([.fileURL, .png, .tiff, .html, .string, .URL]); load(pen.last) }
  required init?(coder: NSCoder) { nil }
  override var acceptsFirstResponder: Bool { true }
  func focus() { window?.makeFirstResponder(self) }

  // Reading the marks
  var ns: NSString { store.string as NSString }
  func para(_ at: Int) -> NSRange { ns.paragraphRange(for: NSRange(location: min(max(0, at), max(0, store.length - 1)), length: 0)) }
  private func mark(_ k: NSAttributedString.Key, _ at: Int) -> Any? { at >= 0 && at < store.length ? store.attribute(k, at: at, effectiveRange: nil) : nil }
  func kind(_ at: Int) -> String { mark(.pk, at) as? String ?? "p" }
  func depth(_ at: Int) -> Int { mark(.pn, at) as? Int ?? 0 }
  func done(_ at: Int) -> Bool { mark(.pd, at) as? Bool ?? false }
  private func thing(_ at: Int) -> Thing? { (mark(.attachment, at) as? NSTextAttachment)?.attachmentCell as? Thing }
  /// Which number a line in a list has: one more for each before it at the same depth.
  func number(_ at: Int) -> Int { let d = depth(at); var n = 1, c = para(at).location; while c > 0 { c = para(c - 1).location; let k = kind(c), e = depth(c); if !PARA_LISTS.contains(k) || e < d || (e == d && k != "number") { break }; if e == d { n += 1 } }; return n }
  private func lineMarks(_ k: String, _ n: Int = 0, _ done: Bool = false) -> Marks { var m: Marks = [.pk: k]; if n > 0 { m[.pn] = n }; if done { m[.pd] = true }; return m }
  private func lineAt(_ at: Int) -> Marks { var m = lineMarks(kind(at), depth(at), done(at)); if PARA_THINGS.contains(m[.pk] as! String) { m = lineMarks("p") }; return m }
  private func looksAt(_ at: Int) -> Marks { at >= 0 && at < store.length ? store.attributes(at: at, effectiveRange: nil).filter { LOOKS.contains($0.key) } : [:] }
  /// How words typed here would look: like the ones before them, unless something else was just chosen.
  private func typed(_ at: Int) -> Marks { if let next { return next }; let p = para(at); if at == p.location { return [:] }; var m = looksAt(at - 1); if m[.lTo] != nil, looksAt(at)[.lTo] == nil { m[.lTo] = nil }; return m }
  private func lines(_ r: NSRange) -> [NSRange] { var o: [NSRange] = [], at = para(r.location).location; repeat { let p = para(at); if p.length == 0 { break }; o.append(p); at = NSMaxRange(p) } while at < min(NSMaxRange(r), store.length); return o }

  // To and from the page's blocks
  func paras() -> [Para] { let l = paras(NSRange(location: 0, length: store.length)); return l == [Para()] ? [] : l }
  private func paras(_ r: NSRange) -> [Para] { r.length == 0 ? [] : lines(r).map { q in let at = q.location; if let t = thing(at) { return t.p }; var p = Para(k: kind(at)); if depth(at) > 0 { p.n = depth(at) }; if done(at) { p.done = true }; var w = NSIntersectionRange(q, r); if NSMaxRange(w) == NSMaxRange(q) { w.length -= 1 }; if w.length <= 0 { return p }; p.t = ns.substring(with: w); var m: [Bit] = []
    store.enumerateAttributes(in: w) { a, x, _ in let yes = { (k: NSAttributedString.Key) -> Bool? in a[k] == nil ? nil : true }; let b = Bit(at: x.location - w.location, n: x.length, b: yes(.lB), i: yes(.lI), u: yes(.lU), s: yes(.lS), c: yes(.lC), hi: a[.lHi] as? Double, ink: a[.lInk] as? Double, link: a[.lTo] as? String); if b.plain { return }; if var z = m.last { z.at = b.at; z.n = b.n; if z == b, m.last!.at + m.last!.n == b.at { m[m.count - 1].n += b.n; return } }; m.append(b) }; if !m.isEmpty { p.m = m }; return p } }
  private func rich(_ p: Para, end: Bool = true) -> NSMutableAttributedString { let o = NSMutableAttributedString(), line = lineMarks(PARA_KINDS.contains(p.k) ? p.k : "p", p.n ?? 0, p.done == true)
    if p.isThing { let a = NSTextAttachment(); a.attachmentCell = Thing(p, self); o.append(NSAttributedString(attachment: a)) } else { o.append(NSAttributedString(string: p.t.replacingOccurrences(of: "\n", with: " "))); let n = o.length; for b in p.m ?? [] { let r = NSIntersectionRange(NSRange(location: max(0, b.at), length: max(0, b.n)), NSRange(location: 0, length: n)); if r.length == 0 { continue }; var m: Marks = [:]; for (k, v) in [(NSAttributedString.Key.lB, b.b), (.lI, b.i), (.lU, b.u), (.lS, b.s), (.lC, b.c)] where v == true { m[k] = true }; m[.lHi] = b.hi; m[.lInk] = b.ink; m[.lTo] = b.link; o.addAttributes(m, range: r) } }
    if end { o.append(NSAttributedString(string: "\n")) }; o.addAttributes(line, range: NSRange(location: 0, length: o.length)); return o }
  private func rich(_ l: [Para]) -> NSMutableAttributedString { let o = NSMutableAttributedString(); for p in l { o.append(rich(p)) }; return o }
  func load(_ l: [Para], _ sel: NSRange? = nil) { var l = l; if l.isEmpty || l.last!.isThing { l.append(Para()) }; busy = true; store.setAttributedString(rich(l)); touched_ = nil; dress(NSRange(location: 0, length: store.length)); busy = false; next = nil; setSelectedRange(sel ?? NSRange(location: 0, length: 0)); fit(); needsDisplay = true }

  // How it looks
  /// Everything the Mac needs to draw words with these marks.
  private func dressed(_ m: Marks, first: Bool = true, last: Bool = true) -> Marks { var o = m; let k = m[.pk] as? String ?? "p", n = Double(m[.pn] as? Int ?? 0), code = m[.lC] != nil, z = look.size(k), st = NSMutableParagraphStyle(); let air = k.hasPrefix("h") ? z * 0.06 : z * 0.21, f = look.font(k, bold: m[.lB] != nil, mono: code); st.lineSpacing = air; if k != "image", k != "page", k != "line" { st.minimumLineHeight = (f.ascender - f.descender + f.leading).rounded(.up) + air }
    switch k { case "h1": st.paragraphSpacingBefore = 22; st.paragraphSpacing = 7; case "h2": st.paragraphSpacingBefore = 18; st.paragraphSpacing = 5; case "h3": st.paragraphSpacingBefore = 13; st.paragraphSpacing = 4
    case "bullet", "number", "todo": st.firstLineHeadIndent = n * STEP + MARGIN; st.headIndent = st.firstLineHeadIndent; st.paragraphSpacing = 3
    case "quote": st.firstLineHeadIndent = 19; st.headIndent = 19; st.paragraphSpacingBefore = first ? 6 : 0; st.paragraphSpacing = last ? 10 : 2
    case "callout", "code": let x = k == "code" ? 16.0 : 44; st.firstLineHeadIndent = x; st.headIndent = x; st.tailIndent = -16; st.paragraphSpacingBefore = first ? 18 : 0; st.paragraphSpacing = last ? 20 : 0
    case "image", "page": st.lineSpacing = 0; st.paragraphSpacingBefore = 4; st.paragraphSpacing = 8; case "line": st.lineSpacing = 0; st.paragraphSpacingBefore = 4; st.paragraphSpacing = 6; default: st.paragraphSpacing = 6 }
    o[.paragraphStyle] = st; o[.font] = f; var ink = m[.pd] != nil ? T.ink3 : k == "quote" ? T.ink2 : T.ink; if let h = m[.lInk] as? Double { ink = T.xl(h, T.dark ? 0.1 : 0.15) }; if m[.lTo] != nil { ink = T.accText }; o[.foregroundColor] = NSColor(ink)
    if m[.lI] != nil { o[.obliqueness] = 0.2 }; if m[.lU] != nil || m[.lTo] != nil { o[.underlineStyle] = NSUnderlineStyle.single.rawValue }; if m[.lS] != nil || m[.pd] != nil { o[.strikethroughStyle] = NSUnderlineStyle.single.rawValue }; if let u = m[.lTo] as? String { o[.link] = u }; return o }
  private func dress(_ r: NSRange) { guard store.length > 0 else { return }; var r = para(r.location).union(para(max(r.location, NSMaxRange(r) - 1))); if r.location > 0 { r = r.union(para(r.location - 1)) }; if NSMaxRange(r) < store.length { r = r.union(para(NSMaxRange(r))) }
    store.beginEditing(); for p in lines(r) { let k = kind(p.location), first = p.location == 0 || kind(p.location - 1) != k, last = NSMaxRange(p) >= store.length || kind(NSMaxRange(p)) != k
      store.enumerateAttributes(in: p) { a, q, _ in var m = a.filter { LINE.contains($0.key) || LOOKS.contains($0.key) }; m = self.dressed(m, first: first, last: last); if let x = a[.attachment] { m[.attachment] = x }; self.store.setAttributes(m, range: q) } }; store.endEditing() }
  func relook(_ l: PageLook) { look = l; insertionPointColor = NSColor(T.acc); selectedTextAttributes = [.backgroundColor: NSColor(ok(T.dark ? 0.45 : 0.87, 0.08, T.a))]; linkTextAttributes = [.cursor: NSCursor.pointingHand]; dress(NSRange(location: 0, length: store.length)); fit(); needsDisplay = true }
  /// Tells the page how tall the words are, so it can make room.
  func fit() { guard let c = textContainer else { return }; lay.ensureLayout(for: c); let h = ceil(lay.usedRect(for: c).height); if abs(pen.tall - h) > 0.5 { DispatchQueue.main.async { self.pen.tall = h; if self.window?.firstResponder === self { DispatchQueue.main.async { self.scrollRangeToVisible(self.selectedRange()) } } } } }
  override func setFrameSize(_ z: NSSize) { let w = frame.width; super.setFrameSize(z); if z.width != w { fit() } }

  // Every change goes through here
  func textStorage(_ s: NSTextStorage, didProcessEditing m: NSTextStorageEditActions, range r: NSRange, changeInLength d: Int) { guard m.contains(.editedCharacters), !busy else { return }; if let t = touched_ { let a = min(t.location, r.location); touched_ = NSRange(location: a, length: max(NSMaxRange(t) + d, NSMaxRange(r)) - a) } else { touched_ = r } }
  private func remember(_ g: String = "") { let t = Date().timeIntervalSince1970; defer { group = g; groupAt = t }; if !g.isEmpty && g == group && t - groupAt < 1.2 { return }; past.append((paras(), selectedRange())); if past.count > 200 { past.removeFirst() }; ahead = [] }
  override func shouldChangeText(in r: NSRange, replacementString t: String?) -> Bool { if t != nil && !hasMarkedText() { remember((t! as NSString).length == 1 && r.length == 0 && t != " " ? "type" : t!.isEmpty && r.length == 1 ? "cut" : "") }; return super.shouldChangeText(in: r, replacementString: t) }
  override func didChangeText() { super.didChangeText(); if !hasMarkedText() { settle() } }
  /// Puts new words in place of old ones.
  private func swap(_ r: NSRange, _ a: NSAttributedString, _ cursor: Int? = nil) { store.replaceCharacters(in: r, with: a); settle(); setSelectedRange(NSRange(location: cursor ?? r.location + a.length, length: 0)) }
  func cut(_ r: NSRange) { remember(); swap(r, NSAttributedString()) }
  /// After a change: each line is one kind of block again, and things have lines of their own.
  private func settle() { busy = true; defer { busy = false }
    if store.length == 0 || !store.string.hasSuffix("\n") { let m = store.length > 0 ? lineAt(para(store.length - 1).location) : lineMarks("p"); store.append(NSAttributedString(string: "\n", attributes: m)) }
    var r = touched_ ?? selectedRange(); touched_ = nil; r = NSIntersectionRange(NSRange(location: max(0, r.location - 1), length: r.length + 2), NSRange(location: 0, length: store.length)); var at = para(r.location).location, end = NSMaxRange(r)
    while at < min(max(end, at + 1), store.length) { var p = para(at); let cell = ns.range(of: "\u{FFFC}", range: p)
      if cell.location != NSNotFound && thing(cell.location) == nil { store.deleteCharacters(in: cell); end -= 1; continue }
      if cell.location != NSNotFound && p.length > 2 { let i = cell.location > p.location ? cell.location : NSMaxRange(cell); store.insert(NSAttributedString(string: "\n", attributes: lineMarks("p")), at: i); end += 1; p = para(at) }
      var m = lineMarks(kind(p.location), depth(p.location), done(p.location)); if let t = thing(p.location) { m = lineMarks(t.p.k) } else if PARA_THINGS.contains(m[.pk] as! String) { m = lineMarks("p") }; for k in LINE { store.removeAttribute(k, range: p) }; store.addAttributes(m, range: p); at = NSMaxRange(p) }
    if thing(para(store.length - 1).location) != nil { store.append(NSAttributedString(string: "\n", attributes: lineMarks("p"))) }
    dress(NSIntersectionRange(NSRange(location: r.location, length: max(1, end - r.location)), NSRange(location: 0, length: store.length))); fit(); needsDisplay = true; pen.touched(); if pen.slash != nil { slashed() } }
  private func back(_ from: inout [([Para], NSRange)], _ to: inout [([Para], NSRange)]) { guard let x = from.popLast() else { return }; to.append((paras(), selectedRange())); load(x.0, x.1); scrollRangeToVisible(x.1); group = ""; pen.slash = nil; pen.touched() }
  @objc func undo(_ s: Any?) { back(&past, &ahead) }
  @objc func redo(_ s: Any?) { back(&ahead, &past) }
  override func validateUserInterfaceItem(_ i: NSValidatedUserInterfaceItem) -> Bool { i.action == Selector(("undo:")) ? !past.isEmpty : i.action == Selector(("redo:")) ? !ahead.isEmpty : super.validateUserInterfaceItem(i) }

  // The cursor
  /// The very last line break holds the last line's kind, so the cursor never goes past it.
  override func setSelectedRanges(_ l: [NSValue], affinity a: NSSelectionAffinity, stillSelecting s: Bool) { let most = max(0, store.length - 1); super.setSelectedRanges(l.map { v in let r = v.rangeValue, x = min(r.location, most); return NSValue(range: NSRange(location: x, length: min(NSMaxRange(r), most) - x)) }, affinity: a, stillSelecting: s); if !busy { next = nil; sync() } }
  /// Tells the toolbar what's under the cursor.
  func sync() { let r = selectedRange(), p = para(r.location); typingAttributes = dressed(lineAt(p.location).merging(typed(r.location)) { $1 }); let m: Marks = r.length == 0 ? typed(r.location) : shared(r); let on = Set(m.keys), t = r.length <= 1 ? thing(r.location)?.p : nil, k = kind(p.location); if pen.kind != k { pen.kind = k }; if pen.on != on { pen.on = on }; let h = m[.lHi] as? Double, i = m[.lInk] as? Double, u = m[.lTo] as? String; if pen.hi != h { pen.hi = h }; if pen.ink != i { pen.ink = i }; if pen.link != u { pen.link = u }; if pen.thing != t { pen.thing = t }; if pen.slash != nil { slashed() }; if wasPara != p.location || t != nil { wasPara = p.location; needsDisplay = true } }
  /// The looks that all of these words have.
  private func shared(_ r: NSRange) -> Marks { var o: Marks?; store.enumerateAttributes(in: r) { a, q, _ in if self.ns.substring(with: q).trim.isEmpty && r.length > q.length { return }; let m = a.filter { LOOKS.contains($0.key) }; o = o.map { w in w.filter { k, v in (m[k] as? NSObject) == (v as? NSObject) } } ?? m }; return o ?? [:] }

  // What can be done to it
  func turn(_ k: String, toggle: Bool = true) { let r = selectedRange(), l = lines(r).filter { thing($0.location) == nil }; if l.isEmpty { return }; remember(); let to = toggle && l.allSatisfy { kind($0.location) == k } ? "p" : k; for p in l { mark(p, to, PARA_LISTS.contains(to) ? depth(p.location) : 0) }; redone(r) }
  private func mark(_ p: NSRange, _ k: String, _ n: Int = 0, done: Bool = false) { for q in LINE { store.removeAttribute(q, range: p) }; store.addAttributes(lineMarks(k, n, done), range: p) }
  private func redone(_ r: NSRange) { dress(NSRange(location: r.location, length: max(1, r.length))); fit(); setSelectedRange(r); needsDisplay = true; pen.touched() }
  func look(_ k: NSAttributedString.Key, _ v: Any?) { let r = selectedRange(); if r.length == 0 { var m = typed(r.location); if v == nil || (v is Bool && m[k] != nil) { m[k] = nil } else { m[k] = v }; next = m; sync(); return }; remember(); if v == nil || (v is Bool && shared(r)[k] != nil) { store.removeAttribute(k, range: r) } else { store.addAttribute(k, value: v!, range: r) }; redone(r) }
  /// Turns the words picked out into a link. With none picked, the address itself goes in.
  func link(_ u: String?) { let r = selectedRange(); guard let u else { var q = NSRange(location: 0, length: 0); if r.length > 0 { look(.lTo, nil) } else if let at = [r.location - 1, r.location].first(where: { looksAt($0)[.lTo] != nil }) { store.attribute(.lTo, at: at, longestEffectiveRange: &q, in: para(at)); remember(); store.removeAttribute(.lTo, range: q); redone(r) }; return }
    if r.length > 0 { look(.lTo, u) } else { remember(); var m = lineAt(para(r.location).location); m[.lTo] = u; swap(r, NSAttributedString(string: u, attributes: m)) } }
  func insert(_ p: Para) { put([p]) }
  /// Puts blocks in at the cursor: in the sentence when it's only words, on lines of their own otherwise.
  private func put(_ l: [Para], over: Bool = true) { guard !l.isEmpty else { return }; remember(); var r = selectedRange(); if r.length > 0 { if thing(r.location) != nil && r.length == 1 { r = NSRange(location: NSMaxRange(para(r.location)) - 1, length: 0) } else { swap(r, NSAttributedString()); r = selectedRange() } }; let p = para(r.location), onThing = thing(p.location) != nil
    if l.count == 1, l[0].k == "p", !onThing { let a = rich(l[0], end: false), m = lineAt(p.location); for k in LINE { a.removeAttribute(k, range: NSRange(location: 0, length: a.length)) }; a.addAttributes(m, range: NSRange(location: 0, length: a.length)); return swap(r, a) }
    let a = rich(l), lastThing = l.last!.isThing; var at = p
    if p.length > 1 { if !onThing && r.location < NSMaxRange(p) - 1 && r.location > p.location { store.insert(NSAttributedString(string: "\n", attributes: lineAt(p.location)), at: r.location); at = NSRange(location: r.location + 1, length: 0) } else { at = NSRange(location: r.location == p.location && !onThing ? p.location : NSMaxRange(p), length: 0) } }
    swap(at, a, at.location + a.length - (lastThing ? 0 : 1)) }
  /// Makes a picture on the page smaller or bigger.
  func resize(_ n: Int?) { let r = selectedRange(); guard let t = thing(r.location) else { return }; remember(); t.p.size = n; lay.invalidateLayout(forCharacterRange: para(r.location), actualCharacterRange: nil); fit(); sync(); needsDisplay = true; pen.touched() }
  func tick(_ at: Int) { let p = para(at); guard kind(p.location) == "todo" else { return }; remember(); mark(p, "todo", depth(p.location), done: !done(p.location)); redone(selectedRange()) }
  /// Carries the lines picked out past the one above or below.
  private func shift(_ d: Int) { let r = selectedRange(), a = para(r.location), me = a.union(para(max(r.location, NSMaxRange(r) - 1))); if d < 0 ? me.location == 0 : NSMaxRange(me) >= store.length { return }; let o = d < 0 ? para(me.location - 1) : para(NSMaxRange(me)), both = me.union(o); remember(); let m = store.attributedSubstring(from: me), x = store.attributedSubstring(from: o), n = NSMutableAttributedString(attributedString: d < 0 ? m : x); n.append(d < 0 ? x : m); store.replaceCharacters(in: both, with: n); settle(); setSelectedRange(NSRange(location: r.location + (d < 0 ? -o.length : o.length), length: r.length)); scrollRangeToVisible(selectedRange()) }

  // Typing
  override func insertText(_ s: Any, replacementRange: NSRange) { let t = s as? String ?? (s as? NSAttributedString)?.string ?? ""; if t == "\n" { return insertNewline(nil) }; if t.contains("\n") { return words(t) }
    if thing(para(selectedRange().location).location) != nil { insertNewline(nil) }
    let p = para(selectedRange().location); typingAttributes = dressed(lineAt(p.location).merging(typed(selectedRange().location)) { $1 }); super.insertText(t, replacementRange: replacementRange); if hasMarkedText() || t.count != 1 { return }; short(t) }
  private static let INLINE = [("**", NSAttributedString.Key.lB), ("~~", .lS), ("==", .lHi), ("`", .lC), ("*", .lI)], STARTS = ["#": "h1", "##": "h2", "###": "h3", "-": "bullet", "*": "bullet", "•": "bullet", "1.": "number", "1)": "number", "[]": "todo", "[ ]": "todo", "-[]": "todo", ">": "quote", "!": "callout"]
  /// The quick ways to write: "# " for a heading, "- " for a list, "/" for the menu, **bold** and the like.
  private func short(_ t: String) { let c = selectedRange().location, p = para(c), k = kind(p.location); if k == "code" { return }; let before = ns.substring(with: NSRange(location: p.location, length: c - p.location)); func become(_ k: String) { remember(); store.deleteCharacters(in: NSRange(location: p.location, length: c - p.location)); settle(); setSelectedRange(NSRange(location: p.location, length: 0)); mark(para(p.location), k, depth(p.location)); redone(selectedRange()) }
    if t == " ", let to = PageText.STARTS[String(before.dropLast())], k == "p" || (k == "bullet" && to == "todo") { return become(to) }
    if before == "```" && k == "p" { return become("code") }; if before == "---" && k == "p" && p.length == 4 { remember(); store.deleteCharacters(in: NSRange(location: p.location, length: 3)); settle(); setSelectedRange(NSRange(location: p.location, length: 0)); return put([Para(k: "line")]) }
    if t == "/" && (before == "/" || before.hasSuffix(" /")) { pen.slash = Slash(at: c - 1); return slashed() }
    for (m, key) in PageText.INLINE where before.hasSuffix(m) { let n = (m as NSString).length, inner = String(before.dropLast(n)); guard let a = inner.range(of: m, options: .backwards) else { continue }; let w = String(inner[a.upperBound...]); if w.isEmpty || w.first == " " || w.last == " " || (m == "*" && (w.contains("*") || inner[..<a.lowerBound].hasSuffix("*"))) { continue }
      let at = p.location + (String(inner[..<a.lowerBound]) as NSString).length, len = (w as NSString).length; if m == "*" && at > p.location && !ns.substring(with: NSRange(location: at - 1, length: 1)).trim.isEmpty { continue }; remember(); store.deleteCharacters(in: NSRange(location: c - n, length: n)); store.deleteCharacters(in: NSRange(location: at, length: n)); store.addAttribute(key, value: key == .lHi ? 95.0 as Any : true, range: NSRange(location: at, length: len)); settle(); setSelectedRange(NSRange(location: at + len, length: 0)); next = looksAt(at - 1 >= p.location ? at - 1 : -1); return sync() } }
  /// Keeps the / menu in step with what's typed after it.
  private func slashed() { guard var s = pen.slash else { return }; let c = selectedRange().location; guard c > s.at, s.at < store.length, selectedRange().length == 0, ns.substring(with: NSRange(location: s.at, length: 1)) == "/" else { pen.slash = nil; return }; let q = ns.substring(with: NSRange(location: s.at + 1, length: c - s.at - 1)); if q.contains("\n") || q.hasPrefix(" ") { pen.slash = nil; return }; if q != s.q { s.i = 0 }; s.q = q; let g = lay.glyphIndexForCharacter(at: s.at); s.spot = CGPoint(x: lay.location(forGlyphAt: g).x, y: lay.line(s.at).base + 12); pen.slash = s; if pen.picks.isEmpty { pen.slash = nil; return }
    // Near the bottom of the window the menu goes above the line, so all of it can be seen.
    let h = Slash.tall(pen.picks.count), up = lay.line(s.at).base - look.size(kind(s.at)) - 8 - h; if s.spot.y + h + 8 > visibleRect.maxY, up > visibleRect.minY { s.spot.y = up; pen.slash = s } }
  override func insertNewline(_ s: Any?) { if pen.slash != nil { return pen.pick() }; if selectedRange().length > 0 && thing(selectedRange().location) == nil { cut(selectedRange()) }; let c = selectedRange().location, p = para(c), k = kind(p.location), n = depth(p.location), empty = p.length == 1, end = NSMaxRange(p) - 1
    if thing(p.location) != nil { remember(); let up = c == p.location && selectedRange().length == 0; store.insert(NSAttributedString(string: "\n", attributes: lineMarks("p")), at: up ? p.location : NSMaxRange(p)); settle(); return setSelectedRange(NSRange(location: up ? p.location : NSMaxRange(p), length: 0)) }
    if empty && k != "p" && (!["quote", "callout", "code"].contains(k) || NSMaxRange(p) >= store.length || kind(NSMaxRange(p)) != k) { remember(); if n > 0 { mark(p, k, n - 1) } else { mark(p, "p") }; return redone(selectedRange()) }
    remember(); let head = k.hasPrefix("h"); store.insert(NSAttributedString(string: "\n", attributes: head && c == p.location ? lineMarks("p") : lineAt(p.location)), at: c); let below = para(c + 1); if head && c == end { mark(below, "p") } else if k == "todo" && c > p.location { mark(below, "todo", n) }; touched_ = NSRange(location: p.location, length: NSMaxRange(below) - p.location); settle(); setSelectedRange(NSRange(location: c + 1, length: 0)); scrollRangeToVisible(selectedRange()) }
  override func insertLineBreak(_ s: Any?) { insertNewline(s) }
  override func insertNewlineIgnoringFieldEditor(_ s: Any?) { insertNewline(s) }
  /// Takes away the picture, line or link that's picked out, and leaves an empty line.
  private func drop() -> Bool { let r = selectedRange(); guard r.length == 1, thing(r.location) != nil else { return false }; remember(); swap(para(r.location), NSAttributedString(string: "\n", attributes: lineMarks("p")), r.location); return true }
  override func deleteBackward(_ s: Any?) { if drop() { return }; let r = selectedRange(), p = para(r.location), k = kind(p.location); guard r.length == 0, r.location == p.location else { super.deleteBackward(s); return }
    if k != "p" && thing(p.location) == nil { remember(); if depth(p.location) > 0 { mark(p, k, depth(p.location) - 1) } else { mark(p, "p") }; return redone(r) }; if r.location == 0 { return }; let up = para(r.location - 1); if thing(up.location) != nil { if p.length == 1 && NSMaxRange(p) < store.length { cut(p) }; return setSelectedRange(NSRange(location: up.location, length: 1)) }
    if thing(p.location) != nil { if up.length == 1 { cut(up) } else { setSelectedRange(NSRange(location: r.location - 1, length: 0)) }; return }; super.deleteBackward(s) }
  override func deleteForward(_ s: Any?) { if drop() { return }; let r = selectedRange(); if r.length == 0 { if r.location >= store.length - 1 { return }; if thing(r.location) != nil { return setSelectedRange(NSRange(location: r.location, length: 1)) }; if r.location == NSMaxRange(para(r.location)) - 1, thing(r.location + 1) != nil { return setSelectedRange(NSRange(location: r.location + 1, length: 1)) } }; super.deleteForward(s) }
  private func indent(_ d: Int) { let r = selectedRange(), l = lines(r).filter { PARA_LISTS.contains(kind($0.location)) }; if l.isEmpty { if d > 0, kind(para(r.location).location) == "code" { insertText("  ", replacementRange: r) }; return }; remember(); for p in l { mark(p, kind(p.location), max(0, min(6, depth(p.location) + d)), done: done(p.location)) }; redone(r) }
  override func insertTab(_ s: Any?) { if pen.slash != nil { pen.pick() } else { indent(1) } }
  override func insertBacktab(_ s: Any?) { indent(-1) }
  private func step(_ d: Int) -> Bool { guard var x = pen.slash else { return false }; let n = pen.picks.count; x.i = (x.i + d + n) % n; pen.slash = x; return true }
  override func moveUp(_ s: Any?) { if !step(-1) { super.moveUp(s) } }
  override func moveDown(_ s: Any?) { if !step(1) { super.moveDown(s) } }
  override func cancelOperation(_ s: Any?) { pen.slash = nil }
  override func complete(_ s: Any?) { pen.slash = nil }
  override func moveParagraphBackwardAndModifySelection(_ s: Any?) { shift(-1) }
  override func moveParagraphForwardAndModifySelection(_ s: Any?) { shift(1) }
  override func performKeyEquivalent(with e: NSEvent) -> Bool { guard window?.firstResponder === self, e.modifierFlags.contains(.command), let c = e.charactersIgnoringModifiers?.low else { return super.performKeyEquivalent(with: e) }; let up = e.modifierFlags.contains(.shift), alt = e.modifierFlags.contains(.option)
    if alt && !up, let n = Int(c), n < 9 { turn(["p", "h1", "h2", "h3", "todo", "bullet", "number", "quote", "code"][n], toggle: false); return true }; if alt { return super.performKeyEquivalent(with: e) }
    switch (c, up) { case ("b", false): look(.lB, true); case ("i", false): look(.lI, true); case ("u", false): look(.lU, true); case ("e", false): look(.lC, true); case ("x", true): look(.lS, true); case ("h", true): look(.lHi, pen.hi == nil ? 95.0 : nil); case ("\r", false): let p = para(selectedRange().location).location; if let id = thing(p)?.p.page { open(id) } else { tick(p) }; default: return super.performKeyEquivalent(with: e) }; return true }

  // Copy, paste and drop
  override func copy(_ s: Any?) { let r = selectedRange(); if r.length == 0 { return }; let l = paras(r), b = clip; b.clearContents(); b.declareTypes([BLOCKS, .string], owner: nil); b.setData((try? JSONEncoder().encode(l)) ?? Data(), forType: BLOCKS); b.setString(l.count == 1 ? l[0].isThing ? "" : l[0].t : markText(l) { S.pages.by($0).map { S.titleOf($0) } ?? "" }, forType: .string) }
  override func cut(_ s: Any?) { copy(s); if !drop() && selectedRange().length > 0 { cut(selectedRange()) } }
  override func paste(_ s: Any?) { take(clip) }
  override func pasteAsPlainText(_ s: Any?) { if let t = clip.string(forType: .string) { put(t.components(separatedBy: "\n").map { Para(k: kind(para(selectedRange().location).location) == "code" ? "code" : "p", t: $0) }) } }
  override func pasteAsRichText(_ s: Any?) { paste(s) }
  @discardableResult func take(_ b: NSPasteboard) -> Bool { pen.slash = nil; if let d = b.data(forType: BLOCKS), let l = try? JSONDecoder().decode([Para].self, from: d), !l.isEmpty { put(l.count == 1 && !l[0].isThing ? [Para(t: l[0].t, m: l[0].m)] : l); return true }
    if let t = b.string(forType: .string)?.orNil, b.types?.contains(.fileURL) != true { if selectedRange().length > 0, t.trim.parts(" ").count == 1, let u = asLink(t) { link(u) } else { words(t) }; return true }; if let c = carried(b) { pen.picture(c); return true }; return false }
  /// Words from anywhere else. Lists, headings and the like are recognised.
  private func words(_ t: String) { let t = t.replacingOccurrences(of: "\r\n", with: "\n"); if kind(para(selectedRange().location).location) == "code" { let l = t.components(separatedBy: "\n"); put(l.count == 1 ? [Para(t: t)] : l.map { Para(k: "code", t: $0) }); return }; var l = readMarks(t); while l.count > 1, l.last == Para() { l.removeLast() }; if l.count > 2, zip(l, l.dropFirst()).contains(where: { $0.k == "p" && $1.k != "p" || $0.k != "p" }) { l.removeAll { $0 == Para() } }; if l.count == 1, l[0].k == "p" || !(para(selectedRange().location).length == 1) { if l[0].isThing { l = [Para(t: t)] } else { l[0].k = "p" } }; put(l) }
  override func dragSelection(with e: NSEvent, offset: NSSize, slideBack: Bool) -> Bool { false }
  override func draggingEntered(_ i: NSDraggingInfo) -> NSDragOperation { .copy }
  override func draggingUpdated(_ i: NSDraggingInfo) -> NSDragOperation { setSelectedRange(NSRange(location: characterIndexForInsertion(at: convert(i.draggingLocation, from: nil)), length: 0)); return .copy }
  override func prepareForDragOperation(_ i: NSDraggingInfo) -> Bool { true }
  override func performDragOperation(_ i: NSDraggingInfo) -> Bool { focus(); return take(i.draggingPasteboard) }
  override func concludeDragOperation(_ i: NSDraggingInfo?) {}

  // The mouse
  private func open(_ id: String) { if S.pages.by(id) == nil { return }; pen.flush(); ui.note = id }
  /// The box to tick, or the thing, that's under a point.
  private func under(_ e: NSEvent) -> (tick: Int?, thing: Int?) { let q = convert(e.locationInWindow, from: nil); guard let c = textContainer, store.length > 0 else { return (nil, nil) }; let at = lay.characterIndexForGlyph(at: lay.glyphIndex(for: q, in: c)), p = para(at), l = lay.line(at).r; guard q.y >= l.minY, q.y <= l.maxY else { return (nil, nil) }
    if kind(p.location) == "todo", at < p.location + 1 || lay.line(p.location).r == l { let x = Double(depth(p.location)) * STEP; if q.x >= x - 2 && q.x <= x + MARGIN - 3 { return (p.location, nil) } }; if thing(p.location) != nil { let r = lay.boundingRect(forGlyphRange: lay.glyphRange(forCharacterRange: NSRange(location: p.location, length: 1), actualCharacterRange: nil), in: c); if r.contains(q) { return (nil, p.location) } }; return (nil, nil) }
  override func mouseDown(with e: NSEvent) { pen.slash = nil; let u = under(e); if let t = u.tick { focus(); return tick(t) }; if let t = u.thing { focus(); if let id = thing(t)?.p.page { return open(id) }; return setSelectedRange(NSRange(location: t, length: 1)) }; super.mouseDown(with: e) }
  override func mouseMoved(with e: NSEvent) { let u = under(e); if u.tick != nil || u.thing.flatMap({ thing($0)?.p.page }) != nil { NSCursor.pointingHand.set() } else { super.mouseMoved(with: e) } }
  func textView(_ v: NSTextView, clickedOnLink l: Any, at i: Int) -> Bool { openLink(l as? String ?? (l as? URL)?.absoluteString); return true }
  override func menu(for e: NSEvent) -> NSMenu? { let m = super.menu(for: e); for t in ["Font", "Layout Orientation", "Substitutions", "Transformations", "Speech"] { if let i = m?.items.first(where: { $0.title == t }) { m?.removeItem(i) } }; return m }

  override func draw(_ r: NSRect) { super.draw(r); let c = selectedRange(), p = para(c.location); guard p.length == 1, c.length == 0, window?.firstResponder === self || store.length == 1 else { return }; let k = kind(p.location), t = k == "p" ? store.length == 1 ? "Start writing, or type / for headings, lists and pictures" : "Type / for headings, lists and pictures" : BLOCK_PICKS.first { $0.id == k }?.name ?? ""
    let z = dressed(lineMarks(k)), f = z[.font] as! NSFont, x = (z[.paragraphStyle] as! NSParagraphStyle).firstLineHeadIndent + Double(depth(p.location)) * STEP; NSAttributedString(string: t, attributes: [.font: f, .foregroundColor: NSColor(T.ink3)]).draw(at: NSPoint(x: x, y: lay.line(p.location).base - f.ascender)) }
}
/// Puts the box on a page.
struct PageEditor: NSViewRepresentable { let pen: Pen, words: [Para], look: PageLook
  func makeNSView(context: Context) -> PageText { let v = PageText(pen, look); pen.view = v; v.relook(look); return v }
  func updateNSView(_ v: PageText, context: Context) { if v.look != look { v.relook(look) }; if words != pen.last && !pen.dirty { pen.last = words; v.load(words) } }
}
