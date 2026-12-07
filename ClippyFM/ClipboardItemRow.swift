//
//  ClipboardItemRow.swift
//  ClippyFM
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
        HStack(spacing: 12) {
            // Left thumbnail
            ThumbnailView(item: item)
                .frame(width: 40, height: 40)
                .cornerRadius(8)
                .shadow(color: .black.opacity(0.05), radius: 2, y: 1)

            // Text column
            VStack(alignment: .leading, spacing: 2) {
                Text(title(for: item))
                    .font(.system(size: 13, weight: .medium))
                    .foregroundColor(isSelected ? .white : .primary)
                    .lineLimit(1)

                Text(relativeDateFormatter.localizedString(for: item.date, relativeTo: Date()))
                    .font(.caption2)
                    .foregroundColor(isSelected ? .white.opacity(0.8) : .secondary)
            }
            
            Spacer()
            
            if item.pinned {
                Image(systemName: "pin.fill")
                    .font(.caption2)
                    .foregroundColor(isSelected ? .white : .accentColor)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(isSelected ? Color.accentColor : Color.clear)
        )
        .contentShape(Rectangle())
        .contextMenu {
            ActionMenuContent(item: item, onCopy: onCopy, onTogglePin: onTogglePin, onDelete: onDelete, usesMenuRole: false)
        }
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

#if !CLIPPYFM_CLI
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
#endif
