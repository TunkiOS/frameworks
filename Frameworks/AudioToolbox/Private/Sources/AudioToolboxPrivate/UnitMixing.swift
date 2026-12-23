#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

/// How the 3D mixers make a source quieter with its distance.
public struct DistanceRule: Equatable, Sendable {
    public enum Curve: UInt32, Sendable { case power, exponential, inverse, linear }
    public var reference: Float = 1, maximum: Float = 1000, attenuation: Float = 60, curve = Curve.inverse
    public init() {}

    public func gain(_ distance: Float) -> Float {
        guard distance > reference, maximum > reference else { return 1 }
        let place = min(distance, maximum)
        switch curve {
        case .linear: return pow(10, -attenuation * (place - reference) / (maximum - reference) / 20)
        case .exponential, .power:
            // The same loss for each doubling, until all of it is reached at the farthest place.
            return pow(10, -attenuation * log(place / max(reference, 1e-6)) / log(maximum / max(reference, 1e-6)) / 20)
        case .inverse: return reference / place
        }
    }
}

/// The formats of a unit's sides and the values of its parameters: all that decides what it makes of what it's given.
public struct UnitSettings: Sendable {
    public struct Side: Sendable {
        public var format: StreamFormat, parameters: [UInt32: Float]
    }
    public let kind: UnitKind
    public private(set) var inputs: [Side] = []
    public var output: Side, distance: [Int: DistanceRule] = [:]
    /// The parameters of the whole unit; the matrix mixer has them for each crossing of a channel that comes in with one that goes out.
    public private(set) var global: [UInt32: [UInt32: Float]] = [:]
    /// The matrix mixer has parameters for each channel, those of its inputs being counted through.
    private var matrix: [UnitScope: [UInt32: [UInt32: Float]]] = [:]

    public static let usual = StreamFormat.standard(44100, channels: 2)
    public init(_ kind: UnitKind) {
        self.kind = kind
        output = Side(format: Self.usual, parameters: Self.initial(kind, .output))
        if kind != .matrixMixer { global[0] = Self.initial(kind, .global) }
        setInputCount(kind.inputCount)
    }
    private static func initial(_ kind: UnitKind, _ scope: UnitScope) -> [UInt32: Float] {
        Dictionary(uniqueKeysWithValues: kind.parameters(scope).map { ($0.id, $0.initial) })
    }
    public mutating func setInputCount(_ count: Int) {
        if count < inputs.count { inputs.removeLast(inputs.count - count) }
        let format = kind == .spatialMixer ? StreamFormat.standard(44100, channels: 1) : Self.usual
        while inputs.count < count { inputs.append(Side(format: format, parameters: Self.initial(kind, .input))) }
    }
    public mutating func setFormat(_ format: StreamFormat, input: Int) { inputs[input].format = format }

    private func info(_ id: UInt32, _ scope: UnitScope) -> ParameterInfo? { kind.parameters(scope).first { $0.id == id } }
    public func parameter(_ id: UInt32, _ scope: UnitScope, _ element: UInt32) throws -> Float {
        guard let info = info(id, scope) else { throw UnitError.invalidParameter }
        if kind == .matrixMixer { return (scope == .global ? global : matrix[scope] ?? [:])[element]?[id] ?? info.initial }
        try check(scope, element)
        return switch scope {
        case .global: global[0]?[id] ?? info.initial
        case .input: inputs[Int(element)].parameters[id] ?? info.initial
        case .output: output.parameters[id] ?? info.initial
        }
    }
    public mutating func setParameter(_ id: UInt32, _ scope: UnitScope, _ element: UInt32, _ value: Float) throws {
        guard info(id, scope) != nil else { throw UnitError.invalidParameter }
        if kind == .matrixMixer {
            if scope == .global { global[element, default: [:]][id] = value } else { matrix[scope, default: [:]][element, default: [:]][id] = value }
            return
        }
        try check(scope, element)
        switch scope {
        case .global: global[0]?[id] = value
        case .input: inputs[Int(element)].parameters[id] = value
        case .output: output.parameters[id] = value
        }
        guard kind == .varispeed else { return }
        // The speed and the pitch are two ways to say the same.
        if id == 0, value > 0 { global[0]?[1] = 1200 * log2(value) }
        if id == 1 { global[0]?[0] = exp2(value / 1200) }
    }
    private func check(_ scope: UnitScope, _ element: UInt32) throws {
        guard scope == .input ? element < UInt32(inputs.count) : element == 0 else { throw UnitError.invalidElement }
    }

