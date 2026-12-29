import SwiftUI
@testable import Core
@testable import Links
func hueOf(_ w: Core.Doing) -> Double { switch w { case .task: return 265; case .goal: return 195; case .meal: return 55; case .cook: return 35; case .out: return 330; case .study: return 300; case .read: return 20; case .rest: return 220; case .life: return 145; case .home: return 215 } }
private func iconOf(_ w: Core.Doing) -> String { switch w { case .task: return "work"; case .goal: return "goals"; case .meal: return "meals"; case .cook: return "utensils"; case .out: return "flag"; case .study: return "study"; case .read: return "book"; case .rest: return "coffee"; case .life: return "smile"; case .home: return "broom" } }
/// One thing on the timeline: part of the plan, or a meeting.
private struct Spot: Identifiable { var id: String; var a: Int, z: Int; var block: Block?; var ev: Ev?; var lane = 0, lanes = 1 }
/// Side by side where two things are on at once. Mostly there's only one.
private func lanes(_ l: [Spot]) -> [Spot] { var o = l.sorted { ($0.a, $0.z, $0.id) < ($1.a, $1.z, $1.id) }, i = 0; while i < o.count { var j = i, end = o[i].z, ends: [Int] = []; while j < o.count, j == i || o[j].a < end { let k = ends.firstIndex { $0 <= o[j].a } ?? ends.count; if k == ends.count { ends.append(o[j].z) } else { ends[k] = o[j].z }; o[j].lane = k; end = max(end, o[j].z); j += 1 }; for k in i..<j { o[k].lanes = ends.count }; i = j }; return o }

