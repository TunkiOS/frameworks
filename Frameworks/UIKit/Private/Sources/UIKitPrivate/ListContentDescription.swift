import Foundation

/// The text a list content value prints for itself, as observed with `String(describing:)` on the
/// system's `UIListContentConfiguration`, its `ImageProperties` and its `TextProperties` on Mac
/// Catalyst 27.0. Each is one line in angle brackets: a name, an address, and fields separated by
/// semicolons. Some fields are always written and others only when they differ from an unset
/// value, as each function says.
public enum ListContentDescription {
    /// A single number (an opacity, a padding, a radius, a width, a scale) as the descriptions
    /// write it: to six significant digits, as C's `%g` does, so `16`, `1.5`, `0.123457`, `1e-07`,
    /// and `1` for 1.0000001.
    public static func scalar(_ value: Double) -> String {
        String(format: "%g", value)
    }

    /// A number inside braces (a margin, a side of a size) as the descriptions write it: to
    /// seventeen significant digits, as the geometry string functions do, so `16`, `1.5`,
    /// `0.10000000000000001`, `9.9999999999999995e-08` and `-1.7976931348623157e+308`.
    public static func coordinate(_ value: Double) -> String {
        String(format: "%.17g", value)
    }

    /// A text in quotes. One of up to two UTF-16 units is written whole; a longer one as its first
    /// and last characters around an ellipsis, with its length in UTF-16 units (`'a...c' (length =
    /// 3)`). The ends are whole characters, so two emoji print as `'😀...😀' (length = 4)`, and a
    /// single character longer than two units stands at both ends.
    public static func quoted(_ text: String) -> String {
        let length = text.utf16.count
        guard length > 2, let first = text.first, let last = text.last else { return "'\(text)'" }
        return "'\(first)...\(last)' (length = \(length))"
    }

    /// A size, `{width, height}`.
    public static func size(width: Double, height: Double) -> String {
        "{\(coordinate(width)), \(coordinate(height))}"
    }

    /// The whole line: `<Name: 0x…; field; field>`.
    public static func line(name: String, address: UInt, fields: [String]) -> String {
        "<" + (["\(name): 0x\(String(address, radix: 16))"] + fields).joined(separator: "; ") + ">"
    }

    /// The fields of a configuration. The opacity and the paddings are written as `scalar` does,
    /// the margins as `coordinate` does.
    ///
    /// The image, the texts and the opacity come first, each only when set (an opacity of 1 is
    /// not); then the name of the style the configuration started as, always; the margins unless
    /// all four are zero; the axes that keep the superview's margins unless there are none (both
    /// print as `Both`, without brackets); the side by side preference when on; the image padding,
    /// always; the horizontal text padding only with the side by side preference; and the vertical
    /// text padding, always.
    public static func configuration(
        image: String?, text: String?, secondaryText: String?, alpha: Double, baseStyle: String,
        margins: (top: Double, leading: Double, bottom: Double, trailing: Double),
        preservesHorizontalMargins: Bool, preservesVerticalMargins: Bool, prefersSideBySide: Bool,
        imageToTextPadding: Double, horizontalTextPadding: Double, verticalTextPadding: Double
    ) -> [String] {
        var fields: [String] = []
        if let image { fields.append("image = \(image)") }
        if let text { fields.append("text = \(quoted(text))") }
        if let secondaryText { fields.append("secondaryText = \(quoted(secondaryText))") }
        if alpha != 1 { fields.append("alpha = \(scalar(alpha))") }
        fields.append("Base Style = \(baseStyle)")
        if margins != (0, 0, 0, 0) {
            let values = [margins.top, margins.leading, margins.bottom, margins.trailing].map(coordinate)
            fields.append("directionalLayoutMargins = {\(values.joined(separator: ", "))}")
        }
        switch (preservesHorizontalMargins, preservesVerticalMargins) {
        case (true, true): fields.append("axesPreservingSuperviewLayoutMargins = Both")
        case (true, false): fields.append("axesPreservingSuperviewLayoutMargins = [Horizontal]")
        case (false, true): fields.append("axesPreservingSuperviewLayoutMargins = [Vertical]")
        case (false, false): break
        }
        if prefersSideBySide { fields.append("prefersSideBySideTextAndSecondaryText = YES") }
        fields.append("imageToTextPadding = \(scalar(imageToTextPadding))")
        if prefersSideBySide { fields.append("textToSecondaryTextHorizontalPadding = \(scalar(horizontalTextPadding))") }
        fields.append("textToSecondaryTextVerticalPadding = \(scalar(verticalTextPadding))")
        return fields
    }

