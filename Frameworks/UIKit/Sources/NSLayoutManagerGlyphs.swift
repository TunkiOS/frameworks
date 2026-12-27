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

/// What the glyph, temporary attribute and text block members keep for a layout manager.
final class LayoutManagerExtras {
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
    /// The default glyph of a unit of the text, and its property.
    @nonobjc final func defaultGlyph(at index: Int) -> GlyphEntry? {
        guard let storage = textStorage, index >= 0, index < storage.length else { return nil }
        let glyph = TextGlyphs.glyphs(of: storage, in: NSRange(location: index, length: 1))[0]
        let unit = (storage.string as NSString).character(at: index)
        var property = NSLayoutManager.GlyphProperty(rawValue: 0)
        var hidden = false
        if unit == 0x09 || unit == 0x0a || unit == 0x0d || unit == 0x2028 || unit == 0x2029 || unit == 0x0c {
            property = .controlCharacter
            hidden = true
        } else if unit == 0x20 || unit == 0xa0 {
            property = .elastic
        } else if UTF16.isTrailSurrogate(unit) {
            property = .null
        }
        var entry = GlyphEntry(glyph: glyph, character: index, property: property, notShown: hidden)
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

    /// The rectangles around the glyphs of the range on each of their lines in the container, in the order the text is read where a line has several (`selectionParts(forGlyphRange:in:)`): on lines before the last the selection runs to the container's right edge less the padding.
    @nonobjc final func enclosingRects(forGlyphRange glyphRange: NSRange, in container: NSTextContainer) -> [CGRect] {
        guard glyphRange.location != NSNotFound, glyphRange.length > 0 else { return [] }
        if layout().fragments.contains(where: { $0.hasRightToLeftText && NSIntersectionRange($0.range, glyphRange).length > 0 }) {
            return selectionParts(forGlyphRange: glyphRange, in: container).flatMap { line in
                (line.first?.rightToLeft == true ? line.reversed() : line).map(\.rect)
            }
        }
        var result: [CGRect] = []
        var glyph = glyphRange.location
        let end = min(NSMaxRange(glyphRange), Int(numberOfGlyphs))
        while glyph < end {
            var lineRange = NSRange()
            let rect = lineFragmentRect(forGlyphAt: UInt(glyph), effectiveRange: &lineRange)
            guard lineRange.length > 0, textContainer(forGlyphAt: UInt(glyph), effectiveRange: nil) === container else { break }
            let part = NSIntersectionRange(lineRange, glyphRange)
            let bounds = boundingRect(forGlyphRange: part, in: container)
            var box = CGRect(x: bounds.minX, y: rect.minY, width: bounds.width, height: rect.height)
            if NSMaxRange(glyphRange) > NSMaxRange(lineRange) || (NSMaxRange(part) == NSMaxRange(lineRange) && NSMaxRange(glyphRange) > NSMaxRange(lineRange) - 1 && lineEndsInBreak(lineRange)) {
                box.size.width = rect.maxX - container.lineFragmentPadding - box.minX
            }
            result.append(box)
            glyph = NSMaxRange(lineRange)
        }
        return result
    }

    /// Whether the line's last unit is a line break.
    @nonobjc final func lineEndsInBreak(_ lineRange: NSRange) -> Bool {
        guard let storage = textStorage, lineRange.length > 0, NSMaxRange(lineRange) <= storage.length else { return false }
        let unit = (storage.string as NSString).character(at: NSMaxRange(lineRange) - 1)
        return unit == 0x0a || unit == 0x0d || unit == 0x2028 || unit == 0x2029
    }
}
