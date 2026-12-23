// The rules of an in-process drag: what a drop proposal comes to, which
// drop target the drag is over, and when a spring-loaded view activates.

/// The operations of a drop, as UIDropOperation numbers them.
public enum DropOperationValue: Int, Sendable {
    case cancel = 0, forbidden = 1, copy = 2, move = 3

    /// What a proposed operation does in a session: a move becomes a copy
    /// when the session does not allow moving, and unknown values cancel.
    public static func resolve(proposed: Int, allowsMove: Bool) -> DropOperationValue {
        guard let operation = DropOperationValue(rawValue: proposed) else { return .cancel }
        if operation == .move && !allowsMove { return .copy }
        return operation
    }

    /// Whether a drop with this operation hands the items over.
    public var performs: Bool { self == .copy || self == .move }
}

/// What changes when a drag moves from one target to another.
public struct DropTargetChange<Target: Equatable>: Equatable {
    /// The target the drag left, if any.
    public var exited: Target?
    /// The target the drag came over, if any.
    public var entered: Target?
}

/// Follows the drop target a drag is over, and every target that took part
/// in the session, so that each hears the session end once.
public struct DropTargetTracker<Target: Equatable> {
    /// The target the drag is over now.
    public private(set) var current: Target?
    /// The targets that took part, in the order they first did.
    public private(set) var participants: [Target] = []

    public init() {}

    /// The drag is over the target, or over none for nil. Returns the
    /// targets left and entered; both nil when the target did not change.
    public mutating func move(to target: Target?) -> DropTargetChange<Target> {
        guard target != current else { return DropTargetChange(exited: nil, entered: nil) }
        let change = DropTargetChange(exited: current, entered: target)
        current = target
        if let target, !participants.contains(target) { participants.append(target) }
        return change
    }

    /// Records a target that was asked about the session without the drag
    /// being over it.
    public mutating func note(_ target: Target) {
        if !participants.contains(target) { participants.append(target) }
    }
}

/// The states of a spring-loaded interaction, as
/// UISpringLoadedInteractionEffectState numbers them.
public enum SpringLoadState: Int, Sendable {
    case inactive = 0, possible, activating, activated
}

/// When a drag staying over a spring-loaded view activates it.
public struct SpringLoadTimer: Sendable {
    /// How long a drag stays before the view activates, in seconds. The
    /// system's delay is not documented; this is ours.
    public static let activationDelay = 1.0
    /// How far, in points, the drag may wander and still count as staying.
    public static let allowedMovement = 10.0

    public private(set) var state = SpringLoadState.inactive
    private var since = 0.0
    private var origin = (x: 0.0, y: 0.0)

    public init() {}

    /// The drag is at the point at the time. Returns the new state: possible
    /// while waiting, activating then activated once the drag has stayed long
    /// enough. Moving too far starts the wait again; after activating, the
    /// state stays activated until `end`.
    public mutating func drag(at point: (x: Double, y: Double), time: Double) -> SpringLoadState {
        switch state {
        case .activated:
            return state
        case .inactive:
            state = .possible
            since = time
            origin = point
        case .possible, .activating:
            let dx = point.x - origin.x, dy = point.y - origin.y
            if dx * dx + dy * dy > Self.allowedMovement * Self.allowedMovement {
                state = .possible
                since = time
                origin = point
            } else if time - since >= Self.activationDelay {
                state = .activated
            } else if time - since >= Self.activationDelay / 2 {
                state = .activating
            }
        }
        return state
    }

    /// The drag left or ended.
    public mutating func end() {
        state = .inactive
    }
}
