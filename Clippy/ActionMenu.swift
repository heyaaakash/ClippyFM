import SwiftUI

struct ActionMenu: View {
    let item: ClipboardItem
    var onCopy: () -> Void
    var onTogglePin: () -> Void
    var onDelete: () -> Void

    var body: some View {
        Menu {
            // Use the shared menu content so the Menu (three-dot) and
            // any contextMenu that wants the same actions stay identical.
            ActionMenuContent(
                item: item,
                onCopy: onCopy,
                onTogglePin: onTogglePin,
                onDelete: onDelete,
                usesMenuRole: true
            )
        } label: {
            ActionLabel()
        }
        .menuIndicator(.hidden) // Hide the down arrow, show only three dots
        .accessibilityLabel("More actions")
        .help("Actions menu")
    }

    @ViewBuilder
    private func ActionLabel() -> some View {
        // Low-contrast small icon that appears slightly on hover
        ActionLabelView()
    }

    private struct ActionLabelView: View {
        @State private var hovering = false

        var body: some View {
            Image(systemName: "ellipsis")
                .font(.system(size: 15, weight: .semibold)) // Slightly smaller for better fit
                .foregroundColor(.secondary)
                .frame(width: 24, height: 24)
                .background(Color.primary.opacity(hovering ? 0.09 : 0.06))
                .cornerRadius(6)
                .opacity(1.0)
                .onHover { hovering = $0 }
        }
    }
}

// Reusable menu content shared between the three-dot Menu and the
// right-click/two-finger context menu. When used inside a `Menu` the
// role for destructive buttons is respected; when used inside a
// `contextMenu` it renders the same set of items.
struct ActionMenuContent: View {
    let item: ClipboardItem
    var onCopy: () -> Void
    var onTogglePin: () -> Void
    var onDelete: () -> Void
    /// When true, include roles (useful for Menu to mark destructive buttons).
    var usesMenuRole: Bool = false

    var body: some View {
        Group {
            Button(action: onCopy) {
                Label("Copy", systemImage: "doc.on.doc.fill")
            }

            Button(action: onTogglePin) {
                Label(item.pinned ? "Unpin" : "Pin", systemImage: item.pinned ? "pin.fill" : "pin")
            }

            Divider()

            if usesMenuRole {
                Button(role: .destructive, action: onDelete) {
                    Label("Delete", systemImage: "trash.fill")
                }
            } else {
                Button("Delete", role: .destructive, action: onDelete)
            }
        }
    }
}
