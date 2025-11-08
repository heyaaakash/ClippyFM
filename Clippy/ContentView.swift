//
//  ContentView.swift
//  Clippy
//
//  Created by Aakash Rohilla on 07/11/25.
//

import SwiftUI
import UniformTypeIdentifiers

struct ContentView: View {
    @ObservedObject private var monitor = ClipboardMonitor.shared
    @ObservedObject private var preferences = Preferences.shared
    @State private var items: [ClipboardItem] = ClipboardStorage.shared.items
    @State private var selectedId: UUID?
    @State private var searchText = ""
    @Namespace private var selectionNamespace

    private let storage = ClipboardStorage.shared

    private var filteredItems: [ClipboardItem] {
        if searchText.isEmpty {
            return items
        } else {
            return items.filter {
                $0.text?.localizedCaseInsensitiveContains(searchText) ?? false
            }
        }
    }

    @State private var isVisible: Bool = true
    // Initialize the grid/list mode from user preferences (default is Grid)
    @State private var isGridView: Bool = Preferences.shared.preferredView == .grid

    var body: some View {
        ZStack {
            // Overlay to detect outside clicks
            if isVisible {
                Color.black.opacity(0.001)
                    .ignoresSafeArea()
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.18)) {
                            isVisible = false
                        }
                    }
            }
            if isVisible {
                VStack(spacing: 0) {
                    HStack(spacing: 8) {
                        SearchBar(
                            text: $searchText,
                            resultCount: filteredItems.count,
                            showResultCount: !searchText.isEmpty
                        )
                        .frame(height: 36)
                        .frame(minWidth: 0, maxWidth: 320)
                        Spacer(minLength: 0)
                        HStack(spacing: 8) {
                            ToggleIconButton(
                                systemName: "list.bullet",
                                selected: !isGridView,
                                accessibilityLabel: "Switch to list view",
                                action: {
                                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                        isGridView = false
                                    }
                                }
                            )
                            ToggleIconButton(
                                systemName: "square.grid.2x2",
                                selected: isGridView,
                                accessibilityLabel: "Switch to grid view",
                                action: {
                                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                                        isGridView = true
                                    }
                                }
                            )
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.top, 8)
                    .padding(.bottom, 4)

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
                .background(.ultraThinMaterial)
                // Reduce minimum width to match the narrower popover
                .frame(minWidth: 350) // let height be flexible so clipboard content can expand
                .cornerRadius(16)
                .shadow(color: .black.opacity(0.2), radius: 12, y: 6)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .onAppear {
            if !PreviewEnv.isRunningInPreviewsOrPlaygrounds() {
                monitor.startPolling()
            }
            refreshItems()
        }
        .onDisappear {
            if !PreviewEnv.isRunningInPreviewsOrPlaygrounds() {
                monitor.stopPolling()
            }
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
        .onKeyPress(.escape) {
            // Close window on Escape key
            if let window = NSApp.keyWindow {
                window.close()
            }
            return .handled
        }
    }

    private func refreshItems() {
        items = storage.items
    }

    private func copy(_ item: ClipboardItem) {
        ClipboardMonitor.shared.copyToPasteboard(item)
        if !PreviewEnv.isRunningInPreviewsOrPlaygrounds() {
            NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
        }
        
        // Show toast notification
        let itemPreview = item.type == .image
            ? item.displayName ?? "Image"
            : (item.text?.prefix(30).trimmingCharacters(in: .whitespaces) ?? "Item")
        ToastManager.shared.show("✓ Copied: \(itemPreview)", type: .success, duration: 2.0)

        // Auto-dismiss after copy if enabled
        if preferences.autoDismiss {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                if let window = NSApp.keyWindow {
                    window.close()
                }
            }
        }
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
