import Foundation
import GraphiteCore
import GraphiteEvents

/// What the event dispatcher target remembers of the user input it passes
/// on to the application: the user event being handled, and the button and
/// modifier state of the latest user events it dispatched.
///
/// A user event (one created with the user-event attribute) that no handler
/// on the dispatcher target handles is the current event while the
/// application target handles it. A mouse event's chord parameter, if it
/// has one, becomes the queue-synchronized button state; a modifiers-changed keyboard
/// event's modifiers parameter becomes the queue-synchronized modifier
/// state. Until such an event has been dispatched, the hardware state stands
/// in for each.
public final class UserInputRecord: @unchecked Sendable {

    /// The process's record.
    public static let shared = UserInputRecord()

    /// kEventAttributeUserEvent.
    public static let userEventAttribute: UInt32 = 1

    private let lock = NSRecursiveLock()
    private var handling: [EventReference] = []
    private var buttons: UInt32?
    private var modifiers: UInt32?

    public init() {}

    /// The user event being handled, innermost first, or nil.
    public var currentEvent: EventReference? {
        lock.lock()
        defer { lock.unlock() }
        return handling.last
    }

    /// The button state of the latest dispatched user event, if any carried one.
    public var recordedButtons: UInt32? {
        lock.lock()
        defer { lock.unlock() }
        return buttons
    }

    /// The modifiers of the latest dispatched modifiers-changed user event.
    public var recordedModifiers: UInt32? {
        lock.lock()
        defer { lock.unlock() }
        return modifiers
    }

    /// Records a user event and makes it current until `end()`. Returns
    /// false, recording nothing, for an event without the user attribute.
    @discardableResult
    public func begin(_ reference: EventReference) -> Bool {
        let event = reference.event
        guard event.attributes & Self.userEventAttribute != 0 else { return false }
        lock.lock()
        defer { lock.unlock() }
        if event.type.eventClass == "mous", let chord = Self.unsigned(event, "chor") { buttons = chord }
        if event.type == EventType(eventClass: "keyb", kind: 4), let flags = Self.unsigned(event, "kmod") {
            modifiers = flags
        }
        handling.append(reference)
        return true
    }

    /// Ends the handling of the innermost user event.
    public func end() {
        lock.lock()
        defer { lock.unlock() }
        _ = handling.popLast()
    }

    /// Forgets every recorded state, for tests.
    public func reset() {
        lock.lock()
        defer { lock.unlock() }
        handling = []
        buttons = nil
        modifiers = nil
    }

    static func unsigned(_ event: CarbonEvent, _ name: GraphiteCore.FourCharCode) -> UInt32? {
        guard let parameter = event.parameter(name),
              let converted = ParameterConversion.convert(parameter, to: "magn"),
              converted.bytes.count == 4 else { return nil }
        return converted.bytes.withUnsafeBytes { $0.loadUnaligned(as: UInt32.self) }
    }
}

public extension EventDispatchTarget {

    /// Sends an event to the dispatcher target. What no handler there
    /// handles goes on to the target the event is routed to and those
    /// after it, or to the application target, with a user event recorded
    /// as current meanwhile.
    static func dispatch(_ reference: EventReference, toAllHandlers: Bool = false) -> EventHandlingResult {
        let result = dispatcher.send(reference, toAllHandlers: toAllHandlers)
        guard case .notHandled = result else { return result }
        let record = UserInputRecord.shared
        let recorded = record.begin(reference)
        defer { if recorded { record.end() } }
        guard let routed = route?(reference) else { return application.send(reference, toAllHandlers: toAllHandlers) }
        return routed.sendThroughChain(reference, toAllHandlers: toAllHandlers)
    }
}

/// Input state a host reports where no desktop's state can be read: on
/// Linux, the state stays empty unless a host sets it.
public enum HardwareInput {
    /// The keys, modifiers, buttons and mouse location the host last reported.
    public static let state = InputState()
}
