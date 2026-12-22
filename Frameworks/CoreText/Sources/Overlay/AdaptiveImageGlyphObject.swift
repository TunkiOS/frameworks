import Foundation
import ImageIO

/// What an adaptive image says it is, in its metadata.
struct AdaptiveImageNames {
    /// What tells the image from others.
    let identifier: String
    /// What the image shows, in words.
    let description: String

    // QUIRK: the identifier is the image's TIFF document name and the description its TIFF image
    // description, whatever the format of the image, and an image with no document name has neither.
    // Observed on macOS 27.0 by making glyphs of HEIC, PNG, JPEG and TIFF images with and without
    // each; checkAdaptiveImageNames pins it.
    /// Reads the names of an encoded image, which are nil when it has no identifier.
    init?(_ image: Data) {
        guard let source = CGImageSourceCreateWithData(image as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any],
              let tiff = properties[kCGImagePropertyTIFFDictionary] as? [CFString: Any],
              let identifier = tiff[kCGImagePropertyTIFFDocumentName] as? String, !identifier.isEmpty
        else { return nil }
        self.identifier = identifier
        description = tiff[kCGImagePropertyTIFFImageDescription] as? String ?? ""
    }
}

/// The object an adaptive image glyph is in Objective-C. No public header declares the class, but the
/// SDK exports it, and the two conversions below are between it and the Swift type.
@objc(CTAdaptiveImageGlyph)
public final class AdaptiveImageGlyphObject: NSObject, NSCopying, NSSecureCoding {
    /// The encoded image.
    @objc public let imageContent: Data
    /// The identifier of the image.
    @objc public let contentIdentifier: String
    /// A text description of the image.
    @objc public let contentDescription: String

    /// Makes a glyph of an encoded image, or nil if the image has no identifier.
    @objc public init?(imageContent: Data) {
        guard let names = AdaptiveImageNames(imageContent) else { return nil }
        self.imageContent = imageContent
        contentIdentifier = names.identifier
        contentDescription = names.description
    }

    private init(copying other: AdaptiveImageGlyphObject) {
        imageContent = other.imageContent
        contentIdentifier = other.contentIdentifier
        contentDescription = other.contentDescription
    }

    /// Makes another glyph of the same image.
    @objc public func copy(with zone: NSZone? = nil) -> Any { AdaptiveImageGlyphObject(copying: self) }

    /// Archiving is secure.
    @objc public static var supportsSecureCoding: Bool { true }

    // QUIRK: the archive has the image and its identifier under these keys. Observed on macOS 27.0 by
    // archiving a glyph; checkAdaptiveImageObjects pins it.
    /// Archives the image and its identifier.
    @objc public func encode(with coder: NSCoder) {
        coder.encode(contentIdentifier as NSString, forKey: "NS.contentIdentifier")
        coder.encode(imageContent as NSData, forKey: "NS.imageContent")
    }

    /// Makes a glyph of the image in an archive, or nil if there is none with an identifier.
    @objc public convenience init?(coder: NSCoder) {
        guard let image = coder.decodeObject(of: NSData.self, forKey: "NS.imageContent") else { return nil }
        self.init(imageContent: image as Data)
    }
}

// The class is one of Objective-C to the SDK's module, and one of Swift here, so the symbols of the
// two conversions are given by name.

// QUIRK: the result is nil for an image with no identifier, though the SDK's symbol is of a method
// whose result isn't optional. Observed on macOS 27.0 by calling it; checkAdaptiveImageObjects pins it.
/// The object for an attributed string's glyph: a method of the object's class to the programs that
/// call it, which makes no use of the class it is called on.
@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
@_silgen_name("$sSo20CTAdaptiveImageGlyphC8CoreTextE09_adaptivebC014convertingFromAB10Foundation16AttributedStringVACE08AdaptivebC0V_tFZ")
public func _adaptiveImageGlyph(convertingFrom glyph: AttributedString.AdaptiveImageGlyph) -> AdaptiveImageGlyphObject? {
    AdaptiveImageGlyphObject(imageContent: glyph.imageContent)
}

@available(macOS 15.0, iOS 18.0, tvOS 18.0, watchOS 11.0, visionOS 2.0, *)
extension AttributedString.AdaptiveImageGlyph {
    /// Makes an attributed string's glyph of the object's image.
    @_silgen_name("$s10Foundation16AttributedStringV8CoreTextE18AdaptiveImageGlyphV15_convertingFromAFSo010CTAdaptivegH0C_tcfC")
    public init(_convertingFrom object: AdaptiveImageGlyphObject) {
        self.init(imageContent: object.imageContent)
    }
}
