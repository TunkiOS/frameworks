import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKTileDefinition {
    /// Makes a definition with one texture, as large as the texture.
    @objc(initWithTexture:) init(texture: SKTexture) {
        super.init()
        textures = [texture]
        size = texture.size()
    }
    /// Makes a definition with one texture drawn at the size.
    @objc(initWithTexture:size:) init(texture: SKTexture, size: CGSize) {
        super.init()
        textures = [texture]
        self.size = size
    }
    /// Makes a definition with a texture and its normal map.
    @objc(initWithTexture:normalTexture:size:) init(texture: SKTexture, normalTexture: SKTexture, size: CGSize) {
        super.init()
        textures = [texture]
        normalTextures = [normalTexture]
        self.size = size
    }
    /// Makes an animated definition from frames shown one after another.
    @objc(initWithTextures:size:timePerFrame:) init(textures: [SKTexture], size: CGSize, timePerFrame: CGFloat) {
        super.init()
        self.textures = textures
        self.size = size
        self.timePerFrame = timePerFrame
    }
    /// Makes an animated definition from frames and their normal maps.
    @objc(initWithTextures:normalTextures:size:timePerFrame:) init(textures: [SKTexture], normalTextures: [SKTexture], size: CGSize, timePerFrame: CGFloat) {
        super.init()
        self.textures = textures
        self.normalTextures = normalTextures
        self.size = size
        self.timePerFrame = timePerFrame
    }
    var textures: [SKTexture] = []
    var normalTextures: [SKTexture] = []
    var userData: NSMutableDictionary? = nil
    var name: String? = nil
    var size: CGSize = .zero
    var timePerFrame: CGFloat = 0
    var placementWeight: UInt = 1
    var rotation: SKTileDefinitionRotation = SKTileDefinitionRotation(rawValue: 0)!
    var flipVertically: Bool = false
    var flipHorizontally: Bool = false
    @objc(init) public required override init() { super.init() }
    /// Reads the definition's textures, size, turn and other settings.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        readArchive(coder)
    }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    /// Writes the definition's textures, size, turn and other settings.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) { writeArchive(coder) }
    /// Returns a definition with the same textures and settings.
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        let copy = SKTileDefinition(textures: textures, normalTextures: normalTextures, size: size, timePerFrame: timePerFrame)
        copy.userData = userData
        copy.name = name
        copy.placementWeight = placementWeight
        copy.rotation = rotation
        copy.flipVertically = flipVertically
        copy.flipHorizontally = flipHorizontally
        return copy
    }
}
