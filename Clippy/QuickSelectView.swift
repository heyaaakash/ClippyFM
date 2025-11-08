import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct QuickSelectView: View {
    @StateObject private var viewModel = QuickSelectViewModel()
    @FocusState private var isSearchFocused: Bool
    @Namespace private var selectionNamespace
    @State private var keyMonitor: Any?
    @State private var preferencesWindow: NSWindow?
    @ObservedObject private var preferences = Preferences.shared

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                ToggleIconButton(
                    systemName: preferences.preferredView == .grid ? "square.grid.2x2" : "list.bullet",
                    selected: true,
                    accessibilityLabel: preferences.preferredView == .grid ? "Grid view" : "List view",
                    action: {
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                            // Toggle the global preference so both QuickSelect and ContentView stay in sync
                            preferences.preferredView = (preferences.preferredView == .grid) ? .list : .grid
                        }
                    }
                )

                Spacer()

                SearchBar(text: $viewModel.searchText)
                    .padding(.horizontal)
                    .padding(.top)
                    .frame(height: 36)

                Spacer()

                ToggleIconButton(
                    systemName: "gearshape",
                    selected: false,
                    accessibilityLabel: "Preferences",
                    action: {
                        showPreferencesWindow()
                    }
                )
            }

            // Chips bar below search
            HStack(spacing: 8) {
                ForEach(QuickSelectViewModel.Chip.allCases, id: \.self) { chip in
                    Button(action: {
                        withAnimation(.easeInOut) {
                            viewModel.selectedChip = chip
                        }
                    }) {
                        Text(chip.rawValue)
                            .font(.caption)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 10)
                            .background(
                                Group {
                                    if viewModel.selectedChip == chip {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color.accentColor.opacity(0.16))
                                    } else {
                                        RoundedRectangle(cornerRadius: 12)
                                            .fill(Color(nsColor: .controlBackgroundColor))
                                    }
                                }
                            )
                            .foregroundColor(viewModel.selectedChip == chip ? .accentColor : .primary)
                    }
                    .buttonStyle(.plain)
                }
                Spacer(minLength: 0)
            }
            .padding(.horizontal)
            .padding(.bottom, 6)

            if viewModel.filteredItems.isEmpty {
                EmptyStateView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                HStack(spacing: 0) {
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(Array(viewModel.filteredItems.enumerated()), id: \.element.id) { index, item in
                                ClipboardItemRow(
                                    item: item,
                                    isSelected: viewModel.selectedIndex == index,
                                    selectionNamespace: selectionNamespace,
                                    onCopy: { performCopy(item) },
                                    onTogglePin: { togglePin(for: item) },
                                    onDelete: { delete(item) },
                                    onExport: { export(item) }
                                )
                                .onTapGesture {
                                    viewModel.selectedIndex = index
                                }
                            }
                        }
                        .padding()
                    }
                    .frame(width: 350)

                    Divider()

                    previewPane
                }
            }
        }
        .frame(width: 800, height: 500)
        .background(.ultraThinMaterial)
        .cornerRadius(16)
        .shadow(radius: 10, y: 4)
        .onAppear {
            self.isSearchFocused = true
            self.viewModel.refreshItems()
            startKeyMonitor()
        }
        .onDisappear {
            stopKeyMonitor()
        }
        .onReceive(NotificationCenter.default.publisher(for: ClipboardStorage.didUpdateNotification)) { _ in
            withAnimation(.spring(response: 0.35, dampingFraction: 0.75)) {
                viewModel.refreshItems()
            }
        }
        .background(
            Button("Copy") {
                copySelectionToPasteboard()
            }
            .keyboardShortcut(.defaultAction)
            .hidden()
        )
    }

    private var previewPane: some View {
        Group {
            if let item = viewModel.selectedItem() {
                switch item.type {
                case .image:
                    if let url = ClipboardStorage.shared.imageURL(for: item), let nsImage = NSImage(contentsOf: url) {
                        Image(nsImage: nsImage)
                            .resizable()
                            .scaledToFit()
                            .padding()
                    } else {
                        previewPlaceholder(text: "Image not available")
                    }
                case .text:
                    ScrollView {
                        Text(item.text ?? "")
                            .font(.body)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
            } else {
                previewPlaceholder(text: "Select an item to preview")
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private func previewPlaceholder(text: String) -> some View {
        VStack {
            Image(systemName: "eye.slash")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text(text)
                .font(.headline)
                .foregroundStyle(.secondary)
        }
    }

    private func performCopy(_ item: ClipboardItem) {
        ClipboardMonitor.shared.copyToPasteboard(item)
        if !PreviewEnv.isRunningInPreviewsOrPlaygrounds() {
            NSSound(named: "Tink")?.play()
            NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
        }
    }

    private func copySelectionToPasteboard() {
        if let item = viewModel.selectedItem() {
            performCopy(item)
        }
    }

    private func togglePin(for item: ClipboardItem) {
        ClipboardStorage.shared.setPinned(!item.pinned, for: item.id)
        if !PreviewEnv.isRunningInPreviewsOrPlaygrounds() {
            NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
        }
    }

    private func delete(_ item: ClipboardItem) {
        ClipboardStorage.shared.delete(item)
        if !PreviewEnv.isRunningInPreviewsOrPlaygrounds() {
            NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
        }
    }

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
                    if let src = ClipboardStorage.shared.imageURL(for: item) {
                        try FileManager.default.copyItem(at: src, to: url)
                    }
                }
            } catch {
                NSLog("Export failed: %{public}@", error.localizedDescription)
            }
        }
    }

    private func showPreferencesWindow() {
        if let window = preferencesWindow {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 480, height: 440),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
    window.title = "ClippyFM Preferences"
        window.center()
        window.contentView = NSHostingView(rootView: PreferencesView())
        window.isReleasedWhenClosed = false
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        preferencesWindow = window
    }

    // Keyboard monitoring for arrow keys (replacement for .onMoveCommand)
    private func startKeyMonitor() {
        stopKeyMonitor()
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            switch event.keyCode {
            case 125: // Down
                viewModel.selectNext()
                return nil
            case 126: // Up
                viewModel.selectPrevious()
                return nil
            default:
                return event
            }
        }
    }

    private func stopKeyMonitor() {
        if let monitor = keyMonitor {
            NSEvent.removeMonitor(monitor)
            keyMonitor = nil
        }
    }
}

private struct PreviewEnv {
    static func isRunningInPreviewsOrPlaygrounds() -> Bool {
        let env = ProcessInfo.processInfo.environment
        return env["XCODE_RUNNING_FOR_PREVIEWS"] == "1" || env["XCODE_RUNNING_FOR_PLAYGROUNDS"] == "1"
    }
}
