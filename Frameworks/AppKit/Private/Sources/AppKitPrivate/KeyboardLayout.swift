/// The U.S. keyboard layout: what each key types with shift, option and control,
/// by the virtual key codes of the ANSI keyboard.
public enum KeyboardLayout {
    /// The modifier keys that change what a key types.
    public struct Modifiers: OptionSet, Sendable {
        /// The bits of the set.
        public let rawValue: Int
        /// A set from its bits.
        public init(rawValue: Int) { self.rawValue = rawValue }
        /// The shift key.
        public static let shift = Modifiers(rawValue: 1)
        /// The option key.
        public static let option = Modifiers(rawValue: 2)
        /// The control key.
        public static let control = Modifiers(rawValue: 4)
        /// The caps lock key.
        public static let capsLock = Modifiers(rawValue: 8)
    }

    /// Per key code: plain, shifted, with option, with shift and option.
    private static let keys: [UInt16: (String, String, String, String)] = [
        0: ("a", "A", "å", "Å"), 1: ("s", "S", "ß", "Í"), 2: ("d", "D", "∂", "Î"), 3: ("f", "F", "ƒ", "Ï"),
        4: ("h", "H", "˙", "Ó"), 5: ("g", "G", "©", "˝"), 6: ("z", "Z", "Ω", "¸"), 7: ("x", "X", "≈", "˛"),
        8: ("c", "C", "ç", "Ç"), 9: ("v", "V", "√", "◊"), 11: ("b", "B", "∫", "ı"), 12: ("q", "Q", "œ", "Œ"),
        13: ("w", "W", "∑", "„"), 14: ("e", "E", "´", "´"), 15: ("r", "R", "®", "‰"), 16: ("y", "Y", "¥", "Á"),
        17: ("t", "T", "†", "ˇ"), 18: ("1", "!", "¡", "⁄"), 19: ("2", "@", "™", "€"), 20: ("3", "#", "£", "‹"),
        21: ("4", "$", "¢", "›"), 22: ("6", "^", "§", "ﬂ"), 23: ("5", "%", "∞", "ﬁ"), 24: ("=", "+", "≠", "±"),
        25: ("9", "(", "ª", "·"), 26: ("7", "&", "¶", "‡"), 27: ("-", "_", "–", "—"), 28: ("8", "*", "•", "°"),
        29: ("0", ")", "º", "‚"), 30: ("]", "}", "‘", "’"), 31: ("o", "O", "ø", "Ø"), 32: ("u", "U", "¨", "¨"),
        33: ("[", "{", "“", "”"), 34: ("i", "I", "ˆ", "ˆ"), 35: ("p", "P", "π", "∏"), 36: ("\r", "\r", "\r", "\r"),
        37: ("l", "L", "¬", "Ò"), 38: ("j", "J", "∆", "Ô"), 39: ("'", "\"", "æ", "Æ"), 40: ("k", "K", "˚", "\u{F8FF}"),
        41: (";", ":", "…", "Ú"), 42: ("\\", "|", "«", "»"), 43: (",", "<", "≤", "¯"), 44: ("/", "?", "÷", "¿"),
        45: ("n", "N", "˜", "˜"), 46: ("m", "M", "µ", "Â"), 47: (".", ">", "≥", "˘"), 48: ("\t", "\u{19}", "\t", "\u{19}"),
        49: (" ", " ", "\u{A0}", "\u{A0}"), 50: ("`", "~", "`", "`"), 51: ("\u{7F}", "\u{7F}", "\u{7F}", "\u{7F}"),
        53: ("\u{1B}", "\u{1B}", "\u{1B}", "\u{1B}"),
    ]

    /// What the key types with the modifiers, or nil if the layout does not have the key.
    public static func characters(keyCode: UInt16, modifiers: Modifiers) -> String? {
        guard let key = keys[keyCode] else { return nil }
        let shift = modifiers.contains(.shift)
        var text: String
        switch (shift, modifiers.contains(.option)) {
        case (false, false): text = key.0
        case (true, false): text = key.1
        case (false, true): text = key.2
        case (true, true): text = key.3
        }
        if modifiers.contains(.capsLock), !shift, text.count == 1, text.lowercased() == text { text = text.uppercased() }
        if modifiers.contains(.control), let control = controlCharacter(key.0) { return control }
        return text
    }

    /// The control character a letter or bracket key types with control held.
    private static func controlCharacter(_ plain: String) -> String? {
        guard let scalar = plain.unicodeScalars.first, plain.unicodeScalars.count == 1 else { return nil }
        switch scalar.value {
        case 0x61...0x7A: return String(Unicode.Scalar(UInt8(scalar.value - 0x60)))
        case 0x5B, 0x5C, 0x5D: return String(Unicode.Scalar(UInt8(scalar.value - 0x40)))
        default: return nil
        }
    }
}
