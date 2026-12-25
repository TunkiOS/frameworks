import Foundation
import CoreGraphics
import CoreText
import UIKitPrivate

// Measuring and drawing text in the current context: NSString and
// NSAttributedString drawing, with the paragraph styles they read. Lines are
// broken and set by Core Text; a line is as tall as the tallest of its
// fonts' line heights (UIKitPrivate's LineMetrics), and its baseline sits
// that height less the font's rounded descent below its top.

/// A context's values, in an object of their own.
final class DrawingContextRecord {
    var minimumScaleFactor: CGFloat = 0
    var totalBounds = CGRect.zero
}

@objc @implementation
extension NSStringDrawingContext {
    @nonobjc fileprivate let drawing = DrawingContextRecord()

    @objc override init() { super.init() }

    /// The smallest share of the size allowed; kept, never applied.
    @objc var minimumScaleFactor: CGFloat {
        get { drawing.minimumScaleFactor }
        set { drawing.minimumScaleFactor = newValue }
    }

    /// Text is never scaled, so this is 1.
    @objc var actualScaleFactor: CGFloat { 1 }
    /// What the last measuring or drawing took.
    @objc var totalBounds: CGRect { drawing.totalBounds }
}

// MARK: - Attribute keys

extension NSAttributedString.Key {
    /// The font of a run of text, a `UIFont`.
    public static var font: NSAttributedString.Key { NSAttributedString.Key("NSFont") }
    /// The paragraph style, an `NSParagraphStyle`.
    public static var paragraphStyle: NSAttributedString.Key { NSAttributedString.Key("NSParagraphStyle") }
    /// The color of the glyphs, a `UIColor`.
    public static var foregroundColor: NSAttributedString.Key { NSAttributedString.Key("NSColor") }
    /// Extra distance after each character, in points.
    public static var kern: NSAttributedString.Key { NSAttributedString.Key("NSKern") }
}

// MARK: - Layout

/// One line of text, set and measured.
private struct SetLine {
    var line: CTLine
    var range: CFRange
    var width: CGFloat
    var height: CGFloat
    /// Distance from the top of the line to its baseline.
    var baseline: CGFloat
    var style: ParagraphValues
    var indent: CGFloat
    var available: CGFloat
}

/// Text laid out in a width: its lines, and the room they take.
private struct SetText {
    var lines: [SetLine]
    var width: CGFloat { lines.map(\.width).max() ?? 0 }
    var height: CGFloat { lines.enumerated().reduce(0) { $0 + $1.element.height + ($1.offset > 0 ? $1.element.style.lineSpacing : 0) } }
}

private let defaultFont = UIFont(name: "Helvetica", size: 12) ?? UIFont.systemFont(ofSize: 12)

/// The string with the attributes Core Text reads in place of UIKit's: a font and a foreground color on every character.
private func prepared(_ source: NSAttributedString) -> NSAttributedString {
    let made = NSMutableAttributedString(string: source.string)
    let all = NSRange(location: 0, length: source.length)
    source.enumerateAttributes(in: all, options: []) { attributes, range, _ in
        var converted: [NSAttributedString.Key: Any] = [:]
        let font = attributes[NSAttributedString.Key("NSFont")] as? UIFont ?? defaultFont
        converted[NSAttributedString.Key(kCTFontAttributeName as String)] = font.coreTextFont
        let color = attributes[NSAttributedString.Key("NSColor")] as? UIColor
        converted[NSAttributedString.Key(kCTForegroundColorAttributeName as String)] = (color ?? UIColor.black).cgColor
        if let kern = attributes[NSAttributedString.Key("NSKern")] as? NSNumber {
            converted[NSAttributedString.Key(kCTKernAttributeName as String)] = kern
        }
        if let shadow = attributes[TextShadows.key] as? NSShadow { converted[TextShadows.carried] = shadow }
        made.addAttributes(converted, range: range)
    }
    return made
}

private func paragraphStyle(of text: NSAttributedString, at index: Int) -> ParagraphValues {
    guard text.length > 0 else { return ParagraphValues() }
    let style = text.attribute(NSAttributedString.Key("NSParagraphStyle"), at: min(index, text.length - 1), effectiveRange: nil) as? NSParagraphStyle
    return style?.values ?? ParagraphValues()
}

