import SwiftUI
import Carbon
import AppKit

struct PreferencesView: View {
    @ObservedObject private var preferences = Preferences.shared
    @State private var isRecordingHotkey = false
    @State private var showAccessibilityAlert = false
    @State private var didAppear = false
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topTrailing) {
                // Background container
                ScrollView(.vertical, showsIndicators: true) {
                    VStack(spacing: 12) {
                        header

                        // Cards stack — compact, consistent spacing
                        VStack(spacing: 12) {
                            PreferenceCard {
                                PreferenceRow(icon: "keyboard", title: "Hotkey", subtitle: "Keyboard shortcut to open/paste from ClippyFM") {
                                    HotkeyRecorderButton(isRecording: $isRecordingHotkey, currentHotkey: formattedHotkey(), onRecord: { keyCode, modifiers in
                                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                            preferences.hotkeyKeyCode = keyCode
                                            preferences.hotkeyModifiers = modifiers
                                        }
                                    })
                                    .frame(height: 34)
                                }
                            }

                            PreferenceCard {
                                PreferenceRow(icon: "bolt.fill", title: "Auto-paste into front app", subtitle: "Requires Accessibility permission") {
                                    Toggle("", isOn: $preferences.autoPaste)
                                        .toggleStyle(.switch)
                                        .labelsHidden()
                                        .frame(height: 34)
                                        .onChange(of: preferences.autoPaste) { _old, newVal in
                                            withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                                if newVal && !checkAccessibilityPermission() {
                                                    showAccessibilityAlert = true
                                                    preferences.autoPaste = false
                                                }
                                            }
                                        }
                                }
                            }

                            PreferenceCard {
                                PreferenceRow(icon: "list.number", title: "Maximum clipboard items", subtitle: "How many items ClippyFM keeps in history") {
                                    // Segmented control for quick presets
                                    Picker("Max items", selection: $preferences.maxItems) {
                                        Text("10").tag(10)
                                        Text("15").tag(15)
                                        Text("30").tag(30)
                                    }
                                    .pickerStyle(.segmented)
                                    .controlSize(.regular)
                                    .frame(height: 34)
                                    .onChange(of: preferences.maxItems) { _old, _new in
                                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) { }
                                    }
                                }
                            }

                            PreferenceCard {
                                PreferenceRow(icon: "arrowtriangle.right.circle.fill", title: "Start at login", subtitle: "Launch ClippyFM automatically when you log in") {
                                    Toggle("", isOn: $preferences.startAtLogin)
                                        .toggleStyle(.switch)
                                        .labelsHidden()
                                        .frame(height: 34)
                                }
                            }

                            PreferenceCard {
                                PreferenceRow(icon: "checkmark.circle.fill", title: "Auto-dismiss after copy", subtitle: "Close window automatically after copying an item") {
                                    Toggle("", isOn: $preferences.autoDismiss)
                                        .toggleStyle(.switch)
                                        .labelsHidden()
                                        .frame(height: 34)
                                }
                            }
                            
                            PreferenceCard {
                                PreferenceRow(icon: "square.grid.2x2", title: "Grid View Density", subtitle: "Adjust how compact the grid view is") {
                                    Picker("Grid Density", selection: $preferences.gridDensity) {
                                        ForEach(GridDensity.allCases) { density in
                                            Text(density.description).tag(density)
                                        }
                                    }
                                    .pickerStyle(.segmented)
                                    .controlSize(.regular)
                                    .frame(height: 34)
                                    .onChange(of: preferences.gridDensity) { _old, _new in
                                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) { }
                                    }
                                }
                            }

                            PreferenceCard {
                                VStack(alignment: .leading, spacing: 12) {
                                    HStack {
                                        Image(systemName: "archivebox.fill")
                                            .font(.system(size: 14, weight: .semibold))
                                            .foregroundColor(.secondary)
                                        Text("Storage")
                                            .font(.headline)
                                    }

                                    storageStatsView

                                    Divider()

                                    PreferenceRow(icon: "calendar.badge.minus", title: "Auto-delete old items", subtitle: "Keep history clean by removing items older than a set period") {
                                        Picker("Delete after", selection: $preferences.storagePolicy) {
                                            ForEach(StoragePolicy.allCases) { policy in
                                                Text(policy.description).tag(policy)
                                            }
                                        }
                                        .pickerStyle(.segmented)
                                        .controlSize(.regular)
                                        .frame(height: 34)
                                    }
                                }
                            }
                        }
                        .padding(.top, 4)
                        .padding(.bottom, 18)
                    }
                    .padding(.top, 16) // 16px top margin as requested
                    .padding(.horizontal, adaptiveHorizontalPadding(for: geo.size.width))
                    .frame(maxWidth: .infinity)
                    .transition(.opacity.combined(with: .scale(scale: 0.98)))
                    .animation(.easeOut(duration: 0.22), value: didAppear)
                    .onAppear {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) { didAppear = true }
                    }
                }
                .scrollContentBackground(.hidden)
                .background(
                    // adaptive material: thin in light, regular in dark for subtle depth
                    (colorScheme == .dark ? AnyView(Color.clear.background(.regularMaterial)) : AnyView(Color.clear.background(.thinMaterial)))
                )

                // Floating Done button — top-right
                DoneButton {
                    if let window = NSApp.keyWindow { window.close() }
                }
                .padding([.top, .trailing], 12)
            }
        }
        .frame(minWidth: 460, minHeight: 420)
        .alert("Accessibility Permission Required", isPresented: $showAccessibilityAlert) {
            Button("Open Settings") { openAccessibilityPreferences() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("To auto-paste into the front app ClippyFM needs Accessibility permission. Open System Settings → Privacy & Security → Accessibility to grant it.")
        }
    }

    // MARK: - Header
    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Preferences")
                    .font(.title3.bold())

                Text("Configure ClippyFM — shortcuts and behavior")
                    .font(.callout)
                    .foregroundColor(.secondary)
            }

            Spacer()
        }
        .padding(.vertical, 4)
    }

    private var storageStatsView: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading) {
                Text("Total Items")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text("\(ClipboardStorage.shared.items.count)")
                    .font(.system(size: 18, weight: .bold))
            }
            
            VStack(alignment: .leading) {
                Text("Disk Usage")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(ClipboardStorage.shared.getDiskUsage())
                    .font(.system(size: 18, weight: .bold))
            }
        }
        .padding(.leading, 30)
    }

    // MARK: - Helpers
    private func adaptiveHorizontalPadding(for width: CGFloat) -> CGFloat {
        return width < 520 ? 12 : 16
    }

    // New helper: produce a formatted hotkey like "⌘⇧K"
    private func formattedHotkey() -> String {
        // Prefer numeric storage from preferences; fall back to preferences.hotkeyString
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

    // Map a hardware keyCode to a displayable character using TISInputSource & UCKeyTranslate
    private func keyCodeToChar(_ keyCode: UInt16) -> String? {
        // Create keyboard layout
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

    // MARK: - Accessibility helpers
    private func checkAccessibilityPermission() -> Bool {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: false] as CFDictionary
        return AXIsProcessTrustedWithOptions(options)
    }

    private func openAccessibilityPreferences() {
        // Use Ventura+ System Settings URI when available, otherwise fallback to System Preferences URI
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

// MARK: - PreferenceRow
struct PreferenceRow<Trailing: View>: View {
    let icon: String
    let title: String
    let subtitle: String?
    let trailing: () -> Trailing

    init(icon: String, title: String, subtitle: String? = nil, @ViewBuilder trailing: @escaping () -> Trailing) {
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.trailing = trailing
    }

    var body: some View {
        HStack(alignment: .center) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.accentColor)
                .frame(width: 18, alignment: .leading) // consistent icon width

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .semibold))
                if let subtitle {
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
            }

            Spacer(minLength: 12)

            trailing()
                .animation(.spring(response: 0.25, dampingFraction: 0.8), value: UUID())
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}

