import SwiftUI
import Carbon
import AppKit
import Combine

struct PreferencesView: View {
    @ObservedObject private var preferences = Preferences.shared
        @State private var selectedTab: PreferenceTab = .general
    
    enum PreferenceTab: String, CaseIterable, Identifiable {
        case general = "General"
        case shortcuts = "Shortcuts"
        case exclusions = "Exclusions"
        case sync = "Sync"
        case advanced = "Advanced"
        case labs = "Labs"
        case about = "About"
        
        var id: String { rawValue }
        
        var icon: String {
            switch self {
            case .general: return "gear"
            case .shortcuts: return "keyboard"
            case .exclusions: return "hand.raised"
            case .sync: return "icloud"
            case .advanced: return "wrench"
            case .labs: return "flask"
            case .about: return "info.circle"
            }
        }
    }

    var body: some View {
        HStack(spacing: 0) {
            // Sidebar
            VStack(spacing: 4) {
                ForEach(PreferenceTab.allCases) { tab in
                    SidebarButton(tab: tab, selectedTab: $selectedTab)
                }
                Spacer()
            }
            .padding(.vertical, 20)
            .padding(.horizontal, 10)
            .frame(width: 200)
            .background(Color(nsColor: .controlBackgroundColor))
            
            Divider()
            
            // Content
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    switch selectedTab {
                    case .general: GeneralSettingsView()
                    case .shortcuts: ShortcutsSettingsView()
                    case .exclusions: ExclusionSettingsView()
                    case .sync: SyncSettingsView()
                    case .advanced: AdvancedSettingsView()
                    case .labs: LabsSettingsView()
                    case .about: AboutSettingsView()
                    }
                }
                .padding(30)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .background(Color(nsColor: .windowBackgroundColor))
        }
        .frame(width: 700, height: 520)
    }
}

struct SidebarButton: View {
    let tab: PreferencesView.PreferenceTab
    @Binding var selectedTab: PreferencesView.PreferenceTab
    @State private var isHovered = false
    
    var body: some View {
        Button(action: { selectedTab = tab }) {
            HStack(spacing: 12) {
                Image(systemName: tab.icon)
                    .font(.system(size: 14, weight: .medium))
                    .frame(width: 20)
                Text(tab.rawValue)
                    .font(.system(size: 13, weight: .medium))
                Spacer()
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(
            RoundedRectangle(cornerRadius: 6)
                .fill(selectedTab == tab ? Color.accentColor : (isHovered ? Color.primary.opacity(0.05) : Color.clear))
        )
        .foregroundColor(selectedTab == tab ? .white : .primary)
        .onHover { hovering in
            isHovered = hovering
        }
    }
}

// MARK: - Subviews

struct GeneralSettingsView: View {
    @ObservedObject private var preferences = Preferences.shared
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("General")
                .font(.title2)
                .fontWeight(.semibold)
            
            VStack(alignment: .leading, spacing: 16) {
                Toggle("Start at Login", isOn: $preferences.startAtLogin)
                    .toggleStyle(.switch)
                    .tint(.blue)
                
                Divider()
                
                HStack {
                    Text("History Size")
                    Spacer()
                    Picker("", selection: $preferences.maxItems) {
                        Text("30 items").tag(30)
                        Text("60 items").tag(60)
                        Text("90 items").tag(90)
                    }
                    .frame(width: 120)
                }
                
                Divider()
                
                Toggle("Enable Sound Effects", isOn: $preferences.enableSoundEffect)
                    .toggleStyle(.switch)
                    .tint(.blue)
                
                if preferences.enableSoundEffect {
                    Toggle("Stop Sound in Focus Mode", isOn: $preferences.stopSoundInFocusMode)
                        .toggleStyle(.switch)
                        .tint(.blue)
                        .padding(.leading, 20)
                }
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            .cornerRadius(8)
        }
    }
}

struct ShortcutsSettingsView: View {
    @ObservedObject private var preferences = Preferences.shared
    @State private var isRecordingHotkey = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Shortcuts")
                .font(.title2)
                .fontWeight(.semibold)
            
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text("Global Hotkey")
                    Spacer()
                    HotkeyRecorderButton(
                        isRecording: $isRecordingHotkey,
                        currentHotkey: formattedHotkey(),
                        onRecord: { keyCode, modifiers in
                            withAnimation(.easeInOut(duration: 0.2)) {
                                preferences.hotkeyKeyCode = keyCode
                                preferences.hotkeyModifiers = modifiers
                            }
                        }
                    )
                    .frame(width: 160)
                }
                
                Divider()
                
