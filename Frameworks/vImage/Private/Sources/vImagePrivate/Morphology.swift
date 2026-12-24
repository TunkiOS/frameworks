/// A sample a shape can be measured against: it widens to a type that sums and differences fit in.
protocol MorphologySample {
    associatedtype Wide: Comparable & SignedNumeric
    /// Above every sum the filter can make.
    static var bound: Wide { get }
    var wide: Wide { get }
    init(kept wide: Wide)
}

extension UInt8: MorphologySample {
    static var bound: Int { 100_000 }
    var wide: Int { Int(self) }
    init(kept wide: Int) { self = UInt8(Swift.min(Swift.max(wide, 0), 255)) }
}

extension Float: MorphologySample {
    static var bound: Float { .greatestFiniteMagnitude }
    var wide: Float { self }
    init(kept wide: Float) { self = wide }
}

/// Dilating and eroding with a shaped kernel, and the largest and smallest of a rectangle. Only pixels inside the
/// source take part, so the edges have no modes.
///
/// A shape is measured against its center: each source pixel under it gives its value, less the kernel's there, plus
/// the kernel's center; the result is the largest of these when dilating and the smallest when eroding.
public enum Morphology {
    static func check(_ src: Plane?, _ dest: Plane?, _ x: Int, _ y: Int) -> (Plane, Plane, Int) {
        guard let src, let dest, src.data != nil, dest.data != nil else { return (.empty, .empty, Failure.nullPointerArgument) }
        if x < 0 || x > src.width { return (src, dest, Failure.invalidOffsetX) }
        if y < 0 || y > src.height { return (src, dest, Failure.invalidOffsetY) }
        if x + dest.width > src.width || y + dest.height > src.height { return (src, dest, Failure.roiLargerThanInputBuffer) }
        return (src, dest, Failure.none)
    }

    /// One channel of one pixel. Without a kernel it is the plain largest or smallest.
    @inline(__always)
    static func sample<T: MorphologySample>(_ src: Plane, _ cx: Int, _ cy: Int, channels: Int, channel: Int, kernel: UnsafePointer<T>?,
                                            height: Int, width: Int, largest: Bool) -> T {
        let x0 = cx - width / 2, y0 = cy - height / 2
        var best = largest ? -T.bound : T.bound
        let center: T.Wide = kernel.map { $0[(height / 2) * width + width / 2].wide } ?? 0
        for i in 0..<height {
            let sy = y0 + i
            if sy < 0 || sy >= src.height { continue }
            let row = src.row(sy, as: T.self)
            for j in 0..<width {
                let sx = x0 + j
                if sx < 0 || sx >= src.width { continue }
                var value = row[sx * channels + channel].wide
                if let kernel { value = value - kernel[i * width + j].wide + center }
                if largest ? value > best : value < best { best = value }
            }
        }
        return T(kept: best)
    }

    static func filter<T: MorphologySample>(_ src: Plane?, _ dest: Plane?, x: Int, y: Int, kernel: UnsafePointer<T>?, height: Int,
                                            width: Int, flags: UInt32, channels: Int, largest: Bool) -> Int {
        if flags & Flag.getTempBufferSize != 0 { return 0 }
        let (src, dest, failure) = check(src, dest, x, y)
        if failure != 0 { return failure }
        if height & 1 == 0 || width & 1 == 0 { return Failure.invalidKernelSize }
        // The largest and smallest of a rectangle filter alpha too.
        let leaveAlpha = kernel != nil && channels == 4 && flags & Flag.leaveAlphaUnchanged != 0
        for row in 0..<dest.height {
            let out = dest.row(row, as: T.self)
            for column in 0..<dest.width {
                for c in 0..<channels {
                    if c == 0 && leaveAlpha {
                        out[column * channels] = src.row(row + y, as: T.self)[(column + x) * channels]
                    } else {
                        out[column * channels + c] = sample(src, column + x, row + y, channels: channels, channel: c, kernel: kernel,
                                                            height: height, width: width, largest: largest)
                    }
                }
            }
        }
        return Failure.none
    }

    /// Dilates (`largest`) or erodes 8-bit pixels of `channels` channels by a shape.
    public static func shape8(_ src: Plane?, _ dest: Plane?, x: Int, y: Int, kernel: UnsafePointer<UInt8>?, height: Int, width: Int,
                              flags: UInt32, channels: Int, largest: Bool) -> Int {
        guard kernel != nil else { return Failure.nullPointerArgument }
        return filter(src, dest, x: x, y: y, kernel: kernel, height: height, width: width, flags: flags, channels: channels, largest: largest)
    }

    /// Dilates (`largest`) or erodes float pixels of `channels` channels by a shape.
    public static func shapeF(_ src: Plane?, _ dest: Plane?, x: Int, y: Int, kernel: UnsafePointer<Float>?, height: Int, width: Int,
                              flags: UInt32, channels: Int, largest: Bool) -> Int {
        guard kernel != nil else { return Failure.nullPointerArgument }
        return filter(src, dest, x: x, y: y, kernel: kernel, height: height, width: width, flags: flags, channels: channels, largest: largest)
    }

    /// The largest or smallest 8-bit value in a rectangle about each pixel.
    public static func extreme8(_ src: Plane?, _ dest: Plane?, x: Int, y: Int, height: Int, width: Int, flags: UInt32, channels: Int,
                                largest: Bool) -> Int {
        filter(src, dest, x: x, y: y, kernel: UnsafePointer<UInt8>?.none, height: height, width: width, flags: flags, channels: channels,
               largest: largest)
    }

    /// The largest or smallest float in a rectangle about each pixel.
    public static func extremeF(_ src: Plane?, _ dest: Plane?, x: Int, y: Int, height: Int, width: Int, flags: UInt32, channels: Int,
                                largest: Bool) -> Int {
        filter(src, dest, x: x, y: y, kernel: UnsafePointer<Float>?.none, height: height, width: width, flags: flags, channels: channels,
               largest: largest)
    }
}