/// How tall the timeline is. It scrolls inside, so the rest of Today stays in view.
private var TALL: Double { ui.dayTall ?? S.settings.sizes?["day"]?.h ?? min(280, max(220, T.tall * 0.29)) }
/// The whole day, from getting up to going to bed. Anything in the plan can be picked up and moved, and the rest makes room while you hold it.
struct DayCard: View { @State private var next = false; @State private var asking = false; @State private var q = ""; @State private var over = false; @State private var from: Double?
  private var day: ISO { next ? addDays(ui.day, 1) : ui.day }
  private func tell() { let t = q.trim; if t.isEmpty { return }; q = ""; let d = day; later { await planDay(d, change: t) } }
  var body: some View { let s = S, day = day, _ = desk.v, plan = s.plans[day], busy = think.busy.contains("plan:" + day), ticks = ticksOn(s, day), done = ticks.filter { blockDone(s, $0, day) }.count, off = isOff(s, day)
    let sub = busy ? "Planning it now…" : plan == nil ? off ? "Day off" : nil : ticks.isEmpty ? off ? "Day off" : nil : "\(done) of \(ticks.count) done"
    Card(next ? "Tomorrow" : "Your day", sub: sub) {
      Rows(T.w < 1080 ? [.fr(1)] : [.fr(1), .px(300)], 22, 18) { Timeline(day: day).id(day); Upto(T.w < 1080 ? 900 : TALL) { side(s, day, plan, busy) } }
    } right: { HStack(spacing: 8) { Seg("Which day", next, [Opt(false, "Today"), Opt(true, "Tomorrow")]) { next = $0 }; CalRefresh(small: true); if plan != nil { Btn("Plan again", small: true, icon: "sparkle", off: busy) { asking = true } } } }
      .overlay { Edges(name: "Your day", show: over || from != nil, wide: false, pull: { d, _, _ in if from == nil { from = TALL }; ui.dayTall = min(1000, max(180, ((from! + d.height) / 10).rounded() * 10)) }, done: { from = nil; if let h = ui.dayTall { undoable("Your day has a new size", icon: "calendar") { $0.settings.sizes = ($0.settings.sizes ?? [:]).merging(["day": CardSize(h: h)]) { $1 } }; ui.dayTall = nil } }, usual: { if S.settings.sizes?["day"] != nil { undoable("Your day is its usual size", icon: "calendar") { $0.settings.sizes?["day"] = nil } } }) }.hovers { over = $0 }
      .sheet($asking) { c in PlanSheet(day: day, close: c) }
      .onChange(of: ui.day) { next = false } }
  /// What matters around the timeline: now, what slipped, what isn't in yet, and a line to change it all.
  @ViewBuilder private func side(_ s: Planner, _ day: ISO, _ plan: DayPlan?, _ busy: Bool) -> some View { let today = day == ui.day, now = ui.min, live = plan?.blocks.filter { blockLives(s, $0) } ?? [], miss = today ? missed(s, day, now) : [], inn = Set(live.compactMap(\.ref)), old = Set(lateTasks(s, day).map(\.id)), loose: [Todo] = plan == nil ? [] : wantedOn(s, day).filter { !inn.contains($0.id) && !old.contains($0.id) }
    VStack(alignment: .leading, spacing: 11) {
      if s.settings.links.calendar != nil && desk.why[.calendar] == "noaccess" { VStack(alignment: .leading, spacing: 8) { Text("Your meetings aren’t showing. Your Mac stopped letting Dinlipi read your calendar.").t().wraps(); Btn("Let it back in", .main, small: true, icon: "calendar") { later { await calendarBack() } } }.padding(12).grow().background(RoundedRectangle(cornerRadius: 16).fill(T.tl(25))) }
      if let plan { if today { NowNext(live: live, now: now, day: day) }
        if plan.loose { Text("Only what you gave a time is in so far.").t().fg(T.ink2).wraps(); Btn(busy ? "Planning" : "Plan the rest", .main, icon: "sparkle", off: busy) { asking = true } }
        if !plan.note.isEmpty { Text(plan.note).t(14, 480, lh: 1.5).wraps() }
        if !miss.isEmpty { VStack(alignment: .leading, spacing: 8) { Text(miss.count == 1 ? "\(blockTitle(s, miss[0], day)) didn’t happen yet." : "\(miss.count) things didn’t happen yet.").t().wraps(); Btn("Fit \(miss.count == 1 ? "it" : "them") in from now", small: true, icon: "clock") { catchUpNow() } }.padding(12).grow().background(RoundedRectangle(cornerRadius: 16).fill(T.tl(60))) }
        if !loose.isEmpty { VStack(alignment: .leading, spacing: 6) { Text("Not in the plan").sm().fg(T.ink2); ForEach(loose.prefix(3)) { t in HStack(spacing: 6) { Text(t.title).t().one().grow(); Btn("Fit in", small: true) { fit(t, day) } } }; if loose.count > 3 { Text("and \(loose.count - 3) more").sm().fg(T.ink2) } } }
        let early = live.filter { doneEarly(s, $0, day, today ? now : nil) }; if !early.isEmpty { Text("Finished early: \(early.prefix(2).map { blockTitle(s, $0, day).cut(34) }.joined(separator: ", "))\(early.count > 2 ? " and \(early.count - 2) more" : "").").sm().fg(T.ink2).wraps() }
        HStack(spacing: 6) { Inp($q, "Going out at 5, move work…", label: "Change the plan", max: 400, soft: true, enter: tell); IB("sparkle", "Change the plan", off: q.trim.isEmpty || busy, act: tell) }
        HStack(spacing: 8) { Text("Up").sm().fg(T.ink2); TimeIn("Up at", plan.wake % 1440, h: 32, wait: true) { v in if let v { wakeUp(v, day) } }; Text("Asleep").sm().fg(T.ink2); TimeIn("Asleep by", plan.bed % 1440, h: 32, wait: true) { v in if let v { sleepBy(v, day) } } }
      } else { Text(isOff(s, day) ? "It’s a day off, so nothing’s planned. If you’d like some shape to it, it can be a loose one." : "Say how the day looks, and it gets planned around your meetings, meals and tasks, from getting up to going to bed.").t(14, 480, lh: 1.5).fg(T.ink2).wraps(); Btn(busy ? "Planning" : isOff(s, day) ? "Plan it loosely" : "Plan \(day == ui.day ? "today" : "tomorrow")", .main, icon: "sparkle", off: busy) { asking = true } }
      Spacer(minLength: 0) }.accessibilityElement(children: .contain).accessibilityLabel("About the day") }
  private func fit(_ t: Todo, _ day: ISO) { var p = S; if p.fitIn(t.id, day, nowOn(day)) { moving { undoable("\(t.title.cut(40)) is in the plan", icon: "calendar") { _ = $0.fitIn(t.id, day, nowOn(day)) } } } else { moving { undoable("No room left \(day == ui.day ? "today" : "that day")", sub: "\(t.title.cut(40)) goes to \(relLow(nextOn(S, day), ui.day)).", icon: "calendar") { $0.sendTo(t.id, nextOn($0, day)) } } } }
  private struct NowNext: View { let live: [Block], now: Int, day: ISO
    var body: some View { let s = S, ev = eventsOn(s, day).compactMap { e -> (String, Int, Int)? in guard let a = e.start else { return nil }; let z = e.end ?? a + 30; return z - a >= 360 ? nil : (e.title, a, z) }, all = (live.filter { !blockDone(s, $0, day) }.map { (blockTitle(s, $0, day), $0.start, $0.end) } + ev).sorted { $0.1 < $1.1 }, on = ev.first { $0.1 <= now && $0.2 > now } ?? all.first { $0.1 <= now && $0.2 > now }, nx = all.first { $0.1 > now }
      VStack(alignment: .leading, spacing: 3) { Text(on == nil ? "Free now" : "Now").sm().fg(T.ink2); Text(on?.0 ?? (nx.map { "Until \(fmtTime($0.1))" } ?? "The rest of the day is yours")).s(20, lh: 1.15).lineLimit(2).wraps(); if let on { Text("Until \(fmtTime(on.2))").t().fg(T.ink2) }; if let nx { Text("Then \(nx.0), \(fmtTime(nx.1))").t().fg(T.ink2).one() } }.accessibilityElement(children: .combine) } } }

