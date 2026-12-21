/// The window depth values of AppKit and the questions asked of them: the
/// color space model sits in the second byte (0 black, 1 white, 2 RGB) and
/// the bits per sample in the first.
public enum WindowDepth {
    /// Two bit gray.
    public static let gray2: Int32 = 0x102
    /// Eight bit gray.
    public static let gray8: Int32 = 0x108
    /// Four bits per sample RGB.
    public static let rgb4: Int32 = 0x204
    /// Eight bits per sample RGB, the depth of 24 bit color.
    public static let rgb8: Int32 = 0x208
    /// Sixteen bits per sample RGB.
    public static let rgb16: Int32 = 0x210
    /// Thirty-two bits per sample RGB.
    public static let rgb32: Int32 = 0x220

    /// The depths AppKit lists as available, with the 0 that ends the list.
    public static let available: [Int32] = [gray8, rgb4, rgb8, rgb16, rgb32, 0]

    private static let grayNames: Set<String> = ["NSCalibratedWhiteColorSpace", "NSDeviceWhiteColorSpace",
                                                 "NSCalibratedBlackColorSpace", "NSDeviceBlackColorSpace"]

    /// The depth chosen for a color space and bits per sample, and whether
    /// it is exactly what was asked: gray is 2 bits for 1 or 2, else 8 bits
    /// (no match above 8); RGB is 4 bits for 1 through 4, 16 or 32 bits for
    /// those, else 8 (a match up to 32); CMYK is given the RGB depths and never matches.
    public static func best(colorSpaceName: String, bitsPerSample: Int) -> (depth: Int32, exact: Bool) {
        if grayNames.contains(colorSpaceName) {
            switch bitsPerSample {
            case 1...2: return (gray2, true)
            case ...8: return (gray8, true)
            default: return (gray8, false)
            }
        }
        let isCMYK = colorSpaceName == "NSDeviceCMYKColorSpace"
        switch bitsPerSample {
        case 1...4: return (rgb4, !isCMYK)
        case 16: return (rgb16, !isCMYK)
        case 32: return (rgb32, !isCMYK)
        case ...32: return (rgb8, !isCMYK)
        default: return (rgb8, false)
        }
    }

    /// Bits per pixel of the depths windows had; 0 for any other value.
    public static func bitsPerPixel(_ depth: Int32) -> Int {
        [gray2: 2, gray8: 8, 0x202: 8, rgb4: 12, rgb8: 24, rgb16: 64, rgb32: 128][depth] ?? 0
    }

    /// Bits per sample: the first byte, except that 0x202 is 8.
    public static func bitsPerSample(_ depth: Int32) -> Int { depth == 0x202 ? 8 : Int(depth & 0xff) }

    /// The name of the color space the second byte stands for, or nil.
    public static func colorSpaceName(_ depth: Int32) -> String? {
        switch depth >> 8 {
        case 0: return "NSCalibratedBlackColorSpace"
        case 1: return "NSCalibratedWhiteColorSpace"
        case 2: return "NSCalibratedRGBColorSpace"
        default: return nil
        }
    }

    /// Whether the samples are planar: the two gray depths.
    public static func isPlanar(_ depth: Int32) -> Bool { depth == gray2 || depth == gray8 }

    /// The number of components of a color space name, 0 for an unknown one.
    public static func numberOfColorComponents(_ name: String) -> Int {
        switch name {
        case "NSCalibratedWhiteColorSpace", "NSDeviceWhiteColorSpace", "NSCalibratedBlackColorSpace", "NSDeviceBlackColorSpace": return 1
        case "NSCalibratedRGBColorSpace", "NSDeviceRGBColorSpace": return 3
        case "NSDeviceCMYKColorSpace": return 4
        default: return 0
        }
    }
}
