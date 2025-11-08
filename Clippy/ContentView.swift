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

    var body: some View {
        VStack(spacing: 0) {
            SearchBar(text: $searchText)
                .padding(.horizontal)
                .padding(.top)

            if filteredItems.isEmpty {
                EmptyStateView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ClipboardMainView(
                    items: filteredItems,
                    onCopy: { item in copy(item) },
                    onTogglePin: { item in togglePin(for: item) },
                    onDelete: { item in delete(item) },
                    onExport: { item in export(item) }
                )
            }
        }
        .background(.ultraThinMaterial)
        .frame(width: 450, height: 500)
        .cornerRadius(16)
        .shadow(radius: 10, y: 4)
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
    }

    private func refreshItems() {
        items = storage.items
    }

    private func copy(_ item: ClipboardItem) {
        ClipboardMonitor.shared.copyToPasteboard(item)
        if !PreviewEnv.isRunningInPreviewsOrPlaygrounds() {
            NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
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
