/// Compositing with alpha: blends of pictures with and without premultiplied colors, the blend modes, and
/// multiplying colors by alpha and dividing them by it.
public enum Alpha {
    /// The product of two bytes as fractions of 255, rounded.
    @inline(__always) static func mul255(_ a: UInt32, _ b: UInt32) -> UInt32 { (a * b + 127) / 255 }
    @inline(__always) static func saturated(_ value: UInt32) -> UInt8 { value > 255 ? 255 : UInt8(value) }
    /// A float as a byte; what isn't above zero, a NaN too, is zero.
    @inline(__always) static func byte(_ value: Float) -> UInt8 {
        if !(value > 0) { return 0 }
        return value >= 255 ? 255 : UInt8(value + 0.5)
    }

    /// Visits every pixel of the destination with the pixels of two sources at least as large: pointers to the
    /// `T`s of the top, the bottom and the destination.
    @inline(__always)
    static func each<T>(_ top: Plane?, _ bottom: Plane?, _ dest: Plane?, _ type: T.Type, channels: Int,
                        _ body: (UnsafePointer<T>, UnsafePointer<T>, UnsafeMutablePointer<T>) -> Void) -> Int {
        let (top, dest, failure) = checked(top, dest)
        if failure != 0 { return failure }
        let (bottom, _, second) = checked(bottom, dest)
        if second != 0 { return second }
        for y in 0..<dest.height {
            let t = top.row(y, as: T.self), b = bottom.row(y, as: T.self), d = dest.row(y, as: T.self)
            for x in 0..<dest.width { body(t + x * channels, b + x * channels, d + x * channels) }
        }
        return Failure.none
    }

    // MARK: Colors not multiplied by alpha

    /// One picture over another, 8-bit ARGB, neither premultiplied.
    public static func blend8(_ top: Plane?, _ bottom: Plane?, _ dest: Plane?) -> Int {
        each(top, bottom, dest, UInt8.self, channels: 4) { t, b, d in
            // Colors in float, alpha in integers.
            let ta = UInt32(t[0]), ba = UInt32(b[0])
            let share = Float(ta) / 255, rest = 1 - share, under = rest * Float(ba) / 255, a = share + under
            let pixel = (saturated(ta + mul255(255 - ta, ba)),
                         a > 0 ? byte((Float(t[1]) * share + under * Float(b[1])) / a) : 0,
                         a > 0 ? byte((Float(t[2]) * share + under * Float(b[2])) / a) : 0,
                         a > 0 ? byte((Float(t[3]) * share + under * Float(b[3])) / a) : 0)
            (d[0], d[1], d[2], d[3]) = pixel
        }
    }

    /// One picture over another, float ARGB, neither premultiplied.
    public static func blendF(_ top: Plane?, _ bottom: Plane?, _ dest: Plane?) -> Int {
        each(top, bottom, dest, Float.self, channels: 4) { t, b, d in
            let ta = t[0], rest = 1 - ta, ba = b[0], a = ta + rest * ba
            let pixel = (a, a == 0 ? 0 : (t[1] * ta + rest * ba * b[1]) / a, a == 0 ? 0 : (t[2] * ta + rest * ba * b[2]) / a,
                         a == 0 ? 0 : (t[3] * ta + rest * ba * b[3]) / a)
            (d[0], d[1], d[2], d[3]) = pixel
        }
    }

    /// A picture that isn't premultiplied over one that is, 8-bit ARGB.
    public static func blendOntoPremultiplied8(_ top: Plane?, _ bottom: Plane?, _ dest: Plane?) -> Int {
        each(top, bottom, dest, UInt8.self, channels: 4) { t, b, d in
            let ta = UInt32(t[0]), rest = 255 - ta
            let pixel = (saturated((ta * 255 + rest * UInt32(b[0]) + 127) / 255),
                         saturated((UInt32(t[1]) * ta + rest * UInt32(b[1]) + 127) / 255),
                         saturated((UInt32(t[2]) * ta + rest * UInt32(b[2]) + 127) / 255),
                         saturated((UInt32(t[3]) * ta + rest * UInt32(b[3]) + 127) / 255))
            (d[0], d[1], d[2], d[3]) = pixel
        }
    }

