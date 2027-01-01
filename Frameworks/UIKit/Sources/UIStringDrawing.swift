import Foundation
import CoreGraphics
import CoreText
import UIKitPrivate

// Measuring and drawing text in the current context: NSString and
// NSAttributedString drawing, with the paragraph styles they read. Lines are
// broken and set by Core Text; a line takes the tallest rise and the deepest
// fall of its fonts' lines (UIKitPrivate's LineMetrics), in whole points, and
// its baseline sits that rise below its top. What a measuring or drawing took
// is written into the context, a class of UIFoundation's; text is never
// scaled here, so the scale it records is 1.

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
    /// The width with the white space at the end, no more than the room there is.
    var width: CGFloat
    /// The width without it, which is what alignment goes by.
    var inkWidth: CGFloat
    var height: CGFloat
    /// The room between the line before it and this one.
    var over: CGFloat = 0
    /// Distance from the top of the line to its baseline.
    var baseline: CGFloat
    var style: ParagraphValues
    var indent: CGFloat
    var available: CGFloat
    /// Whether the line is longer than its room and is cut off at its end.
    var clipped = false
}

/// Text laid out in a width: its lines, and the room they take.
private struct SetText {
    var lines: [SetLine]
    var width: CGFloat { lines.map(\.width).max() ?? 0 }
    var height: CGFloat { lines.reduce(0) { $0 + $1.over + $1.height } }
}

private let defaultFont = UIFont(name: "Helvetica", size: 12) ?? UIFont.systemFont(ofSize: 12)

/// The string with the attributes Core Text reads in place of UIKit's: a font and a foreground color on every character.
/// A vertical tab, at which Core Text would end the line, has a zero width space in its place (see `lineLength`).
private func prepared(_ source: NSAttributedString) -> NSAttributedString {
    let made = NSMutableAttributedString(string: source.string.replacingOccurrences(of: "\u{b}", with: "\u{200b}"))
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
        if let raise = attributes[TextKeys.baselineOffset] as? NSNumber, raise.doubleValue != 0 { converted[TextShadows.raise] = raise }
        if let room = attributes[SearchTokenRoom.key] { converted[SearchTokenRoom.key] = room }
        if let style = attributes[NSAttributedString.Key("NSParagraphStyle")] as? NSParagraphStyle, let directed = coreTextStyle(of: style) {
            converted[NSAttributedString.Key(kCTParagraphStyleAttributeName as String)] = directed
        }
        made.addAttributes(converted, range: range)
    }
    return made
}

/// A text as drawn strings have it for Core Text: its fonts, colors, kerning, direction and tab stops under the names Core Text reads.
func coreTextPrepared(_ source: NSAttributedString) -> NSAttributedString { prepared(source) }

private func paragraphStyle(of text: NSAttributedString, at index: Int) -> ParagraphValues {
    guard text.length > 0 else { return ParagraphValues() }
    let style = text.attribute(NSAttributedString.Key("NSParagraphStyle"), at: min(index, text.length - 1), effectiveRange: nil) as? NSParagraphStyle
    return style?.values ?? ParagraphValues()
}

/// The room a font takes on a line by where the line stands (`LineMetrics.placedLine`).
private func placedLine(of font: UIFont, place: LineMetrics.LinePlace, usesLeading: Bool) -> FontLine {
    LineMetrics.placedLine(font.drawnLine, height: Double(font.lineHeight), leading: Double(font.leading), isTextStyle: font.record.textStyle != nil,
                           place: place, usesLeading: usesLeading)
}

/// The room of the line holding a range: the tallest rise and the deepest fall of the fonts its text names.
/// QUIRK: a font that only stands in for a character another lacks takes no part: `H` followed by a Han character or
/// an emoji in the 12-point system font, which has neither, is 15 points tall with its baseline 12 down as `H` alone
/// is; observed with `size()`, `boundingRect(with:options:context:)` and the ink rows of `draw(at:)` for the system font
/// at nine sizes on Mac Catalyst 27.0, pinned by FontMetricsTests. So it is where a text storage has put the other font in
/// its place and kept the first under `NSOriginalFont`, which is the font that counts; pinned by runFixedStorageTests.
/// QUIRK: nor does the font of the break that ends the line, unless there is nothing else on it; observed with `size()`
/// for breaks of 24 points beside letters of 9 on Mac Catalyst 27.0, pinned by TextLayoutMetricsTests.
/// QUIRK: text raised or lowered by its `baselineOffset` makes its line so much higher, and with `usesFontLeading` raised text needs so much less
/// under the baseline; observed with `boundingRect` and by drawing 20-point Menlo with five offsets on Mac Catalyst 27.0, pinned by
/// runRaisedLineTests.
private func extent(of range: CFRange, in text: NSAttributedString, place: LineMetrics.LinePlace, usesLeading: Bool) -> FontLine {
    var room = FontLine(ascent: 0, descent: 0)
    var span = NSRange(location: range.location, length: max(0, min(range.length, text.length - range.location)))
    let end = lineBreakLength(before: NSMaxRange(span), in: text.string as NSString)
    if end < span.length { span.length -= end }
    enumerateLineFonts(of: text, in: span) { font, part in
        let line = placedLine(of: font ?? defaultFont, place: place, usesLeading: usesLeading)
        text.enumerateAttribute(TextKeys.baselineOffset, in: part, options: []) { value, _, _ in
            room = room.joined(with: line.raised(by: (value as? NSNumber)?.doubleValue ?? 0, lessUnder: usesLeading))
        }
    }
    return room
}

/// The room of a line with the heights its paragraph's style asks for.
/// QUIRK: the style's multiple, maximum and minimum go by the line's height without its font's leading, what they add or take
/// is over the letters, and the leading follows all the same: a line of the body style with a multiple of 1.25 is 25.03 points
/// high, and 27.01 when another follows it. Observed with `size()`, `boundingRect`, labels and by drawing in four fonts on
/// Mac Catalyst 27.0, pinned by runStyledLineTests.
private func styledExtent(of range: CFRange, in text: NSAttributedString, _ style: ParagraphValues, place: LineMetrics.LinePlace, usesLeading: Bool) -> FontLine {
    var room = extent(of: range, in: text, place: place, usesLeading: usesLeading)
    guard style.lineHeightMultiple > 0 || style.minimumLineHeight > 0 || style.maximumLineHeight > 0 else { return room }
    let natural = extent(of: range, in: text, place: .last, usesLeading: false).height
    room.ascent += Double(style.height(CGFloat(natural))) - natural
    return room
}

/// The characters that break a line, as `lineBreakLength` has them.
private let lineBreaks = CharacterSet(charactersIn: "\n\u{c}\r\u{85}\u{2028}\u{2029}")

