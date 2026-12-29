import Foundation
struct City { let id: String, name: String, lat: Double, lon: Double }
let CITIES: [City] = [("kolkata", "Kolkata", 22.57, 88.36), ("siliguri", "Siliguri", 26.73, 88.4), ("durgapur", "Durgapur", 23.52, 87.31), ("delhi", "Delhi", 28.61, 77.21), ("mumbai", "Mumbai", 19.08, 72.88), ("bengaluru", "Bengaluru", 12.97, 77.59), ("chennai", "Chennai", 13.08, 80.27), ("hyderabad", "Hyderabad", 17.39, 78.49), ("pune", "Pune", 18.52, 73.86), ("ahmedabad", "Ahmedabad", 23.02, 72.57), ("jaipur", "Jaipur", 26.91, 75.79), ("lucknow", "Lucknow", 26.85, 80.95), ("patna", "Patna", 25.59, 85.14), ("bhubaneswar", "Bhubaneswar", 20.3, 85.82), ("guwahati", "Guwahati", 26.14, 91.74), ("kochi", "Kochi", 9.93, 76.27), ("chandigarh", "Chandigarh", 30.73, 76.78), ("goa", "Goa", 15.49, 73.83)].map { City(id: $0.0, name: $0.1, lat: $0.2, lon: $0.3) }
func cityOf(_ id: String) -> City { CITIES.first { $0.id == id } ?? CITIES[0] }
/// Remembers what was worked out before.
final class Memo<K: Hashable, V>: @unchecked Sendable { private var m: [K: V] = [:]; private let l = NSRecursiveLock(), f: (K) -> V; init(_ f: @escaping (K) -> V) { self.f = f }
  func callAsFunction(_ k: K) -> V { l.lock(); defer { l.unlock() }; if let v = m[k] { return v }; if m.count > 4000 { m = [:] }; let v = f(k); m[k] = v; return v } }
