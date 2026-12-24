#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Changes to each pixel by itself: color matrices, gamma curves, polynomials in pieces, lookup tables of one and of
/// many dimensions, and flood fill.
public enum Transform {
    /// Both buffers, when the destination is no larger than the source.
    static func within(_ src: Plane?, _ dest: Plane?) -> (Plane, Plane, Int) {
        guard let src, let dest, src.data != nil, dest.data != nil else { return (.empty, .empty, Failure.nullPointerArgument) }
        if dest.width > src.width || dest.height > src.height { return (src, dest, Failure.bufferSizeMismatch) }
        return (src, dest, Failure.none)
    }

    /// Both buffers, when they are of one size.
    static func sameSize(_ src: Plane?, _ dest: Plane?) -> (Plane, Plane, Int) {
        guard let src, let dest, src.data != nil, dest.data != nil else { return (.empty, .empty, Failure.nullPointerArgument) }
        if src.width != dest.width || src.height != dest.height { return (src, dest, Failure.bufferSizeMismatch) }
        return (src, dest, Failure.none)
    }

    // MARK: Matrices

    /// One output channel of bytes: the sum of each input plus its bias times its weight, plus the output's bias,
    /// over the divisor. Without an output bias, half the divisor is used, which rounds.
    @inline(__always)
    static func weigh8(_ input: UnsafePointer<UInt8>, _ inputs: Int, _ matrix: UnsafePointer<Int16>, _ outputs: Int, _ c: Int,
                       _ divisor: Int32, _ preBias: UnsafePointer<Int16>?, _ postBias: UnsafePointer<Int32>?) -> UInt8 {
        var sum: Int64 = 0
        for k in 0..<inputs { sum += (Int64(input[k]) + Int64(preBias?[k] ?? 0)) * Int64(matrix[k * outputs + c]) }
        sum += Int64(postBias?[c] ?? divisor / 2)
        if divisor != 0 { sum /= Int64(divisor) }
        return sum < 0 ? 0 : sum > 255 ? 255 : UInt8(sum)
    }

    /// One output channel of floats. `biasRows` is the row length used to weigh the input bias, which for planes is
    /// the number of source planes and not of destination planes; that is kept as long as it stays in the matrix.
    @inline(__always)
    static func weighF(_ input: UnsafePointer<Float>, _ inputs: Int, _ matrix: UnsafePointer<Float>, _ outputs: Int, _ c: Int,
                       _ preBias: UnsafePointer<Float>?, _ postBias: UnsafePointer<Float>?, _ biasRows: Int) -> Float {
        var sum: Float = 0
        for k in 0..<inputs {
            sum += input[k] * matrix[k * outputs + c]
            if let preBias {
                let at = k * biasRows + c
                sum += preBias[k] * matrix[at < inputs * outputs ? at : k * outputs + c]
            }
        }
        return sum + (postBias?[c] ?? 0)
    }

    /// Multiplies four 8-bit channels by a matrix into four channels, or into one.
    public static func multiply8(_ src: Plane?, _ dest: Plane?, matrix: UnsafePointer<Int16>?, outputs: Int, divisor: Int32,
                                 preBias: UnsafePointer<Int16>?, postBias: UnsafePointer<Int32>?) -> Int {
        let (src, dest, failure) = within(src, dest)
        if failure != 0 { return failure }
        guard let matrix else { return Failure.nullPointerArgument }
        for y in 0..<dest.height {
            let s = src.row(y, as: UInt8.self), d = dest.row(y, as: UInt8.self)
            for x in 0..<dest.width {
                // Read whole first, so that it may be done in place.
                var input = (s[x * 4], s[x * 4 + 1], s[x * 4 + 2], s[x * 4 + 3])
                withUnsafeBytes(of: &input) { raw in
                    let values = raw.baseAddress.unsafelyUnwrapped.assumingMemoryBound(to: UInt8.self)
                    for c in 0..<outputs { d[x * outputs + c] = weigh8(values, 4, matrix, outputs, c, divisor, preBias, postBias) }
                }
            }
        }
        return Failure.none
    }

