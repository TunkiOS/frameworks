import SpriteCore

/// The keyframes of an `SKKeyframeSequence`: values at times, in the order they were given,
/// with the interpolation and repeat modes that sample them.
///
/// `Value` is whatever the caller keeps for a keyframe (the framework keeps the objects it was
/// given); a `components` function turns one into the floats that are sampled, one for a
/// number and four for a color.
public struct KeyframeList<Value> {
    /// The keyframe values, in the order they were given.
    public private(set) var values: [Value]
    /// The keyframe times, in the order they were given.
    public private(set) var times: [Double]
    /// How values change between keyframes.
    public var interpolation: KeyframeSampler.Interpolation = .linear
    /// What sampling does outside the keyframe times.
    public var repeatMode: KeyframeSampler.Repeat = .clamp

    /// A list of keyframes; the shorter of the two arrays sets how many there are.
    public init(values: [Value] = [], times: [Double] = []) {
        self.values = values
        self.times = times
    }

    /// The number of keyframes.
    public var count: Int { min(values.count, times.count) }

    /// Adds a keyframe at the end.
    public mutating func append(_ value: Value, time: Double) {
        values.append(value)
        times.append(time)
    }

    /// Removes the last keyframe, if there is one.
    public mutating func removeLast() {
        guard count > 0 else { return }
        values.removeLast()
        times.removeLast()
    }

    /// Removes the keyframe at an index; an index past the end changes nothing.
    public mutating func remove(at index: Int) {
        guard index >= 0, index < values.count, index < times.count else { return }
        values.remove(at: index)
        times.remove(at: index)
    }

    /// Replaces the value at an index; an index past the end changes nothing.
    public mutating func setValue(_ value: Value, at index: Int) {
        guard index >= 0, index < values.count else { return }
        values[index] = value
    }

    /// Replaces the time at an index; an index past the end changes nothing.
    public mutating func setTime(_ time: Double, at index: Int) {
        guard index >= 0, index < times.count else { return }
        times[index] = time
    }

    /// The value at an index, or `nil` past the end.
    public func value(at index: Int) -> Value? {
        index >= 0 && index < values.count ? values[index] : nil
    }

    /// The time at an index, or 0 past the end.
    public func time(at index: Int) -> Double {
        index >= 0 && index < times.count ? times[index] : 0
    }

    /// A sampler of the keyframes, or `nil` when there are none or one of them has no components.
    public func sampler(components: (Value) -> [Float]?) -> KeyframeSampler? {
        let used = values.prefix(count)
        let sampled = used.compactMap(components)
        guard !sampled.isEmpty, sampled.count == used.count else { return nil }
        return KeyframeSampler(times: times.prefix(count).map { Float($0) }, values: sampled,
                               interpolation: interpolation, repeatMode: repeatMode)
    }
}

extension KeyframeList: Sendable where Value: Sendable {}

public extension KeyframeSampler {
    /// The keyframes as the engine's sequence of numbers, or `nil` when a value is not one number.
    var numberSequence: KeyframeSequence<Float>? {
        guard values.allSatisfy({ $0.count == 1 }) else { return nil }
        let keyframes = zip(times, values).map { KeyframeSequence<Float>.Keyframe(time: $0, value: $1[0]) }
        return sequence(keyframes)
    }

    /// The keyframes as the engine's sequence of colors, or `nil` when a value is not four components.
    var colorSequence: KeyframeSequence<Color>? {
        guard values.allSatisfy({ $0.count == 4 }) else { return nil }
        let keyframes = zip(times, values).map {
            KeyframeSequence<Color>.Keyframe(time: $0, value: Color(red: $1[0], green: $1[1], blue: $1[2], alpha: $1[3]))
        }
        return sequence(keyframes)
    }

    private func sequence<Element>(_ keyframes: [KeyframeSequence<Element>.Keyframe]) -> KeyframeSequence<Element> {
        KeyframeSequence(keyframes, interpolationMode: engineInterpolation(), repeatMode: repeatMode == .loop ? .loop : .clamp)
    }

    private func engineInterpolation<Element>() -> KeyframeSequence<Element>.InterpolationMode {
        switch interpolation {
        case .linear: .linear
        case .spline: .spline
        case .step: .step
        }
    }
}
