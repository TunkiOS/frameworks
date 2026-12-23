// Physical keys named two ways: by the USB HID usage of the Keyboard/Keypad
// page (0x07), which a platform layer reports whatever the layout, and by the
// virtual key code an NSEvent carries, which the SDK's Events.h lists as kVK_
// constants. The usages are those of the USB HID Usage Tables.

/// Maps HID keyboard usages to virtual key codes, and says what kind of key each is.
public enum HIDKeyMap {
    /// What a key does, as far as an event needs to know.
    public enum Role: Equatable, Sendable {
        /// A key that types a character of the layout.
        case text
        /// A key that types a fixed control character: return, tab, escape, delete.
        case control(String)
        /// A key with no text of its own, whose events carry a character from the function-key range.
        case function(UInt16)
        /// A key on the numeric keypad that types the text.
        case keypad(String)
        /// A modifier key; its events are flag changes.
        case modifier(UInt)
        /// Caps lock, which toggles its flag.
        case capsLock
        /// A key that makes no events of its own here, such as volume.
        case other
    }

    /// The virtual key code of a usage, or nil for a usage the Mac has no key for.
    public static func virtualKey(forUsage usage: UInt32) -> UInt16? { usages[usage] }

    /// The usage of a virtual key code, or nil if no usage maps to it.
    public static func usage(forVirtualKey code: UInt16) -> UInt32? { virtualKeys[code] }

    /// What kind of key the virtual key code names.
    public static func role(ofVirtualKey code: UInt16) -> Role {
        if let flag = modifierFlags[code] { return .modifier(flag) }
        if code == capsLock { return .capsLock }
        if let character = functionCharacters[code] { return .function(character) }
        if let text = controlCharacters[code] { return .control(text) }
        if let text = keypadCharacters[code] { return .keypad(text) }
        if KeyboardLayout.characters(keyCode: code, modifiers: []) != nil { return .text }
        return .other
    }

    /// What the key types with the modifiers (NSEvent.ModifierFlags' raw value), as an event's characters; nil for a
    /// key with no characters, such as a modifier.
    public static func characters(ofVirtualKey code: UInt16, modifiers: UInt) -> String? {
        switch role(ofVirtualKey: code) {
        case .function(let character): return Unicode.Scalar(character).map { String(Character($0)) }
        case .control(let text), .keypad(let text): return text
        case .text:
            var layout: KeyboardLayout.Modifiers = []
            if modifiers & KeyModifier.shift != 0 { layout.insert(.shift) }
            if modifiers & KeyModifier.option != 0 { layout.insert(.option) }
            if modifiers & KeyModifier.control != 0 { layout.insert(.control) }
            if modifiers & KeyModifier.capsLock != 0 { layout.insert(.capsLock) }
            return KeyboardLayout.characters(keyCode: code, modifiers: layout)
        case .modifier, .capsLock, .other: return nil
        }
    }

    /// The flags an event of the key carries for the kind of key: the numeric pad's for keypad keys, the function
    /// flag for keys that type a function-key character, as NSEvent.h describes the two flags.
    public static func keyFlags(ofVirtualKey code: UInt16) -> UInt {
        var flags: UInt = 0
        if keypadKeys.contains(code) { flags |= KeyModifier.numericPad }
        if functionCharacters[code] != nil { flags |= KeyModifier.function }
        return flags
    }

    /// The modifier flag (NSEvent.ModifierFlags' raw value) of a modifier key, or nil.
    public static func modifierFlag(ofVirtualKey code: UInt16) -> UInt? { modifierFlags[code] }

    /// The virtual key code of caps lock.
    public static let capsLock: UInt16 = 0x39

    // Letters a–z are usages 0x04–0x1D; digits 1–9 then 0 are 0x1E–0x27.
    private static let letters: [UInt16] = [0x00, 0x0B, 0x08, 0x02, 0x0E, 0x03, 0x05, 0x04, 0x22, 0x26, 0x28, 0x25, 0x2E,
                                            0x2D, 0x1F, 0x23, 0x0C, 0x0F, 0x01, 0x11, 0x20, 0x09, 0x0D, 0x07, 0x10, 0x06]
    private static let digits: [UInt16] = [0x12, 0x13, 0x14, 0x15, 0x17, 0x16, 0x1A, 0x1C, 0x19, 0x1D]
    // F1–F12 are usages 0x3A–0x45, F13–F24 are 0x68–0x73; the Mac has keys to F20.
    private static let functionRow: [UInt16] = [0x7A, 0x78, 0x63, 0x76, 0x60, 0x61, 0x62, 0x64, 0x65, 0x6D, 0x67, 0x6F,
                                                0x69, 0x6B, 0x71, 0x6A, 0x40, 0x4F, 0x50, 0x5A]
    // Keypad 1–9 then 0 are usages 0x59–0x62.
    private static let keypadDigits: [UInt16] = [0x53, 0x54, 0x55, 0x56, 0x57, 0x58, 0x59, 0x5B, 0x5C, 0x52]

