#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Discrete Fourier and cosine transforms, worked in double precision whatever the precision of the data.
///
/// The conventions are vDSP's: a forward transform is not scaled and neither is its inverse; a real transform of n
/// points is held as n / 2 complex numbers and leaves twice the transform, with the real part of the Nyquist term
/// where the imaginary part of the first would be.
public enum Fourier {
    /// The transform of `count` complex points in place, `real` and `imaginary` side by side in memory of their own.
    /// `sign` is -1 forward and +1 back. A count that is a power of two is done by halves; any other, term by term.
    public static func transform(_ re: UnsafeMutablePointer<Double>, _ im: UnsafeMutablePointer<Double>, count n: Int,
                                            sign: Double) {
        if n <= 1 { return }
        if n & (n - 1) == 0 {
            var j = 0
            for i in 1..<n {
                var bit = n >> 1
                while j & bit != 0 {
                    j ^= bit
                    bit >>= 1
                }
                j |= bit
                if i < j {
                    (re[i], re[j]) = (re[j], re[i])
                    (im[i], im[j]) = (im[j], im[i])
                }
            }
            var length = 2
            while length <= n {
                let angle = sign * 2 * Double.pi / Double(length), half = length / 2
                var i = 0
                while i < n {
                    for k in 0..<half {
                        let wr = cos(angle * Double(k)), wi = sin(angle * Double(k))
                        let a = i + k, b = a + half
                        let vr = re[b] * wr - im[b] * wi, vi = re[b] * wi + im[b] * wr
                        (re[b], im[b]) = (re[a] - vr, im[a] - vi)
                        (re[a], im[a]) = (re[a] + vr, im[a] + vi)
                    }
                    i += length
                }
                length <<= 1
            }
            return
        }
        let out = UnsafeMutablePointer<Double>.allocate(capacity: 2 * n)
        defer { out.deallocate() }
        for k in 0..<n {
            var sr = 0.0, si = 0.0
            for j in 0..<n {
                let angle = sign * 2 * Double.pi * Double(k * j % n) / Double(n), wr = cos(angle), wi = sin(angle)
                sr += re[j] * wr - im[j] * wi
                si += re[j] * wi + im[j] * wr
            }
            (out[k], out[n + k]) = (sr, si)
        }
        re.update(from: out, count: n)
        im.update(from: out + n, count: n)
    }

    /// Memory for `count` complex numbers, handed to `body` as the two arrays.
    public static func withScratch(_ count: Int, _ body: (UnsafeMutablePointer<Double>, UnsafeMutablePointer<Double>) -> Void) {
        let memory = UnsafeMutablePointer<Double>.allocate(capacity: 2 * max(count, 1))
        defer { memory.deallocate() }
        body(memory, memory + count)
    }

    /// The transform of `count` complex numbers, forward when `forward`.
    @inlinable public static func complex<T: Real>(_ input: Split<T>, _ ia: Int, into output: Split<T>, _ ic: Int, count: Int,
                                                   forward: Bool) {
        withScratch(count) { re, im in
            for k in 0..<count { (re[k], im[k]) = (Double(input.real[k * ia]), Double(input.imaginary[k * ia])) }
            transform(re, im, count: count, sign: forward ? -1 : 1)
            for k in 0..<count { output[k * ic] = (T(re[k]), T(im[k])) }
        }
    }

    /// The transform of `count` real numbers held as `count / 2` complex, or back from its packed result.
    @inlinable public static func real<T: Real>(_ input: Split<T>, _ ia: Int, into output: Split<T>, _ ic: Int, count: Int,
                                                forward: Bool) {
        let half = count / 2
        withScratch(count) { re, im in
            for k in 0..<count { im[k] = 0 }
            if forward {
                for k in 0..<half { (re[2 * k], re[2 * k + 1]) = (Double(input.real[k * ia]), Double(input.imaginary[k * ia])) }
                transform(re, im, count: count, sign: -1)
                if half > 0 { output[0] = (T(2 * re[0]), T(2 * re[half])) }
                for k in 1..<max(half, 1) { output[k * ic] = (T(2 * re[k]), T(2 * im[k])) }
            } else {
                if half > 0 { (re[0], re[half]) = (Double(input.real[0]), Double(input.imaginary[0])) }
                for k in 1..<max(half, 1) {
                    (re[k], im[k]) = (Double(input.real[k * ia]), Double(input.imaginary[k * ia]))
                    (re[count - k], im[count - k]) = (re[k], -im[k])
                }
                transform(re, im, count: count, sign: 1)
                for k in 0..<half { output[k * ic] = (T(re[2 * k]), T(re[2 * k + 1])) }
            }
        }
    }

