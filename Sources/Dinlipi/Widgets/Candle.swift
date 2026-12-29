import SwiftUI
@testable import Core
@testable import Pictures
/// The focus timer: a scented candle that burns down as you work. Pause it and the flame goes out.
struct Candle: View { struct Choice: Identifiable, Hashable { let id: String?, label: String; var key: String { id ?? label } }
  let kind: SessionKind, options: [Choice]; var height = 262.0; @State private var min = 25; @State private var pick = ""; @State private var fire = Flame()
  var body: some View { let opt = options.first { $0.key == pick } ?? options.first, kind = kind, fire = fire
    WithTimer { t, now, on in let mine = t?.kind == kind; VStack(alignment: .leading, spacing: 0) {
      Draw(lively: mine && on) { f in let tm = ui.timer, live = tm?.kind == kind, left = live ? Swift.min(1, max(0, leftNow(tm!) / tm!.total)) : 1; paintCandle(f.c, f.w, f.h, f.t, f.dt, f.calm, f.dark, fire, live, left, live && tm!.startedAt != nil) }.frame(minHeight: height, maxHeight: .infinity).round(18).overlay(alignment: .topLeading) { VStack(alignment: .leading, spacing: 0) { Text(clock(mine ? now : Double(min * 60))).s(52, lh: 1).monospacedDigit(); Text(mine ? t!.label : "Light it and start").sm(560).one().frame(maxWidth: 240, alignment: .leading) }.padding(.leading, 22).padding(.top, 16).accessibilityElement(children: .combine) }
      if mine { HStack(spacing: 10) { Btn(on ? "Pause" : "Carry on", .main, icon: on ? "pause" : "play", pauseTimer); Btn("Finish early") { finishTimer(false) }; Spacer(); IB("trash", "Discard this session") { setTimer(nil) } }.padding(.top, 14) }
      else { HStack(spacing: 10) { Select("What are you working on?", opt?.key ?? "", options.map { Opt($0.key, $0.label) }, soft: true) { pick = $0 }; Select("Minutes", min, [10, 15, 25, 45, 60, 90].map { Opt($0, "\($0) min") }, soft: true) { min = $0 }.frame(width: 98); Btn("Begin", .main, icon: "play", h: 40) { startTimer(kind, opt?.label ?? "Focus", Double(min), opt?.id) } }.padding(.top, 14) } } } } }
