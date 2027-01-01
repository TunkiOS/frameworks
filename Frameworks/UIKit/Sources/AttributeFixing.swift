import CoreText
import Foundation
import UIKitPrivate

// What `fixAttributes(in:)` does to attributed text, and what a text storage does to its own after every editing: it gives each
// character a font that has it, each paragraph one style, and takes attachments off the
// characters that can't show one.
//
// QUIRK: none of the details here are documented. They were observed with `fixAttributes(in:)` and by reading the attributes of text storages
// back, for some hundred texts of letters of a dozen scripts, symbols and emoji in nine fonts on Mac Catalyst 27.0, and are pinned by
// runFixedAttributeTests.

extension NSAttributedString.Key {
    /// The font a character had before another that has the character took its place.
    static let firstFont = NSAttributedString.Key("NSOriginalFont")
}

/// The font that says how high a character's line is: the one it was given, if another stands in for it.
func lineFont(_ attributes: [NSAttributedString.Key: Any]) -> UIFont? { attributes[.firstFont] as? UIFont ?? attributes[.font] as? UIFont }

/// Calls with the parts of a text whose lines go by one font, nil for the characters that name none.
func enumerateLineFonts(of text: NSAttributedString, in range: NSRange, _ body: (UIFont?, NSRange) -> Void) {
    text.enumerateAttribute(.font, in: range, options: []) { font, part, _ in
        text.enumerateAttribute(.firstFont, in: part, options: []) { first, part, _ in body(first as? UIFont ?? font as? UIFont, part) }
    }
}

/// The steps of fixing the attributes of a text. Each gives back the characters it changed.
struct AttributeFixing {
    let text: NSMutableAttributedString

    /// The fonts given in place of others.
    private struct Substitute {
        var range: NSRange
        var font: UIFont
        /// The font it is in place of.
        var first: UIFont
        /// Whether that font is the program's, and not the one for text that names none.
        var isNamed: Bool
    }

    /// Gives the characters a font lacks another that has them, and those without a font Helvetica 12.
    ///
    /// QUIRK: the font found for a character goes on over those after it that their own font lacks, if it has them too, and also over those that name no
    /// font, whatever Helvetica has: in `a漢b` without a font, `b` is in the Han letters' font.
    /// - Parameter keepsFirst: whether the font replaced is kept under `NSOriginalFont`. Text without a font gets that too.
    func fixFonts(in range: NSRange, keepsFirst: Bool) -> NSRange? {
        guard range.length > 0, let fallback = UIFont(name: "Helvetica", size: 12) else { return nil }
        let string = text.string as NSString
        var substitutes: [Substitute] = [], plain: [NSRange] = []
        text.enumerateAttribute(.font, in: string.rangeOfComposedCharacterSequences(for: range), options: []) { value, run, _ in
            let named = value as? UIFont, font = named ?? fallback
            if named == nil { plain.append(run) }
            var units = [unichar](repeating: 0, count: run.length)
            string.getCharacters(&units, range: run)
            let goesOn = substitutes.last.map { NSMaxRange($0.range) == run.location } ?? false
            // Most text is in a font that has all of it.
            if !(named == nil && goesOn), FontCoverage.hasAll(units, in: font.coreTextFont) { return }
            var index = run.location
            while index < NSMaxRange(run) {
                let piece = Self.piece(at: index, of: string, end: NSMaxRange(run))
                index = NSMaxRange(piece)
                let letters = string.substring(with: piece), its = Array(letters.utf16)
                let before = substitutes.last.flatMap { NSMaxRange($0.range) == piece.location ? $0 : nil }
                let asksForPicture = its.count > 1 && its.contains(0xFE0F) && letters.unicodeScalars.first?.properties.isEmoji == true
                if let before, !asksForPicture, !its.contains(0xFE0E), before.font.fontName != "LastResort",
                   named == nil || before.isNamed && Self.areAlike(before.first, font), FontCoverage.has(its, in: before.font.coreTextFont),
                   named == nil || !FontCoverage.has(its, in: font.coreTextFont) {
                    substitutes[substitutes.count - 1].range.length += piece.length
                    substitutes[substitutes.count - 1].first = font
                    continue
                }
                if !asksForPicture, FontCoverage.has(its, in: font.coreTextFont) { continue }
                let other = CTFontCreateForString(font.coreTextFont, letters as CFString, CFRange(location: 0, length: its.count))
                guard CTFontCopyPostScriptName(other) as String != CTFontCopyPostScriptName(font.coreTextFont) as String else { continue }
                substitutes.append(Substitute(range: piece, font: UIFont.bridged(other), first: font, isNamed: named != nil))
            }
        }
        var changed: NSRange?
        func set(_ key: NSAttributedString.Key, _ value: UIFont, _ range: NSRange) {
            text.addAttribute(key, value: value, range: range)
            changed = changed.map { NSUnionRange($0, range) } ?? range
        }
        for range in plain {
            set(.font, fallback, range)
            if keepsFirst { set(.firstFont, fallback, range) }
        }
        for substitute in substitutes {
            set(.font, substitute.font, substitute.range)
            if keepsFirst { set(.firstFont, substitute.first, substitute.range) }
        }
        return changed
    }

