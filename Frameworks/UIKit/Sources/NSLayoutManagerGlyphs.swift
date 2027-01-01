import Foundation
import CoreText

// The glyph-by-glyph side of the layout manager. Glyphs follow the text one
// for each UTF-16 unit (see NSLayoutManager.swift) until a program inserts,
// deletes or sets glyphs: from then on the layout manager keeps a list of
// its own, dropped again when the text changes or the glyphs are
// invalidated. What a typesetter records (containers, rectangles and
// locations) overrides the layout made here until layout is dropped.
// Defaults were read from AppKit's layout manager (macOS 27.0.1) and are
// not yet checked on Mac Catalyst.

/// A glyph of the list a program changed.
struct GlyphEntry {
    var glyph: CGGlyph
    var character: Int
    var property: NSLayoutManager.GlyphProperty
    var notShown: Bool
    var drawsOutside = false
    var attachmentSize: CGSize?
    var flags: [Int: Int] = [:]
    var bidiLevel: UInt8 = 0
}

/// A line's rectangles a typesetter recorded.
struct RecordedLine {
    var range: NSRange
    var rect: CGRect
    var used: CGRect
}

/// The glyphs of a line, as they are shown.
struct ShownGlyphs {
    struct Glyph {
        var glyph: CGGlyph
        var run: Int
        var rightToLeft: Bool
    }
    var range: NSRange
    var glyphs: [Int: Glyph] = [:]
    /// The fonts of the line's runs.
    var fonts: [Int: CTFont] = [:]
}

/// The characters that end a line.
private let lineEnds: Set<unichar> = [0x0A, 0x0C, 0x0D, 0x2028, 0x2029]

/// What the glyph, temporary attribute and text block members keep for a layout manager.
final class LayoutManagerExtras {
    /// The glyphs of the line asked about last.
    var shown: ShownGlyphs?
    /// The text laid out, unit by unit, once a glyph is asked about.
    var units: [unichar]?
    /// The paragraphs with text that runs right to left, or of a script whose letters change with those next to them, in order.
    var complexParagraphs: [NSRange]?
    /// What the glyphs of whole lines draw, by the line's first character, and how far over or under its line any of them may.
    var lineInk: [Int: CGRect] = [:]
    var inkReach: CGFloat?

    /// Forgets where the glyphs draw: one was changed or moved.
    func forgetInk() { (lineInk, inkReach) = ([:], nil) }

    /// Forgets what was found out about the text and its glyphs.
    private func forgetText() {
        (shown, units, complexParagraphs) = (nil, nil, nil)
        forgetInk()
    }

    /// Whether a character is of text that runs right to left, or of the scripts of South and Southeast Asia.
    static func isComplex(_ scalar: Unicode.Scalar) -> Bool {
        switch scalar.value {
        case 0x0590...0x109F, 0x1780...0x18AF, 0x200F, 0xFB1D...0xFDFF, 0xFE70...0xFEFE, 0x10800...0x11FFF, 0x1E800...0x1EFFF: return true
        default: return false
        }
    }

    /// The glyphs once a program changed them; nil while they follow the text.
    var stream: [GlyphEntry]?
    /// Per-glyph settings made while the glyphs follow the text.
    var notShown: [Int: Bool] = [:]
    var drawsOutside: [Int: Bool] = [:]
    var attachmentSizes: [Int: CGSize] = [:]
    var flags: [Int: [Int: Int]] = [:]
    /// The temporary attributes, over a string as long as the text.
    let temporary = NSMutableAttributedString()
    /// What a typesetter recorded.
    var containers: [(range: NSRange, container: NSTextContainer)] = []
    var lines: [RecordedLine] = []
    var extraLine: (rect: CGRect, used: CGRect, container: NSTextContainer)?
    var locations: [Int: CGPoint] = [:]
    /// The text block rectangles, by block.
    var blockLayout: [(block: ObjectIdentifier, range: NSRange, rect: CGRect)] = []
    var blockBounds: [(block: ObjectIdentifier, range: NSRange, rect: CGRect)] = []
    /// The buffer the rectangle arrays are handed out in.
    var rects: UnsafeMutablePointer<CGRect>?
    var rectCapacity = 0
    var limitsSuspicious = false
    /// Whether the glyphs are to be made again at the next drop of layout.
    var regenerate = false
    /// Called when layout is dropped, for the TextKit 2 layout manager kept over this one.
    var onDrop: (() -> Void)?

