#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Moving pixels about: reflections, quarter turns, turns by any angle, scaling, shears, and affine and perspective
/// warps, for 8-bit, 16-bit, half and float pixels of one, two or four channels.
///
/// The origin is the picture's bottom left corner and y grows upward: the pixel at column x of a row has its center
/// at (x + 0.5, height - row - 0.5). A transform takes source positions to destination positions; each destination
/// pixel's center is taken back into the source and the source is sampled there with a Lanczos kernel of 3 lobes, or
/// 5 for high quality, made wider when the picture shrinks. Perspective warps take the nearest pixel or go in
/// straight lines between four, as asked.
public enum Geometry {
    /// What a picture's pixels are.
    public struct Format {
        /// What a channel is stored as.
        public enum Sample { case byte, word, half, float }
        /// The type of each channel.
        public var sample: Sample
        /// Channels in a pixel.
        public var channels: Int

        /// Pixels of so many channels of one type.
        public init(_ sample: Sample, _ channels: Int) { (self.sample, self.channels) = (sample, channels) }

        var pixelBytes: Int { channels * (sample == .byte ? 1 : sample == .float ? 4 : 2) }

        @inline(__always) func load(_ plane: Plane, _ x: Int, _ y: Int, _ c: Int) -> Float {
            let i = x * channels + c
            switch sample {
            case .byte: return Float(plane.row(y, as: UInt8.self)[i])
            case .word: return Float(plane.row(y, as: UInt16.self)[i])
            case .half: return halfToFloat(plane.row(y, as: UInt16.self)[i])
            case .float: return plane.row(y, as: Float.self)[i]
            }
        }

        @inline(__always) func store(_ plane: Plane, _ x: Int, _ y: Int, _ c: Int, _ value: Float) {
            let i = x * channels + c
            switch sample {
            case .byte: plane.row(y, as: UInt8.self)[i] = clamp8(value)
            case .word: plane.row(y, as: UInt16.self)[i] = clamp16(value)
            case .half: plane.row(y, as: UInt16.self)[i] = floatToHalf(value)
            case .float: plane.row(y, as: Float.self)[i] = value
            }
        }

        /// A background color as floats, from a pixel of this format. Without one it is zero.
        func background(_ color: UnsafeRawPointer?) -> (Float, Float, Float, Float) {
            var out: (Float, Float, Float, Float) = (0, 0, 0, 0)
            guard let color else { return out }
            withUnsafeMutableBytes(of: &out) { raw in
                let values = raw.assumingMemoryBound(to: Float.self)
                for c in 0..<channels {
                    switch sample {
                    case .byte: values[c] = Float(color.load(fromByteOffset: c, as: UInt8.self))
                    case .word: values[c] = Float(color.loadUnaligned(fromByteOffset: c * 2, as: UInt16.self))
                    case .half: values[c] = halfToFloat(color.loadUnaligned(fromByteOffset: c * 2, as: UInt16.self))
                    case .float: values[c] = color.loadUnaligned(fromByteOffset: c * 4, as: Float.self)
                    }
                }
            }
            return out
        }
    }

    typealias Color = (Float, Float, Float, Float)
    @inline(__always) static func channel(_ color: Color, _ c: Int) -> Float {
        c == 0 ? color.0 : c == 1 ? color.1 : c == 2 ? color.2 : color.3
    }

    static func present(_ src: Plane?, _ dest: Plane?) -> (Plane, Plane, Int) {
        guard let src, let dest, src.data != nil, dest.data != nil else { return (.empty, .empty, Failure.nullPointerArgument) }
        return (src, dest, Failure.none)
    }

    // MARK: Reflections

