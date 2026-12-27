import Foundation
import CoreGraphics
import UIKitPrivate

// Font metrics scale fonts and lengths by how much a text style grows or
// shrinks between the large text size and the one asked for (UIKitPrivate's
// FontScaling). With no trait collection, the text size is large.

/// The metrics' style, in an object of their own.
///
/// Metrics may be shared between threads. The style is written only while the
/// metrics are being made, and never after.
final class MetricsValues: @unchecked Sendable {
    var scaling = FontScaling()
}

@objc @implementation
extension UIFontMetrics {
    @nonobjc private let metrics = MetricsValues()

    /// QUIRK: metrics follow a text style, so making them without one raises
    /// NSInvalidArgumentException; observed on Mac Catalyst 27.0, pinned by
    /// runClassCreationTests.
    @objc override init() {
        super.init()
        NSException(name: .invalidArgumentException,
                    reason: "UIFontMetrics need a text style: make them with init(forTextStyle:), or use the default ones.").raise()
    }

    /// The body style's metrics.
    @objc(defaultMetrics) class var `default`: UIFontMetrics { UIFontMetrics(forTextStyle: UIFont.TextStyle(rawValue: DynamicTextStyle.body.rawValue)) }

    /// Metrics along a style's curve; a style nobody knows scales as the body does.
    @objc(initForTextStyle:) init(forTextStyle textStyle: UIFont.TextStyle) {
        super.init()
        metrics.scaling = FontScaling(style: DynamicTextStyle(rawValue: textStyle.rawValue) ?? .body)
    }

    @objc(scaledFontForFont:) func scaledFont(for font: UIFont) -> UIFont {
        scaledFont(for: font, maximumPointSize: 0, compatibleWith: nil)
    }

    @objc(scaledFontForFont:maximumPointSize:) func scaledFont(for font: UIFont, maximumPointSize: CGFloat) -> UIFont {
        scaledFont(for: font, maximumPointSize: maximumPointSize, compatibleWith: nil)
    }

    @objc(scaledFontForFont:compatibleWithTraitCollection:) func scaledFont(for font: UIFont, compatibleWith traitCollection: UITraitCollection?) -> UIFont {
        scaledFont(for: font, maximumPointSize: 0, compatibleWith: traitCollection)
    }

    /// The font at its size scaled for the trait collection's text size, no larger than the maximum when one is given.
    /// QUIRK: at the large size a 20-point font stays 20, and a maximum of 15 makes it 15; observed on Mac Catalyst 27.0,
    /// pinned by TextTests.
    /// QUIRK: a text style's font is still that style's when it is scaled, whatever style the metrics follow: the body
    /// style's font held to 10 points has the leading of 1.16 and the unrounded line height of the body's; observed
    /// with 13 text styles under three metrics on Mac Catalyst 27.0, pinned by TextLayoutMetricsTests.
    @objc(scaledFontForFont:maximumPointSize:compatibleWithTraitCollection:)
    func scaledFont(for font: UIFont, maximumPointSize: CGFloat, compatibleWith traitCollection: UITraitCollection?) -> UIFont {
        let category = ContentSizes.category(of: traitCollection)
        let size = metrics.scaling.scaledSize(Double(font.pointSize), maximum: Double(maximumPointSize), in: category)
        return CGFloat(size) == font.pointSize ? font : font.withSize(CGFloat(size))
    }

    @objc(scaledValueForValue:) func scaledValue(for value: CGFloat) -> CGFloat {
        scaledValue(for: value, compatibleWith: nil)
    }

    @objc(scaledValueForValue:compatibleWithTraitCollection:) func scaledValue(for value: CGFloat, compatibleWith traitCollection: UITraitCollection?) -> CGFloat {
        CGFloat(metrics.scaling.scaled(Double(value), in: ContentSizes.category(of: traitCollection)))
    }
}