    deinit { rects?.deallocate() }

    /// Layout was dropped: what a typesetter recorded goes with it.
    func layoutDropped() {
        forgetText()
        containers = []
        lines = []
        extraLine = nil
        locations = [:]
        if regenerate { stream = nil; regenerate = false }
        onDrop?()
    }

    /// The text changed: the glyphs follow it again, and the temporary attributes move with it.
    func textEdited(range: NSRange, changeInLength delta: Int) {
        stream = nil
        forgetText()
        notShown = [:]
        drawsOutside = [:]
        attachmentSizes = [:]
        flags = [:]
        let oldLength = range.length - delta
        let replaced = NSRange(location: range.location, length: max(oldLength, 0))
        if NSMaxRange(replaced) <= temporary.length {
            temporary.replaceCharacters(in: replaced, with: String(repeating: " ", count: range.length))
            if range.length > 0 { temporary.setAttributes(nil, range: range) }
        }
    }

    /// The temporary attribute store, as long as the text.
    func temporaryAttributes(length: Int) -> NSMutableAttributedString {
        if temporary.length < length {
            temporary.append(NSAttributedString(string: String(repeating: " ", count: length - temporary.length)))
        } else if temporary.length > length {
            temporary.deleteCharacters(in: NSRange(location: length, length: temporary.length - length))
        }
        return temporary
    }

    /// A buffer of the rectangles that stays valid until the next call.
    func handOut(_ list: [CGRect]) -> UnsafeMutablePointer<CGRect>? {
        guard !list.isEmpty else { return nil }
        if rectCapacity < list.count {
            rects?.deallocate()
            rects = UnsafeMutablePointer<CGRect>.allocate(capacity: list.count)
            rectCapacity = list.count
        }
        for (i, rect) in list.enumerated() { rects![i] = rect }
        return rects
    }
}

extension NSLayoutManager {
    /// The glyphs of the line a character is on, by the characters they are the first of, and those after another in the same glyph
    /// or in a sequence of letter and marks.
    @nonobjc private final func shownGlyphs(at index: Int) -> ShownGlyphs? {
        if let kept = extras.shown, NSLocationInRange(index, kept.range) { return kept }
        guard let f = fragment(at: index) else { return nil }
        var made = ShownGlyphs(range: f.range)
        for (number, run) in (CTLineGetGlyphRuns(f.line) as! [CTRun]).enumerated() {
            let count = CTRunGetGlyphCount(run), all = CFRange(location: 0, length: 0)
            guard count > 0 else { continue }
            var glyphs = [CGGlyph](repeating: 0, count: count), indices = [CFIndex](repeating: 0, count: count)
            CTRunGetGlyphs(run, all, &glyphs)
            CTRunGetStringIndices(run, all, &indices)
            let attributes = CTRunGetAttributes(run) as NSDictionary
            if let font = attributes[kCTFontAttributeName] { made.fonts[number] = (font as! CTFont) }
            let turned = CTRunGetStatus(run).contains(.rightToLeft)
            for (glyph, place) in zip(glyphs, indices) where made.glyphs[place] == nil { made.glyphs[place] = ShownGlyphs.Glyph(glyph: glyph, run: number, rightToLeft: turned) }
        }
        extras.shown = made
        return made
    }

    /// The units of the text.
    @nonobjc private final var textUnits: [unichar] {
        if let units = extras.units { return units }
        guard let string = textStorage?.string as NSString? else { return [] }
        var units = [unichar](repeating: 0, count: string.length)
        string.getCharacters(&units, range: NSRange(location: 0, length: units.count))
        extras.units = units
        return units
    }

    /// The paragraphs with text that runs right to left, or of a script whose letters change with those next to them.
    @nonobjc private final var complexParagraphs: [NSRange] {
        if let known = extras.complexParagraphs { return known }
        let units = textUnits
        var found: [NSRange] = [], at = 0
        var string: NSString?
        while at < units.count {
            let unit = units[at]
            // Only a character over the first scripts can be one.
            guard unit >= 0x0590 else { at += 1; continue }
            let isPair = UTF16.isLeadSurrogate(unit) && at + 1 < units.count && UTF16.isTrailSurrogate(units[at + 1])
            let scalar = isPair ? Unicode.Scalar(0x10000 + (UInt32(unit) - 0xD800) << 10 + UInt32(units[at + 1]) - 0xDC00) : Unicode.Scalar(unit)
            guard let scalar, LayoutManagerExtras.isComplex(scalar) else { at += isPair ? 2 : 1; continue }
            let text = string ?? units.withUnsafeBufferPointer { NSString(characters: $0.baseAddress!, length: $0.count) }
            string = text
            found.append(text.paragraphRange(for: NSRange(location: at, length: 0)))
            at = NSMaxRange(found[found.count - 1])
        }
        extras.complexParagraphs = found
        return found
    }

