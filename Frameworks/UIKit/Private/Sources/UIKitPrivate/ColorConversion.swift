import Foundation

/// Color arithmetic: the sRGB transfer curve extended past 0 and 1, Display
/// P3 to extended sRGB, exposure, prominence, archive strings and spoken names.
public enum ColorConversion {
    /// An sRGB component in linear light; the curve is mirrored below zero
    /// and continues above one, as the extended sRGB space does.
    public static func linear(_ value: Double) -> Double {
        let magnitude = abs(value)
        let result = magnitude <= 0.04045 ? magnitude / 12.92 : pow((magnitude + 0.055) / 1.055, 2.4)
        return value < 0 ? -result : result
    }

    /// A linear-light component back on the sRGB curve.
    public static func encoded(_ value: Double) -> Double {
        let magnitude = abs(value)
        let result = magnitude <= 0.0031308 ? magnitude * 12.92 : 1.055 * pow(magnitude, 1 / 2.4) - 0.055
        return value < 0 ? -result : result
    }

    /// The level of the gray as light as a color: its luminance under the white point of D50, back on the curve. Observed with
    /// `getWhite` for colors in and out of 0 to 1 on Mac Catalyst 27.0.
    public static func grayLevel(red: Double, green: Double, blue: Double) -> Double {
        if red == green, green == blue { return red }
        return encoded(0.2225 * linear(red) + 0.7169 * linear(green) + 0.0606 * linear(blue))
    }

    /// Display P3 components as the extended sRGB components of the same
    /// color: both spaces share the curve and white point, so the linear
    /// values go through the matrix between their primaries.
    public static func extendedSRGB(displayP3 red: Double, _ green: Double, _ blue: Double) -> (Double, Double, Double) {
        let (r, g, b) = (linear(red), linear(green), linear(blue))
        return (encoded(1.2249401 * r - 0.2249404 * g),
                encoded(-0.0420569 * r + 1.0420571 * g),
                encoded(-0.0196376 * r - 0.0786361 * g + 1.0982735 * b))
    }

    /// Components brightened by a linear factor, in linear light.
    public static func exposed(_ red: Double, _ green: Double, _ blue: Double, by factor: Double) -> (Double, Double, Double) {
        (encoded(linear(red) * factor), encoded(linear(green) * factor), encoded(linear(blue) * factor))
    }

    /// The linear factor of an exposure in stops.
    public static func linearExposure(stops: Double) -> Double { pow(2, max(0, stops)) }

    /// What a color's opacity is multiplied by at each prominence.
    /// QUIRK: 1, 0.5, 0.25 and 0.18; observed with `colorWithProminence:`
    /// on Mac Catalyst 27.0, pinned by runColorExtrasTests.
    public static func prominenceFactor(_ prominence: Int) -> Double {
        switch prominence {
        case 1: return 0.5
        case 2: return 0.25
        case 3: return 0.18
        default: return 1
        }
    }

    /// The system color a label color becomes at a prominence.
    /// QUIRK: the label color's fainter forms are the secondary, tertiary
    /// and quaternary label colors; observed on Mac Catalyst 27.0, pinned by
    /// runColorExtrasTests.
    public static func labelColor(atProminence prominence: Int) -> String? {
        switch prominence {
        case 1: return "secondaryLabel"
        case 2: return "tertiaryLabel"
        case 3: return "quaternaryLabel"
        default: return nil
        }
    }

    /// The components as an archive writes them for readers of old archives:
    /// three significant digits each, the opacity left out when it is 1.
    public static func archiveString(_ components: [Double]) -> String {
        var values = components
        if values.count > 1, values.last == 1 { values.removeLast() }
        return values.map { String(format: "%.3g", $0) }.joined(separator: " ")
    }

    /// Whether a component needs its double-precision key beside the
    /// single-precision one in an archive.
    public static func needsDouble(_ value: Double) -> Bool { Double(Float(value)) != value }

    /// A color in CIE L*a*b*, from sRGB components.
    static func lab(_ red: Double, _ green: Double, _ blue: Double) -> (Double, Double, Double) {
        let (r, g, b) = (linear(red), linear(green), linear(blue))
        let x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047
        let y = 0.2126 * r + 0.7152 * g + 0.0722 * b
        let z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883
        func f(_ t: Double) -> Double { t > 0.008856 ? cbrt(t) : 7.787 * t + 16.0 / 116 }
        return (116 * f(y) - 16, 500 * (f(x) - f(y)), 200 * (f(y) - f(z)))
    }

    /// Colors with the names the system speaks for them.
    /// QUIRK: each is a color and the name `accessibilityName` gave it on
    /// Mac Catalyst 27.0; a color gets the name of the nearest of them in
    /// L*a*b*. Pinned by runColorExtrasTests.
    static let namedSamples: [(Double, Double, Double, String)] = [
        (1, 0, 0, "dark red"), (0, 1, 0, "vibrant green"), (0, 0, 1, "very dark blue"),
        (1, 1, 0, "very light vibrant yellow"), (1, 0.5, 0, "orange"), (0.5, 0, 0.5, "dark magenta"),
        (0.6, 0.4, 0.2, "brown"), (0.5, 0.5, 0.5, "gray"), (0, 0, 0, "black"), (1, 1, 1, "white"),
        (1.0 / 3, 1.0 / 3, 1.0 / 3, "dark gray"), (2.0 / 3, 2.0 / 3, 2.0 / 3, "gray"), (0, 1, 1, "vibrant cyan"),
        (1, 0, 1, "dark magenta"), (0.5, 0, 0, "dark red"), (1, 0.7, 0.7, "red"), (0.2, 0.6, 0.3, "green"),
        (0.9, 0.9, 0.2, "light yellow"), (0.3, 0.3, 0.8, "dark blue"), (0, 0.5, 1, "azure"),
        (1, 0, 0.5, "dark magenta pink"), (0.5, 1, 0, "light vibrant green"), (0, 1, 0.5, "vibrant spring green"),
        (0.5, 0, 1, "dark purple"), (0.1, 0.1, 0.1, "very dark gray"), (0.8, 0.6, 0.4, "orange"),
        (1, 0.2196, 0.2353, "red"), (0.2039, 0.7804, 0.349, "green"), (0, 0.7647, 0.8157, "bright teal"),
        (0.3804, 0.3333, 0.9608, "indigo"), (1, 0.1765, 0.3333, "red"), (0.5569, 0.5569, 0.5765, "gray"),
        (0.2, 0.4, 0.9, "blue"),
    ]

    /// The spoken name of a color; "transparent" when it cannot be seen.
    public static func accessibilityName(red: Double, green: Double, blue: Double, alpha: Double) -> String {
        guard alpha > 0 else { return "transparent" }
        let target = lab(min(max(red, 0), 1), min(max(green, 0), 1), min(max(blue, 0), 1))
        var best = namedSamples[0].3, nearest = Double.infinity
        for sample in namedSamples {
            let point = lab(sample.0, sample.1, sample.2)
            let distance = pow(point.0 - target.0, 2) + pow(point.1 - target.1, 2) + pow(point.2 - target.2, 2)
            if distance < nearest { nearest = distance; best = sample.3 }
        }
        return best
    }
}