/// The length of the line break that ends right before an index, 0 without one: a line feed, a form feed, a carriage
/// return, the two together, a next line, or a line or paragraph separator. (A vertical tab breaks no line in the system.)
private func lineBreakLength(before index: Int, in string: NSString) -> Int {
    guard index > 0, index <= string.length else { return 0 }
    switch string.character(at: index - 1) {
    case 0x0A: return index > 1 && string.character(at: index - 2) == 0x0D ? 2 : 1
    case 0x0C, 0x0D, 0x85, 0x2028, 0x2029: return 1
    default: return 0
    }
}

/// The number of characters on the line that starts at an index, in a width, its tab stops measured from a place before it.
/// `source` is the text `typesetter` sets, and
/// `tabbed` a typesetter of the same text with its vertical tabs, nil where it has none.
/// QUIRK: a vertical tab takes no room, and breaks no paragraph that fits on one line: `ab`, a vertical tab and `cd` are
/// one line as wide as `abcd`. A paragraph that takes more lines is broken after each: with ` ef gh ij kl` after them the
/// first of its lines is `ab`, in a width that has room for `abcd`. Observed with `boundingRect` and by drawing strings and
/// labels on Mac Catalyst 27.0, pinned by TextLayoutMetricsTests.
private func lineLength(from start: Int, width: Double, byCharacters: Bool, tabOffset: Double, in source: NSAttributedString, _ typesetter: CTTypesetter, tabbed: CTTypesetter?) -> Int {
    let breaking = tabbed ?? typesetter
    let count = max(1, byCharacters ? CTTypesetterSuggestClusterBreakWithOffset(breaking, start, width, tabOffset) : CTTypesetterSuggestLineBreakWithOffset(breaking, start, width, tabOffset))
    let string = source.string as NSString
    guard tabbed != nil, start == 0 || lineBreakLength(before: start, in: string) > 0 else { return count }
    let end = string.rangeOfCharacter(from: lineBreaks, options: [], range: NSRange(location: start, length: string.length - start))
    let length = (end.location == NSNotFound ? string.length : end.location) - start
    guard length >= count else { return count }
    let rest = CTTypesetterCreateLine(typesetter, CFRange(location: start, length: length))
    guard CTLineGetTypographicBounds(rest, nil, nil, nil) - CTLineGetTrailingWhitespaceWidth(rest) <= width else { return count }
    return length + (end.location == NSNotFound ? 0 : 1)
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

extension ParagraphValues {
    /// Whether the line break mode cuts a line short with an ellipsis.
    fileprivate var truncates: Bool { lineBreakMode == .byTruncatingTail || lineBreakMode == .byTruncatingHead || lineBreakMode == .byTruncatingMiddle }
    /// The height the style makes of a line's.
    fileprivate func height(_ natural: CGFloat) -> CGFloat {
        var height = lineHeightMultiple > 0 ? natural * lineHeightMultiple : natural
        if maximumLineHeight > 0 { height = min(height, maximumLineHeight) }
        return max(height, minimumLineHeight)
    }
    /// The end of a line its ellipsis goes to; the last one for a mode without.
    fileprivate var truncationType: CTLineTruncationType {
        lineBreakMode == .byTruncatingHead ? .start : lineBreakMode == .byTruncatingMiddle ? .middle : .end
    }
}

/// The white space after the end of a line that goes on that line and not on the next.
/// QUIRK: a zero width space after a space, with the spaces after it, stays on the line the first space is on, and so do the
/// spaces after a vertical tab that breaks the line. Observed with `boundingRect` and by drawing on Mac Catalyst 27.0,
/// pinned by runStringLineTests.
private func hangingSpace(after end: Int, in string: NSString) -> Int {
    guard end > 0, end < string.length else { return 0 }
    func isSpace(_ unit: unichar) -> Bool { unit == 0x20 || unit == 0x09 }
    let before = string.character(at: end - 1)
    guard before == 0x0B || isSpace(before) && string.character(at: end) == 0x200B else { return 0 }
    var count = 0
    while end + count < string.length, isSpace(string.character(at: end + count)) || before != 0x0B && string.character(at: end + count) == 0x200B { count += 1 }
    return count
}

/// A line with its tabs: it ends before one that has no stop in its room, and whether it is as wide as its room.
/// QUIRK: a tab with no stop on its line starts the next one, and where there is none on that either it is alone there with the
/// spaces after it, as wide as the room. One with nothing but white space after it stays at the end of a paragraph that is one line,
/// as wide as the room too. Observed with `boundingRect`, labels and TextKit 2 on Mac Catalyst 27.0, pinned by runTabStopTests.
private func lineWithTabs(_ range: CFRange, _ style: ParagraphValues, from offset: CGFloat, room: CGFloat?, startsParagraph: Bool, in text: NSString, _ typesetter: CTTypesetter) -> (CFRange, Bool) {
    let tabs = LineTabs(stops: TabStops(style.tabStops, interval: style.defaultTabInterval, asTextKit1: false), typesetter: typesetter, text: text, origin: offset)
    let start = range.location, end = start + range.length
    guard let tab = tabs.firstWithoutRoom(in: NSRange(location: start, length: end - start), end: room.map { offset + $0 }) else { return (range, false) }
    var paragraphEnd = 0, contentsEnd = 0
    text.getLineStart(nil, end: &paragraphEnd, contentsEnd: &contentsEnd, for: NSRange(location: tab, length: 0))
    let last = startsParagraph && tabs.isBlank(tab, to: contentsEnd) ? contentsEnd : tab == start ? tabs.endOfSpaces(after: tab, limit: contentsEnd) : tab
    return (CFRange(location: start, length: (last == contentsEnd ? paragraphEnd : last) - start), last > tab)
}

/// The room between two lines: the line spacing, and between paragraphs what the one asks for after it and the other before.
/// Observed with `size()` and labels on Mac Catalyst 27.0, pinned by runStyledLineTests.
private func spacing(after style: ParagraphValues, before next: ParagraphValues, startsParagraph: Bool) -> CGFloat {
    next.lineSpacing + (startsParagraph ? style.paragraphSpacing + next.paragraphSpacingBefore : 0)
}

/// Breaks the text into lines for a width (`nil` for no limit). Lines past `maxHeight` or `maxLines` (0 for any) are
/// left out, and the last one is cut short with an ellipsis if the paragraph truncates or `truncatesLast` asks for it.
/// `isLabel` says that a label sets the text, which also marks a cut at the end of a paragraph.
/// QUIRK: white space at the end of a line counts in its width, up to the room there is (`ab` and a space is 16.26
/// points wide in 9-point Menlo, and 12 in a room of 12), and a line break at the end of the text adds an empty line,
/// as high as the break's own font has it, which is left out without an ellipsis where it does not fit. The last line
/// of several counts no such space, nor does the last that is kept when others are left out. Observed with `size()`,
/// `boundingRect` and labels for 26 texts in five fonts at three sizes on Mac Catalyst 27.0, pinned by
/// TextLayoutMetricsTests.
private func setLines(_ text: NSAttributedString, width: CGFloat?, maxHeight: CGFloat?, truncatesLast: Bool, maxLines: Int = 0,
                      usesLeading: Bool = false, firstOnly: Bool = false, isLabel: Bool = false) -> (SetText, Bool) {
    guard text.length > 0 else { return (SetText(lines: []), false) }
    let source = prepared(text)
    let setter = CTFramesetterCreateWithAttributedString(source)
    let typesetter = CTFramesetterGetTypesetter(setter)
    var tabbed: CTTypesetter?
    if text.string.contains("\u{b}") {
        let kept = NSMutableAttributedString(attributedString: source)
        kept.mutableString.setString(text.string)
        source.enumerateAttributes(in: NSRange(location: 0, length: source.length), options: []) { attributes, range, _ in kept.setAttributes(attributes, range: range) }
        tabbed = CTTypesetterCreateWithAttributedString(kept)
    }
    let hasTabs = text.string.contains("\t")
    var lines: [SetLine] = []
    var start = 0
    var used: CGFloat = 0
    var truncated = false
    let endsInBreak = lineBreakLength(before: text.length, in: text.string as NSString) > 0
    /// A paragraph's last line with an ellipsis after it, cut to the room there is.
    func marked(_ range: CFRange, _ kind: CTLineTruncationType, _ available: CGFloat?) -> CTLine {
        let kept = NSMutableAttributedString(attributedString: source.attributedSubstring(from: NSRange(location: range.location, length: range.length)))
        let ellipsis = NSAttributedString(string: "\u{2026}", attributes: source.attributes(at: range.location, effectiveRange: nil))
        kept.append(ellipsis)
        let line = CTLineCreateWithAttributedString(kept)
        return available.flatMap { CTLineCreateTruncatedLine(line, Double($0), kind, CTLineCreateWithAttributedString(ellipsis)) } ?? line
    }
    // QUIRK: a label of one line cuts a text without line breaks to a line as high as a whole one, and any other to the
    // height of the font (see `LineMetrics.placedLine`) for its size; for its place, whole ones in both. Observed with
    // UILabel for the thirteen text styles on Mac Catalyst 27.0, pinned by TextLayoutMetricsTests.
    let isWhole = maxLines == 1 && (maxHeight != nil || (source.string as NSString).rangeOfCharacter(from: lineBreaks).location == NSNotFound)
    // Where the last line set began, down the text, and whether it is to be cut after all, since the next one did not fit.
    var previousUsed: CGFloat = 0
    var cutsNext = false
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
        // Tab stops are measured from the edge of the text and not from the indent of the line.
        let tabOffset = hasTabs && !runsRightToLeft(text, at: start, style: style) ? indent : 0
        var range = CFRange(location: start, length: lineLength(from: start, width: limit, byCharacters: style.lineBreakMode == .byCharWrapping, tabOffset: Double(tabOffset), in: source,
                                                                typesetter, tabbed: tabbed))
        if style.lineBreakMode == .byCharWrapping, first {
            // White space at the end of a paragraph that is one line without it hangs past that line, and starts no other.
            let string = source.string as NSString
            let broken = range.location + range.length
            var end = broken
            while end < string.length, string.character(at: end) == 0x20 { end += 1 }
            if end > broken, lineBreakLength(before: broken, in: string) == 0 {
                if end == string.length {
                    range.length = end - range.location
                } else if lineBreakLength(before: end + 1, in: string) > 0 {
                    range.length = end + 1 - range.location
                }
            }
        }
        range.length += hangingSpace(after: range.location + range.length, in: text.string as NSString)
        // QUIRK: a paragraph whose line break mode clips or truncates is one line, cut to the room there is; a label wraps it
        // all the same. Observed with `boundingRect` and by drawing strings and labels on Mac Catalyst 27.0, pinned by
        // runStringLineTests.
        let staysWhole = !isLabel && available != nil && style.lineBreakMode != .byWordWrapping && style.lineBreakMode != .byCharWrapping
        if staysWhole {
            let string = source.string as NSString
            let end = string.rangeOfCharacter(from: lineBreaks, options: [], range: NSRange(location: start, length: string.length - start))
            range.length = (end.location == NSNotFound ? string.length : NSMaxRange(end)) - start
        }
        var fillsRoom = false
        if hasTabs, !staysWhole, width != nil || isLabel {
            (range, fillsRoom) = lineWithTabs(range, style, from: tabOffset, room: available, startsParagraph: first, in: source.string as NSString, typesetter)
        }
        // A line may end between a carriage return and its line feed so far; the two are one break.
        if range.location + range.length < source.length {
            let string = source.string as NSString, end = range.location + range.length
            if string.character(at: end - 1) == 0x0D, string.character(at: end) == 0x0A { range.length += 1 }
        }
        var line = CTTypesetterCreateLineWithOffset(typesetter, range, Double(tabOffset))
        // QUIRK: a paragraph with tabs that is one line is as wide as it is without its indent, though it is drawn with the
        // stops where they are; observed with `boundingRect` and by drawing on Mac Catalyst 27.0, pinned by runTabStopTests.
        let isWholeParagraph = tabOffset != 0 && first && (range.location + range.length == source.length || lineBreakLength(before: range.location + range.length, in: source.string as NSString) > 0)
        let full = CGFloat(CTLineGetTypographicBounds(isWholeParagraph ? CTTypesetterCreateLine(typesetter, range) : line, nil, nil, nil))
        var inkWidth = full - CGFloat(CTLineGetTrailingWhitespaceWidth(line))
        var lineWidth = max(inkWidth, min(full, available ?? full))
        if fillsRoom, let available { lineWidth = available }
        var clipped = false
        if staysWhole, let available, inkWidth > available {
            if style.truncates {
                let ellipsis = NSAttributedString(string: "\u{2026}", attributes: source.attributes(at: start, effectiveRange: nil))
                line = CTLineCreateTruncatedLine(line, Double(available), style.truncationType, CTLineCreateWithAttributedString(ellipsis)) ?? line
                inkWidth = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
            } else {
                (inkWidth, clipped) = (available, true)
            }
            lineWidth = inkWidth
        }
        let isLast = range.location + range.length >= source.length
        if isLast, !lines.isEmpty, !endsInBreak { lineWidth = inkWidth }
        let ending = styledExtent(of: range, in: text, style, place: isLast && !endsInBreak || firstOnly || isWhole ? .last : .cut, usesLeading: usesLeading)
        let followed = styledExtent(of: range, in: text, style, place: .followed(lineSpacing: Double(style.lineSpacing)), usesLeading: usesLeading)
        let over = lines.last.map { spacing(after: $0.style, before: style, startsParagraph: first) } ?? 0
        let top = used + over
        if let maxHeight, !cutsNext, let last = lines.last, top + CGFloat(ending.height) > maxHeight + 0.0001 {
            lines.removeLast()
            (start, used, cutsNext) = (last.range.location, previousUsed, true)
            continue
        }
        // This is the last line that fits when another of its height would not.
        let endsParagraph = lineBreakLength(before: range.location + range.length, in: source.string as NSString) > 0
        let under = isLast ? 0 : spacing(after: style, before: paragraphStyle(of: text, at: range.location + range.length), startsParagraph: endsParagraph)
        let cutHere = cutsNext || !isLast && (maxHeight.map { top + CGFloat(followed.height) + under + CGFloat(ending.height) > $0 + 0.0001 } == true
            || (maxLines > 0 && lines.count + 1 >= maxLines))
        let room = cutHere || firstOnly || isLast && !endsInBreak ? ending : followed
        if cutHere {
            truncated = true
            lineWidth = inkWidth
        }
        let truncating = style.truncates
        let attributes = source.attributes(at: min(source.length - 1, start), effectiveRange: nil)
        let token = CTLineCreateWithAttributedString(NSAttributedString(string: "\u{2026}", attributes: attributes))
        let kind = style.truncationType
        let breakLength = lineBreakLength(before: range.location + range.length, in: source.string as NSString)
        if cutHere, breakLength > 0 {
            // QUIRK: a label cut off at the end of a paragraph shows an ellipsis after the paragraph's last line; observed
            // with UILabel at two lines and at low heights on Mac Catalyst 27.0, pinned by TextTests and
            // TextLayoutMetricsTests. So does text cut off by its height with `truncatesLast`; a label of one line shows the
            // paragraph without one, pinned by TextLayoutMetricsTests.
            if isLabel && maxLines != 1 && truncating || maxHeight != nil && truncatesLast, range.length > breakLength {
                line = marked(CFRange(location: start, length: range.length - breakLength), kind, available)
                lineWidth = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
                inkWidth = lineWidth
            }
        } else if let available, (cutHere && (truncating || truncatesLast)) {
            // The rest of the paragraph and no more: what comes after it is not on this line.
            let end = (source.string as NSString).rangeOfCharacter(from: lineBreaks, options: [], range: NSRange(location: start, length: source.length - start)).location
            let rest = CFRange(location: start, length: (end == NSNotFound ? source.length : end) - start)
            let whole = CTTypesetterCreateLine(typesetter, rest)
            if let shortened = CTLineCreateTruncatedLine(whole, Double(available), kind, token) {
                line = shortened
                lineWidth = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
                inkWidth = lineWidth
            }
        } else if let available, cutHere, isLabel,
                  style.lineBreakMode == .byClipping || maxLines == 1 && style.lineBreakMode == .byWordWrapping && (source.string as NSString).rangeOfCharacter(from: lineBreaks).location == NSNotFound {
            // QUIRK: a label of one line that wraps by words shows all the letters there is room for, the last one cut off, and
            // whole words only when the text has line breaks; one that clips shows the letters in either case, on the last of
            // several lines too. Observed with UILabel on Mac Catalyst 27.0, pinned by
            // runStringLineTests.
            let end = (source.string as NSString).rangeOfCharacter(from: lineBreaks, options: [], range: NSRange(location: start, length: source.length - start)).location
            line = CTTypesetterCreateLine(typesetter, CFRange(location: start, length: (end == NSNotFound ? source.length : end) - start))
            (lineWidth, inkWidth, clipped) = (available, available, true)
        }
        lines.append(SetLine(line: line, range: range, width: lineWidth, inkWidth: inkWidth, height: CGFloat(room.height), over: over, baseline: CGFloat(room.ascent),
                             style: style, indent: indent, available: available ?? inkWidth, clipped: clipped))
        previousUsed = used
        used = top + CGFloat(room.height)
        start += range.length
        if cutHere || firstOnly { break }
    }
    if !truncated, !firstOnly, endsInBreak, let last = lines.last {
        let room = styledExtent(of: CFRange(location: text.length - 1, length: 1), in: text, last.style, place: .last, usesLeading: usesLeading)
        let over = spacing(after: last.style, before: last.style, startsParagraph: true)
        let bottom = used + over + CGFloat(room.height)
        if maxLines > 0 && lines.count >= maxLines || maxHeight.map({ bottom > $0 + 0.0001 }) == true {
            lines[lines.count - 1].width = last.inkWidth
            lines[lines.count - 1].height = CGFloat(styledExtent(of: last.range, in: text, last.style, place: isWhole ? .last : .cut, usesLeading: usesLeading).height)
            // QUIRK: a label whose number of lines leaves the empty line out has an ellipsis in its place, one too low for it
            // has none; observed with UILabel at two and three lines on Mac Catalyst 27.0, pinned by TextLayoutMetricsTests.
            let length = last.range.length - lineBreakLength(before: last.range.location + last.range.length, in: text.string as NSString)
            if isLabel, maxLines > 1, lines.count >= maxLines, last.style.truncates, length > 0 {
                let line = marked(CFRange(location: last.range.location, length: length), last.style.truncationType, width == nil ? nil : last.available)
                lines[lines.count - 1].line = line
                lines[lines.count - 1].width = CGFloat(CTLineGetTypographicBounds(line, nil, nil, nil))
                lines[lines.count - 1].inkWidth = lines[lines.count - 1].width
            }
        } else {
            lines.append(SetLine(line: CTLineCreateWithAttributedString(NSAttributedString()), range: CFRange(location: text.length, length: 0), width: 0,
                                 inkWidth: 0, height: CGFloat(room.height), over: over, baseline: CGFloat(room.ascent), style: last.style, indent: 0, available: 0))
        }
    }
    return (SetText(lines: lines), truncated)
}

