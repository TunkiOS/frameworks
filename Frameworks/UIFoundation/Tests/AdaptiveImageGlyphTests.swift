import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import UIFoundation

/// Image data of a kind: a square picture at each of the sizes.
private func imageData(_ type: UTType, sizes: [Int]) -> Data? {
    let data = NSMutableData()
    guard let destination = CGImageDestinationCreateWithData(data, type.identifier as CFString, sizes.count, nil) else { return nil }
    for size in sizes {
        guard let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue), let image = context.makeImage() else { return nil }
        CGImageDestinationAddImage(destination, image, nil)
    }
    return CGImageDestinationFinalize(destination) ? data as Data : nil
}

func runAdaptiveImageGlyphTests() {
    check(NSAdaptiveImageGlyph(imageContent: Data("junk".utf8)) == nil, "bytes that are no image make no glyph")
    if let png = imageData(.png, sizes: [2]) {
        check(NSAdaptiveImageGlyph(imageContent: png) == nil, "a PNG image makes no glyph")
    } else {
        check(false, "a PNG image can be written")
    }
    // HEIC is written where the machine has an encoder for it.
    if let heic = imageData(.heic, sizes: [2]) {
        check(NSAdaptiveImageGlyph(imageContent: heic) == nil, "a HEIC image of one picture makes no glyph")
    }
    if let strikes = imageData(.heic, sizes: [8, 16, 32]) {
        check(NSAdaptiveImageGlyph(imageContent: strikes) == nil, "a HEIC image of several pictures makes no glyph")
    }
    check(NSAttributedString.Key.adaptiveImageGlyph.rawValue == "CTAdaptiveImageProvider", "the attribute that holds a glyph has the system's name")
    check(NSAdaptiveImageGlyph.contentType == .heic, "a glyph's content is HEIC")
    let archive = unarchived(NSAdaptiveImageGlyph.self) { $0.encode(Data("junk".utf8) as NSData, forKey: "NSImageContent") }
    check(archive == nil, "an archive of bytes that are no image holds no glyph")
}
