import SpriteCore
import SpriteGraph

/// The SDK's codes for an action's timing mode, in its declaration order.
public enum ActionTimingCode: Int, CaseIterable, Sendable {
    case linear = 0
    case easeIn = 1
    case easeOut = 2
    case easeInEaseOut = 3

    /// The code for an engine timing mode.
    public init(_ mode: ActionTimingMode) {
        switch mode {
        case .linear: self = .linear
        case .easeIn: self = .easeIn
        case .easeOut: self = .easeOut
        case .easeInEaseOut: self = .easeInEaseOut
        }
    }

    /// The code for a raw value, with any code the SDK does not declare read as linear.
    public init(code: Int) {
        self = ActionTimingCode(rawValue: code) ?? .linear
    }

    /// The engine's timing mode.
    public var engine: ActionTimingMode {
        switch self {
        case .linear: .linear
        case .easeIn: .easeIn
        case .easeOut: .easeOut
        case .easeInEaseOut: .easeInEaseOut
        }
    }

    /// Eased progress for a linear progress in `0...1`.
    public func apply(_ progress: Double) -> Double { engine.apply(progress) }
}

/// An action as `SKAction` keeps it: the engine action it was built from, and the duration,
/// speed and timing mode set on it since.
///
/// The engine fixes an action's length when it is made, so a duration set later is reached by
/// running the action faster or slower: the engine action runs at the set speed times the ratio
/// of the length it was built with to the duration set.
///
/// QUIRK: an action's `duration` is the length it was given, whatever its `speed`, and a
/// negative duration set on it reads back as given. A duration set on a sequence, group or
/// repeat reads back but does not change how long it runs. Observed on macOS 27 with SKAction's
/// properties (a two-second move given a duration of 4 and a speed of 2 reports 4; a duration of
/// -3 reports -3) and by running actions in a shown SKView (a two-second move given a duration of
/// 1 is done after one second; a sequence of two one-second moves given a duration of 1 still
/// takes two). Pinned by `ActionModelTests` and the SKAction block of Tests/main.swift.
public struct ActionModel: Sendable {
    /// The engine action as built, at a speed of 1.
    public private(set) var base: Action
    /// The speed set on the action.
    public var speed: Double
    /// The timing mode set on the action.
    public var timing: ActionTimingCode
    /// The duration set on the action since it was built, if any.
    public private(set) var durationOverride: Double?
    /// Whether a duration set on the action changes how long it runs: false for sequences,
    /// groups and repeats.
    public let isRetimable: Bool

    /// The shortest time a duration of zero or less is run in, in seconds.
    static let shortestRun = 1e-6

    /// A model of an engine action, taking its speed and timing mode as the action's own.
    /// `retimable` is false for an action made of others, whose duration only reads back.
    public init(_ action: Action, retimable: Bool = true) {
        base = action.speed(1)
        speed = action.speed
        timing = ActionTimingCode(action.timingMode)
        isRetimable = retimable
    }

    /// The length the engine action was built with, in seconds: 0 for one that repeats forever.
    public var builtDuration: Double {
        base.duration.map(Self.seconds) ?? 0
    }

    /// The duration the action reports, in seconds.
    public var duration: Double {
        get { durationOverride ?? builtDuration }
        set { durationOverride = newValue }
    }

    /// The engine action to run, with the speed, timing mode and duration applied.
    public var engine: Action {
        var factor = 1.0
        if isRetimable, let durationOverride, builtDuration > 0 {
            factor = builtDuration / max(durationOverride, Self.shortestRun)
        }
        return base.timingMode(timing.engine).speed(max(speed, 0) * factor)
    }

    /// The action that undoes this one, as the engine reverses it, keeping a duration set on
    /// this one when the reversed action takes time too.
    public func reversed() -> ActionModel {
        var result = ActionModel(base.timingMode(timing.engine).speed(max(speed, 0)).reversed(), retimable: isRetimable)
        if result.builtDuration > 0 { result.durationOverride = durationOverride }
        return result
    }

    /// A duration in seconds.
    public static func seconds(_ duration: Duration) -> Double {
        Double(duration.components.seconds) + Double(duration.components.attoseconds) / 1e18
    }

    /// A duration from seconds, with negative and non-finite values read as zero.
    public static func duration(_ seconds: Double) -> Duration {
        seconds.isFinite && seconds > 0 ? .seconds(seconds) : .zero
    }
}