    /// Turns a picture about, left to right or top to bottom. It may be done in place.
    public static func reflect(_ src: Plane?, _ dest: Plane?, _ format: Format, horizontal: Bool) -> Int {
        let (src, dest, failure) = present(src, dest)
        if failure != 0 { return failure }
        if src.width != dest.width || src.height != dest.height { return Failure.bufferSizeMismatch }
        let bytes = format.pixelBytes, rowLength = bytes * dest.width
        return withUnsafeTemporaryAllocation(byteCount: max(rowLength, 1) * 2, alignment: 16) { scratch in
            let line = scratch.baseAddress.unsafelyUnwrapped, other = line + max(rowLength, 1)
            if horizontal {
                for y in 0..<dest.height {
                    // Copied first, so that it works in place.
                    line.copyMemory(from: src.row(y), byteCount: rowLength)
                    for x in 0..<dest.width {
                        (dest.row(y) + x * bytes).copyMemory(from: line + (dest.width - 1 - x) * bytes, byteCount: bytes)
                    }
                }
            } else {
                for y in 0..<(dest.height + 1) / 2 {
                    let z = dest.height - 1 - y
                    line.copyMemory(from: src.row(y), byteCount: rowLength)
                    other.copyMemory(from: src.row(z), byteCount: rowLength)
                    dest.row(y).copyMemory(from: other, byteCount: rowLength)
                    dest.row(z).copyMemory(from: line, byteCount: rowLength)
                }
            }
            return Failure.none
        }
    }

    // MARK: Quarter turns

    /// Turns a picture by no, one, two or three quarter turns counterclockwise, puts it in the middle of the
    /// destination and fills the rest with a color.
    public static func rotate90(_ src: Plane?, _ dest: Plane?, rotation: UInt8, _ format: Format, color: UnsafeRawPointer?) -> Int {
        let (src, dest, failure) = present(src, dest)
        if failure != 0 { return failure }
        let bytes = format.pixelBytes
        return withUnsafeTemporaryAllocation(byteCount: 16, alignment: 16) { scratch in
            let fill = scratch.baseAddress.unsafelyUnwrapped
            fill.initializeMemory(as: UInt8.self, repeating: 0, count: 16)
            if let color { fill.copyMemory(from: color, byteCount: bytes) }
            let rotation = rotation & 3
            let W = src.width, H = src.height
            let turnedW = rotation & 1 != 0 ? H : W, turnedH = rotation & 1 != 0 ? W : H
            // Half the difference in size, rounded up when it is odd.
            let offsetX = (dest.width - turnedW + 1) >> 1, offsetY = (dest.height - turnedH + 1) >> 1
            for y in 0..<dest.height {
                for x in 0..<dest.width {
                    let lx = x - offsetX, ly = y - offsetY
                    let d = dest.row(y) + x * bytes
                    if lx < 0 || ly < 0 || lx >= turnedW || ly >= turnedH {
                        d.copyMemory(from: fill, byteCount: bytes)
                        continue
                    }
                    let sx: Int, sy: Int
                    switch rotation {
                    case 0: (sx, sy) = (lx, ly)
                    case 1: (sx, sy) = (W - 1 - ly, lx)
                    case 2: (sx, sy) = (W - 1 - lx, H - 1 - ly)
                    default: (sx, sy) = (ly, H - 1 - lx)
                    }
                    d.copyMemory(from: src.row(sy) + sx * bytes, byteCount: bytes)
                }
            }
            return Failure.none
        }
    }

    // MARK: Sampling

    static func lanczos(_ t: Double, _ lobes: Double) -> Double {
        let t = abs(t)
        if t >= lobes { return 0 }
        if t < 1e-9 { return 1 }
        let p = 3.14159265358979323846 * t
        return lobes * sin(p) * sin(p / lobes) / (p * p)
    }

    /// The weights, summing to one, for sampling at a place between source pixels, whose centers are at whole
    /// numbers.
    final class Taps {
        var first = 0
        var count = 0
        let weights = UnsafeMutablePointer<Float>.allocate(capacity: 64)
        private let raw = UnsafeMutablePointer<Double>.allocate(capacity: 64)

        deinit {
            weights.deallocate()
            raw.deallocate()
        }

