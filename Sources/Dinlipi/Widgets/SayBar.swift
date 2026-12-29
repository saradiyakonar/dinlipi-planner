import SwiftUI
@testable import Core
/// The bar at the top of Today. Whatever's said in it goes where it belongs.
struct SayBar: View { @Bindable private var it = saying
  private func go() { later { await sayIt(it.text) } }
  private var shown: Bool { !it.did.isEmpty || !it.answer.isEmpty || !it.note.isEmpty }
  var body: some View { let day = ui.day
    VStack(alignment: .leading, spacing: 0) {
      HStack(spacing: 10) { Icon("sparkle", 19).fg(T.accText).padding(.leading, 8)
        Inp($it.text, "Say anything: cooking khichuri for lunch, call with Ravi at 4, study statistics 6 to 8, move the deck to Friday", label: "Tell your planner anything", max: 2000, bare: true, size: 15, h: 40, enter: go)
        Btn(it.busy ? "Sorting it" : "Add", .main, off: it.busy || it.text.trim.isEmpty, go) }
      if shown { VStack(alignment: .leading, spacing: 8) {
          HStack(alignment: .top, spacing: 10) { Text("“\(it.said.cut(140))”").sm().fg(T.ink2).wraps().grow(); IB("x", "Clear what was said") { moving { it.did = []; it.answer = ""; it.note = "" } } }
          if !it.answer.isEmpty { Text(it.answer).t(15, 480, lh: 1.5).wraps().textSelection(.enabled) }; if !it.note.isEmpty { Text(it.note).sm().fg(T.ink2).wraps() }
          if !it.did.isEmpty { Upto(230) { VStack(spacing: 0) { each(it.did) { i, x in let f = ToldList.face(x.kind); HStack(spacing: 12) { Disc(f.0, f.1, 30, icon: 14); VStack(alignment: .leading, spacing: 0) { Text(x.title.cap).t(14, 540).lineLimit(2).wraps(); Text(it.went[x.id] ?? toldSaid(S, x, day)).sm().fg(T.ink2) }.grow() }.li(i, 7) } } } } }
        .padding(EdgeInsets(top: 10, leading: 10, bottom: 4, trailing: 6)) } }
      .padding(10).grow().background(RoundedRectangle(cornerRadius: 24).fill(T.card)).overlay { RoundedRectangle(cornerRadius: 24).strokeBorder(T.line, lineWidth: 1) }.accessibilityElement(children: .contain).accessibilityLabel("Tell your planner") } }
