import SwiftUI
@testable import Core
@testable import Pictures
// ── Water, mood, sleep and breathing ──
struct Water: View { @State private var g = Glassful(); @State private var held = false; @State private var first = true
  private func set(_ n: Double) { update { $0.setWater(ui.day, n) } }
  private func add() { set((S.water[ui.day] ?? 0) + 1) }
  private func pour() { if T.calm { g.add = false; g.pour = 0; add(); return }; if g.pour > 0 && g.add { add() }; g.pour = 1; g.add = true; let q = g; DispatchQueue.main.asyncAfter(deadline: .now() + 0.33) { if q.add { q.add = false; add() } } }
  var body: some View { let day = ui.day, n = S.water[day] ?? 0, goal = S.profile.waterGoal, q = g
    let _ = { if first { q.k = n / goal; q.done = n >= goal ? 1 : 0; DispatchQueue.main.async { first = false } } }()
    Card("Water", sub: "\(Core.num(n)) of \(Core.num(goal)) glasses") {
      Draw { f in paintWater(f.c, f.w, f.h, f.t, f.dt, f.calm, f.dark, q, n, goal) }.frame(minHeight: 200 + TOP, idealHeight: 214 + TOP, maxHeight: .infinity)
        .contentShape(Rectangle().offset(y: TOP * 0.8)).gesture(DragGesture(minimumDistance: 0).onChanged { e in if !held && e.startLocation.y < TOP * 0.8 { return }; held = true; let v = min(1, max(0, (g.y1 - (e.location.y - TOP)) / (g.y1 - g.y0))), x = (v * goal).rounded(); if x != S.water[day] ?? 0 { set(x) } }.onEnded { _ in held = false })
        .pointerStyle(.rowResize).focusable().focusEffectDisabled().onKeyPress(keys: [.upArrow, .rightArrow, .downArrow, .leftArrow]) { k in set(max(0, n + (k.key == .upArrow || k.key == .rightArrow ? 1 : -1))); return .handled }
        .accessibilityElement().accessibilityLabel("Glasses of water").accessibilityValue("\(Core.num(n)) of \(Core.num(goal))").accessibilityAdjustableAction { set(max(0, n + ($0 == .increment ? 1 : -1))) }.padding(.top, -TOP)
      HStack(spacing: 10) { Btn("Pour a glass", .main, pour); IB("minus", "Take back a glass", off: n <= 0) { set(n - 1) } }.padding(.top, 14) } } }

struct MoodKind { let v: Int, name: String, hue: Double }
let MOODS = [MoodKind(v: 1, name: "Heavy", hue: 265), MoodKind(v: 2, name: "Low", hue: 225), MoodKind(v: 3, name: "Okay", hue: 95), MoodKind(v: 4, name: "Good", hue: 62), MoodKind(v: 5, name: "Lovely", hue: 12)]
private let MOUTH = ["M14 31 Q20 24.5 26 31", "M14.5 29.5 Q20 26.5 25.5 29.5", "M15 28.2 H25", "M14 26.5 Q20 32 26 26.5", "M12.5 25 Q20 36.5 27.5 25 Q20 27.4 12.5 25Z"]
/// A small face, which blinks now and then.
struct Face: View { let v: Int; var size = 40.0; init(_ v: Int, _ size: Double = 40) { self.v = v; self.size = size }; @State private var shut = false
  var body: some View { let m = MOODS[v - 1], eye = ok(0.3, 0.06, 290), cheek = ok(0.7, 0.15, m.hue > 200 ? 300 : 20, v > 3 ? 0.6 : 0.22), k = shut ? 0.1 : 1
    Vec(40, 40) { g in g.circ(20, 20, 19, ok(0.83, 0.115, m.hue)); g.oval(20, 9, 11, 4.6, .white.opacity(0.28)); g.circ(9.6, 23.5, 3.1, cheek); g.circ(30.4, 23.5, 3.1, cheek)
      var e = g; e.translateBy(x: 0, y: 17 * (1 - k)); e.scaleBy(x: 1, y: k); if v == 5 { e.pen("M11 17.5 Q13.7 13.6 16.4 17.5 M23.6 17.5 Q26.3 13.6 29 17.5", eye, 2.1) } else { let r = v == 1 ? 1.5 : 2.4; e.oval(13.8, 17, 2, r); e.oval(26.2, 17, 2, r) }
      if v == 1 { g.pen("M10.4 12.6 L15.6 10.8 M29.6 12.6 L24.4 10.8", eye, 1.7) }; if v == 5 { g.shape(MOUTH[4], ok(0.4, 0.1, 15)) } else { g.pen(MOUTH[v - 1], eye, 2.2) } }
      .frame(width: size, height: size).task { while size >= 40 && !Task.isCancelled { try? await Task.sleep(for: .seconds(5.05)); if T.calm || pace.level != .full { continue }; shut = true; try? await Task.sleep(for: .seconds(0.13)); shut = false } } } }