    /// The transform of `rows` rows of `columns` complex numbers, along the rows and then down the columns. A row
    /// stride of zero means the rows follow one another.
    @inlinable public static func complex2D<T: Real>(_ input: Split<T>, _ ia0: Int, _ ia1: Int, into output: Split<T>, _ ic0: Int,
                                                     _ ic1: Int, columns: Int, rows: Int, forward: Bool) {
        let ia1 = ia1 == 0 ? ia0 * columns : ia1, ic1 = ic1 == 0 ? ic0 * columns : ic1
        let sign: Double = forward ? -1 : 1
        withScratch(rows * columns) { re, im in
            for r in 0..<rows {
                for c in 0..<columns {
                    let i = r * ia1 + c * ia0
                    (re[r * columns + c], im[r * columns + c]) = (Double(input.real[i]), Double(input.imaginary[i]))
                }
            }
            for r in 0..<rows { transform(re + r * columns, im + r * columns, count: columns, sign: sign) }
            withScratch(rows) { lineRe, lineIm in
                for c in 0..<columns {
                    for r in 0..<rows { (lineRe[r], lineIm[r]) = (re[r * columns + c], im[r * columns + c]) }
                    transform(lineRe, lineIm, count: rows, sign: sign)
                    for r in 0..<rows { (re[r * columns + c], im[r * columns + c]) = (lineRe[r], lineIm[r]) }
                }
            }
            for r in 0..<rows {
                for c in 0..<columns { output[r * ic1 + c * ic0] = (T(re[r * columns + c]), T(im[r * columns + c])) }
            }
        }
    }

    /// The transform of `pairs` complex numbers held as pairs, or of twice as many real numbers held the same way
    /// and packed as the real transform packs them.
    @inlinable public static func interleaved<T: Real>(_ input: UnsafePointer<T>, into output: UnsafeMutablePointer<T>, pairs: Int,
                                                       real isReal: Bool, forward: Bool) {
        let memory = UnsafeMutablePointer<T>.allocate(capacity: 4 * max(pairs, 1))
        defer { memory.deallocate() }
        let from = Split(real: memory, imaginary: memory + pairs), to = Split(real: memory + 2 * pairs, imaginary: memory + 3 * pairs)
        Split.split(input, 2, into: from, 1, count: UInt(pairs))
        if isReal {
            real(from, 1, into: to, 1, count: 2 * pairs, forward: forward)
        } else {
            complex(from, 1, into: to, 1, count: pairs, forward: forward)
        }
        Split.join(to, 1, into: output, 2, count: UInt(pairs))
    }

    /// Whether a setup can be made for a length: a power of two, or 3, 5 or 15 times a power of two that is at least
    /// 8, or 16 for a real transform. A length of 0 passes; a real transform needs at least 2 points.
    // QUIRK: observed on macOS 27.0 by asking for a setup of every length from 0 to 9000: beside the documented
    // lengths, the powers of two below the floor and 0 are accepted, and in single precision so are 60, 90 and 180
    // (complex) and 120, 180 and 360 (real). Pinned by the setup lengths in Tests/main.m.
    public static func accepts(length: UInt, real: Bool, single: Bool) -> Bool {
        if length == 0 { return true }
        if single && (real ? [120, 180, 360] : [60, 90, 180]).contains(length) { return true }
        var odd = length, twos = 0
        while odd % 2 == 0 {
            odd /= 2
            twos += 1
        }
        if odd == 1 { return !real || twos >= 1 }
        return (odd == 3 || odd == 5 || odd == 15) && twos >= (real ? 4 : 3)
    }

    /// Whether a cosine transform of a kind (2, 3 or 4) can be made for a length: 1, 3, 5 or 15 times a power of two
    /// that is at least 16.
    public static func acceptsCosine(length: UInt, kind: Int32) -> Bool {
        kind >= 2 && kind <= 4 && length != 0 && length % 16 == 0 && accepts(length: length, real: true, single: false)
    }

    /// The cosine transform of kind 2, 3 or 4 of `count` values, not scaled.
    public static func cosine(_ input: UnsafePointer<Float>, into output: UnsafeMutablePointer<Float>, count n: Int, kind: Int32) {
        let out = UnsafeMutablePointer<Double>.allocate(capacity: max(n, 1))
        defer { out.deallocate() }
        let unit = Double.pi / Double(n)
        for k in 0..<n {
            var sum = 0.0
            for j in 0..<n {
                let x = Double(input[j])
                switch kind {
                case 2: sum += x * cos(unit * (Double(j) + 0.5) * Double(k))
                case 3: sum += j == 0 ? x / 2 : x * cos(unit * Double(j) * (Double(k) + 0.5))
                default: sum += x * cos(unit * (Double(j) + 0.5) * (Double(k) + 0.5))
                }
            }
            out[k] = sum
        }
        for k in 0..<n { output[k] = Float(out[k]) }
    }
}

/// What a transform was set up for: its length, its direction or kind, and whether it is of real numbers.
public final class TransformSetup {
    /// What the setup transforms.
    public enum Kind: Sendable { case complex, real, cosine }

    /// How many points.
    public let length: Int
    /// 1 forward and -1 back, or the kind of a cosine transform.
    public let direction: Int32
    /// The transform.
    public let kind: Kind

    /// A setup of a length, direction and kind.
    public init(length: Int, direction: Int32, kind: Kind) {
        (self.length, self.direction, self.kind) = (length, direction, kind)
    }
}
