import Foundation

@main
struct ClipboardItemChecks {
    static func main() throws {
        let item = ClipboardItem(type: .text, text: "Example clipboard item", displayName: "Example", date: Date(timeIntervalSince1970: 1_700_000_000), pinned: true)
        let data = try JSONEncoder().encode(item)
        let restored = try JSONDecoder().decode(ClipboardItem.self, from: data)
        precondition(restored.id == item.id && restored.type == .text && restored.text == item.text)
        precondition(restored.displayName == item.displayName && restored.date == item.date && restored.pinned)
        let image = ClipboardItem(type: .image, imageFilename: "example.png")
        let imageCopy = try JSONDecoder().decode(ClipboardItem.self, from: JSONEncoder().encode(image))
        precondition(imageCopy.type == .image && imageCopy.imageFilename == "example.png" && !imageCopy.pinned)
        print("Clipboard item encoding checks passed")
    }
}
