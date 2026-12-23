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
    /// Gives a velocity field the velocities of a texture, or back its direction with nil.
    ///
    /// QUIRK: observed on macOS 27.0.1 by setting a texture on a field made with a vector and
    /// reading bodies' velocities and the property; pinned by the texture velocity checks in
    /// Tests/main.swift. Setting a texture makes the field use it, setting nil makes it use
    /// `direction` again, and the getter returns nil in both cases.
    var texture: SKTexture? {
        get { nil }
        set {
            switch field.kind {
            case .velocity, .velocityTexture: break
            default: return
            }
            if let newValue {
                guard let pixels = TextureStore.shared.pixels(of: newValue.engineTexture) else { return }
                field.kind = .velocityTexture(pixels)
            } else {
                let sane = directionValue.x.isFinite && abs(directionValue.x) < .greatestFiniteMagnitude
                field.kind = .velocity(sane ? Vector2(directionValue.x, directionValue.y) : .zero)
            }
        }
    }
    @objc(dragField) class func dragField() -> SKFieldNode { made(FieldNode.drag()) }
    @objc(vortexField) class func vortexField() -> SKFieldNode { made(FieldNode.vortex()) }
    @objc(radialGravityField) class func radialGravityField() -> SKFieldNode { made(FieldNode.radialGravity()) }
    @objc(linearGravityFieldWithVector:) class func linearGravityField(withVector direction: vector_float3) -> SKFieldNode {
        made(FieldNode.linearGravity(vector: Vector2(direction.x, direction.y)), direction: direction)
    }
    @objc(velocityFieldWithVector:) class func velocityField(withVector direction: vector_float3) -> SKFieldNode {
        made(FieldNode.velocity(vector: Vector2(direction.x, direction.y)), direction: direction)
    }
    /// A velocity field whose velocities come from the texture's red and green channels.
    ///
    /// QUIRK: a field made this way has a `direction` of `Float.greatestFiniteMagnitude` in each
    /// component, observed on macOS 27.0.1 and pinned by the texture velocity checks in Tests/main.swift.
    @objc(velocityFieldWithTexture:) class func velocityField(with velocityTexture: SKTexture) -> SKFieldNode {
        let node = made(FieldNode.velocity(vector: .zero), direction: vector_float3(repeating: .greatestFiniteMagnitude))
        node.texture = velocityTexture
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
        installEngineNode()
    }
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}

extension SKFieldNode {
    /// A field node of the engine's `field`.
    @nonobjc fileprivate static func made(_ field: FieldNode, direction: vector_float3 = vector_float3()) -> SKFieldNode {
        let node = nodeClass(for: field.kind).init()
        node.install(field)
        node.directionValue = direction
        return node
    }
}

// SpriteKit gives each kind of field a class of its own, which an archive names.
//
// QUIRK: the names are those of the fields each factory makes, observed on macOS 27.0; pinned by the node archive
// checks in Tests/ArchiveTests.swift.

@objc(SKDragFieldNode) final class SKDragFieldNode: SKFieldNode {
    override class var supportsSecureCoding: Bool { true }
    override func installEngineNode() { install(.drag()) }
}
@objc(SKVortexFieldNode) final class SKVortexFieldNode: SKFieldNode {
    override class var supportsSecureCoding: Bool { true }
    override func installEngineNode() { install(.vortex()) }
}
@objc(SKRadialGravityFieldNode) final class SKRadialGravityFieldNode: SKFieldNode {
    override class var supportsSecureCoding: Bool { true }
    override func installEngineNode() { install(.radialGravity()) }
}
@objc(SKLinearGravityFieldNode) final class SKLinearGravityFieldNode: SKFieldNode {
    override class var supportsSecureCoding: Bool { true }
    override func installEngineNode() { install(.linearGravity(vector: .zero)) }
}
@objc(SKVelocityFieldNode) final class SKVelocityFieldNode: SKFieldNode {
    override class var supportsSecureCoding: Bool { true }
    override func installEngineNode() { install(.velocity(vector: .zero)) }
}
@objc(SKNoiseFieldNode) final class SKNoiseFieldNode: SKFieldNode {
    override class var supportsSecureCoding: Bool { true }
    override func installEngineNode() { install(.noise(smoothness: 0, animationSpeed: 0)) }
}
@objc(SKTurbulenceFieldNode) final class SKTurbulenceFieldNode: SKFieldNode {
    override class var supportsSecureCoding: Bool { true }
    override func installEngineNode() { install(.turbulence(smoothness: 0, animationSpeed: 0)) }
}
@objc(SKSpringFieldNode) final class SKSpringFieldNode: SKFieldNode {
    override class var supportsSecureCoding: Bool { true }
    override func installEngineNode() { install(.spring()) }
}
@objc(SKElectricFieldNode) final class SKElectricFieldNode: SKFieldNode {
    override class var supportsSecureCoding: Bool { true }
    override func installEngineNode() { install(.electric()) }
}
@objc(SKMagneticFieldNode) final class SKMagneticFieldNode: SKFieldNode {
    override class var supportsSecureCoding: Bool { true }
    override func installEngineNode() { install(.magnetic()) }
}
/// A field whose force a block gives. The block is not archived, so a field read back pushes nothing.
@objc(SKCustomFieldNode) final class SKCustomFieldNode: SKFieldNode {
    override class var supportsSecureCoding: Bool { true }
    override func installEngineNode() { install(FieldNode.custom { _ in .zero }) }
}

extension SKFieldNode {
    /// The class that stands for fields of the kind.
    @nonobjc final class func nodeClass(for kind: PhysicsField.Kind) -> SKFieldNode.Type {
        switch kind {
        case .drag: SKDragFieldNode.self
        case .vortex: SKVortexFieldNode.self
        case .radialGravity: SKRadialGravityFieldNode.self
        case .linearGravity: SKLinearGravityFieldNode.self
        case .velocity, .velocityTexture: SKVelocityFieldNode.self
        case .noise: SKNoiseFieldNode.self
        case .turbulence: SKTurbulenceFieldNode.self
        case .spring: SKSpringFieldNode.self
        case .electric: SKElectricFieldNode.self
        case .magnetic: SKMagneticFieldNode.self
        case .custom: SKCustomFieldNode.self
        }
    }

    @objc(sk_installEngineNode) override func installEngineNode() {
        // QUIRK: a plain `SKFieldNode()` has no strength or category, a minimum radius of 3.05e-5, and
        // starts disabled (observed on macOS 27.0.1; pinned by the plain field check in Tests/main.swift).
        let plain = FieldNode.custom { _ in .zero }
        plain.strength = 0
        plain.isEnabled = false
        plain.categoryBitMask = []
        plain.minimumRadius = 3.0517578e-5
        install(plain)
    }
}
