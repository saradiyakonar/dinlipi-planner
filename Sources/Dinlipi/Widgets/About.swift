import SwiftUI
@testable import Core
// ── About you ──
/// What came out of what they said: things to start with, waiting for a yes, and whether they'd rather not be asked.
@Observable final class Knowing { var start: [Told] = []; var fresh = false; private var kept: Bool?; var shut: Bool { get { kept ?? Saver.kept("aboutShut") ?? false } set { kept = newValue; Saver.keep("aboutShut", newValue) } } }
let knowing = Knowing()
/// Keeps what they wrote, and reads their usual times out of it. Times they've set by hand stay unless the words say otherwise.
@MainActor @discardableResult func learnMe(_ said: String) async -> MeRead? { let text = said.trim, day = ui.day; if think.busy.contains("me") { return nil }
  if text.isEmpty { update { p in p.profile.me?.text = ""; p.profile.me?.say = nil; if p.profile.me?.ways == nil { p.profile.me = nil } }; return nil }
  update { p in p.profile.me = Me(text: text, ways: p.profile.me?.ways, say: nil) }; let got = await askClaude("me", ME_ROLE, meAsk(S, text, day), ME_SHAPE) { readMe($0, S, day) }, r = got ?? mePlain(text)
  guard S.profile.me?.text == text else { return nil }
  func put(_ p: inout Planner) { var w = p.profile.me?.ways ?? Ways(); let n = r.ways; w.wake = n.wake ?? w.wake; w.bed = n.bed ?? w.bed; w.from = n.from ?? w.from; w.to = n.to ?? w.to; w.best = n.best ?? w.best; w.stretch = n.stretch ?? w.stretch; w.skip = n.skip ?? w.skip; if let m = n.meals { w.meals = (w.meals ?? [:]).merging(m) { $1 }; w.skip = w.skip?.filter { m[$0] == nil } }; p.profile.me?.ways = w.empty ? nil : w; p.profile.me?.say = r.say.orNil }
  moving { if S.profile.onboarded { undoable("Your days get planned around that now", sub: r.say.orNil ?? (got == nil ? sayClaude(think.why["me"] ?? "") + " Only the times you wrote were read." : nil), icon: "sparkle") { put(&$0) } } else { update { put(&$0) } }; knowing.start = r.items; knowing.fresh = true }; return r }

/// The box to write in, with lines to start from.
struct MeBox: View { @Binding var text: String; var least = 130.0, most: Double = 260
  private func add(_ s: String) { let t = text.trim; text = t.isEmpty ? s : t + "\n" + s }
  var body: some View { VStack(alignment: .leading, spacing: 10) {
      Area_($text, "I’m a designer and work from home, mostly 11 to 7. I live with a flatmate, we take turns cooking. I think best late in the evening, go to the gym three days a week, and get migraines if I skip lunch…", label: "About you", least: least, max: 3000, most: most)
      Wrap(6) { ForEach(ME_STARTS.filter { !text.contains($0.1.trim) }, id: \.0) { s in Chip(s.0, icon: "plus") { add(s.1) } } }
      Text(claudeOn ? "Claude reads this when it helps you plan, cook or look after the house. Leave out anything you’d rather keep to yourself." : "This stays on your Mac. Without Claude, only plainly written times are used, like “I wake up at 8”.").sm().fg(T.ink2).wraps() } } }

/// The times days are planned by. Read from what they wrote, and theirs to change.
struct WaysBox: View {
  private var w: Ways { S.profile.me?.ways ?? Ways() }
  private func set(_ f: (inout Ways) -> Void) { var n = w; f(&n); if n == w { return }; update { p in var m = p.profile.me ?? Me(); m.ways = n.empty ? nil : n; p.profile.me = m == Me() ? nil : m } }
  private func time(_ label: String, _ v: Int?, _ f: @escaping (inout Ways, Int?) -> Void) -> some View { HStack(spacing: 10) { Text(label).t(13.5, 540).one().grow().accessibilityHidden(true); TimeIn(label, v.map { $0 % 1440 }, clear: true, h: 34, wait: true, ph: "Not set") { v in set { f(&$0, v) } }.frame(width: 104) } }
  private func meal(_ k: Slot) -> some View { let off = w.skips.contains(k), n = slotName(k); return HStack(spacing: 8) { Text(n).t(13.5, 540).one().grow().accessibilityHidden(true); if off { Text("Skipped").sm().fg(T.ink2).frame(height: 34) } else { TimeIn(n, w.meal(k), clear: true, h: 34, wait: true, ph: "Not set") { v in set { var m = $0.meals ?? [:]; m[k] = v; $0.meals = m.isEmpty ? nil : m } }.frame(width: 104) }
      Switch(!off, "I have \(n.low)") { v in set { var l = $0.skips.filter { $0 != k }; if !v { l.append(k); $0.meals?[k] = nil; if $0.meals?.isEmpty == true { $0.meals = nil } }; $0.skip = l.isEmpty ? nil : l } } } }
  var body: some View { VStack(alignment: .leading, spacing: 12) { Text("What your days are planned by").t(14, 600).accessibilityAddTraits(.isHeader)
      Rows(2, 26, 9) { time("Up at", w.wake) { $0.wake = $1 }; time("Asleep by", w.bed) { $0.bed = $1.map(bedAt) }; time("Work from", w.from) { $0.from = $1 }; time("Work until", w.to) { $0.to = $1 }; ForEach(SLOTS, id: \.id) { meal($0.id) } }
      VStack(alignment: .leading, spacing: 6) { Text("Hard work goes best in the").t(13.5, 540); Seg("Hard work goes best in the", w.best ?? "", [Opt("", "Not sure")] + BEST.map { Opt($0, $0.cap) }) { v in set { $0.best = v.orNil } } }
      Text("Leave a time empty and Dinlipi works it out from your days.").sm().fg(T.ink2).wraps() } } }

