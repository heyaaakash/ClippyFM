import AppKit
import SwiftUI
import Combine

/// ThumbnailCache: caches small NSImage thumbnails using NSCache. Images are decoded/resized off the main thread.
final class ThumbnailCache {
    static let shared = ThumbnailCache()
    private let cache = NSCache<NSString, NSImage>()
    private let queue = DispatchQueue(label: "com.clippyfm.thumbnail", qos: .userInitiated)

    func thumbnail(for item: ClipboardItem, size: CGSize, completion: @escaping (NSImage?) -> Void) {
        let key = cacheKey(for: item, size: size)
        if let img = cache.object(forKey: key as NSString) {
            completion(img)
            return
        }

        queue.async {
            var result: NSImage? = nil
            if item.type == .image, let url = ClipboardStorage.shared.imageURL(for: item) {
                if let nsImage = NSImage(contentsOf: url) {
                    result = nsImage.resized(to: size)
                }
            }
            if let r = result {
                self.cache.setObject(r, forKey: key as NSString)
            }
            DispatchQueue.main.async {
                completion(result)
            }
        }
    }

    private func cacheKey(for item: ClipboardItem, size: CGSize) -> String {
        let id = item.id.uuidString
        return "thumbnail_\(id)_\(Int(size.width))x\(Int(size.height))"
    }
}

// MARK: - NSImage resizing helper
extension NSImage {
    func resized(to targetSize: CGSize) -> NSImage {
        let newImage = NSImage(size: targetSize)
        newImage.lockFocus()
        let rect = NSRect(origin: .zero, size: targetSize)
        self.draw(in: rect, from: NSRect(origin: .zero, size: self.size), operation: .copy, fraction: 1.0)
        newImage.unlockFocus()
        newImage.size = targetSize
        return newImage
    }
}

// MARK: - GridView
struct GridView: View {
    let items: [ClipboardItem]
    var onCopy: (ClipboardItem) -> Void
    var onTogglePin: (ClipboardItem) -> Void
    var onDelete: (ClipboardItem) -> Void
    var onQuickLook: (ClipboardItem) -> Void

    @State private var selection: Set<UUID> = []
    @State private var focusedId: UUID?
    @State private var quickLookItem: ClipboardItem?

    // For keyboard monitoring
    @State private var keyMonitor: Any?

