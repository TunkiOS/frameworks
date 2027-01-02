import CoreGraphics
internal import CoreTextPrivate
import Foundation
import os

/// An attributed string, shaped, with the attributes that its runs give back.
final class ShapedString {
    let text: AttributedText
    /// The line of all of it, if that was asked for.
    let line: TextLine?
    /// Its characters, in UTF-16.
    private let characters: [UInt16]
    /// The attributes of each of the text's parts.
    private let dictionaries: Parts<NSDictionary>
    /// The font of each.
    private let fonts: Parts<NativeFont>
    /// The ruby beside each, as lines of strings of their own.
    private let rubies: [Int: [Ruby.Place: NativeLine]]

    /// Shapes a string.
    ///
    /// - Parameters:
    ///   - level: If not nil, everything runs left to right (0) or right to left (1).
    ///   - isLine: Whether it is for one line of all of it.
    ///   - isKept: Whether the caller keeps the line for the next string like this one.
    init?(_ string: NSAttributedString, level: UInt8? = nil, isLine: Bool = false, isKept: Bool = false) {
        var dictionaries = Parts<NSDictionary>(), fonts = Parts<NativeFont>(), rubies: [Int: [Ruby.Place: NativeLine]] = [:], pieces: [AttributedText.Piece] = []
        let whole = string.string as NSString
        // Most strings are of one part.
        pieces.reserveCapacity(1)
        var index = 0
        while index < string.length {
            // Asked for as Core Foundation has them, which makes no Swift dictionary of them. The program's own may still change.
            var range = CFRange()
            guard let found = CFAttributedStringGetAttributes(string, index, &range) else { return nil }
            let own = (found as NSDictionary).copy() as! NSDictionary
            let end = min(max(range.location + range.length, index + 1), string.length)
            guard let font = own.object(kCTFontAttributeName).flatMap(NativeFont.of(object:)) ?? NativeFont.standard else { return nil }
            let part = NSRange(location: index, length: end - index)
            var attributes = AttributedText.Attributes(own, font: font.font, text: { whole.substring(with: part) })
            // Asked for as the font is: most parts have only that, and nothing is made of what the dictionary gives.
            if own.count > 1, let ruby = own.object(kCTRubyAnnotationAttributeName) as? NativeRubyAnnotation {
                let lines = ruby.lines(own, font: font)
                rubies[pieces.count] = lines
                attributes.ruby = Ruby(alignment: ruby.alignment, overhang: ruby.overhang, texts: lines.mapValues(\.line))
            }
            pieces.append(AttributedText.Piece(end: end, attributes: attributes))
            dictionaries.append(own)
            fonts.append(font)
            index = end
        }
        var units = [UInt16](repeating: 0, count: whole.length)
        whole.getCharacters(&units, range: NSRange(location: 0, length: units.count))
        // Only the fonts with lists of their own say anything about what the text is shaped with, and few have one.
        var sized: [SizedFont] = []
        for index in 0 ..< fonts.count where !fonts[index].font.cascade.isEmpty { sized.append(fonts[index].font) }
        line = isLine ? ShortTexts.line(units, pieces: pieces, fonts: sized, isKept: isKept) : nil
        text = line?.text ?? AttributedText(units, pieces: pieces, fonts: sized, level: level)
        (self.characters, self.dictionaries, self.fonts, self.rubies) = (units, dictionaries, fonts, rubies)
    }

    /// What each part of a string has. Most strings are of one part, which is kept in no array.
    private struct Parts<Element> {
        private var first: Element?
        private var others: [Element] = []

        var count: Int { first == nil ? 0 : 1 + others.count }

        subscript(index: Int) -> Element { index == 0 ? first! : others[index - 1] }

        mutating func append(_ element: Element) {
            if first == nil { first = element } else { others.append(element) }
        }
    }

    /// A short string of one font, and a color at most, with what it was shaped to.
    private struct Kept {
        let text: NSString
        let font: AnyObject?
        let color: AnyObject?
        let shaped: ShapedString
    }

    /// The short strings made into lines of late, each where its text's hash puts it: a program draws the same labels again and again.
    private static let kept = OSAllocatedUnfairLock(uncheckedState: (lines: [Kept?](repeating: nil, count: 256), seen: [Int](repeating: 0, count: 256)))
    private static let longestKept = 32

    /// A string shaped for one line of all of it, which is the one made before for the same text in the same font.
    static func line(_ string: NSAttributedString) -> ShapedString? {
        let length = string.length
        var range = CFRange()
        guard length > 0, length <= longestKept, let found = CFAttributedStringGetAttributes(string, 0, &range), range.location == 0,
              range.length >= length else { return ShapedString(string, isLine: true) }
        // Only these are looked at: other attributes may be objects that are asked about the text each time.
        let attributes = found as NSDictionary, font = attributes.object(kCTFontAttributeName)
        let color = attributes.object(kCTForegroundColorAttributeName)
        guard attributes.count == (font == nil ? 0 : 1) + (color == nil ? 0 : 1) else { return ShapedString(string, isLine: true) }
        let text = string.string as NSString, hash = text.hash, slot = hash & 255
        func isSame(_ kept: Kept) -> Bool {
            // The font is the same object, so that a run gives back the one that its text was given.
            kept.font === font && kept.text.isEqual(text) && (kept.color === color || kept.color.map { color?.isEqual($0) == true } == true)
        }
        // A text is kept when it comes a second time: most of what a program measures once never comes again.
        let (known, isAgain) = kept.withLockUnchecked { state -> (Kept?, Bool) in
            defer { state.seen[slot] = hash }
            return (state.lines[slot], state.seen[slot] == hash)
        }
        if let known, isSame(known) { return known.shaped }
        guard let shaped = ShapedString(string, isLine: true, isKept: true) else { return nil }
        // A font that is added later may have what this one lacks.
        if isAgain, let line = shaped.line, ShortTexts.lasts(line) {
            let own = shaped.dictionaries[0]
            let new = Kept(text: text.copy() as! NSString, font: own.object(kCTFontAttributeName), color: own.object(kCTForegroundColorAttributeName), shaped: shaped)
            kept.withLockUnchecked { $0.lines[slot] = new }
        }
        return shaped
    }

