import SwiftUI

/// ThumbnailView: lightweight thumbnail used for clipboard items.
/// - Size: recommended 56x56. Shows complete image without clipping or stretching.
/// - Uses .scaledToFit() to maintain aspect ratio and display the entire image.
/// - Centered within the canvas with smart padding for proper composition.
struct ThumbnailView: View {
    let item: ClipboardItem
    @State private var isLoading = true

    var body: some View {
        VStack(spacing: 4) {
            Group {
                switch item.type {
                case .image:
                    if let url = ClipboardStorage.shared.imageURL(for: item), let nsImage = NSImage(contentsOf: url) {
                        ZStack(alignment: .center) {
                            // Background canvas
                            Color(nsColor: .controlBackgroundColor).opacity(0.04)

                            // Image: maintain aspect ratio, show entire image
                            Image(nsImage: nsImage)
                                .resizable()
                                .scaledToFit()
                                .padding(4)
                        }
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                        .onAppear {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                isLoading = false
                            }
                        }
                    } else {
                        placeholder
                    }
                case .text:
                    placeholder
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                // subtle inner stroke for depth
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(Color.black.opacity(0.03), lineWidth: 0.5)
                    .blendMode(.overlay)
            )
            .overlay(
                // inner shadow illusion
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(LinearGradient(colors: [Color.black.opacity(0.02), Color.clear], startPoint: .top, endPoint: .center))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .allowsHitTesting(false)
            )
            .shadow(color: .black.opacity(0.06), radius: 2, x: 0, y: 1)
        }
    }

    private var placeholder: some View {
        ZStack {
            Color(nsColor: .controlBackgroundColor).opacity(0.04)
            Image(systemName: item.type == .image ? "photo" : "doc.text.fill")
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(.secondary)
        }
    }
}