/// Where the timeline is scrolled to while something is carried over it.
@MainActor private final class Edge_ { var now = 0.0, most = 0.0, box = CGRect.zero, from: Double?, by = 0.0, last: DragGesture.Value?, job: Timer?; func stop() { job?.invalidate(); job = nil; by = 0 } }
private struct Timeline: View { let day: ISO; @State private var held: (id: String, start: Int, mins: Int, size: Bool, both: Bool)?; @State private var edge = Edge_(); @State private var open: EvAt?; @State private var task: Todo?; @State private var at = ScrollPosition(edge: .top)
  private let P = 1.1, TOP = 14.0
  /// How the day would look if what's held were let go here.
  private func shown(_ s: Planner) -> [Block] { guard let h = held else { return s.plans[day]?.blocks ?? [] }; var p = s; if h.size { p.stretchBlock(h.id, day, to: h.mins, nowOn(day)) } else { p.dropBlock(h.id, day, to: h.start, beside: h.both, nowOn(day)) }; return p.plans[day]?.blocks ?? [] }
  var body: some View { let s = S, _ = desk.v, plan = s.plans[day], ev = eventsOn(s, day), long = { (e: Ev) in e.start == nil || (e.end ?? e.start! + 30) - e.start! >= 360 }, blocks = shown(s).filter { blockLives(s, $0) && !doneEarly(s, $0, day, nowOn(day)) }, timed = ev.filter { !long($0) }, whole = ev.filter(long)
    let spots = lanes(blocks.map { Spot(id: $0.id, a: $0.start, z: $0.end, block: $0) } + timed.map { Spot(id: "e:" + $0.id, a: $0.start!, z: max($0.start! + 15, $0.end ?? $0.start! + 30), ev: $0) }), now = ui.min, today = day == ui.day
    let lo = max(0, min(plan?.wake ?? 480, spots.map(\.a).min() ?? 480) / 60 * 60), hi = min(1800, (max(plan?.bed ?? 1380, spots.map(\.z).max() ?? 0) + 59) / 60 * 60), y = { (m: Int) in TOP + Double(m - lo) * P }
    VStack(alignment: .leading, spacing: 10) {
      if !whole.isEmpty { Wrap(6) { ForEach(whole) { e in Chip(e.title, areaOf(e.area).hue) { open = EvAt(e: e, day: day) } } } }
      ScrollView { GeometryReader { z in let W = z.size.width - 58; ZStack(alignment: .topLeading) {
          ForEach(Array(stride(from: lo, through: hi, by: 60)), id: \.self) { m in HStack(spacing: 10) { Text(fmtTime(m)).num(12, 480).fg(T.ink3).frame(width: 48, alignment: .trailing); Rectangle().fill(T.line).frame(height: 1) }.offset(y: y(m) - 8).accessibilityHidden(true) }
          if let plan { mark("Up", "sunrise", y(plan.wake)); mark("Asleep", "moon", y(plan.bed)) }
          ForEach(spots) { p in let mine = held?.id == p.id, a = mine && !held!.size ? held!.start : p.a, n = mine && held!.size ? held!.mins : p.z - p.a, w = W / Double(p.lanes)
            Group { if let e = p.ev { meeting(e, Double(n) * P - 2) } else if let b = p.block { item(b, s, Double(n) * P - 2, mine) } }.frame(width: max(40, w - 4), height: max(14, Double(n) * P - 2)).offset(x: 58 + w * Double(p.lane), y: y(a) + 1).zIndex(mine ? 5 : p.ev != nil ? 1 : 0) }
          if today && now >= lo && now <= hi { HStack(spacing: 0) { Circle().fill(T.bad).frame(width: 8, height: 8); Rectangle().fill(T.bad).frame(height: 1.5) }.padding(.leading, 53).offset(y: y(now) - 4).allowsHitTesting(false).accessibilityHidden(true).zIndex(-1) } }.animation(T.calm ? nil : .snap, value: blocks.map { "\($0.id)\($0.start)\($0.mins)" }) }.frame(height: y(hi) + 14) }
        .onScrollGeometryChange(for: [Double].self) { [$0.contentOffset.y, max(0, $0.contentSize.height - $0.containerSize.height)] } action: { _, v in edge.now = v[0]; edge.most = v[1] }.onGeometryChange(for: CGRect.self) { $0.frame(in: .global) } action: { edge.box = $0 }
        .overlay(alignment: .bottom) { if let h = held, !h.size { Text(h.both ? "Both at once. Move left to put it in line" : "Move right to do two things at once").t(12, 560).fg(T.ink2).padding(.horizontal, 11).frame(height: 24).background(Capsule().fill(T.card)).shadow(color: .black.opacity(0.12), radius: 6, y: 2).padding(.bottom, 8).allowsHitTesting(false).accessibilityHidden(true) } }
        .scrollPosition($at).scrollDisabled(held != nil).scrollIndicators(.never).frame(height: whole.isEmpty ? TALL : TALL - 38).background(RoundedRectangle(cornerRadius: 18).fill(T.well.opacity(0.45))).round(18)
        // It opens at the part of the day that's on now.
        .onAppear { let m = today ? now - 45 : (plan?.wake ?? 480) - 15; at.scrollTo(y: max(0, y(max(lo, m)))) } }.accessibilityElement(children: .contain).accessibilityLabel("Timeline")
      .sheet(for: $open) { o, c in EventSheet(e: o.e, date: o.day, start: o.start, close: c) }.sheet(for: $task) { t, c in TaskSheet(t, close: c) } }
  private func mark(_ t: String, _ i: String, _ y: Double) -> some View { HStack(spacing: 5) { Icon(i, 13); Text(t).t(12, 560) }.fg(T.ink2).padding(.horizontal, 8).frame(height: 20).background(Capsule().fill(T.card)).padding(.trailing, 10).frame(maxWidth: .infinity, alignment: .trailing).offset(y: y - 10).allowsHitTesting(false).zIndex(4) }
  private func meeting(_ e: Ev, _ h: Double) -> some View { let c = areaOf(e.area).hue; return Press(1, { open = EvAt(e: e, day: day) }) { o in HStack(alignment: h < 40 ? .center : .top, spacing: 8) { Icon(e.out?.link != nil ? "video" : "calendar", 14); Text(e.title).t(13, 600).lineLimit(h > 44 ? 2 : 1); Spacer(minLength: 4); Text("\(fmtTime(e.start!)) to \(fmtTime(e.end ?? e.start! + 30))").num(12, 500).one() }.fg(.white).padding(.horizontal, 10).padding(.vertical, h < 40 ? 0 : 6).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: h < 40 ? .leading : .topLeading).background(RoundedRectangle(cornerRadius: min(12, h / 2)).fill(ok(o ? 0.53 : 0.49, 0.11, c))) }.accessibilityLabel("\(e.title), \(fmtTime(e.start!)) to \(fmtTime(e.end ?? e.start! + 30))") }
  private func item(_ b: Block, _ s: Planner, _ h: Double, _ mine: Bool) -> some View { let done = blockDone(s, b, day), hue = hueOf(b.what), title = blockTitle(s, b, day), tick = b.what != .rest && b.what != .out, from = b.start, n = mine && held!.size ? held!.mins : b.mins, past = !done && day == ui.day && b.end <= ui.min && b.what != .task && b.what != .goal && b.what != .study
    let sub = b.what == .meal ? b.ref.flatMap(Slot.init(rawValue:)).flatMap { s.meals[day]?[$0]?.name } : b.what == .goal ? stepOf(s, b.ref)?.goal.title : b.what == .task ? s.projects.by(s.tasks.by(b.ref)?.projectId)?.name : nil
    return Hov { over in HStack(alignment: h < 40 ? .center : .top, spacing: 9) {
        if tick && h >= 14 { Check(done, "\(title), done", c: hue, size: min(20, h - 2)) { let early = !done && b.start >= (nowOn(day).map(up5) ?? 0); moving { if early { undoable("Done early: \(title.cut(40))", sub: "That time is free now.", icon: "check") { $0.tickBlock(b.id, day) } } else { update { $0.tickBlock(b.id, day) } } } } } else { Icon(iconOf(b.what), min(14, h - 2)).fg(T.dl(hue)) }
        VStack(alignment: .leading, spacing: 1) { Strike(title, done && tick).t(h < 20 ? 11.5 : 13.5, 560).one(); if h >= 40, let x = sub ?? b.why { Text(x).sm().fg(T.ink2).lineLimit(h > 76 ? 2 : 1) } }.grow()
        // It's always there. Shown only under the pointer, it went the moment its menu opened, and took the menu with it.
        if !mine && h >= 14 { menu(b, title) }
        if b.pinned == true && h >= 20 { Icon("pin", 12).fg(T.ink3).help("It stays at this time") }
        Text(mine ? "\(fmtTime(from)), \(fmtDur(Double(n)))" : fmtDur(Double(n))).num(h < 20 ? 11 : 12, 500).fg(T.ink2).one().fixedSize() }
      .padding(.horizontal, 10).padding(.vertical, h < 40 ? 0 : 7).frame(maxWidth: .infinity, maxHeight: .infinity, alignment: h < 40 ? .leading : .topLeading).background(RoundedRectangle(cornerRadius: min(12, h / 2)).fill(T.tl(hue))).overlay { RoundedRectangle(cornerRadius: min(12, h / 2)).strokeBorder(mine ? T.dl(hue) : .clear, lineWidth: 1.5) }.opacity(done || past ? 0.82 : 1).shadow(color: .black.opacity(mine ? 0.18 : 0), radius: 10, y: 5)
      .contentShape(Rectangle()).pointerStyle(mine ? .grabActive : .grabIdle).help(b.why ?? title).gesture(move(b)).simultaneousGesture(TapGesture(count: 2).onEnded { if b.what == .task { task = s.tasks.by(b.ref) } })
      .overlay(alignment: .bottom) { if h >= 26 { Color.clear.frame(height: 7).contentShape(Rectangle()).pointerStyle(.rowResize).gesture(size(b)).accessibilityHidden(true) } } }
      .accessibilityElement(children: .contain).accessibilityLabel("\(title), \(fmtTime(b.start)), \(fmtDur(Double(b.mins)))").accessibilityAdjustableAction { d in nudge(b, d == .increment) } }
  private func menu(_ b: Block, _ title: String) -> some View { let day = day, next = nextOn(S, day); return Dots("More for \(title)", s: true, [
      b.what == .task ? MI("Open task", "work") { task = S.tasks.by(b.ref) } : nil,
      [.task, .goal, .study, .read].contains(b.what) && day == ui.day ? MI("Start a timer", "clock") { startTimer(b.what == .study ? .study : b.what == .read ? .read : .work, title, Double(b.mins), b.what == .goal ? nil : b.ref) } : nil,
      MI("15 minutes longer", "plus") { stretch(b, day, to: b.mins + 15) }, b.mins > 15 ? MI("15 minutes shorter", "arrowUp") { stretch(b, day, to: b.mins - 15) } : nil,
      b.what == .task ? MI("Move to \(relLow(next, ui.day))", "arrowDown") { if let r = b.ref { putOff(r, to: next) } } : nil,
      b.pinned == true ? MI("Let it move", "pin") { moving { update { $0.plans[day]?.blocks.edit(b.id) { $0.pinned = nil } } } } : MI("Keep it at this time", "pin") { moving { update { $0.plans[day]?.blocks.edit(b.id) { $0.pinned = true } } } },
      b.beside == nil ? nil : MI("Don’t do both at once", "arrowDown") { dragBlock(b, day, to: b.start) },
      MI("Take it off the plan", "x", bad: true) { takeOut(b, day) }]) }
  /// Where it was before it was picked up. What's drawn has already moved.
  private func was(_ b: Block) -> Block { S.plans[day]?.blocks.by(b.id) ?? b }
  /// A quarter of an hour either way, or past its neighbour when that's what is in the way.
  private func nudge(_ b: Block, _ down: Bool) { let now = nowOn(day); for k in 1...12 { let to = b.start + (down ? 15 : -15) * k; if to < 0 { return }; var p = S; p.dropBlock(b.id, day, to: to, beside: b.beside != nil, now); if p.plans[day]?.blocks.by(b.id)?.start != b.start { dragBlock(b, day, to: to, beside: b.beside != nil); return } } }
  private func carry(_ b: Block, _ e: DragGesture.Value) { let b = was(b), down = e.translation.height + edge.now - (edge.from ?? edge.now), to = max(0, Int(((Double(b.start) + down / P) / 5).rounded()) * 5), v = max(day == ui.day ? up5(ui.min) : 0, to), both = b.beside == nil ? e.translation.width > 60 : e.translation.width > -60; if held?.start != v || held?.both != both { held = (b.id, v, b.mins, false, both) } }
  /// Held near the top or bottom, the timeline moves along, so anything can go anywhere in the day.
  private func roll(_ b: Block, _ e: DragGesture.Value) { let y = e.location.y, near = min(30, edge.box.height / 6), deep = max(edge.box.minY + near - y, y - edge.box.maxY + near) / near, by = deep <= 0 ? 0 : (y < edge.box.midY ? -1 : 1) * (1.5 + 5.5 * min(1, deep)); edge.last = e; if by == 0 { edge.stop(); return }; if edge.job != nil && (edge.by < 0) == (by < 0) { edge.by = by; return }; edge.stop(); edge.by = by
    let t = Timer(fire: Date(timeIntervalSinceNow: 0.3), interval: 1 / 60, repeats: true) { _ in MainActor.assumeIsolated { let v = min(edge.most, max(0, edge.now + edge.by)); if v != edge.now { edge.now = v; at.scrollTo(y: v); if let e = edge.last { carry(b, e) } } } }; RunLoop.main.add(t, forMode: .common); edge.job = t }
  private func move(_ b: Block) -> some Gesture { DragGesture(minimumDistance: 4, coordinateSpace: .global).onChanged { e in if edge.from == nil { edge.from = edge.now }; carry(b, e); roll(b, e) }.onEnded { _ in edge.stop(); edge.from = nil; guard let h = held else { return }; held = nil; dragBlock(was(b), day, to: h.start, beside: h.both) } }
  private func size(_ b: Block) -> some Gesture { DragGesture(minimumDistance: 2, coordinateSpace: .global).onChanged { e in let b = was(b), n = max(10, (b.mins + Int(e.translation.height / P) + 2) / 5 * 5); if held?.mins != n || held == nil { held = (b.id, b.start, n, true, false) } }.onEnded { _ in guard let h = held else { return }; held = nil; stretch(was(b), day, to: h.mins) } } }

