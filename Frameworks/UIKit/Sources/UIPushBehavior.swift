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

    /// Makes a continuous push with no items.
    @objc override convenience init() {
        self.init(items: [], mode: .continuous)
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

    /// The direction, in radians.
    ///
    /// QUIRK: an angle is kept as it was set, also while the push has no
    /// strength, and is not brought within a turn; observed on Mac Catalyst
    /// 27.0, pinned by runMadeDynamicsTests.
    @objc var angle: CGFloat {
        get { pushRecord.angle }
        set { setAngle(newValue, magnitude: magnitude) }
    }

    /// The strength.
    ///
    /// QUIRK: a strength below zero stays so and pushes against the angle;
    /// observed on Mac Catalyst 27.0, pinned by runMadeDynamicsTests.
    @objc var magnitude: CGFloat {
        get { pushRecord.magnitude }
        set { setAngle(angle, magnitude: newValue) }
    }

    /// The push as a vector; setting it sets the angle and strength.
    @objc var pushDirection: CGVector {
        get { pushRecord.direction }
        set {
            pushRecord.direction = newValue
            pushRecord.angle = atan2(newValue.dy, newValue.dx)
            pushRecord.magnitude = hypot(newValue.dx, newValue.dy)
            changed()
        }
    }

    /// Sets the direction and strength, and the vector they come to.
    @objc(setAngle:magnitude:) func setAngle(_ angle: CGFloat, magnitude: CGFloat) {
        pushRecord.angle = angle
        pushRecord.magnitude = magnitude
        pushRecord.direction = CGVector(dx: cos(angle) * magnitude, dy: sin(angle) * magnitude)
        changed()
    }

    /// QUIRK: the vector, then the magnitude and the angle, and the items
    /// follow the brackets; observed on Mac Catalyst 27.0, pinned by
    /// runMadeDynamicsTests.
    @objc public override var description: String {
        let numbers = [pushRecord.direction.dx, pushRecord.direction.dy, magnitude, angle].map { String(format: "%f", Double($0)) }
        return "\(namedAddress) {\(numbers[0]), \(numbers[1])} - <\(numbers[2]),\(numbers[3])> \(itemsText)"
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

/// A push's mode, vector, state and offsets. The angle and strength are kept beside the vector, which has no angle where it
/// is zero.
final class PushRecord {
    var mode = UIPushBehavior.Mode.continuous
    var active = true
    var direction = CGVector.zero
    var angle: CGFloat = 0
    var magnitude: CGFloat = 0
    var offsets: [ObjectIdentifier: UIOffset] = [:]
}
