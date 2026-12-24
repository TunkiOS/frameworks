/// Conversions between pixel depths and layouts: 8-bit, 16-bit, half and single float, the packed 16-bit colors,
/// planes of 1, 2 and 4 bits, taking and replacing channels, flattening onto a background, tables, and Y'CbCr.
public enum Conversion {
    // MARK: Depths

    /// Bytes to floats, 0 and 255 becoming `min` and `max`.
    public static func planar8ToF(_ src: Plane?, _ dest: Plane?, max: Float, min: Float) -> Int {
        let step = (max - min) / 255
        return eachPixel(src, dest, UInt8.self, 1, Float.self, 1) { s, d in d[0] = min + Float(s[0]) * step }
    }

    /// Floats to bytes, `min` and `max` becoming 0 and 255.
    public static func planarFTo8(_ src: Plane?, _ dest: Plane?, max: Float, min: Float) -> Int {
        let scale = 255 / (max - min)
        return eachPixel(src, dest, Float.self, 1, UInt8.self, 1) { s, d in d[0] = roundedByte((s[0] - min) * scale) }
    }

    /// Bytes to 16 bits, keeping each value's share of the range.
    public static func planar8To16U(_ src: Plane?, _ dest: Plane?) -> Int {
        eachPixel(src, dest, UInt8.self, 1, UInt16.self, 1) { s, d in d[0] = UInt16(s[0]) * 257 }
    }

    /// 16 bits to bytes, rounded.
    public static func planar16UTo8(_ src: Plane?, _ dest: Plane?) -> Int {
        eachPixel(src, dest, UInt16.self, 1, UInt8.self, 1) { s, d in d[0] = UInt8((UInt32(s[0]) * 255 + 32767) / 65535) }
    }

    /// 16 bits to floats: `offset + scale * value`.
    public static func planar16UToF(_ src: Plane?, _ dest: Plane?, offset: Float, scale: Float) -> Int {
        eachPixel(src, dest, UInt16.self, 1, Float.self, 1) { s, d in d[0] = offset + scale * Float(s[0]) }
    }

    /// Floats to 16 bits: `(value - offset) / scale`, rounded and kept in range.
    public static func planarFTo16U(_ src: Plane?, _ dest: Plane?, offset: Float, scale: Float) -> Int {
        let inverse = 1 / scale
        return eachPixel(src, dest, Float.self, 1, UInt16.self, 1) { s, d in d[0] = roundedWord((s[0] - offset) * inverse) }
    }

    /// Half floats to floats.
    public static func planar16FToF(_ src: Plane?, _ dest: Plane?) -> Int {
        eachPixel(src, dest, UInt16.self, 1, Float.self, 1) { s, d in d[0] = halfToFloat(s[0]) }
    }

    /// Floats to the nearest half floats.
    public static func planarFTo16F(_ src: Plane?, _ dest: Plane?) -> Int {
        eachPixel(src, dest, Float.self, 1, UInt16.self, 1) { s, d in d[0] = floatToHalf(s[0]) }
    }

    /// Half floats from zero to one, to bytes.
    public static func planar16FTo8(_ src: Plane?, _ dest: Plane?) -> Int {
        eachPixel(src, dest, UInt16.self, 1, UInt8.self, 1) { s, d in d[0] = roundedByte(halfToFloat(s[0]) * 255) }
    }

    /// Bytes to half floats from zero to one.
    public static func planar8To16F(_ src: Plane?, _ dest: Plane?) -> Int {
        eachPixel(src, dest, UInt8.self, 1, UInt16.self, 1) { s, d in d[0] = floatToHalf(Float(s[0]) / 255) }
    }

    /// Half floats from zero to one, to 16 bits.
    public static func planar16FTo16U(_ src: Plane?, _ dest: Plane?) -> Int {
        eachPixel(src, dest, UInt16.self, 1, UInt16.self, 1) { s, d in d[0] = roundedWord(halfToFloat(s[0]) * 65535) }
    }