/// The height of the line holding a range: the tallest of its fonts' line heights.
private func extent(of range: CFRange, in text: NSAttributedString) -> CGFloat {
    var tallest = 0.0
    let span = NSRange(location: range.location, length: max(0, min(range.length, text.length - range.location)))
    text.enumerateAttribute(NSAttributedString.Key("NSFont"), in: span, options: []) { value, _, _ in
        let font = (value as? UIFont ?? defaultFont).coreTextFont
        let height = LineMetrics.lineHeight(ascent: Double(CTFontGetAscent(font)), descent: Double(CTFontGetDescent(font)),
                                            size: Double(CTFontGetSize(font)))
        tallest = max(tallest, height)
    }
    return CGFloat(tallest)
}

/// Whether the paragraph holding an index runs right to left: as its style says, or, when the style leaves
/// it open, as its first strongly directional character does. Paragraphs end at a line feed, a carriage
/// return or a paragraph separator; a line separator does not end one.
private func runsRightToLeft(_ text: NSAttributedString, at index: Int, style: ParagraphValues) -> Bool {
    switch style.baseWritingDirection {
    case .leftToRight: return false
    case .rightToLeft: return true
    default: break
    }
    let string = text.string as NSString
    guard string.length > 0 else { return false }
    let paragraph = string.paragraphRange(for: NSRange(location: min(max(0, index), string.length - 1), length: 0))
    return ParagraphDirection.isRightToLeft(string.substring(with: paragraph).unicodeScalars)
}

/// Breaks the text into lines for a width (`nil` for no limit). Lines past `maxHeight` or `maxLines` (0 for any) are
/// left out, and the last one is cut short with an ellipsis if the paragraph truncates or `truncatesLast` asks for it.
private func setLines(_ text: NSAttributedString, width: CGFloat?, maxHeight: CGFloat?, truncatesLast: Bool, maxLines: Int = 0) -> (SetText, Bool) {
    guard text.length > 0 else { return (SetText(lines: []), false) }
    let source = prepared(text)
    let setter = CTFramesetterCreateWithAttributedString(source)
    let typesetter = CTFramesetterGetTypesetter(setter)
    var lines: [SetLine] = []
    var start = 0
    var used: CGFloat = 0
    var truncated = false
    while start < source.length {
        let style = paragraphStyle(of: text, at: start)
        let first = lines.isEmpty || (source.string as NSString).substring(with: NSRange(location: start - 1, length: 1)) == "\n"
        let indent = first ? style.firstLineHeadIndent : style.headIndent
        var available: CGFloat?
        if let width {
            let right = style.tailIndent > 0 ? style.tailIndent : width + style.tailIndent
            available = max(1, right - indent)
        }
        let limit = available.map { Double($0) } ?? 100_000
        let count = style.lineBreakMode == .byCharWrapping
            ? CTTypesetterSuggestClusterBreak(typesetter, start, limit) : CTTypesetterSuggestLineBreak(typesetter, start, limit)
        let range = CFRange(location: start, length: max(1, count))
        var line = CTTypesetterCreateLine(typesetter, range)
        var lineWidth = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil)) - CGFloat(CTLineGetTrailingWhitespaceWidth(line))
        var descent: CGFloat = 0
        CTLineGetTypographicBounds(line, nil, &descent, nil)
        let height = extent(of: range, in: text)
        let isLast = range.location + range.length >= source.length
        let top = used + (lines.isEmpty ? 0 : style.lineSpacing)
        let bottom = top + height
        if let maxHeight, !lines.isEmpty, bottom > maxHeight + 0.0001 {
            truncated = true
            break
        }
        // This is the last line that fits when another of its height would not.
        let cutHere = !isLast && (maxHeight.map { bottom + style.lineSpacing + height > $0 + 0.0001 } == true
            || (maxLines > 0 && lines.count + 1 >= maxLines))
        if cutHere { truncated = true }
        let mode = style.lineBreakMode
        let truncating = mode == .byTruncatingTail || mode == .byTruncatingHead || mode == .byTruncatingMiddle
        let attributes = source.attributes(at: min(source.length - 1, start), effectiveRange: nil)
        let token = CTLineCreateWithAttributedString(NSAttributedString(string: "\u{2026}", attributes: attributes))
        let kind: CTLineTruncationType = mode == .byTruncatingHead ? .start : mode == .byTruncatingMiddle ? .middle : .end
        let paragraphEnd = (source.string as NSString).range(of: "\n", options: [], range: NSRange(location: start, length: source.length - start))
        if maxLines > 1, cutHere, truncating, paragraphEnd.location != NSNotFound, paragraphEnd.location <= range.location + range.length - 1 {
            // QUIRK: a label cut off at the end of a paragraph shows an ellipsis after the paragraph's last line; observed
            // with UILabel at two lines on Mac Catalyst 27.0, pinned by TextTests.
            let kept = NSMutableAttributedString(attributedString: source.attributedSubstring(from: NSRange(location: start, length: paragraphEnd.location - start)))
            kept.append(NSAttributedString(string: "\u{2026}", attributes: attributes))
            let marked = CTLineCreateWithAttributedString(kept)
            line = available.flatMap { CTLineCreateTruncatedLine(marked, Double($0), kind, token) } ?? marked
            lineWidth = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
        } else if let available, (cutHere && (truncating || truncatesLast)) {
            let rest = CFRange(location: start, length: source.length - start)
            let whole = CTTypesetterCreateLine(typesetter, rest)
            if let shortened = CTLineCreateTruncatedLine(whole, Double(available), kind, token) {
                line = shortened
                lineWidth = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
            }
        }
        lines.append(SetLine(line: line, range: range, width: lineWidth, height: height, baseline: height - descent.rounded(), style: style,
                             indent: indent, available: available ?? lineWidth))
        used = bottom
        start += range.length
        if cutHere { break }
    }
    return (SetText(lines: lines), truncated)
}

