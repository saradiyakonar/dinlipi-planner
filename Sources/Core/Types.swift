import Foundation
/// A day, as 2026-12-28.
typealias ISO = String
/// What a word becomes when the file has one this version doesn't know.
protocol Fallback: Codable { static var fallback: Self { get } }
enum Area: String, Fallback, CaseIterable { case body, mind, work, study, home, people; static let fallback = Area.body }
enum Repeat: String, Fallback, CaseIterable { case none, daily, weekdays, weekly, monthly, yearly; static let fallback = Repeat.none }
enum Diet: String, Fallback, CaseIterable { case veg, egg, nonveg; static let fallback = Diet.nonveg }
enum Slot: String, Fallback, CaseIterable, CodingKeyRepresentable { case breakfast, lunch, chai, dinner; static let fallback = Slot.lunch }
enum HabitKind: String, Fallback { case check, count, timer; static let fallback = HabitKind.check }
enum HabitLink: String, Codable { case water, sleep, reading, focus, journal }
enum TaskKind: String, Codable, CaseIterable { case build, bug, change, test, demo, research }
enum Status: String, Codable, CaseIterable { case todo, doing, review, stuck, done }
enum CodeKind: String, Fallback { case pr, branch, commit; static let fallback = CodeKind.commit }
enum PrState: String, Codable { case draft, open, merged, closed }
enum BookStatus: String, Fallback { case want, reading, finished; static let fallback = BookStatus.want }
enum Mode: String, Fallback, CaseIterable { case upi, cash, card, bank; static let fallback = Mode.upi }
enum Flow: String, Fallback { case out, `in`; static let fallback = Flow.out }
enum SessionKind: String, Fallback { case work, study, read, habit; static let fallback = SessionKind.work }
enum FoodKind: String, Codable, CaseIterable { case rice, bread, dal, veg, fish, meat, fry, side, breakfast, snack, quick, sweet, drink }
enum Side: String, Codable { case work, home }

struct Schedule: Codable, Equatable { var type: String; var days: [Int]? = nil; var times: Int? = nil
  static func on(_ d: [Int]) -> Schedule { .init(type: "days", days: d) }
  static func weekly(_ n: Int) -> Schedule { .init(type: "weekly", times: n) }
  var isWeekly: Bool { type == "weekly" }; var onDays: [Int] { days ?? [] }; var perWeek: Int { times ?? 1 } }
