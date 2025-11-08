import SwiftUI

struct ClipboardMainView: View {
    @State private var isGridView = false
    @State private var selectedId: UUID? = nil
    @Namespace private var selectionNamespace
    let items: [ClipboardItem]
    // Action callbacks
    var onCopy: (ClipboardItem) -> Void = { _ in }
    var onTogglePin: (ClipboardItem) -> Void = { _ in }
    var onDelete: (ClipboardItem) -> Void = { _ in }
    var onExport: (ClipboardItem) -> Void = { _ in }

    var body: some View {
        VStack(spacing: 0) {
            // Header with toggle tab
            HStack {
                Spacer()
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
                .padding(.trailing, 12)
                .padding(.top, 8)
            }
            .zIndex(1)

            // Animated content switching
            ZStack {
                if isGridView {
                    GridView(items: items, onCopy: onCopy, onTogglePin: onTogglePin, onDelete: onDelete, onQuickLook: { _ in })
                        .transition(.opacity.combined(with: .scale(scale: 0.98)))
                } else {
                    ClipboardListView(items: items, selectedId: $selectedId, selectionNamespace: selectionNamespace, onCopy: onCopy, onTogglePin: onTogglePin, onDelete: onDelete, onExport: onExport)
                        .transition(.opacity.combined(with: .scale(scale: 0.98)))
                }
            }
            .animation(.spring(response: 0.25, dampingFraction: 0.8), value: isGridView)
        }
    }
}

// Toggle icon button
struct ToggleIconButton: View {
    let systemName: String
    let selected: Bool
    let accessibilityLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(selected ? .white : .primary)
                .frame(width: 28, height: 28)
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(selected ? Color.accentColor : Color(.systemFill).opacity(0.7))
                        .shadow(color: Color.black.opacity(selected ? 0.18 : 0.08), radius: selected ? 2 : 1, x: 0, y: 1)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .stroke(selected ? Color.accentColor : Color.clear, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
        .contentShape(RoundedRectangle(cornerRadius: 9, style: .continuous))
    }
}

#Preview {
    ClipboardMainView(items: [
        ClipboardItem(type: .text, text: "Sample text", imageFilename: nil, displayName: nil, originalImagePath: nil, date: Date(), pinned: false),
        ClipboardItem(type: .image, text: nil, imageFilename: "PreviewImage.png", displayName: "PreviewImage.png", originalImagePath: nil, date: Date(), pinned: true),
        ClipboardItem(type: .text, text: "Another note", imageFilename: nil, displayName: nil, originalImagePath: nil, date: Date(), pinned: false)
    ])
    .frame(width: 540, height: 420)
    .padding()
}
