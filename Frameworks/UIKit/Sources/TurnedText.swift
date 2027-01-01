import Foundation
import CoreText
import UIKitPrivate

// Text in a container whose layout orientation is vertical. Its lines are laid out as the others are, left to right and one under
// the other, for a view that turns them; in them the characters of a font for vertical text stand turned back, each in the
// middle of its line, and those of any other lie on their side.

/// How the characters of a text stand in the lines of its containers.
struct TurnedText {
    /// Whether the lines are of a container with a vertical layout.
    let isVertical: Bool

    /// The attribute of a run of other letters: how far its baseline is below the middle of its line.
    static let drop = NSAttributedString.Key("UIKitTurnedTextDrop")

    /// Whether TextKit 2 lays the text out, whose vertical lines go by other measures.
    let isTextKit2: Bool

    init(in containers: [NSTextContainer], isTextKit2: Bool = false) {
        isVertical = containers.first?.layoutOrientation == .vertical
        self.isTextKit2 = isTextKit2
    }

    /// Whether text with these attributes takes the vertical forms of its font: what it asks for with `verticalGlyphForm`, or as
    /// its container has it.
    func takesVerticalForms(_ asked: Any?) -> Bool { (asked as? NSNumber)?.boolValue ?? isVertical }

    /// Whether the line of text with these attributes goes by the measures of a font for vertical text.
    /// QUIRK: in TextKit 2 every line of a vertical container does, whatever its text asks for; observed with `typographicBounds` on Mac
    /// Catalyst 27.0, pinned by runModernVerticalTextTests.
    func goesByVerticalMeasures(_ asked: Any?) -> Bool { takesVerticalForms(asked) || isTextKit2 && isVertical }

    /// The room a font takes on a line, from the baseline of horizontal text or the middle of a vertical line, and how far below
    /// that its own baseline is.
    /// QUIRK: a font for vertical text has as much room over the middle as its vertical header names, and as much under it, and no leading:
    /// lines 20 points high with 20-point Hiragino Sans, which are 30 in horizontal text, and 24 with Songti SC, which stands in for the
    /// Han letters of serif fonts. Any other font has the middle between its rise and its fall, and as
    /// much more room under it as that is above its baseline: lines 31 high with 20-point Menlo, whose rise is 19 and whose
    /// fall is 5. Observed with `lineFragmentRect(forGlyphAt:effectiveRange:)` and `location(forGlyphAt:)` for 14 fonts at five
    /// sizes on Mac Catalyst 27.0, pinned by runVerticalTextTests.
    /// QUIRK: a run's `baselineOffset` counts from the middle too: raised by 5 points, 20-point Menlo stands 2 points under it instead of 7.
    /// The line has room for the run where it stands, but never less over or under than without the offset. Observed for 17 offsets in
    /// three fonts as above, pinned by runRaisedLineTests.
    /// QUIRK: TextKit 2 keeps a font's leading, and has the middle of any other font's line at half its rise and fall
    /// together, in whole points: 20-point Menlo has 12 and 12. Observed with `typographicBounds` and `glyphOrigin` for 20 fonts and sizes on
    /// Mac Catalyst 27.0, pinned by runModernVerticalTextTests.
    func room(of font: UIFont, line: FontLine, leading: Double, verticalForms: Bool, raisedBy raise: Double = 0) -> (line: FontLine, drop: Double) {
        if verticalForms, let half = font.coreTextFont.verticalRise {
            let side = (Double(font.pointSize) * half).rounded()
            return (FontLine(ascent: side, descent: side + (isTextKit2 ? leading : 0)).raised(by: raise, lessUnder: isTextKit2), 0)
        }
        guard isVertical else { return (FontLine(ascent: line.ascent, descent: line.descent + leading).raised(by: raise, lessUnder: isTextKit2), 0) }
        if isTextKit2 {
            let rise = ((line.ascent + line.descent) / 2).rounded(.down)
            return (FontLine(ascent: rise, descent: line.height - rise + leading).raised(by: raise, lessUnder: true), line.ascent - rise)
        }
        let drop = ((line.ascent - line.descent) / 2).rounded(.down)
        return (FontLine(ascent: line.ascent - drop, descent: line.descent + drop + leading).raised(by: raise - drop), drop)
    }

    /// Whether any of a text asks for vertical forms.
    static func isAsked(in text: NSAttributedString) -> Bool {
        var found = false
        text.enumerateAttribute(NSAttributedString.Key(kCTVerticalFormsAttributeName as String), in: NSRange(location: 0, length: text.length), options: []) { value, _, stop in
            if (value as? NSNumber)?.boolValue == true { found = true; stop.pointee = true }
        }
        return found
    }

