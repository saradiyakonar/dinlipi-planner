import SwiftUI
@testable import Core
@testable import Links
// A page of notes: the bar along the top, the page itself, and the subtopics inside it.
private let PAGE_ICONS = ["page", "graduation", "brain", "book", "bulb", "laptop", "code", "flask", "rocket", "target", "telescope", "layers", "bolt", "star", "flag", "heart", "sprout", "flower", "coffee", "music", "camera", "map", "wallet", "home"]
private let PENS: [(hue: Double, name: String)] = [(95, "Yellow"), (60, "Orange"), (20, "Coral"), (350, "Pink"), (300, "Violet"), (235, "Sky"), (195, "Teal"), (150, "Green")]
private let PAGE_LETTERS = [Opt("clean", "Clean"), Opt("book", "Bookish"), Opt("type", "Typewriter")]
struct NoteView: View { let id: String; @State private var pen: Pen; @State private var title: String; @State private var edit: Todo?; @State private var over = false
  init(id: String) { self.id = id; _pen = State(initialValue: Pen(id)); _title = State(initialValue: S.pages.by(id).map { S.titleOf($0) } ?? "") }
  private func set(_ f: (inout NotePage) -> Void) { update { $0.pages.edit(id) { f(&$0); $0.updatedAt = ms(now()) } } }
  private func back() { pen.flush(); ui.note = S.pages.by(id)?.parent.flatMap { S.pages.by($0)?.id } }
  private func rename(_ t: String) { title = t; if !t.trim.isEmpty || S.pages.by(id)?.parent != nil { update { $0.rename(page: id, t, ms(now())) } } }
  private func drop() { pen.flush(); let p = S.pages.by(id), n = p.map { S.titleOf($0) }?.orNil ?? "Page"; ui.note = p?.parent; undoable(p?.parent == nil ? "Notes on \(n) deleted" : "\(n) deleted") { d in d.drop(page: id); if let t = p?.task { d.tasks.edit(t) { $0.note = "" } } } }
  var body: some View { let s = S, p = s.pages.by(id) ?? NotePage(id: id), trail = s.trail(id), root = trail.first ?? p, kids = s.pages.contains { $0.parent == root.id }, side = T.w > 1180
    VStack(spacing: 10) { bar(s, p, trail); PenBar(pen: pen).frame(maxWidth: .infinity, alignment: .leading)
      HStack(alignment: .top, spacing: 16) {
        ScrollView { sheet(s, p).padding(.bottom, 30) }.scrollBounceBehavior(.basedOnSize).round(24)
        if side { Subtopics(root: root, here: id, kids: kids, add: { pen.subtopic() }).frame(width: 236) } } }
      .padding(EdgeInsets(top: 14, leading: 18, bottom: 0, trailing: 22)).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top).accessibilityElement(children: .contain).accessibilityLabel("Notes")
      .onAppear { Pen.open = pen; DispatchQueue.main.async { if !title.isEmpty { pen.view?.focus() } } }.onDisappear { pen.flush(); update { $0.tidy(page: id) } }
      .sheet(for: $edit) { t, c in TaskSheet(t, close: c) } }
  private func bar(_ s: Planner, _ p: NotePage, _ trail: [NotePage]) -> some View { let home = PAGES.first { $0.id == ui.page }?.name ?? "Dinlipi", topic = s.topics.by(trail.first?.topic)
    return HStack(spacing: 4) { IB("arrowL", "Back", act: back); HStack(spacing: 7) { Linky(home, T.ink2) { pen.flush(); ui.note = nil }; if let b = s.subjects.by(topic?.subjectId) { Icon("chevR", 13).fg(T.ink3); Text(b.name).fg(T.ink2).one() }; ForEach(trail.dropLast()) { q in Icon("chevR", 13).fg(T.ink3); Linky(s.titleOf(q).orNil ?? "Untitled", T.ink2) { pen.flush(); ui.note = q.id }.one() }; Icon("chevR", 13).fg(T.ink3); Text(s.titleOf(p).orNil ?? "Untitled").t(13.5, 560).one() }.t(13.5).grow()
      if let t = s.tasks.by(p.task) { Btn("Task details", small: true, icon: "edit") { pen.flush(); edit = S.tasks.by(t.id) } }
      Pop("Page look", pad: true, width: 340) { _, flip in Btn("Page look", small: true, icon: "palette", flip) } content: { _ in Looks(id: id) { set($0) } }
      Dots("More for this page", [MI("Add a subtopic", "page") { pen.subtopic() }, MI("Copy as text", "copy") { pen.flush(); let d = S; copyText("\(title)\n\n" + markText(d.pages.by(id)?.body ?? []) { d.pages.by($0).map { d.titleOf($0) } ?? "" }, "Page copied") }, MI("Delete page", "trash", bad: true, drop)]) } }
  private func sheet(_ s: Planner, _ p: NotePage) -> some View { let top = p.cover != nil || p.band != nil, look = PageLook(letters: p.letters ?? "clean", small: p.small == true, hue: p.hue)
    return VStack(spacing: 0) {
      if let c = p.cover { PhotoView(p: c, most: 1800) { T.tl(p.hue) }.frame(height: 190).accessibilityHidden(true) } else if let b = p.band { T.fl(b).frame(height: 120).accessibilityHidden(true) }
      VStack(alignment: .leading, spacing: 0) {
        if let i = p.icon { Icon(i, 30, w: 1.7).fg(T.xl(p.hue)).frame(width: 64, height: 64).background(RoundedRectangle(cornerRadius: 20).fill(T.tl(p.hue))).overlay { if top { RoundedRectangle(cornerRadius: 23).strokeBorder(T.card, lineWidth: 4).padding(-4) } }.padding(.top, top ? -32 : 0).padding(.bottom, 14) }
        Inp(Binding(get: { title }, set: { if $0 != title { rename($0) } }), "Untitled", label: "Page title", max: 200, focus: title.isEmpty, bare: true, size: 40, serif: true, enter: { pen.view?.focus() }, blur: { if title.trim.isEmpty { title = S.pages.by(id).map { S.titleOf($0) } ?? "" } })
        facts(s, p).padding(.top, 6).padding(.bottom, 20)
        PageEditor(pen: pen, words: p.body, look: look).frame(height: max(pen.tall + 40, 340)).overlay(alignment: .topLeading) { if let x = pen.slash { SlashMenu(pen: pen, at: x).offset(x: x.spot.x, y: x.spot.y) } }.dropSpot { b in _ = pen.view?.take(b) } }
        .frame(maxWidth: p.wide == true ? .infinity : 760, alignment: .leading).padding(.horizontal, 48).padding(.top, top ? 30 : 40).padding(.bottom, 40).frame(maxWidth: .infinity) }
      .background(T.card).round(24).contentShape(Rectangle()) }
  /// What the page belongs to, in a line.
  @ViewBuilder private func facts(_ s: Planner, _ p: NotePage) -> some View { let day = ui.day
    if let t = s.topics.by(p.topic) { HStack(spacing: 10) { Text(t.stage > 0 ? (t.next ?? day) <= day ? "Ready to revise" : "Revise \(relLow(t.next!, day))" : "Not started").sm().fg(T.ink2); if t.stage == 0 { Btn("Studied it", small: true) { update { $0.reviewTopic(t.id, .good, day) }; toast("\(t.name) studied", sub: "It comes back tomorrow.", icon: "check") } } } }
    else if let t = s.tasks.by(p.task) { HStack(spacing: 10) { Check(t.done, t.title, c: 155, size: 19) { update { $0.toggleTask(t.id, day) } }; Text([t.done ? "Done" : STATUS.first { $0.v == statusOf(t) }?.label, s.projects.by(t.projectId)?.name, t.due.map { "due \(relLow($0, day))" }].said).sm().fg(T.ink2) } }
    else { Text("Edited \(ago(Double(p.updatedAt)))").sm().fg(T.ink2) } }
}
/// The tools along the top of the page.
private struct PenBar: View { let pen: Pen; @State private var link = ""
  private func tool(_ i: String, _ l: String, _ on: Bool, _ tip: String? = nil, _ act: @escaping () -> Void) -> some View { Press(0.92, act) { o in Icon(i, 16).fg(on ? T.accText : o ? T.ink : T.ink2).frame(width: 30, height: 30).background(RoundedRectangle(cornerRadius: 9).fill(on ? T.accSoft : o ? T.well : .clear)) }.say(l, tip: tip ?? l).accessibilityAddTraits(on ? .isSelected : []) }
  private func gap() -> some View { Rectangle().fill(T.line).frame(width: 1, height: 18).padding(.horizontal, 5) }
  private func inks(_ now: Double?, _ key: NSAttributedString.Key, _ none: String, _ close: @escaping () -> Void) -> some View { VStack(alignment: .leading, spacing: 10) { Rows(4, 8) { ForEach(PENS, id: \.hue) { x in Press(0.92) { close(); pen.look(key, x.hue) } label: { o in Text("Aa").t(14, 620).fg(key == .lInk ? T.xl(x.hue, 0.15) : T.ink).frame(maxWidth: .infinity).frame(height: 34).background(RoundedRectangle(cornerRadius: 10).fill(key == .lHi ? T.fl(x.hue) : o ? T.well : T.tl(x.hue))).ring(10, now == x.hue ? T.ink : .clear, 2) }.say(x.name) } }; Btn(none, .ghost, small: true, off: now == nil) { close(); pen.look(key, nil) } } }
  var body: some View { let now = BLOCK_PICKS.first { $0.id == pen.kind }
    HStack(spacing: 2) { Pop("Kind of block") { _, flip in Press(1, flip) { o in HStack(spacing: 7) { Text(now?.name ?? THING_PICKS.first { $0.id == pen.kind }?.name ?? "Text").t(13, 540).one().frame(width: 92, alignment: .leading); Icon("chevD", 14) }.fg(T.ink).padding(.horizontal, 10).frame(height: 30).background(RoundedRectangle(cornerRadius: 9).fill(o ? T.well : .clear)) }.accessibilityLabel("Kind of block").accessibilityValue(now?.name ?? "") } content: { close in MenuList(items: BLOCK_PICKS.map { k in MI(k.name, k.icon) { pen.view?.turn(k.id, toggle: false); pen.view?.focus() } }, picked: now?.name, close: close) }
      gap(); tool("bold", "Bold", pen.on.contains(.lB), "Bold, ⌘B") { pen.look(.lB) }; tool("italic", "Italic", pen.on.contains(.lI), "Italic, ⌘I") { pen.look(.lI) }; tool("underline", "Underline", pen.on.contains(.lU), "Underline, ⌘U") { pen.look(.lU) }; tool("strike", "Strikethrough", pen.on.contains(.lS), "Strikethrough, ⇧⌘X") { pen.look(.lS) }; tool("code", "Code in a sentence", pen.on.contains(.lC), "Code in a sentence, ⌘E") { pen.look(.lC) }
      gap(); Pop("Highlight", pad: true, width: 240) { _, flip in tool("marker", "Highlight", pen.hi != nil, "Highlight, ⇧⌘H", flip) } content: { c in inks(pen.hi, .lHi, "No highlight", c) }
      Pop("Text colour", pad: true, width: 240) { _, flip in tool("ink", "Text colour", pen.ink != nil, nil, flip) } content: { c in inks(pen.ink, .lInk, "Usual colour", c) }
      Pop("Link", pad: true, width: 320) { _, flip in tool("link", "Link", pen.link != nil) { link = pen.link ?? ""; flip() } } content: { c in let go = { if let u = asLink(link) ?? asLink("https://" + link.trim), link.contains(".") { c(); pen.view?.link(u); pen.view?.focus() } }; VStack(alignment: .leading, spacing: 10) { Inp($link, "Paste an address", label: "Link address", max: 2000, focus: true, soft: true, enter: go); HStack { if pen.link != nil { Btn("Remove link", .ghost, small: true) { c(); pen.view?.link(nil); pen.view?.focus() } }; Spacer(); Btn("Add link", .main, small: true, off: !link.contains("."), go) } } }
      gap(); tool("list", "Bulleted list", pen.kind == "bullet") { pen.put("bullet") }; tool("listN", "Numbered list", pen.kind == "number") { pen.put("number") }; tool("steps", "Checklist", pen.kind == "todo") { pen.put("todo") }
      gap(); tool("image", "Add a picture", false) { pen.put("image") }; tool("page", "Add a subtopic", false) { pen.subtopic() }
      if let t = pen.thing, t.k == "image" { gap(); Seg("Picture size", t.size ?? 3, [Opt(1, "Small"), Opt(2, "Medium"), Opt(3, "Full")]) { pen.view?.resize($0 == 3 ? nil : $0); pen.view?.focus() } } }
      .padding(.horizontal, 7).frame(height: 42).plate(16, T.card, T.shade).accessibilityElement(children: .contain).accessibilityLabel("Writing tools") } }
