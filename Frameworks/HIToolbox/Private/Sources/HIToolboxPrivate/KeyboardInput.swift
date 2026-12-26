import GraphiteCore
import GraphiteEvents

/// The low-memory keyboard settings, the system's until a program sets its
/// own. They are only kept: no key repeats by them.
public struct KeyboardSettings: Sendable {
    public var keyThreshold = KeyboardInput.keyThreshold
    public var keyRepeatThreshold = KeyboardInput.keyRepeatThreshold
    /// The keyboard types a program set, over the hardware's.
    public var keyboardType: UInt8?
    public var lastKeyboardType: UInt8?
    /// LMSetWordRedraw's value.
    public var wordRedraw: UInt8 = 0

    public init() {}
}

/// Keyboard facts the Event Manager answers: the physical layout of a
/// keyboard type, the default keyboard and repeat thresholds, which events
/// ask to cancel, and which key a command-key equivalent names.
public enum KeyboardInput {

    /// kKeyboardANSI, kKeyboardISO, kKeyboardJIS and kKeyboardUnknown.
    public static let ansi: GraphiteCore.FourCharCode = "ANSI"
    public static let iso: GraphiteCore.FourCharCode = "ISO "
    public static let jis: GraphiteCore.FourCharCode = "JIS "
    public static let unknown: GraphiteCore.FourCharCode = "????"

    // QUIRK: the physical layout of each keyboard type 0 to 207, one letter
    // each (A ANSI, I ISO, J JIS, ? unknown); every other type, negative ones
    // included, is unknown. Observed with KBGetLayoutType for -1 to 259 on
    // macOS 27.0.1, pinned by keyboardLayoutTypes in KeyboardInputTests.
    private static let layouts = Array(
        "?AAAIIAIAI??AI??AIJ?IJJJAIJAAIJ"
        + String(repeating: "AIJ", count: 54)
        + "AJAIJAIJJAIAIJJ"
    )

    /// The physical layout of a keyboard type.
    public static func layoutType(keyboardType: Int16) -> GraphiteCore.FourCharCode {
        guard keyboardType >= 0, Int(keyboardType) < layouts.count else { return unknown }
        switch layouts[Int(keyboardType)] {
        case "A": return ansi
        case "I": return iso
        case "J": return jis
        default: return unknown
        }
    }

    /// The keyboard type reported where no keyboard can be asked: an ANSI
    /// one, which is what the U.S. layout keys are typed with.
    public static let defaultKeyboardType: UInt8 = 40

    // QUIRK: 30 ticks before a key repeats and 5 between repeats, with the
    // system's default keyboard settings; observed with LMGetKeyThresh and
    // LMGetKeyRepThresh on macOS 27.0.1, pinned by keyRepeatThresholds.
    /// Ticks a key is held before it repeats.
    public static let keyThreshold: Int16 = 30
    /// Ticks between repeats.
    public static let keyRepeatThreshold: Int16 = 5

    /// What the low-memory calls read, and the 32-bit ones set.
    nonisolated(unsafe) public static var settings = KeyboardSettings()

    // Modifier bits of an event record and of kEventParamKeyModifiers.
    public static let commandKey: UInt32 = 0x0100
    public static let shiftKey: UInt32 = 0x0200
    public static let capsLock: UInt32 = 0x0400
    public static let optionKey: UInt32 = 0x0800

    /// The MacRoman character a key types on the U.S. layout, with shift
    /// and caps lock as given. Nil for a key with no character, and with
    /// option held: the layout here has no option characters, and none of
    /// them is the plain character the key types.
    public static func character(keyCode: UInt32, modifiers: UInt32, shifted: Bool) -> UInt8? {
        guard modifiers & optionKey == 0, keyCode < 0x80 else { return nil }
        var state: UInt32 = shifted ? 0x02 : 0
        if modifiers & capsLock != 0 { state |= 0x04 }
        let text = KeyboardLayout.us.translate(keyCode: UInt16(keyCode), modifiers: state)
        guard let first = text.first else { return nil }
        return MacRoman.encode(String(first))?.first
    }

    /// Whether a keyboard event asks to cancel: escape pressed or repeating,
    /// whatever the modifiers, or command with the key that types a period.
    ///
    /// QUIRK: only the key code and modifiers parameters count, not the
    /// characters, and a key up never cancels; observed with
    /// IsUserCancelEventRef on macOS 27.0.1, pinned by userCancelEvents.
    public static func isUserCancel(_ event: CarbonEvent) -> Bool {
        guard event.type.eventClass == "keyb", event.type.kind == 1 || event.type.kind == 2,
              let keyCode = UserInputRecord.unsigned(event, "kcod") else { return false }
        if keyCode == 0x35 { return true }
        let modifiers = UserInputRecord.unsigned(event, "kmod") ?? 0
        guard modifiers & commandKey != 0 else { return false }
        return character(keyCode: keyCode, modifiers: modifiers, shifted: modifiers & shiftKey != 0) == UInt8(ascii: ".")
    }

    /// Whether the key of a classic key event record's message types
    /// `test` (its low byte, compared as MacRoman), with or without shift.
    ///
    /// QUIRK: the message's character code and the event's kind are not
    /// looked at, and neither is the command key; observed with IsCmdChar on
    /// macOS 27.0.1, pinned by commandCharacters.
    public static func isCommandCharacter(message: UInt32, modifiers: UInt16, test: Int16) -> Bool {
        let keyCode = (message >> 8) & 0xFF
        let wanted = UInt8(truncatingIfNeeded: test)
        return [false, true].contains { character(keyCode: keyCode, modifiers: UInt32(modifiers), shifted: $0) == wanted }
    }

    /// The classic event kind (keyDown 3, keyUp 4, autoKey 5) a Carbon
    /// keyboard event stands for when a classic mask selects events.
    ///
    /// QUIRK: mouse events and modifier changes match no classic mask;
    /// observed with FlushEvents on macOS 27.0.1, pinned by classicMasks.
    public static func classicKind(_ type: EventType) -> UInt16? {
        guard type.eventClass == "keyb" else { return nil }
        switch type.kind {
        case 1: return 3
        case 2: return 5
        case 3: return 4
        default: return nil
        }
    }

    /// Whether a classic event mask selects a Carbon event.
    public static func classicMask(_ mask: UInt16, matches type: EventType) -> Bool {
        guard let kind = classicKind(type) else { return false }
        return mask & (UInt16(1) << kind) != 0
    }
}