private func attributed(_ string: String, _ attributes: [NSAttributedString.Key: Any]?) -> NSAttributedString {
    NSAttributedString(string: string, attributes: attributes)
}

/// Text with paragraphs in blocks or tables, which a layout manager without padding sets.
/// QUIRK: string drawing lays blocks and tables out but draws neither their borders nor their backgrounds, and a text with a
/// table is as wide as the room it is given, 10,000,000 points without one, but for cells of a width of their own; observed with `size()`, `boundingRect` and by
/// drawing on Mac Catalyst 27.0, pinned by runTextBlockLayoutTests.
/// QUIRK: with a height, lines outside of blocks that do not fit it are left out, and so is a block with a line that starts
/// under it, unless the block is the first of the text; pinned by the same.
private struct BlockText {
    private let storage: NSTextStorage
    private let manager = NSLayoutManager()
    private let container: NSTextContainer
    /// The characters shown.
    private let shown: NSRange
    /// The room they take, with the layers of the blocks.
    let size: CGSize

    /// Lays the text out in a width, 10,000,000 points for none, a height, and at most a number of lines (0 for any); nil for
    /// text with no paragraph in a block. A label wraps its lines whatever their line break mode says.
    init?(_ text: NSAttributedString, width: CGFloat?, height: CGFloat? = nil, lines: Int = 0, options: NSStringDrawingOptions = [], isLabel: Bool = false) {
        var hasBlocks = false
        text.enumerateAttribute(.paragraphStyle, in: NSRange(location: 0, length: text.length), options: []) { value, _, stop in
            guard let style = value as? NSParagraphStyle, !style.textBlocks.isEmpty else { return }
            hasBlocks = true
            stop.pointee = true
        }
        guard hasBlocks else { return nil }
        storage = NSTextStorage(attributedString: text)
        if isLabel {
            text.enumerateAttribute(.paragraphStyle, in: NSRange(location: 0, length: text.length), options: []) { [storage] value, range, _ in
                guard let style = (value as? NSParagraphStyle)?.mutableCopy() as? NSMutableParagraphStyle, style.lineBreakMode != .byCharWrapping else { return }
                style.lineBreakMode = .byWordWrapping
                storage.addAttribute(.paragraphStyle, value: style, range: range)
            }
        }
        let wide = width.flatMap { $0 > 0 ? $0 : nil } ?? 10_000_000, tall: CGFloat = 10_000_000
        var limit = height.flatMap { $0 > 0 && $0 < tall ? $0 : nil }, isCut = false
        if let bottom = limit, options.contains(.truncatesLastVisibleLine), Self.cutLastLine(of: storage, width: wide, bottom: bottom, usesLeading: options.contains(.usesFontLeading)) {
            // What is left is what is shown.
            limit = nil
            isCut = true
        }
        container = NSTextContainer(size: CGSize(width: wide, height: limit ?? tall))
        manager.usesFontLeading = options.contains(.usesFontLeading)
        // What does not fit goes to a second container, which is not shown.
        for each in limit == nil ? [container] : [container, NSTextContainer(size: CGSize(width: wide, height: tall))] {
            each.lineFragmentPadding = 0
            manager.addTextContainer(each)
        }
        storage.addLayoutManager(manager)
        (shown, size) = manager.blockText(in: container, bottom: limit ?? tall, lines: lines, isCut: isCut)
    }

