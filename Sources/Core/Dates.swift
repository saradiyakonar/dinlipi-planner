import Foundation
// Days are worked out by counting, so a clock change can never lose one.
@inline(__always) private func civil(_ s: ISO) -> (y: Int, m: Int, d: Int) { var v = (0, 0, 0), i = 0; for c in s.utf8 { if c == 45 { i += 1; continue }; let n = Int(c) - 48; if n < 0 || n > 9 { break }; if i == 0 { v.0 = v.0 * 10 + n } else if i == 1 { v.1 = v.1 * 10 + n } else { v.2 = v.2 * 10 + n } }; return (v.0, v.1, v.2) }
func dayNumber(_ y: Int, _ m: Int, _ d: Int) -> Int { let y = m <= 2 ? y - 1 : y, era = (y >= 0 ? y : y - 399) / 400, yoe = y - era * 400, doy = (153 * (m + (m > 2 ? -3 : 9)) + 2) / 5 + d - 1, doe = yoe * 365 + yoe / 4 - yoe / 100 + doy; return era * 146097 + doe - 719468 }
func dayNumber(_ s: ISO) -> Int { let c = civil(s); return dayNumber(c.y, c.m, c.d) }
func isoOf(_ n: Int) -> ISO { let z = n + 719468, era = (z >= 0 ? z : z - 146096) / 146097, doe = z - era * 146097, yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365, doy = doe - (365 * yoe + yoe / 4 - yoe / 100), mp = (5 * doy + 2) / 153, d = doy - (153 * mp + 2) / 5 + 1, m = mp < 10 ? mp + 3 : mp - 9; return iso(yoe + era * 400 + (m <= 2 ? 1 : 0), m, d) }
func iso(_ y: Int, _ m: Int, _ d: Int) -> ISO { (y < 1000 ? String(repeating: "0", count: max(0, 4 - "\(y)".count)) : "") + "\(y)-\(p2(m))-\(p2(d))" }
var localCal: Calendar { var c = Calendar(identifier: .gregorian); c.timeZone = .current; return c }
func iso(_ d: Date) -> ISO { let c = localCal.dateComponents([.year, .month, .day], from: d); return iso(c.year!, c.month!, c.day!) }
func toDate(_ s: ISO) -> Date { let c = civil(s); return localCal.date(from: DateComponents(year: c.y, month: c.m, day: c.d)) ?? Date(timeIntervalSince1970: 0) }
func minuteOf(_ d: Date) -> Int { let c = localCal.dateComponents([.hour, .minute], from: d); return c.hour! * 60 + c.minute! }
func addDays(_ s: ISO, _ n: Int) -> ISO { isoOf(dayNumber(s) + n) }
func monthLength(_ y: Int, _ m: Int) -> Int { m == 2 ? (y % 4 == 0 && (y % 100 != 0 || y % 400 == 0) ? 29 : 28) : [4, 6, 9, 11].contains(m) ? 30 : 31 }
func addMonths(_ s: ISO, _ n: Int) -> ISO { let c = civil(s), t = c.y * 12 + c.m - 1 + n, y = Int((Double(t) / 12).rounded(.down)), m = t - y * 12 + 1; return iso(y, m, min(c.d, monthLength(y, m))) }
func diffDays(_ a: ISO, _ b: ISO) -> Int { dayNumber(b) - dayNumber(a) }
/// 0 = Monday … 6 = Sunday
func dow(_ s: ISO) -> Int { ((dayNumber(s) + 3) % 7 + 7) % 7 }
func weekStart(_ s: ISO) -> ISO { addDays(s, -dow(s)) }
func weekDays(_ s: ISO) -> [ISO] { let w = dayNumber(weekStart(s)); return (0..<7).map { isoOf(w + $0) } }
func ym(_ s: ISO) -> String { String(s.prefix(7)) }
func yearOf(_ s: ISO) -> Int { civil(s).y }
func monthOf(_ s: ISO) -> Int { civil(s).m }
func dayOf(_ s: ISO) -> Int { civil(s).d }
func daysInMonth(_ s: ISO) -> Int { let c = civil(s); return monthLength(c.y, c.m) }
let DAYS = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"], DAYS_LONG = ["Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday"]
let MONTHS = ["January", "February", "March", "April", "May", "June", "July", "August", "September", "October", "November", "December"]
func fmtLong(_ s: ISO) -> String { "\(DAYS_LONG[dow(s)]) \(dayOf(s)) \(MONTHS[monthOf(s) - 1])" }
func fmtShort(_ s: ISO) -> String { "\(dayOf(s)) \(MONTHS[monthOf(s) - 1].prefix(3))" }
func fmtFull(_ s: ISO) -> String { "\(fmtShort(s)) \(s.prefix(4))" }
func fmtMonth(_ s: ISO) -> String { "\(MONTHS[monthOf(s) - 1]) \(s.prefix(4))" }
func fmtTime(_ t: Int) -> String { let h = t / 60 % 24, m = t % 60, H = h % 12 == 0 ? 12 : h % 12; return "\(H)\(m != 0 ? ":" + p2(m) : "") \(h < 12 ? "am" : "pm")" }
func minToHM(_ t: Int) -> String { "\(p2(t / 60 % 24)):\(p2(t % 60))" }
func hmToMin(_ s: String) -> Int { let p = s.parts(":").map { Int($0) ?? 0 }; return (p.at(0) ?? 0) * 60 + (p.at(1) ?? 0) }
func fmtDur(_ x: Double) -> String { let m = jsRound(x); if m < 60 { return "\(m)m" }; let h = m / 60, r = m % 60; return r != 0 ? "\(h)h \(r)m" : "\(h)h" }
func relDay(_ s: ISO, _ today: ISO) -> String { let n = diffDays(today, s); if n == 0 { return "Today" }; if n == 1 { return "Tomorrow" }; if n == -1 { return "Yesterday" }; if n > 1 && n < 7 { return DAYS_LONG[dow(s)] }; return s.prefix(4) == today.prefix(4) ? fmtShort(s) : fmtFull(s) }
func relLow(_ s: ISO, _ today: ISO) -> String { let r = relDay(s, today); return ["Today", "Tomorrow", "Yesterday"].contains(r) ? r.low : r }
func isISO(_ s: String?) -> Bool { guard let s, s.utf8.count == 10 else { return false }; for (i, c) in s.utf8.enumerated() { if i == 4 || i == 7 { if c != 45 { return false } } else if c < 48 || c > 57 { return false } }; let c = civil(s); return (1...12).contains(c.m) && c.d >= 1 && c.d <= monthLength(c.y, c.m) && c.y > 99 }
/// The one place that asks what time it is. Tests can move it; the shipped app cannot.
enum Clock { static var shift: TimeInterval = 0; static var now: Date { Date().addingTimeInterval(shift) }
  static func set(_ s: String?) { shift = s.flatMap(parseStamp).map { $0.timeIntervalSinceNow } ?? 0 } }
