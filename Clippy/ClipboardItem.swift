import Foundation
import ImageIO

enum ClipboardType: String, Codable {
    case text
    case image
}

struct ClipboardItem: Identifiable, Codable {
    let id: UUID
    let type: ClipboardType
    var text: String?
    var imageFilename: String?
    var displayName: String? // new property for actual or fallback file name
    let date: Date
    var pinned: Bool
    // Deprecated: originalImageName, originalImagePath
    var originalImageName: String? { displayName } // for backward compatibility
    var originalImagePath: String? // unchanged

    init(
        id: UUID = UUID(),
        type: ClipboardType,
        text: String? = nil,
        imageFilename: String? = nil,
        displayName: String? = nil,
        originalImagePath: String? = nil,
        date: Date = Date(),
        pinned: Bool = false
    ) {
        self.id = id
        self.type = type
        self.text = text
        self.imageFilename = imageFilename
        self.displayName = displayName
        self.originalImagePath = originalImagePath
        self.date = date
        self.pinned = pinned
    }
}

extension ClipboardItem {
    var imageMetadata: [String: String]? {
        guard let imageFilename = imageFilename else { return nil }
        let url = URL(fileURLWithPath: imageFilename)
        guard let imageSource = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        var metadata: [String: String] = [:]
        if let properties = CGImageSourceCopyPropertiesAtIndex(imageSource, 0, nil) as? [CFString: Any] {
            if let width = properties[kCGImagePropertyPixelWidth] as? Int,
               let height = properties[kCGImagePropertyPixelHeight] as? Int {
                metadata["Dimensions"] = "\(width)x\(height)"
            }
            if let colorModel = properties[kCGImagePropertyColorModel] as? String {
                metadata["Color Model"] = colorModel
            }
            if let format = CGImageSourceGetType(imageSource) {
                metadata["Format"] = (format as String)
            }
            if let exif = properties[kCGImagePropertyExifDictionary] as? [CFString: Any],
               let date = exif[kCGImagePropertyExifDateTimeOriginal] as? String {
                metadata["Creation Date"] = date
            }
        }
        return metadata.isEmpty ? nil : metadata
    }
}
