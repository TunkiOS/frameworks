import CommonCrypto
import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

// An adaptive image glyph keeps HEIC data holding the picture at several
// sizes (its strikes). The identifier is a digest of the data, so equal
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

/// The SHA-256 digest of the data, in hexadecimal.
private func digest(_ data: Data) -> String {
    var bytes = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
    data.withUnsafeBytes { _ = CC_SHA256($0.baseAddress, CC_LONG(data.count), &bytes) }
    return bytes.map { String(format: "%02x", $0) }.joined()
}

@objc @implementation
extension NSAdaptiveImageGlyph {
    @nonobjc private var content = NSData()
    @nonobjc private var identifier = ""
    @nonobjc private var summary = ""

    /// QUIRK: data that is not a HEIC image of several strikes makes no glyph: other bytes, a PNG image and a
    /// HEIC image of one picture all give nil; observed on macOS 27.0 and Mac Catalyst 27.0, pinned by
    /// AdaptiveImageGlyphTests.
    @objc(initWithImageContent:) init?(imageContent: Data) {
        guard let strikes = Strikes(imageContent) else { return nil }
        content = imageContent as NSData
        identifier = digest(imageContent)
        summary = strikes.description
        super.init()
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        guard let data = coder.decodeObject(of: NSData.self, forKey: "NSImageContent") as Data?, let strikes = Strikes(data) else { return nil }
        content = data as NSData
        identifier = digest(data)
        summary = strikes.description
        super.init()
    }

    @objc var imageContent: Data { content as Data }
    @objc var contentIdentifier: String { identifier }
    @objc var contentDescription: String { summary }
    /// HEIC.
    @objc class var contentType: UTType { .heic }

    /// A glyph does not change, so it is its own copy.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    @objc class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { coder.encode(content, forKey: "NSImageContent") }

    /// Two glyphs are equal when their data is.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool { (object as? NSAdaptiveImageGlyph)?.content.isEqual(to: content as Data) == true }
    @objc public override var hash: Int { content.hash }

    /// The strike nearest the size asked for, at least as tall when one is; it is drawn as tall as the proposed size.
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
