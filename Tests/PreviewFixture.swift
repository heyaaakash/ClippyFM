import AppKit
import SwiftUI
import Combine

final class PreviewFixtureState: ObservableObject {
    static let shared = PreviewFixtureState()
    @Published var lastCopied = "none"
    @Published var dismissRequested = false
}

enum ScreenshotFixtures {
    static let items: [ClipboardItem] = [
        ClipboardItem(type: .text, text: (1...60).map { "Line \($0): A long sample clipboard entry for preview testing." }.joined(separator: "\n"), displayName: "Long multiline", pinned: true),
        ClipboardItem(type: .text, text: "Short example", displayName: "Short example"),
        ClipboardItem(type: .text, text: "", displayName: "Empty text"),
        ClipboardItem(type: .image, imageFilename: "fixture.png", displayName: "Sample image"),
        ClipboardItem(type: .image, imageFilename: "missing.png", displayName: "Missing image")
    ]
}

struct PreviewFixtureView: View {
    @ObservedObject var state = PreviewFixtureState.shared
    var body: some View {
        VStack(spacing: 0) {
            Text("Fixture copy: \(state.lastCopied) | Dismiss: \(state.dismissRequested ? "yes" : "no")")
                .accessibilityIdentifier("fixture-status")
                .font(.caption).lineLimit(1)
            FixturePopoverButton()
        }
        .frame(width: 400, height: 100)
    }
}

struct FixturePopoverButton: NSViewRepresentable {
    func makeCoordinator() -> Coordinator { Coordinator() }
    func makeNSView(context: Context) -> NSButton {
        let button = NSButton(title: "Open clipboard panel", target: context.coordinator, action: #selector(Coordinator.open(_:)))
        return button
    }
    func updateNSView(_ view: NSButton, context: Context) {}

    final class Coordinator: NSObject, NSPopoverDelegate {
        let popover = NSPopover()
        override init() {
            super.init()
            popover.behavior = .semitransient
            popover.contentSize = NSSize(width: 380, height: 700)
            popover.contentViewController = NSHostingController(rootView: ContentView())
            popover.animates = false
            popover.delegate = self
        }
        @objc func open(_ sender: NSButton) {
            popover.show(relativeTo: sender.bounds, of: sender, preferredEdge: .maxY)
        }
    }
}

@main
struct PreviewFixtureApp: App {
    var body: some Scene {
        WindowGroup("Preview Fixture") { PreviewFixtureView() }
            .windowResizability(.contentSize)
    }
}
