import Foundation
private let D = ["mon", "tue", "wed", "thu", "fri", "sat", "sun"], M = ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"]
private let MON = "(jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*", END = #"(?=[\s,.])"#
private let r12 = Rx(#"\s(?:at |@ ?)?(\d{1,2})(?:[:.](\d{2}))? ?(am|pm)"# + END, "i"), r24 = Rx(#"\s(?:at |@ ?)?([01]?\d|2[0-3]):([0-5]\d)"# + END, "i"), rAt = Rx(#"\s(?:at |@ ?)(1[0-2]|[1-9])"# + END, "i")
private let rNear = Rx(#"\s(day after tomorrow|tomorrow|tmrw|today|tonight)"# + END, "i"), rDM = Rx(#"\s(?:on )?(\d{1,2})(?:st|nd|rd|th)? "# + MON + #"(?: (20\d\d))?"# + END, "i"), rMD = Rx(#"\s(?:on )?"# + MON + #" (\d{1,2})(?:st|nd|rd|th)?()"# + END, "i")
private let rDay = Rx(#"\s(?:on |this |next )?(mon|tue|wed|thu|fri|sat|sun)(?:day|sday|nesday|rsday|urday|s|rs|r)?"# + END, "i")
struct Timed: Equatable { var title: String, date: ISO?, start: Int? }
/// Finds a day and time inside ordinary words: "call Baba tomorrow 7pm", "Puri trip 14 Jan".
func parseWhen(_ input: String, _ today: ISO) -> Timed {
  var s = " " + input + " ", date: ISO?, start: Int?; func cut(_ m: Rx.Hit) { s = (s as NSString).replacingCharacters(in: m.range, with: " ") }
  if let m = r12.match(s) { let h = Int(m[1]!)!, mm = Int(m[2] ?? "0")!; if h >= 1 && h <= 12 && mm < 60 { start = (h % 12 + (m[3]!.low == "pm" ? 12 : 0)) * 60 + mm; cut(m) } }
  if start == nil, let m = r24.match(s) { start = Int(m[1]!)! * 60 + Int(m[2]!)!; cut(m) }
  if start == nil, let m = rAt.match(s) { let h = Int(m[1]!)!; start = (h < 8 ? h + 12 : h) * 60; cut(m) }
  if let m = rNear.match(s) { let w = m[1]!.low; date = addDays(today, w.hasPrefix("day") ? 2 : w == "today" || w == "tonight" ? 0 : 1); if w == "tonight" && start == nil { start = 1200 }; cut(m) }
  else if let m = rDM.match(s) ?? rMD.match(s) { let first = m[1]!.first!.isNumber, dd = Int(first ? m[1]! : m[2]!)!, mo = M.firstIndex(of: String((first ? m[2]! : m[1]!).low.prefix(3)))! + 1, given = Int(m[3] ?? ""), y = given ?? yearOf(today); var d = iso(y, mo, dd); if isISO(d) { let n = iso(y + 1, mo, dd); if d < today && given == nil && isISO(n) { d = n }; date = d; cut(m) } }
  else if let m = rDay.match(s) { let n = (D.firstIndex(of: m[1]!.low)! - dow(today) + 7) % 7; date = addDays(today, n == 0 ? 7 : n); cut(m) }
  let t = rx(#"\s([,.])"#).sub(rx(#"\s+"#).sub(s, " "), "$1").trim; return Timed(title: rx(" (at|on)$", "i").sub(rx(#"[,\s]+$|^[,\s]+"#).sub(t, ""), ""), date: date, start: start)
}
