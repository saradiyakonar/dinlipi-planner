@testable import Core
import CoreGraphics
import Foundation
@testable import Pictures
/// Watches the koi for three minutes, with and without a pointer over the pond. They should wander all over it, not go round and round.
func koiChecks(_ only: Int?) -> Int {
  var bad = 0
  if only != 3 { for (name, over) in [("alone", 0), ("pointer resting", 1), ("pointer moving about", 2)] where only == nil || only == over {
    chance = rng(42); let s = Stage(), p = Pictures.Pic(1180, 340, opaque: true); s.size(1180, 340, 1); s.setItems((0..<12).map { ItemIn(id: "h\($0)", label: "Habit \($0)", sub: "", done: $0 < 7) }); s.set(SCENES["pond"]!, "night", 0.45)
    var track: [[[Double]]] = []; koiSeen = { track.append($0) }; defer { koiSeen = nil }
    for i in 0..<5400 { let t = Double(i) / 30; s.pointer(over == 2 ? 590 + 380 * sin(t * 0.31) : 640, over == 2 ? 170 + 90 * sin(t * 0.47) : 170, over > 0); s.paint(p.c, 1 / 30) }
    let n = track[0].count; var circles = 0, windows = 0, spread = 0.0, fastest = 0.0, out = 0, small = 1e9, close = 0
    for k in 0..<n {
      let a = track.map { $0[k] }; var turned = [0.0]; for i in 1..<a.count { var d = a[i][2] - a[i - 1][2]; while d > .pi { d -= 2 * .pi }; while d < -.pi { d += 2 * .pi }; turned.append(turned[i - 1] + d); fastest = max(fastest, abs(d) * 30) }
      // One full circle the same way inside 20 seconds.
      for w in stride(from: 0, to: a.count - 600, by: 150) { windows += 1; if abs(turned[w + 600] - turned[w]) > 2 * .pi { circles += 1 } }
      let cells = Set(a.map { Int($0[0] / 118) * 10 + Int($0[1] / 113) }).count; spread += Double(cells) / Double(n); small = min(small, Double(cells)); out += a.filter { $0[0] < -10 || $0[0] > 1190 || $0[1] < -10 || $0[1] > 350 }.count
    }
    for f in track { for i in 0..<n { for j in 0..<i where hypot(f[i][0] - f[j][0], f[i][1] - f[j][1]) < 14 { close += 1 } } }
    let share = Double(circles) / Double(windows) * 100, ok = share < 4 && spread > 13 && small >= 8 && out == 0; if !ok { bad += 1 }
    print("koi, \(name): \(ok ? "ok" : "FAIL"), \(String(format: "circling %.0f%% of the time, each saw %.0f of 30 parts of the pond (least %.0f), turned at most %.1f a second, on top of each other %.1f%%", share, spread, small, fastest, Double(close) / Double(track.count * n) * 100)), \(out) times outside")
  }
  }
  // Food dropped in the water should bring one over within a few seconds.
  if only == nil || only == 3 {
    chance = rng(7); let s = Stage(), p = Pictures.Pic(1180, 340, opaque: true); s.size(1180, 340, 1); s.setItems([ItemIn(id: "h", label: "Habit", sub: "", done: false)]); s.set(SCENES["pond"]!, "night", 0.45); var now: [[Double]] = []; koiSeen = { now = $0 }; defer { koiSeen = nil }; var eaten = 0
    for n in 0..<10 { let x = 200.0 + Double(n) * 85, y = n % 2 == 0 ? 110.0 : 230; for _ in 0..<60 { s.paint(p.c, 1 / 30) }; s.click(x, y); for _ in 0..<240 { s.paint(p.c, 1 / 30); if now.contains(where: { hypot($0[0] - x, $0[1] - y) < 12 }) { eaten += 1; break } } }
    print("koi, fed: \(eaten > 7 ? "ok" : "FAIL"), \(eaten) of 10 crumbs reached within 8 seconds"); if eaten < 8 { bad += 1 }
  }
  return bad
}
