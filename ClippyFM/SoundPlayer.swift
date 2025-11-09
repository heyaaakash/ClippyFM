import Foundation
import AppKit
import AVFoundation

enum SoundPlayer {
    private static var avPlayer: AVAudioPlayer?

    /// Play the standard copy sound (tries named system sound "Tink" then falls back to common system sounds, then AVAudioPlayer fallback).
    @discardableResult
    static func playCopySound() -> Bool {
        NSLog("SoundPlayer: playCopySound() called")

        // 1) Try NSSound by name
        if let s = NSSound(named: NSSound.Name("Tink")) {
            s.stop()
            let ok = s.play()
            NSLog("SoundPlayer: NSSound(named: \"Tink\") returned object; play() returned \(ok)")
            return true
        } else {
            NSLog("SoundPlayer: NSSound(named: \"Tink\") returned nil")
        }

        // 2) Try common system sound file paths with NSSound
        let candidates = ["/System/Library/Sounds/Tink.aiff", "/System/Library/Sounds/Glass.aiff", "/System/Library/Sounds/Ping.aiff"]
        for path in candidates {
            if FileManager.default.fileExists(atPath: path) {
                NSLog("SoundPlayer: found candidate sound at: \(path)")
                if let s = NSSound(contentsOfFile: path, byReference: true) {
                    s.stop()
                    let ok = s.play()
                    NSLog("SoundPlayer: NSSound(contentsOfFile:) played \(path); play() returned \(ok)")
                    return true
                } else {
                    NSLog("SoundPlayer: NSSound(contentsOfFile:) could not create for path: \(path)")
                }
            } else {
                NSLog("SoundPlayer: candidate does not exist: \(path)")
            }
        }

        // 3) AVAudioPlayer fallback (more reliable for some environments)
        for path in candidates {
            let url = URL(fileURLWithPath: path)
            if FileManager.default.fileExists(atPath: url.path) {
                do {
                    avPlayer = try AVAudioPlayer(contentsOf: url)
                    avPlayer?.volume = 1.0
                    avPlayer?.prepareToPlay()
                    let ok = avPlayer?.play() ?? false
                    NSLog("SoundPlayer: AVAudioPlayer played \(url.path); play() returned \(ok)")
                    return ok
                } catch {
                    NSLog("SoundPlayer: AVAudioPlayer failed to init for \(url.path): \(error)")
                }
            }
        }

        // 4) Nothing worked
        NSLog("SoundPlayer: could not play any candidate sound.")
        return false
    }

    /// Preload audio resources so the first real playback is not silent.
    static func preload() {
        NSLog("SoundPlayer: preload() called")
        // Try to warm up NSSound first
        if let s = NSSound(named: NSSound.Name("Tink")) {
            NSLog("SoundPlayer: preload - NSSound(named: \"Tink\") available")
            // Do not play; just retain or stop to warm up
            s.stop()
            return
        }

        // Otherwise try to prepare AVAudioPlayer with the first candidate path
        let candidates = ["/System/Library/Sounds/Tink.aiff", "/System/Library/Sounds/Glass.aiff", "/System/Library/Sounds/Ping.aiff"]
        for path in candidates {
            let url = URL(fileURLWithPath: path)
            if FileManager.default.fileExists(atPath: url.path) {
                do {
                    avPlayer = try AVAudioPlayer(contentsOf: url)
                    avPlayer?.volume = 1.0
                    avPlayer?.prepareToPlay()
                    NSLog("SoundPlayer: preload - prepared AVAudioPlayer for \(url.path)")
                    return
                } catch {
                    NSLog("SoundPlayer: preload - AVAudioPlayer init failed for \(url.path): \(error)")
                }
            }
        }

        NSLog("SoundPlayer: preload - no candidate sound found to preload")
    }
}
