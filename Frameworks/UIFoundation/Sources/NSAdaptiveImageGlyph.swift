import CoreGraphics
import Foundation
import UniformTypeIdentifiers

// An adaptive image glyph is made of image content in a format that is not
// published. No data tried against the system made one, so none is accepted
// here either, and no glyph exists for the other members to describe.

@objc @implementation
extension NSAdaptiveImageGlyph {
    /// QUIRK: no data that could be written made a glyph: bytes that are no image, a PNG image, a HEIC image of
    /// one picture and a HEIC image of several (8, 16 and 32 points) all give nil; observed on macOS 27.0 and
    /// Mac Catalyst 27.0, pinned by AdaptiveImageGlyphTests.
    @objc(initWithImageContent:) init?(imageContent: Data) { return nil }

    /// Nil, as no content read from an archive could make a glyph.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { return nil }

    @objc var imageContent: Data { Data() }
    @objc var contentIdentifier: String { "" }
    @objc var contentDescription: String { "" }
    /// HEIC.
    @objc class var contentType: UTType { .heic }

    /// A glyph does not change, so it is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    @objc class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { coder.encode(imageContent as NSData, forKey: "NSImageContent") }

    /// No image, as there is no content to take one from.
    @objc(imageForProposedSize:scaleFactor:imageOffset:imageSize:)
    func image(forProposedSize proposedSize: CGSize, scaleFactor: CGFloat, imageOffset: UnsafeMutablePointer<CGPoint>, imageSize: UnsafeMutablePointer<CGSize>) -> CGImage? {
        imageOffset.pointee = .zero
        imageSize.pointee = .zero
        return nil
    }
}
