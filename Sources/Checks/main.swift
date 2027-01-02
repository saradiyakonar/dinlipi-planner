import Foundation
@testable import Core
@testable import Links
// Asks the Swift app the same questions as the first Dinlipi was asked, and compares the answers with the ones it gave.
setvbuf(stdout, nil, _IOLBF, 0)
// "pictures <folder> [only]" holds every drawing against the older app's.
if CommandLine.arguments.count > 2, CommandLine.arguments[1] == "pictures" { exit(pictureChecks(CommandLine.arguments[2], CommandLine.arguments.count > 3 ? CommandLine.arguments[3] : "") == 0 ? 0 : 1) }
// "koi" watches how the fish in the pond swim.
if CommandLine.arguments.contains("koi") { exit(koiChecks(Int(CommandLine.arguments.last!)) == 0 ? 0 : 1) }
let gold = try JSONSerialization.jsonObject(with: Data(contentsOf: URL(fileURLWithPath: CommandLine.arguments[1]))) as! Json, only = CommandLine.arguments.count > 2 ? CommandLine.arguments[2] : ""
/// Answers that changed on purpose: RENEW="streak.a off.a" writes the new ones into the file.
let renew = Set((ProcessInfo.processInfo.environment["RENEW"] ?? "").split(separator: " ").map(String.init)); var renewed: Json = [:]
var passed = 0, failed: [String] = [], asked = Set<String>()
func plain(_ v: Any?) -> Any { guard let v else { return NSNull() }; if let s = v as? String { return s }; if v is NSNumber || v is NSNull { return v }; if let e = v as? Encodable { return (try? JSONSerialization.jsonObject(with: JSONEncoder().encode(Box(e)), options: .fragmentsAllowed) as? [Any])?.first ?? NSNull() }; if let l = v as? [Any?] { return l.map(plain) }; if let d = v as? [String: Any] { return d.mapValues(plain) }; return NSNull() }
struct Box: Encodable { let e: Encodable; init(_ e: Encodable) { self.e = e }; func encode(to c: Encoder) throws { var u = c.unkeyedContainer(); try u.encode(AnyE(e: e)) } }
struct AnyE: Encodable { let e: Encodable; func encode(to c: Encoder) throws { try e.encode(to: c) } }
/// The first place two answers part. Missing, null, empty and false are the same thing in both apps.
func diff(_ a: Any, _ b: Any, _ at: String, _ tol: Double) -> String? {
  func nothing(_ x: Any) -> Bool { x is NSNull || (x as? [Any])?.isEmpty == true || (x as? Json)?.isEmpty == true || (x as? NSNumber).map { CFGetTypeID($0) == CFBooleanGetTypeID() && !$0.boolValue } == true }; if nothing(a) && nothing(b) { return nil }
  if let x = a as? [Any], let y = b as? [Any] { if x.count != y.count { return "\(at): \(x.count) things, expected \(y.count)" }; for i in x.indices { if let d = diff(x[i], y[i], "\(at)[\(i)]", tol) { return d } }; return nil }
  if let x = a as? Json, let y = b as? Json { for k in Set(x.keys).union(y.keys).sorted() { if let d = diff(x[k] ?? NSNull(), y[k] ?? NSNull(), "\(at).\(k)", tol) { return d } }; return nil }
  if let x = a as? NSNumber, let y = b as? NSNumber { return abs(x.doubleValue - y.doubleValue) <= max(tol, 1e-9 * abs(y.doubleValue)) ? nil : "\(at): \(x), expected \(y)" }
  if let x = a as? String, let y = b as? String { return x == y ? nil : "\(at): “\(x.prefix(300))”, expected “\(y.prefix(300))”" }
  return "\(at): \(String(describing: a).prefix(200)), expected \(String(describing: b).prefix(200))"
}
func check(_ k: String, _ v: @autoclosure () -> Any?, _ tol: Double = 1e-9) { if !only.isEmpty && !k.contains(only) { asked.insert(k); return }; asked.insert(k); if renew.contains(k) { renewed[k] = plain(v()) }; guard let want = gold[k] else { failed.append("\(k): no such answer"); return }; if let d = diff(plain(v()), want, k, tol) { failed.append(d) } else { passed += 1 } }
func input<T: Decodable>(_ k: String, _ t: T.Type = T.self) -> T { asked.insert("in." + k); return try! JSONDecoder().decode(T.self, from: JSONSerialization.data(withJSONObject: gold["in." + k]!, options: .fragmentsAllowed)) }
func strs(_ k: String) -> [String] { input(k) }
Clock.shift = parseLocal("2026-12-28T14:20:00").timeIntervalSinceNow
func parseLocal(_ s: String) -> Date { let p = s.split(separator: "T"), t = p[1].split(separator: ":").map { Double($0)! }; return toDate(String(p[0])).addingTimeInterval(t[0] * 3600 + t[1] * 60 + t[2]) }
let DAY = "2026-12-28"; func span(_ a: ISO, _ n: Int, _ s: Int = 1) -> [ISO] { (0..<n).map { addDays(a, $0 * s) } }
func j(_ x: Any?) -> Any { x ?? NSNull() }
func spend(_ p: Spend?) -> Any { p.map { ["amount": $0.amount, "type": $0.type.rawValue, "cat": $0.cat, "mode": $0.mode.rawValue, "note": $0.note] as Json } ?? NSNull() }
let spends = strs("spends"); check("spends", spends.map { spend(parseSpend($0)) }); check("spendsIn", spends.map { spend(parseSpend($0, .in)) }); check("spendsOut", spends.map { spend(parseSpend($0, .out)) })
func timed(_ t: Timed) -> Json { ["title": t.title, "date": j(t.date), "start": j(t.start)] }
let whens = strs("whens"); check("whens", whens.map { timed(parseWhen($0, DAY)) }); check("whens2", whens.map { timed(parseWhen($0, "2027-02-27")) })
let s0 = sample(DAY, "Asha")
check("typed", strs("typed").map { t -> Json in let p = parseTask(t, s0.projects, DAY); return ["title": p.title, "kind": j(p.kind?.rawValue), "projectId": j(p.projectId), "due": j(p.due), "priority": p.must ? 1 : NSNull()] })
check("acts", strs("acts").map { let a = parseAction($0); return ["who": a.who, "text": a.text] }); check("marks", strs("marks").map { marker($0).map { ["to": $0.to.rawValue, "text": $0.text] as Any } ?? NSNull() }); check("kinds", strs("titles").map { j(guessKind($0)?.rawValue) })
func want(_ w: Want?) -> Any { w.map { ["name": $0.name, "group": $0.group] as Any } ?? NSNull() }; let cook = strs("cook"); check("buy", cook.map { want(toBuy($0)) }); check("missing", missing(s0, cook, DAY, weekStart(DAY)).map(want))
check("lines", strs("pasted").map { readLines($0) }); check("steps", strs("pasted").map { readLines($0, steps: true) }); check("dishNames", strs("dishes").map(dishName))
let plates = strs("plates"), search = strs("search"); check("plates", plates.map { readPlate(s0, $0) }); check("plateNames", plates.map { plateName(readPlate(s0, $0)) }); var veg = s0; veg.profile.diet = .veg; check("platesVeg", plates.map { readPlate(veg, $0) })
check("search", search.map { searchFood(s0, $0).map(\.id) }); check("squash", (plates + search).map(squash)); check("foods", searchFood(s0, "a").count)
for (k, l) in [("bhat", "Bhat"), ("none", ""), ("maggi", "Maggi"), ("biryani", "Kolkata biryani"), ("ruti", "Ruti,Cholar dal")] { for sl in Slot.allCases { check("goes.\(k).\(sl)", goesWith(s0, readPlate(s0, l), sl, pastPlates(s0)).map(\.id)) } }
func plate(_ p: Plate) -> Json { ["key": p.key, "name": p.name, "parts": plain(p.parts), "slots": p.slots.map(\.rawValue)] }
for sl in Slot.allCases { check("ready.\(sl)", readyPlates(s0, sl).map(plate)) }; check("past", pastPlates(s0).map(plate)); check("bazaar", bazaarList(s0, DAY).map { ["stall": $0.name, "icon": $0.icon, "items": $0.items.map { ["name": $0.name, "for": $0.for] as Json }] as Json }); check("mealNow", [400, 700, 900, 1100, 1300, 1430].map { j(mealNow(s0.meals[DAY]!, $0)?.rawValue) })
check("diets", s0.meals.keys.sorted().flatMap { d in Slot.allCases.map { k -> Any in s0.meals[d]![k].map { [j(dietOf(s0, $0)?.rawValue), regionOf(s0, $0)] as [Any] } ?? NSNull() } })
for d in Diet.allCases { var x = s0; x.meals = [:]; x.profile.diet = d; let r = Rng(5); check("plan.\(d)", planWeek(x, DAY, { r() })) }
// ── days ──
let days = strs("days"); func sun(_ c: String) -> [Json] { days.map { let s = sunTimes($0, c); return ["rise": s.rise, "set": s.set] } }; check("sun", sun("kolkata")); check("sunDelhi", sun("delhi")); check("sunKochi", sun("kochi"))
check("bangla", days.enumerated().map { i, d -> Json in let b = bangla(d); return ["day": b.day, "month": b.month, "year": b.year, "name": ((gold["bangla"] as! [Json])[i]["name"]) ?? NSNull()] }); check("moon", days.map { let m = moonTonight($0); return ["phase": m.phase, "lit": m.lit] }, 1e-6); check("moonNames", days.map { moonName(moonTonight($0).phase) })
check("scenes", span("2026-01-01", 800).map(sceneFor)); check("special", span("2026-01-01", 800).map { j(special($0)) }); check("stories", span("2026-06-01", 120).map { storiesFor($0).map(\.key) })
func fest(_ f: Festival) -> Json { ["id": f.id, "date": f.date, "name": f.name, "note": j(f.note), "scene": j(f.scene), "holiday": f.holiday, "major": f.major, "moon": f.moon, "estimated": f.estimated, "food": f.food.isEmpty ? NSNull() : f.food] }
for y in [2024, 2025, 2026, 2027, 2028, 2030, 2033] { check("fest.\(y)", festivalsIn(y).map(fest)) }; check("upcoming", upcoming(DAY, 9).map(fest)); check("upcomingMajor", upcoming(DAY, 9, majorOnly: true).map(fest)); check("tods", [300, 380, 700, 1000, 1100, 1250].map { todAt(DAY, $0, "kolkata") })
check("planned", [600, 1300].flatMap { mi in (storiesFor(DAY) + [momentBy("sunset")].compactMap { $0 }).map { m -> Json in let p = planned(m, DAY, mi, "kolkata"); return ["id": p.id, "title": p.title, "date": p.date, "start": j(p.start), "end": j(p.end)] } })
check("fmt", days.prefix(60).map { d in [fmtLong(d), fmtShort(d), fmtFull(d), fmtMonth(d), weekStart(d), dow(d), relDay(d, DAY), relLow(d, DAY), addMonths(d, 5), addMonths(d, -14), daysInMonth(d), diffDays(d, DAY)] as [Any] }); check("times", [0, 5, 59, 60, 720, 725, 779, 1439, 1440].map { fmtTime($0) }); check("durs", [0, 0.5, 1, 45, 60, 61, 125, 600].map { fmtDur($0) }); check("rel", [-9, -7, -2, -1, 0, 1, 2, 6, 7, 40].map { [relDay(addDays(DAY, $0), DAY), relLow(addDays(DAY, $0), DAY)] })
let amounts: [Double] = input("amounts"); check("inr", amounts.map(inr)); check("inrShort", amounts.map(inrShort)); check("fy", days.map { fyLabel(fyOf($0)) })
// ── the planner itself ──
func str(_ s: Streak) -> Json { ["n": s.n, "unit": s.unit] }
func bal(_ b: [Balance]) -> [Json] { b.map { ["id": $0.area.id.rawValue, "name": $0.area.name, "hue": $0.area.hue, "pct": $0.pct, "any": $0.any] } }
func due(_ d: Due) -> Json { ["kind": d.kind.rawValue, "id": d.id, "name": d.name, "amount": d.amount, "date": d.date, "paid": d.paid, "cat": d.cat] }
for (k, day) in [("a", DAY), ("b", "2027-03-01"), ("c", "2026-08-13")] { let s = sample(day, "Asha"); check("sample.\(k)", s)
  let some = span(addDays(day, -280), 300), months = [0, -1, -2, 1, 5].map { ym(addMonths(ym(day) + "-01", $0)) }
  check("rate.\(k)", some.map { j(dayRate(s, $0)) }); check("streaks.\(k)", s.habits.map { str(streak(s, $0, day)) }); check("streak.\(k)", overallStreak(s, day)); check("xp.\(k)", xpByDay(s)); check("total.\(k)", totalXp(s)); check("balance.\(k)", bal(balance(s, day))); check("book.\(k)", currentBook(s)?.id); check("events.\(k)", (some + span(day, 60)).map { eventsOn(s, $0).map(\.id) }); check("dues.\(k)", months.map { duesIn(s, $0).map(due) })
  check("money.\(k)", months.map { [monthIn(s, $0), monthOut(s, $0), byCat(s, $0)] as [Any] }); let e = emiLeft(s.emis[0], day); check("emi.\(k)", ["left": e.left, "amount": e.amount, "ends": e.ends, "gone": e.gone] as Json); check("strength.\(k)", s.topics.map { strength($0, day) }); check("goals.\(k)", s.goals.map(goalPct)); check("focus.\(k)", some.map { focusMinutes(s, $0) })
  check("standup.\(k)", standupText(s, day)); check("week.\(k)", [0, -7, -14].map { weekText(s, weekStart(addDays(day, $0))) }); check("meet.\(k)", s.meetings.map { meetingText(s, $0) }); check("shipped.\(k)", shipped(s).map(\.id)); check("recent.\(k)", [byRecent(s.recipes).map(\.id), kitchenLog(s.recipes).map(\.m.id)])
  var o = s; o.settings.offDays = [5, 6]; o.off = [addDays(day, -2): true, addDays(day, -8): false, day: true]; check("off.\(k)", [some.map { isOff(o, $0) }, some.map { j(dayRate(o, $0)) }, o.habits.map { str(streak(o, $0, day)) }, overallStreak(o, day), bal(balance(o, day)), nextOn(o, day), o.tasks.filter { pickedFor(o, $0, nextOn(o, day)) }.map(\.id)] as [Any]) }
