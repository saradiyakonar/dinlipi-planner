import SwiftUI
@testable import Core
@testable import Links
/// What Claude is busy with, and what went wrong the last time it was asked.
@Observable final class Think { var busy: Set<String> = []; var why: [String: String] = [:]; /** Days already planned on their own, so a day is only ever offered once. */ var tried: Set<ISO> = [] }
let think = Think()
var claudeOn: Bool { S.settings.helper?.off != true && Mac.ask.bin != nil }
func sayClaude(_ w: String) -> String { switch w { case "noclaude": return "Claude Code isn’t on this Mac."; case "claudeout": return "Claude is signed out. Open Terminal, type claude and sign in."; case "claudefull": return "Claude is busy or your limit is used up for now."; case "claudeoff", "offline": return "Couldn’t reach Claude. Check your internet."; case "claudeslow": return "Claude took too long."; case "off": return "Claude is turned off in Settings."; default: return "Claude’s answer didn’t make sense this time." } }
/// Asks once per thing at a time. Gives back nothing, with the reason kept, when it can't.
@MainActor func askClaude<R>(_ what: String, _ role: String, _ text: String, _ shape: [String: Any], effort: String = "low", _ read: @MainActor (Json) -> R?) async -> R? {
  if think.busy.contains(what) { return nil }; if S.settings.helper?.off == true { think.why[what] = "off"; return nil }; think.busy.insert(what); think.why[what] = nil; defer { DispatchQueue.main.async { think.busy.remove(what) } } /* A moment after the answer is in. Both at once, and the screen sometimes missed the answer. */
  let (role, text) = what == "me" || what == "recipe" ? (role, text) : aboutIn(S, role, text)
  do { let j = try await Mac.ask.ask(role, text, shape, effort: effort); if let r = read(j) { return r }; think.why[what] = "claudeodd" } catch { think.why[what] = (error as? Why)?.why ?? "claudeodd" }; return nil }
/// The minute it is, when the day being planned is today.
func nowOn(_ day: ISO) -> Int? { day == ui.day ? ui.min : nil }

// ── The day ──
private func list(_ l: [String]) -> String { l.count > 3 ? l.prefix(2).joined(separator: ", ") + " and \(l.count - 2) more" : l.count > 1 ? l.dropLast().joined(separator: ", ") + " and " + l.last! : l.first ?? "" }
/// Plans a day. There's a sensible one at once, and Claude's takes its place when it's ready.
@MainActor func planDay(_ day: ISO, say: DaySay? = nil, change: String? = nil, quiet: Bool = false) async {
  let key = "plan:" + day; if think.busy.contains(key) { return }; let before = S, said = say ?? S.plans[day]?.say
  let new = S.plans[day] == nil || S.plans[day]!.loose; if new { let o = ownPlan(S, day, now: nowOn(day), say: said); moving { update { $0.plans[day] = o.plan } } }
  let q = planAsk(S, day, now: nowOn(day), say: said, change: change)
  let got = await askClaude(key, PLAN_ROLE, q.text, PLAN_SHAPE) { readPlan($0, q, S, day, now: nowOn(day), say: said, change: change != nil) }
  // Without Claude: the simple plan stands, made again if something new was said.
  guard let got else { let why = sayClaude(think.why[key] ?? ""); if say != nil || new { let o = ownPlan(S, day, now: nowOn(day), say: said), later = Dictionary(o.over.compactMap { b in b.what == .task && !o.plan.blocks.contains { $0.ref == b.ref } ? b.ref.map { ($0, nextOn(S, day)) } : nil }, uniquingKeysWith: { a, _ in a }); let keep = before.plans[day]?.blocks.filter { b in blockDone(S, b, day) || (nowOn(day).map { b.start < $0 } ?? false) } ?? [], p = { var p = o.plan; p.blocks = (keep + p.blocks.filter { b in !keep.contains { $0.ref == b.ref && b.ref != nil } }).sorted { $0.start < $1.start }; return p }()
      moving { undoable(change == nil ? "A simple plan for \(relLow(day, ui.day))" : "Your day is as it was", sub: why, icon: "calendar") { $0.putPlan(p, day, later: later); $0.settle(day, nowOn(day)) } } } else if !quiet || change != nil { toast("The plan is unchanged", sub: why) }; return }
  let away = got.later.compactMap { id, _ in S.tasks.by(id)?.title }; moving { undoable(change == nil ? "\(relDay(day, ui.day)) is planned" : "Changed", sub: away.isEmpty ? nil : "Moved to another day: \(list(away))", icon: "sparkle") { $0.putPlan(got.plan, day, later: got.later); $0.settle(day, nowOn(day)) } } }
