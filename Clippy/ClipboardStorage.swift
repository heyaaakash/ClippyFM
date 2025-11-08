import AppKit
import Foundation

final class ClipboardStorage {
    static let shared = ClipboardStorage()
    static let didUpdateNotification = Notification.Name("ClipboardStorageDidUpdate")

    private let queue = DispatchQueue(label: "com.myclipboardapp.storage", qos: .utility)

    private var storedItems: [ClipboardItem] = []
    private var recentlyDeleted: [ClipboardItem] = []
    private var undoTimer: Timer?

    private init() {
        load()
        // After loading from disk, perform an in-memory cleanup to drop invalid image thumbnails
        cleanStoredItems()
    }

    // MARK: - Public API

    var items: [ClipboardItem] {
        queue.sync { storedItems }
    }

    func load() {
        queue.sync {
            storedItems = loadItemsFromDisk()
        }
    }

    func save() {
        queue.async { [weak self] in
            self?.saveItemsToDisk()
        }
    }

    func add(_ item: ClipboardItem, image: NSImage?) {
        queue.async { [weak self] in
            guard let self else { return }

            var newItem = item

            if let image, let imageURL = self.prepareImageURL(for: newItem.id),
               self.write(image: image, to: imageURL) {
                newItem.imageFilename = imageURL.lastPathComponent
            }

            self.storedItems.insert(newItem, at: 0)

            let maxItems = Preferences.shared.maxItems
            if self.storedItems.count > maxItems {
                let removed = self.storedItems.removeLast()
                self.deleteImageIfNeeded(for: removed)
            }

            self.storedItems.sort { lhs, rhs in
                if lhs.pinned != rhs.pinned {
                    return lhs.pinned && !rhs.pinned
                }
                return lhs.date > rhs.date
            }
            self.saveItemsToDisk()
            self.notifyChange()
        }
    }

    func undoLastDelete() {
        queue.async { [weak self] in
            guard let self, let itemToRestore = self.recentlyDeleted.popLast() else { return }

            self.storedItems.append(itemToRestore)
            self.storedItems.sort(by: Self.sortPredicate)
            self.saveItemsToDisk()
            self.notifyChange()

            if self.recentlyDeleted.isEmpty {
                self.undoTimer?.invalidate()
                self.undoTimer = nil
            }
        }
    }

    func delete(_ item: ClipboardItem) {
        queue.async { [weak self] in
            guard let self else { return }

            guard let index = self.storedItems.firstIndex(where: { $0.id == item.id }) else { return }

            let deletedItem = self.storedItems.remove(at: index)
            self.recentlyDeleted.append(deletedItem)

            self.saveItemsToDisk()
            self.notifyChange()
            self.schedulePermanentDeletion()
        }
    }

    func clearAll() {
        queue.async { [weak self] in
            guard let self else { return }

            self.storedItems.forEach { self.deleteImageIfNeeded(for: $0) }
            self.storedItems.removeAll()
            self.saveItemsToDisk()
            self.notifyChange()
        }
    }

    func imageURL(for item: ClipboardItem) -> URL? {
        queue.sync {
            guard let filename = storedItems.first(where: { $0.id == item.id })?.imageFilename else {
                return nil
            }
            return imagesDirectory()?.appendingPathComponent(filename)
        }
    }

    func setPinned(_ pinned: Bool, for itemID: UUID) {
        queue.async { [weak self] in
            guard let self else { return }

            guard let index = self.storedItems.firstIndex(where: { $0.id == itemID }) else { return }

            self.storedItems[index].pinned = pinned
            self.storedItems.sort { lhs, rhs in
                if lhs.pinned != rhs.pinned {
                    return lhs.pinned && !rhs.pinned
                }
                return lhs.date > rhs.date
            }
            self.saveItemsToDisk()
            self.notifyChange()
        }
    }

