import CoreGraphics
@_exported import CoreText
internal import CoreTextPrivate
import Foundation

/// What a CTRubyAnnotationRef is to: small text that goes beside other text, to say how that is read.
final class NativeRubyAnnotation: NSObject {
    let alignment: UInt8, overhang: UInt8
    let sizeFactor: Double
    /// The text for each place: before, after, between and in line.
    let texts: [NSString?]
    /// What it is drawn with, besides what its text has.
    let attributes: NSDictionary?

    init(alignment: UInt8, overhang: UInt8, sizeFactor: Double, texts: [NSString?], attributes: NSDictionary? = nil) {
        (self.alignment, self.overhang, self.sizeFactor, self.texts, self.attributes) = (alignment, overhang, sizeFactor, texts, attributes)
    }

    /// Its texts as they are drawn beside text of some font and attributes: with those, but smaller.
    func lines(_ own: NSDictionary, font: NativeFont) -> [Ruby.Place: NativeLine] {
        let all = NSMutableDictionary(dictionary: own)
        for key in [kCTRubyAnnotationAttributeName, kCTGlyphInfoAttributeName, kCTRunDelegateAttributeName, kCTParagraphStyleAttributeName, kCTFontAttributeName] { all.removeObject(forKey: key) }
        attributes.map { all.addEntries(from: $0 as! [AnyHashable: Any]) }
        // QUIRK: a font of its own has its own size, and a factor of 0 makes the usual one. Observed on macOS 27.0.1; checkRubyLayout pins it.
        if all[kCTFontAttributeName] == nil { all[kCTFontAttributeName] = bridged(NativeFont(font.font.resized(to: sizeFactor > 0 ? font.font.size * sizeFactor : SizedFont.defaultSize))) }
        var lines: [Ruby.Place: NativeLine] = [:]
        for place in Ruby.Place.allCases {
            guard let text = texts[place.rawValue], text.length > 0 else { continue }
            let drawn = NSMutableDictionary(dictionary: all)
            if place == .column { drawn[kCTVerticalFormsAttributeName] = true }
            guard let shaped = ShapedString(NSAttributedString(string: text as String, attributes: drawn as? [NSAttributedString.Key: Any])) else { continue }
            lines[place] = NativeLine(shaped.text.line(), of: shaped)
        }
        return lines
    }

    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeTextTypeID.rubyAnnotation }

    static let positionCount = 4
}

/// The type of ruby annotations.
@c(CTRubyAnnotationGetTypeID)
public func rubyAnnotationTypeID() -> UInt { NativeTextTypeID.rubyAnnotation }

/// Makes an annotation with a text, or none, for each place there is.
@c(CTRubyAnnotationCreate)
public func createRubyAnnotation(_ alignment: UInt8, _ overhang: UInt8, _ sizeFactor: CGFloat, _ texts: UnsafePointer<OpaquePointer?>?) -> OpaquePointer? {
    retained(NativeRubyAnnotation(alignment: alignment, overhang: overhang, sizeFactor: sizeFactor, texts: (0 ..< NativeRubyAnnotation.positionCount).map { object(texts?[$0]) }))
}

/// Makes an annotation with a text for one place, and attributes that may say how large that is.
@c(CTRubyAnnotationCreateWithAttributes)
public func createRubyAnnotation(_ alignment: UInt8, _ overhang: UInt8, _ position: UInt8, _ text: OpaquePointer?, _ attributes: OpaquePointer?) -> OpaquePointer? {
    var texts = [NSString?](repeating: nil, count: NativeRubyAnnotation.positionCount)
    guard texts.indices.contains(Int(position)) else { return nil }
    texts[Int(position)] = object(text)
    // QUIRK: the text is half as large as what it is beside if nothing says otherwise. Observed on macOS 27.0.1; checkRubyAnnotations pins it.
    let factor = object(attributes, as: NSDictionary.self)?.number(kCTRubyAnnotationSizeFactorAttributeName) ?? 0.5
    return retained(NativeRubyAnnotation(alignment: alignment, overhang: overhang, sizeFactor: factor, texts: texts, attributes: object(attributes)))
}

/// Makes an annotation that is the same as another.
@c(CTRubyAnnotationCreateCopy)
public func copyRubyAnnotation(_ annotation: OpaquePointer?) -> OpaquePointer? {
    object(annotation, as: NativeRubyAnnotation.self).flatMap { retained(NativeRubyAnnotation(alignment: $0.alignment, overhang: $0.overhang, sizeFactor: $0.sizeFactor, texts: $0.texts, attributes: $0.attributes)) }
}

/// How an annotation and what it is beside are lined up.
@c(CTRubyAnnotationGetAlignment)
public func rubyAnnotationAlignment(_ annotation: OpaquePointer?) -> UInt8 { object(annotation, as: NativeRubyAnnotation.self)?.alignment ?? .max }

/// Over which of the characters around it an annotation may go.
@c(CTRubyAnnotationGetOverhang)
public func rubyAnnotationOverhang(_ annotation: OpaquePointer?) -> UInt8 { object(annotation, as: NativeRubyAnnotation.self)?.overhang ?? .max }

/// How large an annotation is, by the size of what it is beside.
@c(CTRubyAnnotationGetSizeFactor)
public func rubyAnnotationSizeFactor(_ annotation: OpaquePointer?) -> CGFloat { object(annotation, as: NativeRubyAnnotation.self)?.sizeFactor ?? 0 }

/// An annotation's text for a place.
@c(CTRubyAnnotationGetTextForPosition)
public func rubyAnnotationText(_ annotation: OpaquePointer?, _ position: UInt8) -> OpaquePointer? {
    guard let annotation: NativeRubyAnnotation = object(annotation), annotation.texts.indices.contains(Int(position)) else { return nil }
    return unretained(annotation.texts[Int(position)])
}
