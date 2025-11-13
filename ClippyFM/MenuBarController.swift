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
        // Use an asset catalog image if available so we can provide a custom status bar icon.
        if let img = NSImage(named: "StatusBarIcon") {
            img.isTemplate = true // let macOS tint it for light/dark
            button.image = img
        } else {
            // fallback to the SF Symbol used previously
            button.image = NSImage(systemSymbolName: "doc.on.clipboard", accessibilityDescription: "Clipboard History")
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
