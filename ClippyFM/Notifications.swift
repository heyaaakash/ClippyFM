import Foundation
import Combine

extension Notification.Name {
    static let clippyFMShouldClosePopover = Notification.Name("ClippyFMShouldClosePopover")
    static let clippyFMCopyAndClosePopover = Notification.Name("ClippyFMCopyAndClosePopover")
    static let clippyFMShouldShowPreferences = Notification.Name("ClippyFMShouldShowPreferences")
}

final class PanelNavigation: ObservableObject {
    static let shared = PanelNavigation()
    @Published var showingSettings = false
    @Published var isRecordingShortcut = false
}