struct Habit: Codable, Equatable, Identifiable { var id: String; var name: String; var icon: String; var hue: Double; var kind: HabitKind; var target: Double; var unit: String; var step: Double; var schedule: Schedule; var area: Area; var createdAt: ISO; var archived: Bool? = nil; var link: HabitLink? = nil }
struct Journal: Codable, Equatable { var mood: Int? = nil; var energy: Double? = nil; var good: [String] = ["", "", ""]; var text: String = "" }
struct Sleep: Codable, Equatable { var hours: Double; var bed: Int? = nil }
/// Where an event from the Mac's calendar lives, and what may be done with it. `tidied` means the note shown is shorter than the real one, so it mustn't be written back.
struct Out: Codable, Equatable { var key: String; var cal: String; var calName: String; var day: ISO; var at: Int? = nil; var canEdit: Bool; var people: Int; var `where`: String? = nil; var link: String? = nil; var repeats: Bool? = nil; var tidied: Bool? = nil }
/// `out` is only on events that live in another calendar. They're never saved in the planner.
struct Ev: Codable, Equatable, Identifiable { var id: String; var title: String; var date: ISO; var start: Int? = nil; var end: Int? = nil; var area: Area; var `repeat`: Repeat = .none; var until: ISO? = nil; var skip: [ISO]? = nil; var note: String = ""; var countdown: Bool? = nil; var out: Out? = nil }
/// One commit. `sure` means someone said it's for this task, rather than it just being on the same branch.
struct Line: Codable, Equatable { var sha: String; var title: String; var body: String? = nil; var at: String; var url: String? = nil; var sure: Bool? = nil }
/// A pull request, a branch without one yet, or a lone commit, filed under a task. `how` says what made it match.
struct Code: Codable, Equatable, Identifiable { var id: String; var kind: CodeKind; var repo: String; var branch: String? = nil; var n: Int? = nil; var title: String; var url: String; var state: PrState? = nil; var at: String; var commits: Int? = nil; var how: String = "hand"; var log: [Line]? = nil }
struct Tick: Codable, Equatable, Identifiable { var id: String; var text: String; var done: Bool }
struct Owed: Codable, Equatable, Identifiable { var id: String; var text: String; var done: Bool; var who: String }
struct Update: Codable, Equatable, Identifiable { var id: String; var at: Int; var text: String }
struct Todo: Codable, Equatable, Identifiable { var id: String; var title: String; var priority: Int = 2; var done: Bool = false; var doneAt: ISO? = nil; var due: ISO? = nil; var projectId: String? = nil; var note: String = ""; var createdAt: ISO; var order: Double = 0; var focus: ISO? = nil; var status: Status? = nil; var kind: TaskKind? = nil; var waiting: String? = nil; var steps: [Tick]? = nil; var updates: [Update]? = nil; var links: [String]? = nil; var meetingId: String? = nil; var from: String? = nil; var ref: String? = nil; var shipNote: String? = nil; var code: [Code]? = nil; var pr: Int? = nil; /** About how long it takes, in minutes. */ var mins: Int? = nil }
/// Notes from a call. My own action items are tasks that carry this id; other people's are kept in `others`.
struct Meeting: Codable, Equatable, Identifiable { var id: String; var title: String = ""; var date: ISO; var start: Int? = nil; var projectId: String? = nil; var people: String = ""; var notes: String = ""; var decisions: [Tick] = []; var questions: [Tick] = []; var others: [Owed] = []; var updatedAt: Int = 0; var ref: String? = nil; var link: String? = nil }
struct Project: Codable, Equatable, Identifiable { var id: String; var name: String; var hue: Double; var about: String? = nil; var personal: Bool? = nil; var repos: [String]? = nil; var key: String? = nil }
struct Subject: Codable, Equatable, Identifiable { var id: String; var name: String; var hue: Double; var weekly: Double }
struct Topic: Codable, Equatable, Identifiable { var id: String; var subjectId: String; var name: String; var stage: Int; var next: ISO? = nil; var last: ISO? = nil }
struct Exam: Codable, Equatable, Identifiable { var id: String; var name: String; var date: ISO; var subjectId: String? = nil }
struct Session: Codable, Equatable, Identifiable { var id: String; var kind: SessionKind; var refId: String? = nil; var label: String; var date: ISO; var at: Int; var minutes: Double }
/// One thing on a plate. `id` points at a food; without one it's just what you typed.
struct Part: Codable, Equatable { var name: String; var id: String? = nil }
struct Meal: Codable, Equatable { var name: String; var dishId: String? = nil; var parts: [Part]? = nil; var eaten: Bool = false }
struct CustomDish: Codable, Equatable, Identifiable { var id: String; var name: String; var slots: [Slot]; var diet: Diet; var items: [String]; var kind: FoodKind? = nil }
struct Extra: Codable, Equatable, Identifiable { var id: String; var name: String; var group: String }
struct Bazaar: Codable, Equatable { var done: [String] = []; var hidden: [String] = []; var extra: [Extra] = [] }
struct Txn: Codable, Equatable, Identifiable { var id: String; var amount: Double; var type: Flow; var cat: String; var mode: Mode; var note: String; var date: ISO; var src: String? = nil }
struct Bill: Codable, Equatable, Identifiable { var id: String; var name: String; var amount: Double; var day: Int; var cat: String; var paid: [String: String] = [:] }
struct Sip: Codable, Equatable, Identifiable { var id: String; var name: String; var amount: Double; var day: Int; var start: ISO; var paid: [String: String] = [:] }
struct Emi: Codable, Equatable, Identifiable { var id: String; var name: String; var amount: Double; var day: Int; var start: ISO; var months: Int; var paid: [String: String] = [:] }
struct Pot: Codable, Equatable, Identifiable { var id: String; var name: String; var target: Double; var saved: Double; var by: ISO? = nil; var hue: Double }
/// `cover` is an Open Library cover number. 0 means the drawn one was chosen, and nothing means it hasn't been looked up.
struct Book: Codable, Equatable, Identifiable { var id: String; var title: String; var author: String; var lang: String; var pages: Int; var page: Int = 0; var status: BookStatus; var startedAt: ISO? = nil; var finishedAt: ISO? = nil; var rating: Int? = nil; var note: String = ""; var hue: Double; var design: Int; var addedAt: ISO; var cover: Int? = nil }
struct Quote: Codable, Equatable, Identifiable { var id: String; var text: String; var bookId: String? = nil; var source: String; var page: Int? = nil; var addedAt: ISO }
struct Step: Codable, Equatable, Identifiable { var id: String; var title: String; var done: Bool; var doneAt: ISO? = nil }
struct Goal: Codable, Equatable, Identifiable { var id: String; var title: String; var why: String; var area: Area; var by: ISO? = nil; var hue: Double; var steps: [Step]; var createdAt: ISO; var doneAt: ISO? = nil }
struct Note: Codable, Equatable, Identifiable { var id: String; var title: String; var body: String; var hue: Double; var area: Area; var pinned: Bool; var updatedAt: Int }
/// An everyday moment from Stories that really happened.
struct Memory: Codable, Equatable, Identifiable { var id: String; var key: String; var date: ISO; var note: String }
/// A kept picture, stored as its own file. x and y say which part shows when it's cropped.
struct Photo: Codable, Equatable, Identifiable { var id: String; var x: Double = 50; var y: Double = 50; var by: String? = nil; var page: String? = nil }
struct Made: Codable, Equatable, Identifiable { var id: String; var date: ISO; var note: String }
struct Recipe: Codable, Equatable, Identifiable { var id: String; var name: String; var card: Photo? = nil; var cover: Photo? = nil; var mins: Int? = nil; var serves: Int? = nil; var items: [String]; var steps: [String]; var from: String; var note: String; var made: [Made]; var hue: Double; var addedAt: ISO }
struct Pic: Codable, Equatable, Identifiable { var id: String; var src: String; var caption: String }
struct Notify: Codable, Equatable { var events = true; var water = false; var bills = true; var plan: Bool? = nil }
/// Whether Claude may help, and whether it plans each morning without being asked. Nothing set means yes.
struct Helper: Codable, Equatable, BlankOK { var off: Bool? = nil; var wait: Bool? = nil }
struct Account: Codable, Equatable { var login: String; var how: String; /** Which name in the ssh config to go through. */ var host: String? = nil }
struct PulsarLink: Codable, Equatable { var how: String; var id: String; var name: String }
struct CalLink: Codable, Equatable { var cals: [String: Side] }
/// What's connected. Keys are never kept here, so they can't end up in a backup.
struct Links: Codable, Equatable { var work: Account? = nil; var mine: Account? = nil; var pulsar: PulsarLink? = nil; var calendar: CalLink? = nil; var folders: [String]? = nil }
struct Prefs: Codable, Equatable { var scene = "auto"; var sceneDay: ISO? = nil; var tod = "auto"; var appearance = "auto"; var motion = "auto"; var city = "kolkata"; var offDays: [Int] = []; var bookCovers = true; var notify = Notify(); var sidebarOpen = false; var hidden: [String] = []; var today: [String] = TODAY; var links = Links(); /** Which arrangement of Today this planner has been brought up to. */ var layout: Int? = nil; /** The minute the evening look back arrives, or 0 for never. Eight, until it’s changed. */ var evening: Int? = nil; var helper: Helper? = nil; var style: Style? = nil; /** The order of the pages, and the one it opens on. */ var order: [String]? = nil; var start: String? = nil; /** Whether the shortcut that works from any app is off. */ var stayHere: Bool? = nil; /** Cards on Today that have been given a size. */ var sizes: [String: CardSize]? = nil }
/// How the app is dressed. Nothing set means the look it came with: colours from the day's picture.
/// How big a card on Today has been made: how wide out of twelve, and how tall. Whatever isn't set stays as it comes.
struct CardSize: Codable, Equatable, BlankOK { var span: Int? = nil; var h: Double? = nil }
struct Style: Codable, Equatable, BlankOK { var theme: String? = nil; var hue: Double? = nil; var letters: String? = nil; var corners: String? = nil; var picture: String? = nil; var black: Bool? = nil }
struct Profile: Codable, Equatable { var name = ""; var diet = Diet.nonveg; var waterGoal: Double = 8; var sleepGoal: Double = 8; var bookGoal: Int = 24; var budget: Double = 0; /** What they've said about themselves, for planning around. */ var me: Me? = nil; var onboarded = false; var sample = false }
typealias DayMeals = [Slot: Meal]

