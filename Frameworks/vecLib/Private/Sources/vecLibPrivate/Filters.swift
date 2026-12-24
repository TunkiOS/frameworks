/// Filters: sections of two poles and two zeros in a row, the same over several channels, the difference equation,
/// decimation, and filters over an image.
///
/// A section's five coefficients are b0, b1, b2, a1, a2, so that
/// y[n] = b0 x[n] + b1 x[n-1] + b2 x[n-2] - a1 y[n-1] - a2 y[n-2].
public enum Filter {
    /// Runs `sections` sections over a signal. `delay` holds 2 * sections + 2 values: x[n-2] and x[n-1] of the first
    /// section's input, then y[n-2] and y[n-1] of each section's output, which is the next one's input.
    @inlinable public static func biquad<T: Real>(coefficients: UnsafePointer<Double>, sections: Int, delay: UnsafeMutablePointer<T>,
                                                  _ x: UnsafePointer<T>, _ ix: Int, into y: UnsafeMutablePointer<T>, _ iy: Int,
                                                  count: UInt) {
        for n in 0..<Int(count) {
            var value = x[n * ix], i0 = delay[1], i1 = delay[0]
            delay[0] = i0
            delay[1] = value
            for m in 0..<sections {
                let c = coefficients + 5 * m
                let o0 = delay[2 * m + 3], o1 = delay[2 * m + 2]
                let sum = c[0] * Double(value) + c[1] * Double(i0) + c[2] * Double(i1) - c[3] * Double(o0) - c[4] * Double(o1)
                let out = T(sum)
                delay[2 * m + 2] = o0
                delay[2 * m + 3] = out
                (i0, i1, value) = (o0, o1, out)
            }
            y[n * iy] = value
        }
    }

    /// The first two outputs are given; each of the next `count` is
    /// a[n] b0 + a[n-1] b1 + a[n-2] b2 - c[n-1] b3 - c[n-2] b4.
    @inlinable public static func difference<T: Real>(_ a: UnsafePointer<T>, _ ia: Int, coefficients b: UnsafePointer<T>,
                                                      into c: UnsafeMutablePointer<T>, _ ic: Int, count: UInt) {
        for n in 2..<Int(count) + 2 {
            let feedForward = a[n * ia] * b[0] + a[(n - 1) * ia] * b[1] + a[(n - 2) * ia] * b[2]
            c[n * ic] = feedForward - c[(n - 1) * ic] * b[3] - c[(n - 2) * ic] * b[4]
        }
    }

    /// Every `factor`th output of a filter of `taps` coefficients.
    @inlinable public static func decimate<T: Real>(_ a: UnsafePointer<T>, factor: Int, filter f: UnsafePointer<T>,
                                                    into c: UnsafeMutablePointer<T>, count: UInt, taps: UInt) {
        for n in 0..<Int(count) {
            var sum: T = 0
            for p in 0..<Int(taps) { sum += a[n * factor + p] * f[p] }
            c[n] = sum
        }
    }

    /// A filter of `p` rows and `q` columns over an image of `rows` by `columns`. The border it can't reach is zero.
    @inlinable public static func image<T: Real>(_ a: UnsafePointer<T>, rows: UInt, columns: UInt, filter f: UnsafePointer<T>,
                                                 into c: UnsafeMutablePointer<T>, p: UInt, q: UInt) {
        let (rows, columns, p, q) = (Int(rows), Int(columns), Int(p), Int(q))
        let hp = p / 2, hq = q / 2
        for r in 0..<rows {
            for col in 0..<columns {
                if r < hp || r + hp >= rows || col < hq || col + hq >= columns {
                    c[r * columns + col] = 0
                    continue
                }
                var sum: T = 0
                for i in 0..<p {
                    for j in 0..<q { sum += a[(r + i - hp) * columns + (col + j - hq)] * f[i * q + j] }
                }
                c[r * columns + col] = sum
            }
        }
    }
}

/// The coefficients of sections in a row.
public final class BiquadSetup {
    /// How many sections.
    public let sections: Int
    /// Five coefficients for each.
    public let coefficients: UnsafeMutablePointer<Double>

    /// A setup that keeps a copy of the coefficients.
    public init(coefficients: UnsafePointer<Double>, sections: Int) {
        self.sections = sections
        self.coefficients = .allocate(capacity: max(sections * 5, 1))
        self.coefficients.update(from: coefficients, count: sections * 5)
    }

    deinit { coefficients.deallocate() }
}

/// Sections in a row over several channels, with the delays of each channel kept here.
public final class MultichannelBiquadSetup<T: Real> {
    /// How many sections.
    public let sections: Int
    /// How many channels.
    public let channels: Int
    /// The coefficients channel by channel and, within one, section by section.
    public let coefficients: UnsafeMutablePointer<Double>
    /// 2 * sections + 2 delays for each channel.
    public let delays: UnsafeMutablePointer<T>

    /// A setup from coefficients given section by section and, within one, channel by channel.
    public init(coefficients given: UnsafePointer<Double>, sections: Int, channels: Int) {
        (self.sections, self.channels) = (sections, channels)
        coefficients = .allocate(capacity: max(sections * channels * 5, 1))
        for c in 0..<channels {
            for m in 0..<sections { (coefficients + (c * sections + m) * 5).update(from: given + (m * channels + c) * 5, count: 5) }
        }
        let count = channels * (2 * sections + 2)
        delays = .allocate(capacity: max(count, 1))
        delays.initialize(repeating: 0, count: count)
    }

    deinit {
        coefficients.deallocate()
        delays.deallocate()
    }

    /// Filters each channel's signal.
    @inlinable public func run(_ x: UnsafePointer<UnsafePointer<T>>, _ ix: Int, into y: UnsafePointer<UnsafeMutablePointer<T>>, _ iy: Int,
                               count: UInt) {
        for c in 0..<channels {
            Filter.biquad(coefficients: coefficients + c * sections * 5, sections: sections, delay: delays + c * (2 * sections + 2),
                          x[c], ix, into: y[c], iy, count: count)
        }
    }
}
