// Turning a platform layer's input into what AppKit's events say. The
// platform reports keys by HID usage with the text they make (sometimes in a
// separate text event), pointers by phase and the buttons held, and geometry
// in points from the top left; AppKit wants key-down and key-up events with
// their characters, flag changes for modifier keys, mouse events per button
// with click counts, and geometry from the bottom left. These types hold the
// little state that takes and say which events to make; they make none.

/// The platform layer's modifier bits, and AppKit's.
public enum PlatformModifiers {
    /// The platform's bits: shift, control, alt and command, from the lowest.
    public static let shift: UInt32 = 1 << 0
    public static let control: UInt32 = 1 << 1
    public static let alt: UInt32 = 1 << 2
    public static let command: UInt32 = 1 << 3

    /// AppKit's modifier flags (NSEvent.ModifierFlags' raw value) for the platform's bits; alt is option.
    public static func appKitFlags(_ bits: UInt32) -> UInt {
        var flags: UInt = 0
        if bits & shift != 0 { flags |= KeyModifier.shift }
        if bits & control != 0 { flags |= KeyModifier.control }
        if bits & alt != 0 { flags |= KeyModifier.option }
        if bits & command != 0 { flags |= KeyModifier.command }
        return flags
    }

    /// The platform's bits for AppKit's flags; flags the platform has no bit for are dropped.
    public static func platformBits(_ flags: UInt) -> UInt32 {
        var bits: UInt32 = 0
        if flags & KeyModifier.shift != 0 { bits |= shift }
        if flags & KeyModifier.control != 0 { bits |= control }
        if flags & KeyModifier.option != 0 { bits |= alt }
        if flags & KeyModifier.command != 0 { bits |= command }
        return bits
    }
}

/// A key event to make.
public struct ComposedKey: Equatable, Sendable {
    public enum Kind: Equatable, Sendable { case keyDown, keyUp, flagsChanged }
    public var kind: Kind
    /// The virtual key code.
    public var keyCode: UInt16
    /// What the key typed; nil for a flag change.
    public var characters: String?
    /// What it types with no modifier but shift; nil for a flag change.
    public var charactersIgnoringModifiers: String?
    /// NSEvent.ModifierFlags' raw value.
    public var modifierFlags: UInt
    public var isRepeat: Bool
    /// The platform's time of the event, in seconds.
    public var timestamp: Double

    public init(kind: Kind, keyCode: UInt16, characters: String?, charactersIgnoringModifiers: String?, modifierFlags: UInt,
                isRepeat: Bool, timestamp: Double) {
        (self.kind, self.keyCode, self.characters, self.charactersIgnoringModifiers) = (kind, keyCode, characters, charactersIgnoringModifiers)
        (self.modifierFlags, self.isRepeat, self.timestamp) = (modifierFlags, isRepeat, timestamp)
    }
}

/// What the key composer asks for: a key event, or text that came with no key, for the text input system.
public enum ComposedInput: Equatable, Sendable {
    case key(ComposedKey)
    case insertText(String)
}

/// Pairs key presses with the text the platform reports for them, follows the modifier keys, and says which key
/// events to make.
///
/// A platform may send a key's text in the key event or in a text event just after it. A key down that types
/// text but came without any is held until the text comes, or until the next other input or `flush()`, when it
/// goes out with no characters, as a key that typed nothing (a dead key) does. Text with no key held goes to the
/// text input system as it is.
public struct KeyEventComposer {
    private var pending: ComposedKey?
    private var heldModifiers: [UInt16: UInt] = [:]
    private var capsLock = false
    private var typed: [UInt16: String] = [:]

    public init() {}

    /// The modifier flags from the modifier keys held and caps lock.
    public var modifierFlags: UInt {
        heldModifiers.values.reduce(capsLock ? KeyModifier.capsLock : 0) { $0 | $1 }
    }

