import Foundation

/// The space a filter's arithmetic is done in.
public enum WorkingSpace: Sendable {
    /// Light is added linearly: the primaries of sRGB without its curve. What a context works in unless it is told otherwise.
    case linear
    /// Numbers are used as they are stored, for a context without color management.
    case unmanaged

    /// The light that an sRGB component stands for. Negative components mirror positive ones.
    @inline(__always) public static func decoded(_ value: Float) -> Float {
        let v = abs(value)
        let light = v <= 0.04045 ? v / 12.92 : powf((v + 0.055) / 1.055, 2.4)
        return value < 0 ? -light : light
    }

    /// The sRGB component for an amount of light. Negative amounts mirror positive ones.
    @inline(__always) public static func encoded(_ light: Float) -> Float {
        let v = abs(light)
        let value = v <= 0.0031308 ? v * 12.92 : 1.055 * powf(v, 1 / 2.4) - 0.055
        return light < 0 ? -value : value
    }

    /// A premultiplied color with a curve applied to its components as they are before the alpha.
    @inline(__always) static func apply(_ curve: (Float) -> Float, to c: PixelColor) -> PixelColor {
        guard c.w != 0 else { return c }
        if c.w == 1 { return PixelColor(curve(c.x), curve(c.y), curve(c.z), 1) }
        return PixelColor(curve(c.x / c.w) * c.w, curve(c.y / c.w) * c.w, curve(c.z / c.w) * c.w, c.w)
    }

    /// An sRGB color, premultiplied or opaque, as this space keeps it.
    public func fromSRGB(_ c: PixelColor) -> PixelColor { self == .linear ? WorkingSpace.apply(WorkingSpace.decoded, to: c) : c }

    /// An sRGB color that is not premultiplied, as this space keeps it.
    public func straightFromSRGB(_ c: PixelColor) -> PixelColor {
        self == .linear ? PixelColor(WorkingSpace.decoded(c.x), WorkingSpace.decoded(c.y), WorkingSpace.decoded(c.z), c.w) : c
    }

    /// A color of this space, premultiplied, as sRGB.
    public func toSRGB(_ c: PixelColor) -> PixelColor { self == .linear ? WorkingSpace.apply(WorkingSpace.encoded, to: c) : c }
}

/// CIE L*a*b* under the D50 white point, for colors in linear sRGB.
public enum LabColor {
    private static let white = (x: 0.9642, y: 1.0, z: 0.8249)

    /// L* is 0...100; the alpha is kept.
    public static func lab(_ c: PixelColor) -> PixelColor {
        let (r, g, b) = (Double(c.x), Double(c.y), Double(c.z))
        // From linear sRGB to XYZ, adapted from D65 to D50 by the Bradford method.
        let x = curve((0.4360747 * r + 0.3850649 * g + 0.1430804 * b) / white.x)
        let y = curve((0.2225045 * r + 0.7168786 * g + 0.0606169 * b) / white.y)
        let z = curve((0.0139322 * r + 0.0971045 * g + 0.7141733 * b) / white.z)
        return PixelColor(Float(116 * y - 16), Float(500 * (x - y)), Float(200 * (y - z)), c.w)
    }

    public static func linear(_ c: PixelColor) -> PixelColor {
        let y = (Double(c.x) + 16) / 116
        let (x, z) = (inverse(y + Double(c.y) / 500) * white.x, inverse(y - Double(c.z) / 200) * white.z)
        let light = inverse(y) * white.y
        return PixelColor(Float(3.1338561 * x - 1.6168667 * light - 0.4906146 * z),
                          Float(-0.9787684 * x + 1.9161415 * light + 0.0334540 * z),
                          Float(0.0719453 * x - 0.2289914 * light + 1.4052427 * z), c.w)
    }

    private static func curve(_ t: Double) -> Double { t > 216.0 / 24389 ? cbrt(t) : (24389.0 / 27 * t + 16) / 116 }
    private static func inverse(_ t: Double) -> Double { t > 6.0 / 29 ? t * t * t : (116 * t - 16) * 27 / 24389 }
}