/// In Settings: what they wrote, and what it means for their days.
struct AboutCard: View { @State private var text = S.profile.me?.text ?? ""
  private var changed: Bool { text.trim != (S.profile.me?.text ?? "") }
  private func save() { let t = text; later { await learnMe(t) } }
  var body: some View { let busy = think.busy.contains("me")
    Card("About you", sub: "Your work, home, habits and what a day is like, so your plans fit your life") { Rows(T.w < 1180 ? [.fr(1)] : [.fr(1.15), .fr(1)], 34, 24) {
        VStack(alignment: .leading, spacing: 12) { MeBox(text: $text)
          HStack(spacing: 8) { Btn(busy ? "Reading it" : "Save", .main, icon: "sparkle", off: busy || !changed, save); if knowing.fresh && !busy && !changed && S.plans[ui.day] != nil { Btn("Plan today again", icon: "calendar", off: think.busy.contains("plan:" + ui.day)) { knowing.fresh = false; let d = ui.day; later { await planDay(d, change: "Fit the rest of the day to what about_them says") } } } }
          if let s = S.profile.me?.say, !changed { Text(s).t(14, 480, lh: 1.5).wraps().padding(14).grow().background(RoundedRectangle(cornerRadius: 16).fill(T.tl(T.a))) } }
        WaysBox() } }
      .onChange(of: S.profile.me?.text) { if let t = S.profile.me?.text, !busy, t != text.trim { text = t } }
      // Left without saving, it's still kept.
      .onDisappear { if changed { save() } } } }
struct MeSheet: View { let close: () -> Void; @State private var text = S.profile.me?.text ?? ""
  private func save() { let t = text; if t.trim.isEmpty { return }; close(); later { await learnMe(t) } }
  var body: some View { Sheet("About you", w: 600, close: close) { FormBox { Text("The more it knows, the better your days fit. Write it however you like.").t().fg(T.ink2).wraps(); MeBox(text: $text, least: 170) } } foot: { Spacer(); Btn("Cancel", .ghost, close); Btn("Save", .main, icon: "sparkle", off: text.trim.isEmpty, save) } } }

/// On Today: asks once about them, then offers a few things to start with.
struct MeCard: View { @State private var open = false; @State private var on = Set<String>()
  private func add(_ l: [Told]) { let day = ui.day, now = ui.min; moving { undoable("\(plural(l.count, "thing")) added", icon: "sparkle") { $0.take(l, day, now: now) }; knowing.start = [] } }
  var body: some View { let l = knowing.start, p = S.profile
    if !l.isEmpty && p.onboarded { Card("To start you off", sub: "From what you wrote") { VStack(alignment: .leading, spacing: 12) { ToldList(l: l, on: $on); HStack { Spacer(); Btn("Not now", .ghost) { moving { knowing.start = [] } }; Btn("Add \(on.count)", .main, off: on.isEmpty) { add(l.filter { on.contains($0.id) }) } } } }.onAppear { on = Set(l.map(\.id)) }.onChange(of: l) { on = Set(knowing.start.map(\.id)) } }
    else if think.busy.contains("me") { Card { HStack(spacing: 12) { Icon("sparkle", 18).fg(T.accText); Text("Reading what you wrote…").t().fg(T.ink2).grow() } } }
    else if p.onboarded && !p.sample && (p.me?.text ?? "").isEmpty && !knowing.shut { Card { HStack(spacing: 14) { Disc("smile", T.a, 40, icon: 19); VStack(alignment: .leading, spacing: 1) { Text("Tell Dinlipi about yourself").t(15, 600); Text("Your work, home and habits, so your days are planned around your life.").sm().fg(T.ink2).wraps() }.grow(); Btn("Tell it", .main) { open = true }; IB("x", "Don’t ask again") { moving { knowing.shut = true } } } }.sheet($open) { c in MeSheet(close: c) } } } }
