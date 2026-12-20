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
    @objc(initWithTexture:) init(texture: SKTexture) { super.init() }
    @objc(initWithTexture:size:) init(texture: SKTexture, size: CGSize) { super.init() }
    @objc(initWithTexture:normalTexture:size:) init(texture: SKTexture, normalTexture: SKTexture, size: CGSize) { super.init() }
    @objc(initWithTextures:size:timePerFrame:) init(textures: [SKTexture], size: CGSize, timePerFrame: CGFloat) { super.init() }
    @objc(initWithTextures:normalTextures:size:timePerFrame:) init(textures: [SKTexture], normalTextures: [SKTexture], size: CGSize, timePerFrame: CGFloat) { super.init() }
    var textures: [SKTexture] = []
    var normalTextures: [SKTexture] = []
    var userData: NSMutableDictionary? = nil
    var name: String? = nil
    var size: CGSize = .zero
    var timePerFrame: CGFloat = 0
    var placementWeight: UInt = 0
    var rotation: SKTileDefinitionRotation = SKTileDefinitionRotation(rawValue: 0)!
    var flipVertically: Bool = false
    var flipHorizontally: Bool = false
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }
    @objc(supportsSecureCoding) class var supportsSecureCoding: Bool { true }
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
}