private func attributed(_ string: String, _ attributes: [NSAttributedString.Key: Any]?) -> NSAttributedString {
    NSAttributedString(string: string, attributes: attributes)
}

/// The descent of the first line's font, rounded: the distance below the origin of a measured single line.
private func firstDescent(_ text: NSAttributedString) -> CGFloat {
    let font = text.length > 0 ? text.attribute(NSAttributedString.Key("NSFont"), at: 0, effectiveRange: nil) as? UIFont : nil
    return CTFontGetDescent((font ?? defaultFont).coreTextFont).rounded()
}

/// The rectangle text takes in a size. Its origin does not follow the alignment, so the option that resolves
/// a natural alignment changes nothing here, as on the system (Mac Catalyst 27.0; runNaturalAlignmentDrawingTests).
private func measure(_ text: NSAttributedString, size: CGSize, options: NSStringDrawingOptions, context: NSStringDrawingContext?) -> CGRect {
    let multiline = options.contains(.usesLineFragmentOrigin)
    let width: CGFloat? = multiline && size.width > 0 && size.width < .greatestFiniteMagnitude ? size.width : nil
    let limit: CGFloat? = options.contains(.truncatesLastVisibleLine) && size.height > 0 && size.height < .greatestFiniteMagnitude ? size.height : nil
    let (set, _) = setLines(text, width: width, maxHeight: limit, truncatesLast: true)
    var rect: CGRect
    if multiline {
        rect = CGRect(x: 0, y: 0, width: set.width, height: set.height)
    } else {
        // QUIRK: without the line fragment origin option the rectangle sits below zero by the first font's rounded descent
        // and is as wide as the text, or as the width asked for if that is smaller. Observed by measuring with the
        // system's UIKit on macOS (Darwin 27.0), Mac Catalyst; pinned in DrawingTests.
        let all = setLines(text, width: nil, maxHeight: nil, truncatesLast: false).0
        let wide = size.width > 0 && size.width < all.width ? size.width : all.width
        rect = CGRect(x: 0, y: -firstDescent(text), width: wide, height: all.height)
    }
    context?.drawing.totalBounds = rect
    return rect
}

