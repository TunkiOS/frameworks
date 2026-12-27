import Foundation
import CoreGraphics
import UIKitPrivate

@objc @implementation
extension UIGravityBehavior {
    @nonobjc final let gravityRecord = GravityRecord()

    /// Makes a downward pull of magnitude 1.
    @objc(initWithItems:) init(items: [any UIDynamicItem]) {
        super.init()
        behaviorRecord.items = items
    }

    /// Makes a behaviour with no items.
    @objc override convenience init() {
        self.init(items: [])
    }

    /// Adds an item once.
    @objc(addItem:) func addItem(_ item: any UIDynamicItem) { addListedItem(item) }
    /// Takes an item out.
    @objc(removeItem:) func removeItem(_ item: any UIDynamicItem) { removeListedItem(item) }
    /// The items.
    @objc var items: [any UIDynamicItem] { behaviorRecord.items }

    /// The pull as a vector.
    @objc var gravityDirection: CGVector {
        get { gravityRecord.direction }
        set { gravityRecord.direction = newValue; changed() }
    }

    /// The direction, from the vector.
    @objc var angle: CGFloat {
        get { atan2(gravityRecord.direction.dy, gravityRecord.direction.dx) }
        set { setAngle(newValue, magnitude: magnitude) }
    }

    /// The strength, from the vector.
    @objc var magnitude: CGFloat {
        get { hypot(gravityRecord.direction.dx, gravityRecord.direction.dy) }
        set { setAngle(angle, magnitude: newValue) }
    }

    /// Sets the vector from a direction and strength.
    @objc(setAngle:magnitude:) func setAngle(_ angle: CGFloat, magnitude: CGFloat) {
        gravityDirection = CGVector(dx: cos(angle) * magnitude, dy: sin(angle) * magnitude)
    }

    /// QUIRK: the vector and the items follow the brackets; observed on Mac Catalyst 27.0, pinned by
    /// runMadeDynamicsTests.
    @objc public override var description: String {
        "\(namedAddress) {\(gravityRecord.direction.dx.shortText), \(gravityRecord.direction.dy.shortText)} \(itemsText)"
    }

    /// The pull for one step.
    @nonobjc final func influences(_ index: (any UIDynamicItem) -> Int) -> [DynamicsInfluence] {
        let g = DynamicsWorld.gravityAcceleration
        return [.acceleration(bodies: items.map(index), ax: Double(gravityRecord.direction.dx) * g, ay: Double(gravityRecord.direction.dy) * g)]
    }
}

/// A pull's vector.
final class GravityRecord {
    var direction = CGVector(dx: 0, dy: 1)
}
