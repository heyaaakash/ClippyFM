//
//  ClippyFMApp.swift
//  ClippyFM
//
//  Created by Aakash Rohilla on 07/11/25.
//

import AppKit
import SwiftUI

@main
struct ClippyFMApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            EmptyView()
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 0, height: 0)
        .windowResizability(.contentSize)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var menuBarController: MenuBarController?

    func applicationDidFinishLaunching(_ notification: Notification) {
        guard !isRunningInPreviewsOrPlaygrounds() else { return }
        
        // Make the app a background app (no dock icon, only menu bar)
        NSApp.setActivationPolicy(.accessory)
        // Preload sound resources so the first playback isn't silent
        SoundPlayer.preload()
        
        menuBarController = MenuBarController()
    }

    func applicationWillTerminate(_ notification: Notification) {
        menuBarController = nil
    }

    // Swap the menu bar popover for a persistent window here if you ever need a
    // more traditional Mac app experience alongside the status item.
}
