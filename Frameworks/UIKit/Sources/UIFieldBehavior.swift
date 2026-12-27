import Foundation
import CoreGraphics
import UIKitPrivate

@objc @implementation
extension UIFieldBehavior {
    @nonobjc final let fieldRecord = FieldRecord()

    /// Raises: a field needs a kind.
    ///
    /// QUIRK: the exception has a name of its own; observed on Mac Catalyst
    /// 27.0, pinned by runRefusedInitTests.
    @objc override init() {
        refuseInit(Self.self, "Call one of the class methods, such as dragField() or springField().", NSExceptionName("Invalid initialization"))
    }

    /// A field that has yet to get its kind, for the class methods.
    @objc(_compatInitField) private init(unmade: Void) {
        super.init()
    }

    /// Adds an item once.
    @objc(addItem:) func addItem(_ item: any UIDynamicItem) { addListedItem(item) }
    /// Takes an item out.
    @objc(removeItem:) func removeItem(_ item: any UIDynamicItem) { removeListedItem(item) }
    /// The items.
    @objc var items: [any UIDynamicItem] { behaviorRecord.items }

    /// The origin.
    @objc var position: CGPoint {
        get { fieldRecord.position }
        set { fieldRecord.position = newValue; changed() }
    }

    /// Where the field acts.
    @objc var region: UIRegion {
        get { fieldRecord.region ?? UIRegion.infinite }
        set { fieldRecord.region = newValue; changed() }
    }

    /// The strength.
    @objc var strength: CGFloat {
        get { fieldRecord.strength }
        set { fieldRecord.strength = newValue; changed() }
    }

    /// The fall-off exponent.
    @objc var falloff: CGFloat {
        get { fieldRecord.falloff }
        set { fieldRecord.falloff = newValue; changed() }
    }

    /// QUIRK: the minimum radius starts at 25/8192 of a point for every
    /// kind of field; observed on Mac Catalyst 27.0, pinned by
    /// runDynamicsTests.
    @objc var minimumRadius: CGFloat {
        get { fieldRecord.minimumRadius }
        set { fieldRecord.minimumRadius = newValue; changed() }
    }

    /// The direction of linear fields.
    @objc var direction: CGVector {
        get { fieldRecord.direction }
        set { fieldRecord.direction = newValue; changed() }
    }

    /// How smooth noise is.
    @objc var smoothness: CGFloat {
        get { fieldRecord.smoothness }
        set { fieldRecord.smoothness = newValue; changed() }
    }

    /// How fast noise changes.
    @objc var animationSpeed: CGFloat {
        get { fieldRecord.animationSpeed }
        set { fieldRecord.animationSpeed = newValue; changed() }
    }

    /// Drag.
    @objc class func dragField() -> Self { made(.drag) }
    /// Vortex.
    @objc class func vortexField() -> Self { made(.vortex) }

    /// QUIRK: radial gravity starts with a fall-off of 2, the spring field
    /// with -1, the electric and magnetic fields with 1 and the others
    /// with 0; observed on Mac Catalyst 27.0, pinned by runDynamicsTests.
    @objc(radialGravityFieldWithPosition:) class func radialGravityField(position: CGPoint) -> Self {
        let field = made(.radialGravity)
        field.fieldRecord.position = position
        return field
    }

    /// Linear gravity.
    @objc(linearGravityFieldWithVector:) class func linearGravityField(direction: CGVector) -> Self {
        let field = made(.linearGravity)
        field.fieldRecord.direction = direction
        return field
    }

    /// A velocity field.
    @objc(velocityFieldWithVector:) class func velocityField(direction: CGVector) -> Self {
        let field = made(.velocity)
        field.fieldRecord.direction = direction
        return field
    }

    /// Noise.
    @objc(noiseFieldWithSmoothness:animationSpeed:) class func noiseField(smoothness: CGFloat, animationSpeed speed: CGFloat) -> Self {
        let field = made(.noise)
        field.fieldRecord.smoothness = smoothness
        field.fieldRecord.animationSpeed = speed
        return field
    }

