import SwiftUI
import Carbon
import AppKit

struct PreferencesView: View {
    @ObservedObject private var preferences = Preferences.shared
    @State private var isRecordingHotkey = false
    @State private var showAccessibilityAlert = false
    @State private var selectedTab: Int = 0
    @State private var showClearAllAlert = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 0) {
            // Top tab bar
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    topTabButton(label: "General", tag: 0)
                    topTabButton(label: "Shortcuts", tag: 1)
                    topTabButton(label: "Exclusion Rules", tag: 2)
                    topTabButton(label: "Sync", tag: 3)
                    topTabButton(label: "Advanced", tag: 4)
                    topTabButton(label: "Labs", tag: 5)
                    topTabButton(label: "About", tag: 6)
                    
                    Spacer()
                }
                .background(Color(nsColor: NSColor.controlBackgroundColor))

                Divider()
            }
            .frame(height: 44)

            // Content area
            ScrollView(.vertical, showsIndicators: false) {
                VStack(alignment: .leading, spacing: 24) {
                    Group {
                        if selectedTab == 0 {
                            generalContent
                        } else if selectedTab == 1 {
                            shortcutsContent
                        } else if selectedTab == 2 {
                            exclusionRulesContent
                        } else if selectedTab == 3 {
                            syncContent
                        } else if selectedTab == 4 {
                            advancedContent
                        } else if selectedTab == 5 {
                            labsContent
                        } else {
                            aboutContent
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(24)
            }
            .scrollContentBackground(.hidden)
            .background(Color(nsColor: NSColor.windowBackgroundColor))
        }
        .frame(minWidth: 800, minHeight: 600)
        .alert("Accessibility Permission Required", isPresented: $showAccessibilityAlert) {
            Button("Open Settings") { openAccessibilityPreferences() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("To auto-paste into the front app ClippyFM needs Accessibility permission. Open System Settings → Privacy & Security → Accessibility to grant it.")
        }
        .alert("Clear all clipboard history?", isPresented: $showClearAllAlert) {
            Button("Clear", role: .destructive) {
                ClipboardStorage.shared.clearAll()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This will remove all saved clipboard items and cannot be undone.")
        }
    }

    // MARK: - Top Tab Button Component
    private func topTabButton(label: String, tag: Int) -> some View {
        Button(action: {
            withAnimation(.easeInOut(duration: 0.15)) {
                selectedTab = tag
            }
        }) {
            Text(label)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(selectedTab == tag ? .primary : .secondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
        .background(selectedTab == tag ? Color.accentColor.opacity(0.1) : Color.clear)
        .cornerRadius(4)
        .overlay(alignment: .bottom) {
            if selectedTab == tag {
                Capsule()
                    .fill(Color.accentColor)
                    .frame(height: 2)
                    .padding(.horizontal, 8)
            }
        }
    }

    // MARK: - Preference Row Component
    private func preferenceRow<Content: View>(
        label: String,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        HStack(alignment: .center, spacing: 20) {
            Text(label)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(.primary)
                .frame(width: 120, alignment: .leading)

            content()

            Spacer()
        }
        .frame(height: 32)
    }


    private var generalContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Launch section
            HStack(alignment: .center, spacing: 16) {
                Text("Launch:")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                    .frame(width: 100, alignment: .leading)

                Toggle("", isOn: $preferences.startAtLogin)
                    .toggleStyle(.switch)
                    .labelsHidden()

                Text("Start at Login")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.primary)

                Spacer()
            }

            // Sound section
            VStack(alignment: .leading, spacing: 12) {
                HStack(alignment: .center, spacing: 16) {
                    Text("Sound:")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                        .frame(width: 100, alignment: .leading)

                    Toggle("", isOn: .constant(true))
                        .toggleStyle(.switch)
                        .labelsHidden()

                    Text("Enable Sound Effect")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.primary)

                    Spacer()
                }

                HStack(alignment: .center, spacing: 16) {
                    Text("")
                        .frame(width: 100)

                    Toggle("", isOn: .constant(false))
                        .toggleStyle(.switch)
                        .labelsHidden()

                    Text("Stop Playing Sound in Focus Mode")
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.primary)

                    Spacer()
                }
            }

            // Support section
            HStack(alignment: .center, spacing: 16) {
                Text("Support:")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                    .frame(width: 100, alignment: .leading)

                Button("Send Feedback") {
                    if let url = URL(string: "mailto:support@clippyfm.app") {
                        NSWorkspace.shared.open(url)
                    }
                }
                .buttonStyle(.bordered)

                Text("Email: support@pastenow.app")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.blue)

                Spacer()
            }

            // Updates section
            HStack(alignment: .center, spacing: 16) {
                Text("Updates:")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                    .frame(width: 100, alignment: .leading)

                Button("Check for Updates") {
                    // TODO: Implement update check
                }
                .buttonStyle(.bordered)

                Text("Current Version: 1.0.0 (1)")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.secondary)

                Spacer()
            }

            Spacer()

            // Quit section
            HStack(alignment: .center, spacing: 16) {
                Text("Quit:")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.primary)
                    .frame(width: 100, alignment: .leading)

                Button("Quit ClippyFM") {
                    NSApp.terminate(nil)
                }
                .buttonStyle(.bordered)

                Spacer()
            }
        }
    }

    private var shortcutsContent: some View {
        VStack(alignment: .leading, spacing: 24) {
            // Primary hotkey section
            VStack(alignment: .leading, spacing: 12) {
                Text("Show Clipboard Manager")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)

                preferenceRow(label: "Hotkey:") {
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
                    .frame(maxWidth: 280, maxHeight: 28)

                    Spacer()
                }
            }

            Divider()
                .padding(.vertical, 8)

            // Standard shortcuts reference
            VStack(alignment: .leading, spacing: 12) {
                Text("Standard Shortcuts")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)

                HStack(alignment: .top, spacing: 20) {
                    VStack(alignment: .leading, spacing: 8) {
                        shortcutDisplayRow(keys: "⌘N", action: "New Item")
                        shortcutDisplayRow(keys: "⌘C", action: "Copy to Clipboard")
                        shortcutDisplayRow(keys: "⌘V", action: "Paste")
                        shortcutDisplayRow(keys: "⌘,", action: "Preferences")
                    }

                    Spacer()
                }
            }

            Spacer()
        }
    }

    private func shortcutDisplayRow(keys: String, action: String) -> some View {
        HStack(spacing: 12) {
            Text(keys)
                .font(.system(size: 13, weight: .semibold, design: .monospaced))
                .foregroundColor(.accentColor)
                .frame(width: 60, alignment: .trailing)

            Text(action)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(.primary)

            Spacer()
        }
    }

    private var exclusionRulesContent: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("ClippyFM will not record clipboard changes from these apps and websites.")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.secondary)

            Divider()
                .padding(.vertical, 8)

            VStack(alignment: .leading, spacing: 12) {
                Text("Common Exclusions")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.secondary)

                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 8) {
                        exclusionRow(app: "Password Manager Pro", icon: "lock")
                        exclusionRow(app: "1Password", icon: "lock")
                        exclusionRow(app: "Keychain", icon: "lock.doc")
                    }

                    Spacer()

                    VStack(alignment: .leading, spacing: 8) {
                        exclusionRow(app: "Banking Apps", icon: "building.2")
                        exclusionRow(app: "PayPal", icon: "creditcard")
                    }

                    Spacer()
                }
            }

            Spacer()
        }
    }

    private func exclusionRow(app: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(.secondary)
                .frame(width: 20)

            Text(app)
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(.primary)

            Spacer()

            Button(action: { }) {
                Image(systemName: "minus.circle.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
            .help("Remove from exclusions")
        }
    }

    private var syncContent: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Sync your clipboard history across macOS devices")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.secondary)

            Divider()
                .padding(.vertical, 8)

            // iCloud sync
            preferenceRow(label: "iCloud Sync:") {
                Toggle("", isOn: .constant(false))
                    .toggleStyle(.switch)
                    .labelsHidden()
                    .disabled(true)

                Text("Sync via iCloud")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(.secondary)

                Spacer()
            }

            Text("Coming in ClippyFM 2.0")
                .font(.system(size: 12, weight: .regular))
                .foregroundColor(.secondary)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(Color.accentColor.opacity(0.1))
                .cornerRadius(6)

            Divider()
                .padding(.vertical, 8)

            // Sync frequency
            preferenceRow(label: "Sync every:") {
                Picker("Sync Frequency", selection: .constant("15min")) {
                    Text("5 min").tag("5min")
                    Text("15 min").tag("15min")
                    Text("30 min").tag("30min")
                    Text("1 hour").tag("1h")
                }
                .pickerStyle(.segmented)
                .controlSize(.mini)
                .frame(maxWidth: 200)
                .disabled(true)

                Spacer()
            }

            HStack(spacing: 8) {
                Image(systemName: "info.circle")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)

                Text("Enable iCloud Sync to synchronize your clipboard across all your macOS devices")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)

            Spacer()
        }
    }

    private var advancedContent: some View {
        VStack(spacing: 24) {
            // Auto-dismiss section
            preferenceRow(label: "Auto-dismiss:") {
                Toggle("", isOn: $preferences.autoDismiss)
                    .toggleStyle(.switch)
                    .labelsHidden()

                Text("Close after copy")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(.primary)

                Spacer()
            }

            Divider()
                .padding(.vertical, 8)

            // Storage policy section
            preferenceRow(label: "Storage:") {
                Picker("Storage Policy", selection: $preferences.storagePolicy) {
                    ForEach(StoragePolicy.allCases) { policy in
                        Text(policy.description).tag(policy)
                    }
                }
                .pickerStyle(.segmented)
                .controlSize(.mini)
                .frame(maxWidth: 280)

                Spacer()
            }

            Spacer()
        }
    }

    private var labsContent: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Experimental features under development")
                .font(.system(size: 14, weight: .regular))
                .foregroundColor(.secondary)

            Divider()
                .padding(.vertical, 8)

            // Advanced search
            preferenceRow(label: "Advanced Search:") {
                Toggle("", isOn: .constant(false))
                    .toggleStyle(.switch)
                    .labelsHidden()
                    .disabled(true)

                Text("Enable experimental search")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(.secondary)

                Spacer()
            }

            HStack(spacing: 8) {
                Image(systemName: "flask.fill")
                    .font(.system(size: 11))
                    .foregroundColor(.orange)

                Text("Beta: Full-text search with regex support")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)

            Divider()
                .padding(.vertical, 8)

            // Custom categories
            preferenceRow(label: "Categories:") {
                Toggle("", isOn: .constant(false))
                    .toggleStyle(.switch)
                    .labelsHidden()
                    .disabled(true)

                Text("Create custom clip categories")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(.secondary)

                Spacer()
            }

            HStack(spacing: 8) {
                Image(systemName: "flask.fill")
                    .font(.system(size: 11))
                    .foregroundColor(.orange)

                Text("Organize clips into custom tag-based categories")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)

            Divider()
                .padding(.vertical, 8)

            // AI suggestions
            preferenceRow(label: "AI Features:") {
                Toggle("", isOn: .constant(false))
                    .toggleStyle(.switch)
                    .labelsHidden()
                    .disabled(true)

                Text("Smart suggestions")
                    .font(.system(size: 15, weight: .regular))
                    .foregroundColor(.secondary)

                Spacer()
            }

            HStack(spacing: 8) {
                Image(systemName: "flask.fill")
                    .font(.system(size: 11))
                    .foregroundColor(.orange)

                Text("AI-powered duplicate detection and smart recommendations")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 8)

            Spacer()
        }
    }

    private var aboutContent: some View {
        VStack(alignment: .leading, spacing: 24) {
            VStack(alignment: .leading, spacing: 8) {
                Text("ClippyFM")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundColor(.primary)

                Text("A powerful clipboard manager for macOS")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundColor(.secondary)
            }

            Divider()

            HStack(alignment: .center, spacing: 16) {
                Text("Version:")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)

                Text("1.0.0")
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(.secondary)

                Spacer()
            }

            HStack(alignment: .center, spacing: 16) {
                Text("Support:")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.primary)

                Button("Send Feedback") {
                    // Open support email
                    if let url = URL(string: "mailto:support@clippyfm.app") {
                        NSWorkspace.shared.open(url)
                    }
                }
                .buttonStyle(.bordered)

                Spacer()
            }

            HStack(alignment: .center, spacing: 16) {
                Spacer()

                Button(role: .destructive) {
                    NSApp.terminate(nil)
                } label: {
                    Text("Quit ClippyFM")
                }
                .buttonStyle(.bordered)
            }

            Spacer()
        }
    }

    // MARK: - Helpers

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

    private func checkAccessibilityPermission() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: false] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    private func openAccessibilityPreferences() {
        if #available(macOS 13.0, *) {
            if let url = URL(string: "x-apple.systempreferences:com.apple.systempreferences?pane=Privacy&section=Accessibility") {
                NSWorkspace.shared.open(url)
                return
            }
        }

        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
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
            HStack(spacing: 6) {
                Image(systemName: isRecording ? "record.circle" : "keyboard")
                    .foregroundStyle(isRecording ? .red : .secondary)
                    .font(.system(size: 14))

                Text(isRecording ? NSLocalizedString("press_keys", comment: "Text when recording hotkey") : currentHotkey)
                    .font(.system(size: 14, weight: .regular, design: .monospaced))
                    .foregroundColor(.primary)

                Spacer()
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, maxHeight: 28)
            .background(
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(Color(nsColor: NSColor.controlBackgroundColor))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .strokeBorder(Color.gray.opacity(0.3), lineWidth: 0.5)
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
        eventMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .keyUp, .flagsChanged]) { event in
            if event.type == .keyDown {
                let keyCode = UInt32(event.keyCode)
                let modifiers = UInt32(event.modifierFlags.rawValue)
                self.onRecord(keyCode, modifiers)
                self.stopRecording()
            }
            return event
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
