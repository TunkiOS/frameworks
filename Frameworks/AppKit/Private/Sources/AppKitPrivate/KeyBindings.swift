// Key events as text and editing commands, as the Mac's standard key
// bindings make them: printable characters are text to insert, editing keys
// are the selectors of commands. The table is written as the bindings
// dictionary writes keys: a key's character after @ for command, ~ for
// option, ^ for control and $ for shift. A letter typed with shift is its
// capital, without $.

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

    /// A key and the modifiers held with it.
    public struct Key: Hashable, Sendable {
        public var modifiers: Modifiers
        public var character: Unicode.Scalar

        public init(modifiers: Modifiers, character: Unicode.Scalar) {
            self.modifiers = modifiers
            self.character = character
        }

        /// A key as a bindings dictionary writes it: its modifiers' signs, then its character.
        public init?(_ text: String) {
            modifiers = []
            var scalars = text.unicodeScalars[...]
            // The last character is the key, even when it is a sign.
            while scalars.count > 1, let first = scalars.first {
                switch first {
                case "^": modifiers.insert(.control)
                case "~": modifiers.insert(.option)
                case "$": modifiers.insert(.shift)
                case "@": modifiers.insert(.command)
                default: return nil
                }
                scalars = scalars.dropFirst()
            }
            guard let character = scalars.first else { return nil }
            self.character = character
        }
    }

    /// The command that does nothing, which keys without a use are bound to.
    public static let noCommand = "noop:"

    /// The bindings, from a key as the bindings dictionary writes it to the
    /// selectors of its commands, run in order.
    /// QUIRK: the keys, and a no-operation command for every function key
    /// without a use, are those of the system's binding dictionary; observed
    /// on macOS 27.0 through NSKeyBindingManager's dictionary, pinned by
    /// PrivateClassTests.
    public static let standard: [String: [String]] = {
        let (up, down, left, right) = ("\u{F700}", "\u{F701}", "\u{F702}", "\u{F703}")
        let (forwardDelete, home, end, pageUp, pageDown) = ("\u{F728}", "\u{F729}", "\u{F72B}", "\u{F72C}", "\u{F72D}")
        let delete = "\u{7F}"
        var bindings: [String: [String]] = [:]
        // Function keys do nothing, alone or with option, unless bound below.
        for value in 0xF704...0xF747 {
            guard let key = Unicode.Scalar(value).map(String.init) else { continue }
            bindings[key] = [noCommand]
            bindings["~" + key] = [noCommand]
        }
        func bind(_ entries: KeyValuePairs<String, String>) {
            for (key, command) in entries { bindings[key] = [command + ":"] }
        }
        for enter in ["\u{3}", "\n", "\r"] {
            bind([enter: "insertNewline", "~" + enter: "insertNewlineIgnoringFieldEditor", "^" + enter: "insertLineBreak"])
        }
        bind(["\t": "insertTab", "~\t": "insertTabIgnoringFieldEditor", "^\t": "selectNextKeyView",
              "\u{19}": "insertBacktab", "^\u{19}": "selectPreviousKeyView",
              "\u{1B}": "cancelOperation", "~\u{1B}": "complete", "@.": "cancelOperation", "\u{F708}": "complete",
              "@ ": "noop", "^ ": "noop"])
        bind(["\u{8}": "deleteBackward", "~\u{8}": "deleteWordBackward",
              delete: "deleteBackward", "~" + delete: "deleteWordBackward", "@" + delete: "deleteToBeginningOfLine",
              "^" + delete: "deleteBackwardByDecomposingPreviousCharacter", "~^" + delete: "deleteWordBackward",
              forwardDelete: "deleteForward", "~" + forwardDelete: "deleteWordForward", "\u{F739}": "delete"])
        bind([home: "scrollToBeginningOfDocument", "$" + home: "moveToBeginningOfDocumentAndModifySelection",
              end: "scrollToEndOfDocument", "$" + end: "moveToEndOfDocumentAndModifySelection",
              pageUp: "scrollPageUp", "~" + pageUp: "pageUp", "$" + pageUp: "pageUpAndModifySelection",
              pageDown: "scrollPageDown", "~" + pageDown: "pageDown", "$" + pageDown: "pageDownAndModifySelection"])
        bind(["^\"": "insertDoubleQuoteIgnoringSubstitution", "^'": "insertSingleQuoteIgnoringSubstitution", "^/": "insertRightToLeftSlash",
              "^d": "deleteForward", "^h": "deleteBackward", "^k": "deleteToEndOfParagraph", "^y": "yank", "^t": "transpose",
              "^l": "centerSelectionInVisibleArea"])
        // Letters that move, which select when capital.
        for (key, name) in [("^a", "moveToBeginningOfParagraph"), ("^b", "moveBackward"), ("^e", "moveToEndOfParagraph"), ("^f", "moveForward"),
                            ("^n", "moveDown"), ("^p", "moveUp"), ("^v", "pageDown"), ("~^b", "moveWordBackward"), ("~^f", "moveWordForward")] {
            bind([key: name, key.uppercased(): name + "AndModifySelection"])
        }
        // Arrows, which select with shift.
        for (key, name) in [(up, "moveUp"), (down, "moveDown"), (left, "moveLeft"), (right, "moveRight"),
                            ("~" + left, "moveWordLeft"), ("~" + right, "moveWordRight"),
                            ("@" + up, "moveToBeginningOfDocument"), ("@" + down, "moveToEndOfDocument"),
                            ("@" + left, "moveToLeftEndOfLine"), ("@" + right, "moveToRightEndOfLine"),
                            ("^" + left, "moveToLeftEndOfLine"), ("^" + right, "moveToRightEndOfLine")] {
            bind([key: name, key.dropLast() + "$" + key.suffix(1): name + "AndModifySelection"])
        }
        bind(["~$" + up: "moveParagraphBackwardAndModifySelection", "~$" + down: "moveParagraphForwardAndModifySelection",
              "^" + up: "scrollPageUp", "^" + down: "scrollPageDown"])
        for (arrow, direction) in [(down, "Natural"), (left, "RightToLeft"), (right, "LeftToRight")] {
            bind(["@^" + arrow: "makeBaseWritingDirection" + direction, "@~^" + arrow: "makeTextWritingDirection" + direction])
        }
        // Keys that run two commands.
        bindings["^o"] = ["insertNewlineIgnoringFieldEditor:", "moveBackward:"]
        bindings["~" + up] = ["moveBackward:", "moveToBeginningOfParagraph:"]
        bindings["~" + down] = ["moveForward:", "moveToEndOfParagraph:"]
        return bindings
    }()

    private static let table: [Key: [String]] = {
        var table: [Key: [String]] = [:]
        for (key, commands) in standard { if let key = Key(key) { table[key] = commands } }
        return table
    }()

    /// The keys to look an event up by, best first. `characters` are the
    /// key's without the modifiers but shift: a letter is capital with
    /// shift, and also looked up as the small letter, and a function key has
    /// the shift sign, and is also looked up without it.
    public static func lookups(characters: String, modifiers: Modifiers) -> [Key] {
        guard characters.unicodeScalars.count == 1, let character = characters.unicodeScalars.first else { return [] }
        let plain = modifiers.subtracting(.shift)
        let lower = String(character).lowercased().unicodeScalars.first ?? character
        let upper = String(character).uppercased().unicodeScalars.first ?? character
        guard modifiers.contains(.shift) else {
            // Without shift a capital is caps lock's.
            return [Key(modifiers: plain, character: lower)]
        }
        // Shift and tab is the back tab character, whatever the event says.
        if character == "\t" { return [Key(modifiers: plain, character: "\u{19}")] }
        var keys = [Key(modifiers: modifiers, character: character), Key(modifiers: plain, character: upper)]
        if lower != upper { keys.append(Key(modifiers: plain, character: lower)) }
        return keys
    }

    /// The selectors of the commands a key gives, in order, or none.
    public static func commands(characters: String, modifiers: Modifiers) -> [String] {
        lookups(characters: characters, modifiers: modifiers).lazy.compactMap { table[$0] }.first ?? []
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
