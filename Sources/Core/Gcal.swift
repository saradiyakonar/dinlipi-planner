import Foundation
/// One event as the Mac's calendar hands it over.
struct RawEv: Codable, Equatable { var key: String, cal: String, title: String, date: ISO, to: ISO; var start: Int?, end: Int?, note: String?, `where`: String?, url: String?; var people = 0; var repeats: Bool?; var canEdit = false; var no: Bool? }
struct Cal: Codable, Equatable, Identifiable { var id: String, name: String, account: String; var canEdit = false, sub = false }
private let CALL = Rx(#"https:\/\/(?:meet\.google\.com|[\w.-]*zoom\.us|teams\.(?:microsoft|live)\.com|[\w.-]*webex\.com|whereby\.com|meet\.jit\.si)\/[^\s<>"')\]]+"#, "i")
func callLink(_ e: RawEv) -> String? { [e.where, e.url, e.note].lazy.compactMap { $0.flatMap { CALL.match($0)?.all } }.first }
/// Google's notes come with a block of joining details and bits of HTML.
func cleanNote(_ n: String?) -> String {
  var s = rx(#"[-─_~:]{8,}[\s\S]*?(meet\.google\.com|Join with Google Meet|Please do not edit)[\s\S]*$"#, "i").sub(n ?? "", ""); s = rx("<[^>]+>").sub(rx(#"<br\s*\/?>|<\/(p|div|li)>"#, "i").sub(s, "\n"), "")
  for (a, b) in [("&nbsp;", " "), ("&lt;", "<"), ("&gt;", ">"), ("&quot;", "\""), ("&#39;", "'"), ("&amp;", "&")] { s = s.replacingOccurrences(of: a, with: b) }; return rx(#"\n{3,}"#).sub(s, "\n\n").trim
}
/// One entry for every day an event touches. Declined ones are left out, and the same meeting in two calendars shows once.
func toEvents(_ raw: [RawEv], _ cals: [Cal], _ side: [String: Side]) -> [ISO: [Ev]] {
  var out: [ISO: [Ev]] = [:], seen: [String: Ev] = [:]; let names = Dictionary(cals.map { ($0.id, $0.name) }, uniquingKeysWith: { $1 })
  for r in raw { guard r.no != true, isISO(r.date), isISO(r.to), let sd = side[r.cal] else { continue }; let timed = r.start != nil, last = timed && r.to > r.date && r.end == 0 ? addDays(r.to, -1) : r.to, many = last > r.date, link = callLink(r), note = cleanNote(r.note); var d = r.date, i = 0
    while d <= last && i < 400 { defer { d = addDays(d, 1); i += 1 }
      let start: Int? = !timed ? nil : d == r.date ? r.start : 0, end: Int? = !timed ? nil : d == last && r.to == last ? r.end : 1440, whole = start == nil || (many && start == 0 && end == 1440), k = "\(d)|\(whole ? "" : "\(start!)-\(end ?? -1)")|\(r.title.trim.low)"
      if let was = seen[k] { if was.out!.canEdit || !r.canEdit { continue }; out[d]?.removeAll { $0.id == was.id } }
      let e = Ev(id: "g:\(r.key):\(r.date):\(r.start.map(String.init) ?? "day"):\(d)", title: r.title.trim.orNil ?? "Busy", date: d, start: whole ? nil : start, end: whole ? nil : max(start! + 1, end ?? 0), area: sd == .work ? .work : .home, repeat: .none, note: note, out: Out(key: r.key, cal: r.cal, calName: names[r.cal] ?? "Calendar", day: r.date, at: r.start, canEdit: r.canEdit && !many, people: r.people, where: r.where.flatMap { $0.isEmpty || CALL.test($0) ? nil : $0 }, link: link, repeats: r.repeats == true ? true : nil, tidied: note != (r.note ?? "") ? true : nil))
      seen[k] = e; out[d, default: []].append(e) } }
  return out
}
/// Which side of life a calendar is on, going by the address it belongs to.
func sideOf(_ c: Cal) -> Side { guard let m = rx(#"@([\w.-]+)"#).match("\(c.account) \(c.name)") else { return .home }; return rx(#"^(gmail|googlemail|icloud|me|outlook|hotmail|yahoo|live|proton(mail)?)\."#, "i").test(m[1]!) ? .home : .work }
