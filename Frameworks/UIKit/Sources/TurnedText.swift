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

    init(in containers: [NSTextContainer]) { isVertical = containers.first?.layoutOrientation == .vertical }

    /// Whether text with these attributes takes the vertical forms of its font: what it asks for with `verticalGlyphForm`, or as
    /// its container has it.
    func takesVerticalForms(_ asked: Any?) -> Bool { (asked as? NSNumber)?.boolValue ?? isVertical }

    /// The room a font takes on a line, from the baseline of horizontal text or the middle of a vertical line, and how far below
    /// that its own baseline is.
    /// QUIRK: a font for vertical text has as much room over the middle as under it, and no leading: lines 20 points high with
    /// 20-point Hiragino Sans, which are 30 in horizontal text. Any other font has the middle between its rise and its fall, and as
    /// much more room under it as that is above its baseline: lines 31 high with 20-point Menlo, whose rise is 19 and whose
    /// fall is 5. Observed with `lineFragmentRect(forGlyphAt:effectiveRange:)` and `location(forGlyphAt:)` for 14 fonts at five
    /// sizes on Mac Catalyst 27.0, pinned by runVerticalTextTests.
    func room(of font: UIFont, line: FontLine, leading: Double, verticalForms: Bool) -> (line: FontLine, drop: Double) {
        if verticalForms, font.coreTextFont.isForVerticalText {
            let half = (Double(font.pointSize) / 2).rounded()
            return (FontLine(ascent: half, descent: half), 0)
        }
        guard isVertical else { return (FontLine(ascent: line.ascent, descent: line.descent + leading), 0) }
        let drop = ((line.ascent - line.descent) / 2).rounded(.down)
        return (FontLine(ascent: line.ascent - drop, descent: line.descent + 2 * drop + leading), drop)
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
            let font = attributes[.font] as? UIFont ?? textKitDefaultFont(), turned = takesVerticalForms(attributes[forms])
            if turned, font.coreTextFont.isForVerticalText { return result.addAttribute(forms, value: true, range: range) }
            let drop = room(of: font, line: font.drawnLine, leading: 0, verticalForms: turned).drop
            string.enumerateSubstrings(in: range, options: .byComposedCharacterSequences) { character, part, _, _ in
                if turned, let character, font.lacks(character) {
                    result.addAttribute(forms, value: true, range: part)
                } else if drop != 0 {
                    result.addAttribute(Self.drop, value: drop, range: part)
                }
            }
        }
        return result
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
    /// Whether the font has measures for vertical text.
    var isForVerticalText: Bool { CTFontCopyTable(self, CTFontTableTag(kCTFontTableVhea), []) != nil }
}