    /// 16 bits to half floats from zero to one.
    public static func planar16UTo16F(_ src: Plane?, _ dest: Plane?) -> Int {
        eachPixel(src, dest, UInt16.self, 1, UInt16.self, 1) { s, d in d[0] = floatToHalf(Float(s[0]) / 65535) }
    }

    /// Keeps floats between two bounds.
    public static func clip(_ src: Plane?, _ dest: Plane?, max: Float, min: Float) -> Int {
        eachPixel(src, dest, Float.self, 1, Float.self, 1) { s, d in
            let value = s[0]
            d[0] = value > max ? max : value < min ? min : value
        }
    }

    /// Four float channels to three, leaving out the one at `skip` (0 or 3).
    public static func dropFloatChannel(_ src: Plane?, _ dest: Plane?, skip: Int) -> Int {
        let first = skip == 0 ? 1 : 0
        return eachPixel(src, dest, Float.self, 4, Float.self, 3) { s, d in
            let pixel = (s[first], s[first + 1], s[first + 2])
            (d[0], d[1], d[2]) = pixel
        }
    }

    // MARK: Channels

    /// One channel of four as a plane.
    public static func extractChannel<T>(_ src: Plane?, _ dest: Plane?, index: Int, _ type: T.Type) -> Int {
        guard (0...3).contains(index) else { return Failure.invalidParameter }
        return eachPixel(src, dest, T.self, 4, T.self, 1) { s, d in d[0] = s[index] }
    }

    /// Whether a mask names a channel: its bit 3 is the first channel, its bit 0 the fourth.
    @inline(__always) static func masked(_ mask: UInt8, _ channel: Int) -> Bool { mask & (8 >> UInt8(channel)) != 0 }

    /// Copies four-channel pixels, with the channels of `pixel` in those the mask names.
    public static func overwriteChannels<T>(pixel: UnsafePointer<T>, _ src: Plane?, _ dest: Plane?, mask: UInt8) -> Int {
        let pixel = (pixel[0], pixel[1], pixel[2], pixel[3])
        return eachPixel(src, dest, T.self, 4, T.self, 4) { s, d in
            let result = (masked(mask, 0) ? pixel.0 : s[0], masked(mask, 1) ? pixel.1 : s[1], masked(mask, 2) ? pixel.2 : s[2],
                          masked(mask, 3) ? pixel.3 : s[3])
            (d[0], d[1], d[2], d[3]) = result
        }
    }

    /// Copies four-channel float pixels, with `scalar` in the channels the mask names.
    public static func overwriteChannels(scalar: Float, _ src: Plane?, _ dest: Plane?, mask: UInt8) -> Int {
        withUnsafeTemporaryAllocation(of: Float.self, capacity: 4) { pixel in
            pixel.initialize(repeating: scalar)
            return overwriteChannels(pixel: UnsafePointer(pixel.baseAddress.unsafelyUnwrapped), src, dest, mask: mask)
        }
    }

    /// Fills a plane with one value.
    public static func fill<T>(_ dest: Plane?, _ value: T) -> Int {
        guard let dest, dest.data != nil else { return Failure.nullPointerArgument }
        for y in 0..<dest.height {
            let row = dest.row(y, as: T.self)
            for x in 0..<dest.width { row[x] = value }
        }
        return Failure.none
    }

    /// The channels the mask names from a plane, the rest from four-channel pixels.
    public static func overwriteChannels<T>(plane: Plane?, _ original: Plane?, _ dest: Plane?, mask: UInt8, _ type: T.Type) -> Int {
        let (original, dest, failure) = checked(original, dest)
        if failure != 0 { return failure }
        let (plane, _, second) = checked(plane, dest)
        if second != 0 { return second }
        for y in 0..<dest.height {
            let n = plane.row(y, as: T.self), o = original.row(y, as: T.self), d = dest.row(y, as: T.self)
            for x in 0..<dest.width {
                let value = n[x], p = o + x * 4, q = d + x * 4
                let pixel = (masked(mask, 0) ? value : p[0], masked(mask, 1) ? value : p[1], masked(mask, 2) ? value : p[2],
                             masked(mask, 3) ? value : p[3])
                (q[0], q[1], q[2], q[3]) = pixel
            }
        }
        return Failure.none
    }

