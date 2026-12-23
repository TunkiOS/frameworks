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