    /// Whether a line is in a table whose row has more than one cell there.
    private static func isInSharedRow(_ line: NSRange, of storage: NSTextStorage, _ blocks: [NSTextBlock]) -> Bool {
        let cells = blocks.compactMap { $0 as? NSTextTableBlock }
        guard !cells.isEmpty else { return false }
        var isShared = false
        storage.enumerateAttribute(.paragraphStyle, in: NSRange(location: 0, length: storage.length), options: []) { value, _, stop in
            for other in (value as? NSParagraphStyle)?.textBlocks ?? [] {
                guard let other = other as? NSTextTableBlock else { continue }
                if cells.contains(where: { $0 !== other && $0.table === other.table && $0.startingRow < other.startingRow + other.rowSpan && other.startingRow < $0.startingRow + $0.rowSpan }) {
                    (isShared, stop.pointee) = (true, true)
                }
            }
        }
        return isShared
    }

    /// Cuts a text whose last line that starts over the end of a height is in a block, or in a cell that is alone in its row:
    /// that line ends in an ellipsis and takes the place of all that follows; false where nothing is to be cut there.
    ///
    /// QUIRK: the line may be drawn in part only, and has no ellipsis where its paragraph ends with it, whatever follows.
    /// Observed by drawing on Mac Catalyst 27.0, pinned by runBlockTruncationTests. The system also sets the cut line, or those
    /// over it, apart by the block's padding, and at some heights a text whose block is not its first never returns from there;
    /// that is left out. So is a cell with others in its row: there the system lays what is left out over two cells again, with
    /// pieces of one line next to each other, for which no rule was found.
    private static func cutLastLine(of storage: NSTextStorage, width: CGFloat, bottom: CGFloat, usesLeading: Bool) -> Bool {
        let manager = NSLayoutManager(), container = NSTextContainer(size: CGSize(width: width, height: 10_000_000))
        container.lineFragmentPadding = 0
        manager.usesFontLeading = usesLeading
        manager.addTextContainer(container)
        storage.addLayoutManager(manager)
        defer { storage.removeLayoutManager(manager) }
        let lines = manager.lineRanges()
        guard let last = lines.last, last.bottom > bottom + 0.0001, let line = lines.last(where: { $0.top < bottom - 0.0001 }),
              let blocks = (storage.attribute(.paragraphStyle, at: line.range.location, effectiveRange: nil) as? NSParagraphStyle)?.textBlocks,
              !blocks.isEmpty, !isInSharedRow(line.range, of: storage, blocks) else { return false }
        let room = manager.lineFragmentRect(forGlyphAt: UInt(line.range.location), effectiveRange: nil).width
        let shown = storage.string as NSString
        guard NSMaxRange(line.range) < shown.length, NSMaxRange(line.range) < NSMaxRange(shown.paragraphRange(for: line.range)) else { return false }
        let spaces = CharacterSet.whitespacesAndNewlines
        var end = NSMaxRange(line.range), cut = NSAttributedString()
        repeat {
            while end > line.range.location, let scalar = Unicode.Scalar(shown.character(at: end - 1)), spaces.contains(scalar) { end -= 1 }
            let made = NSMutableAttributedString(attributedString: storage.attributedSubstring(from: NSRange(location: line.range.location, length: end - line.range.location)))
            made.append(NSAttributedString(string: "\u{2026}", attributes: storage.attributes(at: max(end - 1, line.range.location), effectiveRange: nil)))
            cut = made
            guard end > line.range.location, CTLineGetTypographicBounds(CTLineCreateWithAttributedString(textKitPrepared(cut)), nil, nil, nil) > Double(room) else { break }
            end = shown.rangeOfComposedCharacterSequence(at: end - 1).location
        } while true
        storage.replaceCharacters(in: NSRange(location: line.range.location, length: storage.length - line.range.location), with: cut)
        return true
    }