    /// Takes a key press or release: the HID usage, the platform's modifier bits and the text it reported.
    public mutating func key(usage: UInt32, down: Bool, isRepeat: Bool, characters: String?, modifiers: UInt32, timestamp: Double) -> [ComposedInput] {
        var out = flush()
        guard let code = HIDKeyMap.virtualKey(forUsage: usage) else { return out }
        let role = HIDKeyMap.role(ofVirtualKey: code)
        switch role {
        case .modifier(let flag):
            if down { heldModifiers[code] = flag } else { heldModifiers[code] = nil }
            out.append(.key(ComposedKey(kind: .flagsChanged, keyCode: code, characters: nil, charactersIgnoringModifiers: nil,
                                        modifierFlags: modifierFlags | HIDKeyMap.keyFlags(ofVirtualKey: code), isRepeat: false, timestamp: timestamp)))
            return out
        case .capsLock:
            guard down, !isRepeat else { return out }
            capsLock.toggle()
            out.append(.key(ComposedKey(kind: .flagsChanged, keyCode: code, characters: nil, charactersIgnoringModifiers: nil,
                                        modifierFlags: modifierFlags, isRepeat: false, timestamp: timestamp)))
            return out
        case .other:
            return out
        default: break
        }
        let flags = PlatformModifiers.appKitFlags(modifiers) | modifierFlags | HIDKeyMap.keyFlags(ofVirtualKey: code)
        let plain = HIDKeyMap.characters(ofVirtualKey: code, modifiers: flags & KeyModifier.shift)
        let given = characters.flatMap { $0.isEmpty ? nil : $0 }
        if !down {
            let text = typed.removeValue(forKey: code) ?? given ?? HIDKeyMap.characters(ofVirtualKey: code, modifiers: flags) ?? ""
            out.append(.key(ComposedKey(kind: .keyUp, keyCode: code, characters: text, charactersIgnoringModifiers: plain ?? text,
                                        modifierFlags: flags, isRepeat: false, timestamp: timestamp)))
            return out
        }
        var event = ComposedKey(kind: .keyDown, keyCode: code, characters: given, charactersIgnoringModifiers: plain ?? given ?? "",
                                modifierFlags: flags, isRepeat: isRepeat, timestamp: timestamp)
        if given == nil {
            // A command or control chord, and a key with fixed text, type what the layout gives at once; a text
            // key waits for the platform's text.
            let chord = flags & (KeyModifier.command | KeyModifier.control) != 0
            if case .text = role, !chord {
                pending = event
                return out
            }
            event.characters = HIDKeyMap.characters(ofVirtualKey: code, modifiers: flags) ?? ""
        }
        typed[code] = event.characters
        out.append(.key(event))
        return out
    }

    /// Takes text the platform reported: the held key's, or text of its own.
    public mutating func text(_ text: String) -> [ComposedInput] {
        guard !text.isEmpty else { return [] }
        guard var key = pending else { return [.insertText(text)] }
        pending = nil
        key.characters = text
        typed[key.keyCode] = text
        return [.key(key)]
    }

    /// Lets a held key go with no text.
    public mutating func flush() -> [ComposedInput] {
        guard var key = pending else { return [] }
        pending = nil
        key.characters = ""
        typed[key.keyCode] = ""
        return [.key(key)]
    }

    /// Forgets the keys held, as when the window loses the focus: the platform sends no releases then. A flag
    /// change goes out if modifier keys were held.
    public mutating func releaseAll(timestamp: Double) -> [ComposedInput] {
        var out = flush()
        typed = [:]
        guard !heldModifiers.isEmpty else { return out }
        heldModifiers = [:]
        out.append(.key(ComposedKey(kind: .flagsChanged, keyCode: 0, characters: nil, charactersIgnoringModifiers: nil,
                                    modifierFlags: modifierFlags, isRepeat: false, timestamp: timestamp)))
        return out
    }
}

/// A mouse event to make.
public struct ComposedPointer: Equatable, Sendable {
    public enum Kind: Equatable, Sendable { case down, up, dragged, moved }
    public var kind: Kind
    /// The button: 0 primary, 1 secondary, 2 middle.
    public var button: Int
    public var clickCount: Int
    /// Where, in the platform's coordinates.
    public var x: Double
    public var y: Double
    /// How far the pointer moved since the last event, down and to the right positive.
    public var deltaX: Double
    public var deltaY: Double
    public var pressure: Double
    public var timestamp: Double

    public init(kind: Kind, button: Int, clickCount: Int, x: Double, y: Double, deltaX: Double, deltaY: Double, pressure: Double, timestamp: Double) {
        (self.kind, self.button, self.clickCount, self.x, self.y) = (kind, button, clickCount, x, y)
        (self.deltaX, self.deltaY, self.pressure, self.timestamp) = (deltaX, deltaY, pressure, timestamp)
    }
}

