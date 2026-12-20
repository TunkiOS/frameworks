/// Portable ICC display-profile construction and inspection.
public enum ICCProfiles {
    struct XYZ { var x, y, z: Double }

    /// A transfer curve: Y = (aX + b)^g for X >= d, else cX (ICC parametric
    /// function type 3); a pure power when only g is given (type 0).
    struct Curve {
        var g: Double
        var a = 1.0, b = 0.0, c = 0.0, d = 0.0
        var isPower = true

        static func power(_ g: Double) -> Curve { Curve(g: g) }
        static let sRGB = Curve(g: 2.4, a: 1 / 1.055, b: 0.055 / 1.055, c: 1 / 12.92, d: 0.04045, isPower: false)
        static let rec709 = Curve(g: 1 / 0.45, a: 1 / 1.099, b: 0.099 / 1.099, c: 1 / 4.5, d: 0.081, isPower: false)
    }

    static let d50 = XYZ(x: 0.9642, y: 1.0, z: 0.8249)

    /// Colorants (red, green, blue) adapted to D50, as profiles store them.
    static let sRGBColorants = (XYZ(x: 0.4360, y: 0.2225, z: 0.0139), XYZ(x: 0.3851, y: 0.7169, z: 0.0971),
                                XYZ(x: 0.1431, y: 0.0606, z: 0.7141))
    static let displayP3Colorants = (XYZ(x: 0.5151, y: 0.2412, z: -0.0011), XYZ(x: 0.2920, y: 0.6922, z: 0.0419),
                                     XYZ(x: 0.1571, y: 0.0666, z: 0.7841))
    static let adobeRGBColorants = (XYZ(x: 0.6097, y: 0.3111, z: 0.0195), XYZ(x: 0.2053, y: 0.6257, z: 0.0609),
                                    XYZ(x: 0.1492, y: 0.0632, z: 0.7446))
    static let rec2020Colorants = (XYZ(x: 0.6734, y: 0.2790, z: -0.0019), XYZ(x: 0.1656, y: 0.6753, z: 0.0299),
                                   XYZ(x: 0.1251, y: 0.0456, z: 0.7973))

    /// The profile for a space, or nil when it has none.
    public static func profile(for name: String) -> [UInt8]? {
        switch name {
        case "kCGColorSpaceSRGB", "kCGColorSpaceExtendedSRGB", "kCGColorSpaceGenericRGB":
            return rgb("sRGB IEC61966-2.1", sRGBColorants, .sRGB)
        case "kCGColorSpaceLinearSRGB", "kCGColorSpaceExtendedLinearSRGB", "kCGColorSpaceGenericRGBLinear":
            return rgb("sRGB Linear", sRGBColorants, .power(1))
        case "kCGColorSpaceDisplayP3", "kCGColorSpaceExtendedDisplayP3":
            return rgb("Display P3", displayP3Colorants, .sRGB)
        case "kCGColorSpaceLinearDisplayP3", "kCGColorSpaceExtendedLinearDisplayP3":
            return rgb("Display P3 Linear", displayP3Colorants, .power(1))
        case "kCGColorSpaceAdobeRGB1998":
            return rgb("Adobe RGB (1998)", adobeRGBColorants, .power(563.0 / 256))
        case "kCGColorSpaceITUR_709", "kCGColorSpaceCoreMedia709":
            return rgb("ITU-R BT.709", sRGBColorants, .rec709)
        case "kCGColorSpaceITUR_2020", "kCGColorSpaceExtendedITUR_2020":
            return rgb("ITU-R BT.2020", rec2020Colorants, .rec709)
        case "kCGColorSpaceITUR_2020_sRGBGamma":
            return rgb("ITU-R BT.2020 sRGB gamma", rec2020Colorants, .sRGB)
        case "kCGColorSpaceLinearITUR_2020", "kCGColorSpaceExtendedLinearITUR_2020":
            return rgb("ITU-R BT.2020 Linear", rec2020Colorants, .power(1))
        case "kCGColorSpaceGenericGrayGamma2_2", "kCGColorSpaceGenericGray", "kCGColorSpaceExtendedGray":
            return gray("Generic Gray Gamma 2.2", .power(2.2))
        case "kCGColorSpaceLinearGray", "kCGColorSpaceExtendedLinearGray":
            return gray("Linear Gray", .power(1))
        default:
            return nil
        }
    }

    static func rgb(_ description: String, _ colorants: (XYZ, XYZ, XYZ), _ curve: Curve) -> [UInt8] {
        let trc = parametric(curve)
        return build(space: "RGB ", tags: [("desc", text(description)), ("cprt", text("No copyright, use freely")),
                                           ("wtpt", xyz(d50)), ("rXYZ", xyz(colorants.0)), ("gXYZ", xyz(colorants.1)),
                                           ("bXYZ", xyz(colorants.2)), ("rTRC", trc), ("gTRC", trc), ("bTRC", trc)])
    }

    static func gray(_ description: String, _ curve: Curve) -> [UInt8] {
        build(space: "GRAY", tags: [("desc", text(description)), ("cprt", text("No copyright, use freely")),
                                    ("wtpt", xyz(d50)), ("kTRC", parametric(curve))])
    }

    /// Generates a gray profile with the selected transfer curve.
    public static func calibratedGray(gamma: Double) -> [UInt8]? {
        guard gamma.isFinite, gamma > 0, gamma < 32768 else { return nil }
        return gray("Calibrated Gray", .power(gamma))
    }

