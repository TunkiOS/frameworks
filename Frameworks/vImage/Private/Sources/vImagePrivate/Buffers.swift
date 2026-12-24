#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// Buffers and whole 8-bit pixels: sizing, copying, moving channels about, reflections, quarter turns and scaling by
/// area.
public enum Buffers {
    /// The row length and alignment for pixels of `bitsPerPixel` bits.
    // QUIRK: rows shorter than 64 bytes are padded to a multiple of 16 bytes and aligned to 16; longer rows are padded
    // to a multiple of 128 and aligned to 128. No pixel size is refused: without bits or width the rows are empty.
    // Observed by calling vImageBuffer_Init with kvImageNoAllocate for every width from 1 to 3000 on macOS 27.0;
    // TestBuffers pins it.
    /// The bytes of a row and the alignment of the pixels, for a width.
    public static func rowLayout(width: Int, bitsPerPixel: Int) -> (rowBytes: Int, alignment: Int) {
        let row = (width * bitsPerPixel + 7) / 8
        let alignment = row < 64 ? 16 : 128
        return ((row + alignment - 1) / alignment * alignment, alignment)
    }

    /// Memory for `height` rows, aligned as the rows are. Nil when there is none to have.
    public static func allocate(height: Int, rowBytes: Int, alignment: Int) -> UnsafeMutableRawPointer? {
        var pixels: UnsafeMutableRawPointer?
        let size = rowBytes * height
        guard posix_memalign(&pixels, alignment, size != 0 ? size : alignment) == 0 else { return nil }
        return pixels
    }

    /// Copies the destination's rectangle of pixels of `pixelSize` bytes.
    public static func copy(_ src: Plane?, _ dest: Plane?, pixelSize: Int) -> Int {
        guard let src, let dest, src.data != nil, dest.data != nil else { return Failure.nullPointerArgument }
        // QUIRK: a source smaller than the destination is a size mismatch here, where the other functions say that
        // the region is larger than the input. Observed by calling vImageCopyBuffer and eighteen other functions with
        // a source one pixel narrower or shorter on macOS 27.0; TestBuffers pins it.
        if dest.width > src.width || dest.height > src.height { return Failure.bufferSizeMismatch }
        for y in 0..<dest.height { memmove(dest.row(y), src.row(y), dest.width * pixelSize) }
        return Failure.none
    }

    /// Destination channel i takes source channel `map[i]`, for pixels of three or four bytes.
    public static func permute(_ src: Plane?, _ dest: Plane?, map: UnsafePointer<UInt8>, channels: Int = 4) -> Int {
        let (src, dest, failure) = checked(src, dest)
        if failure != 0 { return failure }
        let order = (Int(map[0]), Int(map[1]), Int(map[2]), channels == 4 ? Int(map[3]) : 0)
        for y in 0..<dest.height {
            let s = src.row(y, as: UInt8.self), d = dest.row(y, as: UInt8.self)
            for x in 0..<dest.width {
                let p = s + x * channels, q = d + x * channels
                // Read whole first, so that it may be done in place.
                let pixel = (p[order.0], p[order.1], p[order.2], p[order.3])
                (q[0], q[1], q[2]) = (pixel.0, pixel.1, pixel.2)
                if channels == 4 { q[3] = pixel.3 }
            }
        }
        return Failure.none
    }

    /// Four channels to three, leaving out the one at `skip` (0 or 3), and turning the three about if `reversed`.
    public static func dropChannel(_ src: Plane?, _ dest: Plane?, skip: Int, reversed: Bool) -> Int {
        let (src, dest, failure) = checked(src, dest)
        if failure != 0 { return failure }
        let first = skip == 0 ? 1 : 0
        for y in 0..<dest.height {
            let s = src.row(y, as: UInt8.self), d = dest.row(y, as: UInt8.self)
            for x in 0..<dest.width {
                let c = s + x * 4 + first, q = d + x * 3
                let pixel = reversed ? (c[2], c[1], c[0]) : (c[0], c[1], c[2])
                (q[0], q[1], q[2]) = pixel
            }
        }
        return Failure.none
    }

    /// Three channels to four, with alpha at `position` (0 or 3) from a plane or else a constant, and the colors
    /// multiplied by it if asked.
    public static func addAlpha(_ src: Plane?, alphaPlane: Plane?, alpha: UInt8, _ dest: Plane?, position: Int,
                                premultiply: Bool) -> Int {
        let (src, dest, failure) = checked(src, dest)
        if failure != 0 { return failure }
        let alphaPlane = alphaPlane?.data == nil ? nil : alphaPlane
        for y in 0..<dest.height {
            let s = src.row(y, as: UInt8.self), d = dest.row(y, as: UInt8.self)
            let alphas = alphaPlane?.row(y, as: UInt8.self)
            for x in 0..<dest.width {
                let p = s + x * 3, q = d + x * 4
                let a = alphas?[x] ?? alpha
                var c = (p[0], p[1], p[2])
                if premultiply {
                    let wide = Int(a)
                    c = (UInt8((Int(c.0) * wide + 127) / 255), UInt8((Int(c.1) * wide + 127) / 255),
                         UInt8((Int(c.2) * wide + 127) / 255))
                }
                if position == 0 { (q[0], q[1], q[2], q[3]) = (a, c.0, c.1, c.2) } else { (q[0], q[1], q[2], q[3]) = (c.0, c.1, c.2, a) }
            }
        }
        return Failure.none
    }

