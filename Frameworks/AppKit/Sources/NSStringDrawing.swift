#if os(macOS)
import Foundation
import CoreGraphics
import CoreText
import AppKitPrivate

// Text is laid out here line by line with CoreText's typesetter, and each
// run of a line is drawn on its own, so that colors, backgrounds, the lines
// under and through the text and attachments come from the attributes.

/// The CoreText font for a font, 12 point Helvetica for none. The system font's other names are turned into ones CoreText accepts.
func coreTextFont(_ font: NSFont?) -> CTFont {
    font.map { CoreTextBridge.font($0._coreTextFont) } ?? CTFontCreateWithName("Helvetica" as CFString, 12, nil)
}

/// The CoreText font of a font's name, size and matrix.
func namedCoreTextFont(_ font: NSFont) -> CTFont {
    var name = font.fontName
    let system = ".AppleSystemUIFont"
    if name.hasPrefix(".SFNS-") {
        let weight = name.dropFirst(".SFNS-".count)
        name = system + (weight == "Regular" ? "" : String(weight))
    } else if name == ".AppleSystemUIFaceHeadline" {
        name = system + "Bold"
    }
    if var matrix = font.unitTextMatrix { return CTFontCreateWithName(name as CFString, font.pointSize, &matrix) }
    return CTFontCreateWithName(name as CFString, font.pointSize, nil)
}

/// The room an attachment takes in a line.
private final class AttachmentMetrics {
    let width, ascent, descent: CGFloat
    init(_ box: CGRect) {
        width = box.width
        ascent = max(box.maxY, 0)
        descent = max(-box.minY, 0)
    }
}

/// Where an attachment's picture goes, from the text origin on the baseline.
private func attachmentBox(_ attachment: NSTextAttachment) -> CGRect {
    if attachment.bounds.width != 0 || attachment.bounds.height != 0 { return attachment.bounds }
    return CGRect(origin: .zero, size: attachment.image?.size ?? .zero)
}

/// A CoreText run delegate that reserves the box.
private func runDelegate(for box: CGRect) -> CTRunDelegate? {
    var callbacks = CTRunDelegateCallbacks(
        version: kCTRunDelegateVersion1,
        dealloc: { Unmanaged<AttachmentMetrics>.fromOpaque($0).release() },
        getAscent: { Unmanaged<AttachmentMetrics>.fromOpaque($0).takeUnretainedValue().ascent },
        getDescent: { Unmanaged<AttachmentMetrics>.fromOpaque($0).takeUnretainedValue().descent },
        getWidth: { Unmanaged<AttachmentMetrics>.fromOpaque($0).takeUnretainedValue().width })
    return CTRunDelegateCreate(&callbacks, Unmanaged.passRetained(AttachmentMetrics(box)).toOpaque())
}

/// The key the string's own attributes travel under, so that CoreText takes none of them for attributes of its own.
private let ownAttributes = NSAttributedString.Key("AppKitTextAttributes")

