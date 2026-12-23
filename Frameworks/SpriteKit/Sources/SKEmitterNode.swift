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
import SpritePhysics
#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit
#else
import UIKit
#endif

@objc @implementation
extension SKEmitterNode {
    @nonobjc final fileprivate var emitter: SpriteGraph.ParticleEmitter { engineNode as! SpriteGraph.ParticleEmitter }
    @nonobjc final fileprivate var textureReference: SKTexture?
    @nonobjc final fileprivate var colorReference: SKColor = SKColor(engine: EmitterSettings.defaultParticleColor)
    @nonobjc final fileprivate var blendModeValue: Int = 0
    @nonobjc final fileprivate var colorSequenceReference: SKKeyframeSequence?
    @nonobjc final fileprivate var blendFactorSequenceReference: SKKeyframeSequence?
    @nonobjc final fileprivate var scaleSequenceReference: SKKeyframeSequence?
    @nonobjc final fileprivate var alphaSequenceReference: SKKeyframeSequence?
    @nonobjc final fileprivate var actionReference: SKAction?
    @nonobjc final fileprivate var shaderReference: SKShader?
    @nonobjc final fileprivate var renderOrderValue: UInt = 0
    @nonobjc final fileprivate var fieldMaskValue: UInt32 = 0
    @nonobjc final fileprivate var zRangeValue: CGFloat = 0
    @nonobjc final fileprivate var zSpeedValue: CGFloat = 0
    @objc(advanceSimulationTime:) func advanceSimulationTime(_ sec: TimeInterval) {
        guard sec > 0, sec.isFinite else { return }
        emitter.advanceSimulationTime(.seconds(sec))
    }
    @objc(resetSimulation) func resetSimulation() { emitter.resetSimulation() }
    var particleTexture: SKTexture? {
        get { textureReference }
        set { textureReference = newValue; emitter.particleTexture = newValue?.engineTexture }
    }
    var particleBlendMode: SKBlendMode {
        get { SKBlendMode(rawValue: blendModeValue) ?? SKBlendMode(rawValue: 0)! }
        set { blendModeValue = newValue.rawValue; emitter.particleBlendMode = engineBlendMode(newValue.rawValue) }
    }
    var particleColor: SKColor {
        get { colorReference }
        set { colorReference = newValue; emitter.particleColor = newValue.engine }
    }
    var particleColorRedRange: CGFloat { get { CGFloat(emitter.particleColorRedRange) } set { emitter.particleColorRedRange = Float(newValue) } }
    var particleColorGreenRange: CGFloat { get { CGFloat(emitter.particleColorGreenRange) } set { emitter.particleColorGreenRange = Float(newValue) } }
    var particleColorBlueRange: CGFloat { get { CGFloat(emitter.particleColorBlueRange) } set { emitter.particleColorBlueRange = Float(newValue) } }
    var particleColorAlphaRange: CGFloat { get { CGFloat(emitter.particleColorAlphaRange) } set { emitter.particleColorAlphaRange = Float(newValue) } }
    var particleColorRedSpeed: CGFloat { get { CGFloat(emitter.particleColorRedSpeed) } set { emitter.particleColorRedSpeed = Float(newValue) } }
    var particleColorGreenSpeed: CGFloat { get { CGFloat(emitter.particleColorGreenSpeed) } set { emitter.particleColorGreenSpeed = Float(newValue) } }
    var particleColorBlueSpeed: CGFloat { get { CGFloat(emitter.particleColorBlueSpeed) } set { emitter.particleColorBlueSpeed = Float(newValue) } }
    var particleColorAlphaSpeed: CGFloat { get { CGFloat(emitter.particleColorAlphaSpeed) } set { emitter.particleColorAlphaSpeed = Float(newValue) } }
    var particleColorBlendFactor: CGFloat { get { CGFloat(emitter.particleColorBlendFactor) } set { emitter.particleColorBlendFactor = Float(newValue) } }
    var particleColorBlendFactorRange: CGFloat { get { CGFloat(emitter.particleColorBlendFactorRange) } set { emitter.particleColorBlendFactorRange = Float(newValue) } }
    var particleColorBlendFactorSpeed: CGFloat { get { CGFloat(emitter.particleColorBlendFactorSpeed) } set { emitter.particleColorBlendFactorSpeed = Float(newValue) } }
    var particleSpeed: CGFloat { get { CGFloat(emitter.particleSpeed) } set { emitter.particleSpeed = Float(newValue) } }
    var particleSpeedRange: CGFloat { get { CGFloat(emitter.particleSpeedRange) } set { emitter.particleSpeedRange = Float(newValue) } }
    var emissionAngle: CGFloat { get { CGFloat(emitter.emissionAngle) } set { emitter.emissionAngle = Float(newValue) } }
    var emissionAngleRange: CGFloat { get { CGFloat(emitter.emissionAngleRange) } set { emitter.emissionAngleRange = Float(newValue) } }
    var xAcceleration: CGFloat { get { CGFloat(emitter.xAcceleration) } set { emitter.xAcceleration = Float(newValue) } }
    var yAcceleration: CGFloat { get { CGFloat(emitter.yAcceleration) } set { emitter.yAcceleration = Float(newValue) } }
    var particleBirthRate: CGFloat { get { CGFloat(emitter.particleBirthRate) } set { emitter.particleBirthRate = Float(newValue) } }
    var particleLifetime: CGFloat { get { CGFloat(emitter.particleLifetime) } set { emitter.particleLifetime = Float(newValue) } }
    var particleLifetimeRange: CGFloat { get { CGFloat(emitter.particleLifetimeRange) } set { emitter.particleLifetimeRange = Float(newValue) } }
    var particleRotation: CGFloat { get { CGFloat(emitter.particleRotation) } set { emitter.particleRotation = Float(newValue) } }
    var particleRotationRange: CGFloat { get { CGFloat(emitter.particleRotationRange) } set { emitter.particleRotationRange = Float(newValue) } }
    var particleRotationSpeed: CGFloat { get { CGFloat(emitter.particleRotationSpeed) } set { emitter.particleRotationSpeed = Float(newValue) } }
    var particleScale: CGFloat { get { CGFloat(emitter.particleScale) } set { emitter.particleScale = Float(newValue) } }
    var particleScaleRange: CGFloat { get { CGFloat(emitter.particleScaleRange) } set { emitter.particleScaleRange = Float(newValue) } }
    var particleScaleSpeed: CGFloat { get { CGFloat(emitter.particleScaleSpeed) } set { emitter.particleScaleSpeed = Float(newValue) } }
    var particleAlpha: CGFloat { get { CGFloat(emitter.particleAlpha) } set { emitter.particleAlpha = Float(newValue) } }
    var particleAlphaRange: CGFloat { get { CGFloat(emitter.particleAlphaRange) } set { emitter.particleAlphaRange = Float(newValue) } }
    var particleAlphaSpeed: CGFloat { get { CGFloat(emitter.particleAlphaSpeed) } set { emitter.particleAlphaSpeed = Float(newValue) } }
    var particleZPosition: CGFloat { get { CGFloat(emitter.particleZPosition) } set { emitter.particleZPosition = Float(newValue) } }
    var particleColorSequence: SKKeyframeSequence? {
        get { colorSequenceReference }
        set { colorSequenceReference = newValue; emitter.particleColorSequence = newValue?.engineColorSequence() }
    }
    var particleColorBlendFactorSequence: SKKeyframeSequence? {
        get { blendFactorSequenceReference }
        set { blendFactorSequenceReference = newValue; emitter.particleColorBlendFactorSequence = newValue?.engineFloatSequence() }
    }
    var particleScaleSequence: SKKeyframeSequence? {
        get { scaleSequenceReference }
        set { scaleSequenceReference = newValue; emitter.particleScaleSequence = newValue?.engineFloatSequence() }
    }
    var particleAlphaSequence: SKKeyframeSequence? {
        get { alphaSequenceReference }
        set { alphaSequenceReference = newValue; emitter.particleAlphaSequence = newValue?.engineFloatSequence() }
    }
    var particlePosition: CGPoint { get { CGPoint(emitter.particlePosition) } set { emitter.particlePosition = newValue.vector } }
    var particlePositionRange: CGVector {
        get { CGVector(dx: CGFloat(emitter.particlePositionRange.x), dy: CGFloat(emitter.particlePositionRange.y)) }
        set { emitter.particlePositionRange = newValue.vector }
    }
    var numParticlesToEmit: UInt {
        get { EmitterSettings.particlesToEmit(engine: emitter.numParticlesToEmit) }
        set { emitter.numParticlesToEmit = Int(clamping: newValue) }
    }
    var particleSize: CGSize {
        get { CGSize(EmitterSettings.particleSize(engine: emitter.particleSize)) }
        set { emitter.particleSize = EmitterSettings.engineParticleSize(newValue.vector) }
    }
    /// Each new particle runs the engine form of this action.
    var particleAction: SKAction? { get { actionReference } set { actionReference = newValue; emitter.particleAction = newValue?.engineAction } }
    var fieldBitMask: UInt32 {
        get { fieldMaskValue }
        set { fieldMaskValue = newValue; emitter.fieldBitMask = PhysicsCategory(rawValue: newValue) }
    }
    weak var targetNode: SKNode? {
        didSet { emitter.targetNode = targetNode?.engineNode }
    }
    var shader: SKShader? {
        get { shaderReference }
        set { shaderReference = newValue; emitter.shader = newValue?.engineShader }
    }
    @nonobjc private var _attributeValues: [String : SKAttributeValue] = [:]
    public override var attributeValues: [String : SKAttributeValue] {
        get { _attributeValues }
        set { _attributeValues = newValue; emitter.attributeValues = newValue.engineValues }
    }
    var particleRenderOrder: SKParticleRenderOrder {
        get { SKParticleRenderOrder(rawValue: renderOrderValue) ?? SKParticleRenderOrder(rawValue: 0)! }
        set {
            renderOrderValue = newValue.rawValue
            emitter.particleRenderOrder = EmitterSettings.renderOrder(code: newValue.rawValue)
        }
    }
    var particleZPositionRange: CGFloat { get { zRangeValue } set { zRangeValue = newValue; emitter.particleZPositionRange = Float(newValue) } }
    var particleZPositionSpeed: CGFloat { get { zSpeedValue } set { zSpeedValue = newValue; emitter.particleZPositionSpeed = Float(newValue) } }
    @objc(init) public required override init() {
        super.init()
        install()
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}

extension SKEmitterNode {
    /// Replaces the engine node with an emitter that starts with the values SpriteKit's emitters have.
    @nonobjc final fileprivate func install() {
        let node = SpriteGraph.ParticleEmitter()
        node.retainedOwner = self
        EmitterSettings.applyDefaults(to: node)
        engineNode = node
    }

    /// The number of particles alive, for tests.
    @objc(sk_particleCount) final func particleCount() -> Int { emitter.particleCount }
}

extension SKEmitterNode {
    @objc(sk_installEngineNode) override func installEngineNode() { install() }
}