/// The size of text laid out in a width (nil for none) in at most a number of lines (0 for any), with the last line
/// that fits cut short as its paragraph style says.
func laidOutSize(of text: NSAttributedString, width: CGFloat?, lines: Int) -> CGSize {
    let set = setLines(text, width: width, maxHeight: nil, truncatesLast: false, maxLines: lines).0
    return CGSize(width: set.width, height: set.height)
}

/// Draws text in a rectangle in at most a number of lines (0 for any), lines that do not fit its height left out.
func drawLaidOut(_ text: NSAttributedString, in rect: CGRect, lines: Int) {
    drawText(text, in: rect, wraps: true, options: [], context: nil, maxLines: lines)
}

/// Draws text on one line with its top left at a point, as `draw(at:)` does. The framework's own views
/// call this and not the method, which a category of another library in the process may answer.
func drawOneLine(_ text: NSAttributedString, at point: CGPoint) {
    drawText(text, in: CGRect(origin: point, size: .zero), wraps: false, options: [], context: nil)
}

private func drawText(_ text: NSAttributedString, in rect: CGRect, wraps: Bool, options: NSStringDrawingOptions, context: NSStringDrawingContext?,
                      maxLines: Int = 0) {
    guard let ctx = GraphicsContexts.current, rect.width >= 0 else { return }
    let truncatesLast = options.contains(.truncatesLastVisibleLine)
    // By its number: the option's name needs iOS 26, and this is built for earlier systems too.
    let resolvesNatural = options.contains(NSStringDrawingOptions(rawValue: 1 << 9))
    let (set, _) = setLines(text, width: wraps ? rect.width : nil, maxHeight: wraps ? rect.height : nil, truncatesLast: truncatesLast,
                            maxLines: maxLines)
    var top = rect.minY
    ctx.saveGState()
    for (index, line) in set.lines.enumerated() {
        if index > 0 { top += line.style.lineSpacing }
        // A natural alignment is at the left, and so is a justified paragraph's last line. With the
        // resolving option both follow the paragraph's writing direction instead: the one its style
        // gives, or else the one its first strongly directional character has.
        // QUIRK: without the line fragment origin option the one line is still aligned in the
        // rectangle's width, when it has one; observed by drawing into a bitmap with the system's UIKit
        // on Mac Catalyst 27.0, pinned by runNaturalAlignmentDrawingTests.
        let flush = CGFloat(ParagraphDirection.flush(
            alignment: line.style.alignment.archiveName ?? .natural, resolvesNatural: resolvesNatural,
            rightToLeft: runsRightToLeft(text, at: line.range.location, style: line.style), width: Double(rect.width)))
        var drawn = line.line
        if line.style.alignment == .justified, wraps, index < set.lines.count - 1,
           let justified = CTLineCreateJustifiedLine(line.line, 1, Double(line.available)) { drawn = justified }
        let room = wraps ? line.available : max(rect.width, line.width)
        let offset = CGFloat(CTLineGetPenOffsetForFlush(drawn, flush, Double(room)))
        let x = rect.minX + (wraps ? line.indent : 0) + offset
        ctx.saveGState()
        ctx.translateBy(x: x, y: top + line.baseline)
        ctx.scaleBy(x: 1, y: -1)
        ctx.textMatrix = .identity
        ctx.textPosition = .zero
        TextShadows.draw(drawn, in: ctx)
        ctx.restoreGState()
        top += line.height
    }
    ctx.restoreGState()
    context?.drawing.totalBounds = CGRect(x: 0, y: 0, width: set.width, height: set.height)
}

// MARK: - NSString

@objc(UIStringDrawing) @implementation
extension NSString {
    /// The size of the text in one line.
    @objc(sizeWithAttributes:) func size(withAttributes attrs: [NSAttributedString.Key: Any]?) -> CGSize {
        // An empty string has no attributes of its own: it is as tall as a space with them, and has no width.
        let empty = length == 0
        let set = setLines(attributed(empty ? " " : self as String, attrs), width: nil, maxHeight: nil, truncatesLast: false).0
        return CGSize(width: empty ? 0 : set.width, height: set.height)
    }