    /// Copies four-byte pixels, with `scalar` in the channels whose bits are set in `mask` (8 is the first).
    public static func overwriteChannels(scalar: UInt8, _ src: Plane?, _ dest: Plane?, mask: UInt8) -> Int {
        let (src, dest, failure) = checked(src, dest)
        if failure != 0 { return failure }
        for y in 0..<dest.height {
            let s = src.row(y, as: UInt8.self), d = dest.row(y, as: UInt8.self)
            for x in 0..<dest.width {
                for c in 0..<4 { d[x * 4 + c] = mask & (8 >> UInt8(c)) != 0 ? scalar : s[x * 4 + c] }
            }
        }
        return Failure.none
    }

    /// Multiplies the colors of four-byte pixels by the alpha at `alpha` (0 or 3), or divides them by it.
    public static func premultiply(_ src: Plane?, _ dest: Plane?, alpha: Int, forward: Bool) -> Int {
        let (src, dest, failure) = checked(src, dest)
        if failure != 0 { return failure }
        for y in 0..<dest.height {
            let s = src.row(y, as: UInt8.self), d = dest.row(y, as: UInt8.self)
            for x in 0..<dest.width {
                let p = s + x * 4, q = d + x * 4
                let a = Int(p[alpha])
                for c in 0..<4 {
                    if c == alpha {
                        q[c] = UInt8(a)
                    } else if forward {
                        q[c] = UInt8((Int(p[c]) * a + 127) / 255)
                    } else {
                        q[c] = a != 0 ? UInt8(min((Int(p[c]) * 255 + a / 2) / a, 255)) : 0
                    }
                }
            }
        }
        return Failure.none
    }

    /// How the pixels of a picture are moved.
    public enum Move {
        case horizontalReflection, verticalReflection, quarterTurnCounterclockwise, halfTurn, quarterTurnClockwise
    }

    /// Reflections and quarter turns of four-byte pixels. A destination pixel with no source is left as it was.
    public static func move(_ src: Plane?, _ dest: Plane?, _ move: Move) -> Int {
        guard let src, let dest, src.data != nil, dest.data != nil else { return Failure.invalidParameter }
        for y in 0..<dest.height {
            for x in 0..<dest.width {
                var sx = x, sy = y
                switch move {
                case .horizontalReflection: sx = src.width - 1 - x
                case .verticalReflection: sy = src.height - 1 - y
                case .quarterTurnCounterclockwise: (sx, sy) = (src.width - 1 - y, x)
                case .halfTurn: (sx, sy) = (src.width - 1 - x, src.height - 1 - y)
                case .quarterTurnClockwise: (sx, sy) = (y, src.height - 1 - x)
                }
                guard sx >= 0, sy >= 0, sx < src.width, sy < src.height else { continue }
                dest.row(y).storeBytes(of: src.row(sy).loadUnaligned(fromByteOffset: sx * 4, as: UInt32.self),
                                       toByteOffset: x * 4, as: UInt32.self)
            }
        }
        return Failure.none
    }

    /// Quarter turns counterclockwise by `rotation`: none, one, two or three.
    public static func rotate90(_ src: Plane?, _ dest: Plane?, rotation: UInt8) -> Int {
        switch rotation & 3 {
        case 0: copy(src, dest, pixelSize: 4)
        case 1: move(src, dest, .quarterTurnCounterclockwise)
        case 2: move(src, dest, .halfTurn)
        default: move(src, dest, .quarterTurnClockwise)
        }
    }

    /// Scales pixels of `channels` bytes: the mean of the area a pixel covers when shrinking, the nearest pixel when
    /// growing.
    public static func scale(_ src: Plane?, _ dest: Plane?, channels: Int) -> Int {
        guard let src, let dest, src.data != nil, dest.data != nil, src.width != 0, src.height != 0 else {
            return Failure.invalidParameter
        }
        let sx = Double(src.width) / Double(dest.width), sy = Double(src.height) / Double(dest.height)
        for y in 0..<dest.height {
            for x in 0..<dest.width {
                let x0 = Int(Double(x) * sx), y0 = Int(Double(y) * sy)
                var x1 = Int(Double(x + 1) * sx + 0.999999), y1 = Int(Double(y + 1) * sy + 0.999999)
                if x1 <= x0 { x1 = x0 + 1 }
                if y1 <= y0 { y1 = y0 + 1 }
                x1 = min(x1, src.width)
                y1 = min(y1, src.height)
                var sums: (UInt32, UInt32, UInt32, UInt32) = (0, 0, 0, 0)
                var count: UInt32 = 0
                withUnsafeMutableBytes(of: &sums) { raw in
                    let sums = raw.assumingMemoryBound(to: UInt32.self)
                    for yy in y0..<max(y1, y0) {
                        for xx in x0..<max(x1, x0) {
                            let p = src.pixel(xx, yy, channels)
                            for c in 0..<channels { sums[c] &+= UInt32(p[c]) }
                            count += 1
                        }
                    }
                    let d = dest.pixel(x, y, channels)
                    for c in 0..<channels { d[c] = UInt8(truncatingIfNeeded: (sums[c] + count / 2) / max(count, 1)) }
                }
            }
        }
        return Failure.none
    }
}
