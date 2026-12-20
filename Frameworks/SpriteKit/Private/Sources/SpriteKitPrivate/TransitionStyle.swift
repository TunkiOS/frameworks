import SpriteCore
import SpriteGraph

/// The numeric direction values of the SDK's transition enum, which is ordered
/// up, down, right, left.
public enum TransitionDirectionCode: Int {
    case up = 0
    case down = 1
    case right = 2
    case left = 3

    /// The engine's direction for this code.
    public var engine: Transition.Direction {
        switch self {
        case .up: return .up
        case .down: return .down
        case .right: return .right
        case .left: return .left
        }
    }
}

/// A scene transition as both runtimes' adapters describe it: a style, a
/// duration and the two pause flags. It converts to the engine's transition.
public struct TransitionStyle: Equatable, Sendable {
    /// The ways one scene can replace another.
    public enum Kind: Equatable, Sendable {
        case crossFade
        case fade(red: Float, green: Float, blue: Float, alpha: Float)
        case flipHorizontal
        case flipVertical
        case reveal(TransitionDirectionCode)
        case moveIn(TransitionDirectionCode)
        case push(TransitionDirectionCode)
        case doorsOpenHorizontal
        case doorsOpenVertical
        case doorsCloseHorizontal
        case doorsCloseVertical
        case doorway
    }

    /// The style of the transition.
    public var kind: Kind
    /// Seconds the transition takes; negative values are treated as zero.
    public var duration: Double
    /// Whether the outgoing scene is paused while it runs.
    public var pausesOutgoingScene = true
    /// Whether the incoming scene is paused while it runs.
    public var pausesIncomingScene = true

    /// Creates a transition of a style that lasts a number of seconds.
    public init(_ kind: Kind, duration: Double) {
        self.kind = kind
        self.duration = duration
    }

    /// The engine transition that draws this one.
    @MainActor
    public var engine: Transition {
        let seconds = max(duration, 0)
        var made: Transition
        switch kind {
        case .crossFade: made = .crossFade(duration: seconds)
        case .fade(let red, let green, let blue, let alpha):
            made = .fade(to: Color(red: red, green: green, blue: blue, alpha: alpha), duration: seconds)
        case .flipHorizontal: made = .flipHorizontal(duration: seconds)
        case .flipVertical: made = .flipVertical(duration: seconds)
        case .reveal(let code): made = .reveal(code.engine, duration: seconds)
        case .moveIn(let code): made = .moveIn(code.engine, duration: seconds)
        case .push(let code): made = .push(code.engine, duration: seconds)
        case .doorsOpenHorizontal: made = .doorsOpenHorizontal(duration: seconds)
        case .doorsOpenVertical: made = .doorsOpenVertical(duration: seconds)
        case .doorsCloseHorizontal: made = .doorsCloseHorizontal(duration: seconds)
        case .doorsCloseVertical: made = .doorsCloseVertical(duration: seconds)
        case .doorway: made = .doorway(duration: seconds)
        }
        made.pausesOutgoingScene = pausesOutgoingScene
        made.pausesIncomingScene = pausesIncomingScene
        return made
    }
}
