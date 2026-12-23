/// A moment, by the samples of a device and by the host's clock.
public struct Moment: Equatable, Sendable {
    public var sample: Double, host: UInt64
    public init(sample: Double, host: UInt64) { (self.sample, self.host) = (sample, host) }
}

/// How the samples of a device that runs go along with the host's clock.
public struct Timeline: Equatable, Sendable {
    /// The last moment that was seen for certain.
    public var anchor: Moment
    let ticksPerSample: Double
    public init(anchor: Moment, rate: Double, frequency: Double) { (self.anchor, ticksPerSample) = (anchor, frequency / rate) }

    public func moment(sample: Double) -> Moment {
        let host = Double(anchor.host) + (sample - anchor.sample) * ticksPerSample
        return Moment(sample: sample, host: host > 0 ? UInt64(host) : 0)
    }
    public func moment(host: UInt64) -> Moment {
        let ticks = host >= anchor.host ? Double(host - anchor.host) : -Double(anchor.host - host)
        return Moment(sample: anchor.sample + ticks / ticksPerSample, host: host)
    }
    /// The first moment that something can start at: the one asked for, or now if that is over.
    public func start(_ wanted: Moment, now: UInt64) -> Moment {
        let current = moment(host: now)
        return wanted.sample < current.sample ? current : wanted
    }
}

/// Whole numbers of ticks of a clock as nanoseconds, and back, without an overflow in between.
public struct ClockRatio: Sendable {
    let numerator: UInt64, denominator: UInt64
    /// A tick is `numerator / denominator` nanoseconds.
    public init(numerator: UInt32, denominator: UInt32) { (self.numerator, self.denominator) = (UInt64(numerator), UInt64(denominator)) }

    public var frequency: Double { 1e9 * Double(denominator) / Double(numerator) }
    public func nanoseconds(ticks: UInt64) -> UInt64 { Self.scale(ticks, numerator, denominator) }
    public func ticks(nanoseconds: UInt64) -> UInt64 { Self.scale(nanoseconds, denominator, numerator) }
    private static func scale(_ value: UInt64, _ multiplier: UInt64, _ divisor: UInt64) -> UInt64 {
        let product = value.multipliedFullWidth(by: multiplier)
        return product.high < divisor ? divisor.dividingFullWidth(product).quotient : .max
    }
}

/// Samples between a device that asks for any number of frames and programs that work in cycles of one size.
public struct CycleBuffer {
    private var samples: [Float], start = 0, end = 0
    private let channels: Int
    public init(channels: Int, capacity: Int) { (self.channels, samples) = (channels, [Float](repeating: 0, count: capacity * channels)) }
    public var frames: Int { (end - start) / channels }

    /// Fills a device's buffer. Whenever there are no samples left, a cycle makes the next ones, over zeros.
    public mutating func play(_ output: UnsafeMutableBufferPointer<Float>, frames: Int, cycle: (UnsafeMutableBufferPointer<Float>) -> Void) {
        var done = 0
        while done < output.count {
            if start == end {
                (start, end) = (0, min(frames * channels, samples.count))
                samples.withUnsafeMutableBufferPointer { all in
                    let part = UnsafeMutableBufferPointer(rebasing: all[0..<end])
                    part.update(repeating: 0)
                    cycle(part)
                }
            }
            let count = min(end - start, output.count - done)
            for index in 0..<count { output[done + index] = samples[start + index] }
            start += count
            done += count
        }
    }
    /// Takes what a device recorded, and hands it on in cycles once there are enough samples for one.
    public mutating func record(_ input: UnsafeBufferPointer<Float>, frames: Int, cycle: (UnsafeMutableBufferPointer<Float>) -> Void) {
        let size = min(frames * channels, samples.count)
        for sample in input {
            samples[end] = sample
            end += 1
            guard end >= size else { continue }
            samples.withUnsafeMutableBufferPointer { cycle(UnsafeMutableBufferPointer(rebasing: $0[0..<size])) }
            end = 0
        }
    }
}