    /// Draws the text from a point, between two heights where they are given.
    func draw(at point: CGPoint, within heights: ClosedRange<CGFloat>? = nil) {
        guard let context = GraphicsContexts.current else { return }
        context.saveGState()
        if let heights { context.clip(to: CGRect(x: point.x - 10_000_000, y: heights.lowerBound, width: 20_000_000, height: heights.upperBound - heights.lowerBound)) }
        manager.drawGlyphs(forGlyphRange: shown, at: point)
        context.restoreGState()
    }
}

/// The rectangle a text without characters takes: no width, and the height of the line of a font.
/// QUIRK: an attributed string without characters is as high as a line of Helvetica at 12 points, 14, and measured
/// from its baseline it starts at -3; a plain one is as high as the font it is measured with: 47 from -8 for the
/// 40-point system font, 31 for Times New Roman at 28 points and 32.19 with its leading. By the letters' own bounds
/// it takes nothing. Observed with `size()`, `size(withAttributes:)` and `boundingRect` with seven sets of options in
/// four sizes on Mac Catalyst 27.0, pinned by TextLayoutMetricsTests.
private func emptyBounds(font: UIFont, options: NSStringDrawingOptions) -> CGRect {
    if options.contains(.usesDeviceMetrics) { return .zero }
    let line = placedLine(of: font, place: .last, usesLeading: options.contains(.usesFontLeading))
    return CGRect(x: 0, y: options.contains(.usesLineFragmentOrigin) ? 0 : CGFloat(-line.descent), width: 0, height: CGFloat(line.height))
}

