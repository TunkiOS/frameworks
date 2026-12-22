import CoreGraphics
@_exported import CoreText
import Foundation

/// What a CTRubyAnnotationRef is to: small text that goes beside other text, to say how that is read.
final class NativeRubyAnnotation: NSObject {
    let alignment: UInt8, overhang: UInt8
    let sizeFactor: Double
    /// The text for each place: before, after, between and in line.
    let texts: [NSString?]

    init(alignment: UInt8, overhang: UInt8, sizeFactor: Double, texts: [NSString?]) {
        (self.alignment, self.overhang, self.sizeFactor, self.texts) = (alignment, overhang, sizeFactor, texts)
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
    return retained(NativeRubyAnnotation(alignment: alignment, overhang: overhang, sizeFactor: factor, texts: texts))
}

/// Makes an annotation that is the same as another.
@c(CTRubyAnnotationCreateCopy)
public func copyRubyAnnotation(_ annotation: OpaquePointer?) -> OpaquePointer? {
    object(annotation, as: NativeRubyAnnotation.self).flatMap { retained(NativeRubyAnnotation(alignment: $0.alignment, overhang: $0.overhang, sizeFactor: $0.sizeFactor, texts: $0.texts)) }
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
