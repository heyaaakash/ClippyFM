import Foundation
import Carbon
import Combine

class Preferences: ObservableObject {
    static let shared = Preferences()
    
    private let defaults = UserDefaults.standard
    private var cancellables = Set<AnyCancellable>()
    
    // Keys
    private enum Keys {
        static let hotkey = "hotkey"
        static let hotkeyModifiers = "hotkeyModifiers"
        static let autoPaste = "autoPaste"
        static let maxItems = "maxItems"
        static let startAtLogin = "startAtLogin"
    }
    
    // MARK: - Hotkey
    
    @Published var hotkeyKeyCode: UInt32
    @Published var hotkeyModifiers: UInt32
    
    var hotkeyString: String {
        var result = ""
        
        // Build modifier string
        if hotkeyModifiers & UInt32(cmdKey) != 0 {
            result += "⌘"
        }
        if hotkeyModifiers & UInt32(shiftKey) != 0 {
            result += "⇧"
        }
        if hotkeyModifiers & UInt32(optionKey) != 0 {
            result += "⌥"
        }
        if hotkeyModifiers & UInt32(controlKey) != 0 {
            result += "⌃"
        }
        
        // Add key
        if let keyChar = keyCodeToString(hotkeyKeyCode) {
            result += keyChar
        }
        
        return result.isEmpty ? "Not Set" : result
    }
    
    // MARK: - Auto Paste
    
    @Published var autoPaste: Bool
    
    // MARK: - Max Items
    
    @Published var maxItems: Int
    
    // MARK: - Start at Login
    
    @Published var startAtLogin: Bool
    
    // MARK: - Initialization
    
    private init() {
        // Load saved values or use defaults
        let loadedHotkeyKeyCode = UInt32(defaults.integer(forKey: Keys.hotkey))
        let finalHotkeyKeyCode = loadedHotkeyKeyCode == 0 ? UInt32(kVK_ANSI_V) : loadedHotkeyKeyCode
        
        let loadedHotkeyModifiers = UInt32(defaults.integer(forKey: Keys.hotkeyModifiers))
        let finalHotkeyModifiers = loadedHotkeyModifiers == 0 ? UInt32(cmdKey | shiftKey) : loadedHotkeyModifiers
        
        let loadedAutoPaste = defaults.bool(forKey: Keys.autoPaste)
        
        let loadedMaxItems = defaults.integer(forKey: Keys.maxItems)
        let finalMaxItems = loadedMaxItems == 0 ? 15 : loadedMaxItems
        
        let loadedStartAtLogin = defaults.bool(forKey: Keys.startAtLogin)
        
        // Now assign to properties
        self.hotkeyKeyCode = finalHotkeyKeyCode
        self.hotkeyModifiers = finalHotkeyModifiers
        self.autoPaste = loadedAutoPaste
        self.maxItems = finalMaxItems
        self.startAtLogin = loadedStartAtLogin
        
        // Set default for maxItems if it was 0
        if loadedMaxItems == 0 {
            defaults.set(15, forKey: Keys.maxItems)
        }
        
        // Setup Combine subscriptions to save changes automatically
        setupObservers()
    }
    
    private func setupObservers() {
        $hotkeyKeyCode
            .dropFirst() // Skip initial value
            .sink { [weak self] value in
                self?.defaults.set(value, forKey: Keys.hotkey)
            }
            .store(in: &cancellables)
        
        $hotkeyModifiers
            .dropFirst()
            .sink { [weak self] value in
                self?.defaults.set(value, forKey: Keys.hotkeyModifiers)
            }
            .store(in: &cancellables)
        
        $autoPaste
            .dropFirst()
            .sink { [weak self] value in
                self?.defaults.set(value, forKey: Keys.autoPaste)
            }
            .store(in: &cancellables)
        
        $maxItems
            .dropFirst()
            .sink { [weak self] value in
                self?.defaults.set(value, forKey: Keys.maxItems)
            }
            .store(in: &cancellables)
        
        $startAtLogin
            .dropFirst()
            .sink { [weak self] value in
                self?.defaults.set(value, forKey: Keys.startAtLogin)
                self?.updateLoginItemStatus()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Helpers
    
    private func keyCodeToString(_ keyCode: UInt32) -> String? {
        switch Int(keyCode) {
        case kVK_ANSI_A: return "A"
        case kVK_ANSI_B: return "B"
        case kVK_ANSI_C: return "C"
        case kVK_ANSI_D: return "D"
        case kVK_ANSI_E: return "E"
        case kVK_ANSI_F: return "F"
        case kVK_ANSI_G: return "G"
        case kVK_ANSI_H: return "H"
        case kVK_ANSI_I: return "I"
        case kVK_ANSI_J: return "J"
        case kVK_ANSI_K: return "K"
        case kVK_ANSI_L: return "L"
        case kVK_ANSI_M: return "M"
        case kVK_ANSI_N: return "N"
        case kVK_ANSI_O: return "O"
        case kVK_ANSI_P: return "P"
        case kVK_ANSI_Q: return "Q"
        case kVK_ANSI_R: return "R"
        case kVK_ANSI_S: return "S"
        case kVK_ANSI_T: return "T"
        case kVK_ANSI_U: return "U"
        case kVK_ANSI_V: return "V"
        case kVK_ANSI_W: return "W"
        case kVK_ANSI_X: return "X"
        case kVK_ANSI_Y: return "Y"
        case kVK_ANSI_Z: return "Z"
        case kVK_ANSI_0: return "0"
        case kVK_ANSI_1: return "1"
        case kVK_ANSI_2: return "2"
        case kVK_ANSI_3: return "3"
        case kVK_ANSI_4: return "4"
        case kVK_ANSI_5: return "5"
        case kVK_ANSI_6: return "6"
        case kVK_ANSI_7: return "7"
        case kVK_ANSI_8: return "8"
        case kVK_ANSI_9: return "9"
        case kVK_Space: return "Space"
        case kVK_Return: return "⏎"
        case kVK_Tab: return "⇥"
        case kVK_Delete: return "⌫"
        case kVK_Escape: return "⎋"
        case kVK_LeftArrow: return "←"
        case kVK_RightArrow: return "→"
        case kVK_UpArrow: return "↑"
        case kVK_DownArrow: return "↓"
        default: return nil
        }
    }
    
    private func updateLoginItemStatus() {
        if #available(macOS 13.0, *) {
            // Use SMAppService for macOS 13+
            // Note: This requires proper entitlements and setup
            // For now, we'll just save the preference
            // Implementation would require SMAppService configuration
        } else {
            // For older macOS versions, use LSSharedFileList
            // This is a simplified placeholder
        }
    }
}
