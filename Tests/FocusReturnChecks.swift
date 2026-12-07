import Foundation

@main
struct FocusReturnChecks {
    static func main() {
        precondition(FocusReturn.shouldRestore(frontmostPID: 10, ownPID: 10, previousPID: 20, previousTerminated: false))
        precondition(!FocusReturn.shouldRestore(frontmostPID: 30, ownPID: 10, previousPID: 20, previousTerminated: false))
        precondition(!FocusReturn.shouldRestore(frontmostPID: 10, ownPID: 10, previousPID: 20, previousTerminated: true))
        precondition(!FocusReturn.shouldRestore(frontmostPID: 10, ownPID: 10, previousPID: nil, previousTerminated: false))
        precondition(!FocusReturn.shouldRestore(frontmostPID: 10, ownPID: 10, previousPID: 10, previousTerminated: false))
        print("Focus return decision checks passed")
    }
}