check("levels", [0, 49, 50, 64, 65, 500, 2000, 9999, 20000].map { let l = levelOf($0); return ["n": l.n, "base": l.base, "next": l.next, "stage": l.stage, "nextStage": j(l.nextStage), "t": l.t] as Json }); check("review", s0.topics.flatMap { t in [Recall.again, .good, .easy].map { h -> Json in let r = review(t, h, DAY); return ["stage": r.stage, "last": j(r.last), "next": j(r.next)] } })
check("rows", [[4, 4, 4], [8, 8, 4], [4, 8, 8, 4], [12, 4], [8, 12, 4, 4], [4], [8], [4, 4], [8, 4, 4, 4, 4, 12], [4, 8, 4], [4, 4, 4, 4]].map { rowsOf($0) { $0 }.flatMap { $0.map { [$0.w, $0.span] } } })
// ── changing it ──
var p = s0; func step(_ k: String, _ keys: [String], _ f: (inout Planner) -> Void) { f(&p); let all = plain(p) as! Json; check("do." + k, all.filter { keys.contains($0.key) }) }
func h(_ id: String) -> Habit { p.habits.by(id)! }
step("water", ["water"]) { $0.setWater(DAY, 7.6); $0.setWater("2026-12-27", 0); $0.setWater("2026-12-26", 99) }; step("sleep", ["sleep"]) { $0.setSleep(DAY, bed: 1410); $0.setSleep("2026-12-20", hours: 9.25) }
step("bump", ["habitLog", "water", "reading", "books"]) { p in for x in ["h-water", "h-read", "h-stretch", "h-focus", "h-friends", "h-workout", "h-walk", "h-journal"] { let h = p.habits.by(x)!; p.bumpHabit(h, DAY); if x != "h-walk" { p.bumpHabit(h, "2026-12-25") }; p.bumpHabit(h, "2026-12-24", -1) } }
step("offdays", ["off", "settings"]) { $0.setOff("2026-12-30", true); $0.setOffDays([5, 6], DAY); $0.setOff("2027-01-02", false) }; step("read", ["books", "reading"]) { $0.readTo($0.books[0].id, 999, DAY); $0.readTo($0.books[1].id, 100, DAY); $0.readTo($0.books[14].id, 12, DAY); $0.readTo($0.books[4].id, 100, DAY) }
step("task", ["tasks"]) { $0.toggleTask($0.tasks[0].id, DAY); $0.toggleTask($0.tasks[8].id, DAY) }; step("topic", ["topics"]) { $0.reviewTopic($0.topics[0].id, .good, DAY); $0.reviewTopic($0.topics[1].id, .again, DAY) }; step("pot", ["pots"]) { $0.putInPot("pot-1", 500.255); $0.putInPot("pot-2", -1e9) }
step("unpay", ["bills", "sips", "txns"]) { let d = duesIn($0, "2026-12").first { $0.id == "b-1" }!; $0.togglePaid(d, "2026-12", DAY); $0.deleteTxn($0.txns.first { $0.src == "sip:sip-1" }!.id) }
asked.insert("in.files"); check("files", (gold["in.files"] as! [Any]).map { plain(try! readPlanner(JSONSerialization.data(withJSONObject: $0))) })
// ── calendars, commits, Pulsar, Claude ──
let cals: [Cal] = input("cals"), raw: [RawEv] = input("raw"); check("gcal", toEvents(raw, cals, ["c1": .work, "c2": .home])); check("sides", (cals + [Cal(id: "", name: "Birthdays", account: "iCloud"), Cal(id: "", name: "a@proton.me", account: "")]).map { sideOf($0).rawValue })
let words: [[String]] = input("words"); check("alike", words.map { alike($0[0], $0[1]) }); check("wordsOf", words.map { wordsOf($0[0]) }); check("branches", s0.tasks.map { [taskCode($0), branchFor($0)] }); check("bn", strs("bn").map(branchName))
let hub: [RepoWork] = input("hub"), local: [LocalWork] = input("local"), sc = try readPlanner(JSONSerialization.data(withJSONObject: gold["in.sc"]!)); asked.insert("in.sc"); let joined = joinWork(hub, local); check("joined", joined)
func unit(_ u: Piece) -> Json { ["code": plain(u.code), "names": u.names, "text": u.text, "made": u.made, "log": plain(u.log)] }; check("units", joined.flatMap(unitsOf).map(unit))
func matched(_ m: Matched) -> Json { ["filed": plain(m.filed), "loose": plain(m.loose)] }; let mt = matchCode(sc, joined, DAY); check("match", matched(mt)); check("worth", worth(sc, mt.filed)); var after = sc; after.putFiled(mt.filed); check("filed", after.tasks); let m2 = matchCode(after, joined, DAY); check("match2", matched(m2)); check("worth2", worth(after, m2.filed)); check("unpushed", unpushed(after)); check("landed", landed(after).map(\.id))
let code = after.tasks.flatMap { $0.code ?? [] }; check("own", code.map { [ownCommits(after, $0), waitingSaid($0), codeName($0)] as [Any] }); check("allLines", code.map { allLines(after, $0) })
var two = after; let c0 = two.tasks.first { $0.code?.contains { $0.id.hasPrefix("pr:") } == true }!.code![0], li = allLines(two, c0); two.setTasks(c0, [two.tasks[0].id, two.tasks[1].id], Dictionary(li.enumerated().map { ($1.sha, [two.tasks[$0 % 2].id]) }, uniquingKeysWith: { $1 }), li); check("setTasks", [plain(two.tasks), two.codeOff]); check("match3", matched(matchCode(two, joined, DAY)))
two.takeOff(c0.id, two.tasks[1].id); two.follow(local); two.setStatus(two.tasks[2].id, .review, DAY); two.setStatus(two.tasks[3].id, .done, DAY); two.setStatus(two.tasks[0].id, .todo, DAY); check("moved", [plain(two.tasks), two.codeOff])
func repo(_ r: String) -> Repo { Repo(repo: r, name: String(r.dropFirst(2)), about: "", url: "", at: "", stars: 0, lang: "", color: "") }; check("guess", repoGuess(sc.projects[0], ["o/voice-agent", "o/voiceagent-web", "o/x"].map(repo)))
asked.insert("in.pull"); let pj = gold["in.pull"] as! Json, box = toInbox(Pull(projects: [PulsarProject(key: "ACM", name: "Acme", aliases: [])], open: pj["open"] as! [String], tasks: pj["tasks"] as! [Json], meetings: pj["meetings"] as! [Json], others: (pj["others"] as! [Json]).map { ($0["meeting"] as! String, $0["who"] as! String, $0["text"] as! String) }), me: "u1", at: DAY); check("box", box)
var br = s0; br.bringTasks(box.items, DAY, hue: { _ in 0 }); br.bringMeetings(box.meetings!, box, hue: { _ in 0 })
check("brought", [br.projects.dropFirst(4).map { p in var x = p; x.id = ""; return plain(x) }, br.tasks.dropFirst(s0.tasks.count).map { t in var x = t; x.id = ""; x.projectId = ""; x.meetingId = t.meetingId != nil ? "m" : ""; return plain(x) }, br.meetings.dropFirst(2).map { m -> Any in var x = plain(m) as! Json; x["id"] = ""; x["projectId"] = ""; x["updatedAt"] = 0; x["decisions"] = m.decisions.map(\.text); x["questions"] = m.questions.map(\.text); x["others"] = m.others.map { [$0.who, $0.text] }; return x }] as [Any])
var b2 = box; b2.open = ["ACM-T2"]; check("gone", finishedThere(br, b2).map { j($0.ref) }); let people: [Person] = input("people"); check("who", [["Asha"], ["Asha", "dev"], ["konar asha"], ["Nobody"], ["", "Asha R", "Rao"]].map { n in j((n.count == 1 ? whoAmI(people, n[0]) : n.count == 2 ? whoAmI(people, n[0], n[1]) : whoAmI(people, n[0], n[1], n[2]))?.id) })
check("tools", TOOLS.map(\.schema)); check("about", ABOUT); check("fixAll", FIX()); check("fixSome", FIX("DL-1, DL-2")); check("brief", s0.tasks.map { brief(s0, $0) })
final class TestEnv: ToolEnv { var s: Planner, n = 0; init(_ s: Planner) { self.s = s }
  static func ln(_ i: Int, _ t: String, _ b: String = "") -> Line { let sha = String(repeating: "a", count: 40 - String(i).count) + String(i), d = addDays(DAY, -(i % 5)); return Line(sha: sha, title: t, body: b, at: "\(d)T\(p2(i % 20)):00:00Z", url: i % 2 == 1 ? "https://github.com/o/voice/commit/" + sha : "") }
  struct G: RepoHere { init(branch: String, pushed: Bool) { self.branch = branch; self.pushed = pushed }; var root = "/r", repo = "o/dash", web = "https://github.com/o/dash", branch: String, main = "main", pushed: Bool; var l: [Line] = [TestEnv.ln(11, "Paid count now matches"), TestEnv.ln(12, "City filter keeps the choice", "body")]; func log(_ r: [String]) async throws -> [Line] { r[0] == "HEAD" ? [l[0]] : l }; func ahead() async throws -> [Line] { l } }
  func planner() -> Planner? { s }; func drop(_ c: Change) throws { s.apply(readChange(try JSONEncoder().encode(c))!, DAY) }; func git(_ f: String?) async throws -> RepoHere? { f == "/none" ? nil : G(branch: f == "/main" ? "main" : "fixes", pushed: f == "/up") }; func today() -> ISO { DAY }; func now() -> Int { ms(parseStamp("2026-12-28T08:50:00Z")!) }; func uid() -> String { n += 1; return "new\(n)" } }