private extension GraphicsContext { func oval(_ x: Double, _ y: Double, _ rx: Double, _ ry: Double) { oval(x, y, rx, ry, ok(0.3, 0.06, 290)) } }
func setMood(_ day: ISO, _ mood: Int) { let first = S.journal[day]?.mood == nil; update { $0.journal[day, default: Journal()].mood = mood }; if first { toast("+20 XP for checking in", sub: "Thanks for checking in with yourself.", icon: "heart") } }
struct Faces: View { let day: ISO; var size = 44.0; @State private var over = 0
  var body: some View { let mood = S.journal[day]?.mood; HStack(spacing: 0) { ForEach(MOODS, id: \.v) { m in let on = mood == m.v, o = over == m.v
        if m.v > 1 { Spacer(minLength: 0) }
        Button { setMood(day, m.v) } label: { Face(m.v, size) }.buttonStyle(Squash(k: 0.9)).scaleEffect(on ? (o ? 1.2 : 1.16) : o ? 1.1 : 1).opacity(mood != nil && !on && !o ? 0.5 : 1).offset(y: on ? -3 : 0).animation(T.calm ? nil : .interpolatingSpring(stiffness: 480, damping: 15), value: on).animation(T.calm ? nil : .interpolatingSpring(stiffness: 480, damping: 15), value: o).hovers { over = $0 ? m.v : over == m.v ? 0 : over }.accessibilityLabel(m.name).accessibilityAddTraits(on ? .isSelected : []) } }.accessibilityElement(children: .contain).accessibilityLabel("How do you feel?") } }
struct Energy: View { let day: ISO; @State private var v: Double?; @State private var job: DispatchWorkItem?
  private func put(_ x: Double) { v = x; job?.cancel(); let j = DispatchWorkItem { update { $0.journal[day, default: Journal()].energy = x }; v = nil }; job = j; DispatchQueue.main.asyncAfter(deadline: .now() + 0.25, execute: j) }
  var body: some View { let e = S.journal[day]?.energy, x = v ?? e ?? 50, none = e == nil && v == nil
    HStack(spacing: 12) { Text("Energy").sm(560).fg(T.ink2); Range("Energy", x, 0, 100, c: 85, put).compositingGroup().opacity(none ? 0.6 : 1); Text(none ? "Not set" : x < 34 ? "Low" : x < 67 ? "Steady" : "High").sm(tab: true).fg(T.ink2).one().frame(width: 54, alignment: .trailing) } } }
struct Mood: View {
  var body: some View { let day = ui.day, all = S.journal, j = all[day], m = j?.mood.map { MOODS[$0 - 1] }
    Card("How do you feel?", sub: m?.name) { VStack(alignment: .leading, spacing: 18) { ViewThatFits(in: .horizontal) { Faces(day: day, size: 52); Faces(day: day, size: 40) }; Energy(day: day)
        VStack(alignment: .leading, spacing: 8) { Text("This past week").sm().fg(T.ink2); HStack(spacing: 0) { ForEach(0..<7, id: \.self) { i in let d = addDays(day, i - 7), v = all[d]?.mood; if i > 0 { Spacer(minLength: 0) }; VStack(spacing: 4) { if let v { Face(v, 27) } else { Circle().strokeBorder(T.line2, style: StrokeStyle(lineWidth: 1.5, dash: [3, 3])).frame(width: 27, height: 27) }; Text(DAYS[dow(d)].cut(1)).sm().fg(T.ink3) }.help(v.map { MOODS[$0 - 1].name } ?? "Not logged").accessibilityElement().accessibilityLabel("\(DAYS[dow(d)]): \(v.map { MOODS[$0 - 1].name } ?? "not logged")") } } } }.frame(maxHeight: .infinity)
      Btn(j?.text.trim.isEmpty == false ? "Read today’s entry" : "Write a few lines", icon: "pen") { go("journal") }.padding(.top, 16) } } }