                VStack(alignment: .leading, spacing: 12) {
                    Text("Quick Actions")
                        .font(.headline)
                    
                    ShortcutRow(key: "1-9", action: "Copy item")
                    ShortcutRow(key: "P", action: "Pin/Unpin item")
                    ShortcutRow(key: "Esc", action: "Close window")
                    ShortcutRow(key: "?", action: "Show help")
                }
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            .cornerRadius(8)
        }
    }
    
    private func formattedHotkey() -> String {
        let mods = preferences.hotkeyModifiers
        let code = preferences.hotkeyKeyCode

        var parts: [String] = []
        if (mods & UInt32(cmdKey)) != 0 { parts.append("⌘") }
        if (mods & UInt32(shiftKey)) != 0 { parts.append("⇧") }
        if (mods & UInt32(optionKey)) != 0 { parts.append("⌥") }
        if (mods & UInt32(controlKey)) != 0 { parts.append("⌃") }

        if code != 0 {
            if let char = keyCodeToChar(UInt16(code)) {
                parts.append(char.uppercased())
            } else {
                let raw = preferences.hotkeyString
                if !raw.isEmpty { parts.append(raw) }
            }
        } else {
            let raw = preferences.hotkeyString
            if !raw.isEmpty { return raw }
        }

        return parts.joined()
    }

    private func keyCodeToChar(_ keyCode: UInt16) -> String? {
        guard let layout = TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue() else { return nil }
        guard let ptr = TISGetInputSourceProperty(layout, kTISPropertyUnicodeKeyLayoutData) else { return nil }
        let data = unsafeBitCast(ptr, to: CFData.self) as Data

        return data.withUnsafeBytes { (rawPtr: UnsafeRawBufferPointer) -> String? in
            guard let kbLayout = rawPtr.baseAddress?.assumingMemoryBound(to: UCKeyboardLayout.self) else { return nil }

            var keysDown: UInt32 = 0
            var chars: [UniChar] = Array(repeating: 0, count: 4)
            var realLength: Int = 0

            let modifierKeyState: UInt32 = 0
            let err = UCKeyTranslate(kbLayout, keyCode, UInt16(kUCKeyActionDisplay), modifierKeyState, UInt32(LMGetKbdType()), UInt32(kUCKeyTranslateNoDeadKeysBit), &keysDown, chars.count, &realLength, &chars)

            if err == noErr {
                return String(utf16CodeUnits: chars, count: realLength)
            }
            return nil
        }
    }
}

struct ShortcutRow: View {
    let key: String
    let action: String
    
    var body: some View {
        HStack {
            Text(key)
                .font(.system(.caption, design: .monospaced))
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(Color.secondary.opacity(0.2))
                .cornerRadius(4)
            Text(action)
                .foregroundColor(.secondary)
        }
    }
}

struct ExclusionSettingsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Exclusion Rules")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("ClippyFM will not record clipboard changes from these apps.")
                .foregroundColor(.secondary)
            
            VStack(alignment: .leading, spacing: 8) {
                ExclusionRow(app: "Password Manager Pro", icon: "lock")
                ExclusionRow(app: "1Password", icon: "lock")
                ExclusionRow(app: "Keychain", icon: "lock.doc")
                ExclusionRow(app: "Banking Apps", icon: "building.2")
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            .cornerRadius(8)
        }
    }
}

struct ExclusionRow: View {
    let app: String
    let icon: String
    
    var body: some View {
        HStack {
            Image(systemName: icon)
                .foregroundColor(.secondary)
            Text(app)
            Spacer()
            Button(action: {}) {
                Image(systemName: "minus.circle.fill")
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
    }
}

struct SyncSettingsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Sync")
                .font(.title2)
                .fontWeight(.semibold)
            
            VStack(spacing: 20) {
                Image(systemName: "icloud")
                    .font(.system(size: 48))
                    .foregroundColor(.secondary)
                Text("iCloud Sync Coming Soon")
                    .font(.headline)
                Text("Sync your clipboard history across all your devices securely via iCloud.")
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding(40)
            .background(Color(nsColor: .controlBackgroundColor))
            .cornerRadius(8)
        }
    }
}

struct AdvancedSettingsView: View {
    @ObservedObject private var preferences = Preferences.shared
    @State private var showClearAlert = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Advanced")
                .font(.title2)
                .fontWeight(.semibold)
            
            VStack(alignment: .leading, spacing: 16) {
                Toggle("Auto-dismiss window after copy", isOn: $preferences.autoDismiss)
                    .toggleStyle(.switch)
                    .tint(.blue)
                
                Divider()
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Storage Policy")
                    Picker("", selection: $preferences.storagePolicy) {
                        ForEach(StoragePolicy.allCases) { policy in
                            Text(policy.description).tag(policy)
                        }
                    }
                    .pickerStyle(.segmented)
                }
                
