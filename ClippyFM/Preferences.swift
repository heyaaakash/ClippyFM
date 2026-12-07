import Foundation
import CoreGraphics
import Carbon
import Combine
import ServiceManagement

class Preferences: ObservableObject {
    static let shared = Preferences()
    
    #if CLIPPYFM_SCREENSHOTS
    private let defaults = UserDefaults(suiteName: "ClippyFM.ScreenshotFixtures")!
    #elseif CLIPPYFM_TESTS
    private let defaults = UserDefaults(suiteName: "ClippyFM.IsolatedChecks")!
    #else
    private let defaults = UserDefaults.standard
    #endif
    private var cancellables = Set<AnyCancellable>()
    
    // Keys
    private enum Keys {
        static let hotkey = "hotkey"
        static let hotkeyModifiers = "hotkeyModifiers"
        static let autoPaste = "autoPaste"
        static let maxItems = "maxItems"
        static let startAtLogin = "startAtLogin"
        static let enableSoundEffect = "enableSoundEffect"
        static let stopSoundInFocusMode = "stopSoundInFocusMode"
        static let autoDismiss = "autoDismiss"
        static let gridDensity = "gridDensity"
        static let storagePolicy = "storagePolicy"
        static let preferredView = "preferredView"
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
        result += keyCodeToString(hotkeyKeyCode) ?? "Key \(hotkeyKeyCode)"
        
        return result.isEmpty ? "Not Set" : result
    }
    
    // MARK: - Auto Paste
    
    @Published var autoPaste: Bool

    // MARK: - Sound
    @Published var enableSoundEffect: Bool
    @Published var stopSoundInFocusMode: Bool
    
    // MARK: - Max Items
    
    @Published var maxItems: Int
    
    // MARK: - Start at Login
    
    @Published var startAtLogin: Bool
    
    // MARK: - Auto Dismiss
    
    @Published var autoDismiss: Bool
    
    // MARK: - Grid Density
    
    @Published var gridDensity: GridDensity

    // MARK: - Storage Policy

    @Published var storagePolicy: StoragePolicy

    // MARK: - Preferred View

    @Published var preferredView: ViewMode

    // MARK: - Initialization
    
