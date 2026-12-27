import GraphiteCore
import GraphiteEvents

// Following the mouse while its button is held, as DragWindow, GrowWindow,
// TrackBox and TrackGoAway do: the C interface feeds the positions the
// event queue reports, and the position the button comes up at.

/// One report of the mouse while it is followed.
public enum MouseSample: Equatable, Sendable {
    /// The mouse is at a global point, its button still down.
    case moved(Point)
    /// The button came up at a global point.
    case released(Point)
}

public enum MouseFollowing {

    /// The mouse events a tracking loop takes from the queue: up (2),
    /// moved (5) and dragged (6).
    public static let eventTypes: Set<EventType> = [
        EventType(eventClass: "mous", kind: 2), EventType(eventClass: "mous", kind: 5),
        EventType(eventClass: "mous", kind: 6),
    ]

    /// Follows the reports from where the button went down until it comes
    /// up, telling `moved` of each new position, and answers where it came
    /// up.
    public static func follow(from start: Point, next: () -> MouseSample,
                              moved: (Point) -> Void = { _ in }) -> Point {
        var last = start
        while true {
            switch next() {
            case .moved(let point):
                if point != last {
                    last = point
                    moved(point)
                }
            case .released(let point):
                if point != last { moved(point) }
                return point
            }
        }
    }

    /// Whether the mouse leaves the point where the button went down before
    /// the button comes up, known as soon as it does.
    public static func leaves(_ start: Point, next: () -> MouseSample) -> Bool {
        while true {
            switch next() {
            case .moved(let point):
                if point != start { return true }
            case .released(let point):
                return point != start
            }
        }
    }

    /// The report a mouse event makes: where it happened, from its global
    /// location ('mloc', an HIPoint of doubles or of floats), rounded down.
    public static func sample(of event: CarbonEvent, last: Point) -> MouseSample {
        let point = location(of: event) ?? last
        return event.type.kind == 2 ? .released(point) : .moved(point)
    }

    public static func location(of event: CarbonEvent) -> Point? {
        guard let bytes = event.parameter("mloc")?.bytes else { return nil }
        let x: Double, y: Double
        switch bytes.count {
        case 16:
            x = bytes.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 0, as: Double.self) }
            y = bytes.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 8, as: Double.self) }
        case 8:
            x = Double(bytes.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 0, as: Float.self) })
            y = Double(bytes.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 4, as: Float.self) })
        default:
            return nil
        }
        func coordinate(_ value: Double) -> Int16 {
            Int16(clamping: Int(value.rounded(.down).clamped(to: -32768...32767)))
        }
        return Point(v: coordinate(y), h: coordinate(x))
    }
}

private extension Double {
    func clamped(to range: ClosedRange<Double>) -> Double { Swift.min(Swift.max(self, range.lowerBound), range.upperBound) }
}

/// TrackMouseLocation's and TrackMouseRegion's answers: which events end
/// a wait for the mouse, and the MouseTrackingResult each gives.
public enum MouseWaiting {

    /// The events a wait takes: mouse down (1), up (2), moved (5) and
    /// dragged (6), and a change of the modifier keys ('keyb' 4).
    public static let eventTypes: Set<EventType> = [
        EventType(eventClass: "mous", kind: 1), EventType(eventClass: "mous", kind: 2),
        EventType(eventClass: "mous", kind: 5), EventType(eventClass: "mous", kind: 6),
        EventType(eventClass: "keyb", kind: 4),
    ]

    public static let mouseUp = EventType(eventClass: "mous", kind: 2)

    /// kMouseTrackingMouseExited, MouseEntered and TimedOut.
    public static let exited: UInt16 = 3
    public static let entered: UInt16 = 4
    public static let timedOut: UInt16 = 8

    /// kMouseTrackingClientEvent and kMouseTrackingScrollWheel, for the
    /// events of a wait that asks for them.
    public static let clientEvent: UInt16 = 10
    public static let scrolled: UInt16 = 11

    /// kEventMouseWheelMoved and kEventMouseScroll.
    public static let wheelTypes: Set<EventType> = [EventType(eventClass: "mous", kind: 10), EventType(eventClass: "mous", kind: 11)]

    /// The result of an event that ended a wait for the program's events too.
    /// One of the usual events gives its own result though the program asks
    /// for it.
    public static func result(of type: EventType, includingWheel: Bool) -> UInt16 {
        result(of: type) ?? (includingWheel && wheelTypes.contains(type) ? scrolled : clientEvent)
    }

    /// The result an event gives: mouse down 1, mouse up 2, dragged 5,
    /// modifiers changed 6, moved 9. Nil for any other event.
    public static func result(of type: EventType) -> UInt16? {
        switch (type.eventClass, type.kind) {
        case ("mous", 1): return 1
        case ("mous", 2): return 2
        case ("mous", 6): return 5
        case ("keyb", 4): return 6
        case ("mous", 5): return 9
        default: return nil
        }
    }

    /// Whether an event says where the mouse went without a button
    /// changing: moved or dragged.
    public static func isMotion(_ type: EventType) -> Bool {
        type.eventClass == "mous" && (type.kind == 5 || type.kind == 6)
    }

    /// The result of the mouse crossing a region's edge, nil when it
    /// stayed on its side.
    public static func crossing(wasInside: Bool, isInside: Bool) -> UInt16? {
        wasInside == isInside ? nil : (isInside ? entered : exited)
    }

    /// The modifier keys an event carries ('kmod'), if it has them.
    public static func modifiers(of event: CarbonEvent) -> UInt32? { UserInputRecord.unsigned(event, "kmod") }
}