    /// How many samples of an input go into one that comes out.
    public func step(_ input: Int) -> Double {
        let from = inputs[input].format.sampleRate, to = output.format.sampleRate
        let speed: Double = switch kind {
        case .varispeed: Double(global[0]?[0] ?? 1)
        case .spatialMixer, .mixer3D: Double(inputs[input].parameters[4] ?? 1)
        default: 1
        }
        return (speed > 0 ? speed : 1) * (from > 0 && to > 0 ? from / to : 1)
    }

    /// How loud each channel of an input is in each that goes out: first by the one that comes in.
    public func gains(_ input: Int) -> [[Float]] {
        let side = inputs[input], from = Int(side.format.channels), to = Int(output.format.channels)
        func value(_ id: UInt32) -> Float { side.parameters[id] ?? 0 }
        switch kind {
        case .multichannelMixer:
            guard value(1) != 0 else { break }
            let volume = value(0) * (output.parameters[0] ?? 1)
            var plain = Self.plain(from, to, volume)
            if to == 2 {
                // One side gets quieter the further the sound goes to the other. The whole mix has a balance as well.
                for pan in [value(2), output.parameters[2] ?? 0] {
                    let (left, right) = (min(1, 1 - pan), min(1, 1 + pan))
                    for channel in 0..<from { plain[channel][0] *= max(0, left); plain[channel][1] *= max(0, right) }
                }
            }
            return plain
        case .stereoMixer:
            // QUIRK: a fader's loudness is the third power of its value. Seen in what the unit plays, on macOS 27.0. Pinned by testMixers.
            let volume = cube(value(0)) * cube(output.parameters[0] ?? 1), pan = min(max(value(1), 0), 1)
            guard to == 2 else { return Self.plain(from, to, volume) }
            if from == 1 { return [[volume * (1 - pan).squareRoot(), volume * pan.squareRoot()]] }
            // Towards one side the other channel moves over into it, and the one of that side stays as it is.
            let away = min(1, 2 * (pan < 0.5 ? pan : 1 - pan)), stays = volume * away.squareRoot(), moves = volume * (1 - away).squareRoot()
            var gains = Array(repeating: [Float](repeating: 0, count: 2), count: from)
            gains[0] = pan < 0.5 ? [volume, 0] : [stays, moves]
            gains[1] = pan < 0.5 ? [moves, stays] : [0, volume]
            return gains
        case .spatialMixer, .mixer3D:
            guard value(5) != 0 else { break }
            let whole = pow(10, (value(3) + value(10) + value(11) + (output.parameters[3] ?? 0)) / 20)
            let far = min(max((distance[input] ?? DistanceRule()).gain(value(2)), value(6)), max(value(6), value(7)))
            // Several channels are heard at the same place.
            let volume = whole * far / Float(max(from, 1))
            guard to >= 2 else { return Self.plain(from, to, volume * Float(max(from, 1))) }
            var angle = value(2) > 0 ? value(0) : 0
            // What is behind is as far to the side as what is before.
            if abs(angle) > 90 { angle = (angle < 0 ? -1 : 1) * (180 - abs(angle)) }
            let place = min(max(45 + angle, 0), 90) * .pi / 180
            return (0..<from).map { _ in [volume * cos(place), volume * sin(place)] + [Float](repeating: 0, count: to - 2) }
        case .matrixMixer:
            let first = inputs[..<input].reduce(0) { $0 + Int($1.format.channels) }, whole = global[.max]?[0] ?? 0
            func gain(_ scope: UnitScope, _ channel: Int) -> Float {
                let values = matrix[scope]?[UInt32(channel)] ?? [:]
                return (values[1] ?? 1) == 0 ? 0 : values[0] ?? 0
            }
            return (0..<from).map { channel in
                (0..<to).map { whole * gain(.input, first + channel) * gain(.output, $0) * (global[UInt32(first + channel) << 16 | UInt32($0)]?[0] ?? 0) }
            }
        default: return Self.plain(from, to, kind.isDevice ? global[0]?[14] ?? 1 : 1)
        }
        return Self.plain(from, to, 0)
    }
    private func cube(_ value: Float) -> Float { value * value * value }
    /// One channel is heard in the first two; otherwise each goes to its own place. Two that become one are heard together.
    private static func plain(_ from: Int, _ to: Int, _ volume: Float) -> [[Float]] {
        if from == 2, to == 1 { return [[volume / 2], [volume / 2]] }
        return (0..<from).map { channel in (0..<to).map { $0 == channel || from == 1 && $0 == 1 ? volume : 0 } }
    }
}

