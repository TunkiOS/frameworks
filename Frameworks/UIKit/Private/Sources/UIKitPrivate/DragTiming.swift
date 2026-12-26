import Foundation
#if canImport(CoreGraphics)
import CoreGraphics
#endif

// When a touch lifts what is under it for a drag, and how a view scrolls while something is held at its edge. How long
// a touch is held and how fast a view scrolls is not documented and needs a touch screen to be seen: the values are ours.

/// Follows a touch until it lifts the items under it, and from there until it drags them.
public struct DragLift: Equatable, Sendable {
    /// What a touch has come to.
    public enum Step: Equatable, Sendable {
        /// Still down, not long enough.
        case waiting
        /// Held long enough: the items lift.
        case lift
        /// The items lift and are dragged at once, by a pointer that need not wait.
        case liftAndDrag
        /// The lifted items are moved for the first time.
        case drag
        /// It moved too early to be a lift.
        case fail
        /// Nothing new.
        case none
    }

    /// How long a touch is held, usually, and where a long press means something else too.
    public static let delay: TimeInterval = 0.5
    public static let extendedDelay: TimeInterval = 1
    /// How far a touch may move before it lifts anything.
    public static let allowedMovement: CGFloat = 10
    /// How far lifted items, or a pointer that need not wait, move for a drag to begin.
    public static let dragMovement: CGFloat = 4

    private enum Phase: Equatable { case down, lifted, dragging, over }

    private var phase = Phase.down
    private var origin: CGPoint
    private let since: TimeInterval
    private let delay: TimeInterval
    private let dragsAtOnce: Bool

    /// A touch down at a point and time. `dragsAtOnce` is for a pointer that may drag before the delay is over.
    public init(at point: CGPoint, time: TimeInterval, extended: Bool = false, dragsAtOnce: Bool = false) {
        origin = point
        since = time
        delay = extended ? Self.extendedDelay : Self.delay
        self.dragsAtOnce = dragsAtOnce
    }

    public var isLifted: Bool { phase == .lifted }
    public var isDragging: Bool { phase == .dragging }

    /// Time went by with the touch where it was.
    public mutating func advance(to time: TimeInterval) -> Step {
        guard phase == .down else { return .none }
        guard time - since >= delay else { return .waiting }
        phase = .lifted
        return .lift
    }

    /// The touch is at a point.
    public mutating func move(to point: CGPoint, time: TimeInterval) -> Step {
        let distance = hypot(point.x - origin.x, point.y - origin.y)
        switch phase {
        case .down:
            if dragsAtOnce, distance > Self.dragMovement {
                phase = .dragging
                return .liftAndDrag
            }
            if distance > Self.allowedMovement {
                phase = .over
                return .fail
            }
            let step = advance(to: time)
            if step == .lift { origin = point }
            return step
        case .lifted:
            guard distance > Self.dragMovement else { return .none }
            phase = .dragging
            return .drag
        case .dragging, .over:
            return .none
        }
    }
}

/// How a view scrolls while something is held near one of its edges.
public enum EdgeScroll {
    /// The depth of the part at an edge that scrolls, at most a quarter of the view.
    public static let depth: CGFloat = 60
    /// The speed at the edge itself and beyond, in points a second.
    public static let topSpeed: CGFloat = 800
    /// The longest step taken at once, so that a pause does not make the content jump.
    public static let longestStep: TimeInterval = 0.1

    /// The speed for something held at a position between the visible ends of a view: negative towards the start,
    /// growing with the depth into the part at an edge, zero outside of both.
    public static func speed(at position: CGFloat, from start: CGFloat, to end: CGFloat) -> CGFloat {
        let depth = min(depth, (end - start) / 4)
        guard depth > 0 else { return 0 }
        if position < start + depth { return -topSpeed * min((start + depth - position) / depth, 1) }
        if position > end - depth { return topSpeed * min((position - end + depth) / depth, 1) }
        return 0
    }

    /// The offset after some time at a speed, within limits. An offset outside of them is not pulled in.
    public static func offset(_ offset: CGFloat, speed: CGFloat, for time: TimeInterval, from low: CGFloat, to high: CGFloat) -> CGFloat {
        let moved = offset + speed * CGFloat(min(max(time, 0), longestStep))
        if speed < 0 { return max(moved, min(low, offset)) }
        if speed > 0 { return min(moved, max(high, offset)) }
        return offset
    }
}

/// How much smaller a preview is drawn as it is dragged.
public enum DragPreviewScale {
    /// The side past which a preview that is not wanted at its full size is made smaller; ours, as it is not documented.
    public static let largestSide: CGFloat = 240

    public static func scale(for size: CGSize, fullSize: Bool) -> CGFloat {
        let side = max(size.width, size.height)
        return fullSize || side <= largestSide ? 1 : largestSide / side
    }
}