                Divider()
                
                HStack {
                    VStack(alignment: .leading) {
                        Text("Clear History")
                        Text("Remove all saved clipboard items")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    Spacer()
                    Button("Clear All") {
                        showClearAlert = true
                    }
                    .buttonStyle(.bordered)
                }
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            .cornerRadius(8)
        }
        .alert("Clear all clipboard history?", isPresented: $showClearAlert) {
            Button("Clear", role: .destructive) {
                ClipboardStorage.shared.clearAll()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action cannot be undone.")
        }
    }
}

struct LabsSettingsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Labs")
                .font(.title2)
                .fontWeight(.semibold)
            
            VStack(alignment: .leading, spacing: 16) {
                Toggle("Advanced Search", isOn: .constant(false))
                    .toggleStyle(.switch)
                    .tint(.blue)
                    .disabled(true)
                Toggle("AI Suggestions", isOn: .constant(false))
                    .toggleStyle(.switch)
                    .tint(.blue)
                    .disabled(true)
                Toggle("Custom Categories", isOn: .constant(false))
                    .toggleStyle(.switch)
                    .tint(.blue)
                    .disabled(true)
            }
            .padding()
            .background(Color(nsColor: .controlBackgroundColor))
            .cornerRadius(8)
        }
    }
}

struct AboutSettingsView: View {
    var body: some View {
        VStack(alignment: .center, spacing: 24) {
            Image(systemName: "doc.on.clipboard")
                .font(.system(size: 64))
                .foregroundColor(.accentColor)
            
            VStack(spacing: 8) {
                Text("ClippyFM")
                    .font(.title)
                    .fontWeight(.bold)
                Text("Version 1.0.0")
                    .foregroundColor(.secondary)
            }
            
            Text("A powerful clipboard manager for macOS.\nDesigned to help you stay productive.")
                .multilineTextAlignment(.center)
                .foregroundColor(.secondary)
            
            HStack(spacing: 16) {
                Button("Website") {
                    NSWorkspace.shared.open(URL(string: "https://github.com/heyaaakash/ClippyFM")!)
                }
                Button("Contact Support") {
                    NSWorkspace.shared.open(URL(string: "mailto:aakashrohilla.work@gmail.com")!)
                }
            }
            .padding(.top, 10)
            
            Spacer()
            
            Text("Created with ❤️ by Aakash")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 40)
    }
}

// MARK: - HotkeyRecorderButton
struct HotkeyRecorderButton: View {
    @Binding var isRecording: Bool
    let currentHotkey: String
    let onRecord: (UInt32, UInt32) -> Void

    @State private var eventMonitor: Any?
    @State private var isHovered = false
    @State private var pulse = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        Button {
            if isRecording { stopRecording() } else { startRecording() }
        } label: {
            HStack(spacing: 8) {
                Image(systemName: isRecording ? "record.circle" : "keyboard")
                    .foregroundStyle(isRecording ? .red : .secondary)
                    .font(.system(size: 15, weight: .medium))

                Text(isRecording ? NSLocalizedString("press_keys", comment: "Text when recording hotkey") : currentHotkey)
                    .font(.system(size: 14, weight: .regular, design: .monospaced))
                    .foregroundColor(isRecording ? .red : .primary)

                Spacer()
            }
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 32)
            .background(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Color(nsColor: NSColor.controlBackgroundColor))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .strokeBorder(
                        isRecording ? Color.red.opacity(0.5) : (isHovered ? Color.accentColor.opacity(0.3) : Color.gray.opacity(0.2)),
                        lineWidth: isRecording ? 1.5 : 1
                    )
            )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            isHovered = hovering
        }
        .onChange(of: isRecording) { (_: Bool, new: Bool) in
            if new {
                pulse = true
                withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                    pulse.toggle()
                }
            } else {
                pulse = false
            }
        }
    }

    private func startRecording() {
        isRecording = true
        eventMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { event in
            let keyCode = UInt32(event.keyCode)
            
            // Convert NSEvent.ModifierFlags to Carbon modifiers
            var carbonModifiers: UInt32 = 0
            if event.modifierFlags.contains(.command) { carbonModifiers |= UInt32(cmdKey) }
            if event.modifierFlags.contains(.option) { carbonModifiers |= UInt32(optionKey) }
            if event.modifierFlags.contains(.control) { carbonModifiers |= UInt32(controlKey) }
            if event.modifierFlags.contains(.shift) { carbonModifiers |= UInt32(shiftKey) }
            
            self.onRecord(keyCode, carbonModifiers)
            self.stopRecording()
            return nil
        }
    }

    private func stopRecording() {
        isRecording = false
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
    }
}
