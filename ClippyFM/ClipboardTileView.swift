import SwiftUI
import AppKit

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

    private let relativeFormatter: RelativeDateTimeFormatter = {
        let f = RelativeDateTimeFormatter()
        f.unitsStyle = .short
        return f
    }()

    var body: some View {
        let interactive = hovering || isFocused || isSelected

        ZStack {
            VStack(alignment: .leading, spacing: 0) {
                // Content Area
                Group {
                    if item.type == .image {
                        imageContent
                    } else {
                        textContent
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(nsColor: .controlBackgroundColor).opacity(0.5))
                .clipped()
                
                // Footer
                HStack {
                    if let displayName = item.displayName {
                        Text(displayName)
                            .font(.caption2)
                            .lineLimit(1)
                            .foregroundColor(.secondary)
                    } else {
                        Text(relativeFormatter.localizedString(for: item.date, relativeTo: Date()))
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    if item.pinned {
                        Image(systemName: "pin.fill")
                            .font(.caption2)
                            .foregroundColor(.accentColor)
                    }
                }
                .padding(.horizontal, 8)
                .padding(.vertical, 6)
                .background(.ultraThinMaterial)
            }
            
            // Selection Border
            if isSelected {
                RoundedRectangle(cornerRadius: UITheme.cornerRadius)
                    .stroke(Color.accentColor, lineWidth: 2)
            }
        }
        .frame(height: 140)
        .clipShape(RoundedRectangle(cornerRadius: UITheme.cornerRadius))
        .shadow(color: interactive ? UITheme.hoverShadowColor : UITheme.shadowColor,
                radius: interactive ? UITheme.hoverShadowRadius : UITheme.shadowRadius,
                x: 0,
                y: interactive ? UITheme.hoverShadowY : UITheme.shadowY)
        .scaleEffect(interactive ? 1.02 : 1.0)
        .animation(UITheme.hoverAnimation, value: interactive)
        .onHover { isHovering in
            hovering = isHovering
        }
        .contextMenu {
            ActionMenuContent(item: item, onCopy: onCopy, onTogglePin: onPin, onDelete: onDelete, usesMenuRole: false)
        }
        .onTapGesture {
            triggerHaptic()
            onCopy()
        }
        .onAppear {
            loadThumbnail(size: CGSize(width: 200, height: 140))
        }
    }

    private var imageContent: some View {
        GeometryReader { geo in
            if let thumb = thumbnail {
                Image(nsImage: thumb)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: geo.size.width, height: geo.size.height)
            } else {
                ZStack {
                    Color.secondary.opacity(0.1)
                    ProgressView()
                        .scaleEffect(0.5)
                }
            }
        }
    }

    private var textContent: some View {
        GeometryReader { geo in
            Text(item.text ?? "")
                .font(.system(size: 10, design: .monospaced))
                .foregroundColor(.primary.opacity(0.8))
                .padding(8)
                .frame(width: geo.size.width, height: geo.size.height, alignment: .topLeading)
        }
    }

    private func loadThumbnail(size: CGSize) {
        ThumbnailCache.shared.thumbnail(for: item, size: size) { img in
            self.thumbnail = img
        }
    }
    
    private func triggerHaptic() {
        NSHapticFeedbackManager.defaultPerformer.perform(.alignment, performanceTime: .now)
    }
}
