import AppKit
import SwiftUI

final class MenuBarController: NSObject {
    private let statusItem: NSStatusItem
    private let popover: NSPopover
    private var preferencesWindow: NSWindow?

    override init() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        popover = NSPopover()
        super.init()

        configureStatusItem()
        configurePopover()

        // Listen for requests from views to close the popover/window
    NotificationCenter.default.addObserver(self, selector: #selector(handleCloseRequest), name: .clippyFMShouldClosePopover, object: nil)
    }

    @objc private func handleCloseRequest() {
        if popover.isShown {
            popover.performClose(nil)
        }
    }

    private func configureStatusItem() {
        guard let button = statusItem.button else { return }
        // Prefer an asset catalog image named "StatusBarIcon" so the icon can be customized
        // in the asset catalog. If that's missing (common in local builds where assets
        // live under `AssetsSrc/`), try a few sensible fallbacks so the status bar icon
        // actually appears for users running the app from source.
        if let img = NSImage(named: "StatusBarIcon") {
            img.isTemplate = true // let macOS tint it for light/dark
            button.image = img
            NSLog("MenuBarController: Using asset named 'StatusBarIcon' for status item")
        } else if let bundleURL = Bundle.main.url(forResource: "status_icon", withExtension: "png", subdirectory: "AssetsSrc"),
                  let img = NSImage(contentsOf: bundleURL) {
            // If loading a PNG from the project resources, mark as template so it tints
            img.isTemplate = true
            button.image = img
            NSLog("MenuBarController: Loaded 'AssetsSrc/status_icon.png' for status item")
        } else if let img = NSImage(named: "status_icon") {
            // Try a plain-name lookup (in case resources were added differently)
            img.isTemplate = true
            button.image = img
            NSLog("MenuBarController: Using bundled image named 'status_icon' for status item")
        } else {
            // Final fallback to an SF Symbol which should always be available on newer macOS
            button.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "Clipboard History")
            NSLog("MenuBarController: Falling back to SF Symbol for status item")
        }
        button.target = self
        button.action = #selector(togglePopover(_:))
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
    }

    @objc
    func togglePopover(_ sender: Any?) {
        guard let button = statusItem.button else { return }

        // Always bring app to front for instant response
        NSApp.activate(ignoringOtherApps: true)

        // Check for right-click
        if let event = NSApp.currentEvent, event.type == .rightMouseUp {
            showContextMenu()
            return
        }

        // Robust toggle: instant open/close, no redundant calls
        if popover.isShown {
            popover.performClose(sender)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .maxY)
        }
    }
    
    private func showContextMenu() {
        guard let button = statusItem.button else { return }

        let menu = NSMenu()

    let prefsItem = NSMenuItem(title: "Preferences…", action: #selector(showPreferences), keyEquivalent: ",")
        prefsItem.target = self
        menu.addItem(prefsItem)

    let quitItem = NSMenuItem(title: "Quit ClippyFM", action: #selector(quitApp), keyEquivalent: "q")
        quitItem.target = self
        menu.addItem(quitItem)

        // Show the menu anchored to the status item button (works for right-clicks reliably)
        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: button.bounds.height), in: button)
    }
    
    @objc
    private func showPreferences() {
        if let window = preferencesWindow {
            window.makeKeyAndOrderFront(nil)
            NSApp.activate(ignoringOtherApps: true)
            return
        }
        
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 480, height: 440),
            styleMask: [.titled, .closable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
    window.title = "ClippyFM Preferences"
        window.center()
        window.contentView = NSHostingView(rootView: PreferencesView())
        window.isReleasedWhenClosed = false
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        
        preferencesWindow = window
    }
    
    @objc
    private func quitApp() {
        NSApp.terminate(nil)
    }

    private func configurePopover() {
    popover.behavior = .transient
    popover.animates = true
    // Use a narrower popover width to match requested smaller window size
    popover.contentSize = NSSize(width: 380, height: 700)
        popover.contentViewController = NSHostingController(rootView: 
            ZStack {
                ContentView()
                
                // Toast notifications overlay
                ToastContainer()
            }
        )

        // Swap the popover for a persistent NSWindow if you later decide to keep
        // the interface always visible instead of appearing on demand.
    }
}
