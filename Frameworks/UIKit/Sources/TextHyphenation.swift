import Foundation
import CoreFoundation
import CoreText

// Where a line that is broken between words may take part of the next word,
// with a hyphen after it. The places a word can be broken at come from
// CoreFoundation's hyphenation dictionaries, for the language the user
// prefers; a language without one is not hyphenated.

/// The breaking of words over the lines of one text.
struct TextHyphenator {
    private let text: NSString
    private let source: NSAttributedString
    private let typesetter: CTTypesetter
    private let locale: CFLocale

    /// A hyphenator of a text CoreText's typesetter has, or nil where the user's language has no dictionary.
    init?(_ prepared: NSAttributedString, typesetter: CTTypesetter) {
        let locale = Locale(identifier: Locale.preferredLanguages.first ?? "en") as CFLocale
        guard CFStringIsHyphenationAvailableForLocale(locale) else { return nil }
        source = prepared
        text = prepared.string as NSString
        self.typesetter = typesetter
        self.locale = locale
    }

    /// The hyphen as the character before an offset would draw it.
    func hyphen(before end: Int) -> NSAttributedString {
        NSAttributedString(string: "-", attributes: source.attributes(at: max(end - 1, 0), effectiveRange: nil))
    }

    /// The width of a part of the text, with a hyphen after it or without.
    func width(_ range: NSRange, hyphenated: Bool) -> CGFloat {
        let part = NSMutableAttributedString(attributedString: source.attributedSubstring(from: range))
        if hyphenated { part.append(hyphen(before: NSMaxRange(range))) }
        return CGFloat(CTLineGetTypographicBounds(CTLineCreateWithAttributedString(part), nil, nil, nil))
    }

    /// The end of a line that starts at an offset and would end at another, moved into a word when the line leaves more
    /// room than the factor allows; nil to leave it where it is.
    /// QUIRK: the line's width counts the space at its end, and is held against the factor times the room; the line
    /// then goes as far into the next word as it fits with its hyphen. A word that is too long for the line is broken
    /// at a hyphen whatever the factor. A paragraph that uses the default hyphenation has the factor one. Observed by
    /// comparing the lines of a paragraph at 38 widths and factors of 0.4 to 1 on Mac Catalyst 27.0, pinned by
    /// runHyphenationTests.
    func lineEnd(from start: Int, to end: Int, limit: Int, room: CGFloat, factor: CGFloat) -> Int? {
        guard factor > 0, end < limit, end > start else { return nil }
        let last = text.character(at: end - 1)
        let cutsWord = isLetter(last) && isLetter(text.character(at: end))
        if !cutsWord, width(NSRange(location: start, length: end - start), hyphenated: false) >= room * factor { return nil }
        let reach = min(end + 1, limit)
        var before = cutsWord ? reach : min(start + CTTypesetterSuggestClusterBreak(typesetter, start, Double(room)) + 1, limit)
        let floor = cutsWord ? start : end
        while true {
            let place = CFStringGetHyphenationLocationBeforeIndex(text, before, CFRange(location: 0, length: text.length), 0, locale, nil)
            guard place != kCFNotFound, place > floor else { return nil }
            if width(NSRange(location: start, length: place - start), hyphenated: true) <= room { return place }
            before = place
        }
    }

    private func isLetter(_ unit: unichar) -> Bool {
        Unicode.Scalar(unit).map { CharacterSet.letters.contains($0) } ?? true
    }
}