/// Four quick questions, and the day gets planned.
struct PlanSheet: View { let day: ISO, close: () -> Void; @State private var f: DaySay; @State private var out: Bool
  init(day: ISO, close: @escaping () -> Void) { self.day = day; self.close = close; let y = S.plans[day]?.say ?? DaySay(); _f = State(initialValue: y); _out = State(initialValue: y.outFrom != nil) }
  /// What's waiting today, ready to tap in. One that's been used goes.
  private var hints: [String] { dayHints(S, day).filter { !f.text.low.contains($0.low) } }
  private var bad: Bool { out && (f.outTo ?? 0) <= (f.outFrom ?? 0) }
  private func save() { if bad { return }; var y = f; if !out { y.outFrom = nil; y.outTo = nil; y.outWhat = nil }; close(); let d = day; later { await planDay(d, say: y) } }
  var body: some View { let today = day == ui.day
    Sheet(today ? "Plan today" : "Plan \(relLow(day, ui.day))", close: close, submit: save) { FormBox {
      Field("How does the day feel?") { Seg("How does the day feel?", f.feel, [Opt("usual", "Usual"), Opt("tired", "Tired, slow start"), Opt("heavy", "Heavy work day")]) { f.feel = $0 } }
      Field("Cooking anything?") { HStack(spacing: 6) { ForEach(SLOTS, id: \.id) { x in let on = f.cook.contains(x.id); Chip(x.name, 45, on: on) { if on { f.cook.removeAll { $0 == x.id } } else { f.cook.append(x.id) } } } } }
      HStack { Text("Going out").t().fg(T.ink2).grow(); Switch(out, "Going out") { v in moving { out = v }; if v && f.outFrom == nil { f.outFrom = 1020; f.outTo = 1200 } } }
      if out { Rows([.fr(1), .fr(1), .fr(1.4)], 12) { Field("From", hint: nil) { TimeIn("From", f.outFrom) { if let v = $0 { f.outFrom = v } } }; Field("Until", hint: bad ? "Pick a time after you leave." : nil) { TimeIn("Until", f.outTo) { if let v = $0 { f.outTo = v } } }; Field("What for") { Inp(Binding(get: { f.outWhat ?? "" }, set: { f.outWhat = $0 }), "Market, movie…", label: "What for", max: 60) } } }
      Field("Anything else?") { Area_($f.text, "Gym at 7, finish the deck before lunch, early night…", label: "Anything else?") }
      if !hints.isEmpty { Wrap(6) { ForEach(hints, id: \.self) { h in Chip(h, icon: "plus") { moving { f.text = f.text.trim.isEmpty ? h : f.text.trim + ", " + h.prefix(1).lowercased() + h.dropFirst() } } } } }
      if !claudeOn { Text(sayClaude(S.settings.helper?.off == true ? "off" : "noclaude") + " You’ll get a simple plan.").sm().fg(T.ink2).wraps() } } }
    foot: { Spacer(); Btn("Cancel", .ghost, close); Btn("Plan it", .main, icon: "sparkle", off: bad, save) } } }

