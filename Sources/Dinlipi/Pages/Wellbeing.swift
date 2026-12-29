import SwiftUI
@testable import Core
private func tenth(_ x: Double) -> String { String(format: "%.1f", x) }
struct WellbeingPage: View {
  private func avg(_ a: [Double?]) -> Double { let x = a.compactMap { $0 }.filter { $0 > 0 }; return x.isEmpty ? 0 : x.reduce(0, +) / Double(x.count) }
  /// How much better the days after a full night feel, once there are enough of both to say.
  private func link(_ s: Planner, _ day: ISO) -> Double? { var g: [Double] = [], b: [Double] = []; for i in 0..<90 { let d = addDays(day, -i); if let h = s.sleep[d]?.hours, let m = s.journal[d]?.mood, m > 0 { if h >= s.profile.sleepGoal { g.append(Double(m)) } else { b.append(Double(m)) } } }; return g.count >= 5 && b.count >= 5 ? avg(g) - avg(b) : nil }
  private func bars(_ days: [ISO], _ v: [Double?], _ day: ISO, _ say: (Double) -> String) -> [Datum] { days.enumerated().map { i, d in Datum(key: d, label: (29 - i) % 7 == 0 ? fmtShort(d) : "", v: v[i] ?? 0, tip: "\(DAYS[dow(d)]) \(fmtShort(d)): \((v[i] ?? 0) > 0 ? say(v[i]!) : "not logged")", now: d == day) } }
  var body: some View { let day = ui.day, s = S, days = (0..<30).map { addDays(day, $0 - 29) }, w = days.map { s.water[$0] }, sl = days.map { s.sleep[$0]?.hours }, aw = avg(w), a = avg(sl), k = link(s, day), near = hrs(Double(jsRound(a * 4)) / 4)
    VStack(spacing: 16) { PageHero("How you’re doing", a > 0 ? "About \(near) of sleep and \(aw > 0 ? tenth(aw) : "no") glasses of water a day this month." : "Log a little each day, and the pattern shows itself.")
      Rows(12) { Water().span(4); SleepCard().span(4); Breathe().span(4)
        Card("Sleep, last 30 nights", sub: a > 0 ? "\(near) on average" : nil) { VStack(alignment: .leading, spacing: 12) { Bars(data: bars(days, sl, day, hrs), hue: 285, h: 180, goal: s.profile.sleepGoal, goalLabel: "Goal \(hrs(s.profile.sleepGoal))", summary: "Average sleep \(hrs(a)) over 30 nights"); if let k, Swift.abs(k) >= 0.2 { Text(k > 0 ? "On nights you reach your goal, you tend to feel better the next day." : "Lately, longer nights haven’t meant better days.").sm().fg(T.ink2).wraps() } } }.span(6)
        Card("Water, last 30 days", sub: aw > 0 ? "\(tenth(aw)) glasses on average" : nil) { Bars(data: bars(days, w, day) { "\(Core.num($0)) glasses" }, hue: 235, h: 180, goal: s.profile.waterGoal, goalLabel: "Goal \(Core.num(s.profile.waterGoal))", summary: "Average \(tenth(aw)) glasses over 30 days") }.span(6)
        Mood().span(4); Tree().span(4); BalanceCard().span(4); Consistency().span(12) } } } }