    /// Multiplies four float channels by a matrix into four channels, or into one.
    public static func multiplyF(_ src: Plane?, _ dest: Plane?, matrix: UnsafePointer<Float>?, outputs: Int,
                                 preBias: UnsafePointer<Float>?, postBias: UnsafePointer<Float>?) -> Int {
        let (src, dest, failure) = within(src, dest)
        if failure != 0 { return failure }
        guard let matrix else { return Failure.nullPointerArgument }
        for y in 0..<dest.height {
            let s = src.row(y, as: Float.self), d = dest.row(y, as: Float.self)
            for x in 0..<dest.width {
                var input = (s[x * 4], s[x * 4 + 1], s[x * 4 + 2], s[x * 4 + 3])
                withUnsafeBytes(of: &input) { raw in
                    let values = raw.baseAddress.unsafelyUnwrapped.assumingMemoryBound(to: Float.self)
                    for c in 0..<outputs { d[x * outputs + c] = weighF(values, 4, matrix, outputs, c, preBias, postBias, outputs) }
                }
            }
        }
        return Failure.none
    }

    /// The planes, when there are some, none is missing, the destinations are of one size and no source is smaller.
    static func checked(_ sources: [Plane?]?, _ destinations: [Plane?]?) -> ([Plane], [Plane], Int) {
        guard let sources, let destinations else { return ([], [], Failure.nullPointerArgument) }
        if sources.isEmpty || destinations.isEmpty { return ([], [], Failure.invalidParameter) }
        let from = sources.compactMap { $0?.data == nil ? nil : $0 }
        if from.count != sources.count { return ([], [], Failure.nullPointerArgument) }
        var to: [Plane] = []
        for plane in destinations {
            guard let plane, plane.data != nil else { return ([], [], Failure.nullPointerArgument) }
            if let first = to.first, plane.width != first.width || plane.height != first.height { return ([], [], Failure.bufferSizeMismatch) }
            to.append(plane)
        }
        if from.contains(where: { $0.width < to[0].width || $0.height < to[0].height }) { return ([], [], Failure.bufferSizeMismatch) }
        return (from, to, Failure.none)
    }

    /// Multiplies planes of bytes by a matrix into other planes, which may be among the sources.
    public static func multiply8(planes sources: [Plane?]?, into destinations: [Plane?]?, matrix: UnsafePointer<Int16>?, divisor: Int32,
                                 preBias: UnsafePointer<Int16>?, postBias: UnsafePointer<Int32>?) -> Int {
        let (from, to, failure) = checked(sources, destinations)
        if failure != 0 { return failure }
        guard let matrix else { return Failure.nullPointerArgument }
        var input = [UInt8](repeating: 0, count: from.count), output = [UInt8](repeating: 0, count: to.count)
        for y in 0..<to[0].height {
            let rows = from.map { $0.row(y, as: UInt8.self) }, results = to.map { $0.row(y, as: UInt8.self) }
            for x in 0..<to[0].width {
                for k in 0..<from.count { input[k] = rows[k][x] }
                // Every output first, so a destination may also be a source.
                for c in 0..<to.count { output[c] = weigh8(input, from.count, matrix, to.count, c, divisor, preBias, postBias) }
                for c in 0..<to.count { results[c][x] = output[c] }
            }
        }
        return Failure.none
    }

    /// Multiplies planes of floats by a matrix into other planes, which may be among the sources.
    public static func multiplyF(planes sources: [Plane?]?, into destinations: [Plane?]?, matrix: UnsafePointer<Float>?,
                                 preBias: UnsafePointer<Float>?, postBias: UnsafePointer<Float>?) -> Int {
        let (from, to, failure) = checked(sources, destinations)
        if failure != 0 { return failure }
        guard let matrix else { return Failure.nullPointerArgument }
        var input = [Float](repeating: 0, count: from.count), output = [Float](repeating: 0, count: to.count)
        for y in 0..<to[0].height {
            let rows = from.map { $0.row(y, as: Float.self) }, results = to.map { $0.row(y, as: Float.self) }
            for x in 0..<to[0].width {
                for k in 0..<from.count { input[k] = rows[k][x] }
                for c in 0..<to.count { output[c] = weighF(input, from.count, matrix, to.count, c, preBias, postBias, from.count) }
                for c in 0..<to.count { results[c][x] = output[c] }
            }
        }
        return Failure.none
    }

    // MARK: Gamma

    /// A gamma curve: a power, or one of the fixed curves, by its number.
    public final class Gamma {
        let kind: Int32
        let power: Float