/// The bounds of a line's letters themselves, from its origin with y growing upward; nothing for white space.
private func letterBounds(of line: CTLine) -> CGRect {
    let bounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
    return bounds.isNull || bounds.isInfinite || bounds.width <= 0 ? .zero : bounds
}

/// The bounds of the letters of a text's first line, where it is in the width it is aligned in.
///
/// QUIRK: without the line fragment origin option they are those of the first line, as long as its paragraph, from its baseline and with y
/// growing upward: 1.336 -0.324 132.663 12.559 for `Hello brown world` in Helvetica of 17 points. With it they start at 0 instead, and
/// a text of more than one line has its lines' bounds. Observed with `boundingRect` and the total bounds of a drawing for thirteen
/// texts in eight sizes on Mac Catalyst 27.0, pinned by runStringBoundsTests.
private func deviceBounds(_ text: NSAttributedString, width: CGFloat, options: NSStringDrawingOptions) -> CGRect {
    let style = paragraphStyle(of: text, at: 0)
    let isCut = style.lineBreakMode != .byWordWrapping && style.lineBreakMode != .byCharWrapping
    let limit: CGFloat? = isCut && width > 0 && width < .greatestFiniteMagnitude ? width : nil
    guard let line = setLines(text, width: limit, maxHeight: nil, truncatesLast: false, firstOnly: true).0.lines.first else { return .zero }
    var bounds = letterBounds(of: line.line)
    guard bounds.width > 0 else { return .zero }
    let flush = CGFloat(ParagraphDirection.flush(alignment: line.style.alignment.archiveName ?? .natural, resolvesNatural: false,
                                                 rightToLeft: runsRightToLeft(text, at: 0, style: line.style), width: Double(width), userRightToLeft: false))
    let room = max(width < .greatestFiniteMagnitude ? width - line.indent : 0, line.inkWidth)
    bounds.origin.x += line.indent + CGFloat(CTLineGetPenOffsetForFlush(line.line, flush, Double(room)))
    if options.contains(.usesLineFragmentOrigin) { bounds.origin.y = 0 }
    return bounds
}

/// The rectangle text takes in a size. Its origin does not follow the alignment, so the option that resolves
/// a natural alignment changes nothing here, as on the system (Mac Catalyst 27.0; runNaturalAlignmentDrawingTests).
/// QUIRK: lines that do not fit the height asked for are left out, but for the first, also without the option that puts
/// an ellipsis on the last: six pairs of letters that take three lines of 17 points are 17 high in a height of 20, and
/// a line break at the end adds no line there. Observed with `boundingRect` for fifteen texts in five fonts and
/// fifteen heights on Mac Catalyst 27.0, pinned by TextLayoutMetricsTests.
/// QUIRK: the rectangle is never wider than the width asked for, also where that is less than one letter needs; observed with
/// `boundingRect` for five texts in eight widths on Mac Catalyst 27.0, pinned by runStringBoundsTests.
private func measure(_ text: NSAttributedString, size: CGSize, options: NSStringDrawingOptions, context: NSStringDrawingContext?) -> CGRect {
    let multiline = options.contains(.usesLineFragmentOrigin)
    if text.length == 0 {
        let rect = emptyBounds(font: defaultFont, options: options)
        context?._compatRecordScaleFactor(1, totalBounds: rect)
        return rect
    }
    if multiline, let blocks = BlockText(text, width: size.width, height: options.contains(.truncatesLastVisibleLine) ? size.height : nil, options: options) {
        let rect = CGRect(origin: .zero, size: blocks.size)
        context?._compatRecordScaleFactor(1, totalBounds: rect)
        return rect
    }
    let width: CGFloat? = multiline && size.width > 0 && size.width < .greatestFiniteMagnitude ? size.width : nil
    let limit: CGFloat? = size.height > 0 && size.height < .greatestFiniteMagnitude ? size.height : nil
    let (set, _) = setLines(text, width: width, maxHeight: limit, truncatesLast: options.contains(.truncatesLastVisibleLine), usesLeading: options.contains(.usesFontLeading))
    var rect: CGRect
    if options.contains(.usesDeviceMetrics), !multiline || set.lines.count == 1 && set.lines[0].range.length >= text.length && lineBreakLength(before: text.length, in: text.string as NSString) == 0 {
        rect = deviceBounds(text, width: size.width, options: options)
    } else if multiline {
        rect = CGRect(x: 0, y: 0, width: min(set.width, width ?? set.width), height: set.height)
    } else {
        // QUIRK: without the line fragment origin option the rectangle sits below zero by the fall of its line, in whole
        // points, and is as wide as the text, or as the width asked for if that is smaller. Observed by measuring with the
        // system's UIKit on macOS (Darwin 27.0), Mac Catalyst; pinned in DrawingTests.
        // QUIRK: it is that of the first line alone, and nothing where that line holds a break and no more; observed for
        // 26 texts in five fonts on Mac Catalyst 27.0, pinned by TextLayoutMetricsTests.
        let first = setLines(text, width: nil, maxHeight: nil, truncatesLast: false, usesLeading: options.contains(.usesFontLeading), firstOnly: true).0
        let wide = size.width > 0 && size.width < first.width ? size.width : first.width
        if let line = first.lines.first, line.range.length > lineBreakLength(before: line.range.length, in: text.string as NSString) {
            rect = CGRect(x: 0, y: line.baseline - line.height, width: wide, height: line.height)
        } else {
            rect = .zero
        }
    }
    context?._compatRecordScaleFactor(1, totalBounds: rect)
    return rect
}

private func holdsTable(_ text: NSAttributedString) -> Bool {
    var found = false
    text.enumerateAttribute(.paragraphStyle, in: NSRange(location: 0, length: text.length), options: []) { value, _, stop in
        guard let style = value as? NSParagraphStyle, style.textBlocks.contains(where: { $0 is NSTextTableBlock }) else { return }
        found = true
        stop.pointee = true
    }
    return found
}

/// The size of a label's text laid out in a width and a height (nil for none) in at most a number of lines (0 for any),
/// with the last line that fits cut short as its paragraph style says.
/// QUIRK: without a width a label measures the cells of a table as paragraphs under each other; observed with
/// `intrinsicContentSize` on Mac Catalyst 27.0, pinned by runTextBlockLayoutTests.
func laidOutSize(of text: NSAttributedString, width: CGFloat?, height: CGFloat? = nil, lines: Int) -> CGSize {
    if width != nil || !holdsTable(text), let blocks = BlockText(text, width: width, height: height, lines: lines, isLabel: true) { return blocks.size }
    let set = setLines(text, width: width, maxHeight: height, truncatesLast: false, maxLines: lines, isLabel: true).0
    return CGSize(width: set.width, height: set.height)
}

