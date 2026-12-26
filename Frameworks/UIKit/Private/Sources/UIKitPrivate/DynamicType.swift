// Dynamic Type: the text styles, the content size categories a person can
// pick, and the point size each style takes in each category. The sizes are
// those Apple's Human Interface Guidelines publish for iOS ("Typography",
// "Dynamic Type sizes"); the weights were read from the system's fonts on
// Mac Catalyst 27.0 through `preferredFontForTextStyle:`.

/// A text style: a role for text, with its own size in each content size category.
public enum DynamicTextStyle: String, CaseIterable, Sendable {
    case largeTitle = "UICTFontTextStyleTitle0"
    case title1 = "UICTFontTextStyleTitle1"
    case title2 = "UICTFontTextStyleTitle2"
    case title3 = "UICTFontTextStyleTitle3"
    case headline = "UICTFontTextStyleHeadline"
    case subheadline = "UICTFontTextStyleSubhead"
    case body = "UICTFontTextStyleBody"
    case callout = "UICTFontTextStyleCallout"
    case footnote = "UICTFontTextStyleFootnote"
    case caption1 = "UICTFontTextStyleCaption1"
    case caption2 = "UICTFontTextStyleCaption2"
    case extraLargeTitle = "UICTFontTextStyleExtraLargeTitle"
    case extraLargeTitle2 = "UICTFontTextStyleExtraLargeTitle2"

    /// The sizes of the style from extra small to the largest accessibility size, in the order of `ContentSizeCategory.ordered`.
    var sizes: [Double] {
        switch self {
        case .largeTitle: return [31, 32, 33, 34, 36, 38, 40, 44, 48, 52, 56, 60]
        case .title1: return [25, 26, 27, 28, 30, 32, 34, 38, 43, 48, 53, 58]
        case .title2: return [19, 20, 21, 22, 24, 26, 28, 34, 39, 44, 50, 56]
        case .title3: return [17, 18, 19, 20, 22, 24, 26, 31, 37, 43, 49, 55]
        case .headline, .body: return [14, 15, 16, 17, 19, 21, 23, 28, 33, 40, 47, 53]
        case .callout: return [13, 14, 15, 16, 18, 20, 22, 26, 32, 38, 44, 51]
        case .subheadline: return [12, 13, 14, 15, 17, 19, 21, 25, 30, 36, 42, 49]
        case .footnote: return [12, 12, 12, 13, 15, 17, 19, 23, 27, 33, 38, 44]
        case .caption1: return [11, 11, 11, 12, 14, 16, 18, 22, 26, 32, 37, 43]
        case .caption2: return [11, 11, 11, 11, 13, 15, 17, 20, 24, 29, 34, 41]
        // QUIRK: 36 and 28 points; observed with `preferredFont(forTextStyle:)` on Mac Catalyst 27.0, where no style
        // changes with the category, pinned by TypographyTests and TextLayoutMetricsTests. The guidelines' table for
        // iOS does not list the two, so they keep that size in every category.
        case .extraLargeTitle: return Array(repeating: 36, count: 12)
        case .extraLargeTitle2: return Array(repeating: 28, count: 12)
        }
    }

    /// The style's size in a category; the unspecified category counts as large.
    public func pointSize(in category: ContentSizeCategory = .large) -> Double {
        sizes[category.index]
    }

    /// The distance from one baseline to the next that the style asks for at the large text size.
    var largeLineHeight: Double {
        switch self {
        case .largeTitle: return 41
        case .title1: return 34
        case .title2: return 28
        case .title3: return 25
        case .headline, .body: return 22
        case .callout: return 21
        case .subheadline: return 20
        case .footnote: return 18
        case .caption1: return 16
        case .caption2: return 13
        case .extraLargeTitle: return 42
        case .extraLargeTitle2: return 34
        }
    }

    /// The leading a font of the style reports at a size: what its ascent and descent leave of the style's distance
    /// between baselines, which grows and shrinks with the size. It is negative where the two are taller than that.
    /// QUIRK: the body style's font reports a leading of 1.978515625 (22 less 20.021484375) where the system font of 17
    /// points reports none, the footnote style's 2.689453125 (18 less 15.310546875), and the body style's font taken to
    /// 19 points 2.2112821691 (22 nineteen seventeenths, less 22.376953125); observed with `UIFont.leading` for the
    /// thirteen styles here, at their own sizes and at 19 and 23 points, on Mac Catalyst 27.0, where a text style has one
    /// size whatever the text size asked for; pinned by LineMetricsTests and FontMetricsTests. A style's distance at
    /// another text size is taken to be in the same proportion to its size there: that was not observed.
    public func leading(ascent: Double, descent: Double, size: Double) -> Double {
        largeLineHeight * size / pointSize(in: .large) - (ascent + descent)
    }

