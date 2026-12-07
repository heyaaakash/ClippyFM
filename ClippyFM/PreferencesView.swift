import SwiftUI
import Carbon
import AppKit

struct PreferencesView: View {
    @ObservedObject private var preferences = Preferences.shared
    @State private var isRecordingHotkey = false
    @State private var showClearAlert = false
    var onClose: () -> Void = {}

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 12) {
                Button(action: onClose) {
                    Image(systemName: "chevron.left")
                        .frame(width: 28, height: 28)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Back to clipboard")
                Text("Settings").font(.headline)
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            Divider()
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    sectionTitle("General")
                    VStack(alignment: .leading, spacing: 14) {
                        Toggle("Start at login", isOn: $preferences.startAtLogin)
                        Divider()
                        HStack {
                            Text("History size")
                            Spacer()
                            Picker("History size", selection: $preferences.maxItems) {
                                Text("30 items").tag(30)
                                Text("60 items").tag(60)
                                Text("90 items").tag(90)
                            }
                            .labelsHidden().frame(width: 110)
                        }
                        Divider()
                        Toggle("Sound effects", isOn: $preferences.enableSoundEffect)
                        Divider()
                        Toggle("Close after copying", isOn: $preferences.autoDismiss)
                    }
                    .toggleStyle(.switch)
                    sectionTitle("Shortcut")
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Open clipboard").font(.subheadline)
                        HotkeyRecorderButton(isRecording: $isRecordingHotkey, currentHotkey: preferences.hotkeyString) { keyCode, modifiers in
                            preferences.hotkeyKeyCode = keyCode
                            preferences.hotkeyModifiers = modifiers
                        }
                        Text("Click the shortcut, then press a key with Command, Option, Control, or Shift. Press Escape to cancel.")
                            .font(.caption).foregroundStyle(.secondary)
                    }
                    sectionTitle("History")
                    VStack(alignment: .leading, spacing: 10) {
                        Text("Keep items for").font(.subheadline)
                        Picker("Keep items for", selection: $preferences.storagePolicy) {
                            ForEach(StoragePolicy.allCases) { policy in Text(policy.description).tag(policy) }
                        }
                        .labelsHidden()
                        Text("Expired items are removed when the app loads history.")
                            .font(.caption).foregroundStyle(.secondary)
                        HStack {
                            Text("Clear clipboard history")
                            Spacer()
                            Button("Clear all") { showClearAlert = true }
                        }
                    }
                    Text("Clipboard history may contain sensitive information. App exclusions are not available yet.")
                        .font(.caption).foregroundStyle(.secondary)
                    Divider()
                    HStack {
                        Text("ClippyFM \(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "")")
                            .font(.caption).foregroundStyle(.secondary)
                        Spacer()
                        Link("GitHub", destination: URL(string: "https://github.com/heyaaakash/ClippyFM")!)
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .alert("Clear all clipboard history?", isPresented: $showClearAlert) {
            Button("Clear", role: .destructive) { ClipboardStorage.shared.clearAll() }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("This action cannot be undone.")
        }
    }

    private func sectionTitle(_ title: String) -> some View {
        Text(title).font(.headline)
    }
}

// MARK: - HotkeyRecorderButton
struct HotkeyRecorderButton: View {
    @Binding var isRecording: Bool
    let currentHotkey: String
    let onRecord: (UInt32, UInt32) -> Void

    @State private var eventMonitor: Any?
    @State private var needsModifier = false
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

                Text(isRecording ? (needsModifier ? "Add a modifier" : "Press shortcut…") : currentHotkey)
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
        .onDisappear { stopRecording() }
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
        needsModifier = false
        PanelNavigation.shared.isRecordingShortcut = true
        isRecording = true
        eventMonitor = NSEvent.addLocalMonitorForEvents(matching: [.keyDown]) { event in
            if event.keyCode == UInt16(kVK_Escape) {
                self.stopRecording()
                return nil
            }
            let keyCode = UInt32(event.keyCode)

            // Convert NSEvent.ModifierFlags to Carbon modifiers
            var carbonModifiers: UInt32 = 0
            if event.modifierFlags.contains(.command) { carbonModifiers |= UInt32(cmdKey) }
            if event.modifierFlags.contains(.option) { carbonModifiers |= UInt32(optionKey) }
            if event.modifierFlags.contains(.control) { carbonModifiers |= UInt32(controlKey) }
            if event.modifierFlags.contains(.shift) { carbonModifiers |= UInt32(shiftKey) }
            
            guard carbonModifiers != 0 else {
                self.needsModifier = true
                return nil
            }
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
        PanelNavigation.shared.isRecordingShortcut = false
    }
}
