import Foundation

/// What an action changes: a node, through these.
public protocol ActionTarget: AnyObject {
    var actionPosition: Vector3 { get set }
    var actionEulerAngles: Vector3 { get set }
    var actionOrientation: Vector4 { get set }
    var actionScale: Vector3 { get set }
    var actionOpacity: Double { get set }
    var actionIsHidden: Bool { get set }
    func actionRemoveFromParent()
}

/// A change to a node over time, or several together.
public final class ActionModel {

    /// What the action does.
    public indirect enum Kind {
        case moveBy(Vector3), moveTo(Vector3)
        case rotateBy(Vector3), rotateTo(Vector3, shortestArc: Bool)
        case turnBy(angle: Double, axis: Vector3), turnTo(axisAngle: Vector4)
        case scaleBy(Double), scaleTo(Double)
        case fadeBy(Double), fadeTo(Double)
        /// Fades in or out, wholly.
        case fade(isIn: Bool)
        case hide(Bool)
        case wait(range: Double)
        case remove
        /// Called once.
        case run(() -> Void)
        /// Called every step, with the node and the seconds since the action started.
        case custom((any ActionTarget, Double) -> Void)
        case sequence([ActionModel])
        case group([ActionModel])
        /// Repeated a number of times, or forever for nil.
        case `repeat`(ActionModel, count: Int?)
    }

    public let kind: Kind
    public var duration: Double
    public var curve = TimingCurve.linear

    /// A curve of the program's own, used instead of `curve`.
    public var customCurve: ((Float) -> Float)?

    public var speed = 1.0

    public init(_ kind: Kind, duration: Double = 0) {
        self.kind = kind
        self.duration = duration
        switch kind {
        case .sequence(let actions): self.duration = actions.reduce(0) { $0 + $1.duration }
        case .group(let actions): self.duration = actions.map(\.duration).max() ?? 0
        case .repeat(let action, let count): self.duration = action.duration * Double(count ?? 0)
        default: break
        }
    }

    /// A copy with settings of its own.
    public func copy() -> ActionModel {
        let copy = ActionModel(kind, duration: duration)
        copy.duration = duration
        copy.curve = curve
        copy.customCurve = customCurve
        copy.speed = speed
        return copy
    }

    /// The action that does the opposite. One that goes to a value has none, and becomes a wait as long.
    public func reversed() -> ActionModel {
        // QUIRK: a fade's opposite is over at once: fading in becomes no opacity, fading out full opacity, and a
        // fade to a value that value. Observed on macOS 27 with reversedAction; pinned by `reversedActions`.
        switch self.kind {
        case .fade(let isIn): return ActionModel(.fade(isIn: !isIn))
        case .fadeTo: return ActionModel(self.kind)
        default: break
        }
        let kind: Kind = switch self.kind {
        case .moveBy(let delta): .moveBy(-delta)
        case .rotateBy(let delta): .rotateBy(-delta)
        case .turnBy(let angle, let axis): .turnBy(angle: -angle, axis: axis)
        case .scaleBy(let factor): .scaleBy(factor != 0 ? 1 / factor : 0)
        case .fadeBy(let delta): .fadeBy(-delta)
        case .moveTo, .rotateTo, .turnTo, .scaleTo: .wait(range: 0)
        case .hide(let hides): .hide(!hides)
        case .sequence(let actions): .sequence(actions.reversed().map { $0.reversed() })
        case .group(let actions): .group(actions.map { $0.reversed() })
        case .repeat(let action, let count): .repeat(action.reversed(), count: count)
        default: self.kind
        }
        let made = ActionModel(kind, duration: duration)
        made.duration = duration
        made.speed = speed
        made.customCurve = customCurve
        made.curve = switch curve {
        case .easeIn: .easeOut
        case .easeOut: .easeIn
        default: curve
        }
        return made
    }
}

/// An action being run on a node.
public final class ActionRun {

    public let action: ActionModel
    private var elapsed = 0.0
    private var duration: Double
    private var isStarted = false

    // Where the node was when the action started.
    private var startVector = Vector3.zero
    private var startOrientation = Rotation.identity
    private var endOrientation = Rotation.identity
    private var startValue = 0.0
    private var lastFraction = 0.0

    private var children: [ActionRun] = []
    private var childIndex = 0
    private var repeatsLeft = 0

    public init(_ action: ActionModel) {
        self.action = action
        self.duration = action.duration
        if case .wait(let range) = action.kind, range > 0 {
            duration = max(action.duration + .random(in: -range / 2 ... range / 2), 0)
        }
    }

