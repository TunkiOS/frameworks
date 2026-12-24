#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Convolution: kernels of integers with a divisor, or of floats, with a bias or without, a kernel for each channel,
/// kernels that separate into a row and a column, and the box and tent blurs.
///
/// A kernel is laid over the picture as it is, not turned about: the weight at row i and column j is for the source
/// pixel i - height/2 rows and j - width/2 columns from the one under the kernel's center. Where the kernel hangs
/// over the picture's edge, the edge mode says what to do: copy the source pixel, read a background color outside,
/// repeat the nearest edge pixel, or leave the outside weights out and scale the sum by all the weight over the
/// weight used.
///
/// A kernel of integers gives (sum + bias) / divisor, rounded down; the functions without a bias use half the
/// divisor, which rounds to the nearest. A kernel of floats over 8-bit pixels rounds sum + bias to the nearest.
public enum Convolution {
    /// What a channel is.
    public enum Sample { case byte, float, half }

    enum Edge { case copy, background, extend, truncate }

    struct Job {
        var sample: Sample
        var channels: Int
        var leaveAlpha = false
        var edge = Edge.copy
        var height: Int
        var width: Int
        /// height * width weights for each channel, for kernels that don't separate.
        var kernels: [[Double]] = []
        /// Or a row and a column that every channel shares.
        var isSeparable = false
        var across: [Double] = []
        var down: [Double] = []
        /// The sum of each channel's weights.
        var total = [Double](repeating: 0, count: 4)
        var bias = [Double](repeating: 0, count: 4)
        /// Zero for kernels of floats.
        var divisor = [Double](repeating: 0, count: 4)
        var background: [Double]

        @inline(__always) func load(_ plane: Plane, _ x: Int, _ y: Int, _ c: Int) -> Double {
            let index = x * channels + c
            switch sample {
            case .byte: return Double(plane.row(y, as: UInt8.self)[index])
            case .float: return Double(plane.row(y, as: Float.self)[index])
            case .half: return Double(halfToFloat(plane.row(y, as: UInt16.self)[index]))
            }
        }

        @inline(__always) func store(_ plane: Plane, _ x: Int, _ y: Int, _ c: Int, _ value: Double) {
            let index = x * channels + c
            switch sample {
            case .byte: plane.row(y, as: UInt8.self)[index] = value <= 0 ? 0 : value >= 255 ? 255 : UInt8(value)
            case .float: plane.row(y, as: Float.self)[index] = Float(value)
            case .half: plane.row(y, as: UInt16.self)[index] = floatToHalf(Float(value))
            }
        }

        /// A channel's value from its weighted sum.
        @inline(__always) func finish(_ c: Int, _ sum: Double) -> Double {
            if divisor[c] != 0 { return ((sum + bias[c]) / divisor[c]).rounded(.down) }
            if sample == .byte { return (sum + bias[c] + 0.5).rounded(.down) }
            return sum + bias[c]
        }
    }

    static func edge(_ flags: UInt32) -> Edge? {
        var edge: Edge?, count = 0
        for (flag, mode) in [(Flag.copyInPlace, Edge.copy), (Flag.backgroundColorFill, .background), (Flag.edgeExtend, .extend),
                             (Flag.truncateKernel, .truncate)] where flags & flag != 0 {
            edge = mode
            count += 1
        }
        return count == 1 ? edge : nil
    }

    @inline(__always) static func clamped(_ value: Int, _ limit: Int) -> Int { value < 0 ? 0 : value >= limit ? limit - 1 : value }

    /// A kernel for each channel.
    static func general(_ job: Job, _ src: Plane, _ dest: Plane, _ ox: Int, _ oy: Int) {
        let W = src.width, H = src.height, rx = job.width / 2, ry = job.height / 2
        for y in 0..<dest.height {
            for x in 0..<dest.width {
                let cx = x + ox, cy = y + oy
                let inside = cx - rx >= 0 && cx + rx < W && cy - ry >= 0 && cy + ry < H
                for c in 0..<job.channels {
                    if (c == 0 && job.leaveAlpha) || (!inside && job.edge == .copy) {
                        job.store(dest, x, y, c, job.load(src, cx, cy, c))
                        continue
                    }
                    var sum = 0.0, used = 0.0
                    // Kernels of floats over 8-bit pixels add up in single precision.
                    var single: Float = 0
                    job.kernels[c].withUnsafeBufferPointer { kernel in
                        for i in 0..<job.height {
                            let sy = cy + i - ry
                            for j in 0..<job.width {
                                let sx = cx + j - rx
                                let weight = kernel[i * job.width + j], value: Double
                                if inside || (sx >= 0 && sx < W && sy >= 0 && sy < H) {
                                    value = job.load(src, sx, sy, c)
                                } else if job.edge == .extend {
                                    value = job.load(src, clamped(sx, W), clamped(sy, H), c)
                                } else if job.edge == .background {
                                    value = job.background[c]
                                } else {
                                    continue
                                }
                                sum += weight * value
                                single += Float(weight) * Float(value)
                                used += weight
                            }
                        }
                    }
                    if job.sample == .byte && job.divisor[c] == 0 { sum = Double(single) }
                    if !inside && job.edge == .truncate && used != 0 { sum = sum * job.total[c] / used }
                    job.store(dest, x, y, c, job.finish(c, sum))
                }
            }
        }
    }