    // Adaptive grid layout
    private var columns: [GridItem] {
        [GridItem(.adaptive(minimum: UIConstants.gridItemMinSize), spacing: UIConstants.gridSpacing)]
    }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: UIConstants.gridSpacing) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    // compute keyboard hint (unused visually unless you want to show it)
                    let hintNumber = (index % 9) + 1
                    let keyboardHint = "⌘ \(hintNumber)"

                    GridTile(
                        item: item,
                        keyboardHint: keyboardHint,
                        isSelected: selection.contains(item.id),
                        isFocused: focusedId == item.id,
                        onCopy: { onCopy(item) },
                        onPin: { onTogglePin(item) },
                        onDelete: { onDelete(item) },
                        onQuickLook: { quickLookItem = item; onQuickLook(item) },
                        onActivate: {
                            // selection/focus handled centrally
                            handleClick(on: item)
                            focusedId = item.id
                        }
                    )
                    .id(item.id)
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
            .frame(maxWidth: .infinity, alignment: .center)
        }
        .background(Color.clear)
        .onAppear { startKeyMonitor() }
        .onChange(of: items.map(\.id)) { _, _ in startKeyMonitor() }
        .onDisappear { stopKeyMonitor() }
        .sheet(item: $quickLookItem, content: { item in QuickLookSheet(item: item) })
        .animation(.spring(response: 0.28, dampingFraction: 0.8), value: selection)
    }

    // MARK: - Selection / Click handling
    private func handleClick(on item: ClipboardItem) {
        NSApp.keyWindow?.makeFirstResponder(nil)
        let flags = NSEvent.modifierFlags
        if flags.contains(.command) {
            // toggle selection
            if selection.contains(item.id) {
                selection.remove(item.id)
            } else {
                selection.insert(item.id)
            }
        } else if flags.contains(.shift), let last = focusedId, let lastIndex = items.firstIndex(where: { $0.id == last }), let newIndex = items.firstIndex(where: { $0.id == item.id }) {
            // range selection
            let range = min(lastIndex, newIndex) ... max(lastIndex, newIndex)
            for i in range {
                selection.insert(items[i].id)
            }
        } else {
            // single select
            selection = [item.id]
        }
    }

    // MARK: - Keyboard handling
    private func startKeyMonitor() {
        stopKeyMonitor()
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            // Let text fields and standard keyboard shortcuts receive their keys.
            guard let window = event.window, window == NSApp.keyWindow,
                  NSApp.modalWindow == nil, window.sheetParent == nil,
                  !(window.firstResponder is NSTextView),
                  event.modifierFlags.intersection([.command, .option, .control, .shift, .function]).isEmpty else { return event }

            // 'P' or 'p' for pin toggle - always available
            if let chars = event.characters, chars.lowercased() == "p" {
                if let focused = focusedId, let item = items.first(where: { $0.id == focused }) {
                    onTogglePin(item)
                }
                return nil
            }
            
            guard let focused = focusedId else { return event }
            switch event.keyCode {
            case 36: // Return
                if let item = items.first(where: { $0.id == focused }) {
                    onCopy(item)
                }
                return nil
            case 49: // Space
                if let item = items.first(where: { $0.id == focused }) {
                    quickLookItem = item
                }
                return nil
            case 51: // Delete
                if let item = items.first(where: { $0.id == focused }) {
                    // Confirm deletion
                    confirmDelete(item: item)
                }
                return nil
            case 123: // Left arrow
                moveFocus(offset: -1)
                return nil
            case 124: // Right arrow
                moveFocus(offset: 1)
                return nil
            case 125: // Down arrow
                // 2-column layout: jump by 2 rows
                moveFocus(offset: 2)
                return nil
            case 126: // Up arrow
                moveFocus(offset: -2)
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

    private func confirmDelete(item: ClipboardItem) {
        let panel = NSAlert()
        panel.messageText = "Delete this clipboard item?"
        panel.informativeText = "This action will remove the item from your clipboard history."
        panel.alertStyle = .warning
        panel.addButton(withTitle: "Delete")
        panel.addButton(withTitle: "Cancel")
        let resp = panel.runModal()
        if resp == .alertFirstButtonReturn {
            onDelete(item)
            selection.remove(item.id)
        }
    }

    // Move focus by a linear offset (clamped)
    private func moveFocus(offset: Int) {
        guard !items.isEmpty else { return }
        if let focused = focusedId, let currentIndex = items.firstIndex(where: { $0.id == focused }) {
            let newIndex = min(max(0, currentIndex + offset), items.count - 1)
            focusedId = items[newIndex].id
        } else {
            focusedId = items.first?.id
        }
    }
}

// Small helper view to simplify per-item construction so the compiler can type-check easily
private struct GridTile: View {
    let item: ClipboardItem
    let keyboardHint: String
    let isSelected: Bool
    let isFocused: Bool
    let onCopy: () -> Void
    let onPin: () -> Void
    let onDelete: () -> Void
    let onQuickLook: () -> Void
    let onActivate: () -> Void

    var body: some View {
        ClipboardTileView(
            item: item,
            isSelected: isSelected,
            isFocused: isFocused,
            keyboardHint: keyboardHint,
            onCopy: onCopy,
            onPin: onPin,
            onDelete: onDelete
        )
        .gesture(
            TapGesture(count: 2).exclusively(before: TapGesture(count: 1))
                .onEnded { result in
                    switch result {
                    case .first:
                        onQuickLook()
                    case .second:
                        let flags = NSEvent.modifierFlags
                        if flags.contains(.command) || flags.contains(.shift) {
                            onActivate()
                        } else {
                            NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
                            onCopy()
                        }
                    }
                }
        )
        .onHover { _ in /* hover handled inside tile view */ }
    }
}

// MARK: - Quick Look sheet fallback
struct QuickLookSheet: View {
    let item: ClipboardItem
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(item.type == .image ? "Image preview" : "Text preview")
                    .font(.headline)
                Spacer()
                Button("Done") { dismiss() }
                    .keyboardShortcut(.cancelAction)
            }
            .padding(16)
            Divider()
            if item.type == .image {
                if let url = ClipboardStorage.shared.imageURL(for: item), let image = NSImage(contentsOf: url) {
                    ScrollView([.horizontal, .vertical]) {
                        Image(nsImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: .infinity, maxHeight: 480)
                            .padding(16)
                    }
                } else {
                    Text("Image unavailable")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            } else if let text = item.text, !text.isEmpty {
                ScrollView {
                    Text(text)
                        .font(.system(.body, design: .monospaced))
                        .textSelection(.enabled)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(16)
                }
            } else {
                Text("No text to preview")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .frame(width: 360, height: 500)
    }
}