        /// Nil for a kind there isn't. Kinds 0 and 1 use the power given; 2 to 5, 8 and 9 have their own; 6 and 7
        /// are sRGB and 10 and 11 are BT.709, each to linear and back.
        public init?(power: Float, kind: Int32) {
            let fixed: [Float] = [0, 0, 5.0 / 9, 9.0 / 5, 5.0 / 11, 11.0 / 5, 0, 0, 11.0 / 9, 9.0 / 11, 0, 0]
            guard kind >= 0, Int(kind) < fixed.count else { return nil }
            self.kind = kind
            self.power = fixed[Int(kind)] != 0 ? fixed[Int(kind)] : power
        }

        /// The curve at a value.
        public func callAsFunction(_ value: Float) -> Float {
            switch kind {
            case 0, 1:
                let magnitude = pow(abs(value), power)
                return value < 0 ? -magnitude : magnitude
            default:
                // The other curves are of values from 0 to 1.
                let x: Float = value < 0 ? 0 : value > 1 ? 1 : value
                switch kind {
                case 6: return x <= 0.04045 ? x / 12.92 : pow((x + 0.055) / 1.055, 2.4)
                case 7: return x <= 0.0031308 ? x * 12.92 : 1.055 * pow(x, 1 / 2.4) - 0.055
                case 10: return x < 0.081 ? x / 4.5 : pow((x + 0.099) / 1.099, 1 / 0.45)
                case 11: return x < 0.018 ? x * 4.5 : 1.099 * pow(x, 0.45) - 0.099
                default: return pow(x, power)
                }
            }
        }
    }

    /// The samples a gamma curve is put through.
    public enum GammaFormat { case floats, bytesToFloats, floatsToBytes }

    /// Puts a plane through a gamma curve.
    public static func gamma(_ src: Plane?, _ dest: Plane?, _ curve: Gamma?, _ format: GammaFormat) -> Int {
        let (src, dest, failure) = within(src, dest)
        if failure != 0 { return failure }
        guard let curve else { return Failure.nullPointerArgument }
        switch format {
        case .floats:
            for y in 0..<dest.height {
                let s = src.row(y, as: Float.self), d = dest.row(y, as: Float.self)
                for x in 0..<dest.width { d[x] = curve(s[x]) }
            }
        case .bytesToFloats:
            let table = (0..<256).map { curve(Float($0) / 255) }
            for y in 0..<dest.height {
                let s = src.row(y, as: UInt8.self), d = dest.row(y, as: Float.self)
                for x in 0..<dest.width { d[x] = table[Int(s[x])] }
            }
        case .floatsToBytes:
            for y in 0..<dest.height {
                let s = src.row(y, as: Float.self), d = dest.row(y, as: UInt8.self)
                for x in 0..<dest.width { d[x] = clamp8(curve(s[x]) * 255) }
            }
        }
        return Failure.none
    }

    /// A gamma curve in two pieces of bytes: a line below the boundary, and above it a power of a line, plus a
    /// constant.
    public static func piecewiseGamma8(_ src: Plane?, _ dest: Plane?, exponential: UnsafePointer<Float>?, gamma: Float,
                                       linear: UnsafePointer<Float>?, boundary: UInt8, flags: UInt32) -> Int {
        if flags & Flag.getTempBufferSize != 0 { return 0 }
        let (src, dest, failure) = within(src, dest)
        if failure != 0 { return failure }
        guard let exponential, let linear else { return Failure.nullPointerArgument }
        let table = (0..<256).map { i -> UInt8 in
            let x = Float(i) / 255
            var r = i < Int(boundary) ? linear[0] * x + linear[1] : pow(exponential[0] * x + exponential[1], gamma) + exponential[2]
            r = r.isNaN ? 0 : r < 0 ? 0 : r > 1 ? 1 : r
            return UInt8((r * 255).rounded(.toNearestOrEven))
        }
        for y in 0..<dest.height {
            let s = src.row(y, as: UInt8.self), d = dest.row(y, as: UInt8.self)
            for x in 0..<dest.width { d[x] = table[Int(s[x])] }
        }
        return Failure.none
    }