/// The string as CoreText is to see it: what it needs for each run, and the run's own attributes out of its way.
func prepared(_ string: NSAttributedString, inLayoutManager: Bool = false) -> NSAttributedString {
    let result = NSMutableAttributedString(string: string.string)
    string.enumerateAttributes(in: NSRange(location: 0, length: string.length), options: []) { attributes, range, _ in
        var added: [NSAttributedString.Key: Any] = [
            NSAttributedString.Key(kCTFontAttributeName as String): coreTextFont(attributes[.font] as? NSFont),
            NSAttributedString.Key(kCTForegroundColorFromContextAttributeName as String): true,
            ownAttributes: attributes as NSDictionary,
        ]
        if let kern = attributes[.kern] as? NSNumber { added[NSAttributedString.Key(kCTKernAttributeName as String)] = kern }
        if let tabs = tabStyle(of: attributes[.paragraphStyle] as? NSParagraphStyle, inLayoutManager: inLayoutManager) {
            added[NSAttributedString.Key(kCTParagraphStyleAttributeName as String)] = tabs
        }
        if let attachment = attributes[.attachment] as? NSTextAttachment, let delegate = runDelegate(for: attachmentBox(attachment)) {
            added[NSAttributedString.Key(kCTRunDelegateAttributeName as String)] = delegate
        }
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
    /// QUIRK: the system puts baselines on whole points, as far above the line's bottom as the descent, rounded down from the top; observed on macOS 27.0.1 from the rows of pixels of 16 point system and 12 point Helvetica text, pinned by DrawingTests.
    var baseline: CGFloat { (height - descent).rounded(.down) }
    var width: CGFloat
    /// Set for a line placed by its baseline, whose background covers its ascent and descent alone.
    var tight = false
}

struct TextLayout {
    var lines: [TextLine] = []
    var size = CGSize.zero
}

/// The natural height of a line.
/// QUIRK: the system's line is taller than CoreText's ascent plus descent for some faces: a 12 point Helvetica line is 14 points and a 13 point system font line 16. Taking the larger of the rounded up typographic height and 1.2 times the size is within a point of the system's size(withAttributes:) for Helvetica, Menlo, Courier, Arial, Times and the system font at 9 to 36 points; observed on macOS 27.0.1, pinned by DrawingTests.
private func naturalHeight(of line: CTLine, ascent: CGFloat, descent: CGFloat, leading: CGFloat) -> CGFloat {
    var size: CGFloat = 0
    for run in CTLineGetGlyphRuns(line) as! [CTRun] {
        let attributes = CTRunGetAttributes(run) as NSDictionary
        if let font = attributes[kCTFontAttributeName as String] { size = max(size, CTFontGetSize(font as! CTFont)) }
    }
    return max((ascent + descent + leading).rounded(.up), (size * 1.2).rounded())
}

/// Breaks the text into lines for a box of the width, or an unbounded one. When `truncating` is set the last line that fits in `height` ends with an ellipsis if text is left over.
private func layout(_ string: NSAttributedString, width: CGFloat, height: CGFloat = 0, truncating: Bool = false) -> TextLayout {
    var result = TextLayout()
    let text = string.string as NSString
    guard text.length > 0 else { return result }
    let whole = prepared(string)
    let bounded = width > 0 && width < 1e7
    var top: CGFloat = 0, location = 0, full = false
    while location <= text.length && !full {
        // One paragraph: up to the next newline.
        let rest = NSRange(location: location, length: text.length - location)
        let newline = text.range(of: "\n", options: [], range: rest)
        let end = newline.location == NSNotFound ? text.length : newline.location
        let styleIndex = min(location, text.length - 1)
        let style = string.attribute(.paragraphStyle, at: styleIndex, effectiveRange: nil) as? NSParagraphStyle ?? NSParagraphStyle.default
        // An empty paragraph still takes a line, as tall as its newline's font.
        let empty = end == location
        let part = whole.attributedSubstring(from: empty ? NSRange(location: styleIndex, length: 1) : NSRange(location: location, length: end - location))
        let typesetter = CTTypesetterCreateWithAttributedString(part)
        if location > 0 { top += style.paragraphSpacingBefore }
        var start = 0, first = true
        repeat {
            let indent = first ? style.firstLineHeadIndent : style.headIndent
            let right = style.tailIndent > 0 ? style.tailIndent : (bounded ? width + style.tailIndent : .greatestFiniteMagnitude)
            let room = max(right - indent, 1)
            var count = part.length - start
            let mode = style.lineBreakMode
            if bounded && !empty {
                if mode == .byWordWrapping { count = CTTypesetterSuggestLineBreak(typesetter, start, Double(room)) }
                if mode == .byCharWrapping { count = CTTypesetterSuggestClusterBreak(typesetter, start, Double(room)) }
                count = max(count, 1)
            }
            let tabs = LineTabs(stops: TabStops(style, inLayoutManager: false), typesetter: typesetter, text: part.string as NSString, origin: indent)
            // QUIRK: a tab with no stop in the box makes its line as wide as the box, and takes the white space that ends a
            // paragraph with it; observed on macOS 27.0, pinned by TabLayoutTests.
            var fillsRoom = false
            if bounded && !empty, let less = tabs.countWithoutRoom(from: start, count: count, room: room) {
                let tab = less.isTab ? start : start + less.count
                let endsInBlank = first && tabs.isBlank(tab, to: part.length)
                fillsRoom = less.isTab || endsInBlank
                if endsInBlank { count = part.length - start } else if mode == .byWordWrapping || mode == .byCharWrapping { count = less.count }
            }
            var line = tabs.line(from: start, count: empty ? 0 : count)
            var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
            _ = CTLineGetTypographicBounds(CTTypesetterCreateLine(typesetter, CFRange(location: start, length: count)), &ascent, &descent, &leading)
            var natural = naturalHeight(of: CTTypesetterCreateLine(typesetter, CFRange(location: start, length: count)),
                                        ascent: ascent, descent: descent, leading: leading)
            if style.lineHeightMultiple > 0 { natural *= style.lineHeightMultiple }
            if style.maximumLineHeight > 0 { natural = min(natural, style.maximumLineHeight) }
            natural = max(natural, style.minimumLineHeight)
            let leftOver = start + count < part.length || end < text.length
            var cut: CTLineTruncationType?
            if bounded && !empty {
                switch mode {
                case .byTruncatingHead: cut = .start
                case .byTruncatingTail: cut = .end
                case .byTruncatingMiddle: cut = .middle
                default: break
                }
            }
            if truncating && height > 0 && leftOver && top + 2 * natural + style.lineSpacing > height {
                cut = .end
                full = true
                // Truncate what is left of the paragraph, so the ellipsis shows that text is missing.
                line = CTTypesetterCreateLine(typesetter, CFRange(location: start, length: part.length - start))
                if start + count >= part.length { full = end < text.length }
            }
            if let cut {
                let attributes = part.attributes(at: min(start, part.length - 1), effectiveRange: nil)
                let token = CTLineCreateWithAttributedString(NSAttributedString(string: "\u{2026}", attributes: attributes))
                let lineWidth = CTLineGetTypographicBounds(line, nil, nil, nil)
                if lineWidth > Double(room) {
                    line = CTLineCreateTruncatedLine(line, Double(room), cut, token) ?? line
                } else if full {
                    let marked = NSMutableAttributedString(attributedString: part.attributedSubstring(from: NSRange(location: start, length: part.length - start)))
                    marked.append(NSAttributedString(string: "\u{2026}", attributes: attributes))
                    let longer = CTLineCreateWithAttributedString(marked)
                    line = CTLineCreateTruncatedLine(longer, Double(room), .end, token) ?? longer
                }
            }
            let last = start + count >= part.length
            if style.alignment == .justified && bounded && !last, let justified = CTLineCreateJustifiedLine(line, 1, Double(room)) {
                line = justified
            }
            var used = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
            if bounded { used -= CGFloat(CTLineGetTrailingWhitespaceWidth(line)) }
            if empty { used = 0 }
            if fillsRoom { used = room }
            var x = indent
            if bounded {
                if style.alignment == .center { x += max(room - used, 0) / 2 }
                if style.alignment == .right { x += max(room - used, 0) }
            }
            result.lines.append(TextLine(line: line, x: x, top: top, ascent: ascent, descent: descent, height: natural, width: used))
            result.size.width = max(result.size.width, x + used)
            result.size.height = top + natural
            top += natural + style.lineSpacing
            start += count
            first = false
        } while start < part.length && !empty && !full
        top += style.paragraphSpacing
        if newline.location == NSNotFound { break }
        location = end + 1
        if location == text.length { break }
    }
    return result
}

/// Draws the underline or strike through of a run, whose top is at `top`: one line, a thicker one, or two, each a whole number of points thick.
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

/// Draws the lines into the current context, whose y axis points up here; `top` is the height of the layout's top edge.
func render(_ text: TextLayout, top: CGFloat, context: NSGraphicsContext) {
    let cg = context.cgContext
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
            let raise = CGFloat((value(.baselineOffset) as? NSNumber)?.doubleValue ?? 0)
            if let background = value(.backgroundColor) as? NSColor {
                cg.setFillColor(background.cgColor)
                cg.fill(line.tight ? CGRect(x: x, y: baseline - line.descent, width: width, height: line.ascent + line.descent)
                    : CGRect(x: x, y: top - line.top - line.height, width: width, height: line.height))
            }
            if let attachment = value(.attachment) as? NSTextAttachment {
                let box = attachmentBox(attachment).offsetBy(dx: x, dy: baseline + raise)
                attachment.image?.draw(in: box, from: .zero, operation: .sourceOver, fraction: 1)
                continue
            }
            let color = (value(.foregroundColor) as? NSColor ?? NSColor.black).cgColor
            cg.setFillColor(color)
            cg.textMatrix = CTRunGetTextMatrix(run)
            cg.textPosition = CGPoint(x: line.x, y: baseline + raise)
            CTRunDraw(run, cg, CFRange(location: 0, length: 0))
            guard let font = attributes[kCTFontAttributeName as String] else { continue }
            let face = font as! CTFont
            let thickness = max(CTFontGetUnderlineThickness(face), 0.5)
            if let style = (value(.underlineStyle) as? NSNumber)?.intValue, style != 0 {
                let ink = (value(.underlineColor) as? NSColor)?.cgColor ?? color
                // QUIRK: the system's underline is rounded to whole points: 24 point Helvetica, whose underline is 1.18 thick at 1.82 below the baseline, gets 2 points starting 2 below; observed on macOS 27.0.1, pinned by DrawingTests.
                rule(cg, style: style, color: ink, x: x, top: baseline + raise - (-CTFontGetUnderlinePosition(face)).rounded(.up), width: width, thickness: thickness)
            }
            if let style = (value(.strikethroughStyle) as? NSNumber)?.intValue, style != 0 {
                let ink = (value(.strikethroughColor) as? NSColor)?.cgColor ?? color
                rule(cg, style: style, color: ink, x: x, top: (baseline + raise + CTFontGetXHeight(face) / 2).rounded(.up), width: width, thickness: thickness)
            }
        }
    }
}

