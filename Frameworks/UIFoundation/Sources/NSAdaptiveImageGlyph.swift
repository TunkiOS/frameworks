import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

// An adaptive image glyph is an image file that says what it is called and what it shows. The names are in the file's TIFF
// properties, which ImageIO reads and writes for every format that has them.

/// The content of a glyph, as the image file says it.
private struct GlyphContent: @unchecked Sendable {
    let data: Data, source: CGImageSource
    let identifier, description: String

    /// QUIRK: the identifier is the document name of the first picture, without which, or with an empty one, there is no glyph;
    /// the description is its image description, or empty. Any format, number and shape of pictures will do. Observed on Mac
    /// Catalyst 27.0 with HEIC, PNG, JPEG and TIFF files of one to five pictures, pinned by AdaptiveImageGlyphTests.
    init?(_ data: Data) {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let properties = CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [String: Any],
              let names = properties[kCGImagePropertyTIFFDictionary as String] as? [String: Any],
              let identifier = names[kCGImagePropertyTIFFDocumentName as String] as? String, !identifier.isEmpty else { return nil }
        (self.data, self.source, self.identifier) = (data, source, identifier)
        description = names[kCGImagePropertyTIFFImageDescription as String] as? String ?? ""
    }
}

/// The contents seen so far, by identifier.
private final class GlyphContents: @unchecked Sendable {
    static let shared = GlyphContents()
    private let lock = NSLock()
    private var known: [String: GlyphContent] = [:]

    /// QUIRK: content with the identifier of an earlier one gives a glyph with the earlier one's picture and description, also when
    /// that glyph is gone. Observed on Mac Catalyst 27.0, pinned by AdaptiveImageGlyphTests.
    func content(of data: Data) -> GlyphContent? {
        guard let made = GlyphContent(data) else { return nil }
        lock.lock()
        defer { lock.unlock() }
        if let earlier = known[made.identifier] { return earlier }
        known[made.identifier] = made
        return made
    }
}

@objc @implementation
extension NSAdaptiveImageGlyph {
    @nonobjc private final let content: GlyphContent

    /// Reads a glyph from an image file that names it; nil for other data.
    @objc(initWithImageContent:) init?(imageContent: Data) {
        guard let content = GlyphContents.shared.content(of: imageContent) else { return nil }
        self.content = content
        super.init()
    }

    /// Reads the image file from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        guard let data = coder.decodeObject(of: NSData.self, forKey: "NS.imageContent"),
              let content = GlyphContents.shared.content(of: data as Data) else { return nil }
        self.content = content
        super.init()
    }

    @objc var imageContent: Data { content.data }
    @objc var contentIdentifier: String { content.identifier }
    @objc var contentDescription: String { content.description }
    /// HEIC.
    @objc class var contentType: UTType { .heic }

    /// A glyph with the same content.
    /// QUIRK: the copy is another object, which is not equal to the glyph; observed on Mac Catalyst 27.0, pinned by
    /// AdaptiveImageGlyphTests.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { NSAdaptiveImageGlyph(imageContent: content.data) ?? self }

    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the identifier and the image file, under the system's keys.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(content.identifier as NSString, forKey: "NS.contentIdentifier")
        coder.encode(content.data as NSData, forKey: "NS.imageContent")
    }

    /// The picture for a size at a scale: the smallest that is as high as the size in pixels, or the largest.
    ///
    /// QUIRK: only the height counts, and the offset puts a picture as wide, or as high, as the size in the middle of a square as
    /// long as its longer side. Observed on Mac Catalyst 27.0 with square pictures of 40 to 320 pixels, pinned by
    /// AdaptiveImageGlyphTests.
    @objc(imageForProposedSize:scaleFactor:imageOffset:imageSize:)
    func image(forProposedSize proposedSize: CGSize, scaleFactor: CGFloat, imageOffset: UnsafeMutablePointer<CGPoint>, imageSize: UnsafeMutablePointer<CGSize>) -> CGImage? {
        let heights = (0..<CGImageSourceGetCount(content.source)).map { index -> (index: Int, height: CGFloat) in
            let properties = CGImageSourceCopyPropertiesAtIndex(content.source, index, nil) as? [String: Any]
            return (index, CGFloat((properties?[kCGImagePropertyPixelHeight as String] as? NSNumber)?.doubleValue ?? 0))
        }.sorted { $0.height < $1.height }
        let side = max(proposedSize.width, proposedSize.height)
        imageOffset.pointee = CGPoint(x: (side - proposedSize.width) / 2, y: (side - proposedSize.height) / 2)
        imageSize.pointee = proposedSize
        let enough = heights.first { $0.height >= proposedSize.height * scaleFactor } ?? heights.last
        return enough.flatMap { CGImageSourceCreateImageAtIndex(content.source, $0.index, nil) }
    }
}
