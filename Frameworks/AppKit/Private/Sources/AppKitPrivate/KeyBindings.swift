// Key events as text and editing commands, as the Mac's standard key
// bindings make them: printable characters are text to insert, editing keys
// are the selector of a command. The table is written as the bindings
// dictionary writes keys: a key's character after ^ for control, ~ for
// option, $ for shift and @ for command.

/// The standard key bindings of the text system.
public enum KeyBindings {
    /// The modifier keys held with a key.
    public struct Modifiers: OptionSet, Hashable, Sendable {
        public let rawValue: Int
        public init(rawValue: Int) { self.rawValue = rawValue }
        public static let shift = Modifiers(rawValue: 1)
        public static let control = Modifiers(rawValue: 2)
        public static let option = Modifiers(rawValue: 4)
        public static let command = Modifiers(rawValue: 8)
    }

    private struct Key: Hashable {
        var modifiers: Modifiers
        var character: Unicode.Scalar
    }

    /// The bindings, from a key as the bindings dictionary writes it to the command's selector.
    public static let standard: [(key: String, command: String)] = {
        let (up, down, left, right) = ("\u{F700}", "\u{F701}", "\u{F702}", "\u{F703}")
        let (forwardDelete, home, end, pageUp, pageDown) = ("\u{F728}", "\u{F729}", "\u{F72B}", "\u{F72C}", "\u{F72D}")
        var bindings: [(String, String)] = [
            ("\r", "insertNewline:"), ("\u{3}", "insertNewline:"), ("~\r", "insertNewlineIgnoringFieldEditor:"),
            ("\t", "insertTab:"), ("$\t", "insertBacktab:"), ("\u{19}", "insertBacktab:"), ("$\u{19}", "insertBacktab:"), ("$\r", "insertNewline:"),("~\t", "insertTabIgnoringFieldEditor:"),
            ("\u{7F}", "deleteBackward:"), ("~\u{7F}", "deleteWordBackward:"), ("@\u{7F}", "deleteToBeginningOfLine:"),
            ("\u{8}", "deleteBackward:"),
            (forwardDelete, "deleteForward:"), ("~" + forwardDelete, "deleteWordForward:"),
            ("\u{1B}", "cancelOperation:"),
            (home, "scrollToBeginningOfDocument:"), ("$" + home, "moveToBeginningOfDocumentAndModifySelection:"),
            (end, "scrollToEndOfDocument:"), ("$" + end, "moveToEndOfDocumentAndModifySelection:"),
            (pageUp, "scrollPageUp:"), ("$" + pageUp, "pageUpAndModifySelection:"),
            (pageDown, "scrollPageDown:"), ("$" + pageDown, "pageDownAndModifySelection:"),
            ("^a", "moveToBeginningOfParagraph:"), ("^e", "moveToEndOfParagraph:"), ("^f", "moveForward:"),
            ("^b", "moveBackward:"), ("^n", "moveDown:"), ("^p", "moveUp:"), ("^d", "deleteForward:"),
            ("^h", "deleteBackward:"), ("^k", "deleteToEndOfParagraph:"), ("^y", "yank:"), ("^t", "transpose:"),
            ("^l", "centerSelectionInVisibleArea:"), ("^o", "insertNewlineIgnoringFieldEditor:"),
            ("^$a", "moveToBeginningOfParagraphAndModifySelection:"), ("^$e", "moveToEndOfParagraphAndModifySelection:"),
            ("^$f", "moveForwardAndModifySelection:"), ("^$b", "moveBackwardAndModifySelection:"),
            ("^$n", "moveDownAndModifySelection:"), ("^$p", "moveUpAndModifySelection:"),
        ]
        // Arrows, which select with shift.
        for (key, plain, option, command) in [(left, "moveLeft", "moveWordLeft", "moveToLeftEndOfLine"),
                                              (right, "moveRight", "moveWordRight", "moveToRightEndOfLine"),
                                              (up, "moveUp", "moveToBeginningOfParagraph", "moveToBeginningOfDocument"),
                                              (down, "moveDown", "moveToEndOfParagraph", "moveToEndOfDocument")] {
            for (prefix, name) in [("", plain), ("~", option), ("@", command)] {
                bindings.append((prefix + key, name + ":"))
                bindings.append((prefix + "$" + key, name + "AndModifySelection:"))
            }
        }
        return bindings
    }()

    private static let table: [Key: String] = {
        var table: [Key: String] = [:]
        for (key, command) in standard {
            var modifiers: Modifiers = []
            var scalars = Substring(key).unicodeScalars[...]
            // A key of more than one character starts with its modifiers.
            while scalars.count > 1, let first = scalars.first {
                switch first {
                case "^": modifiers.insert(.control)
                case "~": modifiers.insert(.option)
                case "$": modifiers.insert(.shift)
                case "@": modifiers.insert(.command)
                default: break
                }
                scalars = scalars.dropFirst()
            }
            if let character = scalars.first { table[Key(modifiers: modifiers, character: character)] = command }
        }
        return table
    }()

    /// The selector of the command a key gives, if it gives one. `characters`
    /// are the key's characters without the modifiers applied (a control key
    /// is its letter); a letter is looked up in lower case.
    public static func command(characters: String, modifiers: Modifiers) -> String? {
        guard characters.unicodeScalars.count == 1, var character = characters.unicodeScalars.first else { return nil }
        if modifiers.contains(.control), let lower = String(character).lowercased().unicodeScalars.first { character = lower }
        return table[Key(modifiers: modifiers, character: character)]
    }

    /// The text a key types, if any: none with command or control held, and
    /// none for control characters or the function keys of the private use area.
    public static func text(characters: String, modifiers: Modifiers) -> String? {
        guard modifiers.isDisjoint(with: [.command, .control]), !characters.isEmpty,
              characters.unicodeScalars.allSatisfy({ $0.value >= 0x20 && $0.value != 0x7F && !(0xF700...0xF8FF).contains($0.value) })
        else { return nil }
        return characters
    }
}