struct Planner: Codable, Equatable {
  var version = 1; var profile = Profile(); var settings = Prefs()
  var habits: [Habit] = []; var habitLog: [ISO: [String: Double]] = [:]
  /// Days marked by hand: true is a day off, false is a usual day off that isn't one this time.
  var off: [ISO: Bool] = [:]
  var water: [ISO: Double] = [:]; var sleep: [ISO: Sleep] = [:]; var journal: [ISO: Journal] = [:]
  /// How each day was meant to go.
  var plans: [ISO: DayPlan] = [:]
  var events: [Ev] = []; var tasks: [Todo] = []; var projects: [Project] = []; var meetings: [Meeting] = []; var inboxDone: [String: Bool] = [:]
  /// Pull requests and commits put away, or taken off a task (task|id).
  var codeOff: [String: Bool] = [:]
  var subjects: [Subject] = []; var topics: [Topic] = []; var exams: [Exam] = []; var sessions: [Session] = []
  var meals: [ISO: DayMeals] = [:]; var dishes: [CustomDish] = []; var bazaar: [ISO: Bazaar] = [:]
  var txns: [Txn] = []; var budgets: [String: Double] = [:]; var bills: [Bill] = []; var sips: [Sip] = []; var emis: [Emi] = []; var pots: [Pot] = []
  var books: [Book] = []; var quotes: [Quote] = []; var reading: [ISO: Double] = [:]
  var goals: [Goal] = []; var notes: [Note] = []; /** Long notes on topics and tasks, and the pages inside them. */ var pages: [NotePage] = []; var board: [Pic] = []; var recipes: [Recipe] = []; /** Chores and plants, and what's in the kitchen. */ var cares: [Care] = []; var pantry: [Stock] = []; /** Dates to remember, and lists to tick through. */ var marks: [Remind] = []; var lists: [Ticks] = []; var moments: [Memory] = []; var storySeen: [ISO: [String]] = [:]; var seenLevel = 1
  /// Goes up with every change, so worked-out numbers know when they're old. Never saved.
  var rev = 0
  enum CodingKeys: String, CodingKey, CaseIterable { case version, profile, settings, habits, habitLog, off, water, sleep, journal, plans, events, tasks, projects, meetings, inboxDone, codeOff, subjects, topics, exams, sessions, meals, dishes, bazaar, txns, budgets, bills, sips, emis, pots, books, quotes, reading, goals, notes, pages, board, recipes, cares, pantry, marks, lists, moments, storySeen, seenLevel }
}

