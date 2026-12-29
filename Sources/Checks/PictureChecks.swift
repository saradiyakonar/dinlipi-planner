@testable import Core
import CoreGraphics
import Foundation
import ImageIO
@testable import Pictures
/// Draws every picture and holds it against the older app's, file by file.
private func open(_ p: String) -> CGImage? { CGImageSourceCreateWithURL(URL(fileURLWithPath: p) as CFURL, nil).flatMap { CGImageSourceCreateImageAtIndex($0, 0, nil) } }
private func save(_ i: CGImage, _ p: String) { let d = CGImageDestinationCreateWithURL(URL(fileURLWithPath: p) as CFURL, "public.png" as CFString, 1, nil)!; CGImageDestinationAddImage(d, i, nil); CGImageDestinationFinalize(d) }
/// Small enough that a line half a dot to one side doesn't count, big enough that a missing leaf does.
private func small(_ i: CGImage, _ w: Int, _ h: Int) -> [Double] { var px = [UInt8](repeating: 0, count: w * h * 4); let c = CGContext(data: &px, width: w, height: h, bitsPerComponent: 8, bytesPerRow: w * 4, space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!; c.interpolationQuality = .high; c.draw(i, in: CGRect(x: 0, y: 0, width: w, height: h)); return px.map(Double.init) }
func pictureChecks(_ dir: String, _ only: String) -> Int {
  Letters.folder = URL(fileURLWithPath: #filePath).deletingLastPathComponent().appendingPathComponent("../../Fonts").standardizedFileURL
  let fm = FileManager.default, out = dir + "/swift"; try? fm.createDirectory(atPath: out, withIntermediateDirectories: true); var rows: [(String, Double, Double, Double)] = [], missing: [String] = []
  func hold(_ n: String, _ f: () -> Pictures.Pic) { if !only.isEmpty && !n.contains(only) { return }; let t0 = DispatchTime.now().uptimeNanoseconds, p = f(); p.done(); let ms = Double(DispatchTime.now().uptimeNanoseconds - t0) / 1e6; guard let mine = p.image else { missing.append(n); return }; save(mine, "\(out)/\(n).png"); guard let his = open("\(dir)/ts/\(n).png") else { missing.append(n); return }
    if his.width != mine.width || his.height != mine.height { rows.append((n + " (size \(his.width)×\(his.height), not \(mine.width)×\(mine.height))", 99, 100, ms)); return }
    let w = his.width / 5, h = his.height / 5, a = small(his, w, h), b = small(mine, w, h); var sum = 0.0, far = 0; for i in 0..<w * h { let j = i * 4; var d: Double = abs(a[j] - b[j]); d += abs(a[j + 1] - b[j + 1]); d += abs(a[j + 2] - b[j + 2]); d /= 3; sum += d; if d > 20 { far += 1 } }; rows.append((n, sum / Double(w * h), Double(far) / Double(w * h) * 100, ms)) }
  for id in SCENE_ORDER { for (tod, done) in [("morning", 6), ("noon", 6), ("evening", 6), ("night", 6), ("evening", 10)] { hold("scene-\(id)-\(tod)\(done == 10 ? "-all" : "")") { chance = rng(42); let s = Stage(), p = Pictures.Pic(2360, 680, opaque: true); s.size(1180, 340, 2); s.setItems((0..<10).map { ItemIn(id: "h\($0)", label: "Habit \($0)", sub: "", done: $0 < done) }); s.set(SCENES[id]!, tod, 0.45); chance = rng(42); for _ in 0..<45 { s.paint(p.c, 1 / 30, at: 2) }; return p } } }
  for key in FOCUS.keys.sorted() { hold("story-\(key)") { let p = Pictures.Pic(600, 960); p.c.scale(1.5, 1.5); chance = rng(42); paintStory(p.c, key, 400, 640, 3); return p }; hold("bubble-\(key)") { let p = Pictures.Pic(204, 204); p.c.scale(3, 3); paintBubble(p.c, key, 68, 3); return p } }
  let foods: [(String, [String])] = [("Prawn curry with tomato and egg", ["prawns", "tomato", "onion", "egg", "green chilli", "lemon"]), ("Mango and strawberry treat", ["mango", "strawberries", "blueberries", "milk", "nuts", "chocolate"]), ("Chicken and mushroom", ["chicken", "mushroom", "pepper", "spring onion", "garlic", "potato", "paneer", "peas", "corn"])]
  for (i, d) in DISH_KINDS.enumerated() { for a in ["card", "cover"] { hold("food-\(d.id)-\(a)") { illustrate(Painting(name: foods[i % 3].0, items: foods[i % 3].1, as: a, seed: Double(i * 7 + 3), dish: d.id), a == "card" ? 720 : 1260) } } }
  for r in rows.sorted(by: { $0.2 > $1.2 }).prefix(30) { print(String(format: "%@  off by %.2f, %.2f%% far off, %.0f ms", r.0, r.1, r.2, r.3)) }
  print("\(rows.count) pictures, mean \(String(format: "%.2f", rows.map(\.1).reduce(0, +) / Double(max(1, rows.count)))), \(rows.filter { $0.2 > 1.5 }.count) to look at; no older picture for \(missing.count)"); return rows.filter { $0.2 > 1.5 }.count + missing.count
}
