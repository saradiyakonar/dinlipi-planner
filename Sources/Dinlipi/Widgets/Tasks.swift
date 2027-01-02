import SwiftUI
@testable import Core
@testable import Links
let PRI: [Int: (name: String, hue: Double)] = [1: ("Must do", 15), 2: ("Should do", 75), 3: ("Could do", 200)]
func pri(_ n: Int) -> (name: String, hue: Double) { PRI[n] ?? PRI[2]! }
/// Lengths to choose from, with the one it has now if that isn’t among them.
func LONGS(_ now: Int?) -> [Int] { let l = [15, 30, 45, 60, 90, 120, 180, 240]; return now == nil || l.contains(now!) ? l : (l + [now!]).sorted() }
/// A short list you type into: Enter adds the next one, clearing a line removes it.
struct Items: View { let list: [Tick]; var tick = false; let add: String, one: String; var icon: String?; let set: ([Tick]) -> Void; @State private var q = ""; @FocusState private var at: String?
  init(_ list: [Tick], tick: Bool = false, add: String, one: String, icon: String? = nil, _ set: @escaping ([Tick]) -> Void) { self.list = list; self.tick = tick; self.add = add; self.one = one; self.icon = icon; self.set = set }
  private func put(_ id: String, _ f: (inout Tick) -> Void) { var l = list; if let i = l.firstIndex(where: { $0.id == id }) { f(&l[i]); set(l) } }
  private func push() { if !q.trim.isEmpty { set(list + [Tick(id: uid(), text: q.trim, done: false)]); q = "" } }
  private func drop(_ id: String) { set(list.filter { $0.id != id }) }
  var body: some View { VStack(spacing: 0) {
      each(list) { n, i in Hov { over in HStack(alignment: .top, spacing: 10) { if tick { Check(i.done, i.text.isEmpty ? "Untitled \(one)" : i.text) { put(i.id) { $0.done.toggle() } } } else if let icon { Icon(icon, 16).fg(T.ink3).padding(.top, 2) }
          TextField("", text: Binding(get: { i.text }, set: { v in let t = String(v.replacingOccurrences(of: "\n", with: " ").prefix(500)); put(i.id) { $0.text = t } }), axis: .vertical).textFieldStyle(.plain).t(14).strikethrough(i.done).fg(i.done ? T.ink3 : T.ink).focused($at, equals: i.id).onSubmit { at = "" }.onKeyPress(.delete) { if i.text.isEmpty { drop(i.id); at = ""; return .handled }; return .ignored }.accessibilityLabel("Edit \(one)").padding(.vertical, 2)
          IB("x", "Remove \(one): \(i.text.cut(40))", s: true) { drop(i.id) }.quiet(over) }.li(n, 6) } }
      HStack(spacing: 10) { Icon("plus", 16).fg(T.ink3); TextField("", text: $q).textFieldStyle(.plain).hint(add, q.isEmpty).t(14).fg(T.ink).focused($at, equals: "").onSubmit { push(); at = "" }.accessibilityLabel(add) }.li(list.count, 9) }
    .submitScope().padding(.vertical, 3).padding(.horizontal, 12).plate(14, T.well).onChange(of: at) { was, new in if was == "" && new != "" { push() } else if let was, !was.isEmpty, was != new, let i = list.first(where: { $0.id == was }), i.text.trim.isEmpty { drop(was) } } } }