    /// A kernel that separates: across every source row the result needs, then down those rows.
    static func separable(_ job: Job, _ src: Plane, _ dest: Plane, _ ox: Int, _ oy: Int) {
        let W = src.width, H = src.height, rx = job.width / 2, ry = job.height / 2
        let dw = dest.width, dh = dest.height, ch = job.channels
        if dw == 0 || dh == 0 { return }
        // Source rows from `first` on, some of them outside.
        let first = oy - ry, rows = dh + 2 * ry
        let sumX = job.across.reduce(0, +), sumY = job.down.reduce(0, +)
        var across = [Double](repeating: 0, count: rows * dw * ch)
        var usedX = [Double](repeating: 0, count: dw)
        for x in 0..<dw {
            let cx = x + ox
            var used = 0.0
            for j in 0..<job.width where cx + j - rx >= 0 && cx + j - rx < W { used += job.across[j] }
            usedX[x] = used
        }
        for r in 0..<rows {
            var sy = first + r
            let out = r * dw * ch
            if sy < 0 || sy >= H {
                if job.edge == .extend {
                    sy = clamped(sy, H)
                } else {
                    // Only the background mode reads these rows.
                    for x in 0..<dw { for c in 0..<ch { across[out + x * ch + c] = job.background[c] * sumX } }
                    continue
                }
            }
            for x in 0..<dw {
                let cx = x + ox
                let inside = cx - rx >= 0 && cx + rx < W
                for c in 0..<ch {
                    var sum = 0.0
                    for j in 0..<job.width {
                        let sx = cx + j - rx
                        let value: Double
                        if inside || (sx >= 0 && sx < W) {
                            value = job.load(src, sx, sy, c)
                        } else if job.edge == .extend {
                            value = job.load(src, clamped(sx, W), sy, c)
                        } else if job.edge == .background {
                            value = job.background[c]
                        } else {
                            continue
                        }
                        sum += job.across[j] * value
                    }
                    across[out + x * ch + c] = sum
                }
            }
        }
        for y in 0..<dh {
            let cy = y + oy
            let insideY = cy - ry >= 0 && cy + ry < H
            var usedY = 0.0
            for i in 0..<job.height where cy + i - ry >= 0 && cy + i - ry < H { usedY += job.down[i] }
            for x in 0..<dw {
                let cx = x + ox
                let inside = insideY && cx - rx >= 0 && cx + rx < W
                for c in 0..<ch {
                    if (c == 0 && job.leaveAlpha) || (!inside && job.edge == .copy) {
                        job.store(dest, x, y, c, job.load(src, cx, cy, c))
                        continue
                    }
                    var sum = 0.0
                    for i in 0..<job.height {
                        let sy = cy + i - ry
                        if job.edge == .truncate && (sy < 0 || sy >= H) { continue }
                        sum += job.down[i] * across[((y + i) * dw + x) * ch + c]
                    }
                    if !inside && job.edge == .truncate {
                        let used = usedX[x] * usedY
                        if used != 0 { sum = sum * (sumX * sumY) / used }
                    }
                    job.store(dest, x, y, c, job.finish(c, sum))
                }
            }
        }
    }

    /// Checks what every function checks, and runs a job.
    static func run(_ job: Job, _ src: Plane?, _ dest: Plane?, _ ox: Int, _ oy: Int, _ flags: UInt32) -> Int {
        var job = job
        guard let src, let dest, src.data != nil, dest.data != nil else { return Failure.nullPointerArgument }
        if ox < 0 || ox > src.width { return Failure.invalidOffsetX }
        if oy < 0 || oy > src.height { return Failure.invalidOffsetY }
        if ox + dest.width > src.width || oy + dest.height > src.height { return Failure.roiLargerThanInputBuffer }
        if job.height < 1 || job.width < 1 || job.height & 1 == 0 || job.width & 1 == 0 { return Failure.invalidKernelSize }
        guard let edge = edge(flags) else { return Failure.invalidEdgeStyle }
        if flags & Flag.getTempBufferSize != 0 { return 0 }
        job.edge = edge
        job.leaveAlpha = job.channels == 4 && flags & Flag.leaveAlphaUnchanged != 0
        if job.isSeparable { separable(job, src, dest, ox, oy) } else { general(job, src, dest, ox, oy) }
        return Failure.none
    }