func hrs(_ h: Double) -> String { let m = Int(((h - floor(h)) * 60).rounded()); return "\(Int(floor(h)))h\(m > 0 ? " \(m)m" : "")" }
/// Drag the moon along its arc to say how long you slept.
struct SleepCard: View { @State private var live: Double?
  static let LO = 2.0, HI = 12.0, stars: [[Double]] = { let r = rng(12); return (0..<34).map { _ in let a = r(), b = r(), c = r(); return [a, b, c] } }()
  private static func ang(_ x: Double) -> Double { .pi * (1 - (max(LO, min(HI, x)) - LO) / (HI - LO)) }
  private static func X(_ x: Double) -> Double { 160 + cos(ang(x)) * 118 }
  private static func Y(_ x: Double) -> Double { 142 - sin(ang(x)) * 110 }
  private static func arc(_ a: Double, _ b: Double) -> Path { Path { p in for i in 0...40 { let x = a + (b - a) * Double(i) / 40, q = CGPoint(x: X(x), y: Y(x)); if i == 0 { p.move(to: q) } else { p.addLine(to: q) } } } }
  private func at(_ e: CGPoint, _ w: Double) -> Double { let k = 320 / w, x = e.x * k - 160, y = 142 - e.y * k, a = y < 0 ? (x < 0 ? .pi : 0) : atan2(y, x); return ((Self.LO + (1 - a / .pi) * (Self.HI - Self.LO)) * 4).rounded() / 4 }
  private func save(_ x: Double) { update { $0.setSleep(ui.day, hours: max(Self.LO, min(Self.HI, x))) } }
  var body: some View { let day = ui.day, log = S.sleep, goal = S.profile.sleepGoal, v = log[day]?.hours, h = live ?? v ?? goal, set = live != nil || v != nil, week = (0..<7).map { addDays(day, $0 - 6) }, known = week.compactMap { log[$0]?.hours }, avg = known.isEmpty ? 0 : known.reduce(0, +) / Double(known.count)
    Card("Sleep", sub: known.count > 1 ? "\(hrs((avg * 4).rounded() / 4)) a night this week" : nil) {
      GeometryReader { z in Vec(320, 178) { g in let sky = Path(roundedRect: CGRect(x: 0, y: 0, width: 320, height: 178), cornerRadius: 18); g.fill(sky, with: .linearGradient(Gradient(stops: [.init(color: hx("#1a2152"), location: 0), .init(color: hx("#47438a"), location: 0.7), .init(color: hx("#8a639e"), location: 1)]), startPoint: .zero, endPoint: CGPoint(x: 0, y: 178)))
          for (i, s) in Self.stars.enumerated() { let on = Double(i) / 34 < (h - Self.LO) / (Self.HI - Self.LO); g.circ(12 + s[0] * 296, 10 + s[1] * 118, 0.8 + s[2], .white.opacity(set && on ? 0.95 : 0.22)) }
          g.stroke(Self.arc(Self.LO, Self.HI), with: .color(.white.opacity(0.28)), style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [1, 8])); g.stroke(Self.arc(Self.LO, h), with: .color(hx("#ffe5a3", set ? 1 : 0.4)), style: StrokeStyle(lineWidth: 3.5, lineCap: .round)); g.circ(Self.X(goal), Self.Y(goal), 4.5, hx("#1f2558")); g.hoop(Self.X(goal), Self.Y(goal), 4.5, hx("#ffe5a3"), 2)
          var hill = g; hill.clip(to: sky); hill.shape("M0 150 Q 60 132 120 148 T 240 146 T 320 142 V178 H0Z", hx("#1c1f4c"))
          let mx = Self.X(h), my = Self.Y(h); g.fill(Path(ellipseIn: CGRect(x: mx - 34, y: my - 34, width: 68, height: 68)), with: .radialGradient(Gradient(colors: [hx("#fff2c8", 0.75), hx("#fff2c8", 0)]), center: CGPoint(x: mx, y: my), startRadius: 0, endRadius: 34)); g.circ(mx, my, 14, hx("#fff3cf")); g.circ(mx - 4, my - 3, 3, hx("#ecd9a4")); g.circ(mx + 5, my + 4, 2.2, hx("#ecd9a4")); g.circ(mx + 3, my - 6, 1.5, hx("#ecd9a4"))
          g.words(hrs(h), Letters.serif(40), .white, 160, 104, end: 0.5, base: true); g.words(set ? (h >= goal ? "Well rested" : "\(hrs(goal - h)) short of your goal") : "Drag the moon to last night", Letters.sans(12.5, 500), .white.opacity(0.85), 160, 125, end: 0.5, base: true) }
        .contentShape(Rectangle()).gesture(DragGesture(minimumDistance: 0).onChanged { live = at($0.location, z.size.width) }.onEnded { save(at($0.location, z.size.width)); live = nil }) }.aspectRatio(320 / 178, contentMode: .fit).fixedSize(horizontal: false, vertical: true)
        .focusable().focusEffectDisabled().onKeyPress(keys: [.upArrow, .rightArrow, .downArrow, .leftArrow]) { k in save(h + (set ? (k.key == .upArrow || k.key == .rightArrow ? 0.25 : -0.25) : 0)); return .handled }
        .accessibilityElement().accessibilityLabel("Hours slept last night").accessibilityValue(set ? hrs(h) : "Not set").accessibilityAdjustableAction { save(h + (set ? ($0 == .increment ? 0.25 : -0.25) : 0)) }
      HStack(spacing: 8) { ForEach(week, id: \.self) { d in let x = log[d]?.hours, q = x ?? 0; VStack(spacing: 4) { GeometryReader { g in VStack(spacing: 0) { Spacer(minLength: 0); RoundedRectangle(cornerRadius: 6).fill(x != nil && q >= goal ? T.dl(285) : T.fl(285)).frame(height: x == nil ? 3 : g.size.height * min(1, q / max(10, goal + 1))).opacity(x == nil ? 0.4 : 1) } }.frame(maxWidth: 26).frame(minHeight: 40, maxHeight: .infinity); Text(DAYS[dow(d)].cut(1)).sm(d == day ? 560 : 450).fg(d == day ? T.ink : T.ink3) }.frame(maxWidth: .infinity).help(x.map { "\(DAYS[dow(d)]): \(hrs($0))" } ?? "\(DAYS[dow(d)]): not logged").accessibilityElement().accessibilityLabel(x.map { "\(DAYS[dow(d)]): \(hrs($0))" } ?? "\(DAYS[dow(d)]): not logged") } }.padding(.top, 14)
    } right: { if v != nil { IB("undo", "Clear last night") { update { $0.sleep[day] = nil } } } } } }

