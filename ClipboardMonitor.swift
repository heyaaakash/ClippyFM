import AppKit
import Foundation

final class ClipboardMonitor: ObservableObject {
    static let shared = ClipboardMonitor()

    @Published private(set) var lastSeen: ClipboardItem?

    private var timer: Timer?
    private var previousChangeCount: Int = NSPasteboard.general.changeCount

    private init() {}

    // MARK: - Polling

    func startPolling() {
        guard timer == nil else { return }

        scheduleTimer()
    }

    func stopPolling() {
        timer?.invalidate()
        timer = nil
    }

    private func scheduleTimer() {
        // We poll gently instead of busy-waiting; a future iteration could
        // swap to NSPasteboard observer APIs once they are more reliable.
        let interval = TimeInterval.random(in: 0.6...0.9)
        timer = Timer.scheduledTimer(withTimeInterval: interval, repeats: false) { [weak self] _ in
            self?.checkPasteboard()
            self?.scheduleTimer()
        }
        RunLoop.main.add(timer!, forMode: .common)
    }

    private func checkPasteboard() {
        let pasteboard = NSPasteboard.general
        let changeCount = pasteboard.changeCount

        guard changeCount != previousChangeCount else { return }

        previousChangeCount = changeCount

        guard let (item, image) = readClipboardEntry(from: pasteboard) else { return }

        ClipboardStorage.shared.add(item, image: image)

        DispatchQueue.main.async { [weak self] in
            self?.lastSeen = item
        }
    }

    // MARK: - Copying

    func copyToPasteboard(_ item: ClipboardItem) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()

        switch item.type {
        case .image:
            guard
                let url = ClipboardStorage.shared.imageURL(for: item),
                let image = NSImage(contentsOf: url),
                let data = image.tiffRepresentation
            else { return }

            pasteboard.setData(data, forType: .tiff)

        case .text:
            guard let text = item.text else { return }
            pasteboard.setString(text, forType: .string)
        }
    }

    // MARK: - Helpers

    private func readClipboardEntry(from pasteboard: NSPasteboard) -> (ClipboardItem, NSImage?)? {
        if let data = pasteboard.data(forType: .tiff), let image = NSImage(data: data) {
            let item = ClipboardItem(type: .image, imageFilename: nil)
            return (item, image)
        }

        if let string = pasteboard.string(forType: .string) {
            let item = ClipboardItem(type: .text, text: string)
            return (item, nil)
        }

        return nil
    }
}

