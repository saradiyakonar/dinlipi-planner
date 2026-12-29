import SwiftUI
@testable import Core
/// Type everything that's on your mind, or ask something. It comes back sorted, and goes in when you say so.
struct TellSheet: View { let close: () -> Void; @State private var q: String; @State private var a: Answered?; @State private var on = Set<String>(); @State private var asked = ""
  init(_ q: String = "", close: @escaping () -> Void) { _q = State(initialValue: q); self.close = close }
  private func ask() { let t = q.trim; if t.isEmpty || think.busy.contains("tell") { return }; later { let r = await tell(t); moving { asked = t; a = r; on = Set(r.items.map(\.id)); if r.items.isEmpty && !r.answer.isEmpty { q = "" } } } }
  private func save() { guard let a else { return }; let l = a.items.filter { on.contains($0.id) }; if l.isEmpty { return }; let day = ui.day, now = ui.min; close(); moving { undoable("\(plural(l.count, "thing")) put away", sub: said(l), icon: "sparkle") { $0.take(l, day, now: now) } } }
  private func said(_ l: [Told]) -> String { let names: [(ToldKind, String)] = [(.task, "task"), (.event, "event"), (.buy, "to buy"), (.home, "in the kitchen"), (.meal, "meal"), (.chore, "chore"), (.plant, "plant"), (.goal, "goal"), (.note, "note"), (.spend, "payment")]; return names.compactMap { k, n in let c = l.filter { $0.kind == k }.count; return c == 0 ? nil : k == .buy || k == .home ? "\(c) \(n)" : plural(c, n) }.joined(separator: ", ").cap }
  private let TRY = ["What’s left this week?", "When did I last clean the fridge?", "Which evening is free?", "What should I cook tonight?"]
  var body: some View { let busy = think.busy.contains("tell"), items = a?.items ?? []
    Sheet("Tell Dinlipi", w: 640, close: close, submit: items.isEmpty ? ask : save) { FormBox {
        if items.isEmpty { Area_($q, "Dentist Thursday 5pm, buy eggs and curd, finish the deck before Friday, I want to learn to swim, water the monstera every 4 days…", label: "What’s on your mind?", least: 120, max: 6000, focus: true, size: 15, most: 260) }
        if let a { if !a.answer.isEmpty { VStack(alignment: .leading, spacing: 6) { if items.isEmpty { Text(asked.cut(140)).sm().fg(T.ink2).wraps() }; Text(a.answer).t(15, 480, lh: 1.55).wraps().textSelection(.enabled) }.padding(16).grow().background(RoundedRectangle(cornerRadius: 18).fill(T.tl(T.a))) }; if let n = a.note { Text(n).t().fg(T.ink2).wraps() }; if !items.isEmpty { ToldList(l: items, on: $on) } }
        else { Wrap(6) { ForEach(TRY, id: \.self) { t in Chip(t) { q = t; ask() } } } }
        if items.isEmpty { Text(claudeOn ? "What you write here goes to Claude, with your tasks, plans and lists so it can answer. Payments are read on your Mac and stay here." : sayClaude(S.settings.helper?.off == true ? "off" : "noclaude") + " It still gets sorted, by simpler rules.").sm().fg(T.ink2).wraps() } } }
    foot: { if !items.isEmpty { Btn("Change what I wrote", .ghost) { moving { a = nil } }; Spacer() }; Btn("Close", .ghost, close); if items.isEmpty { Btn(busy ? "Reading it" : "Sort it out", .main, icon: "sparkle", off: busy || q.trim.isEmpty, ask) } else { Btn("Put in \(on.count)", .main, off: on.isEmpty, save) } } } }