    /// The line drawn around an image, for `imageProperties`.
    public struct Stroke {
        /// The color's description; nil for the view's tint.
        public var color: String?
        /// The name of the color's transformer, when there is one.
        public var transformer: String?
        /// The line's width.
        public var width: Double

        public init(color: String?, transformer: String?, width: Double) {
            self.color = color
            self.transformer = transformer
            self.width = width
        }
    }

    /// The fields of an image's properties.
    ///
    /// The tint is always written, as `Inherited` when there is none. The symbol configuration and
    /// the tint's transformer are written when set, the corner radius and the two sizes when not
    /// zero (the reserved size before the largest size), and the invert colors flag when on. The
    /// stroke's fields are written only when the caller passes one: its color (`Inherited Tint
    /// Color` for none), its transformer when set, and its width.
    public static func imageProperties(
        symbolConfiguration: String?, tintColor: String?, tintTransformer: String?, cornerRadius: Double,
        reservedLayoutSize: (width: Double, height: Double), maximumSize: (width: Double, height: Double),
        ignoresInvertColors: Bool, stroke: Stroke?
    ) -> [String] {
        var fields: [String] = []
        if let symbolConfiguration { fields.append("preferredSymbolConfiguration = \(symbolConfiguration)") }
        fields.append("tintColor = \(tintColor ?? "Inherited")")
        if let tintTransformer { fields.append("tintColorTransformer = \(tintTransformer)") }
        if cornerRadius != 0 { fields.append("cornerRadius = \(scalar(cornerRadius))") }
        if reservedLayoutSize != (0, 0) {
            fields.append("reservedLayoutSize = \(size(width: reservedLayoutSize.width, height: reservedLayoutSize.height))")
        }
        if maximumSize != (0, 0) {
            fields.append("maximumSize = \(size(width: maximumSize.width, height: maximumSize.height))")
        }
        if ignoresInvertColors { fields.append("accessibilityIgnoresInvertColors = YES") }
        if let stroke {
            fields.append("strokeColor = \(stroke.color ?? "Inherited Tint Color")")
            if let transformer = stroke.transformer { fields.append("strokeColorTransformer = \(transformer)") }
            fields.append("strokeWidth = \(scalar(stroke.width))")
        }
        return fields
    }

    /// The fields of a text's properties.
    ///
    /// The font, in double quotes, the color and the line limit are always written. The color's
    /// transformer is written as `Custom` when there is one, whichever it is; the alignment and
    /// the letter case by name when they are not the natural alignment and the unchanged case; the
    /// smallest scale when not zero; and each flag when on. The line break mode is never written.
    public static func textProperties(
        font: String, color: String, hasColorTransformer: Bool, alignment: String?, numberOfLines: Int,
        adjustsFontSizeToFitWidth: Bool, minimumScaleFactor: Double, allowsDefaultTightening: Bool,
        adjustsFontForContentSizeCategory: Bool, showsExpansionText: Bool, transform: String?
    ) -> [String] {
        var fields = ["font = \"\(font)\"", "color = \(color)"]
        if hasColorTransformer { fields.append("colorTransformer = Custom") }
        if let alignment { fields.append("alignment = \(alignment)") }
        fields.append("numberOfLines = \(numberOfLines)")
        if adjustsFontSizeToFitWidth { fields.append("adjustsFontSizeToFitWidth = YES") }
        if minimumScaleFactor != 0 { fields.append("minimumScaleFactor = \(scalar(minimumScaleFactor))") }
        if allowsDefaultTightening { fields.append("allowsDefaultTighteningForTruncation = YES") }
        if adjustsFontForContentSizeCategory { fields.append("adjustsFontForContentSizeCategory = YES") }
        if showsExpansionText { fields.append("showsExpansionTextWhenTruncated = YES") }
        if let transform { fields.append("transform = \(transform)") }
        return fields
    }
}
