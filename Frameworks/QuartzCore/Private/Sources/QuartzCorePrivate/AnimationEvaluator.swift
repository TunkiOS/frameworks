import CoreGraphics
import Foundation

// Working out what an animation gives at a time: its length, how far
// through it is, and the value at that point. The classes' `_compat`
// methods call in here.

public enum AnimationEvaluator {
    /// The length of a pass: the animation's duration if it has one; else
    /// a spring's settling time; else what a group around it lasts; else a quarter second.
    public static func duration(of state: AnimationState, inherited: Double? = nil) -> Double {
        if state.timing.duration > 0 { return state.timing.duration }
        if state.kind == .spring { return state.spring.settlingDuration }
        return inherited ?? 0.25
    }

    /// The values an animation gives, by key path, put into `result`.
    /// A group's children keep time on the group's own clock, and are
    /// held at their last value while the group still runs.
    public static func collect(_ state: AnimationState, at time: Double, models: [String: Any], inherited: Double? = nil,
                        inGroup: Bool = false, into result: inout [String: Any]) {
        let d = duration(of: state, inherited: inherited)
        guard let progress = state.timing.progress(at: time, duration: d, holdsEnd: inGroup) else { return }
        if state.kind == .group {
            for child in state.childStates ?? [] {
                collect(child, at: progress * d, models: models, inherited: d, inGroup: true, into: &result)
            }
            return
        }
        guard state.kind.isProperty, let key = state.keyPath else { return }
        // One that is added goes onto what those before it gave.
        let model = state.additive ? result[key] ?? models[key] : models[key]
        guard let value = value(of: state, progress: progress, duration: d, model: model, passes: state.timing.completedPasses(at: time, duration: d))
        else { return }
        result[key] = value.object
    }

    /// A property animation's value at a given progress through a pass.
    public static func value(of state: AnimationState, progress: Double, duration d: Double, model: Any?, passes: Double) -> AnimatedValue? {
        let base = AnimatedValue(model)
        var result: AnimatedValue?
        if state.kind == .keyframe {
            let eased = state.easing?(progress) ?? progress
            result = keyframeValue(state, at: eased)
        } else {
            let eased = state.kind == .spring ? state.spring.progress(at: progress * d)
                : state.easing?(progress) ?? progress
            result = basicValue(state, base: base, at: eased)
        }
        guard var value = result else { return nil }
        if let transform = state.valueTransform { value = applying(transform, to: value) }
        if state.cumulative, passes > 0 {
            let end = state.kind == .keyframe ? keyframeValue(state, at: 1) : basicValue(state, base: base, at: 1)
            if var end {
                if let transform = state.valueTransform { end = applying(transform, to: end) }
                for _ in 0..<Int(min(passes, 1000)) { value = AnimatedValue.add(value, end) }
            }
        }
        if state.additive, let base { value = AnimatedValue.add(base, value) }
        return value
    }

    /// From, to and by, with each missing one standing in as the model's
    /// value (or zero, for an additive animation, whose values are changes).
    private static func basicValue(_ state: AnimationState, base: AnimatedValue?, at progress: Double) -> AnimatedValue? {
        let (from, to, by) = (AnimatedValue(state.fromValue), AnimatedValue(state.toValue), AnimatedValue(state.byValue))
        let rest = state.additive ? base?.zero : base
        let start: AnimatedValue, end: AnimatedValue
        switch (from, to, by) {
        case (let from?, let to?, _): (start, end) = (from, to)
        case (let from?, nil, let by?): (start, end) = (from, AnimatedValue.add(from, by))
        case (nil, let to?, let by?): (start, end) = (AnimatedValue.subtract(to, by), to)
        case (let from?, nil, nil): guard let rest else { return nil }; (start, end) = (from, rest)
        case (nil, let to?, nil): guard let rest else { return nil }; (start, end) = (rest, to)
        case (nil, nil, let by?): guard let base else { return nil }; (start, end) = (base, AnimatedValue.add(base, by))
        default: return nil
        }
        return AnimatedValue.interpolate(start, end, progress)
    }

    private static func keyframeValue(_ state: AnimationState, at f: Double) -> AnimatedValue? {
        let solver = KeyframeSolver(
            mode: state.calculationMode,
            keyTimes: state.keyTimes?.map { $0.doubleValue } ?? [],
            easing: state.easings,
            tension: state.tensionValues?.map { $0.doubleValue } ?? [],
            continuity: state.continuityValues?.map { $0.doubleValue } ?? [],
            bias: state.biasValues?.map { $0.doubleValue } ?? [])
        if let path = state.path {
            let p = solver.point(along: PathTrack(path), at: f)
            return AnimatedValue(kind: .structure(encoding: "{CGPoint=dd}", role: .plain), scalars: [Double(p.x), Double(p.y)])
        }
        let values = (state.values ?? []).compactMap { AnimatedValue($0) }
        return solver.value(among: values, at: f)
    }

    /// The transform a value function makes of numbers, as a transform
    /// value; anything that is not a number or a list of numbers stays as it is.
    private static func applying(_ transform: ([Double]) -> [Double], to value: AnimatedValue) -> AnimatedValue {
        switch value.kind {
        case .number, .list:
            let entries = transform(value.scalars)
            return AnimatedValue(kind: .structure(encoding: "{CATransform3D=dddddddddddddddd}", role: .transform3D), scalars: entries)
        default: return value
        }
    }
}
