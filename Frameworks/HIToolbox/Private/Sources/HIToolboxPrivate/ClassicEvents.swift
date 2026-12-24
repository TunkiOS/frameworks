// The original Event Manager over Carbon's: its event records are made
// from the main queue's mouse and keyboard events, as Mac OS X makes them,
// and the events PostEvent posts wait in GraphiteEvents' classic queue
// ahead of them. The classic event kinds and masks are the Event Manager's:
// a kind's mask is 1 shifted by the kind, and high-level events have their
// own bit.

import Foundation
import GraphiteCore
import GraphiteEvents

/// The original Event Manager's event kinds.
public enum ClassicEventKind {
    public static let null: UInt16 = 0
    public static let mouseDown: UInt16 = 1
    public static let mouseUp: UInt16 = 2
    public static let keyDown: UInt16 = 3
    public static let keyUp: UInt16 = 4
    public static let autoKey: UInt16 = 5
    public static let update: UInt16 = 6
    public static let disk: UInt16 = 7
    public static let activate: UInt16 = 8
    public static let os: UInt16 = 15
    public static let highLevel: UInt16 = 23
}

public enum ClassicEventConversion {

    /// btnState: set in a record's modifiers while the mouse button is up.
    public static let buttonUp: UInt16 = 0x80

    /// Whether a mask selects an event kind.
    public static func mask(_ mask: UInt16, selects what: UInt16) -> Bool {
        if what == ClassicEventKind.highLevel { return mask & ClassicEventQueue.highLevelEventMask != 0 }
        return what < 16 && mask & (1 << what) != 0
    }

    /// The record kind a Carbon event becomes, or nil for one that
    /// becomes none: mouse-down and mouse-up; key down, repeat and up;
    /// mouse movement as an operating-system event; a window's update,
    /// activation and deactivation; the application's activation.
    public static func kind(of type: EventType) -> UInt16? {
        switch (type.eventClass, type.kind) {
        case ("mous", 1): return ClassicEventKind.mouseDown
        case ("mous", 2): return ClassicEventKind.mouseUp
        case ("mous", 5), ("mous", 6): return ClassicEventKind.os
        case ("keyb", 1): return ClassicEventKind.keyDown
        case ("keyb", 2): return ClassicEventKind.autoKey
        case ("keyb", 3): return ClassicEventKind.keyUp
        case ("wind", 1): return ClassicEventKind.update
        case ("wind", 5), ("wind", 6): return ClassicEventKind.activate
        case ("appl", 1), ("appl", 2): return ClassicEventKind.os
        default: return nil
        }
    }

    /// activeFlag: set in an activate event's modifiers for activation.
    public static let activeFlag: UInt16 = 1

    /// mouseMovedMessage and suspendResumeMessage, in an operating-system
    /// event's high byte; resumeFlag in its low bit.
    public static let mouseMovedMessage: UInt32 = 0xFA00_0000
    public static let suspendResumeMessage: UInt32 = 0x0100_0000
    public static let resumeFlag: UInt32 = 1

    /// A record's modifiers: the Carbon modifier keys, which have the same
    /// bits, and btnState for a button that is up.
    public static func modifiers(_ carbon: UInt32, buttonDown: Bool) -> UInt16 {
        UInt16(truncatingIfNeeded: carbon) & 0xFF00 | (buttonDown ? 0 : buttonUp)
    }

    /// The point an 'hipt' parameter holds, as a pair of Doubles or a pair
    /// of Floats, rounded to QuickDraw's.
    public static func point(_ parameter: EventParameter?) -> Point? {
        guard let bytes = parameter?.bytes else { return nil }
        let (x, y): (Double, Double)
        switch bytes.count {
        case 16:
            (x, y) = bytes.withUnsafeBytes { ($0.loadUnaligned(as: Double.self), $0.loadUnaligned(fromByteOffset: 8, as: Double.self)) }
        case 8:
            (x, y) = bytes.withUnsafeBytes {
                (Double($0.loadUnaligned(as: Float.self)), Double($0.loadUnaligned(fromByteOffset: 4, as: Float.self)))
            }
        default:
            return nil
        }
        guard x.isFinite, y.isFinite else { return nil }
        return Point(v: Int16(clamping: Int(y.rounded(.down))), h: Int16(clamping: Int(x.rounded(.down))))
    }

    /// The address a 'wind' parameter holds.
    public static func window(_ parameter: EventParameter?) -> UInt? {
        guard let bytes = parameter?.bytes, bytes.count == MemoryLayout<UInt>.size else { return nil }
        return bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt.self) }
    }

    /// The record a Carbon event becomes, or nil for one that becomes none.
    /// A key's message is its key code in the second byte and its
    /// character in the first; an update's or activation's is the window.
    /// `mouse`, `buttonDown` and `modifiers` are the state now, for what
    /// the event doesn't carry.
    public static func record(_ event: CarbonEvent, ticks: UInt32, mouse: Point, buttonDown: Bool,
                              modifiers current: UInt32) -> ClassicEvent? {
        guard let what = kind(of: event.type) else { return nil }
        let keys = UserInputRecord.unsigned(event, "kmod") ?? current
        var isButtonDown = buttonDown
        var message: UInt32 = 0
        var flags: UInt16 = 0
        switch (event.type.eventClass, event.type.kind) {
        case ("mous", 1): isButtonDown = true
        case ("mous", 2): isButtonDown = false
        case ("mous", _): message = mouseMovedMessage
        case ("keyb", _):
            let code = UserInputRecord.unsigned(event, "kcod") ?? 0
            let character = event.parameter("kchr")?.bytes.first ?? 0
            message = (code & 0xFF) << 8 | UInt32(character)
        case ("wind", let kind):
            guard let window = window(event.parameter("----")) else { return nil }
            message = UInt32(truncatingIfNeeded: window)
            if kind == 5 { flags = activeFlag }
        case ("appl", let kind):
            message = suspendResumeMessage | (kind == 1 ? resumeFlag : 0)
        default:
            return nil
        }
        return ClassicEvent(what: what, message: message, when: ticks,
                            location: point(event.parameter("mloc")) ?? mouse,
                            modifiers: modifiers(keys, buttonDown: isButtonDown) | flags)
    }
}

/// The events PostEvent posted, and the system event mask that lets them
/// be posted.
public final class ClassicEventSource: @unchecked Sendable {
    nonisolated(unsafe) public static let shared = ClassicEventSource()

    public let posted = ClassicEventQueue()

    /// SetEventMask's mask, which starts with mouse-down and mouse-up,
    /// key-down, auto-key and disk-inserted events: key-up events are
    /// left out until a program asks for them.
    public var systemMask: UInt16 = 0x00AE

    public init() {}

    /// The ticks, sixtieths of a second, since the system started, which
    /// records carry as their time.
    public static var ticks: UInt32 {
        UInt32(truncatingIfNeeded: Int(ProcessInfo.processInfo.systemUptime * 60))
    }

    /// PostEvent: false, posting nothing, for a kind the system mask leaves
    /// out. Update, activate and operating-system events aren't the
    /// system mask's to stop.
    public func post(_ event: ClassicEvent) -> Bool {
        let filtered = ![ClassicEventKind.update, ClassicEventKind.activate, ClassicEventKind.os].contains(event.what)
        guard !filtered || ClassicEventConversion.mask(systemMask, selects: event.what) else { return false }
        posted.post(event)
        return true
    }
}
