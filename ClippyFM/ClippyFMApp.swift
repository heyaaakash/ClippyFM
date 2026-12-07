//
//  ClippyFMApp.swift
//  ClippyFM
//
//  Created by Aakash Rohilla on 07/11/25.
//

import AppKit
import SwiftUI

#if !CLIPPYFM_SCREENSHOTS
@main
#endif
struct ClippyFMApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            EmptyView()
        }
        .commands {
            CommandGroup(replacing: .appSettings) {
                Button("Preferences…") {
                    NotificationCenter.default.post(name: .clippyFMShouldShowPreferences, object: nil)
                }
                .keyboardShortcut(",", modifiers: .command)
            }
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 0, height: 0)
        .windowResizability(.contentSize)
    }
}

import Combine

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var menuBarController: MenuBarController?
    private var globalHotKey: GlobalHotKey?
    private var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard !isRunningInPreviewsOrPlaygrounds() else { return }
        
        // Check for accessibility permissions
        checkAccessibilityPermissions()
        
        // Make the app a background app (no dock icon, only menu bar)
        NSApp.setActivationPolicy(.accessory)
        // Preload sound resources so the first playback isn't silent
        SoundPlayer.preload()
        
        menuBarController = MenuBarController()
        // Register global hotkey to show clipboard manager
        globalHotKey = GlobalHotKey { [weak self] in
            DispatchQueue.main.async {
                self?.menuBarController?.togglePopover(nil)
            }
        }
        globalHotKey?.registerHotKey()
        // Re-register global hotkey if user updates hotkey in preferences
        Preferences.shared.$hotkeyKeyCode
            .combineLatest(Preferences.shared.$hotkeyModifiers, PanelNavigation.shared.$isRecordingShortcut)
            .receive(on: RunLoop.main)
            .sink { [weak self] _, _, _ in
                guard let self else { return }
                if PanelNavigation.shared.isRecordingShortcut {
                    self.globalHotKey?.unregisterHotKey()
                } else {
                    self.globalHotKey?.registerHotKey()
                }
            }
            .store(in: &cancellables)
    }

    func applicationWillTerminate(_ notification: Notification) {
        menuBarController = nil
        globalHotKey?.unregisterHotKey()
        globalHotKey = nil
    }

    // Swap the menu bar popover for a persistent window here if you ever need a
    // more traditional Mac app experience alongside the status item.
    
    private func checkAccessibilityPermissions() {
        let options: NSDictionary = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String : true]
        let accessEnabled = AXIsProcessTrustedWithOptions(options)
        
        if !accessEnabled {
            print("Access not enabled. Prompting user.")
        }
    }
}
