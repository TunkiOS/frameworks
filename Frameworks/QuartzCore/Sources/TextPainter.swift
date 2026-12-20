import CoreGraphics
import Foundation

// A text layer's string, laid out and drawn with CoreText where the target has it.

#if canImport(CoreText)
import CoreText

extension LayerRenderer {
    func paintText(_ layer: CATextLayer, mirrored: Bool, tint: Tint) {
        guard let string = layer.string else { return }
        let bounds = layer.bounds
        guard bounds.width > 0, bounds.height > 0 else { return }
        let attributed = attributedText(string, for: layer, tint: tint)
        guard attributed.length > 0 else { return }
        let typesetter = CTTypesetterCreateWithAttributedString(attributed as CFAttributedString)

        ctx.saveGState()
        defer { ctx.restoreGState() }
        // Text is laid out as in an ordinary layer, with its first line at the top
        // (the greatest y); a mirrored space is turned over about the middle first,
        // which also puts the glyphs upright on screen.
        if mirrored {
            ctx.translateBy(x: 0, y: bounds.minY + bounds.maxY)
            ctx.scaleBy(x: 1, y: -1)
        }
        ctx.clip(to: bounds)
        ctx.textMatrix = .identity

        let truncation: CTLineTruncationType? = {
            switch layer.truncationMode.rawValue {
            case "start": return .start
            case "middle": return .middle
            case "end": return .end
            default: return nil
            }
        }()
        let ellipsis = CTLineCreateWithAttributedString(NSAttributedString(string: "\u{2026}", attributes: [
            kCTFontAttributeName as NSAttributedString.Key: resolvedFont(for: layer),
        ]) as CFAttributedString)

        // The lines, in order, each with the part of the string it holds.
        var lines: [CTLine] = []
        let length = attributed.length
        var offset = 0
        var top = bounds.maxY
        while offset < length {
            let count = layer.isWrapped ? CTTypesetterSuggestLineBreak(typesetter, offset, Double(bounds.width)) : length - offset
            guard count > 0 else { break }
            var line = CTTypesetterCreateLine(typesetter, CFRange(location: offset, length: count))
            var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
            let width = CGFloat(CTLineGetTypographicBounds(line, &ascent, &descent, &leading))
            let height = ascent + descent + leading
            let isLast = offset + count >= length
            // A line that would run out of room is the last one, and holds the rest of the string.
            let runsOut = layer.isWrapped && !isLast && top - height - (ascent + descent + leading) < bounds.minY
            if let truncation, runsOut {
                let rest = CTTypesetterCreateLine(typesetter, CFRange(location: offset, length: length - offset))
                line = CTLineCreateTruncatedLine(rest, Double(bounds.width), truncation, ellipsis) ?? line
            } else if let truncation, !layer.isWrapped || width > bounds.width, width > bounds.width {
                line = CTLineCreateTruncatedLine(line, Double(bounds.width), truncation, ellipsis) ?? line
            }
            lines.append(line)
            top -= height
            offset += count
            if runsOut && truncation != nil { break }
            if top < bounds.minY { break }
        }

        var baseline = bounds.maxY
        for (index, line) in lines.enumerated() {
            var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
            var width = CGFloat(CTLineGetTypographicBounds(line, &ascent, &descent, &leading))
            baseline -= ascent
            var drawn = line
            var x = bounds.minX
            switch layer.alignmentMode.rawValue {
            case "right": x = bounds.maxX - width
            case "center": x = bounds.midX - width / 2
            case "justified":
                if index < lines.count - 1, let justified = CTLineCreateJustifiedLine(line, 1, Double(bounds.width)) {
                    drawn = justified
                    width = bounds.width
                }
            default: break
            }
            ctx.textPosition = CGPoint(x: x, y: baseline)
            CTLineDraw(drawn, ctx)
            baseline -= descent + leading
        }
    }

    /// The font the layer's `font` value stands for, at the layer's size
    /// when it is a name or a graphics font and its own when it is a text font.
    private func resolvedFont(for layer: CATextLayer) -> CTFont {
        let size = layer.fontSize
        guard let font = layer.font else { return CTFontCreateWithName("Helvetica" as CFString, size, nil) }
        let type = CFGetTypeID(font)
        if type == CFStringGetTypeID() {
            return CTFontCreateWithName(font as! CFString, size, nil)
        } else if type == CGFont.typeID {
            return CTFontCreateWithGraphicsFont(font as! CGFont, size, nil, nil)
        } else if type == CTFontGetTypeID() {
            return font as! CTFont
        }
        return CTFontCreateWithName("Helvetica" as CFString, size, nil)
    }

    /// The string as attributed text: a plain string takes the layer's font
    /// and color; attributed text keeps its own and takes the layer's where it has none.
    private func attributedText(_ string: Any, for layer: CATextLayer, tint: Tint) -> NSAttributedString {
        let font = resolvedFont(for: layer)
        let color = tinted(layer.foregroundColor ?? CGColor(gray: 1, alpha: 1), by: tint)
        let fontKey = NSAttributedString.Key(kCTFontAttributeName as String)
        let colorKey = NSAttributedString.Key(kCTForegroundColorAttributeName as String)
        if let attributed = string as? NSAttributedString {
            let mutable = NSMutableAttributedString(attributedString: attributed)
            let whole = NSRange(location: 0, length: mutable.length)
            mutable.enumerateAttributes(in: whole, options: []) { attributes, range, _ in
                if attributes[fontKey] == nil { mutable.addAttribute(fontKey, value: font, range: range) }
                if attributes[colorKey] == nil { mutable.addAttribute(colorKey, value: color, range: range) }
            }
            return mutable
        }
        let text = (string as? String) ?? (string as? NSString).map { $0 as String } ?? ""
        return NSAttributedString(string: text, attributes: [fontKey: font, colorKey: color])
    }
}
#else
extension LayerRenderer {
    /// This target has no CoreText, so text layers draw nothing.
    func paintText(_ layer: CATextLayer, mirrored: Bool, tint: Tint) {}
}
#endif
