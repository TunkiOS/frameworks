#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

/// Reads a stream of samples at another speed, over a windowed sinc. The first sample out is the first one in: before the stream
/// starts and after it ends there is silence.
public struct Resampler {
    private static let crossings = 16, phases = 512
    /// The sinc from its middle outwards under a Kaiser window, `phases` values between one zero and the next.
    private static let kernel: [Double] = {
        func bessel(_ x: Double) -> Double {
            var sum = 1.0, term = 1.0, k = 1.0
            while term > sum * 1e-12 {
                term *= (x / (2 * k)) * (x / (2 * k))
                sum += term
                k += 1
            }
            return sum
        }
        let shape = 9.0, count = crossings * phases
        return (0...count + 1).map { index in
            guard index > 0 else { return 1 }
            guard index % phases != 0, index < count else { return 0 }
            let x = Double(index) / Double(phases), place = x / Double(crossings)
            return sin(.pi * x) / (.pi * x) * bessel(shape * (1 - place * place).squareRoot()) / bessel(shape)
        }
    }()

    public let channels: Int
    /// How many samples go in for one that comes out. It may change between two pulls.
    public var step: Double
    /// Samples at hand, `first` of them being the one at `origin` of the stream.
    private var held: [[Double]], origin: Int, taken = 0
    private var position = 0.0
    private var isEnded = false

    public init(channels: Int, step: Double) {
        (self.channels, self.step) = (channels, step)
        origin = -Self.crossings
        held = Array(repeating: [Double](repeating: 0, count: Self.crossings), count: channels)
    }

    /// Samples go by untouched as long as they come out as fast as they went in.
    private var isPlain: Bool { step == 1 && position == position.rounded(.down) }
    private var scale: Double { step > 1 ? 1 / step : 1 }
    private var reach: Int { isPlain ? 0 : Int((Double(Self.crossings) / scale).rounded(.up)) }

    public mutating func push(_ samples: [[Double]]) {
        guard !isEnded else { return }
        for channel in 0..<channels { held[channel] += samples[channel] }
        taken += samples.first?.count ?? 0
    }
    /// Says that nothing more will come.
    public mutating func end() { isEnded = true }
    public var isFinished: Bool { isEnded && position + 1e-7 >= Double(taken) }

    /// How many more samples are needed for as many to come out.
    public func shortage(for frames: Int) -> Int {
        guard frames > 0, !isEnded else { return 0 }
        return max(0, Int(position + Double(frames - 1) * step) + reach + 1 - taken)
    }

    /// As many samples as there can be now, up to a number of them.
    public mutating func pull(_ limit: Int) -> [[Double]] {
        var out = Array(repeating: [Double](), count: channels)
        guard channels > 0 else { return out }
        for channel in 0..<channels { out[channel].reserveCapacity(min(limit, 1 << 16)) }
        let reach = reach, scale = scale, plain = isPlain
        var count = 0
        while count < limit {
            let whole = Int(position)
            guard isEnded ? position + 1e-7 < Double(taken) : whole + reach < taken else { break }
            if plain {
                for channel in 0..<channels { out[channel].append(held[channel][whole - origin]) }
            } else {
                let part = position - Double(whole)
                let from = max(origin, whole - reach + 1), to = min(taken - 1, whole + reach)
                for channel in 0..<channels {
                    var sum = 0.0
                    held[channel].withUnsafeBufferPointer { samples in
                        Self.kernel.withUnsafeBufferPointer { kernel in
                            for index in from...max(from, to) where index - origin < samples.count {
                                let place = abs(Double(index - whole) - part) * scale * Double(Self.phases), low = Int(place)
                                guard low < Self.crossings * Self.phases else { continue }
                                sum += samples[index - origin] * (kernel[low] + (kernel[low + 1] - kernel[low]) * (place - Double(low)))
                            }
                        }
                    }
                    out[channel].append(sum * scale)
                }
            }
            position += step
            count += 1
        }
        // What lies behind the kernel is not looked at again.
        let spent = min(Int(position), taken) - Int(Double(Self.crossings) * max(1, step)) - 1 - origin
        if spent > 1024 {
            for channel in 0..<channels { held[channel].removeFirst(spent) }
            origin += spent
        }
        return out
    }

    /// A whole recording at another speed.
    public static func convert(_ samples: [[Double]], step: Double) -> [[Double]] {
        var resampler = Resampler(channels: samples.count, step: step)
        resampler.push(samples)
        resampler.end()
        return resampler.pull(.max / 2)
    }
}
