// swift-tools-version: 6.2
import PackageDescription
// Core and Pictures keep plain, internal names; the app and the checks see them through @testable, which needs this flag in release builds too.
let mine: [SwiftSetting] = [.swiftLanguageMode(.v5), .unsafeFlags(["-enable-testing"])]
let package = Package(name: "Dinlipi", platforms: [.macOS(.v26)], targets: [
  .target(name: "Core", swiftSettings: mine),
  .target(name: "Pictures", dependencies: ["Core"], swiftSettings: mine),
  .target(name: "Links", dependencies: ["Core"], swiftSettings: mine),
  .executableTarget(name: "Dinlipi", dependencies: ["Core", "Pictures", "Links"], swiftSettings: mine),
  .executableTarget(name: "Checks", dependencies: ["Core", "Pictures", "Links"], swiftSettings: mine),
])