    /// The same of floats.
    public static func piecewiseGammaF(_ src: Plane?, _ dest: Plane?, exponential: UnsafePointer<Float>?, gamma: Float,
                                       linear: UnsafePointer<Float>?, boundary: Float, flags: UInt32) -> Int {
        if flags & Flag.getTempBufferSize != 0 { return 0 }
        let (src, dest, failure) = within(src, dest)
        if failure != 0 { return failure }
        guard let exponential, let linear else { return Failure.nullPointerArgument }
        for y in 0..<dest.height {
            let s = src.row(y, as: Float.self), d = dest.row(y, as: Float.self)
            for x in 0..<dest.width {
                let value = s[x]
                d[x] = value < boundary ? linear[0] * value + linear[1]
                    : pow(exponential[0] * value + exponential[1], gamma) + exponential[2]
            }
        }
        return Failure.none
    }

    // MARK: Polynomials in pieces

    /// A number of polynomials, each of `order + 1` coefficients from the lowest power up; the ith is for values
    /// from its boundary up to the next. A value is first kept within the first and last boundaries.
    @inline(__always)
    static func polynomial(_ value: Float, _ coefficients: UnsafePointer<UnsafePointer<Float>?>, _ boundaries: UnsafePointer<Float>,
                           _ order: Int, _ segments: Int) -> Float {
        if value.isNaN { return value }
        var x = value
        if x < boundaries[0] { x = boundaries[0] }
        if x > boundaries[segments] { x = boundaries[segments] }
        // The last piece that starts at or below the value.
        var lo = 0, hi = segments - 1
        while lo < hi {
            let mid = (lo + hi + 1) / 2
            if boundaries[mid] <= x { lo = mid } else { hi = mid - 1 }
        }
        let c = coefficients[lo].unsafelyUnwrapped
        var r = c[order]
        var k = order
        while k > 0 {
            k -= 1
            r = r * x + c[k]
        }
        return r
    }

    /// Puts a plane through polynomials in pieces, of which there are two to the power `log2segments`. Bytes go in
    /// as their share of 255, and results go out to bytes cut short, not rounded.
    public static func piecewisePolynomial(_ src: Plane?, _ dest: Plane?, coefficients: UnsafePointer<UnsafePointer<Float>?>?,
                                           boundaries: UnsafePointer<Float>?, order: Int, log2segments: UInt32,
                                           _ format: GammaFormat) -> Int {
        let (src, dest, failure) = within(src, dest)
        if failure != 0 { return failure }
        guard let coefficients, let boundaries else { return Failure.nullPointerArgument }
        if log2segments > 16 { return Failure.invalidParameter }
        let segments = 1 << Int(log2segments)
        for i in 0..<segments where coefficients[i] == nil { return Failure.nullPointerArgument }
        switch format {
        case .floats:
            for y in 0..<dest.height {
                let s = src.row(y, as: Float.self), d = dest.row(y, as: Float.self)
                for x in 0..<dest.width { d[x] = polynomial(s[x], coefficients, boundaries, order, segments) }
            }
        case .bytesToFloats:
            let table = (0..<256).map { polynomial(Float($0) / 255, coefficients, boundaries, order, segments) }
            for y in 0..<dest.height {
                let s = src.row(y, as: UInt8.self), d = dest.row(y, as: Float.self)
                for x in 0..<dest.width { d[x] = table[Int(s[x])] }
            }
        case .floatsToBytes:
            for y in 0..<dest.height {
                let s = src.row(y, as: Float.self), d = dest.row(y, as: UInt8.self)
                for x in 0..<dest.width {
                    let r = polynomial(s[x], coefficients, boundaries, order, segments)
                    d[x] = r.isNaN ? 0 : r <= 0 ? 0 : r >= 255 ? 255 : UInt8(r)
                }
            }
        }
        return Failure.none
    }

    // MARK: Lookup tables

    /// A table and what it takes samples to.
    public enum Lookup {
        /// 65536 words, for words.
        case words
        /// 256 entries of four bytes, of which the last three are kept.
        case bytesToThree
        /// 256 entries of four floats, of which the last three are kept.
        case bytesToThreeFloats
        /// 4096 bytes, for floats: a float's place is 4096 times it, cut short and kept within the table.
        case floatsToBytes
    }

