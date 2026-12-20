import CoreGraphics
import CoreText
import Foundation

/// A text layer's own values: the string, the font and how the text is placed.
public final class TextLayerState {
    /// Makes the state with its defaults.
    public init() {}

    public var string: Any?
    /// The font as set; `fontIsSet` tells a font set to nil from one never set.
    public var font: CFTypeRef?
    public var fontIsSet = false
    public var fontSize: CGFloat = 36
    public var foregroundColor: CGColor? = sRGBColor(1, 1, 1)
    public var wrapped = false
    public var truncationMode = "none"
    public var alignmentMode = "natural"
    public var allowsFontSubpixelQuantization = false

    public func copyValues(from other: TextLayerState) {
        string = other.string; font = other.font; fontIsSet = other.fontIsSet; fontSize = other.fontSize
        foregroundColor = other.foregroundColor; wrapped = other.wrapped
        truncationMode = other.truncationMode; alignmentMode = other.alignmentMode
        allowsFontSubpixelQuantization = other.allowsFontSubpixelQuantization
    }

    /// The font reported while none has been set: Helvetica, at the default size.
    public static let defaultFont: CFTypeRef = CTFontCreateWithName("Helvetica" as CFString, 36, nil)
}
