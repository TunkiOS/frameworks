#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

/// How a number of a color becomes light, as a profile of the International Color Consortium says it: `(a * x + b) ^ power` from `start`
/// on, and `slope * x` before it.
public struct ToneCurve: Equatable, Sendable {
    public var power: Double, a = 1.0, b = 0.0, slope = 0.0, start = 0.0
    public init(power: Double, a: Double = 1, b: Double = 0, slope: Double = 0, start: Double = 0) {
        (self.power, self.a, self.b, self.slope, self.start) = (power, a, b, slope, start)
    }

    public func light(_ x: Double) -> Double { x >= start ? pow(a * x + b, power) : slope * x }
}

/// The colors that numbers stand for in a coded picture, as far as a profile can say it.
public struct ColorProfile: Equatable, Sendable {
    /// Where red, green, blue and white are in the CIE 1931 diagram.
    public var red: (x: Double, y: Double), green: (x: Double, y: Double), blue: (x: Double, y: Double), white: (x: Double, y: Double)
    public var curve: ToneCurve

    public static func == (a: ColorProfile, b: ColorProfile) -> Bool {
        a.curve == b.curve && a.red == b.red && a.green == b.green && a.blue == b.blue && a.white == b.white
    }

    /// The profile for code points of H.273, whose numbers are in that standard.
    ///
    /// - Parameter gamma: The power for a picture that names its own.
    // QUIRK: a picture with a camera's curve is shown with the power 1.961 and not with that curve turned around. One with a curve that
    // isn't known, and those that go beyond the white of paper, have the power 1.8. Primaries that aren't known are those of old tubes.
    // Observed on macOS 27.0 by matching the grays of a space that CVImageBufferCreateColorSpaceFromAttachments made to linear light;
    // testColorSpaces pins it.
    public init(primaries: Int, transferFunction: Int, gamma: Double? = nil) {
        let day = (x: 0.3127, y: 0.3290)
        switch primaries {
        case 1: (red, green, blue, white) = ((0.640, 0.330), (0.300, 0.600), (0.150, 0.060), day)
        case 5: (red, green, blue, white) = ((0.640, 0.330), (0.290, 0.600), (0.150, 0.060), day)
        case 6: (red, green, blue, white) = ((0.630, 0.340), (0.310, 0.595), (0.155, 0.070), day)
        case 9: (red, green, blue, white) = ((0.708, 0.292), (0.170, 0.797), (0.131, 0.046), day)
        case 11: (red, green, blue, white) = ((0.680, 0.320), (0.265, 0.690), (0.150, 0.060), (0.314, 0.351))
        case 12: (red, green, blue, white) = ((0.680, 0.320), (0.265, 0.690), (0.150, 0.060), day)
        default: (red, green, blue, white) = ((0.630, 0.340), (0.295, 0.605), (0.155, 0.077), day)
        }
        switch transferFunction {
        case 1, 6, 7, 14, 15: curve = ToneCurve(power: 1.961)
        case 8: curve = ToneCurve(power: 1)
        case 13: curve = ToneCurve(power: 2.4, a: 1 / 1.055, b: 0.055 / 1.055, slope: 1 / 12.92, start: 0.04045)
        case 16, 18: curve = ToneCurve(power: 1.8)
        case 17: curve = ToneCurve(power: 2.6)
        default: curve = ToneCurve(power: gamma.flatMap { $0 > 0 && $0 < 100 ? $0 : nil } ?? 1.8)
        }
    }

    typealias Vector = [Double]
    /// The light a profile is made for, D50.
    static let paper: Vector = [0.9642, 1, 0.8249]

    /// Red, green and blue in the light of D50, whose sum is its white.
    var colorants: [Vector] {
        func xyz(_ c: (x: Double, y: Double)) -> Vector { [c.x / c.y, 1, (1 - c.x - c.y) / c.y] }
        let columns = [red, green, blue].map(xyz), light = xyz(white)
        let shares = Self.solve(columns, light)
        // The cones of Bradford's transform see the white of the picture as that of paper.
        let cones: [Vector] = [[0.8951, -0.7502, 0.0389], [0.2664, 1.7135, -0.0685], [-0.1614, 0.0367, 1.0296]]
        func seen(_ v: Vector) -> Vector { (0..<3).map { row in (0..<3).reduce(0) { $0 + cones[$1][row] * v[$1] } } }
        let from = seen(light), to = seen(Self.paper)
        return zip(columns, shares).map { column, share in
            let adapted = zip(seen(column.map { $0 * share }), zip(from, to)).map { $0 * $1.1 / $1.0 }
            return Self.solve(cones, adapted)
        }
    }

    /// The shares of three columns that add up to a vector.
    static func solve(_ columns: [Vector], _ result: Vector) -> Vector {
        func determinant(_ c: [Vector]) -> Double {
            c[0][0] * (c[1][1] * c[2][2] - c[2][1] * c[1][2]) - c[1][0] * (c[0][1] * c[2][2] - c[2][1] * c[0][2])
                + c[2][0] * (c[0][1] * c[1][2] - c[1][1] * c[0][2])
        }
        let whole = determinant(columns)
        return (0..<3).map { index in
            var changed = columns
            changed[index] = result
            return determinant(changed) / whole
        }
    }

    /// The profile as a file, in the fourth version of the format (ISO 15076-1).
    public func file(named name: String) -> [UInt8] {
        func big(_ value: UInt32) -> [UInt8] { [24, 16, 8, 0].map { UInt8(truncatingIfNeeded: value >> $0) } }
        func fixed(_ value: Double) -> [UInt8] { big(UInt32(bitPattern: Int32((value * 65536).rounded()))) }
        func text(_ value: String) -> [UInt8] {
            let units = Array(value.utf16)
            return Array("mluc".utf8) + big(0) + big(1) + big(12) + Array("enUS".utf8) + big(UInt32(units.count * 2)) + big(28)
                + units.flatMap { [UInt8($0 >> 8), UInt8(truncatingIfNeeded: $0)] }
        }
        func color(_ v: Vector) -> [UInt8] { Array("XYZ ".utf8) + big(0) + v.flatMap(fixed) }
        let tone = Array("para".utf8) + big(0) + [0, 3, 0, 0]
            + [curve.power, curve.a, curve.b, curve.slope, curve.start].flatMap(fixed)
        let colors = colorants
        let tags: [(String, [UInt8])] = [
            ("desc", text(name)), ("cprt", text("No copyright, use freely")), ("wtpt", color(Self.paper)), ("rXYZ", color(colors[0])),
            ("gXYZ", color(colors[1])), ("bXYZ", color(colors[2])), ("rTRC", tone), ("gTRC", tone), ("bTRC", tone),
        ]
        var table = big(UInt32(tags.count)), contents: [UInt8] = []
        let start = 128 + 4 + tags.count * 12
        for (name, data) in tags {
            table += Array(name.utf8) + big(UInt32(start + contents.count)) + big(UInt32(data.count))
            contents += data + [UInt8](repeating: 0, count: (4 - data.count % 4) % 4)
        }
        var header = big(UInt32(start + contents.count)) + big(0) + big(0x0420_0000) + Array("mntrRGB XYZ ".utf8)
        for number: UInt16 in [2024, 1, 1, 0, 0, 0] { header += [UInt8(number >> 8), UInt8(truncatingIfNeeded: number)] }
        header += Array("acsp".utf8) + [UInt8](repeating: 0, count: 28) + Self.paper.flatMap(fixed)
        header += [UInt8](repeating: 0, count: 128 - header.count)
        return header + table + contents
    }
}