// All of this is in Indian Standard Time, whatever the Mac's own zone is.
private func ist(_ d: ISO, _ h: Double = 0) -> Date { Date(timeIntervalSince1970: Double(dayNumber(d)) * 86400 + (h - 5.5) * 3600) }
private func ayan(_ t: Date) -> Double { 23.853 + (t.timeIntervalSince1970 * 1000 - 946684800000) / 3.15576e10 * 0.0139689 }
private func sidSun(_ t: Date) -> Double { mod(sunLon(t) - ayan(t), 360) }
struct SunTimes: Equatable { let rise: Int, set: Int }
private struct DayCity: Hashable { let d: ISO, c: String }
private let sunMemo = Memo<DayCity, SunTimes> { k in let c = cityOf(k.c), t = ist(k.d); return SunTimes(rise: sunCrossing(t, lat: c.lat, lon: c.lon, up: true, within: 1).map(jsRound) ?? 360, set: sunCrossing(t, lat: c.lat, lon: c.lon, up: false, within: 1.2).map(jsRound) ?? 1080) }
/// Sunrise and sunset as minutes after midnight IST.
func sunTimes(_ d: ISO, _ city: String) -> SunTimes { sunMemo(DayCity(d: d, c: city)) }
/// 1–15 is the bright half (15 = full moon), 16–30 the dark half (30 = new moon).
func tithiAt(_ t: Date) -> Int { Int((mod(moonLon(t) - sunLon(t), 360) / 12).rounded(.down)) + 1 }
struct Bangla: Equatable { let day: Int, month: Int, year: Int }
private func sign(_ d: ISO) -> Int { Int((sidSun(ist(d)) / 30).rounded(.down)) }
private let banglaMemo = Memo<ISO, Bangla> { d in let m = sign(d); var day = 1, x = d; while day < 34 { let y = addDays(x, -1); if sign(y) != m { break }; x = y; day += 1 }; let gy = yearOf(d), gm = monthOf(d); return Bangla(day: day, month: m, year: gm < 4 || (gm == 4 && m == 11) ? gy - 594 : gy - 593) }
/// Used only to work out when Poila Boishakh and the like fall.
func bangla(_ d: ISO) -> Bangla { banglaMemo(d) }
struct Tonight: Equatable { let phase: Double, lit: Double }
private let moonMemo = Memo<ISO, Tonight> { d in let t = ist(d, 21); return Tonight(phase: moonPhase(t) / 360, lit: moonLit(t)) }
/// Moon tonight: phase 0–1 (0 new, 0.5 full) and how much is lit.
func moonTonight(_ d: ISO) -> Tonight { moonMemo(d) }
private struct LMonth { let masa: Int, adhika: Bool, start: Date }
private let lunarMemo = Memo<Int, [LMonth]> { year in
  func utc(_ y: Int, _ m: Int, _ d: Int) -> Date { Date(timeIntervalSince1970: Double(dayNumber(y, m, d)) * 86400) }
  var out: [LMonth] = [], t = newMoon(after: utc(year - 1, 11, 25), within: 40)!; while t < utc(year + 1, 2, 10) { let n = newMoon(after: t.addingTimeInterval(25 * 86400), within: 10)!, a = Int((sidSun(t) / 30).rounded(.down)), b = Int((sidSun(n) / 30).rounded(.down)); out.append(LMonth(masa: (a + 1) % 12, adhika: a == b, start: t)); t = n }; return out
}
enum Rule { case sunrise, midday, afternoon, dusk, midnight }
/// The day a festival falls: the one its moon day is running at the hour that matters for it. masa is the lunar month (0 = Chaitra).
func lunarFestival(_ year: Int, _ masa: Int, _ t: Int, _ rule: Rule, _ city: String = "kolkata") -> ISO? {
  guard let m = lunarMemo(year).first(where: { $0.masa == masa && !$0.adhika && yearOf(isoOf(Int(($0.start.timeIntervalSince1970 / 86400 + Double(t) * 0.984).rounded(.down)))) == year }) else { return nil }
  let first = iso(m.start.addingTimeInterval(Double(t - 3) * 0.984 * 86400)); var prev: ISO?
  for i in 0..<7 { let d = addDays(first, i), s = sunTimes(d, city), len = Double(s.set - s.rise), at: Double; switch rule { case .sunrise: at = Double(s.rise + 1); case .midday: at = Double(s.rise) + len * 0.5; case .afternoon: at = Double(s.rise) + len * 0.7; case .dusk: at = Double(s.set + 40); case .midnight: at = 1440 }
    let x = tithiAt(ist(d).addingTimeInterval(at * 60)); if x == t { return d }; if ((x - t) % 30 + 30) % 30 < 5 { return prev ?? d }; prev = d }
  return nil
}
/// Umm al-Qura date plus one day, the usual pattern in India. The moon decides.
func islamicDate(_ year: Int, _ month: Int, _ day: Int) -> [ISO] {
  var c = Calendar(identifier: .islamicUmmAlQura); c.timeZone = TimeZone(identifier: "UTC")!; var out: [ISO] = []
  for n in (dayNumber(year, 1, 1) - 1)..<dayNumber(year + 1, 1, 1) { let p = c.dateComponents([.month, .day], from: Date(timeIntervalSince1970: Double(n) * 86400 + 60)); if p.month == month && p.day == day { let d = isoOf(n + 1); if yearOf(d) == year { out.append(d) } } }; return out
}
func easter(_ y: Int) -> ISO { let a = y % 19, b = y / 100, c = y % 100, d = b / 4, e = b % 4, f = (b + 8) / 25, g = (b - f + 1) / 3, h = (19 * a + b - d - g + 15) % 30, i = c / 4, k = c % 4, l = (32 + 2 * e + 2 * i - h - k) % 7, m = (a + 11 * h + 22 * l) / 451, n = h + l - 7 * m + 114; return iso(y, n / 31, n % 31 + 1) }
/// First day of a Bangla month in a given year.
func banglaMonthStart(_ year: Int, _ month: Int) -> ISO { var d = iso(year, 1, 1); for _ in 0..<366 { let b = bangla(d); if b.month == month && b.day == 1 { return d }; d = addDays(d, 1) }; return d }
/// The moon in Shravana during the month of Chingam. If that comes twice, the later one is Onam.
func onam(_ year: Int) -> ISO? { var hit: ISO?, d = iso(year, 8, 15); while d <= iso(year, 9, 20) { let t = ist(d).addingTimeInterval(Double(sunTimes(d, "kochi").rise + 60) * 60), s = sidSun(t), m = mod(moonLon(t) - ayan(t), 360); if s >= 120 && s < 150 && m >= 280 && m < 293.34 { hit = d }; d = addDays(d, 1) }; return hit }
/// What you'd call tonight's moon, looking up.
func moonName(_ p: Double) -> String { p < 0.03 || p > 0.97 ? "New moon" : p < 0.22 ? "Waxing crescent" : p < 0.28 ? "Half moon, growing" : p < 0.47 ? "Nearly full" : p <= 0.53 ? "Full moon" : p < 0.72 ? "Just past full" : p < 0.78 ? "Half moon, fading" : "Waning crescent" }
/// The moon's day at sunrise.
func tithi(_ d: ISO, _ city: String) -> Int { tithiAt(ist(d).addingTimeInterval(Double(sunTimes(d, city).rise) * 60)) }
