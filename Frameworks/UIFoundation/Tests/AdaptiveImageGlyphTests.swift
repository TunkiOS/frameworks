import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers
import UIFoundation

/// Image data of a kind: a square picture at each of the sizes, with the names given.
private func imageData(_ type: UTType, sizes: [Int], names: [CFString: String] = [:]) -> Data? {
    let data = NSMutableData()
    guard let destination = CGImageDestinationCreateWithData(data, type.identifier as CFString, sizes.count, nil) else { return nil }
    for size in sizes {
        guard let context = CGContext(data: nil, width: size, height: size, bitsPerComponent: 8, bytesPerRow: 0, space: CGColorSpaceCreateDeviceRGB(),
                                      bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue), let image = context.makeImage() else { return nil }
        CGImageDestinationAddImage(destination, image, names.isEmpty ? nil : [kCGImagePropertyTIFFDictionary: names] as CFDictionary)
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

    // What makes one is its name, in the file's TIFF properties: measured on Mac Catalyst 27.0, as everything below.
    let name = kCGImagePropertyTIFFDocumentName, says = kCGImagePropertyTIFFImageDescription
    for type in [UTType.png, .tiff, .jpeg] {
        guard let data = imageData(type, sizes: [4], names: [name: "a dot in \(type.identifier)", says: "a dot"]) else { check(false, "\(type) can be written"); continue }
        let glyph = NSAdaptiveImageGlyph(imageContent: data)
        check(glyph?.contentIdentifier == "a dot in \(type.identifier)" && glyph?.contentDescription == "a dot" && glyph?.imageContent == data, "a named \(type) picture makes a glyph")
    }
    if let unnamed = imageData(.png, sizes: [2], names: [says: "a dot"]), let empty = imageData(.png, sizes: [2], names: [name: "", says: "a dot"]),
       let silent = imageData(.png, sizes: [2], names: [name: "silent"]) {
        check(NSAdaptiveImageGlyph(imageContent: unnamed) == nil && NSAdaptiveImageGlyph(imageContent: empty) == nil, "a description alone makes no glyph")
        check(NSAdaptiveImageGlyph(imageContent: silent)?.contentDescription == "", "a name alone does")
    }
    guard let data = imageData(.tiff, sizes: [320, 64, 96, 40, 160], names: [name: "strikes", says: "many"]), let glyph = NSAdaptiveImageGlyph(imageContent: data),
          let other = imageData(.tiff, sizes: [40], names: [name: "strikes", says: "one"]).flatMap({ NSAdaptiveImageGlyph(imageContent: $0) }) else {
        check(false, "a TIFF file of several pictures makes a glyph")
        return
    }
    check(other !== glyph && other.contentDescription == "many" && other.imageContent == data && !other.isEqual(glyph), "a name stands for the first content that had it")
    let copied = glyph.copy() as? NSAdaptiveImageGlyph
    check(copied !== glyph && copied?.contentIdentifier == "strikes" && copied?.isEqual(glyph) == false, "a copy is another glyph")
    let read = (try? NSKeyedArchiver.archivedData(withRootObject: glyph, requiringSecureCoding: true)).flatMap { try? NSKeyedUnarchiver.unarchivedObject(ofClass: NSAdaptiveImageGlyph.self, from: $0) }
    check(read?.contentIdentifier == "strikes" && read?.contentDescription == "many" && read?.imageContent == data, "a glyph is read back from its archive")
    func picture(_ width: CGFloat, _ height: CGFloat, _ scale: CGFloat) -> String {
        var offset = CGPoint(x: 7, y: 7), size = CGSize(width: 7, height: 7)
        let image = glyph.image(forProposedSize: CGSize(width: width, height: height), scaleFactor: scale, imageOffset: &offset, imageSize: &size)
        return "\(image?.width ?? 0) \(Int(offset.x)) \(Int(offset.y)) \(Int(size.width)) \(Int(size.height))"
    }
    check([picture(20, 20, 2), picture(20, 20, 3), picture(50, 50, 1), picture(50, 50, 2), picture(400, 400, 1), picture(20, 40, 2), picture(40, 20, 2), picture(0, 0, 1)]
          == ["40 0 0 20 20", "64 0 0 20 20", "64 0 0 50 50", "160 0 0 50 50", "320 0 0 400 400", "96 10 0 20 40", "40 0 10 40 20", "40 0 0 0 0"],
          "the picture is the smallest that is high enough")
}