    /// Passes a plane through a table.
    public static func lookup(_ src: Plane?, _ dest: Plane?, table: UnsafeRawPointer?, _ kind: Lookup) -> Int {
        guard let src, let dest, src.data != nil, dest.data != nil, let table else { return Failure.nullPointerArgument }
        if src.width != dest.width || src.height != dest.height { return Failure.bufferSizeMismatch }
        for y in 0..<dest.height {
            switch kind {
            case .words:
                let s = src.row(y, as: UInt16.self), d = dest.row(y, as: UInt16.self)
                let entries = table.assumingMemoryBound(to: UInt16.self)
                for x in 0..<dest.width { d[x] = entries[Int(s[x])] }
            case .bytesToThree:
                let s = src.row(y, as: UInt8.self), d = dest.row(y)
                for x in 0..<dest.width { (d + x * 3).copyMemory(from: table + Int(s[x]) * 4 + 1, byteCount: 3) }
            case .bytesToThreeFloats:
                let s = src.row(y, as: UInt8.self), d = dest.row(y)
                for x in 0..<dest.width { (d + x * 12).copyMemory(from: table + Int(s[x]) * 16 + 4, byteCount: 12) }
            case .floatsToBytes:
                let s = src.row(y, as: Float.self), d = dest.row(y, as: UInt8.self)
                let entries = table.assumingMemoryBound(to: UInt8.self)
                for x in 0..<dest.width {
                    let f = s[x] * 4096
                    d[x] = entries[f >= 4095 ? 4095 : f > 0 ? Int(f) : 0]
                }
            }
        }
        return Failure.none
    }

    // MARK: Tables of many dimensions

    /// A grid of results over several inputs, each from 0 to 1, kept as floats from 0 to 1.
    public final class Grid {
        /// How many channels go in.
        public let inputs: Int
        /// How many channels come out.
        public let outputs: Int
        let entries: [Int]
        /// How far apart, in grid points, neighbors along each input are.
        let strides: [Int]
        let values: [Float]

        /// A grid from 16-bit results, whose last input varies fastest. `hint` says what it will be used for: 1 for
        /// fixed point, 2 for floats, or both.
        public static func make(data: UnsafePointer<UInt16>?, inputs: Int, outputs: Int, entries: UnsafePointer<UInt8>?,
                                hint: UInt32) -> (Grid?, Int) {
            guard let data, let entries else { return (nil, Failure.nullPointerArgument) }
            if inputs == 0 || outputs == 0 || inputs > 16 || hint & 3 == 0 || hint & ~3 != 0 { return (nil, Failure.invalidParameter) }
            var points = 1
            for i in 0..<inputs {
                if entries[i] < 2 { return (nil, Failure.invalidParameter) }
                points *= Int(entries[i])
            }
            return (Grid(data: data, inputs: inputs, outputs: outputs, entries: entries, points: points), Failure.none)
        }

        private init(data: UnsafePointer<UInt16>, inputs: Int, outputs: Int, entries: UnsafePointer<UInt8>, points: Int) {
            self.inputs = inputs
            self.outputs = outputs
            var counts = [Int](repeating: 0, count: inputs), strides = [Int](repeating: 0, count: inputs), stride = 1
            // QUIRK: the counts are paired with the inputs the other way about: input i has the count at
            // inputs - 1 - i. Seen by calling vImageMultiDimensionalInterpolatedLookupTable_PlanarF with a table of
            // unequal counts on macOS 27.0; the framework's "multidimensional table" tests hold it.
            for i in (0..<inputs).reversed() {
                counts[i] = Int(entries[inputs - 1 - i])
                strides[i] = stride
                stride *= counts[i]
            }
            self.entries = counts
            self.strides = strides
            values = (0..<points * outputs).map { Float(data[$0]) / 65535 }
        }

        /// The results at one place, mixed from all the corners of the cell it is in.
        func lookup(_ input: UnsafePointer<Float>, _ output: UnsafeMutablePointer<Float>, _ fraction: UnsafeMutablePointer<Float>) {
            var base = 0
            for i in 0..<inputs {
                // Below 0 is kept at 0; past 1 goes on in a line from the last cell.
                let value: Float = input[i].isNaN || input[i] < 0 ? 0 : input[i]
                let position = value * Float(entries[i] - 1)
                let cell = position >= Float(entries[i] - 2) ? entries[i] - 2 : Int(position)
                fraction[i] = position - Float(cell)
                base += cell * strides[i]
            }
            for c in 0..<outputs { output[c] = 0 }
            for corner in 0..<(1 << inputs) {
                var weight: Float = 1, at = base
                for i in 0..<inputs {
                    if corner & (1 << i) != 0 {
                        weight *= fraction[i]
                        at += strides[i]
                    } else {
                        weight *= 1 - fraction[i]
                    }
                }
                if weight == 0 { continue }
                for c in 0..<outputs { output[c] += weight * values[at * outputs + c] }
            }
        }
    }