/// The first time a day is opened, it's planned without being asked. Not on days off, not with sample data, and not late in the evening.
@MainActor func planIfNew() { let day = ui.day, h = S.settings.helper; guard store.ready, S.profile.onboarded, !S.profile.sample, S.plans[day] == nil || S.plans[day]!.loose, /* What they said about themselves is being read, and the plan should follow it. */ !think.busy.contains("me"), h?.off != true, h?.wait != true, ui.min >= 240, ui.min < 1260, !isOff(S, day), !think.tried.contains(day), TEST ? Mac.ask.bin != nil : /* Left open overnight, it waits until someone’s there. */ NSApp.isActive else { return }; think.tried.insert(day)
  // The calendar comes first, or the plan would be made without today's meetings.
  later { for _ in 0..<100 where S.settings.links.calendar != nil && desk.at[.calendar] == nil && desk.why[.calendar] == nil { await rest(100) }; if S.plans[day] == nil || S.plans[day]!.loose { await planDay(day, quiet: true) } } }
/// Says what moved, with a way back.
private func told(_ head: String, _ day: ISO, icon: String = "calendar", auto: Bool = false, _ f: @escaping (inout Planner) -> [Block]) { let was = S.plans[day]?.blocks ?? []; var after = S; let over = f(&after); if after == S { return }; let now = after.plans[day]?.blocks ?? []; if auto && now.map({ "\($0.id)\($0.start)" }) == was.map({ "\($0.id)\($0.start)" }) { return }
  let moved = now.filter { b in was.by(b.id).map { $0.start != b.start } ?? false }.map { "\(blockTitle(after, $0, day).cut(26)) to \(fmtTime($0.start))" }, gone = Array(Set(over.filter { $0.what == .task }.compactMap(\.ref))).filter { r in !now.contains { $0.ref == r } }.compactMap { after.tasks.by($0)?.title.cut(30) }
  let sub = [moved.count > 1 ? "Also moved: " + list(Array(moved.dropFirst(0))) : "", gone.isEmpty ? "" : "\(list(gone)) \(gone.count == 1 ? "goes" : "go") to \(relLow(nextOn(S, day), ui.day))"].filter { !$0.isEmpty }.joined(separator: ". ")
  moving { undoable(head, sub: sub.orNil, icon: icon) { _ = f(&$0) } } }
func dragBlock(_ b: Block, _ day: ISO, to at: Int, beside: Bool = false) { let now = nowOn(day); var p = S; p.dropBlock(b.id, day, to: at, beside: beside, now); guard let n = p.plans[day]?.blocks.by(b.id), n.start != b.start || n.beside != b.beside else { return }
  let with = n.beside.flatMap { o in o.hasPrefix("e:") ? eventsOn(S, day).first { "e:" + $0.id == o }?.title : S.plans[day]?.blocks.by(o).map { blockTitle(S, $0, day) } }
  told("\(blockTitle(S, b, day).cut(40)) is at \(fmtTime(n.start))\(with.map { ", along with \($0.cut(30))" } ?? "")", day) { $0.dropBlock(b.id, day, to: at, beside: beside, now) } }
