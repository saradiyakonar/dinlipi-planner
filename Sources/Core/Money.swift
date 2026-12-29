import Foundation
/// 1,25,000: threes, then twos.
func group(_ n: Int) -> String { let s = String(abs(n)); guard s.count > 3 else { return s }; var head = String(s.dropLast(3)), out = "," + s.suffix(3); while head.count > 2 { out = "," + head.suffix(2) + out; head = String(head.dropLast(2)) }; return head + out }
func inr(_ n: Double) -> String { let a = abs(n), sign = n < 0 ? "−" : ""; if a == a.rounded() { return "\(sign)₹\(group(Int(a)))" }; let c = Int((a * 100).rounded()); return "\(sign)₹\(group(c / 100)).\(p2(c % 100))" }
/// Short form in lakhs and crores: ₹12,400 · ₹1.25 lakh · ₹3.4 crore
func inrShort(_ n: Double) -> String { let a = abs(n), s = n < 0 ? "−" : ""; if round2(a / 1e5) >= 100 { return "\(s)₹\(num(round2(a / 1e7))) crore" }; if jsRound(a) >= 100000 { return "\(s)₹\(num(round2(a / 1e5))) lakh" }; return "\(s)₹\(group(Int(a.rounded())))" }
struct Cat: Equatable, Identifiable { let id: String, name: String, icon: String, hue: Double; var words: [String] = []; init(_ id: String, _ name: String, _ icon: String, _ hue: Double, _ w: String = "") { self.id = id; self.name = name; self.icon = icon; self.hue = hue; words = w.isEmpty ? [] : w.parts(" ") } }
let CATS: [Cat] = [
  Cat("groceries", "Groceries & bazaar", "basket", 145, "grocery groceries sabzi sobji vegetables veg bazaar bazar bajar kirana mudi milk doodh dudh blinkit zepto bigbasket instamart fish machh mach chicken eggs fruit rice atta dal"),
  Cat("food", "Chai & eating out", "coffee", 45, "chai cha tea coffee lunch dinner breakfast snacks phuchka puchka fuchka momo momos ramen pasta shake matcha boba pizza burger burgers fries maggi shawarma roll biryani swiggy zomato restaurant cafe mishti sweets jhalmuri dosa samosa singara"),
  Cat("fun", "Going out", "ticket", 300, "movie movies cinema gig concert show party bowling turf game club inox pvr bookmyshow museum trip"),
  Cat("travel", "Auto, metro & travel", "train", 230, "auto metro cab uber ola rapido taxi bus train petrol diesel fuel toto rickshaw irctc flight ticket fastag parking tram"),
  Cat("home", "Rent & home", "home", 25, "rent maintenance furniture repair plumber electrician society"),
  Cat("bills", "Bills & recharge", "zap", 85, "recharge electricity cesc wbsedcl broadband wifi internet gas cylinder jio airtel vi dth mobile bill"),
  Cat("subs", "Subscriptions", "play", 265, "netflix hotstar spotify prime youtube icloud subscription"), Cat("help", "Household help", "heart", 350, "maid cook help driver didi mashi dhobi laundry"),
  Cat("books", "Books & study", "book", 285, "book books boi kindle course stationery tuition fees pen notebook college"), Cat("health", "Health", "health", 175, "medicine medicines doctor pharmacy gym yoga hospital test apollo dentist"),
  Cat("shopping", "Shopping", "bag", 320, "clothes saree sari kurta kurti shoes amazon flipkart myntra nykaa zudio thrift sneakers skincare shopping"), Cat("puja", "Festivals & gifts", "gift", 60, "gift gifts birthday flowers pujo puja chanda diwali eid christmas rakhi holi donation"),
  Cat("family", "Family", "users", 10, "family parents maa ma baba kids school mom dad"), Cat("emi", "EMI & loans", "repeat", 205, "emi loan"), Cat("invest", "SIP & savings", "sprout", 155, "sip mutual ppf fd rd nps gold savings invest"), Cat("other", "Everything else", "dots", 260),
]
let INCOME = Cat("income", "Money in", "in", 155)
func catOf(_ id: String) -> Cat { CATS.first { $0.id == id } ?? (id == "income" ? INCOME : CATS.last!) }
private let MODES: [String: Mode] = ["upi": .upi, "gpay": .upi, "phonepe": .upi, "paytm": .upi, "bhim": .upi, "cash": .cash, "card": .card, "credit": .card, "debit": .card, "bank": .bank, "neft": .bank, "netbanking": .bank, "imps": .bank]
private let INWORDS = Set("salary sal stipend refund refunded received income freelance freelancing cashback bonus interest credited earned earnings paycheck paycheque payday wage wages reimbursed reimbursement dividend allowance scholarship incentive".parts(" "))
private let INPHRASE = Rx(#"^\s*\+|\b(pocket money|got paid|paid me|client paid|client payment)\b"#, "i")
// Every number that isn't a quantity ("2 kg", "1 litre"); a ₹ sign wins, otherwise the largest is the price.
private let PRICE = Rx(#"(₹\s*)?(?<![\w.,])(\d[\d,]*(?:\.\d{1,2})?)\s*(k|lakhs?|lacs?|cr|crores?)?(?![\w.]*\w)(?!\s*(?:kgs?|gms?|g|grams?|ml|l|litres?|liters?|pcs?|pieces?|dozen|packets?|plates?|x)\b)"#, "i")
struct Spend: Equatable { var amount: Double, type: Flow, cat: String, mode: Mode, note: String }
/// `said` is for when it's already clear which way the money went. Reads quick entries like "120 chai upi", "₹1,250 books card", "2.5k cab", "1.2 lakh salary".
func parseSpend(_ input: String, _ said: Flow? = nil) -> Spend? {
  let s = rx(#"\brs\.?\s*(?=\d)|\binr\s*(?=\d)"#, "i").sub(rx(#"(\d)\s*\/-"#).sub(rx(#"^\+\s*"#).sub(input.trim, ""), "$1"), "₹")
  let found = PRICE.all(s).map { m -> (v: Double, r: NSRange, rupee: Bool) in let u = (m[3] ?? "").low, k = u == "k" ? 1e3 : u.hasPrefix("l") ? 1e5 : u.hasPrefix("c") ? 1e7 : 1; return ((Double(m[2]!.replacingOccurrences(of: ",", with: "")) ?? 0) * k, m.range, m[1] != nil) }
  guard let best = steady(found, { $0.rupee != $1.rupee ? ($0.rupee ? -1 : 1) : cmp($1.v, $0.v) }).first else { return nil }
  let amount = round2(best.v); if !(amount > 0) || amount > 1e11 { return nil }
  let rest = rx(#"\s+"#).sub((s as NSString).replacingCharacters(in: best.r, with: " ").replacingOccurrences(of: "₹", with: " "), " ").trim; var mode = Mode.upi, keep: [String] = []
  for w in rest.parts(" ") where !w.isEmpty { let k = rx("[^a-z]").sub(w.low, ""); if let m = MODES[k] { mode = m } else if !["on", "for", "via", "by", "from", "at"].contains(k) || !keep.isEmpty { keep.append(w) } }
  while let l = keep.last, ["via", "by", "on", "for", "from", "at", "in"].contains(l.low) { keep.removeLast() }
  let words = keep.map { rx("[^a-z]").sub($0.low, "") }, note = keep.joined(separator: " ").cap
  if said.map({ $0 == .in }) ?? (INPHRASE.test(input) || words.contains(where: INWORDS.contains)) { return Spend(amount: amount, type: .in, cat: "income", mode: mode == .upi && !rx("upi|gpay|phonepe|paytm", "i").test(rest) ? .bank : mode, note: note) }
  return Spend(amount: amount, type: .out, cat: CATS.first { c in words.contains(where: c.words.contains) }?.id ?? "other", mode: mode, note: note)
}
/// Indian financial year that contains the date: 2026-12-24 → 2026 (April 2026 – March 2027).
func fyOf(_ d: ISO) -> Int { monthOf(d) >= 4 ? yearOf(d) : yearOf(d) - 1 }
func fyLabel(_ y: Int) -> String { "\(y)–\(p2((y + 1) % 100))" }