    /// The channels the mask names from one four-channel picture, the rest from another.
    public static func selectChannels<T>(new: Plane?, _ original: Plane?, _ dest: Plane?, mask: UInt8, _ type: T.Type) -> Int {
        let (original, dest, failure) = checked(original, dest)
        if failure != 0 { return failure }
        let (new, _, second) = checked(new, dest)
        if second != 0 { return second }
        for y in 0..<dest.height {
            let n = new.row(y, as: T.self), o = original.row(y, as: T.self), d = dest.row(y, as: T.self)
            for x in 0..<dest.width {
                let a = n + x * 4, p = o + x * 4, q = d + x * 4
                let pixel = (masked(mask, 0) ? a[0] : p[0], masked(mask, 1) ? a[1] : p[1], masked(mask, 2) ? a[2] : p[2],
                             masked(mask, 3) ? a[3] : p[3])
                (q[0], q[1], q[2], q[3]) = pixel
            }
        }
        return Failure.none
    }

    /// Destination channel i takes source channel `map[i]`, for four channels of one type.
    public static func permute<T>(_ src: Plane?, _ dest: Plane?, map: UnsafePointer<UInt8>, _ type: T.Type) -> Int {
        let order = (Int(map[0]), Int(map[1]), Int(map[2]), Int(map[3]))
        guard order.0 <= 3, order.1 <= 3, order.2 <= 3, order.3 <= 3 else { return Failure.invalidParameter }
        return eachPixel(src, dest, T.self, 4, T.self, 4) { s, d in
            let pixel = (s[order.0], s[order.1], s[order.2], s[order.3])
            (d[0], d[1], d[2], d[3]) = pixel
        }
    }

    // MARK: Flattening

    /// Four 8-bit channels with alpha at `alpha` (0 or 3) laid over a background, which is in the source's order,
    /// leaving three.
    public static func flatten8(_ src: Plane?, _ dest: Plane?, background: UnsafePointer<UInt8>, premultiplied: Bool, alpha: Int) -> Int {
        let first = alpha == 0 ? 1 : 0
        let back = (UInt32(background[first]), UInt32(background[first + 1]), UInt32(background[first + 2]))
        return eachPixel(src, dest, UInt8.self, 4, UInt8.self, 3) { s, d in
            let a = UInt32(s[alpha]), rest = 255 - a
            @inline(__always) func mixed(_ color: UInt32, _ back: UInt32) -> UInt8 {
                // A premultiplied color is at most its alpha.
                premultiplied ? UInt8(min(min(color, a) + (rest * back + 127) / 255, 255)) : UInt8((color * a + rest * back + 127) / 255)
            }
            let pixel = (mixed(UInt32(s[first]), back.0), mixed(UInt32(s[first + 1]), back.1), mixed(UInt32(s[first + 2]), back.2))
            (d[0], d[1], d[2]) = pixel
        }
    }

    /// The same for float channels.
    public static func flattenF(_ src: Plane?, _ dest: Plane?, background: UnsafePointer<Float>, premultiplied: Bool, alpha: Int) -> Int {
        let first = alpha == 0 ? 1 : 0
        let back = (background[first], background[first + 1], background[first + 2])
        return eachPixel(src, dest, Float.self, 4, Float.self, 3) { s, d in
            let a = s[alpha], rest = 1 - a
            @inline(__always) func mixed(_ color: Float, _ back: Float) -> Float {
                premultiplied ? (color > a ? a : color) + rest * back : color * a + rest * back
            }
            let pixel = (mixed(s[first], back.0), mixed(s[first + 1], back.1), mixed(s[first + 2], back.2))
            (d[0], d[1], d[2]) = pixel
        }
    }

