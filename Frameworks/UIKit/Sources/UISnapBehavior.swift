import Foundation
import CoreGraphics
import UIKitPrivate

@objc @implementation
extension UISnapBehavior {
    @nonobjc final let snapRecord = SnapRecord()

    /// Makes a snap with damping 0.5.
    @objc(initWithItem:snapToPoint:) init(item: any UIDynamicItem, snapTo point: CGPoint) {
        snapRecord.point = point
        super.init()
        behaviorRecord.items = [item]
    }

    /// Raises: a snap needs an item.
    ///
    /// QUIRK: the exception is NSInvalidArgumentException, where most
    /// classes raise NSInternalInconsistencyException; observed on Mac
    /// Catalyst 27.0, pinned by runRefusedInitTests.
    @objc override init() {
        refuseInit(Self.self, "Give it an item and a point with init(item:snapTo:).", .invalidArgumentException)
    }

    /// The point.
    @objc var snapPoint: CGPoint {
        get { snapRecord.point }
        set { snapRecord.point = newValue; changed() }
    }

    /// How little the item overshoots.
    @objc var damping: CGFloat {
        get { snapRecord.damping }
        set { snapRecord.damping = newValue; changed() }
    }

    /// QUIRK: the item and the point follow the brackets; observed on Mac Catalyst 27.0, pinned by
    /// runMadeDynamicsTests.
    @objc public override var description: String {
        "\(namedAddress) \(behaviorRecord.items.map { "\($0)" }.joined()) <--> \(__NSStringFromCGPoint(snapRecord.point))"
    }

    /// The pull for one step.
    @nonobjc final func influences(_ index: (any UIDynamicItem) -> Int) -> [DynamicsInfluence] {
        behaviorRecord.items.map { .snap(body: index($0), x: Double(snapRecord.point.x), y: Double(snapRecord.point.y), damping: Double(snapRecord.damping)) }
    }
}

/// A snap's point and damping.
final class SnapRecord {
    var point = CGPoint.zero
    var damping: CGFloat = 0.5
}
