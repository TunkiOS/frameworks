import Foundation
import CoreGraphics
import AVFoundation
import CoreImage
#if !targetEnvironment(macCatalyst)
import GLKit
#endif
import SpriteKitPrivate
import SpriteCore
import SpriteGraph
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKSpriteNode {
    @nonobjc final private var sprite: SpriteGraph.Sprite { engineNode as! SpriteGraph.Sprite }
    @nonobjc final private var textureReference: SKTexture?
    @nonobjc final private var normalTextureReference: SKTexture?
    @nonobjc final private var shaderReference: SKShader?
    @nonobjc final private var warpReference: SKWarpGeometry?
    @nonobjc final private var blendModeValue: Int = 0
    @nonobjc final private func install(_ sprite: SpriteGraph.Sprite) {
        sprite.owner = self
        engineNode = sprite
    }
    @objc(spriteNodeWithTexture:size:) convenience init(texture: SKTexture?, size: CGSize) { self.init(texture: texture, color: SKColor.white, size: size) }
    @objc(spriteNodeWithTexture:normalMap:) convenience init(texture: SKTexture?, normalMap: SKTexture?) {
        self.init(texture: texture)
        normalTexture = normalMap
    }
    @objc(spriteNodeWithImageNamed:normalMapped:) convenience init(imageNamed name: String, normalMapped generateNormalMap: Bool) {
        self.init(imageNamed: name)
        if generateNormalMap { normalTexture = texture?.generatingNormalMap() }
    }
    @objc(initWithTexture:color:size:) init(texture: SKTexture?, color: SKColor, size: CGSize) {
        super.init()
        textureReference = texture
        install(SpriteGraph.Sprite(texture: texture.map { $0.engineTexture }, color: color.engine, size: size.vector))
    }
    @objc(initWithTexture:) convenience init(texture: SKTexture?) {
        self.init(texture: texture, color: SKColor.white, size: texture?.size() ?? .zero)
    }
    @objc(initWithImageNamed:) convenience init(imageNamed name: String) { self.init(texture: SKTexture(imageNamed: name)) }
    @objc(initWithColor:size:) convenience init(color: SKColor, size: CGSize) {
        self.init(texture: nil, color: color, size: size)
        sprite.colorBlendFactor = 1
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        install(SpriteGraph.Sprite(texture: nil, color: .white, size: .zero))
    }
    var texture: SKTexture? {
        get { textureReference }
        set {
            textureReference = newValue
            sprite.texture = newValue?.engineTexture
        }
    }
    var normalTexture: SKTexture? {
        get { normalTextureReference }
        set {
            normalTextureReference = newValue
            sprite.normalTexture = newValue?.engineTexture
        }
    }
    var lightingBitMask: UInt32 { get { sprite.lightingBitMask } set { sprite.lightingBitMask = newValue } }
    var shadowCastBitMask: UInt32 { get { sprite.shadowCastBitMask } set { sprite.shadowCastBitMask = newValue } }
    var shadowedBitMask: UInt32 { get { sprite.shadowedBitMask } set { sprite.shadowedBitMask = newValue } }
    var centerRect: CGRect {
        get {
            let rect = sprite.centerRect
            return CGRect(x: CGFloat(rect.origin.x), y: CGFloat(1 - rect.origin.y - rect.size.y), width: CGFloat(rect.size.x), height: CGFloat(rect.size.y))
        }
        set {
            sprite.centerRect = Rect(x: Float(newValue.minX), y: Float(1 - newValue.maxY), width: Float(newValue.width), height: Float(newValue.height))
        }
    }
    var colorBlendFactor: CGFloat { get { CGFloat(sprite.colorBlendFactor) } set { sprite.colorBlendFactor = Float(min(max(newValue, 0), 1)) } }
    var color: SKColor { get { SKColor(engine: sprite.color) } set { sprite.color = newValue.engine } }
    var blendMode: SKBlendMode {
        get { SKBlendMode(rawValue: blendModeValue)! }
        set {
            blendModeValue = newValue.rawValue
            switch newValue.rawValue {
            case 1: sprite.blendMode = .add
            case 3: sprite.blendMode = .multiply
            case 5: sprite.blendMode = .screen
            case 6: sprite.blendMode = .replace
            default: sprite.blendMode = .alpha
            }
        }
    }
    var anchorPoint: CGPoint { get { CGPoint(sprite.anchorPoint) } set { sprite.anchorPoint = newValue.vector } }
    var size: CGSize { get { CGSize(sprite.size) } set { sprite.size = newValue.vector } }
    @objc(scaleToSize:) func scale(to size: CGSize) { sprite.size = size.vector }
    var shader: SKShader? { get { shaderReference } set { shaderReference = newValue } }
    @nonobjc private var _attributeValues: [String : SKAttributeValue] = [:]
    public override var attributeValues: [String : SKAttributeValue] { get { _attributeValues } set { _attributeValues = newValue } }
    @objc(valueForAttributeNamed:) public override func value(forAttributeNamed key: String) -> SKAttributeValue? { _attributeValues[key] }
    @objc(setValue:forAttributeNamed:) public override func setValue(_ value: SKAttributeValue, forAttribute key: String) { _attributeValues[key] = value }
    @objc(init) public required override init() {
        super.init()
        install(SpriteGraph.Sprite(texture: nil, color: .white, size: .zero))
    }
    var warpGeometry: SKWarpGeometry? { get { warpReference } set { warpReference = newValue } }
    var subdivisionLevels: Int { get { sprite.subdivisionLevels } set { sprite.subdivisionLevels = newValue } }
}