    private init() {
        // Load saved values or use defaults
        let finalHotkeyKeyCode = defaults.object(forKey: Keys.hotkey) == nil
            ? UInt32(kVK_ANSI_V) : UInt32(defaults.integer(forKey: Keys.hotkey))
        let finalHotkeyModifiers = defaults.object(forKey: Keys.hotkeyModifiers) == nil
            ? UInt32(cmdKey | shiftKey) : UInt32(defaults.integer(forKey: Keys.hotkeyModifiers))
        
        let loadedAutoPaste = defaults.bool(forKey: Keys.autoPaste)
    let loadedEnableSound = defaults.object(forKey: Keys.enableSoundEffect) == nil ? true : defaults.bool(forKey: Keys.enableSoundEffect)
    let loadedStopSoundInFocus = defaults.bool(forKey: Keys.stopSoundInFocusMode)
        
        let loadedMaxItems = defaults.integer(forKey: Keys.maxItems)
        // Allowed presets for max items. Keep in sync with PreferencesView picker.
        let allowedMaxItems = [30, 60, 90]

        var finalMaxItems: Int
        var shouldPersistMaxItems = false

        if loadedMaxItems == 0 {
            finalMaxItems = 60
            shouldPersistMaxItems = true
        } else if !allowedMaxItems.contains(loadedMaxItems) {
            // If an existing saved value is outside the allowed presets, migrate to the default (60).
            finalMaxItems = 60
            shouldPersistMaxItems = true
        } else {
            finalMaxItems = loadedMaxItems
        }
        
        // Check system status for start at login
        let loadedStartAtLogin = SMAppService.mainApp.status == .enabled
        
        let loadedAutoDismiss = defaults.bool(forKey: Keys.autoDismiss)
        
        let loadedGridDensity = defaults.string(forKey: Keys.gridDensity) ?? GridDensity.normal.rawValue
        let finalGridDensity = GridDensity(rawValue: loadedGridDensity) ?? .normal
        
        let loadedStoragePolicy = defaults.string(forKey: Keys.storagePolicy) ?? StoragePolicy.keepAll.rawValue
        let finalStoragePolicy = StoragePolicy(rawValue: loadedStoragePolicy) ?? .keepAll

    // Default to Grid view for new installs
    let loadedPreferredView = defaults.string(forKey: Keys.preferredView) ?? ViewMode.grid.rawValue
    let finalPreferredView = ViewMode(rawValue: loadedPreferredView) ?? .grid

        // Now assign to properties
        self.hotkeyKeyCode = finalHotkeyKeyCode
        self.hotkeyModifiers = finalHotkeyModifiers
        self.autoPaste = loadedAutoPaste
    self.enableSoundEffect = loadedEnableSound
    self.stopSoundInFocusMode = loadedStopSoundInFocus
        self.maxItems = finalMaxItems
        self.startAtLogin = loadedStartAtLogin
        self.autoDismiss = loadedAutoDismiss
        self.gridDensity = finalGridDensity
        self.storagePolicy = finalStoragePolicy
        self.preferredView = finalPreferredView

        // If the preference was missing in UserDefaults, write the resolved default so subsequent launches are consistent.
        if defaults.object(forKey: Keys.preferredView) == nil {
            defaults.set(finalPreferredView.rawValue, forKey: Keys.preferredView)
        }
        
        // Set default for maxItems if it was 0
        if shouldPersistMaxItems {
            // Persisting asynchronously to avoid publishing changes during SwiftUI view updates
            DispatchQueue.main.async {
                self.defaults.set(finalMaxItems, forKey: Keys.maxItems)
            }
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

        $enableSoundEffect
            .dropFirst()
            .sink { [weak self] value in
                self?.defaults.set(value, forKey: Keys.enableSoundEffect)
            }
            .store(in: &cancellables)

        $stopSoundInFocusMode
            .dropFirst()
            .sink { [weak self] value in
                self?.defaults.set(value, forKey: Keys.stopSoundInFocusMode)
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
        
        $autoDismiss
            .sink { [weak self] in self?.defaults.set($0, forKey: Keys.autoDismiss) }
            .store(in: &cancellables)
            
        $gridDensity
            .dropFirst()
            .sink { [weak self] in self?.defaults.set($0.rawValue, forKey: Keys.gridDensity) }
            .store(in: &cancellables)

        $storagePolicy
            .dropFirst()
            .sink { [weak self] in self?.defaults.set($0.rawValue, forKey: Keys.storagePolicy) }
            .store(in: &cancellables)

        $preferredView
            .dropFirst()
            .sink { [weak self] in self?.defaults.set($0.rawValue, forKey: Keys.preferredView) }
            .store(in: &cancellables)
    }
    
    private func updateLoginItemStatus() {
        if startAtLogin {
            do {
                try SMAppService.mainApp.register()
            } catch {
                print("Failed to register login item: \(error)")
            }
        } else {
            do {
                try SMAppService.mainApp.unregister()
            } catch {
                print("Failed to unregister login item: \(error)")
            }
        }
    }

    // MARK: - Key Code to String Conversion
    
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
        case kVK_Escape: return "Esc"
        default:
            return nil
        }
    }
}

// MARK: - Grid Density Enum
enum GridDensity: String, CaseIterable, Identifiable {
    case compact
    case normal
    case spacious
    
    var id: String { self.rawValue }
    
    var description: String {
        switch self {
        case .compact: return "Compact"
        case .normal: return "Normal"
        case .spacious: return "Spacious"
        }
    }

    // Tile height used throughout the UI for grid tiles.
    // Values chosen to provide sensible spacing for each density.
    var height: CGFloat {
        switch self {
        case .compact: return 140
        case .normal: return 160
        case .spacious: return 190
        }
    }
}

enum StoragePolicy: String, CaseIterable, Identifiable {
    case keepAll = "keepAll"
    case threeDays = "threeDays"
    case oneWeek = "oneWeek"
    case oneMonth = "oneMonth"

    var id: String { self.rawValue }

    var description: String {
        switch self {
        case .keepAll: return "Keep All"
        case .threeDays: return "3 Days"
        case .oneWeek: return "1 Week"
        case .oneMonth: return "1 Month"
        }
    }

    var timeInterval: TimeInterval? {
        switch self {
        case .keepAll: return nil
        case .threeDays: return 3 * 24 * 60 * 60
        case .oneWeek: return 7 * 24 * 60 * 60
        case .oneMonth: return 30 * 24 * 60 * 60
        }
    }
}

enum ViewMode: String, CaseIterable, Identifiable {
    case list
    case grid
    
    var id: String { self.rawValue }
    
    var description: String {
        switch self {
        case .list: return "List"
        case .grid: return "Grid"
        }
    }
}
