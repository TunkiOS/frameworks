import Foundation
import CoreGraphics
import UIKitPrivate

@objc @implementation
extension UIPushBehavior {
    @nonobjc final let pushRecord = PushRecord()

    /// Makes an active push of no strength.
    @objc(initWithItems:mode:) init(items: [any UIDynamicItem], mode: UIPushBehavior.Mode) {
        pushRecord.mode = mode
        super.init()
        behaviorRecord.items = items
    }

    /// Adds an item once.
    @objc(addItem:) func addItem(_ item: any UIDynamicItem) { addListedItem(item) }
    /// Takes an item out.
    @objc(removeItem:) func removeItem(_ item: any UIDynamicItem) { removeListedItem(item) }
    /// The items.
    @objc var items: [any UIDynamicItem] { behaviorRecord.items }

    /// Where the push meets an item; its centre unless set.
    @objc(targetOffsetFromCenterForItem:) func targetOffsetFromCenter(for item: any UIDynamicItem) -> UIOffset {
        pushRecord.offsets[ObjectIdentifier(item)] ?? .zero
    }

    /// Sets where the push meets an item.
    @objc(setTargetOffsetFromCenter:forItem:) func setTargetOffsetFromCenter(_ o: UIOffset, for item: any UIDynamicItem) {
        pushRecord.offsets[ObjectIdentifier(item)] = o
        changed()
    }

    /// The mode.
    @objc var mode: UIPushBehavior.Mode { pushRecord.mode }

    /// Whether the push acts; an instantaneous push turns this off once it
    /// has acted.
    @objc var active: Bool {
        get { pushRecord.active }
        set { pushRecord.active = newValue; changed() }
    }

    /// The direction, from the vector.
    @objc var angle: CGFloat {
        get { atan2(pushRecord.direction.dy, pushRecord.direction.dx) }
        set { setAngle(newValue, magnitude: magnitude) }
    }

    /// The strength, from the vector.
    @objc var magnitude: CGFloat {
        get { hypot(pushRecord.direction.dx, pushRecord.direction.dy) }
        set { setAngle(angle, magnitude: newValue) }
    }

    /// The push as a vector.
    @objc var pushDirection: CGVector {
        get { pushRecord.direction }
        set { pushRecord.direction = newValue; changed() }
    }

    /// Sets the vector from a direction and strength.
    @objc(setAngle:magnitude:) func setAngle(_ angle: CGFloat, magnitude: CGFloat) {
        pushDirection = CGVector(dx: cos(angle) * magnitude, dy: sin(angle) * magnitude)
    }

    /// The push for one step; an instantaneous one then turns itself off.
    @nonobjc final func influences(_ index: (any UIDynamicItem) -> Int) -> [DynamicsInfluence] {
        guard pushRecord.active else { return [] }
        let fx = Double(pushRecord.direction.dx), fy = Double(pushRecord.direction.dy)
        let list: [DynamicsInfluence] = behaviorRecord.items.map { item in
            let offset = targetOffsetFromCenter(for: item)
            let (ox, oy) = (Double(offset.horizontal), Double(offset.vertical))
            return pushRecord.mode == .continuous
                ? .force(body: index(item), fx: fx, fy: fy, offsetX: ox, offsetY: oy)
                : .impulse(body: index(item), fx: fx, fy: fy, offsetX: ox, offsetY: oy)
        }
        if pushRecord.mode == .instantaneous { pushRecord.active = false }
        return list
    }
}

/// A push's mode, vector, state and offsets.
final class PushRecord {
    var mode = UIPushBehavior.Mode.continuous
    var active = true
    var direction = CGVector.zero
    var offsets: [ObjectIdentifier: UIOffset] = [:]
}
