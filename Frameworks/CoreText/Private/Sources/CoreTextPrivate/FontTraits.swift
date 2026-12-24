/// How a face differs from others in its family.
public struct FontTraits: Hashable, Sendable {
    /// The traits as bits, with the stylistic class in the highest four.
    public var symbolic: UInt32
    /// From -1 to 1, with 0 for regular and 0.4 for bold.
    public var weight: Double
    /// From -1 to 1, with 0 for a normal width.
    public var width: Double
    /// From -1 to 1, with 0 for upright.
    public var slant: Double

    /// Traits of those values.
    public init(symbolic: UInt32 = 0, weight: Double = 0, width: Double = 0, slant: Double = 0) {
        (self.symbolic, self.weight, self.width, self.slant) = (symbolic, weight, width, slant)
    }

    /// The bits of `symbolic`.
    public static let italic: UInt32 = 1 << 0, bold: UInt32 = 1 << 1, expanded: UInt32 = 1 << 5, condensed: UInt32 = 1 << 6
    /// More bits of `symbolic`.
    public static let monoSpace: UInt32 = 1 << 10, colorGlyphs: UInt32 = 1 << 13, composite: UInt32 = 1 << 14

    /// The slant to look for when only the italic bit is asked for: 12 degrees.
    static let italicSlant = 12.0 / 180
    /// The least weight that is bold. Medium, at 0.23, isn't.
    static let boldWeight = 0.24
    /// The least width that is expanded, and, negated, the greatest that is condensed.
    static let expandedWidth = 0.2

    /// The weight of an OS/2 class from 1 to 1000, between those of the hundreds around it.
    static func weight(class value: Double, ofSystemFont isOfSystem: Bool = false) -> Double {
        // Classes below 10 are the hundreds of old fonts.
        let value = value >= 1 && value < 10 ? value * 100 : value
        // QUIRK: the fonts a system comes with are lighter and less heavy than others of their classes. Observed on
        // macOS 27.0.1 in the traits of its fonts, against those of one of them opened from data;
        // SizedFontTests.weightsOfSystemFonts pins it.
        let hundreds = isOfSystem ? [-0.8, -0.8, -0.6, -0.4, 0, 0.23, 0.3, 0.4, 0.56, 0.62, 0.62] : [-0.9, -0.6, -0.4, -0.23, 0, 0.2, 0.3, 0.4, 0.6, 0.8, 1]
        guard value < 1000 else { return hundreds[10] }
        let place = max(value, 0) / 100, below = Int(place)
        return hundreds[below] + (hundreds[below + 1] - hundreds[below]) * (place - Double(below))
    }

    /// The width of an OS/2 class from 1 to 9.
    static func width(class value: Double) -> Double { (min(max(value, 1), 9) - 5) / 10 }

    /// The OS/2 class of a width in percent, as the wdth axis has them.
    static func widthClass(percent: Double) -> Double {
        let percents = [50, 62.5, 75, 87.5, 100, 112.5, 125, 150, 200]
        guard let above = percents.firstIndex(where: { percent <= $0 }) else { return 9 }
        guard above > 0 else { return 1 }
        return Double(above) + (percent - percents[above - 1]) / (percents[above] - percents[above - 1])
    }
}