/// Everything about one piece of work: where it stands, the thinking, the steps, what happened, what shipped.
struct TaskSheet: View { let was: Todo?, close: () -> Void; @State private var f: Todo; @State private var status: Status; @State private var link = ""; private let shipping: Bool
  init(_ t: Todo?, start: ((inout Todo) -> Void)? = nil, close: @escaping () -> Void) { was = t; self.close = close; var x = t ?? Todo(id: "", title: "", createdAt: ui.day, order: 0); if t == nil { start?(&x) }; _f = State(initialValue: x); _status = State(initialValue: x.done ? .done : x.status ?? .todo); shipping = t == nil && x.done }
  private func save() { let title = f.title.trim; guard !title.isEmpty else { return }; let day = ui.day; var x = f; x.title = title; if !link.trim.isEmpty { x.links = (x.links ?? []) + [link.trim] }; let left = (x.steps ?? []).filter { !$0.text.trim.isEmpty }; x.steps = left.isEmpty ? nil : left; x.done = status == .done; x.doneAt = x.done ? (f.doneAt ?? day) : nil; x.status = x.done ? was?.status : status == .todo ? nil : status
    if x.links?.isEmpty == true { x.links = nil }; if x.updates?.isEmpty == true { x.updates = nil }; if x.waiting?.isEmpty == true { x.waiting = nil }; if x.shipNote?.isEmpty == true { x.shipNote = nil }; if x.ref?.isEmpty == true { x.ref = nil }; if x.from?.isEmpty == true { x.from = nil }
    moving { update { p in if let was { p.tasks.edit(was.id) { let c = $0.code, r = $0.pr; $0 = x; $0.id = was.id; $0.createdAt = was.createdAt; $0.order = was.order; $0.code = c; $0.pr = r } } else { p.addTask(title) { let i = $0.id, o = $0.order, c = $0.createdAt; $0 = x; $0.id = i; $0.order = o; $0.createdAt = c } } } }; close() }
  private func text(_ k: WritableKeyPath<Todo, String?>) -> Binding<String> { Binding(get: { f[keyPath: k] ?? "" }, set: { f[keyPath: k] = $0 }) }
  /// Keeps what's been changed here, then opens the task as a page.
  private func page() { guard let was, !f.title.trim.isEmpty else { return }; save(); openPage(task: was.id) }
  private func addLink() { if !link.trim.isEmpty { f.links = (f.links ?? []) + [link.trim]; link = "" } }
  var body: some View { let day = ui.day, from = S.meetings.by(f.meetingId), steps = f.steps ?? [], links = f.links ?? []
    Sheet(was != nil ? "Edit task" : shipping ? "Log something you shipped" : "Add a task", w: 760, close: close, submit: save) { FormBox {
      Field(shipping ? "What shipped" : "Task") { Inp($f.title, label: shipping ? "What shipped" : "Task", max: 200, focus: true) }
      if !shipping { Field("Where it stands") { Seg("Where it stands", status, STATUS.map { Opt($0.v, $0.label) }) { status = $0 } } }
      if status == .stuck { Field("Waiting on") { Inp(text(\.waiting), "Client files, a review, access", label: "Waiting on", max: 120) } }
      if status == .done { HStack(alignment: .top, spacing: 12) { Field("What was implemented") { Area_(text(\.shipNote), "What changed, and anything the next person should know.", label: "What was implemented", max: 4000) }; Field("Finished on") { DateIn("Finished on", f.doneAt ?? day, most: day) { f.doneAt = $0 ?? day } }.frame(width: 170) } }
      Rows(3, 12) { Field("Project") { Select("Project", f.projectId ?? "", [Opt("", "None")] + S.projects.map { Opt($0.id, $0.name) }) { f.projectId = $0.orNil } }
        Field("Kind") { Select("Kind", f.kind, [Opt(nil as TaskKind?, "Any")] + KINDS.map { Opt($0.v as TaskKind?, $0.label) }) { f.kind = $0 } }
        Field("Due") { DateIn("Due", f.due, clear: true) { f.due = $0 } } }
      if !shipping { Rows([.fr(1), .fr(1)], 12) { Field("How important") { Seg("How important", f.priority, [1, 2, 3].map { Opt($0, pri($0).name) }) { f.priority = $0 } }; Field("How long it takes") { Select("How long it takes", f.mins, [Opt(nil as Int?, "Let the plan guess")] + LONGS(f.mins).map { Opt($0 as Int?, fmtDur(Double($0))) }) { f.mins = $0 } } } }
      if let was, let p = S.page(task: was.id) { Field("Notes") { Press(1, page) { o in HStack(spacing: 11) { Icon(p.icon ?? "page", 17).fg(T.xl(p.hue)); VStack(alignment: .leading, spacing: 0) { Text("Open its page").t(14, 560); Text(gist(p).orNil ?? "Nothing written yet").sm().fg(T.ink2).one() }.grow(); Icon("chevR", 15).fg(T.ink3) }.padding(.horizontal, 14).padding(.vertical, 10).plate(14, o ? T.fl(p.hue, 0.7) : T.tl(p.hue)) } } } else { Field("Notes") { Area_($f.note, "Context, findings, half a plan.", label: "Notes", least: 120, max: 50000, most: 320); if was != nil { Btn("Turn into a page", small: true, icon: "page", off: f.title.trim.isEmpty, page).help("Room for headings, pictures and subtopics. Your notes move onto it.") } } }
      if !shipping { Field("Steps\(steps.isEmpty ? "" : ", \(steps.filter(\.done).count) of \(steps.count) done")") { Items(steps, tick: true, add: "Add a step", one: "step") { f.steps = $0 } } }
      Field("Links") { VStack(spacing: 4) { ForEach(Array(links.enumerated()), id: \.offset) { i, l in HStack(spacing: 7) { Icon("link", 15); Text(l).t(tab: true).one().textSelection(.enabled).grow(); IB("copy", "Copy \(l)", s: true) { copyText(l, "Link copied") }; IB("x", "Remove \(l)", s: true) { f.links!.remove(at: i) } } }; Inp($link, "PR, doc, Figma, ticket", label: "Add a link", max: 600, enter: addLink) } }
      if let was { TaskCode(id: was.id); Updates(list: f.updates ?? []) { f.updates = $0 } }
      if from != nil || f.from != nil || f.ref != nil { HStack(spacing: 6) { Icon("users", 14); Text((from.map { "From \($0.title.isEmpty ? "a meeting" : $0.title), \(relDay($0.date, day))" } ?? f.from.map { "From \($0)" } ?? "") + (f.ref.map { "\(from != nil || f.from != nil ? ". " : "")\($0)" } ?? "")).num(12.5).wraps() }.fg(T.ink2) } } }
    foot: { if let was { Btn("Delete", .bad) { undoable("Task deleted") { $0.drop(task: was.id) }; close() }; Spacer() }; Btn("Cancel", .ghost, close); Btn(was != nil ? "Save" : shipping ? "Log it" : "Add task", .main, off: f.title.trim.isEmpty, save) } } }
