/// A font of a text style, as it is or made bold, italic or narrow, or with its lines closer or further apart.
///
/// The system names each form with words between a prefix and the style's name: the usage
/// `UICTFontTextStyleEmphasizedItalicBody` is the face `.AppleSystemUIFaceEmphasizedItalicBody`.
///
/// QUIRK: what the words are for each style and choice, the weights, and the two points a close or loose form takes from
/// or adds to the leading were read from the descriptors and fonts of thirteen styles with `withSymbolicTraits(_:)` on
/// Mac Catalyst 27.0; pinned by TextStyleFormTests and runFontFormTests.
public struct TextStyleForm: Hashable, Sendable {
    /// How far apart lines are.
    public enum Spacing: String, Sendable { case close = "Short", usual = "", loose = "Tall" }

    public var style: DynamicTextStyle
    public var spacing = Spacing.usual
    public var isNarrow = false, isBold = false, isItalic = false

    private static let usagePrefix = "UICTFontTextStyle", facePrefix = ".AppleSystemUIFace"

    /// The bits of symbolic traits that choose a form.
    public static let italic: UInt32 = 1, bold: UInt32 = 2, narrow: UInt32 = 0x40, close: UInt32 = 0x8000, loose: UInt32 = 0x1_0000

    public init(_ style: DynamicTextStyle) { self.style = style }

    /// The form of a usage or of a face's name; nil for any other. `italicTrait` says that a trait beside the name
    /// makes it italic, as for the styles whose names have no word for it.
    public init?(named name: String, italicTrait: Bool = false) {
        guard let prefix = [Self.usagePrefix, Self.facePrefix].first(where: { name.hasPrefix($0) }) else { return nil }
        var rest = name.dropFirst(prefix.count)
        func takes(_ word: String) -> Bool {
            guard rest.hasPrefix(word) else { return false }
            rest = rest.dropFirst(word.count)
            return true
        }
        let close = takes("Short"), loose = takes("Tall")
        let narrow = takes("Condensed"), bold = takes("Emphasized"), italic = takes("Italic")
        guard let style = DynamicTextStyle.allCases.first(where: { $0.faceName.dropFirst(Self.facePrefix.count) == rest }) else { return nil }
        self.style = style
        spacing = close ? .close : loose ? .loose : .usual
        (isNarrow, isBold, isItalic) = (narrow, bold, italic || italicTrait)
    }

    /// The form of a style that has the traits, as far as the style has one.
    public init(_ style: DynamicTextStyle, traits: UInt32) {
        self.style = style
        let close = traits & Self.close != 0, loose = traits & Self.loose != 0
        // The narrow form of the styles that have one has the usual lines and is neither bold nor italic.
        isNarrow = traits & Self.narrow != 0 && style.hasNarrowForm
        guard !isNarrow else { return }
        isBold = traits & Self.bold != 0
        isItalic = traits & Self.italic != 0
        if close && (!loose || !style.hasLooseForm) { spacing = .close } else if loose && !close && style.hasLooseForm { spacing = .loose }
        if style.isExtraLarge { spacing = .usual }
    }

    /// Whether the name leaves out that the form is italic, which a trait then says.
    public var isItalicByTrait: Bool {
        guard isItalic else { return false }
        switch style {
        case .largeTitle: return true
        case .headline: return spacing == .loose
        case .subheadline, .footnote: return isBold
        default: return false
        }
    }

    private var words: String {
        spacing.rawValue + (isNarrow ? "Condensed" : "") + (isBold ? "Emphasized" : "") + (isItalic && !isItalicByTrait ? "Italic" : "")
            + style.faceName.dropFirst(Self.facePrefix.count)
    }

    /// The name of its face, `.AppleSystemUIFaceEmphasizedBody`.
    public var faceName: String { Self.facePrefix + words }
    /// The name of its use, `UICTFontTextStyleEmphasizedBody`.
    public var usage: String { Self.usagePrefix + words }

    /// The weight of its font. A narrow title or headline is bold.
    public var weight: Double { isBold || (isNarrow && style != .body) ? style.emphasizedWeight : style.weight }
    /// The leading its font reports at a size: the style's, and for a close or loose form 2 points less or more at the
    /// style's own size and in proportion at any other.
    public func leading(ascent: Double, descent: Double, size: Double) -> Double {
        let added: Double = spacing == .close ? -2 : spacing == .loose ? 2 : 0
        return style.leading(ascent: ascent, descent: descent, size: size) + added * size / style.pointSize(in: .large)
    }
}

extension DynamicTextStyle {
    var isExtraLarge: Bool { self == .extraLargeTitle || self == .extraLargeTitle2 }
    fileprivate var hasNarrowForm: Bool {
        switch self {
        case .title1, .title2, .title3, .headline, .body: return true
        default: return false
        }
    }
    fileprivate var hasLooseForm: Bool { self != .subheadline && self != .footnote }
}
