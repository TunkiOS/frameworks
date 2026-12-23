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

    /// Shapes a string.
    ///
    /// - Parameter level: If not nil, everything runs left to right (0) or right to left (1).
    init?(_ string: NSAttributedString, level: UInt8? = nil) {
        var dictionaries: [NSDictionary] = [], fonts: [NativeFont] = [], pieces: [(end: Int, attributes: AttributedText.Attributes)] = []
        let whole = string.string as NSString
        var index = 0
        while index < string.length {
            var range = NSRange()
            let own = string.attributes(at: index, effectiveRange: &range) as NSDictionary
            let end = min(max(NSMaxRange(range), index + 1), string.length)
            guard let font = (own[kCTFontAttributeName] as AnyObject?).flatMap(NativeFont.of(object:)) ?? NativeFont.standard else { return nil }
            let part = NSRange(location: index, length: end - index)
            pieces.append((end, AttributedText.Attributes(own, font: font.font, text: { whole.substring(with: part) })))
            dictionaries.append(own)
            fonts.append(font)
            index = end
        }
        var units = [UInt16](repeating: 0, count: whole.length)
        whole.getCharacters(&units, range: NSRange(location: 0, length: units.count))
        text = AttributedText(units, pieces: pieces, level: level)
        (self.dictionaries, self.fonts) = (dictionaries, fonts)
    }

    /// The font a run is drawn in.
    func font(of run: TextRun) -> NativeFont { run.isFallback ? NativeFont(run.font) : fonts[run.piece] }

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
        ligatures = dictionary.number(kCTLigatureAttributeName).map { Int($0) }
        language = dictionary[kCTLanguageAttributeName] as? String
        baselineOffset = dictionary.number(kCTBaselineOffsetAttributeName) ?? 0
        // The last is the innermost. Text can be made to run a way, but not only be set apart.
        if let last = (dictionary[kCTWritingDirectionAttributeName] as? [NSNumber])?.last?.intValue, last & 2 != 0 { forcedDirection = last & 1 }
        if let style = dictionary[kCTParagraphStyleAttributeName] { paragraph = NativeParagraphStyle.paragraph(style as AnyObject) }
        if let info = dictionary[kCTGlyphInfoAttributeName] as? NativeGlyphInfo, info.baseString == text() { glyph = info.glyph(in: font) }
        if let delegate = dictionary[kCTRunDelegateAttributeName] as? NativeRunDelegate { box = delegate.measure() }
    }
}