/// Runs the body with the current context's coordinates moved to the point and, where y points down, turned so that it points up.
func upright(at origin: CGPoint, clip: CGRect? = nil, _ body: (NSGraphicsContext) -> Void) {
    guard let context = NSGraphicsContext.current else { return }
    let cg = context.cgContext
    let outer = NSGraphicsContext.current
    cg.saveGState()
    if let clip { cg.clip(to: clip) }
    cg.translateBy(x: origin.x, y: origin.y)
    if context.isFlipped { cg.scaleBy(x: 1, y: -1) }
    let inner = NSGraphicsContext(cgContext: cg, flipped: false)
    NSGraphicsContext.current = inner
    body(inner)
    NSGraphicsContext.current = outer
    cg.restoreGState()
}

/// Draws the text in a box: the top of the text at the top of the box.
/// QUIRK: in a box with a height, a line that does not fit in it whole is left out, apart from the first; observed on macOS 27.0.1 with drawInRect: and two lines of Helvetica in a 20 point box, pinned by DrawingTests.
private func draw(_ laidOut: TextLayout, in box: CGRect, clipped: Bool) {
    var text = laidOut
    if clipped { text.lines = text.lines.enumerated().filter { $0.offset == 0 || $0.element.top + $0.element.height <= box.height }.map(\.element) }
    let flipped = NSGraphicsContext.current?.isFlipped ?? false
    let origin = CGPoint(x: box.minX, y: flipped ? box.maxY : box.minY)
    upright(at: origin, clip: clipped ? box : nil) { render(text, top: box.height, context: $0) }
}

