import AppKit

@main
struct QuickCopyChecks {
    static func main() {
        precondition(QuickCopy.index(characters: "1", modifiers: [.command], itemCount: 3) == 0)
        precondition(QuickCopy.index(characters: "3", modifiers: [.command], itemCount: 3) == 2)
        precondition(QuickCopy.index(characters: "1", modifiers: [], itemCount: 3) == nil)
        precondition(QuickCopy.index(characters: "1", modifiers: [.command, .shift], itemCount: 3) == nil)
        precondition(QuickCopy.index(characters: "1", modifiers: [.command, .option], itemCount: 3) == nil)
        precondition(QuickCopy.index(characters: "4", modifiers: [.command], itemCount: 3) == nil)
        precondition(QuickCopy.index(characters: "0", modifiers: [.command], itemCount: 3) == nil)
        precondition(QuickCopy.index(characters: "p", modifiers: [.command], itemCount: 3) == nil)
        precondition(QuickCopy.index(characters: "1", modifiers: [.command, .numericPad], itemCount: 3) == 0)
        print("Command-number quick-copy modifier and range checks passed")
    }
}
