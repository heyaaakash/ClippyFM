import AppKit
import Foundation

@main
struct ClipboardStorageChecks {
    static func main() throws {
        guard let path = ProcessInfo.processInfo.environment["CLIPPYFM_TEST_DIRECTORY"] else { fatalError("Missing isolated test directory") }
        defer { UserDefaults.standard.removePersistentDomain(forName: "ClippyFM.IsolatedChecks") }
        let storage = ClipboardStorage.shared
        let older = ClipboardItem(type: .text, text: "older sample", date: Date(timeIntervalSince1970: 1_700_000_000))
        let newer = ClipboardItem(type: .text, text: "newer sample", date: Date(timeIntervalSince1970: 1_700_000_100))
        storage.add(older, image: nil)
        storage.add(newer, image: nil)
        precondition(storage.items.map(\.id) == [newer.id, older.id], "Newest item should appear first")
        let repeatedUnpinned = ClipboardItem(type: .text, text: "older sample", date: Date(timeIntervalSince1970: 1_700_000_150))
        storage.add(repeatedUnpinned, image: nil)
        precondition(storage.items.count == 2 && storage.items.first?.id == older.id, "Repeated unpinned text should move to the front")
        storage.setPinned(true, for: older.id)
        precondition(storage.items.first?.id == older.id && storage.items.first?.pinned == true, "Pinned item should lead")
        let repeated = ClipboardItem(type: .text, text: "older sample", date: Date(timeIntervalSince1970: 1_700_000_200))
        storage.add(repeated, image: nil)
        precondition(storage.items.count == 2 && storage.items.first?.id == older.id && storage.items.first?.pinned == true, "Repeated text must preserve the pinned item")
        precondition(storage.items.first?.date == repeated.date, "Repeated text should update recency")
        storage.load()
        precondition(storage.items.first?.id == older.id && storage.items.count == 2, "History should survive reload")
        storage.delete(older)
        precondition(storage.items.map(\.id) == [newer.id], "Delete should remove the item")
        storage.undoLastDelete()
        precondition(storage.items.count == 2 && storage.items.first?.id == older.id, "Undo should restore the item")
        storage.clearAll()
        precondition(storage.items.isEmpty, "Clear should remove all items")
        storage.load()
        precondition(storage.items.isEmpty, "Cleared history should remain empty on disk")
        guard let image = NSImage(contentsOfFile: "screenshots/icon.png") else { fatalError("Missing test image") }
        let firstImage = ClipboardItem(type: .image, displayName: "first.png", date: Date(timeIntervalSince1970: 1_700_001_000))
        storage.add(firstImage, image: image)
        precondition(storage.items.count == 1 && storage.items.first?.imageFilename != nil)
        storage.setPinned(true, for: firstImage.id)
        let repeatedImage = ClipboardItem(type: .image, displayName: "another-name.png", date: Date(timeIntervalSince1970: 1_700_001_100))
        storage.add(repeatedImage, image: image)
        precondition(storage.items.count == 1 && storage.items.first?.id == firstImage.id && storage.items.first?.pinned == true, "Repeated image must preserve the pinned item")
        precondition(storage.items.first?.date == repeatedImage.date)
        guard let differentImage = NSImage(contentsOfFile: "screenshots/cover-image.png") else { fatalError("Missing second test image") }
        storage.add(ClipboardItem(type: .image, displayName: "first.png"), image: differentImage)
        precondition(storage.items.count == 2, "Different images with the same name must remain separate")
        storage.clearAll()
        precondition(storage.items.isEmpty)
        precondition(FileManager.default.fileExists(atPath: URL(fileURLWithPath: path).appendingPathComponent("clipboard_items.json").path))
        print("Isolated clipboard storage checks passed")
    }
}
