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

/// The image a texture made from a name reads when first needed, and the part of it the texture shows.
final class SKDeferredTextureSource {
    let image: DeferredImage
    /// The part of the image in pixels from its top left, or nil for all of it.
    let region: Rect?

    init(image: DeferredImage, region: Rect?) {
        self.image = image
        self.region = region
    }
}

/// Finds the images, atlases and archives that SpriteKit's named lookups find in the app's resources.
enum SKContentResources {
    /// The scale of the display with the most pixels to a point, whose `@2x`-style variants are chosen.
    static let displayScale: Int = {
        #if canImport(AppKit) && !targetEnvironment(macCatalyst)
        // Core Graphics answers on any thread, unlike NSScreen.
        var count: UInt32 = 0
        CGGetActiveDisplayList(0, nil, &count)
        var displays = [CGDirectDisplayID](repeating: 0, count: Int(count))
        CGGetActiveDisplayList(count, &displays, &count)
        let scales = displays.compactMap { display -> Int? in
            guard let mode = CGDisplayCopyDisplayMode(display), mode.width > 0 else { return nil }
            return Int((Double(mode.pixelWidth) / Double(mode.width)).rounded())
        }
        return max(scales.max() ?? 1, 1)
        #else
        let read = { @MainActor in Int(UIScreen.main.scale.rounded()) }
        if Thread.isMainThread { return MainActor.assumeIsolated { read() } }
        return DispatchQueue.main.sync { MainActor.assumeIsolated { read() } }
        #endif
    }()

    /// The main bundle's resource folder, searched as the system searches it.
    static var finder: ResourceFinder {
        let folder = Bundle.main.resourceURL ?? Bundle.main.bundleURL
        return ResourceFinder(directories: [folder], scale: displayScale)
    }

    /// Whether the app has an asset catalog, whose images only the platform's image classes read.
    static var hasAssetCatalog: Bool { finder.resource(named: "Assets", extension: "car") != nil }

    /// The placeholder image's texture, shared by every name that finds nothing.
    static let missingTexture: SpriteCore.Texture = TextureStore.shared.register(SceneFileReader.missingImage)

    private static let atlasLock = NSLock()
    nonisolated(unsafe) private static var atlases: [URL: CompiledAtlas] = [:]

    /// The compiled atlas in a folder, read once.
    static func compiledAtlas(at folder: URL) -> CompiledAtlas? {
        atlasLock.lock()
        defer { atlasLock.unlock() }
        if let known = atlases[folder] { return known }
        let atlas = CompiledAtlas(folder: folder)
        atlases[folder] = atlas
        return atlas
    }

    /// The pixels of an image file, premultiplied RGBA.
    static func decode(_ url: URL) -> PixelBuffer? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil) else { return nil }
        return SKTexture.pixelBuffer(of: image)
    }

    /// The image file, read when first needed and shared with every texture of the same file.
    static func image(at url: URL) -> DeferredImage {
        SharedImages.image(forKey: url.standardizedFileURL.path) { decode(url) }
    }

    /// The image a texture of an atlas entry shows, and its part of that image.
    static func source(of entry: CompiledAtlas.Entry, in atlas: CompiledAtlas) -> SKDeferredTextureSource {
        let page = image(at: entry.page)
        guard entry.isTransformed else { return SKDeferredTextureSource(image: page, region: entry.frame) }
        // A turned or trimmed image is cut out of its sheet into pixels of its own.
        let cut = SharedImages.image(forKey: entry.page.standardizedFileURL.path + "#" + entry.fileName) {
            page.pixels.flatMap { atlas.pixels(of: entry, inPage: $0) }
        }
        return SKDeferredTextureSource(image: cut, region: nil)
    }

    /// The image a name finds, read when first needed, and the scale its name declares: a file in the
    /// resources (or at a full path), else an entry of a compiled atlas.
    ///
    /// QUIRK: images inside compiled atlases are found by name, but loose `.atlas` folders are not
    /// read; observed on macOS 27 with `SKTexture(imageNamed:)` and `SKTextureAtlas(named:)`, pinned by
    /// the texture lookup tests in Tests/main.swift.
    static func deferredImage(named name: String) -> (source: SKDeferredTextureSource, scale: Float)? {
        if name.hasPrefix("/") {
            guard FileManager.default.fileExists(atPath: name) else { return nil }
            let url = URL(fileURLWithPath: name)
            return (SKDeferredTextureSource(image: image(at: url), region: nil), Float(ResourceFinder.scale(ofFileName: url.lastPathComponent)))
        }
        let finder = finder
        if let found = finder.image(named: name) {
            return (SKDeferredTextureSource(image: image(at: found.url), region: nil), Float(found.scale))
        }
        for folder in finder.resources(withExtension: "atlasc") {
            guard let atlas = compiledAtlas(at: folder), let entry = atlas.entry(named: name, scale: finder.scale, exact: false) else { continue }
            return (source(of: entry, in: atlas), Float(entry.scale))
        }
        return nil
    }
}
