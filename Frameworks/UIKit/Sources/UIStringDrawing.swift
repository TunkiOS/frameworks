import Foundation
import CoreGraphics
import CoreText

// Measuring and drawing text in the current context: NSString and
// NSAttributedString drawing, with the paragraph styles they read. Lines are
// broken and set by Core Text; heights follow the line extents Core Text
// suggests for the font, and the first baseline sits that height less the
// font's rounded descent below the top of the line.

/// A paragraph style's values, in an object of their own.
final class ParagraphRecord {
    var alignment = NSTextAlignment.natural
    var lineBreakMode = NSLineBreakMode.byWordWrapping
    var lineSpacing: CGFloat = 0
    var paragraphSpacing: CGFloat = 0
    var firstLineHeadIndent: CGFloat = 0
    var headIndent: CGFloat = 0
    var tailIndent: CGFloat = 0
    var lineHeightMultiple: CGFloat = 0

    func copyValues(from other: ParagraphRecord) {
        alignment = other.alignment
        lineBreakMode = other.lineBreakMode
        lineSpacing = other.lineSpacing
        paragraphSpacing = other.paragraphSpacing
        firstLineHeadIndent = other.firstLineHeadIndent
        headIndent = other.headIndent
        tailIndent = other.tailIndent
        lineHeightMultiple = other.lineHeightMultiple
    }
}

@objc @implementation
extension NSParagraphStyle {
    @nonobjc fileprivate let paragraph = ParagraphRecord()

    @objc override init() { super.init() }

    /// A shared style with every value at its default.
    @objc(defaultParagraphStyle) class func `default`() -> NSParagraphStyle { sharedDefault }

    /// Right to left for the languages written that way, left to right otherwise.
    @objc(defaultWritingDirectionForLanguage:) class func defaultWritingDirection(forLanguage languageName: String?) -> NSWritingDirection {
        let language = languageName ?? Locale.preferredLanguages.first ?? "en"
        return Locale.characterDirection(forLanguage: language) == .rightToLeft ? .rightToLeft : .leftToRight
    }

    /// How lines sit between the edges.
    @objc var alignment: NSTextAlignment { paragraph.alignment }
    /// What happens to text that does not fit.
    @objc var lineBreakMode: NSLineBreakMode { paragraph.lineBreakMode }
    /// Extra distance between lines.
    @objc var lineSpacing: CGFloat { paragraph.lineSpacing }
    /// Distance after the paragraph.
    @objc var paragraphSpacing: CGFloat { paragraph.paragraphSpacing }
    /// Indent of the first line.
    @objc var firstLineHeadIndent: CGFloat { paragraph.firstLineHeadIndent }
    /// Indent of the other lines.
    @objc var headIndent: CGFloat { paragraph.headIndent }
    /// Where lines end: from the left if positive, from the right edge if not.
    @objc var tailIndent: CGFloat { paragraph.tailIndent }
    /// Multiplier of the line height.
    @objc var lineHeightMultiple: CGFloat { paragraph.lineHeightMultiple }

    /// An immutable style is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        if type(of: self) == NSParagraphStyle.self { return self }
        let copy = NSParagraphStyle()
        copy.paragraph.copyValues(from: paragraph)
        return copy
    }

    /// A style that can be changed, with the same values.
    @objc(mutableCopyWithZone:) func mutableCopy(with zone: NSZone?) -> Any {
        let copy = NSMutableParagraphStyle()
        copy.paragraph.copyValues(from: paragraph)
        return copy
    }
}

private let sharedDefault = NSParagraphStyle()

@objc @implementation
extension NSMutableParagraphStyle {
    /// How lines sit between the edges.
    @objc public override var alignment: NSTextAlignment {
        get { paragraph.alignment }
        set { paragraph.alignment = newValue }
    }

    /// What happens to text that does not fit.
    @objc public override var lineBreakMode: NSLineBreakMode {
        get { paragraph.lineBreakMode }
        set { paragraph.lineBreakMode = newValue }
    }

    /// Extra distance between lines.
    @objc public override var lineSpacing: CGFloat {
        get { paragraph.lineSpacing }
        set { paragraph.lineSpacing = newValue }
    }

    /// Distance after the paragraph.
    @objc public override var paragraphSpacing: CGFloat {
        get { paragraph.paragraphSpacing }
        set { paragraph.paragraphSpacing = newValue }
    }

    /// Indent of the first line.
    @objc public override var firstLineHeadIndent: CGFloat {
        get { paragraph.firstLineHeadIndent }
        set { paragraph.firstLineHeadIndent = newValue }
    }

    /// Indent of the other lines.
    @objc public override var headIndent: CGFloat {
        get { paragraph.headIndent }
        set { paragraph.headIndent = newValue }
    }

