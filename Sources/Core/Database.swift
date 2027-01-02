import Foundation
import SQLite3
// The planner lives in one SQLite file, planner.sqlite. Every kind of thing has its own table with real columns, and a save writes only the rows that changed.
enum Cell: Equatable { case none, int(Int64), real(Double), text(String) }
struct SqlError: Error, CustomStringConvertible { let code: Int32, description: String }
private let COPY = unsafeBitCast(-1, to: sqlite3_destructor_type.self)
/// A thin, safe hold on one SQLite file.
final class Sql {
  private var db: OpaquePointer?, kept: [String: OpaquePointer] = [:]
  init(_ path: String, readOnly: Bool = false) throws {
    let r = sqlite3_open_v2(path, &db, (readOnly ? SQLITE_OPEN_READONLY : SQLITE_OPEN_READWRITE | SQLITE_OPEN_CREATE) | SQLITE_OPEN_FULLMUTEX, nil); if r != SQLITE_OK { let e = err(r); sqlite3_close_v2(db); throw e }; sqlite3_busy_timeout(db, 5000)
  }
  deinit { close() }
  /// How many rows have been written since the file was opened.
  var written: Int { Int(sqlite3_total_changes(db)) }
  func close() { for s in kept.values { sqlite3_finalize(s) }; kept = [:]; if db != nil { sqlite3_close_v2(db); db = nil } }
  private func err(_ r: Int32) -> SqlError { SqlError(code: r, description: db.map { String(cString: sqlite3_errmsg($0)) } ?? "closed") }
  func exec(_ q: String) throws { let r = sqlite3_exec(db, q, nil, nil, nil); if r != SQLITE_OK { throw err(r) } }
  @discardableResult func run(_ q: String, _ a: [Cell] = []) throws -> [[Cell]] {
    let s: OpaquePointer; if let k = kept[q] { s = k } else { var p: OpaquePointer?; let r = sqlite3_prepare_v2(db, q, -1, &p, nil); guard r == SQLITE_OK, let p else { throw err(r) }; kept[q] = p; s = p }
    defer { sqlite3_reset(s); sqlite3_clear_bindings(s) }
    for (i, v) in a.enumerated() { let n = Int32(i + 1); switch v { case .none: sqlite3_bind_null(s, n); case .int(let x): sqlite3_bind_int64(s, n, x); case .real(let x): sqlite3_bind_double(s, n, x); case .text(let x): sqlite3_bind_text(s, n, x, Int32(x.utf8.count), COPY) } }
    var out: [[Cell]] = []; while true { let r = sqlite3_step(s); if r == SQLITE_DONE { return out }; if r != SQLITE_ROW { throw err(r) }
      out.append((0..<sqlite3_column_count(s)).map { i in switch sqlite3_column_type(s, i) { case SQLITE_NULL: return .none; case SQLITE_INTEGER: return .int(sqlite3_column_int64(s, i)); case SQLITE_FLOAT: return .real(sqlite3_column_double(s, i)); default: return .text(sqlite3_column_text(s, i).map { String(cString: $0) } ?? "") } }) }
  }
  /// All of it happens, or none of it does.
  func all<T>(_ f: () throws -> T) throws -> T { try exec("BEGIN IMMEDIATE"); do { let v = try f(); try exec("COMMIT"); return v } catch { try? exec("ROLLBACK"); throw error } }
}
// ── What the columns are, read off the types themselves ──
enum ColKind { case int, real, bool, text, json; var sql: String { self == .int || self == .bool ? "INTEGER" : self == .real ? "REAL" : "TEXT" } }
struct Col { let name: String, kind: ColKind }
private protocol Maybe { static var inside: Any.Type { get } }
extension Optional: Maybe { fileprivate static var inside: Any.Type { Wrapped.self } }
private func kindOf(_ t: Any.Type) -> ColKind { if let m = t as? Maybe.Type { return kindOf(m.inside) }; return t == Int.self ? .int : t == Double.self ? .real : t == Bool.self ? .bool : t == String.self || t is any RawRepresentable.Type ? .text : .json }
private func colsOf<T: Decodable>(_ t: T.Type) -> [Col] { let x = try! JSONDecoder().decode(T.self, from: Data("{}".utf8)); return Mirror(reflecting: x).children.map { Col(name: $0.label!, kind: kindOf(type(of: $0.value))) } }
private func q(_ s: String) -> String { "\"\(s)\"" }
private func jsonText(_ x: Any) -> String { (try? JSONSerialization.data(withJSONObject: x, options: [.fragmentsAllowed, .withoutEscapingSlashes, .sortedKeys])).map { String(decoding: $0, as: UTF8.self) } ?? "null" }
private func jsonOf(_ s: String) -> Any? { try? JSONSerialization.jsonObject(with: Data(s.utf8), options: .fragmentsAllowed) }
private func cells<T: Encodable>(_ x: T, _ c: [Col]) -> [Cell] {
  let o = (try? JSONSerialization.jsonObject(with: JSONEncoder().encode(x))) as? Json ?? [:]
  return c.map { k in guard let v = o[k.name], !(v is NSNull) else { return .none }; switch k.kind { case .int, .bool: return .int((v as! NSNumber).int64Value); case .real: return .real((v as! NSNumber).doubleValue); case .text: return .text(v as! String); case .json: return .text(jsonText(v)) } }
}
private func thing<T: Decodable>(_ t: T.Type, _ r: ArraySlice<Cell>, _ c: [Col]) -> T? {
  var o: Json = [:]; for (k, v) in zip(c, r) { switch v { case .none: break; case .int(let n): o[k.name] = k.kind == .bool ? n != 0 : k.kind == .real ? Double(n) : Int(n) as Any; case .real(let n): o[k.name] = k.kind == .int ? Int(n) : n as Any; case .text(let s): if k.kind == .json { o[k.name] = jsonOf(s) } else { o[k.name] = s } } }
  return (try? JSONSerialization.data(withJSONObject: o)).flatMap { try? JSONDecoder().decode(T.self, from: $0) }
}
extension Cell { var str: String { if case .text(let s) = self { return s }; return "" }; var num: Double { switch self { case .int(let n): return Double(n); case .real(let n): return n; default: return 0 } } }
/// One table: how it's made, how it's read into a planner, and how a change is written.
private struct Table { let name: String, keys: [Col], cols: [Col]; let read: ([[Cell]], inout Planner) -> Void; let write: (Sql, Planner?, Planner) throws -> Void
  static func put(_ name: String, _ keys: [Col], _ cols: [Col]) -> String { let all = keys + cols; return "INSERT INTO \(q(name)) (\(all.map { q($0.name) }.joined(separator: ","))) VALUES (\(all.map { _ in "?" }.joined(separator: ","))) ON CONFLICT DO UPDATE SET \((cols.isEmpty ? keys : cols).map { "\(q($0.name))=excluded.\(q($0.name))" }.joined(separator: ","))" }
  static func cut(_ name: String, _ keys: [Col]) -> String { "DELETE FROM \(q(name)) WHERE \(keys.map { "\(q($0.name))=?" }.joined(separator: " AND "))" }
}
private final class Spots { var at: [String: Double] = [:] }
/// A list of things that each have an id. `pos` keeps them in order, with room to slip one in between.
private func list<T: Codable & Equatable & Identifiable>(_ name: String, _ at: WritableKeyPath<Planner, [T]>) -> Table where T.ID == String {
  let all = colsOf(T.self), id = Col(name: "id", kind: .text), cols = [Col(name: "pos", kind: .real)] + all.filter { $0.name != "id" }, put = Table.put(name, [id], cols), cut = Table.cut(name, [id]), spots = Spots()
  return Table(name: name, keys: [id], cols: cols, read: { rows, s in let l = rows.sorted { $0[1].num < $1[1].num }; spots.at = [:]; s[keyPath: at] = l.compactMap { r in var x: [Cell] = [r[0]]; x += r[2...]; guard let t = thing(T.self, x[...], [id] + cols.dropFirst()) else { return nil }; spots.at[t.id] = r[1].num; return t } }, write: { db, was, now in
    let a = was?[keyPath: at] ?? [], b = now[keyPath: at]; if was != nil && a == b { return }; let old = Dictionary(a.map { ($0.id, $0) }, uniquingKeysWith: { $1 }), here = Set(b.map(\.id)); if was == nil { try db.exec("DELETE FROM \(q(name))"); spots.at = [:] }
    for x in a where !here.contains(x.id) { try db.run(cut, [.text(x.id)]); spots.at[x.id] = nil }
    // Keep everyone's place unless the order itself changed.
    var pos: [String: Double] = [:], last = 0.0, steady = true; for (i, x) in b.enumerated() { if let p = spots.at[x.id] { if p <= last { steady = false; break }; last = p } else { let next = b[(i + 1)...].lazy.compactMap { spots.at[$0.id] }.first ?? last + 2; last += (next - last) / 2; if last >= next { steady = false; break } }; pos[x.id] = last }
    if !steady { for (i, x) in b.enumerated() { pos[x.id] = Double(i + 1) } }
    for x in b where old[x.id] != x || spots.at[x.id] != pos[x.id] { let v = cells(x, all.filter { $0.name != "id" }); try db.run(put, [.text(x.id), .real(pos[x.id]!)] + v) }; spots.at = pos })
}
/// Something kept by day, or by any other name.
private func book<V: Equatable>(_ name: String, _ key: String, _ cols: [Col], _ at: WritableKeyPath<Planner, [String: V]>, _ out: @escaping (V) -> [Cell], _ into: @escaping (ArraySlice<Cell>) -> V?) -> Table {
  let k = [Col(name: key, kind: .text)], put = Table.put(name, k, cols), cut = Table.cut(name, k)
  return Table(name: name, keys: k, cols: cols, read: { rows, s in for r in rows { if let v = into(r[1...]) { s[keyPath: at][r[0].str] = v } } }, write: { db, was, now in let a = was?[keyPath: at] ?? [:], b = now[keyPath: at]; if was != nil && a == b { return }; if was == nil { try db.exec("DELETE FROM \(q(name))") }
    for x in a.keys where b[x] == nil { try db.run(cut, [.text(x)]) }; for (x, v) in b where a[x] != v { try db.run(put, [.text(x)] + out(v)) } })
}
private func things<V: Codable & Equatable>(_ name: String, _ key: String, _ at: WritableKeyPath<Planner, [String: V]>) -> Table { let c = colsOf(V.self); return book(name, key, c, at, { cells($0, c) }, { thing(V.self, $0, c) }) }
/// Two names deep: habits done by day, meals by day and slot.
private func pairs<K: Hashable, V: Equatable>(_ name: String, _ a: String, _ b: String, _ cols: [Col], _ at: WritableKeyPath<Planner, [String: [K: V]]>, _ key: @escaping (K) -> String, _ back: @escaping (String) -> K?, _ out: @escaping (V) -> [Cell], _ into: @escaping (ArraySlice<Cell>) -> V?) -> Table {
  let k = [Col(name: a, kind: .text), Col(name: b, kind: .text)], put = Table.put(name, k, cols), cut = Table.cut(name, k)
  return Table(name: name, keys: k, cols: cols, read: { rows, s in for r in rows { if let y = back(r[1].str), let v = into(r[2...]) { s[keyPath: at][r[0].str, default: [:]][y] = v } } }, write: { db, was, now in let o = was?[keyPath: at] ?? [:], n = now[keyPath: at]; if was != nil && o == n { return }; if was == nil { try db.exec("DELETE FROM \(q(name))") }
    for (d, m) in o where n[d] != m { for x in m.keys where n[d]?[x] == nil { try db.run(cut, [.text(d), .text(key(x))]) } }; for (d, m) in n where o[d] != m { for (x, v) in m where o[d]?[x] != v { try db.run(put, [.text(d), .text(key(x))] + out(v)) } } })
}
/// Settings and the profile: one row for each choice.
private func choices<V: Codable & Equatable>(_ name: String, _ at: WritableKeyPath<Planner, V>) -> Table {
  let k = [Col(name: "name", kind: .text)], c = [Col(name: "value", kind: .json)], put = Table.put(name, k, c), cut = Table.cut(name, k); func dict(_ v: V) -> Json { (try? JSONSerialization.jsonObject(with: JSONEncoder().encode(v))) as? Json ?? [:] }
  return Table(name: name, keys: k, cols: c, read: { rows, s in var o = dict(s[keyPath: at]); for r in rows { o[r[0].str] = jsonOf(r[1].str) }; if let d = try? JSONSerialization.data(withJSONObject: o), let v = try? JSONDecoder().decode(V.self, from: d) { s[keyPath: at] = v } }, write: { db, was, now in if was != nil && was![keyPath: at] == now[keyPath: at] { return }; if was == nil { try db.exec("DELETE FROM \(q(name))") }; let a = was.map { dict($0[keyPath: at]) } ?? [:], b = dict(now[keyPath: at])
    for x in a.keys where b[x] == nil { try db.run(cut, [.text(x)]) }; for (x, v) in b { let t = jsonText(v); if a[x].map(jsonText) != t { try db.run(put, [.text(x), .text(t)]) } } })
}
private func number(_ name: String, _ key: String, _ col: String, _ at: WritableKeyPath<Planner, [String: Double]>) -> Table { book(name, key, [Col(name: col, kind: .real)], at, { [.real($0)] }, { $0.first?.num }) }
private func flag(_ name: String, _ key: String, _ col: String, _ at: WritableKeyPath<Planner, [String: Bool]>) -> Table { book(name, key, [Col(name: col, kind: .bool)], at, { [.int($0 ? 1 : 0)] }, { ($0.first?.num ?? 0) != 0 }) }
private func makeTables() -> [Table] { [
  choices("profile", \.profile), choices("settings", \.settings),
  list("habits", \.habits), pairs("habit_log", "day", "habit", [Col(name: "amount", kind: .real)], \.habitLog, { $0 }, { $0 }, { [.real($0)] }, { $0.first?.num }), number("water", "day", "glasses", \.water), things("sleep", "day", \.sleep), things("journal", "day", \.journal), number("reading", "day", "pages", \.reading), flag("days_off", "day", "off", \.off),
  things("plans", "day", \.plans), list("events", \.events), list("tasks", \.tasks), list("projects", \.projects), list("meetings", \.meetings), flag("code_off", "name", "off", \.codeOff), flag("inbox_done", "ref", "done", \.inboxDone),
  list("subjects", \.subjects), list("topics", \.topics), list("exams", \.exams), list("sessions", \.sessions),
  { let c = colsOf(Meal.self); return pairs("meals", "day", "slot", c, \.meals, { $0.rawValue }, { Slot(rawValue: $0) }, { cells($0, c) }, { thing(Meal.self, $0, c) }) }(), list("dishes", \.dishes), things("bazaar", "week", \.bazaar), list("recipes", \.recipes), list("cares", \.cares), list("pantry", \.pantry), list("marks", \.marks), list("lists", \.lists),
  list("txns", \.txns), number("budgets", "category", "amount", \.budgets), list("bills", \.bills), list("sips", \.sips), list("emis", \.emis), list("pots", \.pots),
  list("books", \.books), list("quotes", \.quotes), list("goals", \.goals), list("notes", \.notes), list("pages", \.pages), list("board", \.board), list("moments", \.moments),
  book("stories_seen", "day", [Col(name: "stories", kind: .json)], \.storySeen, { [.text(jsonText($0))] }, { ($0.first.flatMap { jsonOf($0.str) }) as? [String] }),
] }
/// The planner's file. `kept` holds what can always be fetched again, and `claude_notes` what Claude's tools ask the app to change.
final class Database {
  let path: String; private(set) var sql: Sql; private let tables = makeTables(); private var saved: Planner?
  init(_ path: String) throws {
    self.path = path; sql = try Sql(path); try sql.exec("PRAGMA journal_mode=WAL; PRAGMA synchronous=FULL; PRAGMA foreign_keys=ON")
    if try sql.run("PRAGMA quick_check").first?.first?.str != "ok" { throw SqlError(code: SQLITE_CORRUPT, description: "damaged") }
    try sql.all {
      for t in tables { let keys = t.keys.map { "\(q($0.name)) \($0.kind.sql) NOT NULL" }; try sql.exec("CREATE TABLE IF NOT EXISTS \(q(t.name)) (\((keys + t.cols.map { "\(q($0.name)) \($0.kind.sql)" }).joined(separator: ", ")), PRIMARY KEY (\(t.keys.map { q($0.name) }.joined(separator: ", ")))) WITHOUT ROWID")
        // A newer version of the app may know more about a thing than the file does.
        let have = Set(try sql.run("SELECT name FROM pragma_table_info(\(q(t.name)))").map { $0[0].str }); for c in t.cols where !have.contains(c.name) { try sql.exec("ALTER TABLE \(q(t.name)) ADD COLUMN \(q(c.name)) \(c.kind.sql)") } }
      try sql.exec("CREATE TABLE IF NOT EXISTS about (name TEXT PRIMARY KEY, value) WITHOUT ROWID; CREATE TABLE IF NOT EXISTS kept (name TEXT PRIMARY KEY, value TEXT) WITHOUT ROWID; CREATE TABLE IF NOT EXISTS claude_notes (id INTEGER PRIMARY KEY AUTOINCREMENT, at INTEGER NOT NULL, change TEXT NOT NULL)")
    }
  }
  /// Nothing has been saved here yet.
  var empty: Bool { ((try? sql.run("SELECT 1 FROM about WHERE name='seenLevel'")) ?? []).isEmpty }
  func load() throws -> Planner {
    var s = Planner(); for t in tables { t.read(try sql.run("SELECT \((t.keys + t.cols).map { q($0.name) }.joined(separator: ",")) FROM \(q(t.name))"), &s) }
    for r in try sql.run("SELECT name, value FROM about") { if r[0].str == "seenLevel" { s.seenLevel = Int(r[1].num) } else if r[0].str == "version" { s.version = Int(r[1].num) } }; saved = s; return s
  }
  /// Writes what's different from the last save. `taken` are the notes from Claude that this planner already has in it.
  func save(_ s: Planner, taken: [Int64] = []) throws {
    do { try sql.all { for t in tables { try t.write(sql, saved, s) }; for (k, v) in [("seenLevel", s.seenLevel), ("version", s.version)] { try sql.run("INSERT INTO about VALUES (?, ?) ON CONFLICT DO UPDATE SET value=excluded.value WHERE value IS NOT excluded.value", [.text(k), .int(Int64(v))]) }; for n in taken { try sql.run("DELETE FROM claude_notes WHERE id=?", [.int(n)]) } }; saved = s }
    // What the file holds and what's remembered must agree again before the next try.
    catch { saved = nil; throw error }
  }
  /// `data_version` moves when some other program has written to the file.
  func notes() throws -> [(id: Int64, change: Change?)] { try sql.run("SELECT id, change FROM claude_notes ORDER BY id LIMIT 500").map { r in (Int64(r[0].num), readChange(Data(r[1].str.utf8))) } }
  func leave(_ c: Change) throws { try sql.run("INSERT INTO claude_notes (at, change) VALUES (?, ?)", [.int(Int64(ms(now()))), .text(String(decoding: JSONEncoder().encode(c), as: UTF8.self))]) }
  func keep<T: Encodable>(_ k: String, _ v: T?) { if let v, let d = try? JSONEncoder().encode(v) { _ = try? sql.run("INSERT INTO kept VALUES (?, ?) ON CONFLICT DO UPDATE SET value=excluded.value", [.text(k), .text(String(decoding: d, as: UTF8.self))]) } else { _ = try? sql.run("DELETE FROM kept WHERE name=?", [.text(k)]) } }
  func kept<T: Decodable>(_ k: String, _ t: T.Type = T.self) -> T? { ((try? sql.run("SELECT value FROM kept WHERE name=?", [.text(k)]))?.first?.first).flatMap { try? JSONDecoder().decode(T.self, from: Data($0.str.utf8)) } }
  /// A whole, tidy copy, made while the planner stays open.
  func copy(to p: String) throws { try sql.run("VACUUM INTO ?", [.text(p)]) }
  func close() { sql.close() }
}
/// Opens the planner, looks after the daily backups, and finds the best copy when the file is damaged.
final class Keeper {
  let dir: URL; private(set) var db: Database; private(set) var note: String?; private var backedUp: ISO?
  private var backups: URL { dir.appendingPathComponent("backups") }
  private static let DAILY = Rx(#"^planner-\d{4}-\d\d-\d\d\.sqlite$"#)
  init(_ dir: URL) throws {
    self.dir = dir; let fm = FileManager.default, file = dir.appendingPathComponent("planner.sqlite").path; try fm.createDirectory(at: dir, withIntermediateDirectories: true, attributes: [.posixPermissions: 0o700]); let there = fm.fileExists(atPath: file)
    func ready() throws -> Database { let d = try Database(file); if there { _ = try d.load() }; return d }
    do { db = try ready() } catch {
      guard there, let e = error as? SqlError, [SQLITE_CORRUPT, SQLITE_NOTADB].contains(e.code & 0xff) else { throw error }
      let old = dir.appendingPathComponent("planner-unreadable-\(ms(now())).sqlite").path; try fm.moveItem(atPath: file, toPath: old); for x in ["-wal", "-shm"] where fm.fileExists(atPath: file + x) { try? fm.moveItem(atPath: file + x, toPath: old + x) }
      var found: (Database, String)?; let b = dir.appendingPathComponent("backups"); for f in ((try? fm.contentsOfDirectory(atPath: b.path)) ?? []).filter(Keeper.DAILY.test).sorted(by: >) { try? fm.removeItem(atPath: file); try? fm.copyItem(atPath: b.appendingPathComponent(f).path, toPath: file); if let d = try? Database(file), (try? d.load()) != nil { found = (d, String(f.dropFirst(8).prefix(10))); break } }
      if let (d, day) = found { db = d; note = "Your planner file was damaged, so the backup from \(day) was opened." } else { for x in ["", "-wal", "-shm"] { try? fm.removeItem(atPath: file + x) }; db = try Database(file); note = "Your planner file was damaged and there was no backup. The old file was kept." }
    }
  }
  func load() throws -> Planner { try db.load() }
  /// The first save of the day keeps yesterday's version aside first. Thirty days are kept.
  func save(_ s: Planner, taken: [Int64] = []) throws { let d = today(); if backedUp != d { try? backUp(d); backedUp = d }; try db.save(s, taken: taken) }
  private func backUp(_ d: ISO) throws { let fm = FileManager.default, f = backups.appendingPathComponent("planner-\(d).sqlite").path; if db.empty || fm.fileExists(atPath: f) { return }; try fm.createDirectory(at: backups, withIntermediateDirectories: true); try db.copy(to: f + ".tmp"); try fm.moveItem(atPath: f + ".tmp", toPath: f); for x in try fm.contentsOfDirectory(atPath: backups.path).filter(Keeper.DAILY.test).sorted().dropLast(30) { try fm.removeItem(at: backups.appendingPathComponent(x)) } }
  /// Brings the planner over from the older app, the first time only. That app's folder is only ever read.
  func bringOver(from old: URL) throws -> Planner? {
    guard db.empty else { return nil }; let fm = FileManager.default, f = old.appendingPathComponent("planner.json"); var all = [f]; let b = old.appendingPathComponent("backups"); all += ((try? fm.contentsOfDirectory(atPath: b.path)) ?? []).filter { $0.hasPrefix("planner-") && $0.hasSuffix(".json") }.sorted(by: >).map { b.appendingPathComponent($0) }
    guard fm.fileExists(atPath: f.path), let s = all.lazy.compactMap({ (try? Data(contentsOf: $0)).flatMap { try? readPlanner($0) } }).first else { return nil }
    for x in ["photos", "covers"] { let a = old.appendingPathComponent(x), z = dir.appendingPathComponent(x); if fm.fileExists(atPath: a.path) && !fm.fileExists(atPath: z.path) { try fm.copyItem(at: a, to: z) } }
    if let d = try? Data(contentsOf: old.appendingPathComponent("inbox.json")), let i = readInbox(d) { db.keep("inbox", i) }; try db.save(s); return s
  }
}