private struct Updates: View { let list: [Update], set: ([Update]) -> Void; @State private var q = ""
  private func add() { if !q.trim.isEmpty { set(list + [Update(id: uid(), at: ms(now()), text: q.trim)]); q = "" } }
  var body: some View { Field("What happened") { HStack(spacing: 6) { Inp($q, "Pushed the fix, waiting for QA", label: "Add an update", max: 1000, enter: add); Btn("Add", off: q.trim.isEmpty, add) }
      if !list.isEmpty { VStack(spacing: 0) { each(list.reversed()) { i, u in Hov { over in HStack(alignment: .top, spacing: 12) { Text(stampOf(u.at)).sm(tab: true).fg(T.ink2).padding(.top, 1).frame(width: 104, alignment: .leading); Text(u.text).t().wraps().textSelection(.enabled).grow(); IB("x", "Remove update: \(u.text.cut(40))", s: true) { set(list.filter { $0.id != u.id }) }.quiet(over) }.li(i, 7) } } }.padding(.top, 4) } } } }
struct TaskRow: View { let t: Todo; var star = false; let edit: () -> Void
  var body: some View { let day = ui.day, late = t.due != nil && !t.done && t.due! < day, project = S.projects.by(t.projectId), picked = t.focus == day, n = t.due.map { diffDays($0, day) } ?? 0
    Hov { over in HStack(spacing: 11) { Check(t.done, t.title, c: pri(t.priority).hue) { moving { update { $0.toggleTask(t.id, day) } } }
        Press(1, edit) { _ in VStack(alignment: .leading, spacing: 1) { Strike(t.title, t.done).t().wraps(); if t.due != nil || project != nil { HStack(spacing: 9) { if let d = t.due { Text(late ? "\(n) day\(n == 1 ? "" : "s") late" : relDay(d, day)).fg(late ? T.bad : T.ink3) }; if let project { HStack(spacing: 5) { Dot(project.hue); Text(project.name).one() } } }.sm().fg(T.ink3) } }.grow() }
        if S.page(task: t.id) != nil { IB("page", "Notes on \(t.title)", s: true) { openPage(task: t.id) } }
        if star { IB("star", picked ? "Take out of today" : "Do it today", s: true, fill: picked, c: picked ? T.dl(75) : nil) { if picked { update { $0.tasks.edit(t.id) { $0.focus = nil }; $0.plans[day]?.blocks.removeAll { $0.ref == t.id } } } else { pickFor(t.id, day) } }.opacity(picked || over ? 1 : 0) }
        Dots("More for \(t.title)", s: true, [MI("Edit", "edit", edit), MI("Open as a page", "page") { openPage(task: t.id) }, t.done ? nil : MI("Focus for 25 minutes", "play") { startTimer(.work, t.title, 25, t.id) }, MI("Delete", "trash", bad: true) { moving { undoable("Task deleted") { $0.drop(task: t.id) } } }]).quiet(over) } } } }
