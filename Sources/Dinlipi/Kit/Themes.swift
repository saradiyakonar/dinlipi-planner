import SwiftUI
@testable import Core
@testable import Pictures
/// A set of colours. `h` tints the paper and the words, `a` is the colour of buttons and whatever's chosen. `k` and `j` say how strong each is.
struct Theme: Identifiable { let id: String, name: String, about: String, h: Double, a: Double; var k = 1.0, j = 1.0, dark: Double? }
let THEMES: [Theme] = [
  Theme(id: "gur", name: "Nolen gur", about: "Warm brown and cream", h: 72, a: 52, k: 1.1, j: 0.8, dark: 60), Theme(id: "clay", name: "Terracotta", about: "Baked earth", h: 45, a: 35, k: 1.05, dark: 35), Theme(id: "haldi", name: "Haldi", about: "Turmeric and sun", h: 95, a: 78, k: 1.25, j: 0.85, dark: 85),
  Theme(id: "matcha", name: "Matcha", about: "Quiet green", h: 125, a: 140, k: 1.1, j: 0.8, dark: 140), Theme(id: "plants", name: "Plant shelf", about: "Deep leaf green", h: 155, a: 158, dark: 160), Theme(id: "sea", name: "Sea glass", about: "Cool blue-green", h: 195, a: 192, dark: 200),
  Theme(id: "rain", name: "First rain", about: "Slate and sky", h: 235, a: 240, k: 0.9, dark: 245), Theme(id: "indigo", name: "Indigo", about: "Block-print blue", h: 272, a: 268, dark: 270), Theme(id: "lavender", name: "Lavender", about: "Soft violet", h: 305, a: 302, dark: 300),
  Theme(id: "rani", name: "Rani pink", about: "Loud, on purpose", h: 350, a: 355, k: 1.1, j: 1.2, dark: 345), Theme(id: "jam", name: "Berry jam", about: "Wine red", h: 15, a: 12, k: 0.9, dark: 5), Theme(id: "ink", name: "Ink and paper", about: "Black, white, and nothing else", h: 80, a: 80, k: 0.12, j: 0.08, dark: 80)]
/// What the user has chosen, or nothing when the colours follow the picture.
func themeNow() -> Theme? { guard let y = S.settings.style, let t = y.theme else { return nil }; if t == "own" { let h = y.hue ?? 265; return Theme(id: "own", name: "Your own", about: "", h: h, a: h, dark: h) }; return THEMES.first { $0.id == t } }
/// Rounder or squarer, everywhere at once: every corner in the app is asked for through here.
func RoundedRectangle(cornerRadius r: Double) -> SwiftUI.RoundedRectangle { SwiftUI.RoundedRectangle(cornerRadius: r * T.r) }
enum Voice: String, CaseIterable { case serif, plain, book, round
  var name: String { switch self { case .serif: return "Handsome"; case .plain: return "Clean"; case .book: return "Bookish"; case .round: return "Rounded" } }
  /// How big it runs next to the first one, and half the height of its capitals, so any of them sits in the middle of its line.
  var k: Double { switch self { case .serif: return 1; case .plain: return 0.84; case .book: return 0.88; case .round: return 0.87 } }
  var mid: Double { switch self { case .serif: return 0.34; case .plain: return 0.36377; case .book: return 0.354; case .round: return 0.3525 } }
  private static var made: [String: CTFont] = [:]
  func font(_ size: Double, _ it: Bool) -> CTFont { switch self { case .serif: return Letters.serif(size, italic: it); case .plain: return Letters.sans(size * k, 620)
    case .book, .round: let key = "\(rawValue)\(size)\(it)"; if let f = Voice.made[key] { return f }; let base = NSFont.systemFont(ofSize: size * k, weight: self == .book ? .medium : .semibold), d = base.fontDescriptor.withDesign(self == .book ? .serif : .rounded) ?? base.fontDescriptor, f = NSFont(descriptor: it ? d.withSymbolicTraits(.italic) : d, size: size * k) ?? base; Voice.made[key] = f; return f } } }
