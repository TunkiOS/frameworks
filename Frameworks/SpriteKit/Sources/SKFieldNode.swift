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
extension SKFieldNode {
    @nonobjc final fileprivate var field: FieldNode { engineNode as! FieldNode }
    @nonobjc final fileprivate var regionReference: SKRegion? = nil
    @nonobjc final fileprivate var textureReference: SKTexture? = nil
    @nonobjc final fileprivate var directionValue: vector_float3 = vector_float3()
    @nonobjc final fileprivate func install(_ field: FieldNode) {
        field.retainedOwner = self
        engineNode = field
    }
    var region: SKRegion? {
        get { regionReference }
        set {
            regionReference = newValue
            field.region = newValue?.value.region ?? .infinite
        }
    }
    var strength: Float { get { field.strength } set { field.strength = newValue } }
    var falloff: Float { get { field.falloff } set { field.falloff = newValue } }
    var minimumRadius: Float { get { field.minimumRadius } set { field.minimumRadius = newValue } }
    @objc(enabled) var isEnabled: Bool { @objc(isEnabled) get { field.isEnabled } @objc(setEnabled:) set { field.isEnabled = newValue } }
    @objc(exclusive) var isExclusive: Bool { @objc(isExclusive) get { field.isExclusive } @objc(setExclusive:) set { field.isExclusive = newValue } }
    var categoryBitMask: UInt32 { get { field.categoryBitMask.rawValue } set { field.categoryBitMask = PhysicsCategory(rawValue: newValue) } }
    var direction: vector_float3 {
        get { directionValue }
        set {
            directionValue = newValue
            field.kind = PhysicsFieldKindMath.kind(field.kind, direction: Vector2(newValue.x, newValue.y))
        }
    }
    var smoothness: Float {
        get { PhysicsFieldKindMath.noise(of: field.kind).smoothness }
        set { field.kind = PhysicsFieldKindMath.kind(field.kind, smoothness: newValue) }
    }
    var animationSpeed: Float {
        get { PhysicsFieldKindMath.noise(of: field.kind).animationSpeed }
        set { field.kind = PhysicsFieldKindMath.kind(field.kind, animationSpeed: newValue) }
    }
    var texture: SKTexture? { get { textureReference } set { textureReference = newValue } }
    @objc(dragField) class func dragField() -> SKFieldNode { made(FieldNode.drag()) }
    @objc(vortexField) class func vortexField() -> SKFieldNode { made(FieldNode.vortex()) }
    @objc(radialGravityField) class func radialGravityField() -> SKFieldNode { made(FieldNode.radialGravity()) }
    @objc(linearGravityFieldWithVector:) class func linearGravityField(withVector direction: vector_float3) -> SKFieldNode {
        made(FieldNode.linearGravity(vector: Vector2(direction.x, direction.y)), direction: direction)
    }
    @objc(velocityFieldWithVector:) class func velocityField(withVector direction: vector_float3) -> SKFieldNode {
        made(FieldNode.velocity(vector: Vector2(direction.x, direction.y)), direction: direction)
    }
    @objc(velocityFieldWithTexture:) class func velocityField(with velocityTexture: SKTexture) -> SKFieldNode {
        // The engine has no field that reads velocities from a texture, so this one pushes with no force.
        let node = made(FieldNode.custom { _ in .zero })
        node.textureReference = velocityTexture
        return node
    }
    @objc(noiseFieldWithSmoothness:animationSpeed:) class func noiseField(withSmoothness smoothness: CGFloat, animationSpeed speed: CGFloat) -> SKFieldNode {
        made(FieldNode.noise(smoothness: Float(smoothness), animationSpeed: Float(speed)))
    }
    @objc(turbulenceFieldWithSmoothness:animationSpeed:) class func turbulenceField(withSmoothness smoothness: CGFloat, animationSpeed speed: CGFloat) -> SKFieldNode {
        made(FieldNode.turbulence(smoothness: Float(smoothness), animationSpeed: Float(speed)))
    }
    @objc(springField) class func springField() -> SKFieldNode { made(FieldNode.spring()) }
    @objc(electricField) class func electricField() -> SKFieldNode { made(FieldNode.electric()) }
    @objc(magneticField) class func magneticField() -> SKFieldNode { made(FieldNode.magnetic()) }
    @objc(customFieldWithEvaluationBlock:) class func customField(evaluationBlock block: @escaping SKFieldForceEvaluator) -> SKFieldNode {
        nonisolated(unsafe) let evaluate = block
        return made(FieldNode.custom { sample in
            let force = evaluate(
                vector_float3(sample.position.x, sample.position.y, 0),
                vector_float3(sample.velocity.x, sample.velocity.y, 0),
                sample.mass, sample.charge, sample.deltaTime)
            return Vector2(force.x, force.y)
        })
    }
    @objc(init) public required override init() {
        super.init()
        // QUIRK: a plain `SKFieldNode()` has no strength or category, a minimum radius of 3.05e-5, and
        // starts disabled (observed on macOS 27.0.1; pinned by the plain field check in Tests/main.swift).
        let plain = FieldNode.custom { _ in .zero }
        plain.strength = 0
        plain.isEnabled = false
        plain.categoryBitMask = []
        plain.minimumRadius = 3.0517578e-5
        install(plain)
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}

extension SKFieldNode {
    /// A field node of the engine's `field`.
    @nonobjc fileprivate static func made(_ field: FieldNode, direction: vector_float3 = vector_float3()) -> SKFieldNode {
        let node = SKFieldNode()
        node.install(field)
        node.directionValue = direction
        return node
    }
}
