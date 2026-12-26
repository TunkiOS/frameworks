/// What a key on a keyboard gives: its usage code, its text with and without the modifier keys, and the
/// modifier keys held.
public struct KeyStroke: Equatable, Sendable {
    /// The usage code of the key, from the keyboard page of the USB HID usage tables.
    public var usage: Int
    /// The text with the modifier keys.
    public var characters: String
    /// The text without the modifier keys; an arrow or another key without text has the name key commands use.
    public var plain: String
    /// The modifier keys, as in `UIKeyModifierFlags`.
    public var modifiers: Int

    /// Makes a stroke.
    public init(usage: Int, characters: String, plain: String, modifiers: Int) {
        self.usage = usage
        self.characters = characters
        self.plain = plain
        self.modifiers = modifiers
    }

    /// Caps lock.
    public static let alphaShift = 1 << 16
    /// The shift key.
    public static let shift = 1 << 17
    /// The control key.
    public static let control = 1 << 18
    /// The option key.
    public static let alternate = 1 << 19
    /// The command key.
    public static let command = 1 << 20
    /// The keypad, which arrow keys count as part of.
    public static let numericPad = 1 << 21

    /// Usage codes the rules here name.
    enum Usage {
        static let returnKey = 0x28, escape = 0x29, delete = 0x2A, tab = 0x2B, space = 0x2C
        static let right = 0x4F, left = 0x50, down = 0x51, up = 0x52, keypadEnter = 0x58
        static let home = 0x4A, end = 0x4D
    }

    /// Whether the stroke is the one a key command names.
    ///
    /// QUIRK: letters match whatever their case, so "K" with Command is Command-K and not Shift-Command-K; caps
    /// lock and the keypad count neither in the command nor in the stroke; and a character typed with Shift, such as
    /// "{", matches without naming Shift. Observed by sending key events to a program on Mac Catalyst 27.0, pinned
    /// by keyStrokeMatches and runKeyCommandTests.
    public func matches(input: String, modifiers wanted: Int) -> Bool {
        guard !input.isEmpty else { return false }
        let ignored = KeyStroke.alphaShift | KeyStroke.numericPad
        let held = modifiers & ~ignored, wanted = wanted & ~ignored
        let input = input.lowercased(), plain = plain.lowercased()
        if input == plain { return held == wanted }
        guard held & KeyStroke.shift != 0, input == characters.lowercased() else { return false }
        return held & ~KeyStroke.shift == wanted & ~KeyStroke.shift
    }

    /// A direction an arrow key names.
    public enum Arrow: Sendable { case up, down, left, right }

    /// The direction of an arrow key.
    public var arrow: Arrow? {
        switch usage {
        case Usage.up: return .up
        case Usage.down: return .down
        case Usage.left: return .left
        case Usage.right: return .right
        default: return nil
        }
    }

    /// Whether the key is Tab.
    public var isTab: Bool { usage == Usage.tab }

    /// Whether the key is Return, or Enter on the keypad.
    public var isReturn: Bool { usage == Usage.returnKey || usage == Usage.keypadEnter }

    /// Whether the key is Space.
    public var isSpace: Bool { usage == Usage.space }

    /// Whether the key is Escape.
    public var isEscape: Bool { usage == Usage.escape }

    /// Whether the key is Home.
    public var isHome: Bool { usage == Usage.home }

    /// Whether the key is End.
    public var isEnd: Bool { usage == Usage.end }

    /// Whether no modifier key is held that would make the stroke another one.
    public var isPlain: Bool { modifiers & (KeyStroke.shift | KeyStroke.control | KeyStroke.alternate | KeyStroke.command) == 0 }

    /// What the stroke does to text.
    public enum Edit: Equatable, Sendable {
        /// Puts the text in.
        case insert(String)
        /// Deletes the character before the insertion point.
        case deleteBackward
        /// Moves the insertion point, or with Shift the end of the selection.
        case move(Arrow, by: Step, extending: Bool)
    }

    /// How far an arrow key moves the insertion point.
    public enum Step: Sendable { case character, word, line }

    /// What the stroke does to text; nil when it is not a key for text.
    ///
    /// QUIRK: Return types a line feed; Escape and strokes with Command or Control are not text, except Command
    /// with an arrow. Observed on Mac Catalyst 27.0, pinned by keyStrokeEdits and runKeyInputTests.
    public var edit: Edit? {
        if let arrow {
            guard modifiers & KeyStroke.control == 0 else { return nil }
            let step: Step = modifiers & KeyStroke.command != 0 ? .line : modifiers & KeyStroke.alternate != 0 ? .word : .character
            return .move(arrow, by: step, extending: modifiers & KeyStroke.shift != 0)
        }
        guard modifiers & (KeyStroke.command | KeyStroke.control) == 0 else { return nil }
        switch usage {
        case Usage.escape: return nil
        case Usage.returnKey, Usage.keypadEnter: return .insert("\n")
        case Usage.delete: return .deleteBackward
        default: break
        }
        let typed = characters.unicodeScalars
        // A key without text of its own, such as F1, has no characters, or one from Apple's private range.
        guard !typed.isEmpty, typed.allSatisfy({ ($0.value >= 0x20 && $0.value != 0x7F && !(0xF700...0xF8FF).contains($0.value)) || $0 == "\t" }) else { return nil }
        return .insert(characters)
    }

    /// Whether holding the key repeats what it does to text.
    ///
    /// QUIRK: a held letter types once, where a space and Delete go on; observed on Mac Catalyst 27.0 with a text
    /// view, pinned by keyRepeats and runKeyInputTests. Digits are taken to be as letters are.
    public var repeatsInText: Bool {
        guard case let .insert(text)? = edit else { return edit != nil }
        return !text.contains { $0.isLetter || $0.isNumber }
    }
}

/// When a held key does its work again.
public struct KeyRepeat: Sendable {
    /// How long a key is held before it first repeats, in seconds.
    /// QUIRK: half a second, then once each 0.085 seconds; measured with a key command and a text view on Mac
    /// Catalyst 27.0, pinned by keyRepeats.
    public static let delay = 0.5
    /// The time between repeats, in seconds.
    public static let interval = 0.085

    private var next: Double

    /// Starts counting when the key goes down.
    public init(downAt time: Double) { next = time + KeyRepeat.delay }

    /// Whether a repeat is due. Asked late, it counts the repeats missed as one, so that a program that was
    /// busy is not flooded.
    public mutating func isDue(at time: Double) -> Bool {
        // A little is allowed for, so that rounding does not lose a repeat that is just due.
        guard time >= next - 1e-6 else { return false }
        next += (((time - next) / KeyRepeat.interval + 1e-6).rounded(.down) + 1) * KeyRepeat.interval
        return true
    }
}