        /// Sets the weights about `center`, with the kernel made wider by `stretch`, which is at least one.
        func set(_ center: Double, _ lobes: Double, _ stretch: Double) {
            var stretch = stretch, support = lobes * stretch
            if support > 31 {
                stretch = 31 / lobes
                support = 31
            }
            let first = Int(ceil(center - support))
            var last = Int(floor(center + support))
            if last - first + 1 > 64 { last = first + 63 }
            var sum = 0.0, n = 0
            if last >= first {
                for i in first...last {
                    raw[n] = Geometry.lanczos((Double(i) - center) / stretch, lobes)
                    sum += raw[n]
                    n += 1
                }
            }
            self.first = first
            count = n
            for k in 0..<n { weights[k] = Float(sum != 0 ? raw[k] / sum : 0) }
        }
    }

    /// A channel of the source at a pixel, or what there is outside: the background, or the nearest edge pixel.
    @inline(__always)
    static func sample(_ src: Plane, _ format: Format, _ x: Int, _ y: Int, _ c: Int, extend: Bool, _ background: Color) -> Float {
        var x = x, y = y
        if x < 0 || y < 0 || x >= src.width || y >= src.height {
            if !extend { return channel(background, c) }
            x = x < 0 ? 0 : x >= src.width ? src.width - 1 : x
            y = y < 0 ? 0 : y >= src.height ? src.height - 1 : y
        }
        return format.load(src, x, y, c)
    }

    static func lobes(_ flags: UInt32) -> Double { flags & Flag.highQualityResampling != 0 ? 5 : 3 }

    // MARK: Scaling

    /// Scales a picture to the destination's size: across every source row into floats, then down.
    public static func scale(_ src: Plane?, _ dest: Plane?, _ format: Format, flags: UInt32) -> Int {
        let (src, dest, failure) = present(src, dest)
        if failure != 0 { return failure }
        if flags & Flag.getTempBufferSize != 0 { return 0 }
        if src.width == 0 || src.height == 0 { return Failure.invalidParameter }
        let sw = src.width, sh = src.height, dw = dest.width, dh = dest.height, ch = format.channels
        if dw == 0 || dh == 0 { return Failure.none }
        let lobes = lobes(flags), sx = Double(sw) / Double(dw), sy = Double(sh) / Double(dh)
        let across = (0..<dw).map { x -> Taps in
            let taps = Taps()
            taps.set((Double(x) + 0.5) * sx - 0.5, lobes, max(sx, 1))
            return taps
        }
        var middle = [Float](repeating: 0, count: sh * dw * ch)
        for y in 0..<sh {
            for x in 0..<dw {
                let taps = across[x]
                for c in 0..<ch {
                    var sum: Float = 0
                    for k in 0..<taps.count {
                        let i = min(max(taps.first + k, 0), sw - 1)
                        sum += taps.weights[k] * format.load(src, i, y, c)
                    }
                    middle[(y * dw + x) * ch + c] = sum
                }
            }
        }
        let down = Taps()
        for y in 0..<dh {
            down.set((Double(y) + 0.5) * sy - 0.5, lobes, max(sy, 1))
            for x in 0..<dw {
                for c in 0..<ch {
                    var sum: Float = 0
                    for k in 0..<down.count {
                        let i = min(max(down.first + k, 0), sh - 1)
                        sum += down.weights[k] * middle[(i * dw + x) * ch + c]
                    }
                    format.store(dest, x, y, c, sum)
                }
            }
        }
        return Failure.none
    }

    // MARK: Affine warps, turns and shears

    /// A source position (X, Y) goes to (a X + c Y + tx, b X + d Y + ty).
    public struct Affine {
        /// The six numbers: x' = a x + c y + tx, y' = b x + d y + ty.
        public var a: Double, b: Double, c: Double, d: Double, tx: Double, ty: Double
        /// A map from its six numbers.
        public init(a: Double, b: Double, c: Double, d: Double, tx: Double, ty: Double) {
            (self.a, self.b, self.c, self.d, self.tx, self.ty) = (a, b, c, d, tx, ty)
        }
    }

