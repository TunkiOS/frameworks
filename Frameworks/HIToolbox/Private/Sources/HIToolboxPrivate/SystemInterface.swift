import Foundation
import GraphiteCore
import GraphiteEvents

/// The application's presentation mode for the system's own interface (the
/// menu bar, the Dock), kept as state: there is no desktop here to hide
/// anything on.
public final class SystemUIPresentation: @unchecked Sendable {
    public static let shared = SystemUIPresentation()

    /// kUIModeAllSuppressed, the highest mode.
    public static let highestMode: UInt32 = 4

    // QUIRK: option bits 0 to 16 are accepted in every mode, including the
    // ones documented as valid only outside the normal mode; bit 17 and up
    // are a parameter error. Observed with SetSystemUIMode on macOS 27.0.1,
    // pinned by systemUIModeValidation in SystemInterfaceTests.
    /// The option bits a mode may be given.
    public static let validOptions: UInt32 = 0x1_FFFF

    private let lock = NSLock()
    private var state: (mode: UInt32, options: UInt32) = (0, 0)

    public init() {}

    /// The mode and options in force.
    public var current: (mode: UInt32, options: UInt32) {
        lock.lock()
        defer { lock.unlock() }
        return state
    }

    /// Changes the mode; false, changing nothing, for an unknown mode or option.
    public func set(mode: UInt32, options: UInt32) -> Bool {
        guard mode <= Self.highestMode, options & ~Self.validOptions == 0 else { return false }
        lock.lock()
        defer { lock.unlock() }
        state = (mode, options)
        return true
    }
}

/// How long and how far a mouse tracking loop may wait or wander.
public enum MouseTracking {

    // QUIRK: the values for each selector; observed with
    // HIMouseTrackingGetParameters on macOS 27.0.1, pinned by
    // mouseTrackingParameters in SystemInterfaceTests.
    /// The time in seconds and the distance in points for a selector
    /// ('stic', 'prox', 'clho' or 'drag'), or nil for another.
    public static func parameters(_ selector: GraphiteCore.FourCharCode) -> (time: Double, width: Double, height: Double)? {
        switch selector {
        case "stic": return (1.0 / 3.0, 6, 6)
        case "prox": return (0.125, 3, 3)
        case "clho": return (0.25, 0, 0)
        case "drag": return (0, 4, 4)
        default: return nil
        }
    }
}

/// Where the mouse is in a coordinate space.
public enum MousePosition {

    /// The mouse location in a space: the global location for the global,
    /// screen pixel, window and view spaces (1 to 4), the origin for another.
    ///
    /// QUIRK: window and view spaces without an object give the global
    /// location; observed with HIGetMousePosition on macOS 27.0.1, pinned by
    /// mousePositionSpaces in SystemInterfaceTests.
    public static func location(space: UInt32, global: (x: Double, y: Double)) -> (x: Double, y: Double) {
        (1...4).contains(space) ? global : (0, 0)
    }
}

/// The kEventCommandProcess event ProcessHICommand sends.
public enum CommandEvent {
    /// kEventCommandProcess.
    public static let process = EventType(eventClass: "cmds", kind: 1)

    /// A command process event (class 'cmds', kind 1) whose direct object is
    /// the HICommand's bytes.
    public static func make(command: [UInt8], time: Double) -> CarbonEvent {
        var event = CarbonEvent(type: process, time: time)
        event.setParameter("----", type: "hcmd", bytes: command)
        return event
    }

    /// Whether a command with these attributes reaches a handler here.
    ///
    /// QUIRK: a command that says it comes from a menu, control or window
    /// (any attribute bit) is not handled, whatever is installed; one with
    /// no attributes goes to the user focus, the application. Observed with
    /// ProcessHICommand on macOS 27.0.1, pinned by commandRouting.
    public static func isDispatched(attributes: UInt32) -> Bool { attributes == 0 }
}

/// Text describing events, for the debugging calls.
public enum EventDescription {

    /// One event: its class, kind, time, attributes and parameters.
    public static func text(_ event: CarbonEvent, retainCount: UInt) -> String {
        var lines = ["Event \(event.type.eventClass.debugDescription) kind \(event.type.kind), time \(event.time), "
            + "attributes 0x\(String(event.attributes, radix: 16)), retain count \(retainCount)"]
        for (name, parameter) in event.parameters.sorted(by: { $0.key < $1.key }) {
            let bytes = parameter.bytes.map { String(format: "%02x", $0) }.joined(separator: " ")
            lines.append("  \(name.debugDescription) \(parameter.type.debugDescription) (\(parameter.bytes.count) bytes) \(bytes)")
        }
        return lines.joined(separator: "\n") + "\n"
    }

    /// A queue: how many events it holds, then each in turn.
    public static func text(queue events: [EventReference]) -> String {
        "Event queue: \(events.count) event\(events.count == 1 ? "" : "s")\n"
            + events.map { text($0.event, retainCount: $0.retainCount) }.joined()
    }
}