func stretch(_ b: Block, _ day: ISO, to mins: Int) { if mins == b.mins { return }; told("\(blockTitle(S, b, day).cut(40)) takes \(fmtDur(Double(mins)))", day) { $0.stretchBlock(b.id, day, to: mins, nowOn(day)) } }
func catchUpNow() { let day = ui.day, now = ui.min; told("The rest of today, from now", day) { $0.catchUp(day, now) } }
func putOff(_ id: String, to d: ISO) { guard let t = S.tasks.by(id) else { return }; moving { undoable("\(t.title.cut(40)) moved to \(relLow(d, ui.day))", icon: "calendar") { $0.sendTo(id, d, now: nowOn(d)) } } }
@MainActor func takeOut(_ b: Block, _ day: ISO) { if b.what == .task, let r = b.ref, day == ui.day { var h = Keep.now; h.tasks.insert(r); Keep.now = h }; moving { undoable("\(blockTitle(S, b, day).cut(40)) is off the plan") { p in p.plans[day]?.blocks.drop(b.id); if b.what == .task { p.tasks.edit(b.ref) { if $0.focus == day { $0.focus = nil } } } } } }
/// Picks a task for a day, and gives it a place in the plan when there is one.
func pickFor(_ id: String, _ day: ISO) { update { $0.sendTo(id, day, now: nowOn(day)) } }
func wakeUp(_ v: Int, _ day: ISO) { told("Up at \(fmtTime(v))", day) { $0.wakeAt(v, day, nowOn(day)) } }
func sleepBy(_ v: Int, _ day: ISO) { let b = bedAt(v); if b == S.plans[day]?.bed { return }; told("Asleep by \(fmtTime(b % 1440))", day) { $0.plans[day]?.bed = b; return $0.settle(day, nowOn(day)) } }
/// What was given a place, taken off or moved on already, so nothing that was undone is done again.
private struct Handled: Codable { var day: ISO = "", tasks = Set<String>(), missed = Set<String>() }
@MainActor private enum Keep { static var got: Handled?, mended = false
  static var now: Handled { get { let h: Handled = got ?? Saver.kept("handled") ?? Handled(); return h.day == ui.day ? h : Handled(day: ui.day) } set { got = newValue; Saver.keep("handled", newValue) } } }
/// Keeps today's plan true as the day goes: a task that's for today gets a place, work that wasn't done yet moves on, and whatever a meeting lands on makes way.
@MainActor func keepUp() { let day = ui.day, now = ui.min; guard store.ready else { return }; var tidy = S; tidy.noteEarly(day, now); if tidy.plans[day] != S.plans[day] { update { $0.noteEarly(day, now) } }
  guard S.plans[day] != nil, !S.plans[day]!.loose, !think.busy.contains("plan:" + day), !isOff(S, day) else { return }; var h = Keep.now
  if !Keep.mended { Keep.mended = true; var q = S; q.mend(day, now); if q.plans[day] != S.plans[day] { told("Tidied up today’s plan", day) { $0.mend(day, now); return [] } }
    // Once ever: an older version pushed things that were due to the next day when it ran out of room by mistake.
    if Saver.kept("broughtBack", Bool.self) != true { Saver.keep("broughtBack", true); let lost = S.tasks.filter { !$0.done && $0.due == day && $0.focus == addDays(day, 1) }.map(\.id); if !lost.isEmpty { moving { undoable(lost.count == 1 ? "A task due today is back in the plan" : "\(lost.count) tasks due today are back in the plan", icon: "calendar") { p in for id in lost { var q = p; q.tasks.edit(id) { $0.focus = day }; if q.fitIn(id, day, now) { p = q } } } } } } }
  let late = Set(lateTasks(S, day).map(\.id)), have = Set(S.plans[day]!.blocks.compactMap(\.ref)), new = wantedOn(S, day).map(\.id).filter { !late.contains($0) && !have.contains($0) && !h.tasks.contains($0) }
  if !new.isEmpty { var q = S; let put = new.filter { q.fitIn($0, day, now) }; if !put.isEmpty { h.tasks.formUnion(put); Keep.now = h; moving { undoable(put.count == 1 ? "\(S.tasks.by(put[0])?.title.cut(40) ?? "It") is in the plan" : "\(put.count) tasks for today are in the plan", icon: "calendar") { for id in put { _ = $0.fitIn(id, day, now) } } } } }
  let key = { (b: Block) in "\(b.id)\(b.start)" }, slipped = missed(S, day, now).filter { !h.missed.contains(key($0)) }; if !slipped.isEmpty { h.missed.formUnion(slipped.map(key)); Keep.now = h; told(slipped.count == 1 ? "\(blockTitle(S, slipped[0], day).cut(40)) isn’t done yet, so it moved on" : "\(slipped.count) things aren’t done yet, so they moved on", day) { $0.catchUp(day, now) } }
  let busy = busyOn(S, day), ahead = S.plans[day]!.blocks.filter { blockLives(S, $0) && $0.start >= up5(now) && $0.what != .out && !blockDone(S, $0, day) }.sorted { $0.start < $1.start }, met = ahead.contains { b in busy.contains { $0.a < b.end && $0.z > b.start } }
  if met || zip(ahead, ahead.dropFirst()).contains(where: { $0.end > $1.start }) { told(met ? "Your meetings changed, so the day did too" : "The day made room", day, auto: true) { $0.settle(day, now) } } }