    /// Passes planes of floats through a grid, one plane for each input and one for each output. Every method of
    /// interpolation, 0 to 2, mixes all the corners.
    public static func lookup(_ sources: (Int) -> Plane?, _ destinations: (Int) -> Plane?, hasPlanes: Bool, grid: Grid?, method: UInt32,
                              flags: UInt32) -> Int {
        guard hasPlanes, let grid else { return Failure.nullPointerArgument }
        if method > 2 { return Failure.invalidParameter }
        if flags & Flag.getTempBufferSize != 0 { return 0 }
        let from = (0..<grid.inputs).compactMap(sources), to = (0..<grid.outputs).compactMap(destinations)
        if from.count != grid.inputs || to.count != grid.outputs { return Failure.nullPointerArgument }
        if from.contains(where: { $0.width != from[0].width || $0.height != from[0].height }) { return Failure.bufferSizeMismatch }
        if to.contains(where: { $0.width != to[0].width || $0.height != to[0].height }) { return Failure.bufferSizeMismatch }
        if to[0].width > from[0].width || to[0].height > from[0].height { return Failure.bufferSizeMismatch }
        var input = [Float](repeating: 0, count: 16), fraction = [Float](repeating: 0, count: 16)
        var output = [Float](repeating: 0, count: grid.outputs)
        for y in 0..<to[0].height {
            let rows = from.map { $0.row(y, as: Float.self) }, results = to.map { $0.row(y, as: Float.self) }
            for x in 0..<to[0].width {
                for i in 0..<grid.inputs { input[i] = rows[i][x] }
                grid.lookup(input, &output, &fraction)
                for c in 0..<grid.outputs { results[c][x] = output[c] }
            }
        }
        return Failure.none
    }

    // MARK: Flood fill

    /// Gives a new value to the pixels joined to a seed that equal it, by their sides (4) or by their corners too
    /// (8), a row at a time from a stack of runs.
    public static func floodFill(_ image: Plane?, seedX: UInt, seedY: UInt, value: UnsafeRawPointer?, bytes: Int, connectivity: Int32,
                                 flags: UInt32) -> Int {
        guard let image, image.data != nil, let value else { return Failure.nullPointerArgument }
        if connectivity != 4 && connectivity != 8 { return Failure.invalidParameter }
        if seedX >= UInt(image.width) { return Failure.invalidOffsetX }
        if seedY >= UInt(image.height) { return Failure.invalidOffsetY }
        if flags & Flag.getTempBufferSize != 0 { return 0 }
        return withUnsafeTemporaryAllocation(byteCount: 16, alignment: 16) { scratch in
            let target = UnsafeRawPointer(scratch.baseAddress.unsafelyUnwrapped)
            scratch.baseAddress.unsafelyUnwrapped.copyMemory(from: image.row(Int(seedY)) + Int(seedX) * bytes, byteCount: bytes)
            if memcmp(target, value, bytes) == 0 { return Failure.none }
            let W = image.width, H = image.height, reach = connectivity == 8 ? 1 : 0
            func matches(_ x: Int, _ y: Int) -> Bool { memcmp(image.row(y) + x * bytes, target, bytes) == 0 }
            var stack = [(Int(seedX), Int(seedY))]
            while let (x, y) = stack.popLast() {
                if !matches(x, y) { continue }
                var left = x, right = x
                while left > 0 && matches(left - 1, y) { left -= 1 }
                while right + 1 < W && matches(right + 1, y) { right += 1 }
                for i in left...right { (image.row(y) + i * bytes).copyMemory(from: value, byteCount: bytes) }
                for ny in [y - 1, y + 1] where ny >= 0 && ny < H {
                    let from = max(left - reach, 0), to = min(right + reach, W - 1)
                    var i = from
                    while i <= to {
                        if matches(i, ny) {
                            stack.append((i, ny))
                            // One seed for each run.
                            while i + 1 <= to && matches(i + 1, ny) { i += 1 }
                        }
                        i += 1
                    }
                }
            }
            return Failure.none
        }
    }
}