    /// The character that starts at an offset.
    func scalar(at index: Int) -> Unicode.Scalar? {
        guard characters.indices.contains(index) else { return nil }
        let unit = characters[index]
        guard UTF16.isLeadSurrogate(unit), index + 1 < characters.count, UTF16.isTrailSurrogate(characters[index + 1]) else { return Unicode.Scalar(unit) }
        let high = UInt32(unit) - 0xD800, low = UInt32(characters[index + 1]) - 0xDC00
        return Unicode.Scalar(0x10000 + high << 10 + low)
    }

    /// The font a run is drawn in.
    // QUIRK: that of vertical text is made for that, whether the font it was given is or not. Observed on macOS 27.0.1 with five fonts and what stands in for
    // them; checkVerticalFonts pins it.
    func font(of run: TextRun) -> NativeFont {
        let own = fonts[run.piece], isVertical = run.isVertical || own.font.isVertical
        guard var font = run.fallbackFont ?? (isVertical && !own.font.isVertical ? own.font : nil) else { return own }
        font.isVertical = isVertical
        return NativeFont(font)
    }

    /// The ruby of a run as it is drawn.
    func line(of ruby: PlacedRuby, beside run: TextRun) -> NativeLine? { rubies[run.piece]?[ruby.place]?.with(ruby.line) }

    /// A run's attributes, with the font it is drawn in.
    func attributes(of run: TextRun) -> NSDictionary {
        let own = dictionaries[run.piece]
        if !run.isFallback, !run.isVertical, own[kCTFontAttributeName] != nil { return own }
        let copy = NSMutableDictionary(dictionary: own)
        copy[kCTFontAttributeName] = bridged(font(of: run))
        return copy
    }
}

extension NativeFont {
    /// The font of text that has none.
    static let standard = SizedFont(named: "Helvetica", size: SizedFont.defaultSize).map { NativeFont($0) }

    /// The font an object is, if it is one.
    static func of(object: AnyObject) -> NativeFont? { of(OpaquePointer(Unmanaged.passUnretained(object).toOpaque())) }
}

extension NSDictionary {
    /// The object an attribute is, asked for as Core Foundation has it, which makes no Swift value of it.
    func object(_ key: CFString) -> AnyObject? {
        CFDictionaryGetValue(self, Unmanaged.passUnretained(key).toOpaque()).map { Unmanaged<AnyObject>.fromOpaque($0).takeUnretainedValue() }
    }

    /// The number an attribute is.
    func number(_ key: CFString) -> Double? { (self[key] as? NSNumber)?.doubleValue }
}

private extension AttributedText.Attributes {
    init(_ dictionary: NSDictionary, font: SizedFont, text: () -> String) {
        self.init(font: font)
        hasVerticalAdvances = font.isVertical
        setStandardTabs()
        // Most text has a font and a color at most.
        let plain = (dictionary.object(kCTFontAttributeName) == nil ? 0 : 1) + (dictionary.object(kCTForegroundColorAttributeName) == nil ? 0 : 1)
        guard dictionary.count > plain else {
            setLigatures(nil)
            setGroup(superscript: nil, in: font)
            return
        }
        kerning = dictionary.number(kCTKernAttributeName)
        tracking = dictionary.number(kCTTrackingAttributeName)
        setLigatures(dictionary.number(kCTLigatureAttributeName).map { Int($0) })
        setGroup(superscript: dictionary.number(kCTSuperscriptAttributeName).map { Int($0) }, in: font)
        language = dictionary[kCTLanguageAttributeName] as? String
        baselineOffset = dictionary.number(kCTBaselineOffsetAttributeName) ?? 0
        isVertical = dictionary.number(kCTVerticalFormsAttributeName).map { $0 != 0 } ?? false
        if isVertical { hasVerticalAdvances = false }
        // QUIRK: only the first of the directions counts. Observed on macOS 27.0.1 with two of them in every order that differs; checkWritingDirections pins it.
        if let first = (dictionary[kCTWritingDirectionAttributeName] as? [NSNumber])?.first?.intValue, 0 ... 3 ~= first { setDirection(first) }
        if let style = dictionary[kCTParagraphStyleAttributeName] { setParagraph(NativeParagraphStyle.paragraph(style as AnyObject)) }
        if let info = dictionary[kCTGlyphInfoAttributeName] as? NativeGlyphInfo, info.baseString == text() { glyph = info.glyph(in: font).map { UInt32($0) } }
        if let delegate = dictionary[kCTRunDelegateAttributeName] as? NativeRunDelegate { box = delegate.measure() }
    }
}
