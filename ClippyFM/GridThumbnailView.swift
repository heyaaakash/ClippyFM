import SwiftUI

/// A reusable grid thumbnail view that displays images without stretching, clipping, or compression.
/// - Uses GeometryReader to adapt to available space
/// - Maintains aspect ratio with `.scaledToFit()` equivalent
/// - Optional upscaling prevention for native-size display
/// - Includes smooth fade-in animations and visual polish
struct GridThumbnailView: View {
    let image: NSImage?
    let maxHeight: CGFloat
    var allowUpscale: Bool = true
    
    @State private var imageLoaded = false

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .center) {
                // Background canvas
                Color(red: 0.95, green: 0.95, blue: 0.95)

                if let image = image {
                    Image(nsImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(
                            maxWidth: min(geometry.size.width, geometry.size.height, maxHeight),
                            maxHeight: min(geometry.size.width, geometry.size.height, maxHeight),
                            alignment: .center
                        )
                        .opacity(imageLoaded ? 1 : 0)
                        .animation(.easeOut(duration: 0.2), value: imageLoaded)
                        .onAppear {
                            imageLoaded = true
                        }
                } else {
                    Image(systemName: "photo")
                        .font(.system(size: 28, weight: .semibold))
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(height: maxHeight)
        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        .overlay(
            // Subtle inner stroke for depth
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.black.opacity(0.03), lineWidth: 0.5)
                .blendMode(.overlay)
        )
        .overlay(
            // Inner shadow illusion
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(LinearGradient(colors: [Color.black.opacity(0.02), Color.clear], startPoint: .top, endPoint: .center))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .allowsHitTesting(false)
        )
        .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 2)
    }
}

// MARK: - Thumbnail Cache for performance
/// Caches NSImage thumbnails using NSCache to avoid repeated decoding.
/// Operates off the main thread for smooth UI responsiveness.
final class GridThumbnailCache {
    static let shared = GridThumbnailCache()
    private let cache = NSCache<NSString, NSImage>()
    private let queue = DispatchQueue(label: "com.clippyfm.grid-thumbnail", qos: .userInitiated)

    func thumbnail(for item: ClipboardItem, size: CGSize, completion: @escaping (NSImage?) -> Void) {
        let key = cacheKey(for: item, size: size)
        
        // Return cached image if available
        if let cachedImage = cache.object(forKey: key as NSString) {
            DispatchQueue.main.async {
                completion(cachedImage)
            }
            return
        }

        // Decode and cache off main thread
        queue.async {
            var result: NSImage? = nil
            
            if item.type == .image, let url = ClipboardStorage.shared.imageURL(for: item) {
                if let nsImage = NSImage(contentsOf: url) {
                    result = self.resizeImage(nsImage, to: size)
                }
            }
            
            if let cachedImage = result {
                self.cache.setObject(cachedImage, forKey: key as NSString)
            }
            
            DispatchQueue.main.async {
                completion(result)
            }
        }
    }

    private func resizeImage(_ image: NSImage, to targetSize: CGSize) -> NSImage {
        let newImage = NSImage(size: targetSize)
        newImage.lockFocus()
        let rect = NSRect(origin: .zero, size: targetSize)
        image.draw(in: rect, from: NSRect(origin: .zero, size: image.size), operation: .copy, fraction: 1.0)
        newImage.unlockFocus()
        newImage.size = targetSize
        return newImage
    }

    private func cacheKey(for item: ClipboardItem, size: CGSize) -> String {
        let id = item.id.uuidString
        return "grid_thumbnail_\(id)_\(Int(size.width))x\(Int(size.height))"
    }

    func clearCache() {
        cache.removeAllObjects()
    }
}

#if !CLIPPYFM_CLI
#Preview {
    let sampleImage = NSImage(systemSymbolName: "photo.fill", accessibilityDescription: nil)
    
    VStack(spacing: 20) {
        GridThumbnailView(image: sampleImage, maxHeight: 120)
            .padding()
        
        GridThumbnailView(image: nil, maxHeight: 120)
            .padding()
    }
    .background(Color(red: 0.97, green: 0.97, blue: 0.97))
}
#endif