    /// The characters that take a font together: a composed character, without a skin tone that follows something that has none.
    private static func piece(at index: Int, of string: NSString, end: Int) -> NSRange {
        let whole = string.rangeOfComposedCharacterSequence(at: index)
        var piece = NSRange(location: index, length: min(NSMaxRange(whole), end) - index)
        if piece.length > 2 {
            let scalars = Array(string.substring(with: piece).unicodeScalars)
            if scalars.count > 1, scalars[scalars.count - 1].properties.isEmojiModifier, !scalars[scalars.count - 2].properties.isEmoji { piece.length -= 2 }
        }
        return piece
    }

    /// Whether what stands in for one font does for the other: they have one size and weight.
    private static func areAlike(_ one: UIFont, _ other: UIFont) -> Bool {
        func weight(_ font: UIFont) -> Double { ((CTFontCopyTraits(font.coreTextFont) as NSDictionary)[kCTFontWeightTrait] as? NSNumber)?.doubleValue ?? 0 }
        return one === other || one.pointSize == other.pointSize && abs(weight(one) - weight(other)) < 0.01
    }

    /// Gives every paragraph one style: where it changes inside of a paragraph, at the range or its end, the rest of the paragraph takes the style before.
    ///
    /// QUIRK: an empty range counts too, such as the place where a deletion joined two paragraphs, and what is before the range stays as it is: in a
    /// paragraph with three styles a range in the second takes the third off alone. Observed with every range of a text of nine characters
    /// and with deletions on Mac Catalyst 27.0, pinned by runJoinedParagraphTests.
    func fixParagraphStyles(in range: NSRange) -> NSRange? {
        let string = text.string as NSString
        var changed: NSRange?
        var start = max(range.location - 1, 0)
        while start < string.length, start <= NSMaxRange(range) {
            let end = NSMaxRange(string.paragraphRange(for: NSRange(location: start, length: 0)))
            var style: NSParagraphStyle?, others: [NSRange] = []
            text.enumerateAttribute(.paragraphStyle, in: NSRange(location: start, length: end - start), options: []) { value, part, stop in
                if part.location == start {
                    style = value as? NSParagraphStyle
                } else if others.isEmpty, part.location > NSMaxRange(range) {
                    stop.pointee = true
                } else if value as? NSParagraphStyle != style {
                    others.append(part)
                }
            }
            for part in others {
                if let style { text.addAttribute(.paragraphStyle, value: style, range: part) } else { text.removeAttribute(.paragraphStyle, range: part) }
                changed = changed.map { NSUnionRange($0, part) } ?? part
            }
            start = end
        }
        return changed
    }

    /// Takes attachments off every character but the one that stands for an attachment.
    ///
    /// The system's also loses the first of some attachments that are set over letters together with them (`a\u{FFFC}b` in one
    /// `addAttribute` ends with the attachment on `b`), which is left out.
    func fixAttachments(in range: NSRange) -> NSRange? {
        let string = text.string as NSString
        var stray: [NSRange] = []
        text.enumerateAttribute(TextKeys.attachment, in: range, options: []) { value, run, _ in
            guard value != nil else { return }
            for index in run.location..<NSMaxRange(run) where string.character(at: index) != 0xFFFC {
                if let last = stray.last, NSMaxRange(last) == index { stray[stray.count - 1].length += 1 } else { stray.append(NSRange(location: index, length: 1)) }
            }
        }
        for part in stray { text.removeAttribute(TextKeys.attachment, range: part) }
        return stray.reduce(nil) { joined, part in joined.map { NSUnionRange($0, part) } ?? part }
    }
}

/// Which characters a font has.
enum FontCoverage {
    /// Whether a character needs no glyph: it has no look, or stands for something else.
    private static func needsNone(_ unit: unichar) -> Bool {
        switch unit {
        case 0..<0x20, 0x7F..<0xA0, 0xAD, 0x34F, 0x61C, 0x200B...0x200F, 0x2028...0x202E, 0x2060...0x206F, 0xFE00...0xFE0F, 0xFEFF, 0xFFFC: true
        default: false
        }
    }

    /// Whether the font has each of the characters that need a glyph.
    static func has(_ units: [unichar], in font: CTFont) -> Bool {
        let shown = units.filter { !needsNone($0) }
        guard !shown.isEmpty else { return true }
        var glyphs = [CGGlyph](repeating: 0, count: shown.count)
        return CTFontGetGlyphsForCharacters(font, shown, &glyphs, shown.count)
    }

    /// The same, for text in which nothing asks to be drawn as a picture.
    static func hasAll(_ units: [unichar], in font: CTFont) -> Bool { !units.contains(0xFE0F) && has(units, in: font) }
}

extension NSMutableAttributedString {
    /// Behind `fixAttributesInRange:` (UITextEditingFactories.m).
    @objc(_compatFixAttributesInRange:) func compatFixAttributes(in range: NSRange) {
        if let storage = self as? NSTextStorage { return storage.fixAll(in: range) }
        let fixing = AttributeFixing(text: self)
        _ = fixing.fixFonts(in: range, keepsFirst: false)
        _ = fixing.fixParagraphStyles(in: range)
        _ = fixing.fixAttachments(in: range)
    }
}