    /// Where lines end.
    @objc public override var tailIndent: CGFloat {
        get { paragraph.tailIndent }
        set { paragraph.tailIndent = newValue }
    }

    /// Multiplier of the line height.
    @objc public override var lineHeightMultiple: CGFloat {
        get { paragraph.lineHeightMultiple }
        set { paragraph.lineHeightMultiple = newValue }
    }
}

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
    var style: ParagraphRecord
    var indent: CGFloat
    var available: CGFloat
}

/// Text laid out in a width: its lines, and the room they take.
private struct SetText {
    var lines: [SetLine]
    var width: CGFloat { lines.map(\.width).max() ?? 0 }
    var height: CGFloat { lines.enumerated().reduce(0) { $0 + $1.element.height + ($1.offset > 0 ? $1.element.style.lineSpacing : 0) } }
}

private let defaultFont = UIFont.font(withName: "Helvetica", size: 12) ?? UIFont.systemFont(ofSize: 12)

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
        made.addAttributes(converted, range: range)
    }
    return made
}

private func paragraphStyle(of text: NSAttributedString, at index: Int) -> ParagraphRecord {
    guard text.length > 0 else { return ParagraphRecord() }
    let style = text.attribute(NSAttributedString.Key("NSParagraphStyle"), at: min(index, text.length - 1), effectiveRange: nil) as? NSParagraphStyle
    return style?.paragraph ?? ParagraphRecord()
}

/// The extent Core Text suggests for a range set in one line.
private func extent(of range: CFRange, in setter: CTFramesetter) -> CGFloat {
    CTFramesetterSuggestFrameSizeWithConstraints(setter, range, nil, CGSize(width: 100_000, height: 100_000), nil).height
}

/// Breaks the text into lines for a width (`nil` for no limit). Lines past `maxLines` are left out, and the last
/// one is cut short with an ellipsis if the paragraph truncates or `truncatesLast` asks for it.
private func setLines(_ text: NSAttributedString, width: CGFloat?, maxHeight: CGFloat?, truncatesLast: Bool) -> (SetText, Bool) {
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
        let height = extent(of: range, in: setter)
        let isLast = range.location + range.length >= source.length
        let top = used + (lines.isEmpty ? 0 : style.lineSpacing)
        let bottom = top + height
        if let maxHeight, !lines.isEmpty, bottom > maxHeight + 0.0001 {
            truncated = true
            break
        }
        // This is the last line that fits when another of its height would not.
        let cutHere = !isLast && maxHeight.map { bottom + style.lineSpacing + height > $0 + 0.0001 } == true
        if cutHere { truncated = true }
        let mode = style.lineBreakMode
        let truncating = mode == .byTruncatingTail || mode == .byTruncatingHead || mode == .byTruncatingMiddle
        if let available, (cutHere && (truncating || truncatesLast)) {
            let rest = CFRange(location: start, length: source.length - start)
            let whole = CTTypesetterCreateLine(typesetter, rest)
            let kind: CTLineTruncationType = mode == .byTruncatingHead ? .start : mode == .byTruncatingMiddle ? .middle : .end
            let attributes = source.attributes(at: min(source.length - 1, start), effectiveRange: nil)
            let token = CTLineCreateWithAttributedString(NSAttributedString(string: "\u{2026}", attributes: attributes))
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

private func drawText(_ text: NSAttributedString, in rect: CGRect, wraps: Bool, options: NSStringDrawingOptions, context: NSStringDrawingContext?) {
    guard let ctx = GraphicsContexts.current, rect.width >= 0 else { return }
    let truncatesLast = options.contains(.truncatesLastVisibleLine)
    let (set, _) = setLines(text, width: wraps ? rect.width : nil, maxHeight: wraps ? rect.height : nil, truncatesLast: truncatesLast)
    var top = rect.minY
    ctx.saveGState()
    for (index, line) in set.lines.enumerated() {
        if index > 0 { top += line.style.lineSpacing }
        let flush: CGFloat
        switch line.style.alignment {
        case .center: flush = 0.5
        case .right: flush = 1
        default: flush = 0
        }
        var drawn = line.line
        if line.style.alignment == .justified, wraps, index < set.lines.count - 1,
           let justified = CTLineCreateJustifiedLine(line.line, 1, Double(line.available)) { drawn = justified }
        let offset = wraps ? CGFloat(CTLineGetPenOffsetForFlush(drawn, flush, Double(line.available))) : 0
        let x = rect.minX + (wraps ? line.indent : 0) + offset
        ctx.saveGState()
        ctx.translateBy(x: x, y: top + line.baseline)
        ctx.scaleBy(x: 1, y: -1)
        ctx.textMatrix = .identity
        ctx.textPosition = .zero
        CTLineDraw(drawn, ctx)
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