    /// Turbulence.
    @objc(turbulenceFieldWithSmoothness:animationSpeed:) class func turbulenceField(smoothness: CGFloat, animationSpeed speed: CGFloat) -> Self {
        let field = made(.turbulence)
        field.fieldRecord.smoothness = smoothness
        field.fieldRecord.animationSpeed = speed
        return field
    }

    /// A spring field.
    @objc class func springField() -> Self { made(.spring) }
    /// An electric field.
    @objc class func electricField() -> Self { made(.electric) }
    /// A magnetic field.
    @objc class func magneticField() -> Self { made(.magnetic) }

    /// A field a block computes.
    @objc(fieldWithEvaluationBlock:) class func field(evaluationBlock block: @escaping (UIFieldBehavior, CGPoint, CGVector, CGFloat, CGFloat, TimeInterval) -> CGVector) -> Self {
        let field = made(nil)
        field.fieldRecord.evaluate = block
        return field
    }

    /// A field of a kind, of the class the factory was sent to.
    ///
    /// QUIRK: a subclass's `init` is not called; observed on Mac Catalyst
    /// 27.0, pinned by runRefusedInitTests.
    @nonobjc final class func made(_ kind: DynamicsFieldKind?) -> Self {
        let field = UIKit.made(self, by: #selector(UIFieldBehavior.init(unmade:)))
        field.fieldRecord.kind = kind
        switch kind {
        case .radialGravity: field.fieldRecord.falloff = 2
        case .spring: field.fieldRecord.falloff = -1
        case .electric, .magnetic: field.fieldRecord.falloff = 1
        default: break
        }
        return field
    }

    /// The field for one step.
    @nonobjc final func influences(_ index: (any UIDynamicItem) -> Int, bodies: [DynamicsBody], interval: TimeInterval) -> [DynamicsInfluence] {
        let r = fieldRecord
        let regionShape = (r.region ?? UIRegion.infinite).regionRecord.shape
        guard let kind = r.kind else {
            guard let evaluate = r.evaluate else { return [] }
            return items.compactMap { item in
                let i = index(item)
                guard i >= 0, i < bodies.count else { return nil }
                let b = bodies[i]
                guard regionShape.contains(x: b.x - Double(r.position.x), y: b.y - Double(r.position.y)) else { return nil }
                let force = evaluate(self, CGPoint(x: b.x, y: b.y), CGVector(dx: b.vx, dy: b.vy), CGFloat(b.mass), CGFloat(b.charge), interval)
                return .force(body: i, fx: Double(force.dx), fy: Double(force.dy), offsetX: 0, offsetY: 0)
            }
        }
        var field = DynamicsField(kind: kind, bodies: items.map(index))
        field.x = Double(r.position.x)
        field.y = Double(r.position.y)
        field.region = regionShape
        field.strength = Double(r.strength)
        field.falloff = Double(r.falloff)
        field.minimumRadius = Double(r.minimumRadius)
        field.dx = Double(r.direction.dx)
        field.dy = Double(r.direction.dy)
        field.smoothness = Double(r.smoothness)
        field.animationSpeed = Double(r.animationSpeed)
        return [.field(field)]
    }
}

/// A field's kind and values.
final class FieldRecord {
    var kind: DynamicsFieldKind?
    var evaluate: ((UIFieldBehavior, CGPoint, CGVector, CGFloat, CGFloat, TimeInterval) -> CGVector)?
    var position = CGPoint.zero
    var region: UIRegion?
    var strength: CGFloat = 1
    var falloff: CGFloat = 0
    var minimumRadius: CGFloat = 25.0 / 8192
    var direction = CGVector.zero
    var smoothness: CGFloat = 0
    var animationSpeed: CGFloat = 0
}