    /// Marks the characters of a prepared text that take vertical forms, and those that are below the middle of their line. A
    /// character its font lacks stands as those of a font for vertical text do, which the one that stands in for it is.
    func marked(_ prepared: NSAttributedString, from text: NSAttributedString) -> NSAttributedString {
        guard isVertical || Self.isAsked(in: text) else { return prepared }
        let result = NSMutableAttributedString(attributedString: prepared), string = text.string as NSString
        let forms = NSAttributedString.Key(kCTVerticalFormsAttributeName as String)
        text.enumerateAttributes(in: NSRange(location: 0, length: text.length), options: []) { attributes, range, _ in
            guard takesVerticalForms(attributes[forms]) || isVertical else { return }
            let font = attributes[.font] as? UIFont ?? textKitDefaultFont(), turned = takesVerticalForms(attributes[forms]), isForVertical = font.coreTextFont.verticalRise != nil
            // TextKit 2 hands Core Text what the text asks for as it is, which gives the letters of other fonts a place as wide as they are high.
            if turned, isForVertical && !isTextKit2 || isTextKit2 && attributes[forms] != nil { return result.addAttribute(forms, value: true, range: range) }
            let line = font.drawnLine
            let drop = isTextKit2 && isForVertical ? ((line.ascent - line.descent) / 2).rounded() : room(of: font, line: line, leading: 0, verticalForms: false).drop
            string.enumerateSubstrings(in: range, options: .byComposedCharacterSequences) { character, part, _, _ in
                if turned, let character, isTextKit2 ? Self.standsUpright(character) : font.lacks(character) {
                    result.addAttribute(forms, value: true, range: part)
                } else if drop != 0 {
                    result.addAttribute(Self.drop, value: drop, range: part)
                }
            }
        }
        return result
    }

    /// Whether a character stands upright in vertical text, as those of Chinese, Japanese and Korean and emoji do; letters of other scripts,
    /// dashes, the mark of a long vowel and arrows lie on their side.
    /// QUIRK: in TextKit 2 a letter keeps the width it has in horizontal text where its font has vertical measures for it too: `a` of 20-point
    /// PingFang SC is 11.19 points wide, and 20 in TextKit 1. Observed with `locationForCharacter(at:)` for 19 characters in four fonts on Mac
    /// Catalyst 27.0, pinned by runModernVerticalTextTests.
    private static func standsUpright(_ character: String) -> Bool {
        guard let first = character.unicodeScalars.first?.value else { return false }
        switch first {
        case 0x30FC: return false
        case 0x1100...0x11FF, 0x2E80...0xA4CF, 0xA960...0xA97F, 0xAC00...0xD7FF, 0xF900...0xFAFF, 0xFE10...0xFE1F, 0xFE30...0xFE4F, 0xFF01...0xFFE7, 0x1F000...0x1FAFF, 0x20000...0x3FFFF: return true
        default: return false
        }
    }

    /// How far the baseline of a run is below the middle of its line.
    static func drop(of run: NSDictionary) -> CGFloat { CGFloat((run[Self.drop.rawValue] as? NSNumber)?.doubleValue ?? 0) }
}

private extension UIFont {
    /// Whether the font has no glyph for what a character begins with, which is neither white space nor a control.
    func lacks(_ character: String) -> Bool {
        guard let first = character.unicodeScalars.first, !first.properties.isWhitespace, first.value >= 0x20, first.value != 0xFFFC else { return false }
        let units = Array(String(first).utf16)
        var glyphs = [CGGlyph](repeating: 0, count: units.count)
        return !CTFontGetGlyphsForCharacters(coreTextFont, units, &glyphs, units.count)
    }
}

extension CTFont {
    /// How far over the middle of a vertical line the font's characters reach, as a part of its size: what its table of vertical
    /// measures has for it. Nil without the table, for a font that has no vertical text.
    var verticalRise: Double? {
        guard let table = CTFontCopyTable(self, CTFontTableTag(kCTFontTableVhea), []) as Data?, table.count >= 6 else { return nil }
        let rise = Int16(bitPattern: UInt16(table[table.startIndex + 4]) << 8 | UInt16(table[table.startIndex + 5]))
        return Double(rise) / Double(max(CTFontGetUnitsPerEm(self), 1))
    }
}

extension FontLine {
    /// The line with room for its text raised over the baseline, or lowered for a distance under zero.
    /// - Parameter lessUnder: whether raised text needs so much less room under the baseline.
    func raised(by raise: Double, lessUnder: Bool = false) -> FontLine {
        FontLine(ascent: ascent + max(raise, 0), descent: lessUnder ? max(descent - raise, 0) : descent + max(-raise, 0))
    }
}
