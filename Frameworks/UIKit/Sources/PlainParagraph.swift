import Foundation
import CoreText
import UIKitPrivate

/// Whether a paragraph is as plain as TextKit 2 asks for, before it takes some of its measures the short way.
///
/// QUIRK: for such a paragraph on one line the system's TextKit 2 reaches past the last character with the font's box, and makes an
/// empty line after it by the font of its last letter; for any other, past the line's end and by the font of the break. Plain is one
/// run of attributes that only colour it, in letters of its own font, without indents, without heights for its lines and not running
/// right to left. Observed with `renderingSurfaceBounds` and `typographicBounds` for 90 paragraphs on Mac Catalyst 27.0, pinned by
/// runRenderingSurfaceTests.
enum PlainParagraph {
    private static let keys: Set<NSAttributedString.Key> = [
        .font, .paragraphStyle, NSAttributedString.Key("NSOriginalFont"), NSAttributedString.Key("NSColor"),
        NSAttributedString.Key("NSBackgroundColor"), NSAttributedString.Key("NSShadow"), NSAttributedString.Key("NSLanguage"),
    ]

    /// Whether the characters, which leave the line break out, are so.
    static func holds(_ text: NSAttributedString, _ range: NSRange) -> Bool {
        guard range.length > 0 else { return false }
        var run = NSRange()
        let attributes = text.attributes(at: range.location, longestEffectiveRange: &run, in: range)
        guard run == range else { return false }
        for (key, value) in attributes where !keys.contains(key) {
            guard key.rawValue == "NSKern", (value as? NSNumber)?.doubleValue == 0 else { return false }
        }
        if let style = attributes[.paragraphStyle] as? NSParagraphStyle {
            guard style.firstLineHeadIndent == 0, style.headIndent == 0, style.tailIndent == 0, style.minimumLineHeight == 0, style.maximumLineHeight == 0,
                  style.baseWritingDirection != .rightToLeft, style.textLists.isEmpty, style.textBlocks.isEmpty else { return false }
        }
        let string = (text.string as NSString).substring(with: range)
        for scalar in string.unicodeScalars {
            if scalar == "\t" || scalar == "\u{FFFC}" || scalar == "\u{200D}" { return false }
            switch scalar.properties.generalCategory {
            case .nonspacingMark, .enclosingMark, .spacingMark: return false
            default: break
            }
        }
        if string.unicodeScalars.contains(where: { ParagraphDirection.strength(of: $0) == .rightToLeft }) { return false }
        let units = Array(string.utf16)
        var glyphs = [CGGlyph](repeating: 0, count: units.count)
        return CTFontGetGlyphsForCharacters(coreTextFont(attributes[.font] as? UIFont), units, &glyphs, units.count)
    }

    /// The box of every glyph of the line's fonts from the baseline up, in a line's own coordinates, and how far along the line it has to reach.
    static func surface(of line: NSTextLineFragment, isAlone: Bool) -> CGRect? {
        let text = line.attributedString, string = text.string as NSString
        var range = line.characterRange
        while range.length > 0, TextNavigation.kind(of: string.character(at: NSMaxRange(range) - 1)) == .newline { range.length -= 1 }
        guard range.length > 0 else { return nil }
        let isPlain = isAlone && holds(text, range)
        let blanks = CharacterSet.whitespaces
        if isPlain, string.substring(with: range).unicodeScalars.allSatisfy(blanks.contains) { return nil }
        var box = CGRect.null
        var last: CGFloat = 0
        for run in CTLineGetGlyphRuns(line.line) as? [CTRun] ?? [] {
            let indices = CTRunGetStringRange(run), count = CTRunGetGlyphCount(run)
            let at = range.location + indices.location
            guard count > 0, at < NSMaxRange(range) else { continue }
            let attributes = CTRunGetAttributes(run) as? [String: Any] ?? [:]
            let isAttachment = string.character(at: at) == 0xFFFC
            let font: CTFont
            if !isAttachment, let own = attributes[kCTFontAttributeName as String], CFGetTypeID(own as CFTypeRef) == CTFontGetTypeID() { font = own as! CTFont }
            else { font = coreTextFont(text.attribute(.font, at: at, effectiveRange: nil) as? UIFont) }
            // A font that stands in for the text's own reaches up and down at least as far as that.
            let own = CTFontGetBoundingBox(coreTextFont(text.attribute(.font, at: at, effectiveRange: nil) as? UIFont))
            var reach = CTFontGetBoundingBox(font)
            (reach.origin.y, reach.size.height) = (min(reach.minY, own.minY), max(reach.maxY, own.maxY) - min(reach.minY, own.minY))
            box = box.union(reach)
            guard isPlain else { continue }
            var places = [CGPoint](repeating: .zero, count: count), from = [CFIndex](repeating: 0, count: count)
            CTRunGetPositions(run, CFRange(), &places)
            CTRunGetStringIndices(run, CFRange(), &from)
            for (place, index) in zip(places, from) where range.location + index < NSMaxRange(range) {
                let unit = UnicodeScalar(string.character(at: range.location + index))
                if unit.map({ !blanks.contains($0) }) ?? true { last = max(last, place.x) }
            }
        }
        guard !box.isNull else { return nil }
        let end = isPlain ? last : line.typographicBounds.width
        let baseline = line.typographicBounds.minY + line.glyphOrigin.y
        return CGRect(x: line.typographicBounds.minX + box.minX, y: baseline - box.maxY, width: end + box.width, height: box.height)
    }
}
