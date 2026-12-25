import CoreGraphics
import CoreTextPrivate
import Foundation

/// An attributed string, shaped, with the attributes that its runs give back.
final class ShapedString {
    let text: AttributedText
    /// The attributes of each of the text's parts.
    private let dictionaries: [NSDictionary]
    /// The font of each.
    private let fonts: [NativeFont]
    /// The ruby beside each, as lines of strings of their own.
    private let rubies: [Int: [Ruby.Place: NativeLine]]

    /// Shapes a string.
    ///
    /// - Parameter level: If not nil, everything runs left to right (0) or right to left (1).
    init?(_ string: NSAttributedString, level: UInt8? = nil) {
        var dictionaries: [NSDictionary] = [], fonts: [NativeFont] = [], rubies: [Int: [Ruby.Place: NativeLine]] = [:], pieces: [AttributedText.Piece] = []
        let whole = string.string as NSString
        var index = 0
        while index < string.length {
            var range = NSRange()
            let own = string.attributes(at: index, effectiveRange: &range) as NSDictionary
            let end = min(max(NSMaxRange(range), index + 1), string.length)
            guard let font = (own[kCTFontAttributeName] as AnyObject?).flatMap(NativeFont.of(object:)) ?? NativeFont.standard else { return nil }
            let part = NSRange(location: index, length: end - index)
            var attributes = AttributedText.Attributes(own, font: font.font, text: { whole.substring(with: part) })
            if let ruby = own[kCTRubyAnnotationAttributeName] as? NativeRubyAnnotation {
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
        text = AttributedText(units, pieces: pieces, fonts: fonts.map(\.font), level: level)
        (self.dictionaries, self.fonts, self.rubies) = (dictionaries, fonts, rubies)
    }

    /// The font a run is drawn in.
    func font(of run: TextRun) -> NativeFont { run.fallbackFont.map { NativeFont($0) } ?? fonts[run.piece] }

    /// The ruby of a run as it is drawn.
    func line(of ruby: PlacedRuby, beside run: TextRun) -> NativeLine? { rubies[run.piece]?[ruby.place]?.with(ruby.line) }

    /// A run's attributes, with the font it is drawn in.
    func attributes(of run: TextRun) -> NSDictionary {
        let own = dictionaries[run.piece]
        if !run.isFallback, own[kCTFontAttributeName] != nil { return own }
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
    /// The number an attribute is.
    func number(_ key: CFString) -> Double? { (self[key] as? NSNumber)?.doubleValue }
}

private extension AttributedText.Attributes {
    init(_ dictionary: NSDictionary, font: SizedFont, text: () -> String) {
        self.init(font: font)
        kerning = dictionary.number(kCTKernAttributeName)
        tracking = dictionary.number(kCTTrackingAttributeName)
        setLigatures(dictionary.number(kCTLigatureAttributeName).map { Int($0) })
        language = dictionary[kCTLanguageAttributeName] as? String
        baselineOffset = dictionary.number(kCTBaselineOffsetAttributeName) ?? 0
        isVertical = dictionary.number(kCTVerticalFormsAttributeName).map { $0 != 0 } ?? false
        // QUIRK: only the first of the directions counts. Observed on macOS 27.0.1 with two of them in every order that differs; checkWritingDirections pins it.
        if let first = (dictionary[kCTWritingDirectionAttributeName] as? [NSNumber])?.first?.intValue, 0 ... 3 ~= first { setDirection(first) }
        if let style = dictionary[kCTParagraphStyleAttributeName] { setParagraph(NativeParagraphStyle.paragraph(style as AnyObject)) }
        if let info = dictionary[kCTGlyphInfoAttributeName] as? NativeGlyphInfo, info.baseString == text() { glyph = info.glyph(in: font).map { UInt32($0) } }
        if let delegate = dictionary[kCTRunDelegateAttributeName] as? NativeRunDelegate { box = delegate.measure() }
    }
}