/// How far the baseline of the last line of a label's text, laid out as `laidOutSize` does, is below the top of the text; nil
/// for text in blocks.
func laidOutLastBaseline(of text: NSAttributedString, width: CGFloat, height: CGFloat, lines: Int) -> CGFloat? {
    guard BlockText(text, width: width, height: height, lines: lines, isLabel: true) == nil else { return nil }
    let set = setLines(text, width: width, maxHeight: height, truncatesLast: false, maxLines: lines, isLabel: true).0
    return set.lines.last.map { set.height - $0.height + $0.baseline }
}

/// The baselines of the first and the last line of a label's text laid out as `laidOutSize` does; nil for text in blocks.
func laidOutBaselines(of text: NSAttributedString, width: CGFloat?, lines: Int) -> ViewBaselines? {
    if width != nil || !holdsTable(text), BlockText(text, width: width, height: nil, lines: lines, isLabel: true) != nil { return nil }
    let set = setLines(text, width: width, maxHeight: nil, truncatesLast: false, maxLines: lines, isLabel: true).0
    guard let first = set.lines.first, let last = set.lines.last else { return nil }
    return ViewBaselines(first: first.baseline, last: last.height - last.baseline)
}

/// Draws a label's text in a rectangle in at most a number of lines (0 for any), lines that do not fit its height left out.
func drawLaidOut(_ text: NSAttributedString, in rect: CGRect, lines: Int) {
    drawText(text, in: rect, wraps: true, options: [], context: nil, maxLines: lines, isLabel: true)
}

/// Whether a label's text is one run of letters that its style says runs left to right, with no more than a font and a color.
/// QUIRK: where the user's own direction is right to left a label has such a text at the left on one line, and any other text
/// at the right with a natural alignment; observed with UILabel on Mac Catalyst 27.0, pinned by runTurnedWritingDirectionTests.
private func isPlainLeftToRight(_ text: NSAttributedString) -> Bool {
    var range = NSRange()
    let attributes = text.attributes(at: 0, longestEffectiveRange: &range, in: NSRange(location: 0, length: text.length))
    guard range.length == text.length, (attributes[.paragraphStyle] as? NSParagraphStyle)?.baseWritingDirection == .leftToRight,
          Set(attributes.keys).isSubset(of: [.font, .foregroundColor, .paragraphStyle]) else { return false }
    return text.string.rangeOfCharacter(from: lineBreaks) == nil && !text.string.unicodeScalars.contains { ParagraphDirection.strength(of: $0) == .rightToLeft }
}

/// Draws text on one line with its top left at a point, as `draw(at:)` does. The framework's own views
/// call this and not the method, which a category of another library in the process may answer.
func drawOneLine(_ text: NSAttributedString, at point: CGPoint) {
    drawText(text, in: CGRect(origin: point, size: .zero), wraps: false, options: [], context: nil)
}

/// Draws text in the current context. With `onBaseline` the rectangle's top is the baseline of the first line, and only
/// that line is drawn.
private func drawText(_ text: NSAttributedString, in rect: CGRect, wraps: Bool, options: NSStringDrawingOptions, context: NSStringDrawingContext?,
                      maxLines: Int = 0, onBaseline: Bool = false, isLabel: Bool = false) {
    guard let ctx = GraphicsContexts.current, rect.width >= 0 else { return }
    // QUIRK: a width or a height of 0 is no limit for a drawing with the line fragment origin option, and without options nothing is
    // drawn in a rectangle with either. Observed by drawing five texts on Mac Catalyst 27.0, pinned by runStringBoundsTests.
    var wraps = wraps, heightLimit: CGFloat? = wraps ? rect.height : nil
    if wraps, !isLabel, rect.width == 0 || rect.height == 0 {
        guard options.contains(.usesLineFragmentOrigin) else { return }
        if rect.width == 0 { wraps = false }
        if rect.height == 0 { heightLimit = nil }
    }
    // The line fragment origin option leaves out what does not fit the height, and a drawing without it cuts that off.
    let leavesOut = isLabel || options.contains(.usesLineFragmentOrigin)
    if !onBaseline, let blocks = BlockText(text, width: wraps ? rect.width : nil, height: leavesOut ? rect.height : nil, lines: maxLines, options: options, isLabel: isLabel) {
        let cuts = wraps && !isLabel && (rect.height > 0 || !leavesOut)
        blocks.draw(at: rect.origin, within: cuts ? rect.minY...max(rect.maxY, rect.minY) : nil)
        context?._compatRecordScaleFactor(1, totalBounds: CGRect(origin: .zero, size: blocks.size))
        return
    }
    let truncatesLast = options.contains(.truncatesLastVisibleLine)
    // By its number: the option's name needs iOS 26, and this is built for earlier systems too.
    let resolvesNatural = options.contains(NSStringDrawingOptions(rawValue: 1 << 9))
    let (set, _) = setLines(text, width: wraps ? rect.width : nil, maxHeight: heightLimit, truncatesLast: truncatesLast,
                            maxLines: maxLines, usesLeading: options.contains(.usesFontLeading), firstOnly: onBaseline, isLabel: isLabel)
    // As `boundingRect` has it, the bounds of one line on a baseline start above it by its fall alone.
    let rectTop = onBaseline ? set.lines.first.map { $0.baseline - $0.height } ?? 0 : 0
    let userRightToLeft = NSParagraphStyle.defaultWritingDirection(forLanguage: nil) == .rightToLeft
        && !(isLabel && set.lines.count == 1 && set.lines[0].range.length == text.length && isPlainLeftToRight(text))
    var top = rect.minY - (onBaseline ? set.lines.first?.baseline ?? 0 : 0)
    ctx.saveGState()
    for (index, line) in set.lines.enumerated() {
        top += line.over
        // A natural alignment is at the left, and so is a justified paragraph's last line. With the
        // resolving option both follow the paragraph's writing direction instead: the one its style
        // gives, or else the one its first strongly directional character has.
        // QUIRK: without the line fragment origin option the one line is still aligned in the
        // rectangle's width, when it has one; observed by drawing into a bitmap with the system's UIKit
        // on Mac Catalyst 27.0, pinned by runNaturalAlignmentDrawingTests.
        // QUIRK: without the option it follows the user's own writing direction, whatever the style says of the paragraph's; the indents are always on the sides the paragraph's direction gives them. Observed by drawing
        // into a bitmap on Mac Catalyst 27.0 with the direction of the process turned and not, pinned by
        // runWritingDirectionTests.
        let rightToLeft = runsRightToLeft(text, at: line.range.location, style: line.style)
        let flush = CGFloat(ParagraphDirection.flush(
            alignment: line.style.alignment.archiveName ?? .natural, resolvesNatural: resolvesNatural, rightToLeft: rightToLeft, width: Double(rect.width),
            userRightToLeft: userRightToLeft))
        var drawn = line.line
        let endsParagraph = lineBreakLength(before: line.range.location + line.range.length, in: text.string as NSString) > 0
        if line.style.alignment == .justified, wraps, !endsParagraph, index < set.lines.count - 1,
           let justified = CTLineCreateJustifiedLine(line.line, 1, Double(line.available)) { drawn = justified }
        // QUIRK: without the line fragment origin option a line is cut off at the end of the rectangle's width, when it has one;
        // observed by drawing on Mac Catalyst 27.0, pinned by runStyledLineTests.
        // QUIRK: nor does a letter wider than the rectangle reach out of it; observed by drawing five texts in a width of 5 on Mac Catalyst
        // 27.0, pinned by runStringBoundsTests.
        let isTooWide = wraps && !isLabel && line.indent == 0 && line.inkWidth > rect.width && !line.style.truncates
        let isClipped = line.clipped || isTooWide || onBaseline && rect.width > 0 && line.inkWidth > rect.width
        let room = wraps ? line.available : max(rect.width, line.inkWidth)
        var offset = CGFloat(CTLineGetPenOffsetForFlush(drawn, flush, Double(room)))
        var x = rect.minX
        if wraps { x += rightToLeft ? rect.width - line.indent - room : line.indent }
        ctx.saveGState()
        if isClipped {
            // QUIRK: the line is seen from its left end however it is aligned, but in a text of more lines, where it reaches out
            // of its room on the sides its alignment leaves; observed by drawing on Mac Catalyst 27.0, pinned by
            // runStringLineTests.
            ctx.clip(to: CGRect(x: rect.minX, y: top, width: rect.width, height: line.height).insetBy(dx: 0, dy: onBaseline ? -10_000_000 : 0))
            offset = set.lines.count > 1 ? (room - CGFloat(CTLineGetTypographicBounds(drawn, nil, nil, nil))) * flush : 0
        }
        x += offset
        ctx.translateBy(x: x, y: top + line.baseline)
        ctx.scaleBy(x: 1, y: -1)
        ctx.textMatrix = .identity
        ctx.textPosition = .zero
        TextShadows.draw(drawn, in: ctx)
        ctx.restoreGState()
        top += line.height
    }
    ctx.restoreGState()
    guard let context else { return }
    let bounds = onBaseline && options.contains(.usesDeviceMetrics) ? deviceBounds(text, width: rect.width, options: options)
        : CGRect(x: 0, y: rectTop, width: wraps ? min(set.width, rect.width) : set.width, height: set.height)
    context._compatRecordScaleFactor(1, totalBounds: bounds)
}

