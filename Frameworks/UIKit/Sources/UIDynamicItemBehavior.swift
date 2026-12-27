import Foundation
import CoreGraphics
import UIKitPrivate

@objc @implementation
extension UIDynamicItemBehavior {
    @nonobjc final let propertiesRecord = ItemPropertiesRecord()

    /// QUIRK: a new item behaviour has elasticity and friction 0.2,
    /// resistance and angular resistance 0.1, density 1 and turns; observed
    /// on Mac Catalyst 27.0, pinned by runDynamicsTests.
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

    /// How much speed a collision keeps.
    @objc var elasticity: CGFloat {
        get { propertiesRecord.elasticity }
        set { propertiesRecord.elasticity = newValue; changed() }
    }

    /// How much sliding is resisted.
    @objc var friction: CGFloat {
        get { propertiesRecord.friction }
        set { propertiesRecord.friction = newValue; changed() }
    }

    /// Mass per area.
    @objc var density: CGFloat {
        get { propertiesRecord.density }
        set { propertiesRecord.density = newValue; changed() }
    }

    /// Damping of speed.
    @objc var resistance: CGFloat {
        get { propertiesRecord.resistance }
        set { propertiesRecord.resistance = newValue; changed() }
    }

    /// Damping of turning.
    @objc var angularResistance: CGFloat {
        get { propertiesRecord.angularResistance }
        set { propertiesRecord.angularResistance = newValue; changed() }
    }

    /// The charge.
    @objc var charge: CGFloat {
        get { propertiesRecord.charge }
        set { propertiesRecord.charge = newValue; changed() }
    }

    /// Whether the items stay still.
    @objc(isAnchored) final func anchoredGetter() -> Bool { propertiesRecord.anchored }
    @objc(anchored) var isAnchored: Bool {
        get { propertiesRecord.anchored }
        set { propertiesRecord.anchored = newValue; changed() }
    }

    /// Whether the items turn.
    @objc var allowsRotation: Bool {
        get { propertiesRecord.allowsRotation }
        set { propertiesRecord.allowsRotation = newValue; changed() }
    }

    /// QUIRK: speed given to an item outside an animator is dropped;
    /// observed on Mac Catalyst 27.0, pinned by runDynamicsTests.
    @objc(addLinearVelocity:forItem:) func addLinearVelocity(_ velocity: CGPoint, for item: any UIDynamicItem) {
        guard let animator = dynamicAnimator, items.contains(where: { $0 === item }) else { return }
        animator.adjustBody(of: item) { $0.vx += Double(velocity.x); $0.vy += Double(velocity.y) }
    }

    /// An item's speed in the animator; zero outside one.
    @objc(linearVelocityForItem:) func linearVelocity(for item: any UIDynamicItem) -> CGPoint {
        guard let body = dynamicAnimator?.body(of: item), items.contains(where: { $0 === item }) else { return .zero }
        return CGPoint(x: body.vx, y: body.vy)
    }

    /// Adds to an item's turning speed.
    @objc(addAngularVelocity:forItem:) func addAngularVelocity(_ velocity: CGFloat, for item: any UIDynamicItem) {
        guard let animator = dynamicAnimator, items.contains(where: { $0 === item }) else { return }
        animator.adjustBody(of: item) { $0.spin += Double(velocity) }
    }

    /// An item's turning speed in the animator.
    @objc(angularVelocityForItem:) func angularVelocity(for item: any UIDynamicItem) -> CGFloat {
        guard let body = dynamicAnimator?.body(of: item), items.contains(where: { $0 === item }) else { return 0 }
        return CGFloat(body.spin)
    }

    /// QUIRK: the items follow the brackets; observed on Mac Catalyst 27.0, pinned by
    /// runMadeDynamicsTests.
    @objc public override var description: String {
        "\(namedAddress) \(itemsText)"
    }

    /// Gives a body this behaviour's properties.
    @nonobjc final func apply(to body: inout DynamicsBody) {
        let p = propertiesRecord
        body.elasticity = Double(p.elasticity)
        body.friction = Double(p.friction)
        body.density = Double(p.density)
        body.resistance = Double(p.resistance)
        body.angularResistance = Double(p.angularResistance)
        body.charge = Double(p.charge)
        body.anchored = p.anchored
        body.allowsRotation = p.allowsRotation
    }
}

/// The properties an item behaviour gives its items.
final class ItemPropertiesRecord {
    var elasticity: CGFloat = 0.2
    var friction: CGFloat = 0.2
    var density: CGFloat = 1
    var resistance: CGFloat = 0.1
    var angularResistance: CGFloat = 0.1
    var charge: CGFloat = 0
    var anchored = false
    var allowsRotation = true
}
