import Foundation
import CoreGraphics
import CoreText
import UIKitPrivate

// What the TextKit classes draw with: the attributed string as CoreText is
// to see it, lines of runs drawn one at a time so that colors, backgrounds
// and the lines under and through the text come from the attributes, and a
// helper that turns UIKit's downward y axis up for CoreText.

/// The attribute keys TextKit reads besides those string drawing declares.
enum TextKeys {
    static let backgroundColor = NSAttributedString.Key("NSBackgroundColor")
    static let underlineStyle = NSAttributedString.Key("NSUnderline")
    static let underlineColor = NSAttributedString.Key("NSUnderlineColor")
    static let strikethroughStyle = NSAttributedString.Key("NSStrikethrough")
    static let strikethroughColor = NSAttributedString.Key("NSStrikethroughColor")
    static let baselineOffset = NSAttributedString.Key("NSBaselineOffset")
    static let attachment = NSAttributedString.Key("NSAttachment")
    static let link = NSAttributedString.Key("NSLink")
}

/// The font text without one gets: 12 point Helvetica.
func textKitDefaultFont() -> UIFont {
    UIFont(name: "Helvetica", size: 12) ?? UIFont.systemFont(ofSize: 12)
}

/// The CoreText font for a font, the default one for none.
func coreTextFont(_ font: UIFont?) -> CTFont {
    (font ?? textKitDefaultFont()).coreTextFont
}

/// The key the string's own attributes travel under, so that CoreText takes none of them for attributes of its own.
private let ownAttributes = NSAttributedString.Key("UIKitTextAttributes")

/// The string as CoreText is to see it: a font on every run, color taken from the context, and the run's own attributes out of its way.
func textKitPrepared(_ string: NSAttributedString, asTextKit1: Bool = false) -> NSAttributedString {
    let result = NSMutableAttributedString(string: string.string)
    string.enumerateAttributes(in: NSRange(location: 0, length: string.length), options: []) { attributes, range, _ in
        var added: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): coreTextFont(attributes[.font] as? UIFont),
            NSAttributedString.Key(kCTForegroundColorFromContextAttributeName as String): true,
            ownAttributes: attributes as NSDictionary,
        ]
        if let room = attributes[SearchTokenRoom.key] { added[SearchTokenRoom.key] = room }
        if let style = attributes[.paragraphStyle] as? NSParagraphStyle, let directed = coreTextStyle(of: style, asTextKit1: asTextKit1) {
            added[NSAttributedString.Key(kCTParagraphStyleAttributeName as String)] = directed
        }
        if let kern = attributes[.kern] as? NSNumber { added[NSAttributedString.Key(kCTKernAttributeName as String)] = kern }
        result.setAttributes(added, range: range)
    }
    return result
}

/// One laid out line.
struct TextLine {
    var line: CTLine
    /// The distance from the layout's left edge, and from its top to the line's top.
    var x: CGFloat
    var top: CGFloat
    var ascent: CGFloat
    var descent: CGFloat
    var height: CGFloat
    /// How far the baseline is below the line's top, a whole number of points.
    var baseline: CGFloat { origin ?? (height - descent).rounded(.down) }
    /// Where the line's layout has its baseline below its top, or the middle of a line of vertical text; nil where that goes by
    /// the line's height.
    var origin: CGFloat?
    var width: CGFloat
    /// Set for a line placed by its baseline, whose background covers its ascent and descent alone.
    var tight = false
}

/// Lines laid out, and the room they take.
struct TextLayout {
    var lines: [TextLine] = []
    var size = CGSize.zero
}

/// Draws the underline or strike through of a run, whose top is at `top` in a context whose y axis points up: one line, a thicker one, or two, each a whole number of points thick.
func rule(_ cg: CGContext, style: Int, color: CGColor, x: CGFloat, top: CGFloat, width: CGFloat, thickness: CGFloat) {
    let kind = style & 0x0f
    let weight = (kind == NSUnderlineStyle.thick.rawValue ? thickness * 2 : thickness).rounded(.up)
    cg.saveGState()
    cg.setStrokeColor(color)
    cg.setLineWidth(weight)
    switch style & 0x0700 {
    case NSUnderlineStyle.patternDot.rawValue: cg.setLineDash(phase: 0, lengths: [weight * 2, weight * 2])
    case NSUnderlineStyle.patternDash.rawValue: cg.setLineDash(phase: 0, lengths: [weight * 6, weight * 3])
    default: break
    }
    for offset in kind == NSUnderlineStyle.double.rawValue ? [0, -weight * 2] : [0] {
        cg.move(to: CGPoint(x: x, y: top - weight / 2 + offset))
        cg.addLine(to: CGPoint(x: x + width, y: top - weight / 2 + offset))
    }
    cg.strokePath()
    cg.restoreGState()
}