private func draw(_ string: NSAttributedString, at point: CGPoint) {
    let text = layout(string, width: 0)
    draw(text, in: CGRect(origin: point, size: text.size), clipped: false)
}

private func draw(_ string: NSAttributedString, in rect: CGRect) {
    guard rect.width > 0, rect.height > 0 else { return }
    draw(layout(string, width: rect.width), in: rect, clipped: true)
}

private func draw(_ string: NSAttributedString, with rect: CGRect, options: NSStringDrawingOptions) {
    if options.contains(.usesLineFragmentOrigin) {
        let text = layout(string, width: rect.width, height: rect.height, truncating: options.contains(.truncatesLastVisibleLine))
        let flipped = NSGraphicsContext.current?.isFlipped ?? false
        // The rectangle's origin is the top left of the text; without a height the text takes what it needs.
        let height = rect.height > 0 ? rect.height : text.size.height
        let y = flipped ? rect.minY : rect.minY + rect.height - height
        draw(text, in: CGRect(x: rect.minX, y: y, width: rect.width > 0 ? rect.width : text.size.width, height: height),
             clipped: rect.height > 0)
    } else {
        // A single line whose baseline starts at the rectangle's origin.
        let text = layout(string, width: 0)
        var single = text
        // A line with a baseline origin is as tall as its ascent and descent.
        for index in single.lines.indices {
            single.lines[index].height = single.lines[index].ascent + single.lines[index].descent
            single.lines[index].tight = true
        }
        guard let first = single.lines.first else { return }
        upright(at: rect.origin) { render(single, top: first.baseline, context: $0) }
    }
}

