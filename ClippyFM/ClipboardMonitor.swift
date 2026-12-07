//
//  ContentView.swift
//  ClippyFM
//
//  Created by Aakash Rohilla on 07/11/25.
//

import AppKit
import Foundation
import Combine
import UniformTypeIdentifiers
import ImageIO

final class ClipboardMonitor: ObservableObject {
    static let shared = ClipboardMonitor()
    
    @Published var lastSeen: Date = Date()
    
    private var timer: Timer?
    #if CLIPPYFM_SCREENSHOTS
    private var lastChangeCount: Int = 0
    #else
    private var lastChangeCount: Int = NSPasteboard.general.changeCount
    #endif
    
    private init() {}
    
    func startPolling() {
        lastChangeCount = NSPasteboard.general.changeCount
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            self?.checkPasteboard()
        }
    }
    
    func stopPolling() {
        timer?.invalidate()
        timer = nil
    }
    
    private func checkPasteboard() {
        let pasteboard = NSPasteboard.general
        let currentChangeCount = pasteboard.changeCount
        
        guard currentChangeCount != lastChangeCount else { return }
        
        lastChangeCount = currentChangeCount
        lastSeen = Date()
        
        handlePasteboard(pasteboard)
    }
    
    /// Extracts a filename from the pasteboard, checking all relevant types in priority order.
    private func extractFilename(from pb: NSPasteboard) -> String? {
        // 1. Check for .fileURL / public.file-url
        for item in pb.pasteboardItems ?? [] {
            if let fileURLString = item.string(forType: .fileURL) ?? item.string(forType: NSPasteboard.PasteboardType("public.file-url")),
               let url = URL(string: fileURLString), url.isFileURL {
                return url.lastPathComponent
            }
        }
        // 2. Check for NSFilenamesPboardType (legacy)
        for item in pb.pasteboardItems ?? [] {
            if let fileList = item.propertyList(forType: NSPasteboard.PasteboardType("NSFilenamesPboardType")) as? [String],
               let first = fileList.first {
                return URL(fileURLWithPath: first).lastPathComponent
            }
        }
        // 3. Check for public.url (browser images)
        for item in pb.pasteboardItems ?? [] {
            if let urlString = item.string(forType: NSPasteboard.PasteboardType("public.url")),
               let url = URL(string: urlString) {
                return url.lastPathComponent
            }
        }
        // 4. Promised files (com.apple.pasteboard.promised-file)
        for item in pb.pasteboardItems ?? [] {
            if let promised = item.propertyList(forType: NSPasteboard.PasteboardType("com.apple.pasteboard.promised-file")) {
                if let arr = promised as? [String], let first = arr.first {
                    return URL(fileURLWithPath: first).lastPathComponent
                } else if let str = promised as? String {
                    return URL(fileURLWithPath: str).lastPathComponent
                }
            }
        }
        // 5. Inspect image data metadata for possible title/name
        for type in [NSPasteboard.PasteboardType.tiff, NSPasteboard.PasteboardType("public.png"), NSPasteboard.PasteboardType("public.jpeg") ] {
            if let data = pb.data(forType: type) {
                if let imageSource = CGImageSourceCreateWithData(data as CFData, nil),
                   let properties = CGImageSourceCopyPropertiesAtIndex(imageSource, 0, nil) as? [CFString: Any] {
                    if let name = properties[kCGImagePropertyTIFFImageDescription] as? String {
                        return name
                    }
                    if let name = properties[kCGImagePropertyPNGTitle] as? String {
                        return name
                    }
                    if let exif = properties[kCGImagePropertyExifDictionary] as? [CFString: Any],
                       let name = exif["ImageDescription" as CFString] as? String {
                        return name
                    }
                }
            }
        }
        // 6. Fallback: generate friendly name
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd_HHmmss"
        let timestamp = formatter.string(from: Date())
        return "Image_\(timestamp).png"
    }

    /// Handles pasteboard and saves image/text items with extracted filename
    private func handlePasteboard(_ pb: NSPasteboard) {
        let displayName = extractFilename(from: pb)
        // Debug: log incoming pasteboard types
        #if DEBUG
        if let types = pb.types {
            let names = types.map { $0.rawValue }.joined(separator: ", ")
            NSLog("Pasteboard types: \(names)")
        } else {
            NSLog("Pasteboard has no types")
        }
        #endif
        // If pasteboard contains file URLs (e.g., copying an image file from Finder), read the file and create an image item
        if let fileObjects = pb.readObjects(forClasses: [NSURL.self], options: nil) as? [URL] {
            #if DEBUG
            NSLog("Found file URLs on pasteboard: \(fileObjects.map({ $0.path }))")
            #endif
            for fileURL in fileObjects where fileURL.isFileURL {
                #if DEBUG
                NSLog("Examining file URL: \(fileURL.path)")
                #endif
                // Only accept actual image files. First try UTType based on extension, then fall back to checking via ImageIO.
                var isImageFile = false
                let ext = fileURL.pathExtension.lowercased()
                if !ext.isEmpty, let ut = UTType(filenameExtension: ext) {
                    if ut.conforms(to: .image) {
                        isImageFile = true
                        #if DEBUG
                        NSLog("UTType check: extension '\(ext)' conforms to .image")
                        #endif
                    }
                }

                if !isImageFile {
                    // Fallback: try to create an image source (works even if extension is missing/wrong)
                    if let _ = CGImageSourceCreateWithURL(fileURL as CFURL, nil) {
                        isImageFile = true
                        #if DEBUG
                        NSLog("ImageIO check: file at \(fileURL.path) appears to be an image")
                        #endif
                    }
                }
                guard isImageFile else {
                    #if DEBUG
                    NSLog("Skipping non-image file: \(fileURL.path)")
                    #endif
                    continue
                }

                if let image = NSImage(contentsOf: fileURL) {
                    let display = displayName ?? fileURL.lastPathComponent
                    #if DEBUG
                    NSLog("Loaded image from file URL: \(fileURL.path) — creating clipboard item")
                    #endif
                    let item = ClipboardItem(type: .image, text: nil, imageFilename: nil, displayName: display, originalImagePath: fileURL.path, date: Date(), pinned: false)
                    ClipboardStorage.shared.add(item, image: image)
                    // Play sound for external copy if enabled
                    if !isRunningInPreviewsOrPlaygrounds() {
                        if Preferences.shared.enableSoundEffect {
                            if !(Preferences.shared.stopSoundInFocusMode && isFocusModeActive()) {
                                _ = SoundPlayer.playCopySound()
                            }
                        }
                    }
                    return
                } else {
                    NSLog("Failed to create NSImage from file URL: \(fileURL.path)")
                }
            }
        }

        // Check for image data (clipboard image contents)
        let imagePasteboardTypes: [NSPasteboard.PasteboardType] = [
            .tiff,
            NSPasteboard.PasteboardType(UTType.png.identifier),
            NSPasteboard.PasteboardType(UTType.jpeg.identifier),
            NSPasteboard.PasteboardType(UTType.heic.identifier),
            NSPasteboard.PasteboardType(UTType.gif.identifier)
        ]
        if let types = pb.types, types.contains(where: { imagePasteboardTypes.contains($0) }) {
            if let image = NSImage(pasteboard: pb) {
                let item = ClipboardItem(type: .image, text: nil, imageFilename: nil, displayName: displayName, originalImagePath: nil, date: Date(), pinned: false)
                ClipboardStorage.shared.add(item, image: image)
                // Play sound for external copy if enabled
                if !isRunningInPreviewsOrPlaygrounds() {
                    if Preferences.shared.enableSoundEffect {
                        if !(Preferences.shared.stopSoundInFocusMode && isFocusModeActive()) {
                            _ = SoundPlayer.playCopySound()
                        }
                    }
                }
                return
            }
        }
        // Check for plain text
        if let stringObjects = pb.readObjects(forClasses: [NSString.self], options: nil) as? [String], let first = stringObjects.first {
            let trimmed = first.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                let item = ClipboardItem(type: .text, text: first, imageFilename: nil, displayName: nil, originalImagePath: nil, date: Date(), pinned: false)
                ClipboardStorage.shared.add(item, image: nil)
                // Play sound for external copy if enabled
                if !isRunningInPreviewsOrPlaygrounds() {
                    if Preferences.shared.enableSoundEffect {
                        if !(Preferences.shared.stopSoundInFocusMode && isFocusModeActive()) {
                            _ = SoundPlayer.playCopySound()
                        }
                    }
                }
                return
            }
        }
    }

    // TODO: Implement a proper macOS Focus/Do Not Disturb detection. Stubbed for now.
    private func isFocusModeActive() -> Bool {
        return false
    }

    private func isRunningInPreviewsOrPlaygrounds() -> Bool {
        let env = ProcessInfo.processInfo.environment
        return env["XCODE_RUNNING_FOR_PREVIEWS"] == "1" || env["XCODE_RUNNING_FOR_PLAYGROUNDS"] == "1"
    }

    func copyToPasteboard(_ item: ClipboardItem) {
        let pasteboard = NSPasteboard.general
        pasteboard.clearContents()
        
        switch item.type {
        case .text:
            if let text = item.text {
                pasteboard.setString(text, forType: .string)
            }
        case .image:
            if let url = ClipboardStorage.shared.imageURL(for: item),
               let image = NSImage(contentsOf: url) {
                pasteboard.writeObjects([image])
            }
        }
        
        // Update change count to avoid re-processing our own paste
        lastChangeCount = pasteboard.changeCount
    }
}