    /// Samples the source where a transform's inverse puts each destination pixel. The kernel is made wider along
    /// each source axis by how far one destination pixel steps along it, so that shrinking doesn't alias.
    public static func warp(_ src: Plane?, _ dest: Plane?, _ format: Format, _ m: Affine, color: UnsafeRawPointer?, flags: UInt32) -> Int {
        let (src, dest, failure) = present(src, dest)
        if failure != 0 { return failure }
        if flags & Flag.getTempBufferSize != 0 { return 0 }
        let det = m.a * m.d - m.b * m.c
        if det == 0 || det.isNaN { return Failure.invalidParameter }
        // The inverse: X = ia X' + ic Y' + itx, Y = ib X' + id Y' + ity.
        let ia = m.d / det, ib = -m.b / det, ic = -m.c / det, id = m.a / det
        let itx = -(ia * m.tx + ic * m.ty), ity = -(ib * m.tx + id * m.ty)
        // Wider only for shrinking: turns and shears keep the kernel as it is.
        let stretchX = max(1, max(abs(ia), abs(ic))), stretchY = max(1, max(abs(ib), abs(id)))
        let lobes = lobes(flags)
        let sh = src.height, dh = dest.height
        let extend = flags & Flag.edgeExtend != 0
        let background = format.background(color)
        let tx = Taps(), ty = Taps()
        for y in 0..<dh {
            for x in 0..<dest.width {
                let X1 = Double(x) + 0.5, Y1 = Double(dh) - Double(y) - 0.5
                let X = ia * X1 + ic * Y1 + itx, Y = ib * X1 + id * Y1 + ity
                // As source indices.
                let column = X - 0.5, row = Double(sh) - Y - 0.5
                if column < -lobes * stretchX - 1 || column > Double(src.width) + lobes * stretchX || row < -lobes * stretchY - 1
                    || row > Double(sh) + lobes * stretchY {
                    if !extend {
                        for c in 0..<format.channels { format.store(dest, x, y, c, channel(background, c)) }
                        continue
                    }
                }
                tx.set(column, lobes, stretchX)
                ty.set(row, lobes, stretchY)
                for c in 0..<format.channels {
                    var sum: Float = 0
                    for j in 0..<ty.count {
                        var across: Float = 0
                        for i in 0..<tx.count {
                            across += tx.weights[i] * sample(src, format, tx.first + i, ty.first + j, c, extend: extend, background)
                        }
                        sum += ty.weights[j] * across
                    }
                    format.store(dest, x, y, c, sum)
                }
            }
        }
        return Failure.none
    }

    /// Turns a picture counterclockwise by an angle about the centers of both pictures.
    public static func rotate(_ src: Plane?, _ dest: Plane?, angle: Float, _ format: Format, color: UnsafeRawPointer?, flags: UInt32) -> Int {
        let (src, dest, failure) = present(src, dest)
        if failure != 0 { return failure }
        let cs = cos(Double(angle)), sn = sin(Double(angle))
        let scx = Double(src.width) / 2, scy = Double(src.height) / 2, dcx = Double(dest.width) / 2, dcy = Double(dest.height) / 2
        let m = Affine(a: cs, b: sn, c: -sn, d: cs, tx: dcx - (cs * scx - sn * scy), ty: dcy - (sn * scx + cs * scy))
        return warp(src, dest, format, m, color: color, flags: flags)
    }

