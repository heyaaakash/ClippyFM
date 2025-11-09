import SwiftUI
import Carbon
import AppKit
import Combine

struct PreferencesView: View {
    @ObservedObject private var preferences = Preferences.shared
    
    @State private var isRecordingHotkey = false
    @State private var showAccessibilityAlert = false
    @State private var selectedTab: Int = 0
    @State private var showClearAllAlert = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        VStack(spacing: 0) {
            // Icon-based top tab bar with refined spacing
            VStack(spacing: 0) {
                HStack(spacing: 0) {
                    Spacer()
                    iconTabButton(icon: "gear", label: "General", tag: 0)
                    iconTabButton(icon: "keyboard", label: "Shortcuts", tag: 1)
                    iconTabButton(icon: "hand.raised", label: "Exclusion R...", tag: 2)
                    iconTabButton(icon: "icloud", label: "Sync", tag: 3)
                    iconTabButton(icon: "wrench", label: "Advanced", tag: 4)
                    iconTabButton(icon: "flask", label: "Labs", tag: 5)
                    iconTabButton(icon: "info.circle", label: "About", tag: 6)
                    Spacer()
                }
                .background(Color(nsColor: NSColor.controlBackgroundColor))

                Divider()
            }
            .frame(height: 52)

            // Content area with center alignment
            ScrollView(.vertical, showsIndicators: false) {
                HStack {
                    Spacer()
                    
                    VStack(alignment: .leading, spacing: 20) {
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
                        .frame(maxWidth: 580)
                    }
                    .padding(.horizontal, 32)
                    .padding(.vertical, 28)
                    
                    Spacer()
                }
            }
            .scrollContentBackground(.hidden)
            .background(Color(nsColor: NSColor.windowBackgroundColor))
        }
        .frame(minWidth: 680, minHeight: 520)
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