private func boundingRect(_ string: NSAttributedString, size: CGSize, options: NSStringDrawingOptions) -> CGRect {
    if options.contains(.usesLineFragmentOrigin) {
        let text = layout(string, width: size.width, height: size.height, truncating: options.contains(.truncatesLastVisibleLine))
        return CGRect(origin: .zero, size: text.size)
    }
    let text = layout(string, width: 0)
    guard let first = text.lines.first else { return .zero }
    return CGRect(x: 0, y: -(first.height - first.ascent).rounded(.down), width: text.size.width, height: text.size.height)
}

@objc(NSStringDrawing) @implementation
extension NSString {
    private final func styled(_ attributes: [NSAttributedString.Key: Any]?) -> NSAttributedString {
        NSAttributedString(string: self as String, attributes: attributes)
    }

    /// The size of the string.
    @objc(sizeWithAttributes:) func size(withAttributes attrs: [NSAttributedString.Key: Any]?) -> NSSize { layout(styled(attrs), width: 0).size }

    /// Draws at the point.
    @objc(drawAtPoint:withAttributes:) func draw(at point: NSPoint, withAttributes attrs: [NSAttributedString.Key: Any]?) {
        AppKit.draw(styled(attrs), at: point)
    }

    /// Draws in the rectangle.
    @objc(drawInRect:withAttributes:) func draw(in rect: NSRect, withAttributes attrs: [NSAttributedString.Key: Any]?) {
        AppKit.draw(styled(attrs), in: rect)
    }

    /// Draws in the rectangle as the options say.
    @objc(drawWithRect:options:attributes:) func draw(with rect: NSRect, options: NSStringDrawingOptions, attributes: [NSAttributedString.Key: Any]?) {
        AppKit.draw(styled(attributes), with: rect, options: options)
    }

    /// The rectangle the string takes.
    @objc(boundingRectWithSize:options:attributes:) func boundingRect(with size: NSSize, options: NSStringDrawingOptions, attributes: [NSAttributedString.Key: Any]?) -> NSRect {
        AppKit.boundingRect(styled(attributes), size: size, options: options)
    }
}

@objc(NSStringDrawing) @implementation
extension NSAttributedString {
    /// The size of the text.
    @objc(size) func size() -> NSSize { layout(self, width: 0).size }

    /// Draws at the point.
    @objc(drawAtPoint:) func draw(at point: NSPoint) { AppKit.draw(self, at: point) }

    /// Draws in the rectangle.
    @objc(drawInRect:) func draw(in rect: NSRect) { AppKit.draw(self, in: rect) }

    /// Draws in the rectangle as the options say.
    @objc(drawWithRect:options:) func draw(with rect: NSRect, options: NSStringDrawingOptions) { AppKit.draw(self, with: rect, options: options) }

    /// The rectangle the text takes.
    @objc(boundingRectWithSize:options:) func boundingRect(with size: NSSize, options: NSStringDrawingOptions) -> NSRect {
        AppKit.boundingRect(self, size: size, options: options)
    }
}
#endif
