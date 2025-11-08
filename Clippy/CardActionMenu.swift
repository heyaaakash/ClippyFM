import SwiftUI

/// A compact 3-dot menu button displaying a standard macOS context menu.
/// Placed at the top-right corner of cards in both ListView and GridView.
struct CardActionMenu: View {
    let item: ClipboardItem
    var onCopy: () -> Void
    var onTogglePin: () -> Void
    var onDelete: () -> Void

    @State private var showDeleteConfirmation = false

    var body: some View {
        Menu {
            Button(action: {
                onCopy()
            }) {
                Label("Copy", systemImage: "doc.on.doc.fill")
            }

            Button(action: {
                onTogglePin()
            }) {
                Label(item.pinned ? "Unpin" : "Pin", systemImage: item.pinned ? "pin.fill" : "pin")
            }

            Divider()

            Button(action: {
                showDeleteConfirmation = true
            }) {
                Label("Delete", systemImage: "trash.fill")
            }
            .foregroundColor(.red)
        } label: {
            Image(systemName: "ellipsis.circle.fill")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.secondary)
                .frame(width: 32, height: 32)
        }
        .menuStyle(.button)
        .menuIndicator(.hidden)
        .help("Actions")
        .accessibilityLabel("Actions")
        .alert("Delete this clipboard item?", isPresented: $showDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                onDelete()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This action will remove the item from your clipboard history.")
        }
    }
}