/// Four seconds in, hold for four, six out.
struct Breathe: View { @State private var min_ = 3; @State private var on: Date?
  private func finish() { on = nil; let day = ui.day, h = S.habits.first { $0.archived != true && $0.link == nil && $0.icon == "wind" }; update { p in if let h, h.kind != .check { p.setHabit(h, day, habitValue(p, h, day) + Double(min_)) } else { if let h { p.setHabit(h, day, 1) }; p.logSession(.habit, "Breathing", Double(min_)) } }; toast("\(min_) minute\(min_ == 1 ? "" : "s") of breathing", sub: "Notice how you feel now.", icon: "wind") }
  var body: some View { TimelineView(.animation(minimumInterval: 1.0 / 30, paused: on == nil)) { tl in
      let e = on.map { tl.date.timeIntervalSince($0) } ?? 0, total = Double(min_ * 60), p = e.truncatingRemainder(dividingBy: 14), k = p < 4 ? p / 4 : p < 8 ? 1 : 1 - (p - 8) / 6, s = on == nil || T.calm ? 0.55 : k * k * (3 - 2 * k), idle = on == nil ? 0.5 : 0
      Card("Breathe", sub: on == nil ? nil : clock(max(0, total - e))) {
        ZStack { Canvas { g, z in g.translateBy(x: z.width / 2, y: z.height / 2); let f = min(z.width, z.height) / 220; g.scaleBy(x: f, y: f); g.rotate(by: .degrees(on == nil ? 34 * idle : s * 40)); g.scaleBy(x: 1 + 0.1 * idle, y: 1 + 0.1 * idle); for i in 0..<8 { var q = g; q.rotate(by: .degrees(Double(i) * 45)); q.circ(0, -44 * s, 40 * (0.5 + s * 0.62), ok(0.76, 0.12, 190 + Double(i) * 14, 0.34)) } }.frame(maxWidth: 230).frame(height: 214)
          if on != nil { Text(p < 4 ? "Breathe in" : p < 8 ? "Hold" : "Breathe out").s(23) } }.frame(maxWidth: .infinity, minHeight: 206, maxHeight: .infinity)
        HStack(spacing: 10) { if on == nil { Seg("Minutes", min_, [1, 3, 5, 10].map { Opt($0, "\($0)") }) { min_ = $0 }; Text("min").sm().fg(T.ink2).one().grow(); Btn("Begin", .main) { on = Date() } } else { Btn("Stop") { on = nil } } }.padding(.top, 12) }
      .onChange(of: on != nil && e >= total) { if $1 { finish() } } } } }