    /// Whether a character is in one of those.
    @nonobjc private final func isInComplexParagraph(_ index: Int) -> Bool {
        let all = complexParagraphs
        var (low, high) = (0, all.count)
        while low < high {
            let middle = (low + high) / 2
            if NSMaxRange(all[middle]) <= index { low = middle + 1 } else { high = middle }
        }
        return low < all.count && NSLocationInRange(index, all[low])
    }

    /// How far over or under its line a glyph may draw: no less than any of them does, and 0 where none draws outside.
    @nonobjc final var inkReach: CGFloat {
        if let known = extras.inkReach { return known }
        var reach: CGFloat = 0
        if extras.drawsOutside.values.contains(true) {
            reach = .greatestFiniteMagnitude
        } else if !complexParagraphs.isEmpty {
            let l = layout()
            var boxes: [CTFont: CGFloat] = [:]
            for f in l.fragments where isInComplexParagraph(f.range.location) {
                for run in CTLineGetGlyphRuns(f.line) as! [CTRun] {
                    let attributes = CTRunGetAttributes(run) as NSDictionary
                    guard let value = attributes[kCTFontAttributeName] else { continue }
                    let font = value as! CTFont
                    let size = boxes[font] ?? { let box = CTFontGetBoundingBox(font); return max(abs(box.minY), abs(box.maxY)) }()
                    boxes[font] = size
                    reach = max(reach, size + abs(TurnedText.drop(of: attributes)))
                }
            }
            var raise: CGFloat = 0
            if let storage = textStorage {
                storage.enumerateAttribute(TextKeys.baselineOffset, in: NSRange(location: 0, length: storage.length), options: []) { value, _, _ in
                    raise = max(raise, CGFloat(abs((value as? NSNumber)?.doubleValue ?? 0)))
                }
            }
            reach += raise + (l.attachments.bounds.values.map { abs($0.minY) }.max() ?? 0)
            // Where a program put the lines or the glyphs, they can be anywhere.
            if !extras.locations.isEmpty || !extras.lines.isEmpty { reach = .greatestFiniteMagnitude }
        }
        extras.inkReach = reach
        return reach
    }

    /// What the glyphs of a range that are said to draw outside of their line take, null where none is.
    @nonobjc final func inkBounds(ofGlyphsIn range: NSRange) -> CGRect {
        guard inkReach > 0 else { return .null }
        var result = CGRect.null
        let count = textUnits.count
        for f in layout().fragments where NSIntersectionRange(f.range, range).length > 0 {
            guard isInComplexParagraph(f.range.location) || extras.drawsOutside.contains(where: { $0.value && NSLocationInRange($0.key, f.range) }) else { continue }
            let part = NSIntersectionRange(f.range, range), isWhole = part.length == f.range.length
            if isWhole, let known = extras.lineInk[f.range.location] { result = result.union(known); continue }
            var ink = CGRect.null
            for index in part.location..<min(NSMaxRange(part), count) {
                guard let entry = defaultGlyph(at: index), entry.drawsOutside, !entry.notShown, let box = inkBounds(ofGlyphAt: index) else { continue }
                ink = ink.union(box)
            }
            if isWhole { extras.lineInk[f.range.location] = ink }
            result = result.union(ink)
        }
        return result
    }

    /// The font box of a glyph on its line, nil for one that is not shown.
    @nonobjc final func inkBounds(ofGlyphAt index: Int) -> CGRect? {
        guard let shown = shownGlyphs(at: index), let glyph = shown.glyphs[index], let font = shown.fonts[glyph.run], defaultGlyph(at: index)?.notShown == false else { return nil }
        let line = lineFragmentRect(forGlyphAt: UInt(index), effectiveRange: nil), place = location(forGlyphAt: UInt(index)), box = CTFontGetBoundingBox(font)
        return CGRect(x: line.minX + place.x + box.minX, y: line.minY + place.y - box.maxY, width: box.width, height: box.height)
    }

