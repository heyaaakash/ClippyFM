import AppKit
import SwiftUI

enum ScreenshotFixtures {
    static let items: [ClipboardItem] = {
        let date = Date().addingTimeInterval(-300)
        return [
            ClipboardItem(type: .text, text: "SELECT\n    CASE WHEN\nregion = 'North'\nTHEN 'Local'\nELSE 'Remote' END", date: date, pinned: true),
            ClipboardItem(type: .text, text: "https://example.com/design-guide", date: date),
            ClipboardItem(type: .text, text: "Can we automate this?", date: date),
            ClipboardItem(type: .text, text: "https://example.com/project/roadmap", date: date),
            ClipboardItem(type: .text, text: "Meeting notes\nReview the launch checklist", date: date),
            ClipboardItem(type: .text, text: "Project roadmap", date: date)
        ]
    }()
}

@main
struct ScreenshotRenderer {
    @MainActor static func main() async throws {
        guard CommandLine.arguments.count == 2 else { throw RenderError.arguments }
        defer { UserDefaults.standard.removePersistentDomain(forName: "ClippyFM.ScreenshotFixtures") }
        _ = NSApplication.shared
        NSApp.setActivationPolicy(.prohibited)
        let output = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
        try FileManager.default.createDirectory(at: output, withIntermediateDirectories: true)
        for kind in ["grid", "list", "settings"] {
            for dark in [false, true] {
                setenv("CLIPPYFM_SCREENSHOT_VIEW", kind, 1)
                PanelNavigation.shared.showingSettings = kind == "settings"
                let size = NSSize(width: 380, height: 700)
                let view = ContentView()
                    .environment(\.colorScheme, dark ? .dark : .light)
                    .environment(\.displayScale, 2)
                    .background(Color(nsColor: .windowBackgroundColor))
                let host = NSHostingController(rootView: view)
                host.sizingOptions = []
                let window = NSWindow(contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless], backing: .buffered, defer: false)
                window.isReleasedWhenClosed = false
                window.appearance = NSAppearance(named: dark ? .darkAqua : .aqua)
                window.contentViewController = host
                host.view.frame = NSRect(origin: .zero, size: size)
                host.view.layoutSubtreeIfNeeded()
                try await Task.sleep(for: .milliseconds(350))
                guard let bitmap = host.view.bitmapImageRepForCachingDisplay(in: host.view.bounds) else { throw RenderError.bitmap }
                host.view.cacheDisplay(in: host.view.bounds, to: bitmap)
                guard let center = bitmap.colorAt(x: bitmap.pixelsWide / 2, y: bitmap.pixelsHigh / 2), center.alphaComponent > 0 else { throw RenderError.bitmap }
                guard let png = bitmap.representation(using: .png, properties: [:]) else { throw RenderError.bitmap }
                let name = "\(kind)-\(dark ? "dark" : "light").png"
                try png.write(to: output.appendingPathComponent(name))
                print("Rendered \(name): \(bitmap.pixelsWide) × \(bitmap.pixelsHigh)")
                window.close()
            }
        }
    }
    enum RenderError: Error { case arguments, bitmap }
}
