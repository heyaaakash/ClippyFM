import AppKit
import Carbon
import CoreGraphics
import Foundation

@main
struct HotkeyChecks {
    static func main() {
        let suite = UserDefaults(suiteName: "ClippyFM.IsolatedChecks")!
        suite.removePersistentDomain(forName: "ClippyFM.IsolatedChecks")
        suite.set(0, forKey: "hotkey")
        suite.set(0, forKey: "hotkeyModifiers")
        defer { suite.removePersistentDomain(forName: "ClippyFM.IsolatedChecks") }
        let preferences = Preferences.shared
        precondition(preferences.hotkeyKeyCode == UInt32(kVK_ANSI_A), "Key code zero must survive reload")
        precondition(preferences.hotkeyModifiers == 0, "Saved modifier value zero must survive reload")
        precondition(preferences.hotkeyString == "A")
        preferences.hotkeyKeyCode = UInt32(kVK_ANSI_V)
        preferences.hotkeyModifiers = UInt32(cmdKey | shiftKey)
        let handler = GlobalHotKey(handler: {})
        let event = CGEvent(keyboardEventSource: nil, virtualKey: CGKeyCode(kVK_ANSI_V), keyDown: true)!
        event.flags = [.maskCommand, .maskShift]
        precondition(handler.matches(event: event), "Recorded modifiers should match the corresponding event")
        event.flags = [.maskCommand]
        precondition(!handler.matches(event: event), "Missing modifiers must not match")
        event.flags = [.maskCommand, .maskShift, .maskAlternate]
        precondition(!handler.matches(event: event), "Extra modifiers must not match")
        preferences.hotkeyKeyCode = 122
        precondition(preferences.hotkeyString.contains("Key 122"), "Unknown keys must remain visible")
        print("Global shortcut preference and matching checks passed")
    }
}
