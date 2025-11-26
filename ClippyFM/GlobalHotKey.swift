import Carbon
import Cocoa
import CoreGraphics

final class GlobalHotKey {
    typealias Handler = () -> Void

    private var hotKeyReference: EventHotKeyRef?
    private var eventHandler: EventHandlerRef?
    
    // Event Tap variables
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    
    private let handler: Handler

    init(handler: @escaping Handler) {
        self.handler = handler
    }

    func registerHotKey() {
        unregisterHotKey()

        // Try to use Event Tap if we have accessibility permissions (more robust override)
        if AXIsProcessTrusted() {
            if setupEventTap() {
                NSLog("GlobalHotKey: Successfully registered using CGEventTap")
                return
            }
            NSLog("GlobalHotKey: Failed to setup CGEventTap, falling back to Carbon")
        } else {
            NSLog("GlobalHotKey: Accessibility not trusted, using Carbon hotkey")
        }

        registerCarbonHotKey()
    }
    
    private func registerCarbonHotKey() {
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
    }
    
    private func setupEventTap() -> Bool {
        let eventMask = (1 << CGEventType.keyDown.rawValue)
        let selfPointer = Unmanaged.passUnretained(self).toOpaque()
        
        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: CGEventMask(eventMask),
            callback: { proxy, type, event, refcon in
                guard let refcon = refcon else { return Unmanaged.passUnretained(event) }
                let hotKey = Unmanaged<GlobalHotKey>.fromOpaque(refcon).takeUnretainedValue()
                
                if type == .keyDown {
                    if hotKey.matches(event: event) {
                        DispatchQueue.main.async {
                            hotKey.handler()
                        }
                        return nil // Consume the event
                    }
                }
                return Unmanaged.passUnretained(event)
            },
            userInfo: selfPointer
        ) else {
            return false
        }
        
        self.eventTap = tap
        self.runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        CFRunLoopAddSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        
        return true
    }
    
    func matches(event: CGEvent) -> Bool {
        let preferences = Preferences.shared
        let targetKeyCode = Int64(preferences.hotkeyKeyCode)
        let targetModifiers = preferences.hotkeyModifiers
        
        let eventKeyCode = event.getIntegerValueField(.keyboardEventKeycode)
        let eventFlags = event.flags
        
        // Check key code
        guard eventKeyCode == targetKeyCode else { return false }
        
        // Check modifiers
        // Convert Carbon modifiers to CGEventFlags logic
        var matches = true
        
        // Command
        let hasCommand = eventFlags.contains(.maskCommand)
        let wantsCommand = (targetModifiers & UInt32(cmdKey)) != 0
        if hasCommand != wantsCommand { matches = false }
        
        // Shift
        let hasShift = eventFlags.contains(.maskShift)
        let wantsShift = (targetModifiers & UInt32(shiftKey)) != 0
        if hasShift != wantsShift { matches = false }
        
        // Option
        let hasOption = eventFlags.contains(.maskAlternate)
        let wantsOption = (targetModifiers & UInt32(optionKey)) != 0
        if hasOption != wantsOption { matches = false }
        
        // Control
        let hasControl = eventFlags.contains(.maskControl)
        let wantsControl = (targetModifiers & UInt32(controlKey)) != 0
        if hasControl != wantsControl { matches = false }
        
        return matches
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
        
        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetCurrent(), runLoopSource, .commonModes)
            self.runLoopSource = nil
        }
        
        if eventTap != nil {
            // CFMachPortInvalidate(eventTap) // Not strictly necessary if we release it, but good practice
            self.eventTap = nil
        }
    }

    deinit {
        unregisterHotKey()
    }
}

