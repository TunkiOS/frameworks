import CoreGraphics
import CoreText
import Foundation
import QuartzCorePrivate

/// The values of a text layer, apart from the layer's own.
private final class TextLayerState {
    var string: Any?
    /// The font as set; `fontIsSet` tells a font set to nil from one never set.
    var font: CFTypeRef?
    var fontIsSet = false
    var fontSize: CGFloat = 36
    var foregroundColor: CGColor? = sRGBColor(1, 1, 1)
    var wrapped = false
    var truncationMode = CATextLayerTruncationMode(rawValue: "none")
    var alignmentMode = CATextLayerAlignmentMode(rawValue: "natural")
    var allowsFontSubpixelQuantization = false

    func copyValues(from other: TextLayerState) {
        string = other.string; font = other.font; fontIsSet = other.fontIsSet; fontSize = other.fontSize
        foregroundColor = other.foregroundColor; wrapped = other.wrapped
        truncationMode = other.truncationMode; alignmentMode = other.alignmentMode
        allowsFontSubpixelQuantization = other.allowsFontSubpixelQuantization
    }

    /// The font reported while none has been set: Helvetica, at the default size.
    static let defaultFont: CFTypeRef = CTFontCreateWithName("Helvetica" as CFString, 36, nil)
}

/// The keys whose change asks for the text to be drawn again.
private let keysThatRedraw: Set<String> = [
    "string", "font", "fontSize", "foregroundColor", "alignmentMode",
    "truncationMode", "wrapped", "allowsFontSubpixelQuantization",
]

@objc @implementation
extension CATextLayer {
    @nonobjc private let text = TextLayerState()

    /// Makes a text layer with the defaults.
    @objc override init() {
        super.init()
    }

    /// Makes the copy a presentation layer is: the text's values come along.
    @objc(initWithLayer:) override init(layer: Any) {
        super.init(layer: layer)
        if let other = layer as? CATextLayer { text.copyValues(from: other.text) }
    }

    /// The values a text layer starts with, for the keys it adds.
    @objc(defaultValueForKey:) public override class func defaultValue(forKey key: String) -> Any? {
        switch key {
        case "font": return TextLayerState.defaultFont
        case "fontSize": return NSNumber(value: Double(36))
        case "foregroundColor": return sRGBColor(1, 1, 1)
        case "alignmentMode": return "natural"
        case "truncationMode": return "none"
        default: return super.defaultValue(forKey: key)
        }
    }

    /// Changing what the text shows or how it is set needs it drawn again.
    @objc(needsDisplayForKey:) public override class func needsDisplay(forKey key: String) -> Bool {
        keysThatRedraw.contains(key) || super.needsDisplay(forKey: key)
    }

    /// The text to show; a copy of what was set.
    @objc var string: Any? {
        get { text.string }
        set {
            let kept = (newValue as? NSCopying)?.copy(with: nil) ?? newValue
            updateValue("string", in: text, \.string, to: kept, equal: { sameObject($0, $1) })
        }
    }

    /// The font, or its name; Helvetica until one is set.
    @objc var font: CFTypeRef? {
        get { text.fontIsSet ? text.font : TextLayerState.defaultFont }
        set {
            if text.fontIsSet && sameObject(text.font, newValue) { return }
            applyChange("font") { text.font = newValue; text.fontIsSet = true }
        }
    }

    /// The size used with a font given by name.
    @objc var fontSize: CGFloat {
        get { text.fontSize }
        set { updateValue("fontSize", in: text, \.fontSize, to: newValue) }
    }

    /// The color of a plain string.
    @objc var foregroundColor: CGColor? {
        get { text.foregroundColor }
        set { updateValue("foregroundColor", in: text, \.foregroundColor, to: newValue) }
    }

    /// The getter of `wrapped`, under the name the header gives it.
    @objc(isWrapped) final func wrappedGetter() -> Bool { text.wrapped }
    /// Whether the text breaks into lines at the layer's width.
    @objc(wrapped) var isWrapped: Bool {
        get { text.wrapped }
        set { updateValue("wrapped", in: text, \.wrapped, to: newValue) }
    }

    /// How text that does not fit is shortened.
    @objc var truncationMode: CATextLayerTruncationMode {
        get { text.truncationMode }
        set { updateValue("truncationMode", in: text, \.truncationMode, to: newValue) }
    }

    /// How the text is placed across the layer.
    @objc var alignmentMode: CATextLayerAlignmentMode {
        get { text.alignmentMode }
        set { updateValue("alignmentMode", in: text, \.alignmentMode, to: newValue) }
    }

    /// Whether glyph positions may snap to whole points of the font's size.
    @objc var allowsFontSubpixelQuantization: Bool {
        get { text.allowsFontSubpixelQuantization }
        set { updateValue("allowsFontSubpixelQuantization", in: text, \.allowsFontSubpixelQuantization, to: newValue) }
    }
}