    // Public: revalidate stored items and remove invalid ones (images that are missing/invalid or small thumbnails, text with empty content)
    func cleanStoredItems() {
        queue.async { [weak self] in
            guard let self else { return }

            let before = self.storedItems
            var retained: [ClipboardItem] = []

            let policy = Preferences.shared.storagePolicy
            let cutoffDate: Date?
            if let timeInterval = policy.timeInterval {
                cutoffDate = Date().addingTimeInterval(-timeInterval)
            } else {
                cutoffDate = nil
            }

            for item in before {
                if let cutoff = cutoffDate, item.date < cutoff && !item.pinned {
                    self.deleteImageIfNeeded(for: item)
                    continue
                }

                switch item.type {
                case .text:
                    if let txt = item.text?.trimmingCharacters(in: .whitespacesAndNewlines), !txt.isEmpty {
                        retained.append(item)
                    } else {
                        // empty text -> drop
                        self.deleteImageIfNeeded(for: item)
                    }
                case .image:
                    guard let filename = item.imageFilename,
                          let imagesDir = self.imagesDirectory() else { continue }
                    let fileURL = imagesDir.appendingPathComponent(filename)
                    guard FileManager.default.fileExists(atPath: fileURL.path) else {
                        // image file missing -> drop
                        continue
                    }
                    if NSImage(contentsOf: fileURL) != nil {
                        // Check dimensions to filter thumbnails
                        if let data = try? Data(contentsOf: fileURL),
                           let rep = NSBitmapImageRep(data: data) {
                            let width = rep.pixelsWide
                            let height = rep.pixelsHigh
                            let thumbnailThreshold = 256
                            if width <= thumbnailThreshold && height <= thumbnailThreshold {
                                // too small -> delete file & drop
                                self.deleteImageIfNeeded(for: item)
                                continue
                            }
                        }
                        retained.append(item)
                    } else {
                        // invalid image file -> drop
                        continue
                    }
                }
            }

            self.storedItems = retained
            self.saveItemsToDisk()
            self.notifyChange()
        }
    }

    func getDiskUsage() -> String {
        queue.sync {
            let itemsURL = self.itemsURL()
            let imagesDir = self.imagesDirectory()
            var totalSize: Int64 = 0

            if let itemsURL = itemsURL, let attributes = try? FileManager.default.attributesOfItem(atPath: itemsURL.path) {
                totalSize += (attributes[.size] as? NSNumber)?.int64Value ?? 0
            }

            if let imagesDir = imagesDir, let enumerator = FileManager.default.enumerator(at: imagesDir, includingPropertiesForKeys: [.fileSizeKey]) {
                for case let url as URL in enumerator {
                    if let attributes = try? FileManager.default.attributesOfItem(atPath: url.path) {
                        totalSize += (attributes[.size] as? NSNumber)?.int64Value ?? 0
                    }
                }
            }

            let formatter = ByteCountFormatter()
            formatter.allowedUnits = [.useKB, .useMB, .useGB]
            formatter.countStyle = .file
            return formatter.string(fromByteCount: totalSize)
        }
    }

    // MARK: - Sorting

    // Predicate is pure and doesn't touch actor-isolated state; mark nonisolated
    nonisolated private static func sortPredicate(_ lhs: ClipboardItem, _ rhs: ClipboardItem) -> Bool {
        if lhs.pinned != rhs.pinned {
            return lhs.pinned && !rhs.pinned
        }
        return lhs.date > rhs.date
    }

    // MARK: - Disk Helpers

    private func loadItemsFromDisk() -> [ClipboardItem] {
        guard let url = itemsURL(), FileManager.default.fileExists(atPath: url.path) else {
            return []
        }

        do {
            let data = try Data(contentsOf: url)
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let decoded = try decoder.decode([ClipboardItem].self, from: data)

            // Filter out invalid entries: non-image items saved as image, or text entries with no meaningful text
            let cleaned = decoded.filter { item in
                switch item.type {
                case .text:
                    // Keep text only if it has non-empty trimmed text
                    if let txt = item.text?.trimmingCharacters(in: .whitespacesAndNewlines), !txt.isEmpty {
                        return true
                    }
                    return false
                case .image:
                    // Ensure image filename exists and is a valid image on disk
                    guard let filename = item.imageFilename,
                          let imagesDir = imagesDirectory() else { return false }
                    let fileURL = imagesDir.appendingPathComponent(filename)
                    guard FileManager.default.fileExists(atPath: fileURL.path) else { return false }
                    if NSImage(contentsOf: fileURL) != nil {
                        // Additional heuristic: reject images that are very small thumbnails (likely from QuickLook)
                        // Use NSBitmapImageRep to inspect pixel dimensions
                        if let data = try? Data(contentsOf: fileURL),
                           let rep = NSBitmapImageRep(data: data) {
                            let width = rep.pixelsWide
                            let height = rep.pixelsHigh
                            let thumbnailThreshold = 256
                            if width <= thumbnailThreshold && height <= thumbnailThreshold {
                                // Likely a small thumbnail; discard
                                return false
                            }
                        }
                        return true
                    } else {
                        // Not a valid image file
                        return false
                    }
                }
            }

            return cleaned.sorted { lhs, rhs in
                if lhs.pinned != rhs.pinned {
                    return lhs.pinned && !rhs.pinned
                }
                return lhs.date > rhs.date
            }
        } catch {
            NSLog("ClipboardStorage load error: %{public}@", error.localizedDescription)
            return []
        }
    }