/// The Mac stopped letting Dinlipi read the calendars, as it does after some updates. Asks for it back.
@MainActor func calendarBack() async { if await Mac.calendar.allow() == "yes" { await syncCalendar(); toast("Your meetings are back", icon: "calendar") } else { Mac.settings("com.apple.preference.security?Privacy_Calendars") } }

// ── Late tasks ──
@MainActor func sortLate() async { let day = ui.day, n = lateTasks(S, day).count; if n == 0 { return }; let q = lateAsk(S, day), got = await askClaude("late", LATE_ROLE, q.text, LATE_SHAPE) { readLate($0, q, S, day) }; let to = got?.to ?? spreadOut(S, day)
  moving { undoable("\(plural(to.count, "late task")) \(to.count == 1 ? "has" : "have") a new day", sub: got == nil ? sayClaude(think.why["late"] ?? "") + " Spread three a day instead." : got!.say.orNil, icon: "calendar") { p in for (id, n) in got?.mins ?? [:] { p.tasks.edit(id) { if $0.mins == nil { $0.mins = n } } }; for (id, d) in to where p.tasks.by(id)?.done == false { p.sendTo(id, d, now: nowOn(d)) } } } }

// ── The week ──
private func weekKey(_ day: ISO) -> String { "week:" + day }
/// The Sunday this review belongs to: today when it's Sunday, else the last one.
func reviewDay(_ day: ISO) -> ISO { dow(day) == 6 ? day : addDays(weekStart(day), -1) }
@Observable final class Weeks { var said: [ISO: WeekSaid] = [:]; var closed: ISO? }
let weeks = Weeks()
func weekSaid(_ sun: ISO) -> WeekSaid? { if let w = weeks.said[sun] { return w }; return Saver.kept(weekKey(sun)) }
@MainActor func lookBack(_ sun: ISO, again: Bool = false) async { if weeks.said[sun] == nil, let k: WeekSaid = Saver.kept(weekKey(sun)) { weeks.said[sun] = k }; if weeks.said[sun]?.claude == true && !again { return }; if weekSum(S, sun).empty { return }
  let got = await askClaude(weekKey(sun), WEEK_ROLE, weekAsk(S, sun), WEEK_SHAPE) { readWeek($0) }; if let got { moving { weeks.said[sun] = got }; Saver.keep(weekKey(sun), got) } }

// ── Meals and goals ──
/// Fills the empty meals from a day on. Claude's idea of the week, or the built-in one when it can't be asked.
@MainActor func fillWeek(_ from: ISO) async { let got = await askClaude("meals", MEALS_ROLE, mealsAsk(S, from), MEALS_SHAPE) { j -> [ISO: DayMeals]? in let m = readMeals(j, S, from); return m.isEmpty ? nil : m }
  undoable("The week is planned", sub: got == nil && think.why["meals"] != "noclaude" && think.why["meals"] != "off" ? sayClaude(think.why["meals"] ?? "") + " Filled from the usual dishes instead." : nil, icon: "meals") { d in for (x, m) in got ?? [:] { for (k, v) in m where d.meals[x]?[k] == nil { d.meals[x, default: [:]][k] = v } }; for (x, m) in planWeek(d, from) where x >= ui.day && !m.isEmpty { d.meals[x] = m } } }
@MainActor func thinkSteps(_ title: String, by: ISO?, have: [String]) async -> [String]? { let r = await askClaude("steps", STEPS_ROLE, stepsAsk(title, by: by, have: have, ui.day), STEPS_SHAPE) { j -> [String]? in let l = readSteps(j, have: have); return l.isEmpty ? nil : l }; if r == nil { toast("No steps this time", sub: sayClaude(think.why["steps"] ?? "")) }; return r }
