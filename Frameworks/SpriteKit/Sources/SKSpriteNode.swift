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
extension SKSpriteNode {
    @objc(spriteNodeWithTexture:size:) convenience init(texture: SKTexture?, size: CGSize) { self.init() }
    @objc(spriteNodeWithTexture:normalMap:) convenience init(texture: SKTexture?, normalMap: SKTexture?) { self.init() }
    @objc(spriteNodeWithImageNamed:normalMapped:) convenience init(imageNamed name: String, normalMapped generateNormalMap: Bool) { self.init() }
    @objc(initWithTexture:color:size:) init(texture: SKTexture?, color: SKColor, size: CGSize) { super.init() }
    @objc(initWithTexture:) convenience init(texture: SKTexture?) { self.init() }
    @objc(initWithImageNamed:) convenience init(imageNamed name: String) { self.init() }
    @objc(initWithColor:size:) convenience init(color: SKColor, size: CGSize) { self.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
    var texture: SKTexture? = nil
    var normalTexture: SKTexture? = nil
    var lightingBitMask: UInt32 = 0
    var shadowCastBitMask: UInt32 = 0
    var shadowedBitMask: UInt32 = 0
    var centerRect: CGRect = .zero
    var colorBlendFactor: CGFloat = 0
    var color: SKColor = SKColor.clear
    var blendMode: SKBlendMode = SKBlendMode(rawValue: 0)!
    var anchorPoint: CGPoint = CGPoint(x: 0.5, y: 0.5)
    var size: CGSize = .zero
    @objc(scaleToSize:) func scale(to size: CGSize) {}
    var shader: SKShader? = nil
    @nonobjc private var _attributeValues: [String : SKAttributeValue] = [:]
    public override var attributeValues: [String : SKAttributeValue] { get { _attributeValues } set { _attributeValues = newValue } }
    @objc(valueForAttributeNamed:) public override func value(forAttributeNamed key: String) -> SKAttributeValue? { nil }
    @objc(setValue:forAttributeNamed:) public override func setValue(_ value: SKAttributeValue, forAttribute key: String) {}
    @objc(init) public required override init() { super.init() }
    var warpGeometry: SKWarpGeometry?
    var subdivisionLevels: Int = 0
}
