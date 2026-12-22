#if os(macOS)
import CoreGraphics
import CryptoKit
import Foundation
import ImageIO
import UniformTypeIdentifiers

// An adaptive image glyph keeps HEIC data holding the picture at several
// sizes (its strikes). Data ImageIO does not read as such an image is
// dropped, as the system drops it: a glyph of it has no content and empty
// strings, and no image. The identifier is a digest of the data, so equal
// content gets the same identifier; the description is the one the image's
// TIFF properties carry.

/// What the image data says about itself.
private struct Strikes {
    var sizes: [CGSize] = []
    var description = ""

    init?(_ data: Data) {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil),
              let type = CGImageSourceGetType(source) as String?, UTType(type)?.conforms(to: .heic) == true,
              CGImageSourceGetCount(source) > 1 else { return nil }
        for index in 0..<CGImageSourceGetCount(source) {
            let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [CFString: Any] ?? [:]
            let width = properties[kCGImagePropertyPixelWidth] as? CGFloat ?? 0
            let height = properties[kCGImagePropertyPixelHeight] as? CGFloat ?? 0
            sizes.append(CGSize(width: width, height: height))
            if description.isEmpty, let tiff = properties[kCGImagePropertyTIFFDictionary] as? [CFString: Any],
               let text = tiff[kCGImagePropertyTIFFImageDescription] as? String {
                description = text
            }
        }
    }
}

@objc @implementation
extension NSAdaptiveImageGlyph {
    private var content = NSData()
    private var identifier = ""
    private var summary = ""

    /// Keeps the data when it is a HEIC image with more than one strike.
    @objc(initWithImageContent:) init(imageContent: Data) {
        if let strikes = Strikes(imageContent) {
            content = imageContent as NSData
            identifier = SHA256.hash(data: imageContent).map { String(format: "%02x", $0) }.joined()
            summary = strikes.description
        }
        super.init()
    }

    /// Reads the data back and checks it again.
    @objc(initWithCoder:) public required init(coder: NSCoder) {
        let data = coder.decodeObject(of: NSData.self, forKey: "NSImageContent") as Data? ?? Data()
        if let strikes = Strikes(data) {
            content = data as NSData
            identifier = SHA256.hash(data: data).map { String(format: "%02x", $0) }.joined()
            summary = strikes.description
        }
        super.init()
    }

    /// The data.
    @objc var imageContent: Data { content as Data }
    /// The digest of the data.
    @objc var contentIdentifier: String { identifier }
    /// The image's own description.
    @objc var contentDescription: String { summary }
    /// HEIC.
    @objc class var contentType: UTType { .heic }

    /// Glyphs are values: a copy is the glyph itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// Glyphs archive securely.
    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the data.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { coder.encode(content, forKey: "NSImageContent") }

    /// Two glyphs are equal when their data is.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool { (object as? NSAdaptiveImageGlyph)?.content.isEqual(to: content as Data) == true }
    /// The hash of the data.
    @objc public override var hash: Int { content.hash }

    /// The strike nearest the size asked for, at least as tall when one is; it is drawn square to the proposed height.
    @objc(imageForProposedSize:scaleFactor:imageOffset:imageSize:)
    func image(forProposedSize proposedSize: CGSize, scaleFactor: CGFloat, imageOffset: UnsafeMutablePointer<CGPoint>, imageSize: UnsafeMutablePointer<CGSize>) -> CGImage? {
        imageOffset.pointee = .zero
        imageSize.pointee = .zero
        guard let strikes = Strikes(content as Data), let source = CGImageSourceCreateWithData(content as CFData, nil) else { return nil }
        let wanted = proposedSize.height * max(scaleFactor, 1)
        let order = strikes.sizes.indices.sorted { strikes.sizes[$0].height < strikes.sizes[$1].height }
        guard let pick = order.first(where: { strikes.sizes[$0].height >= wanted }) ?? order.last,
              let image = CGImageSourceCreateImageAtIndex(source, pick, nil) else { return nil }
        let size = strikes.sizes[pick]
        let aspect = size.height > 0 ? size.width / size.height : 1
        imageSize.pointee = CGSize(width: proposedSize.height * aspect, height: proposedSize.height)
        return image
    }
}
#endif