    // MARK: - Icon Tab Button Component
    private func iconTabButton(icon: String, label: String, tag: Int) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.system(size: 18, weight: .medium))
                .foregroundColor(selectedTab == tag ? .accentColor : .secondary)
                .frame(height: 20)
            
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(selectedTab == tag ? .accentColor : .secondary)
                .lineLimit(1)
                .truncationMode(.tail)
        }
        .frame(width: 72, height: 50)
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedTab = tag
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 0)
                .fill(selectedTab == tag ? Color.accentColor.opacity(0.08) : Color.clear)
        )
    }

    // MARK: - Preference Row Components
    
    private func compactPreferenceRow<Content: View>(
        label: String,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        HStack(alignment: .center, spacing: 16) {
            if !label.isEmpty {
                Text(label)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(.primary)
                    .frame(width: 90, alignment: .trailing)
            } else {
                Color.clear
                    .frame(width: 90)
            }

            content()
        }
        .frame(minHeight: 32)
    }

    private func preferenceRow<Content: View>(
        label: String,
        @ViewBuilder content: @escaping () -> Content
    ) -> some View {
        HStack(alignment: .center, spacing: 16) {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.primary)
                .frame(width: 90, alignment: .trailing)

            content()

            Spacer()
        }
        .frame(minHeight: 32)
    }


    private var generalContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Launch section
            compactPreferenceRow(label: "Launch:") {
                Toggle("", isOn: $preferences.startAtLogin)
                    .toggleStyle(.switch)
                    .labelsHidden()
                
                Text("Start at Login")
                    .font(.system(size: 13))
                    .foregroundColor(.primary)
                
                Spacer()
            }

            Divider()

            // Sound section
            VStack(alignment: .leading, spacing: 12) {
                compactPreferenceRow(label: "Sound:") {
                    Toggle("", isOn: $preferences.enableSoundEffect)
                        .toggleStyle(.switch)
                        .labelsHidden()
                    
                    Text("Enable Sound Effect")
                        .font(.system(size: 13))
                        .foregroundColor(.primary)
                    
                    Button("Test") {
                        // Play a test sound immediately so users can verify audio
                        let env = ProcessInfo.processInfo.environment
                        let runningInPreviews = env["XCODE_RUNNING_FOR_PREVIEWS"] == "1" || env["XCODE_RUNNING_FOR_PLAYGROUNDS"] == "1"
                        if !runningInPreviews {
                            _ = SoundPlayer.playCopySound()
                        }
                    }
                    .buttonStyle(.bordered)
                    .controlSize(.small)
                    
                    Spacer()
                }

                compactPreferenceRow(label: "") {
                    Toggle("", isOn: $preferences.stopSoundInFocusMode)
                        .toggleStyle(.switch)
                        .labelsHidden()
                    
                    Text("Stop Playing Sound in Focus Mode")
                        .font(.system(size: 13))
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
            }

            Divider()

            // Support section
            compactPreferenceRow(label: "Support:") {
                Button("Send Feedback") {
                    if let url = URL(string: "mailto:aakashrohilla.work@gmail.com") {
                        NSWorkspace.shared.open(url)
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.regular)

                Link("aakashrohilla.work@gmail.com", destination: URL(string: "mailto:aakashrohilla.work@gmail.com")!)
                    .font(.system(size: 12))
                    .foregroundColor(.blue)

                Spacer()
            }

            Divider()

            // Updates section
            compactPreferenceRow(label: "Updates:") {
                Button("Check for Updates") {
                    // TODO: Implement update check
                }
                .buttonStyle(.bordered)
                .controlSize(.regular)

                Text("Current Version: 1.0.0 (1)")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)

                Spacer()
            }

            Divider()

            // Quit section
            compactPreferenceRow(label: "Quit:") {
                Button("Quit ClippyFM") {
                    NSApp.terminate(nil)
                }
                .buttonStyle(.bordered)
                .controlSize(.regular)

                Spacer()
            }

            Spacer()
        }
    }

    private var shortcutsContent: some View {
        VStack(alignment: .leading, spacing: 20) {
            // Primary hotkey section
            VStack(alignment: .leading, spacing: 12) {
                Text("Show Clipboard Manager")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.5)

                compactPreferenceRow(label: "Hotkey:") {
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
                    .frame(maxWidth: 300, maxHeight: 32)

                    Spacer()
                }
            }

            Divider()

            // Standard shortcuts reference
            VStack(alignment: .leading, spacing: 12) {
                Text("Quick Actions")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.5)

                VStack(alignment: .leading, spacing: 8) {
                    shortcutDisplayRow(keys: "1-9", action: "Copy item")
                    shortcutDisplayRow(keys: "P", action: "Pin/Unpin")
                    shortcutDisplayRow(keys: "Esc", action: "Close window")
                    shortcutDisplayRow(keys: "?", action: "Show help")
                }
            }

            Spacer()
        }
    }

    private func shortcutDisplayRow(keys: String, action: String) -> some View {
        HStack(spacing: 12) {
            Text(keys)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundColor(.white)
                .frame(minWidth: 48, alignment: .center)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(
                    RoundedRectangle(cornerRadius: 4, style: .continuous)
                        .fill(Color.accentColor)
                )

            Text(action)
                .font(.system(size: 13))
                .foregroundColor(.primary)

            Spacer()
        }
        .frame(height: 28)
    }

    private var exclusionRulesContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("ClippyFM will not record clipboard changes from these apps and websites.")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Divider()

            VStack(alignment: .leading, spacing: 12) {
                Text("Common Exclusions")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.secondary)
                    .textCase(.uppercase)
                    .tracking(0.5)

                VStack(alignment: .leading, spacing: 8) {
                    exclusionRow(app: "Password Manager Pro", icon: "lock")
                    exclusionRow(app: "1Password", icon: "lock")
                    exclusionRow(app: "Keychain", icon: "lock.doc")
                    exclusionRow(app: "Banking Apps", icon: "building.2")
                    exclusionRow(app: "PayPal", icon: "creditcard")
                }
            }

            Spacer()
        }
    }

    private func exclusionRow(app: String, icon: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .medium))
                .foregroundColor(.secondary)
                .frame(width: 20)

            Text(app)
                .font(.system(size: 13))
                .foregroundColor(.primary)

            Spacer()

            Button(action: { }) {
                Image(systemName: "minus.circle.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
            .help("Remove from exclusions")
        }
        .frame(height: 28)
        .padding(.horizontal, 12)
        .background(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(Color(nsColor: NSColor.controlBackgroundColor))
        )
    }

    private var syncContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Sync your clipboard history across macOS devices")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Divider()

            // iCloud sync
            compactPreferenceRow(label: "iCloud Sync:") {
                Toggle("", isOn: .constant(false))
                    .toggleStyle(.switch)
                    .labelsHidden()
                    .disabled(true)

                Text("Sync via iCloud")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)

                Spacer()
            }

            HStack {
                Spacer()
                
                VStack(spacing: 8) {
                    Image(systemName: "icloud.slash")
                        .font(.system(size: 32, weight: .light))
                        .foregroundColor(.secondary)
                    
                    Text("Coming in ClippyFM 2.0")
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .padding(.vertical, 24)
                
                Spacer()
            }

            Spacer()
        }
    }

    private var advancedContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Auto-dismiss section
            compactPreferenceRow(label: "Auto-dismiss:") {
                Toggle("", isOn: $preferences.autoDismiss)
                    .toggleStyle(.switch)
                    .labelsHidden()

                Text("Close after copy")
                    .font(.system(size: 13))
                    .foregroundColor(.primary)

                Spacer()
            }

            Divider()

            // Storage policy section
            VStack(alignment: .leading, spacing: 12) {
                compactPreferenceRow(label: "Storage:") {
                    Text("Storage Policy")
                        .font(.system(size: 13))
                        .foregroundColor(.primary)
                    
                    Spacer()
                }
                
                HStack {
                    Spacer()
                        .frame(width: 90)
                    
                    Picker("", selection: $preferences.storagePolicy) {
                        ForEach(StoragePolicy.allCases) { policy in
                            Text(policy.description).tag(policy)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(maxWidth: 360)
                    
                    Spacer()
                }
            }

            Spacer()
        }
    }

    private var labsContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Experimental features under development")
                .font(.system(size: 13))
                .foregroundColor(.secondary)
                .fixedSize(horizontal: false, vertical: true)

            Divider()

            VStack(alignment: .leading, spacing: 12) {
                // Advanced search
                compactPreferenceRow(label: "Search:") {
                    Toggle("", isOn: .constant(false))
                        .toggleStyle(.switch)
                        .labelsHidden()
                        .disabled(true)

                    Text("Advanced search")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)

                    Spacer()
                }

                // Custom categories
                compactPreferenceRow(label: "Categories:") {
                    Toggle("", isOn: .constant(false))
                        .toggleStyle(.switch)
                        .labelsHidden()
                        .disabled(true)

                    Text("Custom categories")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)

                    Spacer()
                }

                // AI suggestions
                compactPreferenceRow(label: "AI Features:") {
                    Toggle("", isOn: .constant(false))
                        .toggleStyle(.switch)
                        .labelsHidden()
                        .disabled(true)

                    Text("Smart suggestions")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)

                    Spacer()
                }
            }

            Spacer()
        }
    }

    private var aboutContent: some View {
        VStack(alignment: .center, spacing: 24) {
            Spacer()
            
            VStack(spacing: 12) {
                Image(systemName: "doc.on.clipboard")
                    .font(.system(size: 48, weight: .light))
                    .foregroundColor(.accentColor)
                
                Text("ClippyFM")
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundColor(.primary)

                Text("A powerful clipboard manager for macOS")
                    .font(.system(size: 13))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                // Developer credit added below the description
                Text("Created with ❤️ by Aakash")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            Divider()
                .padding(.horizontal, 40)

            VStack(spacing: 12) {
                HStack(spacing: 8) {
                    Text("Version:")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                    
                    Text("1.0.0 (1)")
                        .font(.system(size: 13))
                        .foregroundColor(.primary)
                }

                Button("Send Feedback") {
                    if let url = URL(string: "mailto:aakashrohilla.work@gmail.com") {
                        NSWorkspace.shared.open(url)
                    }
                }
                .buttonStyle(.bordered)
                .controlSize(.regular)
            }

            Spacer()

            Button(role: .destructive) {
                NSApp.terminate(nil)
            } label: {
                Text("Quit ClippyFM")
            }
            .buttonStyle(.bordered)
            .controlSize(.regular)
            .padding(.bottom, 8)
        }
        .frame(maxWidth: .infinity)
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