    private func saveItemsToDisk() {
        guard let url = itemsURL() else { return }

        do {
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted]
            encoder.dateEncodingStrategy = .iso8601
            let data = try encoder.encode(storedItems)
            try ensureParentDirectory(for: url)
            try data.write(to: url, options: .atomic)
        } catch {
            NSLog("ClipboardStorage save error: %{public}@", error.localizedDescription)
        }
    }

    private func applicationSupportDirectory() -> URL? {
        do {
            let url = try FileManager.default.url(
                for: .applicationSupportDirectory,
                in: .userDomainMask,
                appropriateFor: nil,
                create: true
            ).appendingPathComponent("MyClipboardApp", isDirectory: true)
            try ensureDirectoryExists(at: url)
            return url
        } catch {
            NSLog("ClipboardStorage directory error: %{public}@", error.localizedDescription)
            return nil
        }
    }

    private func itemsURL() -> URL? {
        applicationSupportDirectory()?.appendingPathComponent("clipboard_items.json", isDirectory: false)
    }

    private func imagesDirectory() -> URL? {
        guard let base = applicationSupportDirectory()?.appendingPathComponent("images", isDirectory: true) else {
            return nil
        }

        do {
            try ensureDirectoryExists(at: base)
            return base
        } catch {
            NSLog("ClipboardStorage images directory error: %{public}@(, error.localizedDescription)")
            return nil
        }
    }

    private func ensureDirectoryExists(at url: URL) throws {
        var isDirectory: ObjCBool = false
        let exists = FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory)

        if exists {
            if isDirectory.boolValue { return }
            try FileManager.default.removeItem(at: url)
        }

        try FileManager.default.createDirectory(at: url, withIntermediateDirectories: true)
    }

    private func ensureParentDirectory(for url: URL) throws {
        let directory = url.deletingLastPathComponent()
        try ensureDirectoryExists(at: directory)
    }

    private func prepareImageURL(for id: UUID) -> URL? {
        imagesDirectory()?.appendingPathComponent("\(id.uuidString).tiff", isDirectory: false)
    }

    private func write(image: NSImage, to url: URL) -> Bool {
        guard let tiffData = image.tiffRepresentation else { return false }
        do {
            try ensureParentDirectory(for: url)
            try tiffData.write(to: url, options: .atomic)
            return true
        } catch {
            NSLog("ClipboardStorage image write error: %{public}@", error.localizedDescription)
            return false
        }
    }

    private func deleteImageIfNeeded(for item: ClipboardItem) {
        guard let filename = item.imageFilename,
              let url = imagesDirectory()?.appendingPathComponent(filename),
              FileManager.default.fileExists(atPath: url.path) else {
            return
        }

        do {
            try FileManager.default.removeItem(at: url)
        } catch {
            NSLog("ClipboardStorage image delete error: %{public}@", error.localizedDescription)
        }
    }

    private func notifyChange() {
        DispatchQueue.main.async {
            NotificationCenter.default.post(name: Self.didUpdateNotification, object: nil)
        }
    }

    private func schedulePermanentDeletion() {
        undoTimer?.invalidate()
        DispatchQueue.main.async {
            self.undoTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: false) { [weak self] _ in
                self?.permanentlyDeleteItems()
            }
        }
    }

    private func permanentlyDeleteItems() {
        queue.async { [weak self] in
            guard let self else { return }
            let itemsToDelete = self.recentlyDeleted
            self.recentlyDeleted.removeAll()
            for item in itemsToDelete {
                self.deleteImageIfNeeded(for: item)
            }
        }
    }
}
