import Foundation
import CoreGraphics
import ImageIO
import SpriteKitPrivate
import SpriteCore
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

// Textures in archives: a named image, or one of a named atlas, is kept by its name, any other by its pixels.
//
// QUIRK: the keys are those SpriteKit writes, observed on macOS 27.0 by archiving textures made from a name, from
// data and from a part of another; pinned by the texture archive checks in Tests/ArchiveTests.swift. SpriteKit loses the image
// of a part of an unnamed texture; here the part keeps its own pixels.
extension SKTexture {
    @nonobjc final func writeArchive(_ coder: NSCoder) {
        let isNamed = imageName != nil || atlasPlace != nil
        coder.encode(imageName ?? atlasPlace?.name, forKey: "_imgName")
        coder.encode(atlasPlace?.name, forKey: "_subTextureName")
        coder.encode(atlasPlace?.atlas, forKey: "_originalAtlasName")
        coder.encode(filtering, forKey: "_filteringMode")
        for key in ["_isCapture", "_isFlipped", "_isPath", "_isRotated", "_disableAlpha"] { coder.encode(false, forKey: key) }
        coder.encode(!isNamed, forKey: "_isData")
        coder.archiveValue(CGPoint.zero, forKey: "_cropOffset")
        coder.archiveValue(CGPoint(x: 1, y: 1), forKey: "_cropScale")
        coder.archiveValue(isNamed ? imagePart : CGRect(x: 0, y: 0, width: 1, height: 1), forKey: "_textRect")
        // An image that is only named is not read to be archived.
        let pixels = deferredSource == nil && storedTexture.id != .none ? storedTexture.size : .zero
        coder.archiveValue(CGSize(pixels), forKey: "_pixelSize")
        coder.archiveValue(CGSize(pixels / pointScale), forKey: "_size")
        if !isNamed, let data = imageData() { coder.encode(data, forKey: "_imageData") }
    }

    @nonobjc final func readArchive(_ coder: NSCoder) {
        let whole = SKTexture()
        if let atlas = coder.string("_originalAtlasName"), let name = coder.string("_subTextureName") {
            let found = SKTextureAtlas.shared(named: atlas).textureNamed(name)
            whole.deferredSource = found.deferredSource
            whole.storedTexture = found.storedTexture
            whole.pointScale = found.pointScale
            whole.atlasPlace = (atlas, name)
        } else if let name = coder.string("_imgName") {
            whole.configure(imageNamed: name)
        } else if let data = coder.decodeObject(of: NSData.self, forKey: "_imageData"),
                  let source = CGImageSourceCreateWithData(data, nil), let image = CGImageSourceCreateImageAtIndex(source, 0, nil) {
            whole.configure(cgImage: image)
            let points = coder.sizeValue("_size").width
            if points > 0 { whole.pointScale = Float(CGFloat(image.width) / points) }
        }
        let unit = CGRect(x: 0, y: 0, width: 1, height: 1), part = coder.rectValue("_textRect", unit)
        if part != unit, !part.isEmpty {
            configure(rect: part, in: whole)
        } else {
            // The image stays unread until it is needed.
            deferredSource = whole.deferredSource
            storedTexture = whole.storedTexture
            pointScale = whole.pointScale
            imageName = whole.imageName
            atlasPlace = whole.atlasPlace
        }
        filteringMode = SKTextureFilteringMode(rawValue: coder.integer("_filteringMode", 1)) ?? .linear
    }

    /// The part of the image the texture shows, as a PNG file.
    @nonobjc private final func imageData() -> NSData? {
        guard engineTexture.id != .none else { return nil }
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data, "public.png" as CFString, 1, nil) else { return nil }
        CGImageDestinationAddImage(destination, cgImage(), nil)
        return CGImageDestinationFinalize(destination) ? data : nil
    }
}