    /// Samples along rows, or along columns. The destination's pixel (x, y) is the source's (x + offsetX,
    /// y + offsetY); along a row the source position is X' - translate - slope * Y, and the same with the axes
    /// changed about for a vertical shear, in the destination's own coordinates from its bottom left. The filter is
    /// taken to be the usual one, Lanczos of 3 lobes at scale 1.
    public static func shear(_ src: Plane?, _ dest: Plane?, offsetX: Int, offsetY: Int, translate: Double, slope: Double,
                             hasFilter: Bool, _ format: Format, color: UnsafeRawPointer?, flags: UInt32, horizontal: Bool) -> Int {
        let (src, dest, failure) = present(src, dest)
        if failure != 0 { return failure }
        if !hasFilter { return Failure.nullPointerArgument }
        if offsetX < 0 || offsetY < 0 || offsetX + dest.width > src.width || offsetY + dest.height > src.height {
            return Failure.roiLargerThanInputBuffer
        }
        if flags & Flag.getTempBufferSize != 0 { return 0 }
        let extend = flags & Flag.edgeExtend != 0
        let background = format.background(color)
        let taps = Taps()
        for y in 0..<dest.height {
            for x in 0..<dest.width {
                let sx = x + offsetX, sy = y + offsetY
                let X = Double(x) + 0.5, Y = Double(dest.height) - Double(y) - 0.5
                if horizontal {
                    taps.set(Double(offsetX) + (X - translate - slope * Y) - 0.5, 3, 1)
                } else {
                    taps.set(Double(offsetY) + Double(dest.height) - (Y - translate - slope * X) - 0.5, 3, 1)
                }
                for c in 0..<format.channels {
                    var sum: Float = 0
                    for k in 0..<taps.count {
                        sum += taps.weights[k] * (horizontal ? sample(src, format, taps.first + k, sy, c, extend: extend, background)
                                                             : sample(src, format, sx, taps.first + k, c, extend: extend, background))
                    }
                    format.store(dest, x, y, c, sum)
                }
            }
        }
        return Failure.none
    }

    // MARK: Perspective warps

    /// The projective map that takes each of four source points to its destination point: a, b, c, d, tx, ty, vx, vy
    /// and v, which is one. Nil when the points allow none.
    public static func perspective(from source: UnsafePointer<Float>, to destination: UnsafePointer<Float>) -> [Float]? {
        // The unknowns are a, c, tx, b, d, ty, vx, vy: x' (vx x + vy y + 1) = a x + c y + tx, and the same for y'.
        var m = [[Double]](repeating: [Double](repeating: 0, count: 9), count: 8)
        for i in 0..<4 {
            let x = Double(source[i * 2]), y = Double(source[i * 2 + 1]), u = Double(destination[i * 2]), v = Double(destination[i * 2 + 1])
            m[2 * i] = [x, y, 1, 0, 0, 0, -u * x, -u * y, u]
            m[2 * i + 1] = [0, 0, 0, x, y, 1, -v * x, -v * y, v]
        }
        for column in 0..<8 {
            var pivot = column
            for r in (column + 1)..<8 where abs(m[r][column]) > abs(m[pivot][column]) { pivot = r }
            if abs(m[pivot][column]) < 1e-12 { return nil }
            if pivot != column { m.swapAt(column, pivot) }
            for r in 0..<8 where r != column {
                let factor = m[r][column] / m[column][column]
                for k in column..<9 { m[r][k] -= factor * m[column][k] }
            }
        }
        let h = (0..<8).map { Float(m[$0][8] / m[$0][$0]) }
        return [h[0], h[3], h[1], h[4], h[2], h[5], h[6], h[7], 1]
    }