struct TasksCard: View { @State private var edit: Todo?; @State private var q = ""
  private func add() { let l = q.trim; if !l.isEmpty { moving { update { let id = $0.addWork(l) { $0.focus = ui.day }; _ = $0.fitIn(id, ui.day, ui.min) } }; q = "" } }
  var body: some View { let day = ui.day, off = isOff(S, day), gone = S.settings.today.contains("late") ? Set(lateTasks(S, day).map(\.id)) : [], every = forToday(S, day).filter { !gone.contains($0.id) }, list = off ? every.filter { $0.done || $0.focus == day && !isWork(S, $0) } : every, wait = every.count - list.count, rest = S.tasks.filter { !$0.done }.count - list.filter { !$0.done }.count
    Card("Today’s tasks", sub: off ? "Day off" : list.isEmpty ? nil : "\(list.filter(\.done).count) of \(list.count)") {
      Upto(236) { VStack(spacing: 0) { each(list) { i, t in TaskRow(t: t) { edit = t }.li(i, 7).transition(.opacity) } } }.padding(.top, -6).padding(.bottom, 4).animation(T.calm ? nil : .snap, value: list.map(\.id))
      if wait > 0 { Text("\(wait) task\(wait == 1 ? "" : "s") can wait until \(relLow(nextOn(S, day), day)).").t().fg(T.ink2).wraps().padding(.top, 4).padding(.bottom, 12) } else if list.isEmpty { Text(off ? "Nothing to do today. Enjoy it." : "Nothing for today yet. Three is plenty.").t().fg(T.ink2).wraps().padding(.top, 4).padding(.bottom, 12) }
      Spacer(minLength: 0); HStack(spacing: 6) { Inp($q, "Add a task for today", label: "Add a task for today", max: 200, soft: true, enter: add); IB("plus", "Add task", off: q.trim.isEmpty, act: add) }
    } right: { Btn(rest > 0 ? "\(rest) more in Work" : "Open Work", .ghost, small: true) { go("work") } }.sheet(for: $edit) { t, close in TaskSheet(t, close: close) } } }
struct Doing: View { @State private var edit: Todo?
  var body: some View { let place: (Todo) -> Int = { t in STATUS.firstIndex { $0.v == t.status } ?? -1 }, list = S.tasks.filter { !$0.done && $0.status != nil && isWork(S, $0) }.sorted { a, b in place(a) != place(b) ? place(a) < place(b) : a.priority != b.priority ? a.priority < b.priority : a.order < b.order }
    Card("In progress", sub: list.isEmpty ? nil : "\(list.count)") { if list.isEmpty { Empty("Nothing on the go", "What you move to Doing, In review or Stuck shows up here.", icon: "work") } else { Lines { each(list) { i, t in let st = STATUS.first { $0.v == statusOf(t) }!; HStack(spacing: 11) { Press(1) { edit = t } label: { _ in Text(t.title).t().one().grow() }; Chip(st.label, st.hue) }.li(i) } } } }
    right: { Btn("Open work", .ghost, small: true) { go("work") } }.sheet(for: $edit) { t, close in TaskSheet(t, close: close) } } }
struct Prs: View { @State private var open = false
  private struct P: Identifiable { let p: Pr, repo: String; var id: String { "\(repo)#\(p.n)" } }
  var body: some View { let day = ui.day, who = S.settings.links, list = desk.feed.flatMap { r in r.prs.filter { $0.state == .open || $0.state == .draft }.map { P(p: $0, repo: r.repo) } }.sorted { $0.p.at > $1.p.at }
    Card("Pull requests", sub: list.isEmpty ? nil : "\(list.count) open") {
      if who.work == nil && who.mine == nil { Empty("Your open pull requests", "Connect the account you use at work.", icon: "pr") { Btn("Connect GitHub") { open = true } } }
      else if list.isEmpty { Empty("None open", "Everything you’ve raised is merged or closed.", icon: "pr") }
      else { Lines { each(list) { i, x in let t = S.tasks.first { $0.code?.contains { $0.id == "pr:\(x.id)" } == true }; HStack(spacing: 11) { Icon("pr", 16).fg(T.ink3); Press(1) { openLink(x.p.url) } label: { _ in VStack(alignment: .leading, spacing: 1) { Text(x.p.title).t(14, 560).one(); Text(t.map { "For \($0.title)" } ?? "\(x.repo.parts("/").last ?? "") #\(x.p.n), \(relLow(x.p.at.cut(10), day))").sm().fg(T.ink2).one() }.grow() }.help("Open on GitHub"); if x.p.state == .draft { Chip("Draft", 260) } }.li(i) } } }
    } right: { Btn("Open code", .ghost, small: true) { go("work"); ui.work = WorkAt(tab: "code") } }.sheet($open) { GithubSheet(slot: .work, close: $0) } } }
