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
    check(NSAdaptiveImageGlyph.contentType == .heic, "a glyph's content is HEIC")
    guard testsThisRepository, let strikes = imageData(.heic, sizes: [8, 16, 32]) else { return }
    // What this repository's class does with several pictures; the system's content format is not published.
    guard let glyph = NSAdaptiveImageGlyph(imageContent: strikes) else {
        check(false, "a HEIC image of several pictures makes a glyph")
        return
    }
    check(glyph.imageContent == strikes && glyph.contentIdentifier.count == 64, "a glyph keeps its data and names it by a digest")
    check(NSAdaptiveImageGlyph(imageContent: strikes)?.isEqual(glyph) == true && NSAdaptiveImageGlyph(imageContent: strikes)?.contentIdentifier == glyph.contentIdentifier,
          "glyphs of the same data are equal and have the same identifier")
    check(glyph.copy() as AnyObject === glyph, "a glyph is its own copy")
    check(roundTrip(glyph)?.isEqual(glyph) == true, "a glyph reads back equal")
    var offset = CGPoint(x: 1, y: 1), size = CGSize.zero
    let image = glyph.image(forProposedSize: CGSize(width: 12, height: 12), scaleFactor: 1, imageOffset: &offset, imageSize: &size)
    check(image?.height == 16 && offset == .zero && size == CGSize(width: 12, height: 12), "the strike at least as tall as asked is drawn at the proposed height")
}