    private static let usages: [UInt32: UInt16] = {
        var map: [UInt32: UInt16] = [:]
        for (index, code) in letters.enumerated() { map[0x04 + UInt32(index)] = code }
        for (index, code) in digits.enumerated() { map[0x1E + UInt32(index)] = code }
        for (index, code) in functionRow.enumerated() { map[(index < 12 ? 0x3A : 0x68 - 12) + UInt32(index)] = code }
        for (index, code) in keypadDigits.enumerated() { map[0x59 + UInt32(index)] = code }
        let others: [UInt32: UInt16] = [
            0x28: 0x24, 0x29: 0x35, 0x2A: 0x33, 0x2B: 0x30, 0x2C: 0x31, 0x2D: 0x1B, 0x2E: 0x18, 0x2F: 0x21,
            0x30: 0x1E, 0x31: 0x2A, 0x32: 0x2A, 0x33: 0x29, 0x34: 0x27, 0x35: 0x32, 0x36: 0x2B, 0x37: 0x2F,
            0x38: 0x2C, 0x39: 0x39,
            // Insert is where the Mac has help; the application key opens the contextual menu.
            0x49: 0x72, 0x4A: 0x73, 0x4B: 0x74, 0x4C: 0x75, 0x4D: 0x77, 0x4E: 0x79,
            0x4F: 0x7C, 0x50: 0x7B, 0x51: 0x7D, 0x52: 0x7E,
            0x53: 0x47, 0x54: 0x4B, 0x55: 0x43, 0x56: 0x4E, 0x57: 0x45, 0x58: 0x4C, 0x63: 0x41, 0x67: 0x51,
            0x64: 0x0A, 0x65: 0x6E, 0x75: 0x72, 0x7F: 0x4A, 0x80: 0x48, 0x81: 0x49,
            0x85: 0x5F, 0x87: 0x5E, 0x89: 0x5D, 0x90: 0x68, 0x91: 0x66,
            0xE0: 0x3B, 0xE1: 0x38, 0xE2: 0x3A, 0xE3: 0x37, 0xE4: 0x3E, 0xE5: 0x3C, 0xE6: 0x3D, 0xE7: 0x36,
        ]
        map.merge(others) { first, _ in first }
        return map
    }()

    private static let virtualKeys: [UInt16: UInt32] = {
        var map: [UInt16: UInt32] = [:]
        // Where two usages share a key (backslash and the ISO hash key, insert and help), the lower usage names it.
        for (usage, code) in usages.sorted(by: { $0.key < $1.key }) where map[code] == nil { map[code] = usage }
        return map
    }()

    private static let modifierFlags: [UInt16: UInt] = [
        0x38: KeyModifier.shift, 0x3C: KeyModifier.shift, 0x3B: KeyModifier.control, 0x3E: KeyModifier.control,
        0x3A: KeyModifier.option, 0x3D: KeyModifier.option, 0x37: KeyModifier.command, 0x36: KeyModifier.command,
        0x3F: KeyModifier.function,
    ]

    private static let controlCharacters: [UInt16: String] = [
        0x24: "\r", 0x30: "\t", 0x35: "\u{1B}", 0x33: "\u{7F}", 0x4C: "\u{3}",
    ]

    private static let keypadKeys: Set<UInt16> = Set(keypadDigits + [0x41, 0x43, 0x45, 0x47, 0x4B, 0x4C, 0x4E, 0x51, 0x5F])

    private static let keypadCharacters: [UInt16: String] = {
        var map: [UInt16: String] = [0x41: ".", 0x43: "*", 0x45: "+", 0x4B: "/", 0x4E: "-", 0x51: "=", 0x5F: ","]
        for (index, code) in keypadDigits.enumerated() { map[code] = String((index + 1) % 10) }
        return map
    }()

    /// The function-key characters NSEvent.h declares, for the keys that have one.
    private static let functionCharacters: [UInt16: UInt16] = {
        var map: [UInt16: UInt16] = [0x7E: 0xF700, 0x7D: 0xF701, 0x7B: 0xF702, 0x7C: 0xF703,
                                     0x72: 0xF746, 0x75: 0xF728, 0x73: 0xF729, 0x77: 0xF72B, 0x74: 0xF72C, 0x79: 0xF72D,
                                     0x6E: 0xF735, 0x47: 0xF739]
        for (index, code) in functionRow.enumerated() { map[code] = 0xF704 + UInt16(index) }
        return map
    }()
}
