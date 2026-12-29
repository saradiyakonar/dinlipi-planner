import Foundation
struct Festival: Equatable, Identifiable { var id: String; var date: ISO; var name: String; var note: String?; var scene: String?; var holiday = false; var major = false; var moon = false; var estimated = false; var food: [String] = [] }
private struct Def { let id: String, name: String, calc: (Int) -> [ISO]; var note: String?, y27: ISO?, scene: String?, holiday = false, major = false, moon = false, food: [String] = []
  init(_ id: String, _ name: String, _ calc: @escaping (Int) -> [ISO], note: String? = nil, y27: ISO? = nil, scene: String? = nil, holiday: Bool = false, major: Bool = false, moon: Bool = false, food: [String] = []) { self.id = id; self.name = name; self.calc = calc; self.note = note; self.y27 = y27; self.scene = scene; self.holiday = holiday; self.major = major; self.moon = moon; self.food = food } }
private func fixed(_ md: String) -> (Int) -> [ISO] { { ["\($0)-\(md)"] } }
private func lun(_ masa: Int, _ t: Int, _ r: Rule, _ plus: Int = 0) -> (Int) -> [ISO] { { lunarFestival($0, masa, t, r).map { [addDays($0, plus)] } ?? [] } }
private func isl(_ m: Int, _ d: Int) -> (Int) -> [ISO] { { islamicDate($0, m, d) } }
/// The day the sun enters Makar; if that is after sunset, tradition moves it to the next day.
private func makar(_ y: Int) -> ISO { addDays(banglaMonthStart(y, 9), -1) }
// y27 dates are from the official lists for 2027: Govt of India DoPT memo F.No.12/2/2023-JCA (16 July 2026)
// and Govt of West Bengal notification 4418-F(P2) (3 December 2026). Other years are worked out from the sun and moon.
private let DEFS: [Def] = [
  Def("newyear", "New Year’s Day", fixed("01-01"), scene: "christmas", holiday: true, major: true),
  Def("vivekananda", "Swami Vivekananda Jayanti", fixed("01-12"), holiday: true),
  Def("lohri", "Lohri", fixed("01-13"), scene: "kites", food: ["Sarson da saag & makki roti", "Til rewri", "Gajar halwa"]),
  Def("poush", "Poush Sankranti", { [makar($0)] }, note: "Pithe weather. Kites up in half the country.", y27: "2027-01-14", scene: "kites", major: true, food: ["Patishapta", "Dudh puli", "Gokul pithe", "Nolen gurer payesh"]),
  Def("pongal", "Pongal", { $0 % 4 == 0 ? [makar($0)] : [iso($0, 1, 15)] }, y27: "2027-01-15", scene: "kites", food: ["Ven pongal", "Sakkarai pongal", "Medu vada"]),
  Def("netaji", "Netaji Jayanti", fixed("01-23"), holiday: true),
  Def("republic", "Republic Day", fixed("01-26"), scene: "kites", holiday: true, major: true),
  Def("saraswati", "Saraswati Puja", lun(10, 5, .sunrise), note: "Yellow outfits everywhere. Bengal’s unofficial Valentine’s Day.", y27: "2027-02-11", scene: "shantiniketan", holiday: true, major: true, food: ["Bhoger khichuri", "Labra", "Beguni", "Kuler chutney", "Payesh"]),
  Def("valentine", "Valentine’s Day", fixed("02-14"), note: "Friends, a crush, or a very good dessert alone."),
  Def("shivaji", "Shivaji Jayanti", fixed("02-19")),
  Def("bhasha", "Mother Language Day", fixed("02-21"), note: "Read a page of something in the language you grew up with."),
  Def("eidfitr", "Eid-ul-Fitr", isl(10, 1), y27: "2027-03-10", scene: "eid", holiday: true, major: true, moon: true, food: ["Sheer khurma", "Mutton biryani", "Shami kebab", "Lachcha semai"]),
  Def("dol", "Dol", lun(11, 15, .sunrise), note: "Old white T-shirt. You won’t get it back.", y27: "2027-03-22", scene: "holi", holiday: true, major: true, food: ["Malpua", "Thandai", "Luchi & alur dom"]),
  Def("holi", "Holi", lun(11, 15, .sunrise, 1), y27: "2027-03-23", scene: "holi", holiday: true, major: true, food: ["Gujiya", "Dahi vada", "Thandai"]),
  Def("goodfriday", "Good Friday", { [addDays(easter($0), -2)] }, y27: "2027-03-26", holiday: true),
  Def("easter", "Easter Sunday", { [easter($0)] }, y27: "2027-03-28"),
  Def("ugadi", "Ugadi & Gudi Padwa", lun(0, 1, .sunrise), note: "New year in the Deccan and Maharashtra.", y27: "2027-04-07", food: ["Puran poli", "Ugadi pachadi", "Shrikhand puri"]),
  Def("baisakhi", "Baisakhi, Vishu & Puthandu", fixed("04-14"), y27: "2027-04-14", food: ["Vishu sadya", "Chole bhature", "Mango pachadi"]),
  Def("poila", "Poila Boishakh", { [banglaMonthStart($0, 0)] }, note: "Bengali New Year. New clothes and a very long lunch.", y27: "2027-04-15", scene: "shantiniketan", holiday: true, major: true, food: ["Basanti pulao", "Kosha mangsho", "Chingri malai curry", "Aam pora shorbot", "Mishti doi"]),
  Def("bookday", "World Book Day", fixed("04-23"), note: "You’ve earned one more book. Obviously."),
  Def("ramnavami", "Ram Navami", lun(0, 9, .midday), y27: "2027-04-15", holiday: true),
  Def("mahavir", "Mahavir Jayanti", lun(0, 13, .sunrise), y27: "2027-04-19", holiday: true),
  Def("may", "May Day", fixed("05-01"), holiday: true),
  Def("rabindra", "Rabindra Jayanti", { [addDays(banglaMonthStart($0, 0), 24)] }, note: "Tagore’s birthday. One poem, one song, that’s enough.", y27: "2027-05-09", scene: "shantiniketan", holiday: true, major: true),
  Def("eidadha", "Eid-ul-Adha", isl(12, 10), y27: "2027-05-17", scene: "eid", holiday: true, major: true, moon: true, food: ["Mutton rezala", "Yakhni pulao", "Firni"]),
  Def("buddha", "Buddha Purnima", lun(1, 15, .sunrise), y27: "2027-05-20", scene: "pond", holiday: true),
  Def("jamai", "Jamai Shashthi", lun(2, 6, .sunrise), food: ["Ilish bhapa", "Chingri malai curry", "Kosha mangsho", "Aam & mishti"]),
  Def("muharram", "Muharram", isl(1, 10), y27: "2027-06-16", holiday: true, moon: true),
  Def("rath", "Rath Yatra", lun(3, 2, .sunrise), y27: "2027-07-05", scene: "monsoon", holiday: true, food: ["Papad bhaja", "Jilipi", "Khichuri"]),
  Def("friendship", "Friendship Day", { let a = iso($0, 8, 1); return [addDays(a, 6 - dow(a))] }, note: "Text the one you keep meaning to text."),
  Def("independence", "Independence Day", fixed("08-15"), scene: "kites", holiday: true, major: true),
  Def("milad", "Milad-un-Nabi", isl(3, 12), y27: "2027-08-15", holiday: true, moon: true),
  Def("rakhi", "Raksha Bandhan", lun(4, 15, .sunrise), y27: "2027-08-17", holiday: true, food: ["Ghevar", "Kheer", "Puri & aloo"]),
  Def("janmashtami", "Janmashtami", lun(4, 23, .sunrise), y27: "2027-08-25", holiday: true, food: ["Taler bora", "Malpua", "Makhan mishri"]),
  Def("ganesh", "Ganesh Chaturthi", lun(5, 4, .midday), y27: "2027-09-04", food: ["Ukadiche modak", "Puran poli"]),
  Def("teachers", "Teachers’ Day", fixed("09-05")),
  Def("onam", "Onam", { [onam($0)].compactMap { $0 } }, y27: "2027-09-12", scene: "kerala", major: true, food: ["Onam sadya", "Avial", "Ada pradhaman"]),
  Def("vishwakarma", "Vishwakarma Puja", { [addDays(banglaMonthStart($0, 5), -1)] }, note: "Kites over every Kolkata rooftop.", y27: "2027-09-17", scene: "kites", holiday: true, major: true, food: ["Kosha mangsho & bhaat", "Khichuri"]),
  Def("mahalaya", "Mahalaya", lun(5, 30, .midday), note: "Pujo is a week away. Sort the outfits.", y27: "2027-09-29", scene: "durga", holiday: true, major: true),
  Def("gandhi", "Gandhi Jayanti", fixed("10-02"), holiday: true),
  Def("shashthi", "Pujo, Shashthi", lun(6, 6, .sunrise), note: "Pandal hopping starts tonight.", y27: "2027-10-05", scene: "durga", holiday: true, major: true, food: ["Luchi & cholar dal", "Phuchka"]),
  Def("saptami", "Pujo, Saptami", lun(6, 7, .sunrise), note: "New shoes, sore feet, egg rolls at 2 am.", y27: "2027-10-06", scene: "durga", holiday: true, major: true, food: ["Ilish bhapa", "Egg roll", "Mutton biryani"]),
  Def("ashtami", "Pujo, Ashtami", lun(6, 8, .sunrise), note: "The big outfit day. Photos before you leave.", y27: "2027-10-07", scene: "durga", holiday: true, major: true, food: ["Luchi & alur dom", "Bhoger khichuri", "Labra", "Payesh"]),
  Def("nabami", "Pujo, Nabami", lun(6, 9, .sunrise), note: "Last full night out. Stay till sunrise.", y27: "2027-10-08", scene: "durga", holiday: true, major: true, food: ["Kosha mangsho", "Basanti pulao", "Chingri malai curry"]),
  Def("dussehra", "Dussehra", lun(6, 10, .afternoon), note: "In Kolkata, Nabami runs a second day.", y27: "2027-10-09", scene: "durga", holiday: true),
  Def("dashami", "Bijoya Dashami", lun(6, 10, .sunrise), note: "Hugs, sweets and a group photo. Asche bochhor abar hobe.", y27: "2027-10-10", scene: "durga", holiday: true, major: true, food: ["Narkel naru", "Nimki", "Ghugni", "Mishti"]),
  Def("lakshmi", "Kojagari Lakshmi Puja", lun(6, 15, .midnight), y27: "2027-10-15", scene: "pond", holiday: true, major: true, food: ["Bhoger khichuri", "Narkel naru", "Luchi & suji"]),
  Def("kali", "Kali Puja", lun(6, 30, .midnight), note: "Rooftops, fairy lights and a late one.", y27: "2027-10-28", scene: "diwali", holiday: true, major: true, food: ["Mangsho & bhaat", "Khichuri", "Luchi"]),
  Def("diwali", "Diwali", lun(6, 30, .dusk), note: "Lights up, cards out, sweets everywhere.", y27: "2027-10-29", scene: "diwali", holiday: true, major: true, food: ["Kaju katli", "Chakli", "Puri bhaji", "Gulab jamun"]),
  Def("bhai", "Bhai Phonta", lun(7, 2, .afternoon), note: "Bhai Dooj.", y27: "2027-10-31", scene: "diwali", holiday: true, major: true, food: ["Luchi & alur dom", "Chingri malai curry", "Mishti"]),
  Def("chhath", "Chhath Puja", lun(7, 6, .dusk), y27: "2027-11-04", holiday: true, food: ["Thekua", "Rasiyaw", "Kaddu bhaat"]),
  Def("nanak", "Guru Nanak Jayanti", lun(7, 15, .sunrise), y27: "2027-11-14", holiday: true, food: ["Kadah prasad", "Langar dal"]),
  Def("childrens", "Children’s Day", fixed("11-14")),
  Def("xmaseve", "Christmas Eve", fixed("12-24"), scene: "christmas", major: true, food: ["Plum cake", "Chicken roast", "Hot chocolate"]),
  Def("xmas", "Christmas", fixed("12-25"), note: "Boro Din. Park Street is all lights tonight.", scene: "christmas", holiday: true, major: true, food: ["Plum cake", "Chicken roast", "Duck vindaloo", "Nolen gur ice cream"]),
  Def("nye", "New Year’s Eve", fixed("12-31"), scene: "christmas", major: true),
]
private let yearMemo = Memo<Int, [Festival]> { year in
  var out: [Festival] = []
  for f in DEFS { let official = year == 2027 && f.y27 != nil, ds = official ? [f.y27!] : f.calc(year), isFixed = f.y27 == nil && f.id != "jamai"
    for (i, d) in ds.enumerated() { out.append(Festival(id: i > 0 ? "\(f.id)-\(i)" : f.id, date: d, name: f.name, note: f.note, scene: f.scene, holiday: f.holiday, major: f.major, moon: f.moon, estimated: !official && !isFixed, food: f.food)) } }
  return out.enumerated().sorted { a, b in a.element.date != b.element.date ? a.element.date < b.element.date : a.element.major != b.element.major ? a.element.major : a.offset < b.offset }.map(\.element)
}
func festivalsIn(_ year: Int) -> [Festival] { yearMemo(year) }
func festivalsOn(_ d: ISO) -> [Festival] { festivalsIn(yearOf(d)).filter { $0.date == d } }
func upcoming(_ d: ISO, _ n: Int = 5, majorOnly: Bool = false) -> [Festival] { let y = yearOf(d); return Array((festivalsIn(y) + festivalsIn(y + 1)).lazy.filter { $0.date >= d && (!majorOnly || $0.major) }.prefix(n)) }
func calcFor(_ id: String, _ y: Int) -> [ISO] { DEFS.first { $0.id == id }!.calc(y) }