// MARK: - NSString

@objc(UIStringDrawing) @implementation
extension NSString {
    /// The size of the text in one line.
    @objc(sizeWithAttributes:) func size(withAttributes attrs: [NSAttributedString.Key: Any]?) -> CGSize {
        // An empty string has no attributes of its own: it is as tall as a space with them, and has no width.
        let empty = length == 0
        let text = attributed(empty ? " " : self as String, attrs)
        if !empty, let blocks = BlockText(text, width: nil) { return blocks.size }
        let set = setLines(text, width: nil, maxHeight: nil, truncatesLast: false).0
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
        let wraps = options.contains(.usesLineFragmentOrigin)
        drawText(attributed(self as String, attributes), in: rect, wraps: wraps, options: options, context: context, onBaseline: !wraps)
    }

    /// The rectangle the text takes in a size.
    @objc(boundingRectWithSize:options:attributes:context:) func boundingRect(with size: CGSize, options: NSStringDrawingOptions,
                                                                             attributes: [NSAttributedString.Key: Any]?, context: NSStringDrawingContext?) -> CGRect {
        if length == 0, let font = attributes?[.font] as? UIFont {
            let rect = emptyBounds(font: font, options: options)
            context?._compatRecordScaleFactor(1, totalBounds: rect)
            return rect
        }
        return measure(attributed(self as String, attributes), size: size, options: options, context: context)
    }
}

// MARK: - NSAttributedString

@objc(UIStringDrawing) @implementation
extension NSAttributedString {
    /// The size in one line; without characters, that of an empty line of the default font (`emptyBounds`).
    @objc(size) func size() -> CGSize {
        if length == 0 { return emptyBounds(font: defaultFont, options: []).size }
        if let blocks = BlockText(self, width: nil) { return blocks.size }
        let set = setLines(self, width: nil, maxHeight: nil, truncatesLast: false).0
        return CGSize(width: set.width, height: set.height)
    }

    /// Draws one line with its top left at a point.
    @objc(drawAtPoint:) func draw(at point: CGPoint) {
        drawText(self, in: CGRect(origin: point, size: .zero), wraps: false, options: [], context: nil)
    }

    /// Draws wrapped lines in a rectangle.
    @objc(drawInRect:) func draw(in rect: CGRect) { drawText(self, in: rect, wraps: true, options: [], context: nil) }

    /// Draws with options: wrapped lines from the rectangle's top with `usesLineFragmentOrigin`, and without it the first
    /// line on a baseline at the rectangle's origin, as Apple's documentation of that option has it.
    @objc(drawWithRect:options:context:) func draw(with rect: CGRect, options: NSStringDrawingOptions, context: NSStringDrawingContext?) {
        let wraps = options.contains(.usesLineFragmentOrigin)
        drawText(self, in: rect, wraps: wraps, options: options, context: context, onBaseline: !wraps)
    }

    /// The rectangle the text takes in a size.
    @objc(boundingRectWithSize:options:context:) func boundingRect(with size: CGSize, options: NSStringDrawingOptions, context: NSStringDrawingContext?) -> CGRect {
        measure(self, size: size, options: options, context: context)
    }
}

/// The shadows and the offsets of drawn text: a line whose runs have none is drawn whole, and any other run by run, each with its own.
enum TextShadows {
    /// The attribute that holds a run's shadow.
    static let key = NSAttributedString.Key("NSShadow")
    /// The key the shadow travels under in text prepared for Core Text, which has no shadow attribute of its own.
    static let carried = NSAttributedString.Key("UIKitCompatShadow")

    /// The key for how far a run is raised over the baseline, which Core Text is not to move it by as well.
    static let raise = NSAttributedString.Key("UIKitCompatRaise")

    /// Draws a line at the context's text position.
    static func draw(_ line: CTLine, in context: CGContext) {
        let runs = CTLineGetGlyphRuns(line) as! [CTRun]
        guard runs.contains(where: { shadow(of: $0) != nil || raise(of: $0) != 0 }) else {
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
            let up = raise(of: run)
            (whole.tx, whole.ty) = (matrix.tx + matrix.c * up, matrix.ty + matrix.d * up)
            context.textMatrix = whole
            CTRunDraw(run, context, CFRange(location: 0, length: 0))
            context.restoreGState()
        }
    }

    private static func raise(of run: CTRun) -> CGFloat {
        let attributes = CTRunGetAttributes(run) as NSDictionary
        return CGFloat((attributes[raise.rawValue] as? NSNumber)?.doubleValue ?? 0) - TurnedText.drop(of: attributes)
    }

    private static func shadow(of run: CTRun) -> NSShadow? {
        (CTRunGetAttributes(run) as NSDictionary)[carried.rawValue] as? NSShadow
    }
}