/// Draws the lines into a context whose y axis points up here; `top` is the height of the layout's top edge.
func render(_ text: TextLayout, top: CGFloat, context cg: CGContext) {
    for line in text.lines {
        let baseline = top - line.top - line.baseline
        for run in CTLineGetGlyphRuns(line.line) as! [CTRun] {
            let attributes = CTRunGetAttributes(run) as NSDictionary
            let own = attributes[ownAttributes.rawValue] as? NSDictionary
            func value(_ key: NSAttributedString.Key) -> Any? { own?[key.rawValue] }
            var position = CGPoint.zero
            CTRunGetPositions(run, CFRange(location: 0, length: 1), &position)
            let width = CGFloat(CTRunGetTypographicBounds(run, CFRange(location: 0, length: 0), nil, nil, nil))
            let x = line.x + position.applying(CTRunGetTextMatrix(run)).x
            let raise = CGFloat((value(TextKeys.baselineOffset) as? NSNumber)?.doubleValue ?? 0) - TurnedText.drop(of: attributes)
            if let background = value(TextKeys.backgroundColor) as? UIColor {
                cg.setFillColor(background.cgColor)
                cg.fill(line.tight ? CGRect(x: x, y: baseline - line.descent, width: width, height: line.ascent + line.descent)
                    : CGRect(x: x, y: top - line.top - line.height, width: width, height: line.height))
            }
            let color = (value(.foregroundColor) as? UIColor ?? UIColor.black).cgColor
            cg.setFillColor(color)
            cg.textMatrix = CTRunGetTextMatrix(run)
            cg.textPosition = CGPoint(x: line.x, y: baseline + raise)
            // An attachment's picture is drawn by the layout manager, in the room its run delegate asked for.
            if attributes[kCTRunDelegateAttributeName as String] != nil { continue }
            let shadow = value(TextShadows.key) as? NSShadow
            if let shadow { cg.saveGState(); shadow.apply(to: cg) }
            CTRunDraw(run, cg, CFRange(location: 0, length: 0))
            if shadow != nil { cg.restoreGState() }
            guard let font = attributes[kCTFontAttributeName as String] else { continue }
            let face = font as! CTFont
            let thickness = max(CTFontGetUnderlineThickness(face), 0.5)
            if let style = (value(TextKeys.underlineStyle) as? NSNumber)?.intValue, style != 0 {
                let ink = (value(TextKeys.underlineColor) as? UIColor)?.cgColor ?? color
                rule(cg, style: style, color: ink, x: x, top: baseline + raise - (-CTFontGetUnderlinePosition(face)).rounded(.up), width: width, thickness: thickness)
            }
            if let style = (value(TextKeys.strikethroughStyle) as? NSNumber)?.intValue, style != 0 {
                let ink = (value(TextKeys.strikethroughColor) as? UIColor)?.cgColor ?? color
                rule(cg, style: style, color: ink, x: x, top: (baseline + raise + CTFontGetXHeight(face) / 2).rounded(.up), width: width, thickness: thickness)
            }
        }
    }
}

/// Runs the body with the current context's coordinates moved to the point and its y axis, which points down in UIKit, turned to point up.
func upright(at origin: CGPoint, clip: CGRect? = nil, _ body: (CGContext) -> Void) {
    guard let cg = GraphicsContexts.current else { return }
    cg.saveGState()
    if let clip { cg.clip(to: clip) }
    cg.translateBy(x: origin.x, y: origin.y)
    cg.scaleBy(x: 1, y: -1)
    body(cg)
    cg.restoreGState()
}

/// The glyphs of attributed text: one for each UTF-16 unit, from the font of its run.
enum TextGlyphs {
    /// The font's glyph for each unit of the range; the null glyph for the second half of a surrogate pair and for units the font lacks.
    static func glyphs(of text: NSAttributedString, in range: NSRange) -> [CGGlyph] {
        var result = [CGGlyph](repeating: 0, count: range.length)
        let string = text.string as NSString
        text.enumerateAttribute(.font, in: range, options: []) { value, run, _ in
            let font = coreTextFont(value as? UIFont)
            var units = [UniChar](repeating: 0, count: run.length)
            string.getCharacters(&units, range: run)
            var glyphs = [CGGlyph](repeating: 0, count: run.length)
            CTFontGetGlyphsForCharacters(font, units, &glyphs, run.length)
            for (i, g) in glyphs.enumerated() { result[run.location - range.location + i] = g }
        }
        return result
    }
}