// MARK: - PreferenceCard
struct PreferenceCard<Content: View>: View {
    let content: () -> Content
    @State private var isHovered = false
    @Environment(\.colorScheme) private var colorScheme

    init(@ViewBuilder content: @escaping () -> Content) {
        self.content = content
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            content()
        }
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(colorScheme == .dark ? Color(nsColor: NSColor.windowBackgroundColor).opacity(0.06) : Color(nsColor: NSColor.windowBackgroundColor).opacity(0.80))
        )
        .shadow(color: Color.black.opacity(0.05), radius: isHovered ? 6 : 3, x: 0, y: isHovered ? 3 : 1)
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.0))
        )
        .onHover { hovering in
            withAnimation(.easeInOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
        .animation(.easeInOut(duration: 0.15), value: isHovered)
    }
}

// MARK: - Hotkey Recorder Button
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
                    .foregroundStyle(isRecording ? .red : .primary)
                    .frame(width: 18)

                Text(isRecording ? NSLocalizedString("press_keys", comment: "Text when recording hotkey") : currentHotkey)
                    .font(.system(.body, design: .monospaced))
                    .foregroundColor(.primary)

                Spacer()
            }
            .padding(.horizontal, 12)
            .frame(minWidth: 120, idealHeight: 34, maxHeight: 36)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(colorScheme == .dark ? Color(nsColor: NSColor.secondarySystemFill) : Color(nsColor: NSColor.systemFill))
            )
            .shadow(color: Color.black.opacity(isHovered ? 0.08 : 0.03), radius: isHovered ? 6 : 2, x: 0, y: isHovered ? 3 : 1)
            .scaleEffect(isHovered ? 1.006 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.8), value: isHovered)
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) { isHovered = hovering }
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
        .onDisappear { stopRecording() }
    }

    private func startRecording() {
        isRecording = true

        eventMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .flagsChanged]) { event in
            if event.type == .keyDown {
                let keyCode = event.keyCode
                let modifiers = event.modifierFlags

                // Convert NSEvent modifiers to Carbon modifiers
                var carbonModifiers: UInt32 = 0
                if modifiers.contains(.command) { carbonModifiers |= UInt32(cmdKey) }
                if modifiers.contains(.shift) { carbonModifiers |= UInt32(shiftKey) }
                if modifiers.contains(.option) { carbonModifiers |= UInt32(optionKey) }
                if modifiers.contains(.control) { carbonModifiers |= UInt32(controlKey) }

                // Only accept if we have modifiers and a key
                if carbonModifiers != 0 {
                    onRecord(UInt32(keyCode), carbonModifiers)
                    stopRecording()

                    // Haptic feedback
                    if !isRunningInPreviewsOrPlaygrounds() {
                        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
                    }
                }

                return nil // Consume the event
            }
            return event
        }
    }

    private func stopRecording() {
        if let monitor = eventMonitor {
            NSEvent.removeMonitor(monitor)
            eventMonitor = nil
        }
        isRecording = false
        pulse = false
    }
}

// MARK: - Done Button
struct DoneButton: View {
    let action: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: action) {
            Text("Done")
                .frame(minWidth: 76)
        }
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .cornerRadius(10)
        .shadow(color: Color.black.opacity(hovering ? 0.12 : 0.06), radius: hovering ? 6 : 2, x: 0, y: hovering ? 3 : 1)
        .scaleEffect(hovering ? 1.03 : 1)
        .animation(.spring(response: 0.25, dampingFraction: 0.8), value: hovering)
        .onHover { hover in
            withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) { hovering = hover }
        }
    }
}

// MARK: - Preview

#Preview {
    PreferencesView()
}
