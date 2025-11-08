import SwiftUI
import Foundation // Ensure ClipboardItem is imported from the correct module

/// ClipboardListView: lightweight list container for `ClipboardItem` rows.
/// - Uses a ScrollView + LazyVStack(spacing: 12) as requested.
/// - Rows have a gentle entrance animation and are fixed height via `ClipboardItemRow`.
struct ClipboardListView: View {
    let items: [ClipboardItem]
    @Binding var selectedId: UUID?
    let selectionNamespace: Namespace.ID

    // Action callbacks
    var onCopy: (ClipboardItem) -> Void
    var onTogglePin: (ClipboardItem) -> Void
    var onDelete: (ClipboardItem) -> Void
    var onExport: (ClipboardItem) -> Void

    var body: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(items) { item in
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
                        }
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .padding(.horizontal, 12)
        }
        .scrollContentBackground(.hidden)
    }
}

// MARK: - Preview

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