    // MARK: Tables

    /// Each byte's entry in a table of 256.
    public static func lookup<T>(_ src: Plane?, _ dest: Plane?, table: UnsafePointer<T>?) -> Int {
        guard let table else { return Failure.nullPointerArgument }
        return eachPixel(src, dest, UInt8.self, 1, T.self, 1) { s, d in d[0] = table[Int(s[0])] }
    }

    // MARK: Y'CbCr

    /// How Y'CbCr samples become RGB. It is what the 128 bytes of a conversion hold.
    public struct YpCbCrToRGB {
        static let mark: UInt32 = 0x5059_4343
        var mark: UInt32 = YpCbCrToRGB.mark
        var yBias: Int32, cBias: Int32, yMin: Int32, yMax: Int32, cMin: Int32, cMax: Int32
        /// Per code value, to luma from 0 to 1 and chroma from -0.5 to 0.5.
        var yScale: Float, cScale: Float
        var yp: Float, crR: Float, crG: Float, cbG: Float, cbB: Float
        var sourceType: Int32, destType: Int32

        /// From a matrix (Yp, Cr_R, Cr_G, Cb_G, Cb_B) and a range (Yp_bias, CbCr_bias, YpRangeMax, CbCrRangeMax, YpMax,
        /// YpMin, CbCrMax, CbCrMin).
        public init(matrix: UnsafePointer<Float>, range: UnsafePointer<Int32>, sourceType: Int32, destType: Int32) {
            (yBias, cBias, yMax, yMin, cMax, cMin) = (range[0], range[1], range[4], range[5], range[6], range[7])
            yScale = 1 / Float(range[2] - range[0])
            cScale = 0.5 / Float(range[3] - range[1])
            (yp, crR, crG, cbG, cbB) = (matrix[0], matrix[1], matrix[2], matrix[3], matrix[4])
            (self.sourceType, self.destType) = (sourceType, destType)
        }

        /// Whether this was made by `init`, and not memory of something else.
        public var isValid: Bool { mark == YpCbCrToRGB.mark }

        @inline(__always) func rgb(_ y: Int32, _ cb: Int32, _ cr: Int32) -> (UInt8, UInt8, UInt8) {
            let luma = yp * Float(y - yBias) * yScale
            let b = Float(cb - cBias) * cScale, r = Float(cr - cBias) * cScale
            return (roundedByte((luma + crR * r) * 255), roundedByte((luma + crG * r + cbG * b) * 255), roundedByte((luma + cbB * b) * 255))
        }
    }

    /// A plane of luma and a half-size plane of chroma pairs to four 8-bit channels: alpha, red, green and blue,
    /// moved by `map` if there is one.
    public static func ycbcr420ToARGB(luma: Plane?, chroma: Plane?, _ dest: Plane?, _ conversion: YpCbCrToRGB,
                                      map: UnsafePointer<UInt8>?, alpha: UInt8) -> Int {
        guard let luma, let chroma, let dest, luma.data != nil, chroma.data != nil, dest.data != nil else {
            return Failure.nullPointerArgument
        }
        guard conversion.isValid else { return Failure.invalidParameter }
        if dest.width > luma.width || dest.height > luma.height || (dest.width + 1) / 2 > chroma.width
            || (dest.height + 1) / 2 > chroma.height {
            return Failure.roiLargerThanInputBuffer
        }
        let order = map.map { (Int($0[0] & 3), Int($0[1] & 3), Int($0[2] & 3), Int($0[3] & 3)) } ?? (0, 1, 2, 3)
        for y in 0..<dest.height {
            let l = luma.row(y, as: UInt8.self), c = chroma.row(y / 2, as: UInt8.self), d = dest.row(y, as: UInt8.self)
            for x in 0..<dest.width {
                let rgb = conversion.rgb(Int32(l[x]), Int32(c[x / 2 * 2]), Int32(c[x / 2 * 2 + 1]))
                withUnsafeBytes(of: (alpha, rgb.0, rgb.1, rgb.2)) { argb in
                    let q = d + x * 4
                    (q[0], q[1], q[2], q[3]) = (argb[order.0], argb[order.1], argb[order.2], argb[order.3])
                }
            }
        }
        return Failure.none
    }

