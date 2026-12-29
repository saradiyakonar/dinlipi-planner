import AppKit
import Carbon.HIToolbox
@testable import Core
/// Control, Option and D open "Tell Dinlipi" from any app. macOS passes on only this one combination, so nothing else that's typed is ever seen.
final class Anywhere { static let shared = Anywhere(); private var key: EventHotKeyRef?, ear: EventHandlerRef?
  func set(_ on: Bool) { if TEST { return }; if !on { if let k = key { UnregisterEventHotKey(k); key = nil }; return }; if key != nil { return }
    if ear == nil { var t = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed)); InstallEventHandler(GetEventDispatcherTarget(), { _, _, _ in DispatchQueue.main.async { MainActor.assumeIsolated { if store.ready && S.profile.onboarded { Menus.run("tell") } } }; return noErr }, 1, &t, nil, &ear) }
    RegisterEventHotKey(UInt32(kVK_ANSI_D), UInt32(controlKey | optionKey), EventHotKeyID(signature: OSType(0x444E4C50), id: 1), GetEventDispatcherTarget(), 0, &key) } }