// ── Reading files kindly: a missing or odd value becomes a plain one instead of losing the whole planner ──
private struct Maybe<T: Decodable>: Decodable { let v: T?; init(from d: Decoder) throws { v = try? T(from: d) } }
extension KeyedDecodingContainer {
  private func one<T: Decodable>(_ t: T.Type, _ k: Key) -> T? { guard contains(k), let d = try? superDecoder(forKey: k) else { return nil }; return try? d.singleValueContainer().decode(T.self) }
  private func number(_ k: Key) -> Double? { one(Double.self, k) }
  func decode(_ t: String.Type, forKey k: Key) throws -> String { one(String.self, k) ?? "" }
  func decode(_ t: Bool.Type, forKey k: Key) throws -> Bool { one(Bool.self, k) ?? false }
  func decode(_ t: Double.Type, forKey k: Key) throws -> Double { number(k) ?? 0 }
  func decode(_ t: Int.Type, forKey k: Key) throws -> Int { number(k).map(jsRound) ?? 0 }
  func decodeIfPresent(_ t: String.Type, forKey k: Key) throws -> String? { one(String.self, k) }
  func decodeIfPresent(_ t: Bool.Type, forKey k: Key) throws -> Bool? { one(Bool.self, k) }
  func decodeIfPresent(_ t: Double.Type, forKey k: Key) throws -> Double? { number(k) }
  func decodeIfPresent(_ t: Int.Type, forKey k: Key) throws -> Int? { number(k).map(jsRound) }
  func decode<T: Fallback>(_ t: T.Type, forKey k: Key) throws -> T { one(T.self, k) ?? T.fallback }
  func decode<T: Decodable>(_ t: [T].Type, forKey k: Key) throws -> [T] { one([Maybe<T>].self, k)?.compactMap(\.v) ?? [] }
  func decodeIfPresent<T: Decodable>(_ t: [T].Type, forKey k: Key) throws -> [T]? { one([Maybe<T>].self, k)?.compactMap(\.v) }
  func decode<V: Decodable>(_ t: [String: V].Type, forKey k: Key) throws -> [String: V] { one([String: Maybe<V>].self, k)?.compactMapValues(\.v) ?? [:] }
  func decodeIfPresent<T: Decodable>(_ t: T.Type, forKey k: Key) throws -> T? { one(T.self, k) }
  func decode<T: Decodable & BlankOK>(_ t: T.Type, forKey k: Key) throws -> T { try one(T.self, k) ?? JSONDecoder().decode(T.self, from: Data("{}".utf8)) }
}
/// Parts of a bigger thing that start out blank when the file doesn't have them.
protocol BlankOK {}
extension Schedule: BlankOK {}
extension Code: BlankOK {}
extension Out: BlankOK {}
extension Array where Element: Identifiable, Element.ID == String {
  func by(_ id: String?) -> Element? { id == nil ? nil : first { $0.id == id } }
  /// Changes one entry in place. Nothing happens when it's gone.
  @discardableResult mutating func edit(_ id: String?, _ f: (inout Element) -> Void) -> Bool { guard let i = firstIndex(where: { $0.id == id }) else { return false }; f(&self[i]); return true }
  mutating func drop(_ id: String) { removeAll { $0.id == id } }
}
