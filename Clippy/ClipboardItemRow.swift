//
//  ClipboardItemRow.swift
//  Clippy
//
//  Created by Aakash Rohilla on 07/11/25.
//

import SwiftUI

public struct ClipboardItemRow: View {
    let item: ClipboardItem
    let isSelected: Bool
    let selectionNamespace: Namespace.ID

    // Callbacks for actions
    var onCopy: () -> Void
    var onTogglePin: () -> Void
    var onDelete: () -> Void
    var onExport: () -> Void

    // Local state
    @State private var isHovered = false

    public var body: some View {
        let interactive = isHovered || isSelected
        ZStack {
            // Unified background and shadow, consistent with GridView
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(nsColor: .controlBackgroundColor))
                .shadow(
                    color: Color.black.opacity(interactive ? 0.06 : 0.03),
                    radius: interactive ? 8 : 2,
                    x: 0,
                    y: interactive ? 4 : 1
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: isSelected ? 2 : 0)
                )

            HStack(spacing: 12) {
                // Left thumbnail
                ThumbnailView(item: item)
                    .frame(width: 52, height: 52)
                    .cornerRadius(8)
                    .shadow(color: .black.opacity(0.05), radius: 2, y: 1)

                // Text column
                VStack(alignment: .leading, spacing: 4) {
                    Text(title(for: item))
                        .font(.system(size: 14, weight: .regular))
                        .foregroundColor(.primary)
                        .lineLimit(1)
                        .truncationMode(.tail)

                    Text(relativeDateFormatter.localizedString(for: item.date, relativeTo: Date()))
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .layoutPriority(1)

                // Use the same subtle menu button from GridView
                SubtleMenuButton(
                    item: item,
                    onCopy: onCopy,
                    onTogglePin: onTogglePin,
                    onDelete: onDelete
                )
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(height: 72)
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            // Single-click anywhere on card copies item
            .onTapGesture(count: 1) {
                onCopy()
            }
            // Right-click context menu
            .contextMenu {
                Button("Copy", action: onCopy)
                Button(item.pinned ? "Unpin" : "Pin", action: onTogglePin)
                Divider()
                Button("Delete", role: .destructive, action: onDelete)
            }
            .onHover { hovering in
                withAnimation(.spring(response: 0.25, dampingFraction: 0.78)) {
                    isHovered = hovering
                }
            }

            // Pin icon on top-left corner
            if item.pinned {
                VStack(alignment: .leading) {
                    HStack {
                        Image(systemName: "pin.fill")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 18, height: 18)
                            .background(Color.orange)
                            .clipShape(Circle())
                            .padding(6)

                        Spacer()
                    }

                    Spacer()
                }
            }
        }
        .offset(y: interactive ? -4 : 0)
        .animation(.spring(response: 0.25, dampingFraction: 0.78), value: isHovered || isSelected)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityLabel(for: item))
    }

    // MARK: - Helpers
    private func title(for item: ClipboardItem) -> String {
        switch item.type {
        case .image:
            return item.displayName ?? "Image"
        case .text:
            let trimmed = item.text?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
            return trimmed.isEmpty ? "Text Snippet" : trimmed
        }
    }

    private func accessibilityLabel(for item: ClipboardItem) -> String {
        switch item.type {
        case .image:
            return "\(item.displayName ?? "Image"), copied at \(relativeDateFormatter.localizedString(for: item.date, relativeTo: Date()))"
        case .text:
            let summary = (item.text ?? "").split(separator: "\n").first.map(String.init) ?? "Text snippet"
            return "\(summary), copied at \(relativeDateFormatter.localizedString(for: item.date, relativeTo: Date()))"
        }
    }
}

// MARK: - Date formatter
private let relativeDateFormatter: RelativeDateTimeFormatter = {
    let f = RelativeDateTimeFormatter()
    f.unitsStyle = .short
    return f
}()

// MARK: - Preview

#Preview {
    struct ClipboardItemRowPreview: View {
        @State var selectedId: UUID?
        @Namespace var ns
        
        let items = [
            ClipboardItem(type: .text, text: "This is a sample clipboard text that is long enough to test multiline truncation and ensure it does not reflow when the actions appear.", date: Date().addingTimeInterval(-3600), pinned: false),
            ClipboardItem(type: .text, text: "Short item.", date: Date().addingTimeInterval(-60), pinned: true),
            ClipboardItem(type: .image, imageFilename: nil, date: Date(), pinned: false)
        ]
        
        var body: some View {
            VStack(spacing: 8) {
                ForEach(items) { item in
                    ClipboardItemRow(
                        item: item,
                        isSelected: selectedId == item.id,
                        selectionNamespace: ns,
                        onCopy: {}, onTogglePin: {}, onDelete: {}, onExport: {}
                    )
                    .onTapGesture { selectedId = item.id }
                }
            }
            .padding()
            .frame(width: 400)
            .background(Color(red: 0.97, green: 0.97, blue: 0.97))
        }
    }
    
    return ClipboardItemRowPreview()
}
