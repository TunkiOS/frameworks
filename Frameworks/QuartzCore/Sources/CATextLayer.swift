import CoreGraphics
import CoreText
import Foundation
import QuartzCorePrivate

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
    /// Makes the layer from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }

    /// Archiving is secure.
    @objc public override class var supportsSecureCoding: Bool { true }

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

    /// Draws the string at the top of the bounds, for rendering: wrapped at the layer's width when `wrapped`, else on one line, aligned by the alignment mode. A plain string takes the font and foreground color; an attributed string brings its own.
    @objc(_compatDrawOwnContentsInContext:) public override func _compatDrawOwnContents(in ctx: CGContext) {
        let attributed: NSAttributedString
        if let given = text.string as? NSAttributedString {
            attributed = given
        } else if let plain = text.string as? String {
            let font: CTFont
            switch text.fontIsSet ? text.font : nil {
            case let object? where CFGetTypeID(object) == CTFontGetTypeID():
                font = object as! CTFont
            case let object? where CFGetTypeID(object) == CGFont.typeID:
                font = CTFontCreateWithGraphicsFont(object as! CGFont, text.fontSize, nil, nil)
            case let name as String:
                font = CTFontCreateWithName(name as CFString, text.fontSize, nil)
            default:
                font = CTFontCreateWithName("Helvetica" as CFString, text.fontSize, nil)
            }
            var alignment: CTTextAlignment = .natural
            switch text.alignmentMode {
            case "left": alignment = .left
            case "right": alignment = .right
            case "center": alignment = .center
            case "justified": alignment = .justified
            default: break
            }
            var breakMode: CTLineBreakMode = text.wrapped ? .byWordWrapping : .byClipping
            switch text.truncationMode {
            case "start": breakMode = .byTruncatingHead
            case "end": breakMode = .byTruncatingTail
            case "middle": breakMode = .byTruncatingMiddle
            default: break
            }
            let style = withUnsafePointer(to: &alignment) { alignmentPointer in
                withUnsafePointer(to: &breakMode) { breakPointer in
                    CTParagraphStyleCreate([
                        CTParagraphStyleSetting(spec: .alignment, valueSize: MemoryLayout<CTTextAlignment>.size, value: alignmentPointer),
                        CTParagraphStyleSetting(spec: .lineBreakMode, valueSize: MemoryLayout<CTLineBreakMode>.size, value: breakPointer),
                    ], 2)
                }
            }
            let color = text.foregroundColor ?? CGColor(gray: 1, alpha: 1)
            attributed = NSAttributedString(string: plain, attributes: [
                NSAttributedString.Key(kCTFontAttributeName as String): font,
                NSAttributedString.Key(kCTForegroundColorAttributeName as String): color,
                NSAttributedString.Key(kCTParagraphStyleAttributeName as String): style,
            ])
        } else {
            return
        }
        let b = bounds
        guard b.width > 0, b.height > 0 else { return }
        let setter = CTFramesetterCreateWithAttributedString(attributed)
        // QUIRK: a layer that is too low for its text shows the first line all the same, cut at the bounds, and the others too unless
        // they are wrapped, where those without room for the whole line are left out; observed for 30 heights with renderInContext: on
        // macOS and Mac Catalyst 27.0, pinned by runLowTextTests.
        let room = CGRect(x: b.minX, y: b.maxY - max(b.height, 100_000), width: b.width, height: max(b.height, 100_000))
        let frame = CTFramesetterCreateFrame(setter, CFRange(location: 0, length: 0), CGPath(rect: room, transform: nil), nil)
        let lines = CTFrameGetLines(frame) as? [CTLine] ?? []
        var origins = [CGPoint](repeating: .zero, count: lines.count)
        CTFrameGetLineOrigins(frame, CFRange(location: 0, length: 0), &origins)
        ctx.saveGState()
        defer { ctx.restoreGState() }
        ctx.clip(to: b)
        standContentsUpright(in: ctx, over: b)
        ctx.textMatrix = .identity
        for (index, line) in lines.enumerated() {
            let baseline = room.minY + origins[index].y
            var ascent: CGFloat = 0, descent: CGFloat = 0
            CTLineGetTypographicBounds(line, &ascent, &descent, nil)
            if index > 0, (text.wrapped ? baseline - descent : baseline + ascent) < b.minY { break }
            ctx.textPosition = CGPoint(x: room.minX + origins[index].x, y: baseline)
            CTLineDraw(line, ctx)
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
        get { CATextLayerTruncationMode(rawValue: text.truncationMode) }
        set { updateValue("truncationMode", in: text, \.truncationMode, to: newValue.rawValue) }
    }

    /// How the text is placed across the layer.
    @objc var alignmentMode: CATextLayerAlignmentMode {
        get { CATextLayerAlignmentMode(rawValue: text.alignmentMode) }
        set { updateValue("alignmentMode", in: text, \.alignmentMode, to: newValue.rawValue) }
    }

    /// Whether glyph positions may snap to whole points of the font's size.
    @objc var allowsFontSubpixelQuantization: Bool {
        get { text.allowsFontSubpixelQuantization }
        set { updateValue("allowsFontSubpixelQuantization", in: text, \.allowsFontSubpixelQuantization, to: newValue) }
    }
}
