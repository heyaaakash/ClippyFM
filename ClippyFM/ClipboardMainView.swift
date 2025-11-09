import SwiftUI

struct ClipboardMainView: View {
    // parent owns the source of truth for Grid/List mode
    @Binding var isGridView: Bool
    @State private var selectedId: UUID? = nil
    @State private var showKeyboardHints = false
    @Namespace private var selectionNamespace
    let items: [ClipboardItem]

    // Action callbacks
    var onCopy: (ClipboardItem) -> Void = { _ in }
    var onTogglePin: (ClipboardItem) -> Void = { _ in }
    var onDelete: (ClipboardItem) -> Void = { _ in }
    var onExport: (ClipboardItem) -> Void = { _ in }

    init(
        items: [ClipboardItem],
        onCopy: @escaping (ClipboardItem) -> Void = { _ in },
        onTogglePin: @escaping (ClipboardItem) -> Void = { _ in },
        onDelete: @escaping (ClipboardItem) -> Void = { _ in },
        onExport: @escaping (ClipboardItem) -> Void = { _ in },
        isGridView: Binding<Bool> = .constant(false)
    ) {
        self.items = items
        self.onCopy = onCopy
        self.onTogglePin = onTogglePin
        self.onDelete = onDelete
        self.onExport = onExport
        self._isGridView = isGridView
    }

    private var pinnedItems: [ClipboardItem] { items.filter { $0.pinned } }
    private var unpinnedItems: [ClipboardItem] { items.filter { !$0.pinned } }

    private var hasAnyPinnedItems: Bool { !pinnedItems.isEmpty }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                // header removed — toggles are provided by the parent next to the search bar

                // Content
                ZStack {
                    if isGridView {
                        GridView(items: items, onCopy: onCopy, onTogglePin: onTogglePin, onDelete: onDelete, onQuickLook: { _ in })
                            .transition(.opacity.combined(with: .scale(scale: 0.98)))
                            .frame(maxHeight: .infinity)
                    } else {
                        GeometryReader { geo in
                            ClipboardListContent(
                                items: items,
                                selectedId: $selectedId,
                                selectionNamespace: selectionNamespace,
                                onCopy: onCopy,
                                onTogglePin: onTogglePin,
                                onDelete: onDelete,
                                onExport: onExport
                            )
                            .padding(.bottom, 8)
                            .padding(.top, 0)
                            .padding(.trailing, 12) // avoid overlay scrollbar
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.clear, lineWidth: 0)
                            )
                        }
                    }
                }
                .frame(maxHeight: .infinity, alignment: .top)
                .scrollContentBackground(.hidden)
                .animation(.spring(response: 0.25, dampingFraction: 0.8), value: isGridView)
            }

            // Keyboard hints overlay
            VStack {
                HStack {
                    Spacer()
                    KeyboardHintsView(isVisible: showKeyboardHints, position: .topRight)
                        .padding(12)
                }
                Spacer()
            }
            .zIndex(1000)
        }
        .onKeyPress { keyPress in
            if keyPress.characters == "?" {
                withAnimation(.easeInOut(duration: 0.15)) {
                    showKeyboardHints.toggle()
                }
                return .handled
            }
            return .ignored
        }
    }
}

// Toggle icon button
struct ToggleIconButton: View {
    let systemName: String
    let selected: Bool
    let accessibilityLabel: String
    let action: () -> Void

    init(systemName: String, selected: Bool, accessibilityLabel: String, action: @escaping () -> Void) {
        self.systemName = systemName
        self.selected = selected
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 16, weight: .semibold))
                .foregroundColor(selected ? .white : .primary)
                .frame(width: 28, height: 28)
                .background(
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(selected ? Color.accentColor : Color(.systemFill).opacity(0.7))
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

// MARK: - List content subview (keeps the parent body small)
private struct ClipboardListContent: View {
    let items: [ClipboardItem]
    @Binding var selectedId: UUID?
    let selectionNamespace: Namespace.ID

    var onCopy: (ClipboardItem) -> Void
    var onTogglePin: (ClipboardItem) -> Void
    var onDelete: (ClipboardItem) -> Void
    var onExport: (ClipboardItem) -> Void

    private var pinnedItems: [ClipboardItem] { items.filter { $0.pinned } }
    private var unpinnedItems: [ClipboardItem] { items.filter { !$0.pinned } }

    var body: some View {
        ScrollView {
            VStack(spacing: 8) {
                if !pinnedItems.isEmpty {
                    Text("Pinned")
                        .font(.headline)
                        .foregroundColor(.primary)
                        .padding(.horizontal, 12)
                        .padding(.top, 8)

                    LazyVStack(spacing: 8) {
                        ForEach(Array(pinnedItems.enumerated()), id: \.element.id) { _, item in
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
                        }
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 4)
                }

                if !unpinnedItems.isEmpty {
                    Text("Recent")
                        .font(.headline)
                        .foregroundColor(.primary)
                        .padding(.horizontal, 12)
                        .padding(.top, 8)

                    LazyVStack(spacing: 8) {
                        ForEach(Array(unpinnedItems.enumerated()), id: \.element.id) { _, item in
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
                        }
                    }
                    .padding(.horizontal, 12)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .scrollContentBackground(.hidden)
    }
}

#Preview {
    ClipboardMainView(items: [
        ClipboardItem(type: .text, text: "Sample text", imageFilename: nil, displayName: nil, originalImagePath: nil, date: Date(), pinned: false),
        ClipboardItem(type: .image, text: nil, imageFilename: "PreviewImage.png", displayName: "PreviewImage.png", originalImagePath: nil, date: Date(), pinned: true),
        ClipboardItem(type: .text, text: "Another note", imageFilename: nil, displayName: nil, originalImagePath: nil, date: Date(), pinned: false)
    ], isGridView: .constant(false))
    .frame(width: 540, height: 420)
    .padding()
}
