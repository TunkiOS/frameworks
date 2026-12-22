import Foundation
import GraphiteCore
import GraphiteEvents

/// The fields of a Core Graphics input event that a Carbon event is made
/// from, read by the caller so this conversion builds without Core Graphics.
public struct InputEventFields: Sendable {
    /// The event type (CGEventType).
    public var type: UInt32
    /// The timestamp in nanoseconds.
    public var timestamp: UInt64
    /// The modifier flags (CGEventFlags).
    public var flags: UInt64
    /// The location, in global coordinates.
    public var location: (x: Double, y: Double)
    public var keyCode: UInt32
    public var autorepeat: Bool
    public var keyboardType: UInt32
    /// The characters the key typed, in UTF-16.
    public var characters: [UInt16]
    /// The mouse button number: 0 primary, 1 secondary, 2 and up others.
    public var buttonNumber: UInt32
    public var clickCount: UInt32
    public var delta: (x: Double, y: Double)
    /// Line deltas of the vertical (1) and horizontal (2) scroll axes.
    public var scroll: (vertical: Int32, horizontal: Int32)
    /// Whether the scroll is continuous (in pixels) rather than in lines.
    public var continuousScroll: Bool

    public init(type: UInt32, timestamp: UInt64 = 0, flags: UInt64 = 0, location: (x: Double, y: Double) = (0, 0),
                keyCode: UInt32 = 0, autorepeat: Bool = false, keyboardType: UInt32 = 0, characters: [UInt16] = [],
                buttonNumber: UInt32 = 0, clickCount: UInt32 = 0, delta: (x: Double, y: Double) = (0, 0),
                scroll: (vertical: Int32, horizontal: Int32) = (0, 0), continuousScroll: Bool = false) {
        self.type = type
        self.timestamp = timestamp
        self.flags = flags
        self.location = location
        self.keyCode = keyCode
        self.autorepeat = autorepeat
        self.keyboardType = keyboardType
        self.characters = characters
        self.buttonNumber = buttonNumber
        self.clickCount = clickCount
        self.delta = delta
        self.scroll = scroll
        self.continuousScroll = continuousScroll
    }
}

/// Makes Carbon events of Core Graphics input events.
///
/// QUIRK: every event type converts. Mouse, keyboard, scroll, tablet,
/// gesture and application activation types get their Carbon class and kind;
/// any other type becomes class 'cgs ' with the type as its kind. Observed
/// with CreateEventWithCGEvent for types 0 to 33 and 0xFFFF on macOS 27.0.1,
/// pinned by inputEventTypes in InputEventConversionTests.
public enum InputEventConversion {

    /// The Carbon class and kind of an input event.
    public static func type(of fields: InputEventFields) -> EventType {
        switch fields.type {
        case 1, 3, 25: return EventType(eventClass: "mous", kind: 1)
        case 2, 4, 26: return EventType(eventClass: "mous", kind: 2)
        case 5: return EventType(eventClass: "mous", kind: 5)
        case 6, 7, 27: return EventType(eventClass: "mous", kind: 6)
        case 8, 9: return EventType(eventClass: "mous", kind: fields.type)
        case 10: return EventType(eventClass: "keyb", kind: fields.autorepeat ? 2 : 1)
        case 11: return EventType(eventClass: "keyb", kind: 3)
        case 12: return EventType(eventClass: "keyb", kind: 4)
        case 19: return EventType(eventClass: "appl", kind: 2)
        case 20: return EventType(eventClass: "appl", kind: 1)
        case 22: return EventType(eventClass: "mous", kind: fields.continuousScroll ? 11 : 10)
        case 23: return EventType(eventClass: "tblt", kind: 1)
        case 24: return EventType(eventClass: "tblt", kind: 2)
        case 29: return EventType(eventClass: "gest", kind: 3)
        default: return EventType(eventClass: "cgs ", kind: fields.type)
        }
    }

