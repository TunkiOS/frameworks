import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import ImageIO
import SpriteKitPrivate
import SpriteCore
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKTextureAtlas {
    /// The atlas's textures by name.
    @nonobjc final fileprivate var textures: [String: SKTexture] = [:]
    /// Loads the atlas folder of this name from the app's resources.
    @objc(atlasNamed:) convenience init(named name: String) { self.init(); configure(name: name) }
    /// Makes an atlas from a dictionary of texture names to images.
    @objc(atlasWithDictionary:) convenience init(dictionary properties: [String : Any]) { self.init(); configure(dictionary: properties) }
    /// Returns the texture of this name, or the placeholder image when the atlas has none.
    @objc(textureNamed:) func textureNamed(_ name: String) -> SKTexture {
        if let texture = textures[name] { return texture }
        // A name the atlas does not hold gives the placeholder image.
        let placeholder = SKTexture()
        placeholder.engineTexture = TextureStore.shared.register(SceneFileReader.missingImage)
        return placeholder
    }
    /// Calls the handler once the atlases are ready; they are packed when made, so there is nothing to wait for.
    @objc(preloadTextureAtlases:withCompletionHandler:) class func preloadTextureAtlases(_ textureAtlases: [SKTextureAtlas], withCompletionHandler completionHandler: @escaping @Sendable () -> Void) { completionHandler() }
    /// Loads the named atlases and reports any that could not be found.
    @objc(preloadTextureAtlasesNamed:withCompletionHandler:) class func preloadTextureAtlasesNamed(_ atlasNames: [String], withCompletionHandler completionHandler: @escaping @Sendable ((any Error)?, [SKTextureAtlas]) -> Void) {
        var loaded: [SKTextureAtlas] = []
        var failure: (any Error)?
        for name in atlasNames {
            let atlas = SKTextureAtlas()
            if atlas.configure(name: name) { loaded.append(atlas) } else if failure == nil {
                failure = NSError(domain: "SKErrorDomain", code: 1, userInfo: [NSLocalizedDescriptionKey: "Texture atlas \(name) was not found."])
            }
        }
        nonisolated(unsafe) let done = completionHandler
        done(failure, loaded)
    }
    /// Calls the handler once the atlas is ready; it is packed when made.
    @objc(preloadWithCompletionHandler:) func preload(completionHandler: @escaping @Sendable () -> Void) { completionHandler() }
    /// The names of the textures in the atlas, sorted.
    var textureNames: [String] { textures.keys.sorted() }
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
}

extension SKTextureAtlas {
    /// Loads the atlas folder with this name from the app's bundles. Returns whether one was found.
    @discardableResult
    @objc(sk_configureWithName:) final func configure(name: String) -> Bool {
        let base = (name as NSString).deletingPathExtension
        if let url = SKMediaSources.find(base, extension: "atlasc") ?? SKMediaSources.find(base, extension: "atlas"),
           let images = SKTextureAtlas.images(inFolder: url) {
            install(images)
            return true
        }
        return false
    }
    /// Builds the atlas from a dictionary of texture names to images, image file names or image URLs.
    @objc(sk_configureWithDictionary:) final func configure(dictionary: [String: Any]) {
        var images: [String: PixelBuffer] = [:]
        for (name, value) in dictionary {
            var cg: CGImage?
            // A cast to a Core Foundation type always succeeds, so the type is checked first.
            let object = value as AnyObject
            switch value {
            case _ where CFGetTypeID(object) == CGImage.typeID: cg = (object as! CGImage)
            case let url as URL: cg = SKTextureAtlas.decode(url)
            case let file as String:
                cg = SKMediaSources.locate(file).flatMap(SKTextureAtlas.decode)
            default:
                #if canImport(AppKit) && !targetEnvironment(macCatalyst)
                cg = (value as? NSImage)?.cgImage(forProposedRect: nil, context: nil, hints: nil)
                #else
                cg = (value as? UIImage)?.cgImage
                #endif
            }
            if let cg { images[name] = SKTexture.pixelBuffer(of: cg) }
        }
        install(images)
    }
    /// Packs the images into one sheet and makes a texture for each name.
    @nonobjc final private func install(_ images: [String: PixelBuffer]) {
        textures = [:]
        if let packed = AtlasBuilder.pack(images) {
            let sheet = TextureStore.shared.register(packed.image)
            for (name, frame) in packed.frames {
                let texture = SKTexture()
                texture.engineTexture = sheet.subtexture(in: frame)
                textures[name] = texture
            }
        } else {
            // Too many images for one sheet: each keeps its own.
            for (name, image) in images {
                let texture = SKTexture()
                texture.engineTexture = TextureStore.shared.register(image)
                textures[name] = texture
            }
        }
    }
    @nonobjc static func decode(_ url: URL) -> CGImage? {
        guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
        return CGImageSourceCreateImageAtIndex(source, 0, nil)
    }
    /// The name a texture goes by for an image file: the file name without its extension or scale suffix.
    @nonobjc static func textureName(forFile file: String) -> String {
        var name = (file as NSString).deletingPathExtension
        if let range = name.range(of: #"@\dx$"#, options: .regularExpression) { name.removeSubrange(range) }
        return name
    }
    /// The images of an atlas folder: the loose images of a source `.atlas`, or the regions of a compiled `.atlasc`.
    @nonobjc static func images(inFolder url: URL) -> [String: PixelBuffer]? {
        guard let files = try? FileManager.default.contentsOfDirectory(atPath: url.path) else { return nil }
        if url.pathExtension == "atlasc" {
            guard let plist = files.first(where: { $0.hasSuffix(".plist") }),
                  let data = try? Data(contentsOf: url.appendingPathComponent(plist)) else { return nil }
            return try? SceneFileReader.atlasImages(propertyList: data) { file in
                decode(url.appendingPathComponent(file)).map { SKTexture.pixelBuffer(of: $0) }
            }
        }
        // A scaled variant is used only when the plain image is missing.
        var chosen: [String: String] = [:]
        for file in files.sorted() {
            let ext = (file as NSString).pathExtension.lowercased()
            guard ["png", "jpg", "jpeg", "tif", "tiff", "gif", "bmp"].contains(ext) else { continue }
            let name = textureName(forFile: file)
            if chosen[name] == nil || !file.contains("@") { chosen[name] = file }
        }
        var images: [String: PixelBuffer] = [:]
        for (name, file) in chosen {
            if let cg = decode(url.appendingPathComponent(file)) { images[name] = SKTexture.pixelBuffer(of: cg) }
        }
        return images
    }
}
