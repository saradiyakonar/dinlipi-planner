import AppKit
@testable import Pictures
@testable import Links
// Claude Code starts this same app with "claude-tools" to read and add to the planner, with no window at all.
if CommandLine.arguments.dropFirst().contains("claude-tools") { let done = DispatchSemaphore(value: 0); Task.detached { await serveClaude(Mac.dir, git: realGit); done.signal() }; done.wait(); exit(0) }
// Run straight from the project, the fonts are still in it rather than in the app.
if let f = ENV["DINLIPI_FONTS"] { Letters.folder = URL(fileURLWithPath: f) }
// Thin scrollbars that show while scrolling, whatever's plugged in.
UserDefaults.standard.setVolatileDomain(["AppleShowScrollBars": "WhenScrolling"], forName: UserDefaults.argumentDomain)
if QUIET { NSApplication.shared.setActivationPolicy(.accessory) } else { NSApplication.shared.setActivationPolicy(.regular) }
NSApplication.shared.delegate = host
NSApplication.shared.run()
