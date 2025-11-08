import Carbon
import Cocoa

final class GlobalHotKey {
    typealias Handler = () -> Void

    private var hotKeyReference: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?
    private let handler: Handler

    init(handler: @escaping Handler) {
        self.handler = handler
    }

    func registerHotKey() {
        unregisterHotKey()

        var eventTap: EventTypeSpec = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        let callback: EventHandlerUPP = { _, _, userData in
            guard let userData else { return noErr }
            let hotKey = Unmanaged<GlobalHotKey>.fromOpaque(userData).takeUnretainedValue()
            hotKey.handler()
            return noErr
        }

        let selfPointer = Unmanaged.passUnretained(self).toOpaque()
        let status = InstallEventHandler(GetEventDispatcherTarget(), callback, 1, &eventTap, selfPointer, &eventHandler)

        if status != noErr {
            NSLog("GlobalHotKey: Failed to install event handler (%d)", status)
            return
        }

        // Get hotkey from preferences
        let preferences = Preferences.shared
        let keyCode = preferences.hotkeyKeyCode
        let modifiers = preferences.hotkeyModifiers

        let hotKeyID = EventHotKeyID(signature: OSType(0x47684B79), id: UInt32(1)) // 'GhKy'
        let registrationStatus = RegisterEventHotKey(
            keyCode,
            modifiers,
            hotKeyID,
            GetEventDispatcherTarget(),
            0,
            &hotKeyReference
        )

        if registrationStatus != noErr {
            NSLog("GlobalHotKey: Failed to register hot key (%d)", registrationStatus)
        }

        // Registering a hot key does not require accessibility permissions, but
        // actually performing paste actions on behalf of the user might. Prompt
        // them in-app when you first attempt to synthesize paste events.
    }

    func unregisterHotKey() {
        if let hotKeyReference {
            UnregisterEventHotKey(hotKeyReference)
            self.hotKeyReference = nil
        }

        if let eventHandler {
            RemoveEventHandler(eventHandler)
            self.eventHandler = nil
        }
    }

    deinit {
        unregisterHotKey()
    }
}