/// What / opens, right where you're typing.
private struct SlashMenu: View { let pen: Pen, at: Slash
  var body: some View { let l = pen.picks; ScrollViewReader { r in ScrollView { VStack(spacing: 0) { ForEach(Array(l.enumerated()), id: \.element.id) { i, k in Press(1) { pen.pick(i) } label: { o in HStack(spacing: 10) { Icon(k.icon, 16).fg(T.ink2); Text(k.name).t(13.5, 500).one().grow() }.padding(.horizontal, 11).frame(height: 34).background(RoundedRectangle(cornerRadius: 11).fill(at.i == i || o ? T.well : .clear)) }.id(i) } } }.frame(height: Slash.tall(l.count) - 14).onChange(of: at.i) { _, v in r.scrollTo(v) } }
    .padding(7).frame(width: 222).plate(18, T.card, T.lift).accessibilityElement(children: .contain).accessibilityLabel("Blocks") } }
/// Every page under this one, so you can hop between them.
private struct Subtopics: View { let root: NotePage, here: String, kids: Bool, add: () -> Void
  private struct Leaf: Identifiable { let p: NotePage, deep: Int; var id: String { p.id } }
  private var all: [Leaf] { let s = S; var o: [Leaf] = [], seen = Set<String>(); func go(_ p: NotePage, _ d: Int) { if !seen.insert(p.id).inserted { return }; o.append(Leaf(p: p, deep: d)); s.inside(p.id).forEach { go($0, d + 1) } }; go(root, 0); return o }
  var body: some View { VStack(alignment: .leading, spacing: 8) { HStack { Text("Subtopics").s(20).grow().accessibilityAddTraits(.isHeader); IB("plus", "New subtopic", s: true, act: add) }
      if kids { Upto(max(200, T.tall - 260)) { VStack(spacing: 1) { ForEach(all) { l in let on = l.p.id == here; Press(1) { if !on { Pen.open?.flush(); ui.note = l.p.id } } label: { o in HStack(spacing: 8) { Icon(l.p.icon ?? "page", 14).fg(T.xl(l.p.hue)); Text(S.titleOf(l.p).orNil ?? "Untitled").t(13, on ? 560 : 450).fg(on ? T.ink : T.ink2).one().grow() }.padding(.leading, 9 + Double(min(l.deep, 5)) * 13).padding(.trailing, 8).frame(height: 31).background(RoundedRectangle(cornerRadius: 10).fill(on || o ? T.well : .clear)) }.accessibilityAddTraits(on ? .isSelected : []) } } }.padding(.horizontal, -7) }
      else { Text("Break this into smaller pages. Each one can hold more.").sm().fg(T.ink2).wraps() } }.padding(18).frame(maxWidth: .infinity, alignment: .leading).plate(24, T.card, T.shade).accessibilityElement(children: .contain).accessibilityLabel("Subtopics") } }