    /// Moves the action on by a time. The time left over when it has finished; nil while it hasn't.
    public func advance(by time: Double, on target: any ActionTarget) -> Double? {
        let speed = max(action.speed, 0)
        let step = time * speed
        if !isStarted { start(on: target) }
        guard speed > 0 else { return nil }
        switch action.kind {
        case .sequence, .group, .repeat:
            // The whole's curve bends its parts' time.
            let before = eased(elapsed)
            elapsed += step
            let isPlain = action.customCurve == nil && action.curve == .linear
            let moved = isPlain || elapsed >= duration && !isEndless ? step : eased(elapsed) - before
            return advanceParts(by: moved, on: target).map { $0 / speed }
        default:
            elapsed += step
            let isOver = elapsed >= duration
            apply(fraction: isOver ? 1 : ease(elapsed / duration), on: target)
            return isOver ? (elapsed - duration) / speed : nil
        }
    }

    private var isEndless: Bool {
        if case .repeat(_, nil) = action.kind { return true }
        return false
    }

    private func ease(_ fraction: Double) -> Double {
        if let custom = action.customCurve { return Double(custom(Float(fraction))) }
        return action.curve.value(at: fraction)
    }

    private func eased(_ time: Double) -> Double {
        duration > 0 && !isEndless ? ease(min(time / duration, 1)) * duration : time
    }

    private func start(on target: any ActionTarget) {
        isStarted = true
        switch action.kind {
        case .moveBy, .moveTo: startVector = target.actionPosition
        case .rotateBy, .rotateTo(_, false): startVector = target.actionEulerAngles
        case .rotateTo(let angles, true):
            startOrientation = target.actionOrientation
            endOrientation = Rotation.quaternion(eulerAngles: angles)
        case .turnBy: startOrientation = target.actionOrientation
        case .turnTo(let axisAngle):
            startOrientation = target.actionOrientation
            endOrientation = Rotation.quaternion(axisAngle: axisAngle)
        case .scaleBy, .scaleTo: startVector = target.actionScale
        case .fadeBy, .fadeTo, .fade: startValue = target.actionOpacity
        case .sequence(let actions), .group(let actions): children = actions.map(ActionRun.init)
        case .repeat(let action, let count):
            children = [ActionRun(action)]
            repeatsLeft = count ?? .max
        case .hide, .wait, .remove, .run, .custom: break
        }
    }

    private func apply(fraction: Double, on target: any ActionTarget) {
        switch action.kind {
        // Added to what else moves the node, so two together both show.
        case .moveBy(let delta): target.actionPosition += delta * (fraction - lastFraction)
        case .moveTo(let end): target.actionPosition = startVector * (1 - fraction) + end * fraction
        case .rotateBy(let delta): target.actionEulerAngles += delta * (fraction - lastFraction)
        case .rotateTo(let end, false): target.actionEulerAngles = startVector * (1 - fraction) + end * fraction
        case .rotateTo(_, true), .turnTo:
            target.actionOrientation = Rotation.interpolate(startOrientation, endOrientation, fraction)
        case .turnBy(let angle, let axis):
            let part = Rotation.quaternion(axisAngle: Vector4(axis, angle * (fraction - lastFraction)))
            target.actionOrientation = Rotation.normalize(Rotation.concatenate(target.actionOrientation, then: part))
        case .scaleBy(let factor): target.actionScale = startVector * (1 + (factor - 1) * fraction)
        case .scaleTo(let end): target.actionScale = startVector * (1 - fraction) + Vector3(repeating: end) * fraction
        case .fadeBy(let delta): target.actionOpacity += delta * (fraction - lastFraction)
        case .fadeTo(let end): target.actionOpacity = startValue * (1 - fraction) + end * fraction
        case .fade(let isIn): target.actionOpacity = startValue * (1 - fraction) + (isIn ? fraction : 0)
        case .hide(let hides): target.actionIsHidden = hides
        case .remove: target.actionRemoveFromParent()
        case .run(let body): body()
        case .custom(let body): body(target, min(elapsed, duration))
        case .wait, .sequence, .group, .repeat: break
        }
        lastFraction = fraction
    }

    private func advanceParts(by time: Double, on target: any ActionTarget) -> Double? {
        var left = time
        switch action.kind {
        case .group:
            var shortest: Double?
            children.removeAll { child in
                guard let over = child.advance(by: time, on: target) else { return false }
                shortest = min(shortest ?? over, over)
                return true
            }
            return children.isEmpty ? shortest ?? time : nil
        case .repeat(let action, _):
            guard repeatsLeft > 0 else { return left }
            // An action without a length repeats once a step, so one repeated forever can't stop the program.
            while let over = children[0].advance(by: left, on: target) {
                repeatsLeft -= repeatsLeft == .max ? 0 : 1
                if repeatsLeft == 0 { return over }
                children[0] = ActionRun(action)
                left = over
                if action.duration <= 0, isEndless { return nil }
            }
            return nil
        default:
            while childIndex < children.count {
                guard let over = children[childIndex].advance(by: left, on: target) else { return nil }
                childIndex += 1
                left = over
            }
            return left
        }
    }
}