    /// The glyphs that follow one another with nothing but their widths between them, from one of them.
    /// QUIRK: a control character, a character that is part of the glyph before it, one that runs right to left and one of the scripts
    /// whose letters change with those next to them is alone, and so are the spaces at the end of a line with text that runs right to
    /// left; a font that stands in for another ends them too. Observed on Mac Catalyst 27.0, pinned by runGlyphQuestionTests.
    @nonobjc final func nominalRange(at index: Int, in line: NSRange) -> NSRange {
        guard let text = textStorage?.string as NSString?, index < text.length else { return NSRange(location: index, length: 0) }
        let ink = fragment(at: index).map { $0.hasRightToLeftText ? $0.inkEnd : Int.max } ?? Int.max
        func font(_ at: Int) -> CTFont? {
            guard let shown = shownGlyphs(at: at), let glyph = shown.glyphs[at], !glyph.rightToLeft, glyphEntry(at: at)?.notShown == false else { return nil }
            guard !isInComplexParagraph(at) || !LayoutManagerExtras.isComplex(Unicode.Scalar(text.character(at: at)) ?? " ") else { return nil }
            return shown.fonts[glyph.run]
        }
        guard let own = font(index) else { return NSRange(location: index, length: 1) }
        func goesOn(_ at: Int) -> Bool { (at >= ink) == (index >= ink) && font(at).map { CFEqual($0, own) } ?? false }
        var (start, end) = (index, index + 1)
        while start > line.location, goesOn(start - 1) { start -= 1 }
        while end < NSMaxRange(line), goesOn(end) { end += 1 }
        return NSRange(location: start, length: end - start)
    }

    /// A range that takes in all of the glyphs, and letters with their marks, it has a part of.
    @nonobjc final func wholeGlyphs(_ range: NSRange) -> NSRange {
        guard extras.stream == nil, let count = textStorage?.length, range.length > 0, range.location < count, NSMaxRange(range) <= count else { return range }
        func isPart(_ index: Int) -> Bool { defaultGlyph(at: index)?.property == .null }
        var (start, end) = (range.location, NSMaxRange(range))
        while start > 0, isPart(start) { start -= 1 }
        while end < count, isPart(end) { end += 1 }
        return NSRange(location: start, length: end - start)
    }

    /// The default glyph of a unit of the text, and its property.
    /// QUIRK: a control character's glyph is 65535. Where several characters make one glyph the first has it, and the others are
    /// null characters that are not shown. All the glyphs of a paragraph with text that runs right to left, or of a script whose letters
    /// change with those next to them, but its line break, are said to draw outside of their line. Observed on Mac Catalyst
    /// 27.0, pinned by runGlyphQuestionTests.
    @nonobjc final func defaultGlyph(at index: Int) -> GlyphEntry? {
        guard let storage = textStorage, index >= 0, index < storage.length, index < textUnits.count else { return nil }
        let unit = textUnits[index], shown = shownGlyphs(at: index)
        var entry = GlyphEntry(glyph: 0, character: index, property: [], notShown: false)
        entry.drawsOutside = shown != nil && !lineEnds.contains(unit) && isInComplexParagraph(index)
        if unit == 0x09 || lineEnds.contains(unit) {
            (entry.glyph, entry.property, entry.notShown) = (CGGlyph.max, .controlCharacter, true)
        } else if unit == 0xFFFC || shown == nil {
            entry.glyph = TextGlyphs.glyphs(of: storage, in: NSRange(location: index, length: 1))[0]
            if UTF16.isTrailSurrogate(unit) { entry.property = .null }
        } else if let glyph = shown?.glyphs[index]?.glyph {
            entry.glyph = glyph
        } else {
            (entry.property, entry.notShown) = (.null, true)
        }
        if unit == 0x20 || unit == 0xA0 { entry.property = .elastic }
        if let set = extras.notShown[index] { entry.notShown = set }
        if let set = extras.drawsOutside[index] { entry.drawsOutside = set }
        entry.attachmentSize = extras.attachmentSizes[index]
        entry.flags = extras.flags[index] ?? [:]
        return entry
    }

