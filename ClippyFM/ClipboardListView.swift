import SwiftUI
import Foundation

/// ClipboardListView: lightweight list container for `ClipboardItem` rows.
/// - Uses a ScrollView + LazyVStack(spacing: 12) as requested.
/// - Rows have a gentle entrance animation and are fixed height via `ClipboardItemRow`.
/// - Supports keyboard navigation with arrow keys, Enter to copy, Delete to remove
struct ClipboardListView: View {
    let items: [ClipboardItem]
    @Binding var selectedId: UUID?
    let selectionNamespace: Namespace.ID

    // Action callbacks
    var onCopy: (ClipboardItem) -> Void
    var onTogglePin: (ClipboardItem) -> Void
    var onDelete: (ClipboardItem) -> Void
    var onExport: (ClipboardItem) -> Void
    
    @State private var currentSelectedIndex: Int = 0

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 4) {
                ForEach(Array(items.enumerated()), id: \.element.id) { index, item in
                    ClipboardItemRow(
                        item: item,
                        isSelected: selectedId == item.id,
                        selectionNamespace: selectionNamespace,
                        onCopy: { onCopy(item) },
                        onTogglePin: { onTogglePin(item) },
                        onDelete: { onDelete(item) },
                        onExport: { onExport(item) }
                    )
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            selectedId = (selectedId == item.id) ? nil : item.id
                            currentSelectedIndex = index
                        }
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 16)
        }
        .scrollContentBackground(.hidden)
        .onKeyPress { keyPress in
            handleKeyPress(keyPress)
        }
    }
    
    private func handleKeyPress(_ keyPress: KeyPress) -> KeyPress.Result {
        switch keyPress.key {
        case .upArrow:
            navigateUp()
            return .handled
        case .downArrow:
            navigateDown()
            return .handled
        case .return:
            if let selectedId = selectedId, let selectedItem = items.first(where: { $0.id == selectedId }) {
                onCopy(selectedItem)
            }
            return .handled
        case .delete:
            if let selectedId = selectedId, let selectedItem = items.first(where: { $0.id == selectedId }) {
                onDelete(selectedItem)
            }
            return .handled
        default:
            // Handle character input from keyPress.characters
            if let char = keyPress.characters.first {
                // Handle number keys (1-9) for quick copy
                if keyPress.modifiers == .command, let number = Int(String(char)), (1...9).contains(number) {
                    let index = number - 1 // 1 maps to index 0, 2 to index 1, etc.
                    if index < items.count {
                        let item = items[index]
                        onCopy(item)
                        // Visual feedback: select the item briefly
                        withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                            selectedId = item.id
                            currentSelectedIndex = index
                        }
                        return .handled
                    }
                }
                // Handle 'p' or 'P' for pin toggle
                if String(char).lowercased() == "p" {
                    if let selectedId = selectedId, let selectedItem = items.first(where: { $0.id == selectedId }) {
                        onTogglePin(selectedItem)
                        return .handled
                    }
                }
            }
            return .ignored
        }
    }
    
    private func navigateUp() {
        guard !items.isEmpty else { return }
        let newIndex = max(0, currentSelectedIndex - 1)
        currentSelectedIndex = newIndex
        withAnimation(.easeInOut(duration: 0.15)) {
            selectedId = items[newIndex].id
        }
    }
    
    private func navigateDown() {
        guard !items.isEmpty else { return }
        let newIndex = min(items.count - 1, currentSelectedIndex + 1)
        currentSelectedIndex = newIndex
        withAnimation(.easeInOut(duration: 0.15)) {
            selectedId = items[newIndex].id
        }
    }
}

// MARK: - Preview

#if !CLIPPYFM_CLI
#Preview {
    VStack {
        let items = [
            ClipboardItem(type: .text, text: "Hello, this is some sample text to preview clipping UI and check truncation and layout stability.", imageFilename: nil, displayName: nil, originalImagePath: nil, date: Date().addingTimeInterval(-60 * 5), pinned: false),
            ClipboardItem(type: .image, text: nil, imageFilename: nil, displayName: "PreviewImage.png", originalImagePath: nil, date: Date().addingTimeInterval(-3600), pinned: true),
            ClipboardItem(type: .text, text: "Short note", imageFilename: nil, displayName: nil, originalImagePath: nil, date: Date(), pinned: false)
        ]

        ClipboardListView(items: items, selectedId: .constant(nil), selectionNamespace: Namespace().wrappedValue, onCopy: {_ in}, onTogglePin: {_ in}, onDelete: {_ in}, onExport: {_ in})
            .frame(width: 540, height: 420)
            .padding()
    }
}
#endif
