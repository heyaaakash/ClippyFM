import Foundation

enum ClipboardType: String, Codable {
    case text
    case image
}

struct ClipboardItem: Identifiable, Codable {
    let id: UUID
    let type: ClipboardType
    var text: String?
    var imageFilename: String?
    let date: Date
    var pinned: Bool

    init(
        id: UUID = UUID(),
        type: ClipboardType,
        text: String? = nil,
        imageFilename: String? = nil,
        date: Date = Date(),
        pinned: Bool = false
    ) {
        self.id = id
        self.type = type
        self.text = text
        self.imageFilename = imageFilename
        self.date = date
        self.pinned = pinned
    }
}

