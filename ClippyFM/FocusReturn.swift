import Foundation

enum FocusReturn {
    static func shouldRestore(frontmostPID: pid_t?, ownPID: pid_t, previousPID: pid_t?, previousTerminated: Bool) -> Bool {
        guard frontmostPID == ownPID, let previousPID, previousPID != ownPID else { return false }
        return !previousTerminated
    }
}
