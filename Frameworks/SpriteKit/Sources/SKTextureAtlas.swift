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

/// Atlases read by name, so a name gives the same atlas each time.
nonisolated(unsafe) private var namedAtlases: [String: SKTextureAtlas] = [:]
private let namedAtlasLock = NSLock()

@objc @implementation
extension SKTextureAtlas {
    /// The atlas's textures by the names it lists, made when first asked for.
    @nonobjc final var textures: [String: SKTexture] = [:]
    /// The name the atlas was asked for by, if any.
    @nonobjc final var atlasName: String? = nil
    /// The compiled atlas the textures come from, for an atlas loaded by name.
    @nonobjc final fileprivate var compiled: CompiledAtlas? = nil
    /// Loads the compiled atlas of this name from the app's resources; the same name gives the same atlas.
    ///
    /// QUIRK: an atlas that is found is kept and given again for its name, while a name that finds
    /// none gives a new empty atlas each time; observed on macOS 27, pinned by the atlas tests in Tests/main.swift.
    @objc(atlasNamed:) convenience init(named name: String) { self.init(); configure(name: name) }
    /// Makes an atlas from a dictionary of texture names to images.
    @objc(atlasWithDictionary:) convenience init(dictionary properties: [String : Any]) { self.init(); configure(dictionary: properties) }
    /// Returns the texture of this name, or the placeholder image when the atlas has none.
    ///
    /// A listed name is found as it is; otherwise the extension and a scale suffix may be left out,
    /// and the variant of the display's scale is chosen.
    @objc(textureNamed:) func textureNamed(_ name: String) -> SKTexture {
        let listed = compiled.map { $0.entries.map(\.fileName) } ?? Array(textures.keys)
        if let match = TextureNames.match(name, in: listed, scale: SKContentResources.displayScale) {
            if let texture = textures[match] { return texture }
            if let compiled, let entry = compiled.entry(named: match, scale: SKContentResources.displayScale) {
                let texture = SKTexture()
                texture.deferredSource = SKContentResources.source(of: entry, in: compiled)
                texture.pointScale = Float(entry.scale)
                if let atlasName { texture.atlasPlace = (atlasName, match) }
                textures[match] = texture
                return texture
            }
        }
        let placeholder = SKTexture()
        placeholder.engineTexture = SKContentResources.missingTexture
        return placeholder
    }
    /// Reads the atlases' images now, then calls the handler.
    @objc(preloadTextureAtlases:withCompletionHandler:) class func preloadTextureAtlases(_ textureAtlases: [SKTextureAtlas], withCompletionHandler completionHandler: @escaping @Sendable () -> Void) {
        for atlas in textureAtlases { atlas.readAll() }
        completionHandler()
    }
    /// Loads the named atlases, reads their images and hands them to the handler.
    ///
    /// QUIRK: a name that finds no atlas gives an empty one and no error; observed on macOS 27,
    /// pinned by the atlas tests in Tests/main.swift.
    @objc(preloadTextureAtlasesNamed:withCompletionHandler:) class func preloadTextureAtlasesNamed(_ atlasNames: [String], withCompletionHandler completionHandler: @escaping @Sendable ((any Error)?, [SKTextureAtlas]) -> Void) {
        let loaded = atlasNames.map { SKTextureAtlas.shared(named: $0) }
        for atlas in loaded { atlas.readAll() }
        nonisolated(unsafe) let done = completionHandler
        done(nil, loaded)
    }
    /// Reads the atlas's images now, then calls the handler.
    @objc(preloadWithCompletionHandler:) func preload(completionHandler: @escaping @Sendable () -> Void) {
        readAll()
        completionHandler()
    }
    /// The names the atlas lists, sorted; a compiled atlas's keep their extensions and scale suffixes.
    var textureNames: [String] { compiled?.textureNames ?? textures.keys.sorted() }
    @objc(init) public required override init() { super.init() }
    /// Reads the atlas's name, or its textures when it has none.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        readArchive(coder)
    }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    /// Writes the atlas's name, or its textures when it has none.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { writeArchive(coder) }
}

extension SKTextureAtlas {
    /// Loads the compiled atlas with this name (`name`, `name.atlasc`) from the app's resources, or the one
    /// read for the name before. Returns whether one was found.
    @discardableResult
    @objc(sk_configureWithName:) final func configure(name: String) -> Bool {
        atlasName = name
        let base = (name as NSString).pathExtension == "atlasc" ? (name as NSString).deletingPathExtension : name
        guard let folder = SKContentResources.finder.resource(named: base, extension: "atlasc"),
              let atlas = SKContentResources.compiledAtlas(at: folder) else { return false }
        compiled = atlas
        return true
    }
    /// The atlas found for a name before, or a new one, kept when the name finds an atlas.
    @objc(sk_sharedAtlasNamed:) final class func shared(named name: String) -> SKTextureAtlas {
        namedAtlasLock.lock()
        defer { namedAtlasLock.unlock() }
        if let known = namedAtlases[name] { return known }
        let atlas = self.init()
        if atlas.configure(name: name) { namedAtlases[name] = atlas }
        return atlas
    }
    /// Reads every image of the atlas.
    @nonobjc final fileprivate func readAll() {
        for name in textureNames { textureNamed(name).resolveDeferred() }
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
}