// ── Late tasks ──
/// Everything whose day went by, in one place, with a way out for each.
struct LateCard: View { @State private var edit: Todo?
  private func send(_ t: Todo, _ d: ISO) { putOff(t.id, to: d) }
  var body: some View { let day = ui.day, l = lateTasks(S, day), busy = think.busy.contains("late"), next = nextOn(S, day)
    Card("Late tasks", sub: l.isEmpty ? nil : "\(l.count)") { if l.isEmpty { Text("Nothing is late.").t().fg(T.ink2) } else { Upto(268) { VStack(spacing: 0) { each(l) { i, t in HStack(spacing: 11) {
        Check(false, "\(t.title), done", c: 265) { moving { undoable("Done: \(t.title.cut(40))", icon: "check") { $0.toggleTask(t.id, day) } } }
        Press(1, { edit = t }) { _ in VStack(alignment: .leading, spacing: 1) { Text(t.title).t(14, 540).one(); Text("\(plural(lateBy(t, day), "day")) late").sm().fg(T.ink2) }.grow() }
        Btn("Today", small: true) { send(t, day) }.accessibilityLabel("Do \(t.title) today")
        Dots("More for \(t.title)", s: true, [MI("Move to \(relLow(next, day))", "arrowDown") { send(t, next) }, MI("Move to next week", "calendar") { send(t, addDays(weekStart(day), 7)) }, MI("Let it go", "x", bad: true) { moving { undoable("\(t.title.cut(40)) deleted") { $0.tasks.drop(t.id) } } }]) }.li(i, 8) } } }.padding(.vertical, -4) }; Spacer(minLength: 0) }
    right: { if l.count > 1 { Btn(busy ? "Sorting" : "Sort them for me", small: true, icon: "sparkle", off: busy) { later { await sortLate() } } } }.sheet(for: $edit) { t, c in TaskSheet(t, close: c) } } }

