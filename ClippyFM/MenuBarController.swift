import AppKit
import SwiftUI

final class MenuBarController: NSObject, NSPopoverDelegate {
    private let statusItem: NSStatusItem
    private let popover: NSPopover
    private var localEventMonitor: Any?
    private var globalEventMonitor: Any?
    private var previousApplication: NSRunningApplication?
    private var lastExternalApplication: NSRunningApplication?
    private var activationObserver: NSObjectProtocol?
    // When true, the next request to show the popover will be suppressed. Used to avoid
    // an immediate re-open when a click both closes the popover (via a monitor) and
    // also triggers the status item action.
    private var suppressPopoverShowOnce: Bool = false

    override init() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        popover = NSPopover()
        super.init()

        lastExternalApplication = externalFrontmostApplication()
        activationObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification, object: nil, queue: .main
        ) { [weak self] notification in
            guard let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
                  app.processIdentifier != ProcessInfo.processInfo.processIdentifier else { return }
            self?.lastExternalApplication = app
        }
        configureStatusItem()
        configurePopover()

        // Listen for requests from views to close the popover/window
    NotificationCenter.default.addObserver(self, selector: #selector(handleCloseRequest), name: .clippyFMShouldClosePopover, object: nil)
    // Listen for requests to show preferences (from app menu/commands)
    NotificationCenter.default.addObserver(self, selector: #selector(showPreferences), name: .clippyFMShouldShowPreferences, object: nil)
    NotificationCenter.default.addObserver(self, selector: #selector(handleCopyAndClose), name: .clippyFMCopyAndClosePopover, object: nil)
    }

    @objc private func handleCloseRequest() {
        if popover.isShown {
            closePopoverWithFade()
        }
    }

    private func externalFrontmostApplication() -> NSRunningApplication? {
        guard let app = NSWorkspace.shared.frontmostApplication,
              app.processIdentifier != ProcessInfo.processInfo.processIdentifier else { return nil }
        return app
    }

    private func rememberPreviousApplication() {
        previousApplication = externalFrontmostApplication() ?? lastExternalApplication
    }

    @objc private func handleCopyAndClose() {
        guard popover.isShown else { return }
        let previous = previousApplication
        let shouldRestore = FocusReturn.shouldRestore(
            frontmostPID: NSWorkspace.shared.frontmostApplication?.processIdentifier,
            ownPID: ProcessInfo.processInfo.processIdentifier,
            previousPID: previous?.processIdentifier,
            previousTerminated: previous?.isTerminated ?? true
        )
        // Close synchronously, then restore only if ClippyFM still owned focus at selection.
        popover.performClose(nil)
        if shouldRestore { _ = previous?.activate(options: []) }
    }

    deinit {
        if let activationObserver { NSWorkspace.shared.notificationCenter.removeObserver(activationObserver) }
        NotificationCenter.default.removeObserver(self)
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
        // Use a dedicated click handler so we can distinguish left-down vs left-up and
        // ensure clicking the status item while the popover is open reliably closes it.
        button.action = #selector(statusItemClicked(_:))
        // Send action on left mouse down so the toggle is responsive and doesn't get
        // interfered with by other event monitors.
        button.sendAction(on: [.leftMouseDown, .rightMouseUp])
    }

    @objc
    private func statusItemClicked(_ sender: Any?) {
        // Grab the current event to disambiguate left vs right clicks
        guard let event = NSApp.currentEvent else {
            togglePopover(sender)
            return
        }

        if event.type == .rightMouseUp {
            showContextMenu()
            return
        }

        if event.type == .leftMouseDown {
            // If popover is already shown, close it immediately and suppress the
            // next automatic show that may be triggered by other event handlers.
            if popover.isShown {
                    closePopoverWithFade()
                    removeOutsideClickMonitors()
                    suppressPopoverShowOnce = true
                    // Ensure the suppression is cleared on the next run loop to avoid
                    // permanently blocking shows.
                    DispatchQueue.main.async { [weak self] in
                        self?.suppressPopoverShowOnce = false
                    }
                    return
            }

            // Not shown: show it anchored to the status item button. But first check
            // whether a recent close requested we suppress an immediate re-open.
            if suppressPopoverShowOnce {
                suppressPopoverShowOnce = false
                return
            }

            if let button = statusItem.button {
                rememberPreviousApplication()
                showPopoverWithFade(relativeTo: button.bounds, of: button, preferredEdge: .maxY)
            }
            return
        }

        // Fallback
        togglePopover(sender)
    }

    @objc
    func togglePopover(_ sender: Any?) {
        guard let button = statusItem.button else { return }

        // Check for right-click
        if let event = NSApp.currentEvent, event.type == .rightMouseUp {
            showContextMenu()
            return
        }

        if popover.isShown {
            closePopoverWithFade()
        } else {
            // Activate the app to ensure the popover can take focus and receive input
            // This is especially important when triggered via global hotkey
            rememberPreviousApplication()
            NSApp.activate(ignoringOtherApps: true)
            showPopoverWithFade(relativeTo: button.bounds, of: button, preferredEdge: .maxY)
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
        PanelNavigation.shared.showingSettings = true
        if !popover.isShown, let button = statusItem.button {
            rememberPreviousApplication()
            NSApp.activate(ignoringOtherApps: true)
            showPopoverWithFade(relativeTo: button.bounds, of: button, preferredEdge: .maxY)
        }
    }

    @objc
    private func quitApp() {
        NSApp.terminate(nil)
    }

    private func configurePopover() {
    // Use semitransient so the popover closes naturally when the user interacts
    // with other UI, but still behaves correctly when child windows are used.
    popover.behavior = .semitransient
    // Use a narrower popover width to match requested smaller window size
    popover.contentSize = NSSize(width: 380, height: 700)
        // Disable SwiftUI implicit/custom animations for the initial popover appearance so
        // the popover open/close animation remains the native system animation only.
        let root = ZStack {
            ContentView()

            // Toast notifications overlay
            ToastContainer()
        }

        // Create hosting controller and try to suppress SwiftUI/CoreAnimation implicit animations
        let hosting = NSHostingController(rootView: root.transaction { t in t.disablesAnimations = true })
        // Ensure the view is layer-backed and disable layer actions so CoreAnimation doesn't animate properties
        hosting.view.wantsLayer = true
        if let layer = hosting.view.layer {
            // Clear implicit actions to avoid implicit animations on properties like opacity/position
            layer.actions = [:]
        }

        popover.contentViewController = hosting
        // Use context-menu-like opening: disable NSPopover's built-in animation so the popover
        // appears immediately (similar to a contextual menu). We still suppress SwiftUI/CoreAnimation
        // implicit animations so internal view mounts don't animate.
        popover.animates = false
        popover.delegate = self

        // Swap the popover for a persistent NSWindow if you later decide to keep
        // the interface always visible instead of appearing on demand.
    }

    // MARK: - Event monitors to close popover when clicking outside
    private func addOutsideClickMonitors() {
        removeOutsideClickMonitors()

        // Local monitor handles events within this app before they are delivered.
        localEventMonitor = NSEvent.addLocalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]) { [weak self] event in
            guard let self = self else { return event }
            if self.isClickOutsidePopover(event: event) {
                self.closePopoverWithFade()
                return event
            }
            return event
        }

        // Global monitor handles clicks that go to other apps / the system menu bar.
        globalEventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown, .otherMouseDown]) { [weak self] _ in
            guard let self = self else { return }
            // Use current mouse location in screen coordinates
            let mouseLoc = NSEvent.mouseLocation
            if !self.isPointInsidePopoverOrStatusItem(point: mouseLoc) {
                DispatchQueue.main.async {
                    self.closePopoverWithFade()
                }
            }
        }
    }

    private func removeOutsideClickMonitors() {
        if let local = localEventMonitor {
            NSEvent.removeMonitor(local)
            localEventMonitor = nil
        }
        if let global = globalEventMonitor {
            NSEvent.removeMonitor(global)
            globalEventMonitor = nil
        }
    }

    private func isClickOutsidePopover(event: NSEvent) -> Bool {
        // Convert the event location to screen coordinates
        var clickPoint = event.locationInWindow
        if let win = event.window {
            clickPoint = win.convertToScreen(NSRect(origin: event.locationInWindow, size: .zero)).origin
        } else {
            // If there's no window, fall back to mouseLocation
            clickPoint = NSEvent.mouseLocation
        }
        return !isPointInsidePopoverOrStatusItem(point: clickPoint)
    }

    private func isPointInsidePopoverOrStatusItem(point: NSPoint) -> Bool {
        // Check popover window
        if let popoverWindow = popover.contentViewController?.view.window {
            if popoverWindow.frame.contains(point) { return true }
        }

        // Check status item button frame in screen coordinates
        if let button = statusItem.button, let buttonWindow = button.window {
            let buttonRectInScreen = buttonWindow.convertToScreen(button.frame)
            if buttonRectInScreen.contains(point) { return true }
        }

        return false
    }

    // NSPopoverDelegate
    func popoverDidClose(_ notification: Notification) {
        removeOutsideClickMonitors()
    }

    // MARK: - Fade show/close helpers (100ms)
    private func showPopoverWithFade(relativeTo rect: NSRect, of view: NSView, preferredEdge: NSRectEdge) {
        popover.show(relativeTo: rect, of: view, preferredEdge: preferredEdge)
        addOutsideClickMonitors()

        DispatchQueue.main.async { [weak self] in
            guard let self = self, let win = self.popover.contentViewController?.view.window else { return }
            win.alphaValue = 0.0
            NSAnimationContext.runAnimationGroup({ ctx in
                ctx.duration = 0.1
                win.animator().alphaValue = 1.0
            }, completionHandler: {})
        }
    }

    private func closePopoverWithFade() {
        // If no popover window available, just close
        guard let win = popover.contentViewController?.view.window else {
            popover.performClose(nil)
            return
        }

        NSAnimationContext.runAnimationGroup({ ctx in
            ctx.duration = 0.1
            win.animator().alphaValue = 0.0
        }, completionHandler: { [weak self] in
            guard let self = self else { return }
            self.popover.performClose(nil)
        })
    }
}
