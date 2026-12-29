@testable import Core
import CoreText
import Foundation
/// The app's two typefaces: Instrument Serif for titles and Inter for the rest. Letters neither has come from macOS.
enum Letters {
  nonisolated(unsafe) static var folder: URL? = Bundle.main.resourceURL?.appendingPathComponent("Fonts")
  private static func load(_ n: String) -> CTFontDescriptor? { guard let f = folder?.appendingPathComponent(n + ".woff2"), FileManager.default.fileExists(atPath: f.path) else { return nil }; return (CTFontManagerCreateFontDescriptorsFromURL(f as CFURL) as? [CTFontDescriptor])?.first }
  private static let inter = load("inter-latin-wght-normal"), interMore = load("inter-latin-ext-wght-normal"), serif = load("instrument-serif-latin-400-normal"), serifMore = load("instrument-serif-latin-ext-400-normal"), italic = load("instrument-serif-latin-400-italic"), italicMore = load("instrument-serif-latin-ext-400-italic")
  private static func weigh(_ d: CTFontDescriptor?, _ w: Double) -> CTFontDescriptor? { d.map { CTFontDescriptorCreateCopyWithAttributes($0, [kCTFontVariationAttribute: [2003265652: w]] as CFDictionary) } }
  nonisolated(unsafe) private static var made: [String: CTFont] = [:]; private static let lock = NSLock()
  /// `tab` gives figures that all take the same room.
  static func sans(_ size: Double, _ weight: Double = 450, tab: Bool = false) -> CTFont { keep("s\(size)/\(weight)/\(tab)") { guard let d = weigh(inter, weight) else { return CTFontCreateUIFontForLanguage(.system, size, nil)! }
    // Inter's own softer "l" and round quotes, as in the rest of the app.
    let f: [[CFString: Any]] = [[kCTFontOpenTypeFeatureTag: "cv11", kCTFontOpenTypeFeatureValue: 1], [kCTFontOpenTypeFeatureTag: "ss03", kCTFontOpenTypeFeatureValue: 1]] + (tab ? [[kCTFontOpenTypeFeatureTag: "tnum", kCTFontOpenTypeFeatureValue: 1]] : []); return CTFontCreateWithFontDescriptor(CTFontDescriptorCreateCopyWithAttributes(d, [kCTFontFeatureSettingsAttribute: f, kCTFontCascadeListAttribute: [weigh(interMore, weight)].compactMap { $0 }] as CFDictionary), size, nil) } }
  static func serif(_ size: Double, italic it: Bool = false) -> CTFont { keep("t\(size)/\(it)") { guard let d = it ? italic : serif else { return CTFontCreateWithName("Georgia" as CFString, size, nil) }; return CTFontCreateWithFontDescriptor(CTFontDescriptorCreateCopyWithAttributes(d, [kCTFontCascadeListAttribute: [it ? italicMore : serifMore].compactMap { $0 }] as CFDictionary), size, nil) } }
  private static func keep(_ k: String, _ f: () -> CTFont) -> CTFont { lock.lock(); defer { lock.unlock() }; if let x = made[k] { return x }; let x = f(); made[k] = x; return x }
  /// From the short way of writing it: "italic 400 17px 'Instrument Serif'".
  static func from(_ s: String) -> CTFont { let size = rx(#"([\d.]+)px"#).match(s)?[1].flatMap(Double.init) ?? 12; if s.contains("Serif") { return serif(size, italic: s.contains("italic")) }; if s.contains("Inter") { return sans(size, rx(#"\b(\d{3})\b"#).match(s)?[1].flatMap(Double.init) ?? 400) }; return CTFontCreateUIFontForLanguage(.system, size, nil)! }
}
struct Measure { let width: Double }
extension C {
  private func line(_ s: String) -> (CTLine, Double) { let l = CTLineCreateWithAttributedString(NSAttributedString(string: s, attributes: [.init(kCTFontAttributeName as String): Letters.from(font), .init(kCTForegroundColorFromContextAttributeName as String): true])); return (l, CTLineGetTypographicBounds(l, nil, nil, nil)) }
  func measureText(_ s: String) -> Measure { Measure(width: line(s).1) }
  func fillText(_ s: String, _ x: Double, _ y: Double, _ most: Double = .infinity) { let (l, full) = line(s), w = min(full, most), f = Letters.from(font), up = textBaseline == "middle" ? (CTFontGetAscent(f) - CTFontGetDescent(f)) / 2 : 0; cg.saveGState(); cg.translateBy(x: x - (textAlign == "center" ? w / 2 : textAlign == "right" ? w : 0), y: y + up); cg.scaleBy(x: full > most ? most / full : 1, y: -1); cg.textMatrix = .identity; cg.textPosition = .zero; CTLineDraw(l, cg); cg.restoreGState() }
}
