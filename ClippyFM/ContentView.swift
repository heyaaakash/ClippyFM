//
//  ContentView.swift
//  ClippyFM
//
//  Created by Aakash Rohilla on 07/11/25.
//

import SwiftUI
import UniformTypeIdentifiers
import AppKit

struct ContentView: View {
    @ObservedObject private var monitor = ClipboardMonitor.shared
    @ObservedObject private var preferences = Preferences.shared
    #if CLIPPYFM_SCREENSHOTS
    @State private var items: [ClipboardItem] = ScreenshotFixtures.items
    #else
    @State private var items: [ClipboardItem] = ClipboardStorage.shared.items
    #endif
    @State private var selectedId: UUID?
    @State private var searchText = ""
    @State private var selectedChip: Chip = .all
    @Namespace private var selectionNamespace

    private let storage = ClipboardStorage.shared

    private var filteredItems: [ClipboardItem] {
        // First filter by chip selection
        let byChip: [ClipboardItem] = {
            switch selectedChip {
            case .all:
                return items
            case .text:
                return items.filter { $0.type == .text }
            case .images:
                return items.filter { $0.type == .image }
            case .files:
                return items.filter { $0.type == .text && ($0.text?.hasPrefix("file://") ?? false) }
            case .links:
                return items.filter { item in
                    guard item.type == .text, let txt = item.text else { return false }
                    return Self.containsLink(in: txt)
                }
            case .pinned:
                return items.filter { $0.pinned }
            }
        }()

        // Then apply search text (if any)
        guard !searchText.isEmpty else { return byChip }

        return byChip.filter { item in
            // Prefer matching against text for text items, and displayName for images
            if let text = item.text, !text.isEmpty {
                return text.localizedCaseInsensitiveContains(searchText)
            }

            if let name = item.displayName, !name.isEmpty {
                return name.localizedCaseInsensitiveContains(searchText)
            }

            return false
        }
    }

    private enum Chip: String, CaseIterable {
        case all = "All"
        case text = "Text"
        case images = "Images"
        case files = "Files"
        case links = "Links"
        case pinned = "Pinned"
    }

    private static func containsLink(in text: String) -> Bool {
        // Use NSDataDetector to detect links in the text
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else { return false }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        let matches = detector.matches(in: text, options: [], range: range)
        return !matches.isEmpty
    }

    @State private var isVisible: Bool = true
    @ObservedObject private var navigation = PanelNavigation.shared
    // Initialize the grid/list mode from user preferences (default is Grid)
    #if CLIPPYFM_SCREENSHOTS
    @State private var isGridView: Bool = ProcessInfo.processInfo.environment["CLIPPYFM_SCREENSHOT_VIEW"] != "list"
    #else
    @State private var isGridView: Bool = Preferences.shared.preferredView == .grid
    #endif
    