    /// A picture that isn't premultiplied over one that is, float ARGB.
    public static func blendOntoPremultipliedF(_ top: Plane?, _ bottom: Plane?, _ dest: Plane?) -> Int {
        each(top, bottom, dest, Float.self, channels: 4) { t, b, d in
            let ta = t[0], rest = 1 - ta
            let pixel = (ta + rest * b[0], t[1] * ta + rest * b[1], t[2] * ta + rest * b[2], t[3] * ta + rest * b[3])
            (d[0], d[1], d[2], d[3]) = pixel
        }
    }

    // MARK: Colors multiplied by alpha

    /// One premultiplied picture over another, 8-bit ARGB.
    public static func premultipliedBlend8(_ top: Plane?, _ bottom: Plane?, _ dest: Plane?) -> Int {
        each(top, bottom, dest, UInt8.self, channels: 4) { t, b, d in
            let rest = 255 - UInt32(t[0])
            let pixel = (saturated(UInt32(t[0]) + mul255(rest, UInt32(b[0]))), saturated(UInt32(t[1]) + mul255(rest, UInt32(b[1]))),
                         saturated(UInt32(t[2]) + mul255(rest, UInt32(b[2]))), saturated(UInt32(t[3]) + mul255(rest, UInt32(b[3]))))
            (d[0], d[1], d[2], d[3]) = pixel
        }
    }

    /// One premultiplied picture over another, float ARGB.
    public static func premultipliedBlendF(_ top: Plane?, _ bottom: Plane?, _ dest: Plane?) -> Int {
        each(top, bottom, dest, Float.self, channels: 4) { t, b, d in
            let rest = 1 - t[0]
            let pixel = (t[0] + rest * b[0], t[1] + rest * b[1], t[2] + rest * b[2], t[3] + rest * b[3])
            (d[0], d[1], d[2], d[3]) = pixel
        }
    }

    /// One premultiplied picture, made fainter by a constant, over another, 8-bit ARGB. The quotients are cut off,
    /// not rounded.
    public static func premultipliedConstantBlend8(_ top: Plane?, alpha: UInt8, _ bottom: Plane?, _ dest: Plane?) -> Int {
        let constant = UInt32(alpha)
        return each(top, bottom, dest, UInt8.self, channels: 4) { t, b, d in
            let rest = 255 * 255 - UInt32(t[0]) * constant
            let pixel = (saturated((UInt32(t[0]) * constant * 255 + rest * UInt32(b[0])) / (255 * 255)),
                         saturated((UInt32(t[1]) * constant * 255 + rest * UInt32(b[1])) / (255 * 255)),
                         saturated((UInt32(t[2]) * constant * 255 + rest * UInt32(b[2])) / (255 * 255)),
                         saturated((UInt32(t[3]) * constant * 255 + rest * UInt32(b[3])) / (255 * 255)))
            (d[0], d[1], d[2], d[3]) = pixel
        }
    }

    /// One premultiplied picture, made fainter by a constant, over another, float ARGB.
    public static func premultipliedConstantBlendF(_ top: Plane?, alpha: Float, _ bottom: Plane?, _ dest: Plane?) -> Int {
        each(top, bottom, dest, Float.self, channels: 4) { t, b, d in
            let rest = 1 - t[0] * alpha
            let pixel = (t[0] * alpha + rest * b[0], t[1] * alpha + rest * b[1], t[2] * alpha + rest * b[2], t[3] * alpha + rest * b[3])
            (d[0], d[1], d[2], d[3]) = pixel
        }
    }

    /// How the colors of two premultiplied pictures are combined.
    public enum Mode { case multiply, screen, darken, lighten }