asked.insert("in.calls"); let env = TestEnv(sc); var said: [String] = []; for c in gold["in.calls"] as! [[Any]] { said.append(try await callTool(c[0] as! String, c[1] as! Json, env).text) }; check("calls", said); check("callsTasks", env.s.tasks); check("callsOff", env.s.codeOff)
if only.isEmpty || only == "database" { let t = Date(), bad = try databaseChecks(); failed += bad; if bad.isEmpty { passed += 1 }; print("database checks took \(Int(Date().timeIntervalSince(t) * 1000)) ms") }
if only.isEmpty || only == "links" { let bad = try await linkChecks(); failed += bad; if bad.isEmpty { passed += 1 } }
if only.isEmpty || only == "plan" { let bad = planChecks(); failed += bad; if bad.isEmpty { passed += 1 } }
if only.isEmpty || only == "home" { let bad = homeChecks(); failed += bad; if bad.isEmpty { passed += 1 } }
if only.isEmpty || only == "pages" { let bad = pageChecks(); failed += bad; if bad.isEmpty { passed += 1 } }
for k in gold.keys.sorted() where !asked.contains(k) { failed.append("\(k): never asked") }
if !renewed.isEmpty { try JSONSerialization.data(withJSONObject: gold.merging(renewed) { $1 }, options: [.sortedKeys, .withoutEscapingSlashes]).write(to: URL(fileURLWithPath: CommandLine.arguments[1])); print("renewed \(renewed.count)") }
print("\(passed) the same, \(failed.count) different"); for f in failed { print("✗ " + f) }; exit(failed.isEmpty ? 0 : 1)