    /// A background color as a job takes it. Without one it is zero.
    public static func background(bytes: UnsafePointer<UInt8>?, channels: Int) -> [Double] {
        (0..<4).map { c in c < channels ? bytes.map { Double($0[c]) } ?? 0 : 0 }
    }
    /// A background color from floats.
    public static func background(floats: UnsafePointer<Float>?, channels: Int) -> [Double] {
        (0..<4).map { c in c < channels ? floats.map { Double($0[c]) } ?? 0 : 0 }
    }
    /// A background color from half floats.
    public static func background(halves: UnsafePointer<UInt16>?, channels: Int) -> [Double] {
        (0..<4).map { c in c < channels ? halves.map { Double(halfToFloat($0[c])) } ?? 0 : 0 }
    }
    /// A background of one value, for a plane.
    public static func background(_ value: Double) -> [Double] { [value, 0, 0, 0] }
    /// A background of one half float, for a plane.
    public static func background(half: UInt16) -> [Double] { [Double(halfToFloat(half)), 0, 0, 0] }

    /// Kernels of integers over 8-bit pixels, one for each channel, each with its divisor and bias.
    public static func integer(_ src: Plane?, _ dest: Plane?, x: Int, y: Int, kernels: [UnsafePointer<Int16>?], height: Int, width: Int,
                               divisors: [Int32], biases: [Int32], background: [Double], channels: Int, flags: UInt32) -> Int {
        var job = Job(sample: .byte, channels: channels, height: height, width: width, background: background)
        for c in 0..<channels {
            guard let kernel = kernels[c] else { return Failure.nullPointerArgument }
            let weights = (0..<max(height * width, 0)).map { Double(kernel[$0]) }
            job.total[c] = weights.reduce(0, +)
            job.kernels.append(weights)
            job.divisor[c] = divisors[c] != 0 ? Double(divisors[c]) : 1
            job.bias[c] = Double(biases[c])
        }
        return run(job, src, dest, x, y, flags)
    }

    /// One kernel of integers for every channel. Without a bias, half the divisor is used.
    public static func integer(_ src: Plane?, _ dest: Plane?, x: Int, y: Int, kernel: UnsafePointer<Int16>?, height: Int, width: Int,
                               divisor: Int32, bias: Int32?, background: [Double], channels: Int, flags: UInt32) -> Int {
        integer(src, dest, x: x, y: y, kernels: .init(repeating: kernel, count: 4), height: height, width: width,
                divisors: .init(repeating: divisor, count: 4), biases: .init(repeating: bias ?? divisor / 2, count: 4),
                background: background, channels: channels, flags: flags)
    }

    /// One kernel of floats for every channel.
    public static func float(_ src: Plane?, _ dest: Plane?, x: Int, y: Int, kernel: UnsafePointer<Float>?, height: Int, width: Int,
                             bias: Float, _ sample: Sample, channels: Int, background: [Double], flags: UInt32) -> Int {
        guard let kernel else { return Failure.nullPointerArgument }
        var job = Job(sample: sample, channels: channels, height: height, width: width, background: background)
        let weights = (0..<max(height * width, 0)).map { Double(kernel[$0]) }
        let total = weights.reduce(0, +)
        for c in 0..<channels {
            job.kernels.append(weights)
            job.total[c] = total
            job.bias[c] = Double(bias)
        }
        return run(job, src, dest, x, y, flags)
    }

    /// A kernel of floats that separates: one row across and one column down.
    public static func separable(_ src: Plane?, _ dest: Plane?, x: Int, y: Int, across: UnsafePointer<Float>?, width: Int,
                                 down: UnsafePointer<Float>?, height: Int, bias: Float, _ sample: Sample, channels: Int,
                                 background: [Double], flags: UInt32) -> Int {
        guard let across, let down else { return Failure.nullPointerArgument }
        var job = Job(sample: sample, channels: channels, height: height, width: width, background: background)
        job.across = (0..<width).map { Double(across[$0]) }
        job.down = (0..<height).map { Double(down[$0]) }
        job.isSeparable = true
        for c in 0..<channels { job.bias[c] = Double(bias) }
        return run(job, src, dest, x, y, flags)
    }

    /// The box blur, whose every weight is one, or the tent blur, whose weights rise to the center and fall again,
    /// across and down. The sums are divided by all the weight and rounded.
    public static func blur(_ src: Plane?, _ dest: Plane?, x: Int, y: Int, height: Int, width: Int, background: [Double], channels: Int,
                            tent: Bool, flags: UInt32) -> Int {
        if height & 1 == 0 || width & 1 == 0 { return Failure.invalidKernelSize }
        var job = Job(sample: .byte, channels: channels, height: height, width: width, background: background)
        job.isSeparable = true
        job.across = (0..<width).map { tent ? Double(width / 2 + 1) - abs(Double($0) - Double(width / 2)) : 1 }
        job.down = (0..<height).map { tent ? Double(height / 2 + 1) - abs(Double($0) - Double(height / 2)) : 1 }
        let weight = job.across.reduce(0, +) * job.down.reduce(0, +)
        for c in 0..<channels {
            job.divisor[c] = weight
            // Exactly half, so that kernels with weights left out round to the nearest too.
            job.bias[c] = weight / 2
        }
        return run(job, src, dest, x, y, flags)
    }
}