    /// A blend mode of two premultiplied 8-bit RGBA pictures: the colors by the mode, the alpha as one over the other.
    public static func blend(_ top: Plane?, _ bottom: Plane?, _ dest: Plane?, mode: Mode) -> Int {
        each(top, bottom, dest, UInt8.self, channels: 4) { t, b, d in
            let ta = UInt32(t[3]), ba = UInt32(b[3])
            @inline(__always) func color(_ c: Int) -> UInt8 {
                let tc = UInt32(t[c]), bc = UInt32(b[c])
                let value: Int
                switch mode {
                case .multiply: value = Int(((255 - ta) * bc + (255 - ba) * tc + tc * bc + 127) / 255)
                case .screen: value = Int(tc + bc) - Int(mul255(tc, bc))
                case .darken: value = Int(min(tc + mul255(255 - ta, bc), bc + mul255(255 - ba, tc)))
                case .lighten: value = Int(max(tc + mul255(255 - ta, bc), bc + mul255(255 - ba, tc)))
                }
                return UInt8(min(max(value, 0), 255))
            }
            let pixel = (color(0), color(1), color(2), saturated(ta + mul255(255 - ta, ba)))
            (d[0], d[1], d[2], d[3]) = pixel
        }
    }

    // MARK: Multiplying by alpha

    @inline(__always) static func divided8(_ color: UInt32, _ alpha: UInt32) -> UInt8 {
        alpha == 0 ? 0 : UInt8((min(color, alpha) * 255 + alpha / 2) / alpha)
    }
    @inline(__always) static func divided16(_ color: UInt32, _ alpha: UInt32) -> UInt16 {
        alpha == 0 ? 0 : UInt16((UInt64(min(color, alpha)) * 65535 + UInt64(alpha / 2)) / UInt64(alpha))
    }
    /// With no alpha there is no color.
    @inline(__always) static func dividedF(_ color: Float, _ alpha: Float) -> Float { alpha == 0 ? 0 : color / alpha }

    /// A plane of 8-bit colors multiplied by a plane of alpha, or divided by it.
    public static func premultiplyPlanar8(_ src: Plane?, alpha: Plane?, _ dest: Plane?, forward: Bool) -> Int {
        each(src, alpha, dest, UInt8.self, channels: 1) { c, a, d in
            d[0] = forward ? UInt8(mul255(UInt32(c[0]), UInt32(a[0]))) : divided8(UInt32(c[0]), UInt32(a[0]))
        }
    }

    /// A plane of float colors multiplied by a plane of alpha, or divided by it.
    public static func premultiplyPlanarF(_ src: Plane?, alpha: Plane?, _ dest: Plane?, forward: Bool) -> Int {
        each(src, alpha, dest, Float.self, channels: 1) { c, a, d in d[0] = forward ? c[0] * a[0] : dividedF(c[0], a[0]) }
    }

    /// What the channels of a pixel are.
    public enum Channel { case unsigned16, float32, float16 }

    /// The colors of four-channel pixels multiplied by the alpha at `position` (0 or 3), or divided by it.
    public static func premultiply(_ src: Plane?, _ dest: Plane?, alphaAt position: Int, _ channel: Channel, forward: Bool) -> Int {
        let (src, dest, failure) = checked(src, dest)
        if failure != 0 { return failure }
        for y in 0..<dest.height {
            switch channel {
            case .unsigned16:
                let s = src.row(y, as: UInt16.self), d = dest.row(y, as: UInt16.self)
                for x in 0..<dest.width {
                    let a = UInt32(s[x * 4 + position])
                    for c in 0..<4 {
                        let value = s[x * 4 + c]
                        d[x * 4 + c] = c == position ? value
                            : forward ? UInt16((UInt32(value) * a + 32767) / 65535) : divided16(UInt32(value), a)
                    }
                }
            case .float32:
                let s = src.row(y, as: Float.self), d = dest.row(y, as: Float.self)
                for x in 0..<dest.width {
                    let a = s[x * 4 + position]
                    for c in 0..<4 {
                        let value = s[x * 4 + c]
                        d[x * 4 + c] = c == position ? value : forward ? value * a : dividedF(value, a)
                    }
                }
            case .float16:
                let s = src.row(y, as: UInt16.self), d = dest.row(y, as: UInt16.self)
                for x in 0..<dest.width {
                    let a = halfToFloat(s[x * 4 + position])
                    for c in 0..<4 {
                        let bits = s[x * 4 + c]
                        if c == position {
                            d[x * 4 + c] = bits
                        } else {
                            let value = halfToFloat(bits)
                            d[x * 4 + c] = floatToHalf(forward ? value * a : dividedF(value, a))
                        }
                    }
                }
            }
        }
        return Failure.none
    }
}