/// How this page looks: letters, width, icon, colour and cover.
private struct Looks: View { let id: String, set: ((inout NotePage) -> Void) -> Void
  private func line(_ t: String, _ on: Bool, _ f: @escaping (Bool) -> Void) -> some View { HStack { Text(t).t(13.5).grow(); Switch(on, t, f) } }
  var body: some View { let p = S.pages.by(id) ?? NotePage(id: id)
    VStack(alignment: .leading, spacing: 15) { Seg("Letters", p.letters ?? "clean", PAGE_LETTERS) { v in set { $0.letters = v == "clean" ? nil : v } }
      line("Smaller text", p.small == true) { v in set { $0.small = v ? true : nil } }; line("Full width", p.wide == true) { v in set { $0.wide = v ? true : nil } }
      Field("Colour") { HuePick(p.hue) { h in set { $0.hue = h; if $0.band != nil { $0.band = h } } } }
      Field("Cover") { Wrap(6) { Chip("None", on: p.cover == nil && p.band == nil) { set { $0.cover = nil; $0.band = nil } }; Chip("Colour", p.hue, on: p.cover == nil && p.band != nil) { set { $0.cover = nil; $0.band = $0.hue } }; Chip("Picture", icon: "image", on: p.cover != nil) { if let u = Mac.pickPhoto(), let d = try? Data(contentsOf: u) { later { if let q = await bring(.pic(d, u.lastPathComponent)) { set { $0.cover = q; $0.band = nil } } } } } } }
      Field("Icon") { Rows(8, 4) { ForEach(PAGE_ICONS, id: \.self) { i in let on = p.icon == i; Press(0.92) { set { $0.icon = on ? nil : i } } label: { o in Icon(i, 17).fg(on ? T.xl(p.hue) : T.ink2).frame(maxWidth: .infinity).frame(height: 32).background(RoundedRectangle(cornerRadius: 10).fill(on ? T.tl(p.hue) : o ? T.well : .clear)) }.say("Icon: \(i)").accessibilityAddTraits(on ? .isSelected : []) } } } } } }