    // MARK: Packed 16-bit colors and planes of less than a byte

    // The pixels are 16-bit words in the machine's byte order: ARGB1555 has alpha in bit 15, then 5 bits each of red,
    // green and blue; RGB565 has 5 bits of red, 6 of green and 5 of blue. Widening rounds to the nearest.
    @inline(__always) static func widen5(_ v: UInt32) -> UInt8 { UInt8((v * 255 + 15) / 31) }
    @inline(__always) static func widen6(_ v: UInt32) -> UInt8 { UInt8((v * 255 + 31) / 63) }
    @inline(__always) static func narrow5(_ v: UInt8) -> UInt32 { (UInt32(v) * 31 + 127) / 255 }
    @inline(__always) static func narrow6(_ v: UInt8) -> UInt32 { (UInt32(v) * 63 + 127) / 255 }

    /// One bit of alpha and five of each color, to bytes.
    public static func argb1555To8888(_ src: Plane?, _ dest: Plane?) -> Int {
        eachPixel(src, dest, UInt16.self, 1, UInt8.self, 4) { s, d in
            let p = UInt32(s[0])
            (d[0], d[1], d[2], d[3]) = (p & 0x8000 != 0 ? 255 : 0, widen5((p >> 10) & 31), widen5((p >> 5) & 31), widen5(p & 31))
        }
    }

    /// Bytes to one bit of alpha and five of each color.
    public static func argb8888To1555(_ src: Plane?, _ dest: Plane?) -> Int {
        eachPixel(src, dest, UInt8.self, 4, UInt16.self, 1) { s, d in
            let a = (UInt32(s[0]) + 127) / 255
            d[0] = UInt16((a << 15) | (narrow5(s[1]) << 10) | (narrow5(s[2]) << 5) | narrow5(s[3]))
        }
    }

    /// RGB565 to four 8-bit channels, with red, green, blue and a constant alpha at the given places.
    public static func rgb565To8888(alpha: UInt8, _ src: Plane?, _ dest: Plane?, red: Int, green: Int, blue: Int, alphaAt: Int) -> Int {
        eachPixel(src, dest, UInt16.self, 1, UInt8.self, 4) { s, d in
            let p = UInt32(s[0])
            d[red] = widen5(p >> 11)
            d[green] = widen6((p >> 5) & 63)
            d[blue] = widen5(p & 31)
            d[alphaAt] = alpha
        }
    }

    /// Four 8-bit channels to RGB565, with red, green and blue at the given places and no alpha.
    public static func rgb565From8888(_ src: Plane?, _ dest: Plane?, red: Int, green: Int, blue: Int) -> Int {
        eachPixel(src, dest, UInt8.self, 4, UInt16.self, 1) { s, d in
            d[0] = UInt16((narrow5(s[red]) << 11) | (narrow6(s[green]) << 5) | narrow5(s[blue]))
        }
    }

    /// A plane of 1-, 2- or 4-bit pixels to bytes: a byte's first pixel is in its high bits, and the values are spread
    /// over the whole range.
    public static func expandPlanar(_ src: Plane?, _ dest: Plane?, bits: Int) -> Int {
        let (src, dest, failure) = checked(src, dest)
        if failure != 0 { return failure }
        let perByte = 8 / bits, mask = (1 << bits) - 1, scale = 255 / mask
        for y in 0..<dest.height {
            let s = src.row(y, as: UInt8.self), d = dest.row(y, as: UInt8.self)
            for x in 0..<dest.width {
                let shift = 8 - bits * (x % perByte + 1)
                d[x] = UInt8(((Int(s[x / perByte]) >> shift) & mask) * scale)
            }
        }
        return Failure.none
    }
}