// ── The week ──
/// How last week went. It's there on Sunday until it's closed, and can stay on Today as a widget.
struct WeekCard: View { var close: (() -> Void)?
  private func stat(_ v: String, _ t: String, _ was: Double, _ now: Double) -> some View { VStack(alignment: .leading, spacing: 1) { Text(v).s(26, lh: 1.1); Text(t).sm().fg(T.ink2).one(); if was > 0 && jsRound(was) != jsRound(now) { Text(now > was ? "up from \(t == "of focus" ? fmtDur(was) : Core.num((was * 10).rounded() / 10))" : "down from \(t == "of focus" ? fmtDur(was) : Core.num((was * 10).rounded() / 10))").sm().fg(T.ink3).one() } }.grow().accessibilityElement(children: .combine) }
  @ViewBuilder private func part(_ t: String, _ i: String, _ hue: Double, _ l: [String]) -> some View { if !l.isEmpty { VStack(alignment: .leading, spacing: 7) { HStack(spacing: 7) { Icon(i, 15).fg(T.dl(hue)); Text(t).t(14, 600) }.accessibilityAddTraits(.isHeader); ForEach(l, id: \.self) { Text($0).t(14, 460, lh: 1.45).wraps() } }.grow() } }
  var body: some View { let day = ui.day, sun = reviewDay(day), w = weekSum(S, sun), key = "week:" + sun, busy = think.busy.contains(key), said = weekSaid(sun) ?? weekPlain(S, sun)
    Card("How your week went", sub: "\(fmtShort(w.from)) to \(fmtShort(w.to))") { if w.empty { Text("There isn’t anything from that week to look back on.").t().fg(T.ink2).wraps() } else { VStack(alignment: .leading, spacing: 18) {
        Text(said.head).s(21, lh: 1.35).wraps()
        Rows(min: 104, 14, 14, fit: true) { stat("\(w.tasks)", w.tasks == 1 ? "task done" : "tasks done", Double(w.tasksBefore), Double(w.tasks)); if !w.steps.isEmpty || w.stepsBefore > 0 { stat("\(w.steps.count)", w.steps.count == 1 ? "goal step" : "goal steps", Double(w.stepsBefore), Double(w.steps.count)) }; if w.focus > 0 { stat(fmtDur(w.focus), "of focus", w.focusBefore, w.focus) }; if w.meetings > 0 { stat("\(w.meetings)", "meetings, \(fmtDur(Double(w.meetingMins)))", 0, 0) }; if let x = w.sleep { stat(Core.num((x * 10).rounded() / 10), "hours of sleep", w.sleepBefore ?? 0, x) }; if w.planned > 0 { stat("\(w.kept) of \(w.planned)", "planned things done", 0, 0) } }
        Rows(min: 220, 24, 16, fit: true) { part("Went well", "check", 150, said.went); part("Slipped", "clock", 60, said.slipped); part("For this week", "goals", 265, said.next) } } }; Spacer(minLength: 0) }
    right: { HStack(spacing: 6) { if busy { Text("Reading your week…").sm().fg(T.ink2) } else if claudeOn && !w.empty { Btn(weekSaid(sun)?.claude == true ? "Look again" : "Ask Claude", .ghost, small: true, icon: "sparkle") { later { await lookBack(sun, again: true) } } }; if let close { Btn("The week ahead", small: true, icon: "calendar") { ui.ahead = true }; IB("x", "Close the week", act: close) } } }
      .task(id: "\(sun)\(store.ready)\(S.profile.sample)") { if store.ready && !S.profile.sample && S.profile.onboarded && (close != nil || dow(day) == 6) { await lookBack(sun) } } } }
/// On Sundays the week comes first.
struct SundayCard: View { var body: some View { let day = ui.day, shut = weeks.closed ?? Saver.kept("weekClosed"); if dow(day) == 6 && ui.min >= 240 && shut != day && !weekSum(S, day).empty { WeekCard { moving { weeks.closed = day }; Saver.keep("weekClosed", day) } } } }
