import AppKit
import SwiftUI
import UniformTypeIdentifiers

struct QuickSelectView: View {
    @StateObject private var viewModel = QuickSelectViewModel()
    @FocusState private var isSearchFocused: Bool
    @State private var keyMonitor: Any?
    @ObservedObject private var preferences = Preferences.shared

    var body: some View {
        ZStack {
            GlassBackground(material: .hudWindow, blendingMode: .behindWindow)
            
            VStack(spacing: 0) {
                // Header: Search & Chips
                VStack(spacing: 12) {
                    HStack(spacing: 12) {
                        Image(systemName: "magnifyingglass")
                            .font(.title3)
                            .foregroundColor(.secondary)
                        
                        TextField("Search clipboard...", text: $viewModel.searchText)
                            .textFieldStyle(.plain)
                            .font(.title3)
                            .focused($isSearchFocused)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 16)
                    
                    // Chips
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(QuickSelectViewModel.Chip.allCases, id: \.self) { chip in
                                ChipButton(title: chip.rawValue, isSelected: viewModel.selectedChip == chip) {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                                        viewModel.selectedChip = chip
                                    }
                                }
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                    .padding(.bottom, 12)
                }
                .background(Color(nsColor: .controlBackgroundColor).opacity(0.3))
                
                Divider()
                    .overlay(UITheme.borderColor)
                
                // Main Content: List + Preview
                HStack(spacing: 0) {
                    // Left: List
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(spacing: 4) {
                                ForEach(Array(viewModel.filteredItems.enumerated()), id: \.element.id) { index, item in
                                    ClipboardItemRow(
                                        item: item,
                                        isSelected: viewModel.selectedIndex == index,
                                        selectionNamespace: Namespace().wrappedValue, // Not used in new row
                                        onCopy: { performCopy(item) },
                                        onTogglePin: { togglePin(for: item) },
                                        onDelete: { delete(item) },
                                        onExport: { export(item) }
                                    )
                                    .id(index)
                                    .onTapGesture {
                                        viewModel.selectedIndex = index
                                    }
                                }
                            }
                            .padding(.vertical, 8)
                            .padding(.horizontal, 8)
                        }
                        .frame(width: 280)
                        .onChange(of: viewModel.selectedIndex) { _, newIndex in
                            withAnimation {
                                proxy.scrollTo(newIndex, anchor: .center)
                            }
                        }
                    }
                    
                    Divider()
                        .overlay(UITheme.borderColor)
                    
                    // Right: Preview
                    PreviewPanel(item: viewModel.selectedItem())
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                
                // Footer
                KeyboardHintsFooter()
            }
        }
        .frame(width: UIConstants.quickSelectWidth, height: UIConstants.quickSelectHeight)
        .cornerRadius(UITheme.cornerRadiusLarge)
        .overlay(
            RoundedRectangle(cornerRadius: UITheme.cornerRadiusLarge)
                .stroke(UITheme.borderColor.opacity(0.5), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.3), radius: 20, x: 0, y: 10)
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
        // Hidden button to handle Enter key
        .background(
            Button("Copy") {
                copySelectionToPasteboard()
            }
            .keyboardShortcut(.defaultAction)
            .hidden()
        )
    }

    private func performCopy(_ item: ClipboardItem) {
        ClipboardMonitor.shared.copyToPasteboard(item)
        if !PreviewEnv.isRunningInPreviewsOrPlaygrounds() {
            SoundPlayer.playCopySound()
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

    // Keyboard monitoring for arrow keys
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
            case 35: // P (Pin)
                if event.modifierFlags.contains(.command) { return event } // Allow Cmd+P if needed
                if let item = viewModel.selectedItem() {
                    togglePin(for: item)
                    return nil
                }
                return event
            case 51: // Delete (Backspace)
                if event.modifierFlags.contains(.command) {
                    if let item = viewModel.selectedItem() {
                        delete(item)
                        return nil
                    }
                }
                return event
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

struct ChipButton: View {
    let title: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 12, weight: isSelected ? .semibold : .medium))
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    Capsule()
                        .fill(isSelected ? Color.accentColor : Color.primary.opacity(0.05))
                )
                .foregroundColor(isSelected ? .white : .primary)
                .overlay(
                    Capsule()
                        .strokeBorder(isSelected ? Color.clear : Color.primary.opacity(0.1), lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }
}

private struct PreviewEnv {
    static func isRunningInPreviewsOrPlaygrounds() -> Bool {
        let env = ProcessInfo.processInfo.environment
        return env["XCODE_RUNNING_FOR_PREVIEWS"] == "1" || env["XCODE_RUNNING_FOR_PLAYGROUNDS"] == "1"
    }
}