func now() -> Date { Clock.now }
func today() -> ISO { iso(now()) }
func ms(_ d: Date) -> Int { Int((d.timeIntervalSince1970 * 1000).rounded(.down)) }
private let stampRx = Rx("^(\\d{4})-(\\d\\d)-(\\d\\d)(?:[T ](\\d\\d):(\\d\\d)(?::(\\d\\d)(\\.\\d+)?)?\\s?(Z|[+-]\\d\\d:?\\d\\d)?)?$")
/// A moment written out. A bare day is midnight in London, and a time with no zone is this Mac's, as in every browser.
func parseStamp(_ s: String) -> Date? {
  guard let m = stampRx.match(s.trim) else { return nil }; let y = Int(m[1]!)!, mo = Int(m[2]!)!, d = Int(m[3]!)!; guard (1...12).contains(mo), (1...31).contains(d) else { return nil }
  guard let h = m[4].flatMap({ Int($0) }), let mi = m[5].flatMap({ Int($0) }) else { return Date(timeIntervalSince1970: Double(dayNumber(y, mo, d)) * 86400) }
  let sec = Double(m[6] ?? "0")! + Double("0" + (m[7] ?? ".0"))!
  guard let z = m[8] else { return localCal.date(from: DateComponents(year: y, month: mo, day: d, hour: h, minute: mi)).map { $0.addingTimeInterval(sec) } }
  var off = 0; if z != "Z" { let t = z.dropFirst().replacingOccurrences(of: ":", with: ""); off = (Int(t.prefix(2))! * 60 + Int(t.suffix(2))!) * (z.hasPrefix("-") ? -1 : 1) }
  return Date(timeIntervalSince1970: Double(dayNumber(y, mo, d)) * 86400 + Double(h * 3600 + (mi - off) * 60) + sec)
}
/// 2026-12-28T04:05:06.007Z
func isoStamp(_ d: Date) -> String { let t = ms(d), day = Int((Double(t) / 864e5).rounded(.down)), r = t - day * 86400000; func p(_ n: Int, _ w: Int) -> String { let s = String(n); return String(repeating: "0", count: max(0, w - s.count)) + s }; return "\(isoOf(day))T\(p(r / 3600000, 2)):\(p(r / 60000 % 60, 2)):\(p(r / 1000 % 60, 2)).\(p(r % 1000, 3))Z" }
