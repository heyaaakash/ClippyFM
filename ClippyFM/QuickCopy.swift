import AppKit

enum QuickCopy {
    static func index(characters: String?, modifiers: NSEvent.ModifierFlags, itemCount: Int) -> Int? {
        let relevant = modifiers.intersection([.command, .option, .control, .shift, .function])
        guard relevant == .command,
              let characters, characters.count == 1,
              let number = Int(characters), (1...9).contains(number), number <= itemCount else { return nil }
        return number - 1
    }
}