    var body: some View {
        ZStack {
            // Overlay to detect outside clicks
            if isVisible {
                Color.black.opacity(0.001)
                    .ignoresSafeArea()
                    .onTapGesture {
                        // Request that the popover/window be closed by the controller
                        NotificationCenter.default.post(name: .clippyFMShouldClosePopover, object: nil)
                    }
            }
            if isVisible {
                VStack(spacing: 0) {
                    if navigation.showingSettings {
                        PreferencesView(onClose: { navigation.showingSettings = false })
                    } else {
                    HStack(spacing: 8) {
                        // Single toggle button on the left that shows the active view icon
                        ToggleIconButton(
                            systemName: isGridView ? "square.grid.2x2" : "list.bullet",
                            selected: true, // visually highlight the active state
                            accessibilityLabel: isGridView ? "Grid view" : "List view",
                            action: {
                                withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                    isGridView.toggle()
                                    // Persist user preference
                                    preferences.preferredView = isGridView ? .grid : .list
                                }
                            }
                        )

                        Spacer()

                        SearchBar(
                            text: $searchText,
                            resultCount: filteredItems.count,
                            showResultCount: !searchText.isEmpty
                        )
                        .frame(height: 36)
                        .frame(minWidth: 200, maxWidth: 420)

                        Spacer()

                        // Settings button on the right
                        ToggleIconButton(
                            systemName: "gearshape",
                            selected: false,
                            accessibilityLabel: "Preferences",
                            action: {
                                navigation.showingSettings = true
                            }
                        )
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 8)
                    .padding(.bottom, 4)

                    // Chips bar below search
                    HStack(spacing: 8) {
                        ForEach(Chip.allCases, id: \ .self) { chip in
                            Button(action: {
                                withAnimation(.easeInOut) {
                                    selectedChip = chip
                                }
                            }) {
                                Text(chip.rawValue)
                                    .font(.caption)
                                    .padding(.vertical, 6)
                                    .padding(.horizontal, 10)
                                    .background(
                                        Group {
                                            if selectedChip == chip {
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(Color.accentColor.opacity(0.16))
                                            } else {
                                                RoundedRectangle(cornerRadius: 12)
                                                    .fill(Color(nsColor: .controlBackgroundColor))
                                            }
                                        }
                                    )
                                    .foregroundColor(selectedChip == chip ? .accentColor : .primary)
                            }
                            .buttonStyle(.plain)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 6)

                    if filteredItems.isEmpty {
                        EmptyStateView(searchText: searchText, hasItems: !items.isEmpty)
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                    } else {
                        ClipboardMainView(
                            items: filteredItems,
                            onCopy: { item in copy(item) },
                            onTogglePin: { item in togglePin(for: item) },
                            onDelete: { item in delete(item) },
                            onExport: { item in export(item) },
                            isGridView: $isGridView
                        )
                    }
                    }
                }
                .background(.ultraThinMaterial)
                // Reduce minimum width to match the narrower popover
                .frame(minWidth: 380) // let height be flexible so clipboard content can expand
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.2), radius: 12, y: 6)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .onAppear {
            #if !CLIPPYFM_SCREENSHOTS
            if !PreviewEnv.isRunningInPreviewsOrPlaygrounds() {
                monitor.startPolling()
            }
            #endif
            refreshItems()
        }
        .onDisappear {
            #if !CLIPPYFM_SCREENSHOTS
            if !PreviewEnv.isRunningInPreviewsOrPlaygrounds() {
                monitor.stopPolling()
            }
            #endif
        }
        .onReceive(NotificationCenter.default.publisher(for: ClipboardStorage.didUpdateNotification)) { _ in
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                refreshItems()
            }
        }
        .onReceive(monitor.$lastSeen) { _ in
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                refreshItems()
            }
        }
        .onReceive(preferences.$preferredView) { newMode in
            // Keep local state in sync with persisted preference
            #if !CLIPPYFM_SCREENSHOTS
            isGridView = (newMode == .grid)
            #endif
        }
        .onKeyPress(.escape) {
            if navigation.showingSettings {
                navigation.showingSettings = false
                return .handled
            }
            // Close window on Escape key
            if let window = NSApp.keyWindow {
                window.close()
            }
            return .handled
        }
    }

    private func refreshItems() {
        #if !CLIPPYFM_SCREENSHOTS
        items = storage.items
        #endif
    }

    private func copy(_ item: ClipboardItem) {
        #if CLIPPYFM_PREVIEW_TEST
        PreviewFixtureState.shared.lastCopied = item.displayName ?? item.text ?? "image"
        if preferences.autoDismiss { PreviewFixtureState.shared.dismissRequested = true }
        return
        #else
        ClipboardMonitor.shared.copyToPasteboard(item)
        if !PreviewEnv.isRunningInPreviewsOrPlaygrounds() {
            // Play a subtle sound if the user enabled sound effects
            if preferences.enableSoundEffect {
                // Respect the 'stop in focus mode' toggle if implemented
                if !(preferences.stopSoundInFocusMode && isFocusModeActive()) {
                    NSSound(named: "Tink")?.play()
                }
            }

            NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
        }
        
        // Show toast notification
        let itemPreview = item.type == .image
            ? item.displayName ?? "Image"
            : (item.text?.prefix(30).trimmingCharacters(in: .whitespaces) ?? "Item")
        ToastManager.shared.show("✓ Copied: \(itemPreview)", type: .success, duration: 2.0)

        // Auto-dismiss after copy if enabled
        if preferences.autoDismiss {
            NotificationCenter.default.post(name: .clippyFMCopyAndClosePopover, object: nil)
        }
        #endif
    }

    // TODO: Improve detection for macOS Focus/Do Not Disturb state. For now this returns false.
    private func isFocusModeActive() -> Bool {
        return false
    }

    private func togglePin(for item: ClipboardItem) {
        storage.setPinned(!item.pinned, for: item.id)
        if !PreviewEnv.isRunningInPreviewsOrPlaygrounds() {
            NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
        }
    }

    private func delete(_ item: ClipboardItem) {
        storage.delete(item)
        if !PreviewEnv.isRunningInPreviewsOrPlaygrounds() {
            NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
        }

        ToastManager.shared.show(
            "Item deleted",
            type: .info,
            duration: 5.0,
            actionTitle: "Undo"
        ) {
            self.storage.undoLastDelete()
        }
    }

    // MARK: - Export

    private func export(_ item: ClipboardItem) {
        let panel = NSSavePanel()
        panel.canCreateDirectories = true
        panel.isExtensionHidden = false

        switch item.type {
        case .text:
            panel.nameFieldStringValue = "clipboard.txt"
            panel.allowedContentTypes = [.plainText]
        case .image:
            panel.nameFieldStringValue = "clipboard.tiff"
            panel.allowedContentTypes = [.tiff]
        }

        panel.begin { response in
            guard response == .OK, let url = panel.url else { return }
            do {
                switch item.type {
                case .text:
                    let data = (item.text ?? "").data(using: .utf8) ?? Data()
                    try data.write(to: url)
                case .image:
                    if let src = storage.imageURL(for: item) {
                        try FileManager.default.copyItem(at: src, to: url)
                    }
                }
            } catch {
                NSLog("Export failed: %{public}@", error.localizedDescription)
            }
        }
    }


}

// MARK: - Preview/Playground guard
private struct PreviewEnv {
    static func isRunningInPreviewsOrPlaygrounds() -> Bool {
        let env = ProcessInfo.processInfo.environment
        return env["XCODE_RUNNING_FOR_PREVIEWS"] == "1" || env["XCODE_RUNNING_FOR_PLAYGROUNDS"] == "1"
    }
}