    /// The weight of the style's font, on the scale of -1 to 1 where 0 is regular: semibold for the headline, bold for
    /// the extra large titles, regular otherwise.
    public var weight: Double {
        switch self {
        case .headline: return 0.3
        case .extraLargeTitle, .extraLargeTitle2: return 0.4
        default: return 0
        }
    }

    /// The weight of the style's font made bold.
    /// QUIRK: bold for the large title and the first two titles, black for the extra large ones and semibold for the
    /// others; observed with `withSymbolicTraits(_:)` on the fonts' descriptors on Mac Catalyst 27.0, pinned by
    /// TypographyTests and TextLayoutMetricsTests.
    public var emphasizedWeight: Double {
        switch self {
        case .largeTitle, .title1, .title2: return 0.4
        case .extraLargeTitle, .extraLargeTitle2: return 0.62
        default: return 0.3
        }
    }

    /// The name the system gives the face of the style's font.
    public var faceName: String {
        switch self {
        case .largeTitle: return ".AppleSystemUIFaceTitle0"
        case .title1: return ".AppleSystemUIFaceTitle1"
        case .title2: return ".AppleSystemUIFaceTitle2"
        case .title3: return ".AppleSystemUIFaceTitle3"
        case .headline: return ".AppleSystemUIFaceHeadline"
        case .subheadline: return ".AppleSystemUIFaceSubhead"
        case .body: return ".AppleSystemUIFaceBody"
        case .callout: return ".AppleSystemUIFaceCallout"
        case .footnote: return ".AppleSystemUIFaceFootnote"
        case .caption1: return ".AppleSystemUIFaceCaption1"
        case .caption2: return ".AppleSystemUIFaceCaption2"
        case .extraLargeTitle: return ".AppleSystemUIFaceExtraLargeTitle"
        case .extraLargeTitle2: return ".AppleSystemUIFaceExtraLargeTitle2"
        }
    }
}

/// A size a person can choose for text, from extra small to the largest accessibility size.
public enum ContentSizeCategory: String, CaseIterable, Sendable {
    case unspecified = "_UICTContentSizeCategoryUnspecified"
    case extraSmall = "UICTContentSizeCategoryXS"
    case small = "UICTContentSizeCategoryS"
    case medium = "UICTContentSizeCategoryM"
    case large = "UICTContentSizeCategoryL"
    case extraLarge = "UICTContentSizeCategoryXL"
    case extraExtraLarge = "UICTContentSizeCategoryXXL"
    case extraExtraExtraLarge = "UICTContentSizeCategoryXXXL"
    case accessibilityMedium = "UICTContentSizeCategoryAccessibilityM"
    case accessibilityLarge = "UICTContentSizeCategoryAccessibilityL"
    case accessibilityExtraLarge = "UICTContentSizeCategoryAccessibilityXL"
    case accessibilityExtraExtraLarge = "UICTContentSizeCategoryAccessibilityXXL"
    case accessibilityExtraExtraExtraLarge = "UICTContentSizeCategoryAccessibilityXXXL"

    /// The categories that have sizes, smallest first.
    public static let ordered: [ContentSizeCategory] = Array(allCases.dropFirst())

    /// Where the category stands among the ordered ones; the unspecified category stands where large does.
    public var index: Int { ContentSizeCategory.ordered.firstIndex(of: self == .unspecified ? .large : self) ?? 3 }

    /// Whether the category is one of the accessibility sizes.
    public var isAccessibilityCategory: Bool { self != .unspecified && index >= 7 }

    /// Orders two categories: -1 if the first is smaller, 1 if larger, 0 if the same. An unspecified category is
    /// neither smaller nor larger than any other.
    public static func compare(_ a: ContentSizeCategory, _ b: ContentSizeCategory) -> Int {
        if a == .unspecified || b == .unspecified { return 0 }
        return a.index < b.index ? -1 : a.index > b.index ? 1 : 0
    }
}

/// Scales sizes the way a text style's font scales between content size categories.
public struct FontScaling: Sendable, Equatable {
    /// The style whose curve the scaling follows.
    public var style: DynamicTextStyle

    /// Scaling along a style's curve; the body's when none is named.
    public init(style: DynamicTextStyle = .body) { self.style = style }

    /// How much larger the style is in a category than in the large one.
    public func factor(in category: ContentSizeCategory) -> Double {
        style.pointSize(in: category) / style.pointSize(in: .large)
    }

    /// A value made for the large category, scaled for another.
    public func scaled(_ value: Double, in category: ContentSizeCategory) -> Double {
        value * factor(in: category)
    }

    /// A font size scaled for a category, no larger than a limit when one is given (zero or less is no limit).
    public func scaledSize(_ size: Double, maximum: Double = 0, in category: ContentSizeCategory) -> Double {
        let scaled = self.scaled(size, in: category)
        return maximum > 0 ? min(scaled, maximum) : scaled
    }
}