extension AudioError {
    public static let endOfFile = AudioError(-39)
}
/// What goes wrong with audio units.
public enum UnitError {
    public static let invalidProperty = AudioError(-10879), invalidParameter = AudioError(-10878), invalidElement = AudioError(-10877), noConnection = AudioError(-10876)
    public static let tooManyFrames = AudioError(-10874), format = AudioError(-10868), uninitialized = AudioError(-10867), invalidScope = AudioError(-10866)
    public static let notWritable = AudioError(-10865), invalidValue = AudioError(-10851), notInUse = AudioError(-10850), initialized = AudioError(-10849)
}

/// Makes the sound of a unit, slice after slice. It is used by one thread at a time.
public final class UnitMixer {
    private struct Line { var resampler: Resampler?, gains: [[Float]]?, asked = 0.0, hasStarted = false }
    private var lines: [Int: Line] = [:]
    public init() {}
    /// Forgets what is under way.
    public func reset() { lines = [:] }

    /// Mixes the inputs. For each it asks for some frames, telling the time of the first in the input's own count, and gets nothing if there is no sound.
    /// A slice without any sound at all is silent.
    public func mix(_ settings: UnitSettings, frames: Int, at time: Double, pull: (_ input: Int, _ frames: Int, _ time: Double) -> [[Double]]?) -> (samples: [[Double]], isSilent: Bool) {
        let to = Int(settings.output.format.channels)
        var out = silence(to, frames), isSilent = true
        for input in settings.inputs.indices {
            guard let samples = line(input, settings, frames, time, pull) else { continue }
            let gains = settings.gains(input), before = lines[input]?.gains ?? gains
            lines[input]?.gains = gains
            for (channel, row) in gains.enumerated() where channel < samples.count {
                for target in 0..<to {
                    let end = Double(row[target]), start = channel < before.count && target < before[channel].count ? Double(before[channel][target]) : end
                    guard start != 0 || end != 0 else { continue }
                    isSilent = false
                    let source = samples[channel]
                    // A change is spread over the slice, so that it doesn't click.
                    let rise = (end - start) / Double(max(frames, 1))
                    out[target].withUnsafeMutableBufferPointer { sum in
                        if rise == 0 { for frame in 0..<frames { sum[frame] += source[frame] * end } } else {
                            for frame in 0..<frames { sum[frame] += source[frame] * (start + rise * Double(frame + 1)) }
                        }
                    }
                }
            }
        }
        return (out, isSilent)
    }
    /// The frames of one input at the speed of the output.
    private func line(_ input: Int, _ settings: UnitSettings, _ frames: Int, _ time: Double, _ pull: (Int, Int, Double) -> [[Double]]?) -> [[Double]]? {
        let step = settings.step(input), channels = Int(settings.inputs[input].format.channels)
        var line = lines[input] ?? Line()
        defer { lines[input] = line }
        if step == 1, line.resampler == nil { return pull(input, frames, time) }
        if line.resampler?.channels != channels { line.resampler = Resampler(channels: channels, step: step) }
        line.resampler!.step = step
        if !line.hasStarted { (line.hasStarted, line.asked) = (true, (time * step).rounded()) }
        let short = line.resampler!.shortage(for: frames)
        var hasSound = false
        if short > 0 {
            let more = pull(input, short, line.asked)
            hasSound = more != nil
            line.asked += Double(short)
            line.resampler!.push(more ?? silence(channels, short))
        }
        var samples = line.resampler!.pull(frames)
        for channel in samples.indices where samples[channel].count < frames { samples[channel] += [Double](repeating: 0, count: frames - samples[channel].count) }
        return hasSound || short == 0 ? samples : nil
    }
}