    /// Carbon key modifiers of Core Graphics flags: caps lock, shift,
    /// control, option, command, the numeric pad and the function key. The
    /// flags that tell the left keys from the right ones are not carried.
    public static func modifiers(flags: UInt64) -> UInt32 {
        let pairs: [(UInt64, UInt32)] = [
            (0x0001_0000, 0x0400), (0x0002_0000, 0x0200), (0x0004_0000, 0x1000), (0x0008_0000, 0x0800),
            (0x0010_0000, 0x0100), (0x0020_0000, 0x1_0000), (0x0080_0000, 0x2_0000),
        ]
        return pairs.reduce(0) { flags & $1.0 != 0 ? $0 | $1.1 : $0 }
    }

    /// The Carbon event, with the parameters its kind carries.
    public static func event(_ fields: InputEventFields, attributes: UInt32) -> CarbonEvent {
        let type = type(of: fields)
        var event = CarbonEvent(type: type, time: Double(fields.timestamp) / 1_000_000_000, attributes: attributes)
        let modifiers = bytes(Self.modifiers(flags: fields.flags))
        let location = bytes(fields.location.x) + bytes(fields.location.y)
        switch (type.eventClass, type.kind) {
        case ("keyb", _):
            event.setParameter("kcod", type: "magn", bytes: bytes(fields.keyCode))
            let character = fields.characters.first.flatMap { Unicode.Scalar($0) }
                .flatMap { MacRoman.encode(String(Character($0)))?.first } ?? 0
            event.setParameter("kchr", type: "TEXT", bytes: [character])
            event.setParameter("kmod", type: "magn", bytes: modifiers)
            if type.kind != 4 {
                event.setParameter("kbdt", type: "magn", bytes: bytes(fields.keyboardType))
            }
            if !fields.characters.isEmpty {
                event.setParameter("kuni", type: "utxt", bytes: fields.characters.flatMap { bytes($0) })
            }
        case ("mous", let kind):
            event.setParameter("kmod", type: "magn", bytes: modifiers)
            event.setParameter("mloc", type: "hipt", bytes: location)
            if [1, 2, 6].contains(kind) {
                event.setParameter("ccnt", type: "magn", bytes: bytes(fields.clickCount))
                event.setParameter("mbtn", type: "mbtn", bytes: bytes(UInt16(truncatingIfNeeded: fields.buttonNumber + 1)))
                let pressed: UInt32 = kind == 2 || fields.buttonNumber >= 32 ? 0 : 1 << fields.buttonNumber
                event.setParameter("chor", type: "magn", bytes: bytes(pressed))
            }
            if kind == 5 || kind == 6 {
                event.setParameter("mdta", type: "hipt", bytes: bytes(fields.delta.x) + bytes(fields.delta.y))
            }
            if kind == 10 {
                let vertical = fields.scroll.vertical != 0 || fields.scroll.horizontal == 0
                event.setParameter("mwdl", type: "long", bytes: bytes(vertical ? fields.scroll.vertical : fields.scroll.horizontal))
                event.setParameter("mwax", type: "mwax", bytes: bytes(UInt16(vertical ? 1 : 0)))
            }
        case ("gest", _):
            event.setParameter("kmod", type: "magn", bytes: modifiers)
            event.setParameter("mloc", type: "hipt", bytes: location)
        default:
            break
        }
        return event
    }

    private static func bytes<T>(_ value: T) -> [UInt8] { withUnsafeBytes(of: value) { Array($0) } }
}

/// The Core Graphics event each Carbon event was made from. Copies of an
/// event keep it; an event made with another class and kind does not.
public final class InputEventAttachments: @unchecked Sendable {
    public static let shared = InputEventAttachments()

    private let lock = NSLock()
    private var attached: [ObjectIdentifier: AnyObject] = [:]

    public init() {}

    public func attach(_ object: AnyObject, to event: EventReference) {
        lock.lock()
        defer { lock.unlock() }
        attached[ObjectIdentifier(event)] = object
    }

    public func object(of event: EventReference) -> AnyObject? {
        lock.lock()
        defer { lock.unlock() }
        return attached[ObjectIdentifier(event)]
    }

    /// Drops the attachment when the event's last owner releases it.
    public func detach(_ event: EventReference) {
        lock.lock()
        defer { lock.unlock() }
        attached.removeValue(forKey: ObjectIdentifier(event))
    }
}
