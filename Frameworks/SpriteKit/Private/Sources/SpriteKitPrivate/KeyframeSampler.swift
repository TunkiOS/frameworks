import SpriteCore

/// Samples a list of keyframes whose values have any number of float components.
///
/// The keyframes keep the order they were given in. When their times rise, sampling
/// uses the engine's sequence, which supports linear, spline and step modes; when
/// they do not, each segment is the first one whose times enclose the sample, and
/// only linear and step modes apply.
public struct KeyframeSampler: Sendable {
    /// How values change between keyframes.
    public enum Interpolation: Int, Sendable {
        case linear = 1
        case spline = 2
        case step = 3
    }

    /// What sampling does outside the range of keyframe times.
    public enum Repeat: Int, Sendable {
        case clamp = 1
        case loop = 2
    }

    public var times: [Float]
    public var values: [[Float]]
    public var interpolation: Interpolation
    public var repeatMode: Repeat

    public init(times: [Float], values: [[Float]], interpolation: Interpolation = .linear, repeatMode: Repeat = .clamp) {
        self.times = times
        self.values = values
        self.interpolation = interpolation
        self.repeatMode = repeatMode
    }

    /// The components at a time, or `nil` when there are no keyframes.
    public func sample(at time: Float) -> [Float]? {
        let count = min(times.count, values.count)
        guard count > 0 else { return nil }
        let width = values[0].count
        guard width > 0, values.prefix(count).allSatisfy({ $0.count == width }) else { return values[0] }
        let sorted = zip(times.prefix(count), times.prefix(count).dropFirst()).allSatisfy { $0 <= $1 }
        if sorted {
            return (0..<width).map { component in
                let keyframes = (0..<count).map { KeyframeSequence<Float>.Keyframe(time: times[$0], value: values[$0][component]) }
                let sequence = KeyframeSequence<Float>(keyframes, interpolationMode: engineMode,
                                                       repeatMode: repeatMode == .loop ? .loop : .clamp)
                return sequence.value(at: time)
            }
        }
        var time = time
        if repeatMode == .loop, let last = times.prefix(count).max(), last > 0 {
            time -= (time / last).rounded(.down) * last
        }
        for index in 0..<(count - 1) where times[index] <= time && time < times[index + 1] {
            if interpolation == .step { return values[index] }
            let span = times[index + 1] - times[index]
            let fraction = span > 0 ? (time - times[index]) / span : 1
            return (0..<width).map { values[index][$0] + (values[index + 1][$0] - values[index][$0]) * fraction }
        }
        return time < times[0] ? values[0] : values[count - 1]
    }

    private var engineMode: KeyframeSequence<Float>.InterpolationMode {
        switch interpolation {
        case .linear: .linear
        case .spline: .spline
        case .step: .step
        }
    }
}
