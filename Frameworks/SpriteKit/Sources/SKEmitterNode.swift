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
extension SKEmitterNode {
    @objc(advanceSimulationTime:) func advanceSimulationTime(_ sec: TimeInterval) {}
    @objc(resetSimulation) func resetSimulation() {}
    var particleTexture: SKTexture? = nil
    var particleBlendMode: SKBlendMode = SKBlendMode(rawValue: 0)!
    var particleColor: SKColor = SKColor.clear
    var particleColorRedRange: CGFloat = 0
    var particleColorGreenRange: CGFloat = 0
    var particleColorBlueRange: CGFloat = 0
    var particleColorAlphaRange: CGFloat = 0
    var particleColorRedSpeed: CGFloat = 0
    var particleColorGreenSpeed: CGFloat = 0
    var particleColorBlueSpeed: CGFloat = 0
    var particleColorAlphaSpeed: CGFloat = 0
    var particleColorSequence: SKKeyframeSequence? = nil
    var particleColorBlendFactor: CGFloat = 0
    var particleColorBlendFactorRange: CGFloat = 0
    var particleColorBlendFactorSpeed: CGFloat = 0
    var particleColorBlendFactorSequence: SKKeyframeSequence? = nil
    var particlePosition: CGPoint = .zero
    var particlePositionRange: CGVector = .zero
    var particleSpeed: CGFloat = 0
    var particleSpeedRange: CGFloat = 0
    var emissionAngle: CGFloat = 0
    var emissionAngleRange: CGFloat = 0
    var xAcceleration: CGFloat = 0
    var yAcceleration: CGFloat = 0
    var particleBirthRate: CGFloat = 0
    var numParticlesToEmit: UInt = 0
    var particleLifetime: CGFloat = 0
    var particleLifetimeRange: CGFloat = 0
    var particleRotation: CGFloat = 0
    var particleRotationRange: CGFloat = 0
    var particleRotationSpeed: CGFloat = 0
    var particleSize: CGSize = .zero
    var particleScale: CGFloat = 0
    var particleScaleRange: CGFloat = 0
    var particleScaleSpeed: CGFloat = 0
    var particleScaleSequence: SKKeyframeSequence? = nil
    var particleAlpha: CGFloat = 0
    var particleAlphaRange: CGFloat = 0
    var particleAlphaSpeed: CGFloat = 0
    var particleAlphaSequence: SKKeyframeSequence? = nil
    var particleAction: SKAction? = nil
    var fieldBitMask: UInt32 = 0
    weak var targetNode: SKNode?
    var shader: SKShader? = nil
    @nonobjc private var _attributeValues: [String : SKAttributeValue] = [:]
    public override var attributeValues: [String : SKAttributeValue] { get { _attributeValues } set { _attributeValues = newValue } }
    @objc(valueForAttributeNamed:) public override func value(forAttributeNamed key: String) -> SKAttributeValue? { nil }
    @objc(setValue:forAttributeNamed:) public override func setValue(_ value: SKAttributeValue, forAttribute key: String) {}
    var particleZPosition: CGFloat = 0
    var particleRenderOrder: SKParticleRenderOrder = SKParticleRenderOrder(rawValue: 0)!
    var particleZPositionRange: CGFloat = 0
    var particleZPositionSpeed: CGFloat = 0
    @objc(init) public required override init() { super.init() }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