    /// Warps by a projective map (a, b, c, d, tx, ty, vx, vy, v): (x', y', w') is (x, y, 1) times the rows (a b vx),
    /// (c d vy) and (tx ty v), undone for each destination pixel. Interpolation 0 takes the nearest pixel, and 1
    /// goes in straight lines between four.
    public static func warp(_ src: Plane?, _ dest: Plane?, perspective p: UnsafePointer<Float>?, interpolation: Int32, _ format: Format,
                            color: UnsafeRawPointer?, flags: UInt32) -> Int {
        let (src, dest, failure) = present(src, dest)
        if failure != 0 { return failure }
        guard let p else { return Failure.nullPointerArgument }
        guard interpolation == 0 || interpolation == 1 else { return Failure.invalidParameter }
        let linear = interpolation == 1
        if flags & Flag.getTempBufferSize != 0 { return 0 }
        let M: [[Double]] = [[Double(p[0]), Double(p[1]), Double(p[6])], [Double(p[2]), Double(p[3]), Double(p[7])],
                             [Double(p[4]), Double(p[5]), Double(p[8])]]
        let det = M[0][0] * (M[1][1] * M[2][2] - M[1][2] * M[2][1]) - M[0][1] * (M[1][0] * M[2][2] - M[1][2] * M[2][0])
            + M[0][2] * (M[1][0] * M[2][1] - M[1][1] * M[2][0])
        if det == 0 || det.isNaN { return Failure.invalidParameter }
        var I = [[Double]](repeating: [0, 0, 0], count: 3)
        for r in 0..<3 {
            for c in 0..<3 {
                let r1 = (c + 1) % 3, r2 = (c + 2) % 3, c1 = (r + 1) % 3, c2 = (r + 2) % 3
                I[r][c] = (M[r1][c1] * M[r2][c2] - M[r1][c2] * M[r2][c1]) / det
            }
        }
        let i00 = I[0][0], i01 = I[0][1], i02 = I[0][2], i10 = I[1][0], i11 = I[1][1], i12 = I[1][2], i20 = I[2][0], i21 = I[2][1],
            i22 = I[2][2]
        let sw = src.width, sh = src.height, dh = dest.height
        let extend = flags & Flag.edgeExtend != 0
        let background = format.background(color)
        for y in 0..<dh {
            for x in 0..<dest.width {
                // Unlike the affine warps, pixel centers are at whole numbers here: the bottom left pixel's center is
                // the origin.
                let X1 = Double(x), Y1 = Double(dh - 1 - y)
                let u = X1 * i00 + Y1 * i10 + i20, v = X1 * i01 + Y1 * i11 + i21, w = X1 * i02 + Y1 * i12 + i22
                if w == 0 {
                    for c in 0..<format.channels { format.store(dest, x, y, c, channel(background, c)) }
                    continue
                }
                let column = u / w, row = Double(sh - 1) - v / w
                if !linear {
                    let nearX = floor(column + 0.5), nearY = floor(row + 0.5)
                    let inside = nearX >= 0 && nearY >= 0 && nearX < Double(sw) && nearY < Double(sh)
                    for c in 0..<format.channels {
                        let value = inside ? format.load(src, Int(nearX), Int(nearY), c)
                            : extend ? sample(src, format, index(nearX), index(nearY), c, extend: true, background) : channel(background, c)
                        format.store(dest, x, y, c, value)
                    }
                    continue
                }
                if column < -1 || row < -1 || column > Double(sw) || row > Double(sh) {
                    if !extend {
                        for c in 0..<format.channels { format.store(dest, x, y, c, channel(background, c)) }
                        continue
                    }
                }
                let x0 = index(floor(column)), y0 = index(floor(row))
                let fx = Float(column - floor(column)), fy = Float(row - floor(row))
                for c in 0..<format.channels {
                    let top = sample(src, format, x0, y0, c, extend: extend, background) * (1 - fx)
                        + sample(src, format, x0 + 1, y0, c, extend: extend, background) * fx
                    let bottom = sample(src, format, x0, y0 + 1, c, extend: extend, background) * (1 - fx)
                        + sample(src, format, x0 + 1, y0 + 1, c, extend: extend, background) * fx
                    format.store(dest, x, y, c, top * (1 - fy) + bottom * fy)
                }
            }
        }
        return Failure.none
    }

    /// A position as an index, kept where arithmetic on it can't overflow.
    @inline(__always) static func index(_ value: Double) -> Int {
        value.isNaN ? 0 : Int(min(max(value, -1e15), 1e15))
    }
}