    /// Draws one line with its top left at a point.
    @objc(drawAtPoint:withAttributes:) func draw(at point: CGPoint, withAttributes attrs: [NSAttributedString.Key: Any]?) {
        drawText(attributed(self as String, attrs), in: CGRect(origin: point, size: .zero), wraps: false, options: [], context: nil)
    }

    /// Draws wrapped lines in a rectangle; lines that do not fit are left out.
    @objc(drawInRect:withAttributes:) func draw(in rect: CGRect, withAttributes attrs: [NSAttributedString.Key: Any]?) {
        drawText(attributed(self as String, attrs), in: rect, wraps: true, options: [], context: nil)
    }

    /// Draws with options.
    @objc(drawWithRect:options:attributes:context:) func draw(with rect: CGRect, options: NSStringDrawingOptions, attributes: [NSAttributedString.Key: Any]?,
                                                             context: NSStringDrawingContext?) {
        drawText(attributed(self as String, attributes), in: rect, wraps: options.contains(.usesLineFragmentOrigin), options: options, context: context)
    }

    /// The rectangle the text takes in a size.
    @objc(boundingRectWithSize:options:attributes:context:) func boundingRect(with size: CGSize, options: NSStringDrawingOptions,
                                                                             attributes: [NSAttributedString.Key: Any]?, context: NSStringDrawingContext?) -> CGRect {
        measure(attributed(self as String, attributes), size: size, options: options, context: context)
    }
}

// MARK: - NSAttributedString

@objc(UIStringDrawing) @implementation
extension NSAttributedString {
    /// The size in one line.
    @objc(size) func size() -> CGSize {
        let set = setLines(self, width: nil, maxHeight: nil, truncatesLast: false).0
        return CGSize(width: set.width, height: set.height)
    }

    /// Draws one line with its top left at a point.
    @objc(drawAtPoint:) func draw(at point: CGPoint) {
        drawText(self, in: CGRect(origin: point, size: .zero), wraps: false, options: [], context: nil)
    }

    /// Draws wrapped lines in a rectangle.
    @objc(drawInRect:) func draw(in rect: CGRect) { drawText(self, in: rect, wraps: true, options: [], context: nil) }

    /// Draws with options.
    @objc(drawWithRect:options:context:) func draw(with rect: CGRect, options: NSStringDrawingOptions, context: NSStringDrawingContext?) {
        drawText(self, in: rect, wraps: options.contains(.usesLineFragmentOrigin), options: options, context: context)
    }

    /// The rectangle the text takes in a size.
    @objc(boundingRectWithSize:options:context:) func boundingRect(with size: CGSize, options: NSStringDrawingOptions, context: NSStringDrawingContext?) -> CGRect {
        measure(self, size: size, options: options, context: context)
    }
}

/// The shadows of drawn text: a line whose runs have none is drawn whole, and one with shadows run by run, each with its own.
enum TextShadows {
    /// The attribute that holds a run's shadow.
    static let key = NSAttributedString.Key("NSShadow")
    /// The key the shadow travels under in text prepared for Core Text, which has no shadow attribute of its own.
    static let carried = NSAttributedString.Key("UIKitCompatShadow")

    /// Draws a line at the context's text position.
    static func draw(_ line: CTLine, in context: CGContext) {
        let runs = CTLineGetGlyphRuns(line) as! [CTRun]
        guard runs.contains(where: { shadow(of: $0) != nil }) else {
            CTLineDraw(line, context)
            return
        }
        let matrix = context.textMatrix
        defer { context.textMatrix = matrix }
        for run in runs {
            context.saveGState()
            shadow(of: run)?.apply(to: context)
            // A run is drawn with the context's matrix alone, without its font's.
            var whole = CTRunGetTextMatrix(run).concatenating(matrix)
            (whole.tx, whole.ty) = (matrix.tx, matrix.ty)
            context.textMatrix = whole
            CTRunDraw(run, context, CFRange(location: 0, length: 0))
            context.restoreGState()
        }
    }

    private static func shadow(of run: CTRun) -> NSShadow? {
        (CTRunGetAttributes(run) as NSDictionary)[carried.rawValue] as? NSShadow
    }
}
