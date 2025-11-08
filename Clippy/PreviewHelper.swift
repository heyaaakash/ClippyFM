import Foundation

/// Returns true if the app is running in Xcode previews or playgrounds.
func isRunningInPreviewsOrPlaygrounds() -> Bool {
    let env = ProcessInfo.processInfo.environment
    return env["XCODE_RUNNING_FOR_PREVIEWS"] == "1" || env["XCODE_RUNNING_FOR_PLAYGROUNDS"] == "1"
}
