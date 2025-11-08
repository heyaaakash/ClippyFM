import SwiftUI
import AppKit

/// Production-ready grid tile for clipboard items with fixed 160pt height.
/// - Top-left: timestamp (small, secondary color)
/// - Top-right: subtle 3-dot menu (low-contrast, keyboard-accessible)
/// - Center: image preview or 2-line text preview with proper alignment
/// - Single tap anywhere copies immediately with instant haptic feedback
struct ClipboardTileView: View {
    @ObservedObject var preferences = Preferences.shared
    let item: ClipboardItem
    let isSelected: Bool
    let isFocused: Bool
    let keyboardHint: String?
    let onCopy: () -> Void
    let onPin: () -> Void
    let onDelete: () -> Void

    @State private var hovering: Bool = false
    @State private var thumbnail: NSImage? = nil
    @State private var menuHovering: Bool = false

    private var tileHeight: CGFloat {
        preferences.gridDensity.height
    }

    private let relativeFormatter: RelativeDateTimeFormatter = {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .short
        return f
    }()

    var body: some View {
        let interactive = hovering || isFocused || isSelected

        ZStack {
            VStack(alignment: .leading, spacing: 6) {
                // Top row: timestamp (left) + subtle 3-dot menu (right)
                HStack(spacing: 6) {
                    Text(relativeFormatter.localizedString(for: item.date, relativeTo: Date()))
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    // Subtle menu button: low-contrast, keyboard-accessible
                    ActionMenu(
                        item: item,
                        onCopy: onCopy,
                        onTogglePin: onPin,
                        onDelete: onDelete
                    )
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .frame(height: 28)

                // Content: image or text preview
                Group {
                    if item.type == .image {
                        imageContent
                    } else {
                        textContent
                    }
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
                .padding(.horizontal, 10)
                .layoutPriority(1)

                // Remove Spacer to align content to top
            }
            .frame(height: tileHeight, alignment: .top) // Explicitly align to top

            // Pin icon (top-left corner)
            if item.pinned {
                VStack(alignment: .leading) {
                    HStack {
                        Image(systemName: "pin.fill")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(.white)
                            .frame(width: 18, height: 18)
                            .background(Color.orange)
                            .clipShape(Circle())
                            .padding(8)
                        Spacer()
                    }
                    Spacer()
                }
            }

            // Selection badge
            if isSelected {
                selectionBadge
            }
    }
        .frame(height: tileHeight)
        .cardStyle(isSelected: isSelected, interactive: interactive)
        .contentShape(RoundedRectangle(cornerRadius: UITheme.cornerRadius))
        // Single tap: copy immediately + instant haptic
        .onTapGesture {
            triggerHaptic()
            onCopy()
        }
        // Right-click / two-finger tap context menu — use the same
        // shared ActionMenuContent so it matches the three-dot Menu.
        .contextMenu {
            ActionMenuContent(item: item, onCopy: onCopy, onTogglePin: onPin, onDelete: onDelete, usesMenuRole: false)
        }
        .onHover { over in
            withAnimation(.easeInOut(duration: 0.15)) {
                hovering = over
            }
            if over { loadThumbnail() }
        }
        .focusable(true)
        .onAppear { loadThumbnail() }
        .accessibilityLabel(accessibilityLabel)
    }

    // MARK: - Subviews
    private var imageContent: some View {
        VStack(alignment: .leading, spacing: 4) {
            Group {
                if let img = thumbnail {
                    ZStack(alignment: .center) {
                        // Background canvas
                        Color(red: 0.95, green: 0.95, blue: 0.95)

                        // Image: maintain aspect ratio, show entire image, centered
                        Image(nsImage: img)
                            .resizable()
                            .scaledToFit()
                            .padding(4)
                    }
                    .frame(height: 80)
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                } else {
                    ZStack(alignment: .center) {
                        Color(red: 0.95, green: 0.95, blue: 0.95)
                        Image(systemName: "photo")
                            .font(.system(size: 24, weight: .semibold))
                            .foregroundColor(.secondary)
                    }
                    .frame(height: 80)
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .overlay(
                // Subtle inner stroke for depth
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(Color.black.opacity(0.03), lineWidth: 0.5)
                    .blendMode(.overlay)
            )
            .shadow(color: .black.opacity(0.04), radius: 1.5, x: 0, y: 1)

            Text(displayNameForImage())
                .font(.system(size: 12, weight: .regular))
                .lineLimit(1)
                .truncationMode(.tail)
                .foregroundColor(.secondary)
        }
    }

    private var textContent: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(textPreview())
                .font(.system(size: 13, weight: .regular))
                .foregroundColor(.primary)
                .lineLimit(5)
                .truncationMode(.tail)
                .lineSpacing(1.2)
        }
    }

    private var selectionBadge: some View {
        Circle()
            .fill(Color.accentColor)
            .frame(width: 20, height: 20)
            .overlay(Image(systemName: "checkmark").font(.system(size: 11, weight: .semibold)).foregroundColor(.white))
            .padding(8)
    }

    // MARK: - Helpers
    private func displayNameForImage() -> String {
        // Try to show original filename first
        if let originalName = item.originalImageName, !originalName.isEmpty {
            return originalName
        }
        // Fall back to stored filename
        if let imageFilename = item.imageFilename {
            return URL(fileURLWithPath: imageFilename).lastPathComponent
        }
        // Last resort: generate a default name
        let fmt = DateFormatter()
        fmt.dateFormat = "yyyyMMdd_HHmm"
        return "Image_\(fmt.string(from: item.date))"
    }

    private func textPreview() -> String {
        if let t = item.text, !t.isEmpty {
            return String(t.prefix(300))
        }
        if let d = item.displayName, !d.isEmpty { return d }
        return "Clipboard item"
    }

    private var accessibilityLabel: String {
        var parts: [String] = []
        parts.append(item.displayName ?? (item.text ?? "Clipboard item"))
        if item.pinned { parts.append("pinned") }
        parts.append(relativeFormatter.localizedString(for: item.date, relativeTo: Date()))
        return parts.joined(separator: ", ")
    }

    private func loadThumbnail() {
        let size = CGSize(width: 600, height: 400)
        GridThumbnailCache.shared.thumbnail(for: item, size: size) { img in
            if let img = img { self.thumbnail = img }
        }
    }

    private func triggerHaptic() {
        NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
    }
}

#Preview("Grid Tile Previews") {
    VStack(spacing: 16) {
        ClipboardTileView(
            item: ClipboardItem.sampleImage(),
            isSelected: false,
            isFocused: false,
            keyboardHint: "⌘ 1",
            onCopy: {}, onPin: {}, onDelete: {}
        )

        ClipboardTileView(
            item: ClipboardItem.sampleText(),
            isSelected: true,
            isFocused: false,
            keyboardHint: "⌘ 2",
            onCopy: {}, onPin: {}, onDelete: {}
        )
    }
    .padding()
}

// Note: SubtleMenuButton was removed in favor of the unified `ActionMenu` component.