/// Follows the platform's pointer and says which mouse events to make: a press and a release for each button
/// that changed, drags while a button is held, moves otherwise. Presses of the same button within the
/// double-click interval count up, as NSEvent's clickCount does. A press or drag from a device that reports no
/// pressure has a pressure of 1, and releases and moves have none, as NSEvent's documentation says of mice.
public struct PointerComposer {
    /// The platform's phases.
    public enum Phase: Int32, Sendable { case down = 0, move = 1, up = 2, cancel = 3, hover = 4, enter = 5, leave = 6 }

    /// The platform's button bits.
    public static let primary: UInt32 = 1 << 0
    public static let secondary: UInt32 = 1 << 1
    public static let middle: UInt32 = 1 << 2

    /// The longest time between presses that still counts them together, in seconds.
    public var doubleClickInterval: Double
    private var held: UInt32 = 0
    private var last: (x: Double, y: Double)?
    private var lastPress: (button: Int, time: Double, count: Int)?

    public init(doubleClickInterval: Double = 0.5) { self.doubleClickInterval = doubleClickInterval }

    /// The buttons held, as the platform's bits.
    public var buttonsHeld: UInt32 { held }

    private static func button(ofBit bit: UInt32) -> Int { bit == primary ? 0 : bit == secondary ? 1 : 2 }

    /// Takes a pointer event; `buttons` are the buttons held after it, as the platform reports them.
    public mutating func pointer(phase: Phase, x: Double, y: Double, buttons: UInt32, pressure: Double, timestamp: Double) -> [ComposedPointer] {
        let previous = last ?? (x, y)
        last = (x, y)
        let dx = x - previous.x, dy = y - previous.y
        var now = buttons & (Self.primary | Self.secondary | Self.middle)
        switch phase {
        case .down where now & ~held == 0: now = held | Self.primary
        case .up where held & ~now == 0: now = 0
        case .cancel: now = 0
        default: break
        }
        var out: [ComposedPointer] = []
        func make(_ kind: ComposedPointer.Kind, _ button: Int, clicks: Int) {
            out.append(ComposedPointer(kind: kind, button: button, clickCount: clicks, x: x, y: y, deltaX: dx, deltaY: dy,
                                       pressure: kind == .up || kind == .moved ? 0 : pressure > 0 ? pressure : 1, timestamp: timestamp))
        }
        for bit in [Self.primary, Self.secondary, Self.middle] where held & bit != 0 && now & bit == 0 {
            let button = Self.button(ofBit: bit)
            make(.up, button, clicks: lastPress?.button == button ? lastPress!.count : 1)
        }
        for bit in [Self.primary, Self.secondary, Self.middle] where held & bit == 0 && now & bit != 0 {
            let button = Self.button(ofBit: bit)
            var count = 1
            if let press = lastPress, press.button == button, timestamp - press.time <= doubleClickInterval { count = press.count + 1 }
            lastPress = (button, timestamp, count)
            make(.down, button, clicks: count)
        }
        let changed = held != now
        held = now
        if !changed, phase == .move || phase == .hover {
            if let bit = [Self.primary, Self.secondary, Self.middle].first(where: { now & $0 != 0 }) {
                make(.dragged, Self.button(ofBit: bit), clicks: 0)
            } else {
                make(.moved, 0, clicks: 0)
            }
        }
        return out
    }
}

/// Conversions between the platform's geometry, from the top left of the main display, and AppKit's, from the
/// bottom left with the main screen's height deciding where that is.
public enum PlatformGeometry {
    /// An AppKit rectangle (x, y, width, height) for a platform rectangle.
    public static func appKitRect(x: Double, y: Double, width: Double, height: Double, mainHeight: Double) -> (x: Double, y: Double, width: Double, height: Double) {
        (x, mainHeight - y - height, width, height)
    }

    /// A platform rectangle for an AppKit one; the flip is its own inverse.
    public static func platformRect(x: Double, y: Double, width: Double, height: Double, mainHeight: Double) -> (x: Double, y: Double, width: Double, height: Double) {
        (x, mainHeight - y - height, width, height)
    }

    /// A point in a window's AppKit coordinates for one from the top left of its content.
    public static func windowPoint(x: Double, y: Double, contentHeight: Double) -> (x: Double, y: Double) {
        (x, contentHeight - y)
    }
}