    /// The glyph at the index, from the program's list or the text.
    @nonobjc final func glyphEntry(at index: Int) -> GlyphEntry? {
        if let stream = extras.stream { return stream.indices.contains(index) ? stream[index] : nil }
        return defaultGlyph(at: index)
    }

    /// The program's list, made from the text the first time a glyph is changed.
    @nonobjc final func materializedGlyphs() -> [GlyphEntry] {
        if let stream = extras.stream { return stream }
        let count = textStorage?.length ?? 0
        let made = (0..<count).compactMap { defaultGlyph(at: $0) }
        extras.stream = made
        return made
    }

    /// Changes a glyph, in the list or in the settings kept beside the text.
    @nonobjc final func changeGlyph(at index: Int, _ change: (inout GlyphEntry) -> Void) {
        extras.forgetInk()
        if extras.stream != nil {
            guard extras.stream!.indices.contains(index) else { return }
            change(&extras.stream![index])
            return
        }
        guard var entry = defaultGlyph(at: index) else { return }
        change(&entry)
        extras.notShown[index] = entry.notShown
        extras.drawsOutside[index] = entry.drawsOutside
        extras.attachmentSizes[index] = entry.attachmentSize
        extras.flags[index] = entry.flags
    }

    /// The rectangles around the glyphs of the range in the container, in the order the text is read where a line has several
    /// (`selectionParts(forGlyphRange:in:)`): on lines before the last the selection runs to the container's right edge less the padding.
    /// QUIRK: lines one under the other that are as wide have one rectangle, but for the first and the last with text that runs both
    /// ways, and a range without glyphs has one without a width where the insertion point is. Observed on Mac Catalyst 27.0, pinned by
    /// runGlyphQuestionTests.
    @nonobjc final func enclosingRects(forGlyphRange glyphRange: NSRange, in container: NSTextContainer) -> [CGRect] {
        guard glyphRange.location != NSNotFound else { return [] }
        guard glyphRange.length > 0 else { return emptyBounds(at: glyphRange.location, in: container).map { [$0] } ?? [] }
        let lines = selectionParts(forGlyphRange: glyphRange, in: container)
        var result: [(rect: CGRect, joins: Bool)] = []
        let mine = NSIntersectionRange(glyphRange, self.glyphRange(for: container))
        for (number, line) in lines.enumerated() {
            let character = number == 0 ? mine.location : NSMaxRange(mine) - 1
            let runsBothWays = (number == 0 || number == lines.count - 1) && fragment(at: character).map { f in
                f.hasRightToLeftText && f.ends?.values.contains { !$0.rightToLeft } == true
            } ?? false
            for part in line.first?.rightToLeft == true ? line.reversed() : line {
                let joins = line.count == 1 && !runsBothWays
                if joins, let last = result.last, last.joins, last.rect.minX == part.rect.minX, last.rect.width == part.rect.width, abs(last.rect.maxY - part.rect.minY) < 0.001 {
                    result[result.count - 1].rect.size.height = part.rect.maxY - last.rect.minY
                } else {
                    result.append((part.rect, joins))
                }
            }
        }
        return result.map(\.rect)
    }

    /// Where the insertion point before a glyph is, as high as its line and without a width; nil where it is not in the container.
    @nonobjc final func emptyBounds(at index: Int, in container: NSTextContainer) -> CGRect? {
        let count = textStorage?.length ?? 0
        if index >= count, extraLineFragmentRect.height > 0 {
            return extraLineFragmentTextContainer === container ? CGRect(x: extraLineFragmentRect.minX + container.lineFragmentPadding, y: extraLineFragmentRect.minY, width: 0, height: extraLineFragmentRect.height) : nil
        }
        let at = min(index, count - 1)
        guard at >= 0, textContainer(forGlyphAt: UInt(at), effectiveRange: nil) === container, let place = insertionLine(at: at, after: index >= count) else { return nil }
        return CGRect(x: place.x, y: place.line.minY, width: 0, height: place.line.height)
    }

    /// Whether the line's last unit is a line break.
    @nonobjc final func lineEndsInBreak(_ lineRange: NSRange) -> Bool {
        guard let storage = textStorage, lineRange.length > 0, NSMaxRange(lineRange) <= storage.length else { return false }
        let unit = (storage.string as NSString).character(at: NSMaxRange(lineRange) - 1)
        return unit == 0x0a || unit == 0x0d || unit == 0x2028 || unit == 0x2029
    }
}