    /// Generates an RGB display profile with explicit per-channel transfer curves.
    public static func calibratedRGB(gamma: [Double], matrix: [Double]?) -> [UInt8]? {
        guard gamma.count == 3, gamma.allSatisfy({ $0.isFinite && $0 > 0 && $0 < 32768 }) else { return nil }
        let colorants: (XYZ, XYZ, XYZ)
        if let matrix {
            guard matrix.count == 9, matrix.allSatisfy({ $0.isFinite && abs($0) < 32768 }) else { return nil }
            colorants = (XYZ(x: matrix[0], y: matrix[1], z: matrix[2]),
                         XYZ(x: matrix[3], y: matrix[4], z: matrix[5]),
                         XYZ(x: matrix[6], y: matrix[7], z: matrix[8]))
        } else { colorants = sRGBColorants }
        return build(space: "RGB ", tags: [
            ("desc", text("Calibrated RGB")), ("wtpt", xyz(d50)),
            ("rXYZ", xyz(colorants.0)), ("gXYZ", xyz(colorants.1)), ("bXYZ", xyz(colorants.2)),
            ("rTRC", parametric(.power(gamma[0]))), ("gTRC", parametric(.power(gamma[1]))),
            ("bTRC", parametric(.power(gamma[2])))
        ])
    }

    // MARK: Encoding

    private static func append32(_ value: UInt32, to bytes: inout [UInt8]) {
        bytes += [UInt8(value >> 24), UInt8((value >> 16) & 0xff), UInt8((value >> 8) & 0xff), UInt8(value & 0xff)]
    }

    private static func append16(_ value: UInt16, to bytes: inout [UInt8]) { bytes += [UInt8(value >> 8), UInt8(value & 0xff)] }

    private static func signature(_ text: String, to bytes: inout [UInt8]) { bytes += Array(text.utf8.prefix(4)) }

    /// s15Fixed16Number.
    private static func fixed(_ value: Double, to bytes: inout [UInt8]) {
        append32(UInt32(bitPattern: Int32((value * 65536).rounded())), to: &bytes)
    }

    private static func xyz(_ value: XYZ) -> [UInt8] {
        var bytes: [UInt8] = []
        signature("XYZ ", to: &bytes)
        append32(0, to: &bytes)
        fixed(value.x, to: &bytes)
        fixed(value.y, to: &bytes)
        fixed(value.z, to: &bytes)
        return bytes
    }

    private static func parametric(_ curve: Curve) -> [UInt8] {
        var bytes: [UInt8] = []
        signature("para", to: &bytes)
        append32(0, to: &bytes)
        append16(curve.isPower ? 0 : 3, to: &bytes)
        append16(0, to: &bytes)
        fixed(curve.g, to: &bytes)
        if !curve.isPower { for value in [curve.a, curve.b, curve.c, curve.d] { fixed(value, to: &bytes) } }
        return bytes
    }

    /// multiLocalizedUnicodeType with one English record.
    private static func text(_ value: String) -> [UInt8] {
        var bytes: [UInt8] = []
        signature("mluc", to: &bytes)
        append32(0, to: &bytes)
        append32(1, to: &bytes)
        append32(12, to: &bytes)
        signature("enUS", to: &bytes)
        let units = Array(value.utf16)
        append32(UInt32(units.count * 2), to: &bytes)
        append32(28, to: &bytes)
        for unit in units { append16(unit, to: &bytes) }
        return bytes
    }

    /// A display profile: the 128-byte header, the tag table, and the tags,
    /// each on a 4-byte boundary.
    private static func build(space: String, tags: [(String, [UInt8])]) -> [UInt8] {
        let start = 128 + 4 + 12 * tags.count
        var body: [UInt8] = []
        var table: [UInt8] = []
        append32(UInt32(tags.count), to: &table)
        for (name, data) in tags {
            signature(name, to: &table)
            append32(UInt32(start + body.count), to: &table)
            append32(UInt32(data.count), to: &table)
            body += data
            while body.count % 4 != 0 { body.append(0) }
        }
        var header: [UInt8] = []
        append32(UInt32(start + body.count), to: &header)
        append32(0, to: &header)                  // preferred CMM
        append32(0x0430_0000, to: &header)        // version 4.3
        signature("mntr", to: &header)
        signature(space, to: &header)
        signature("XYZ ", to: &header)
        for value: UInt16 in [2026, 1, 1, 0, 0, 0] { append16(value, to: &header) }
        signature("acsp", to: &header)
        header += [UInt8](repeating: 0, count: 4 + 4 + 4 + 4 + 8)  // platform, flags, manufacturer, model, attributes
        append32(0, to: &header)                  // perceptual intent
        fixed(d50.x, to: &header)
        fixed(d50.y, to: &header)
        fixed(d50.z, to: &header)
        header += [UInt8](repeating: 0, count: 4 + 16 + 28)  // creator, profile ID, reserved
        return header + table + body
    }

    /// The model a profile describes, from its header's data color space,
    /// or nil if the data isn't an ICC profile.
    public static func model(of data: [UInt8]) -> Int32? {
        guard data.count >= 132, Array(data[36..<40]) == Array("acsp".utf8) else { return nil }
        let length = data.prefix(4).reduce(UInt32(0)) { ($0 << 8) | UInt32($1) }
        guard length >= 132, length <= data.count else { return nil }
        switch String(decoding: data[16..<20], as: UTF8.self) {
        case "GRAY": return 0
        case "RGB ": return 1
        case "CMYK": return 2
        case "Lab ": return 3
        default: return nil
        }
    }
}
