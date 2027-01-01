import Foundation
import CoreGraphics

@objc @implementation
extension UIAccessibilityLocationDescriptor {
    @nonobjc final let descriptorRecord = LocationDescriptorRecord()

    /// QUIRK: a descriptor made with nothing has no name and no view, though
    /// the properties are declared non-null; observed on Mac Catalyst 27.0,
    /// pinned by runNewValueTests.
    @objc override init() { super.init() }

    /// QUIRK: a descriptor made for a whole view is at the view's origin,
    /// not its center; observed on Mac Catalyst 27.0, pinned by
    /// runAccessibilityTests.
    @objc(initWithName:view:) convenience init(name: String, view: UIView) {
        self.init(attributedName: NSAttributedString(string: name), point: .zero, in: view)
    }

    /// Makes a descriptor for a point in a view.
    @objc(initWithName:point:inView:) convenience init(name: String, point: CGPoint, in view: UIView) {
        self.init(attributedName: NSAttributedString(string: name), point: point, in: view)
    }

    /// Makes a descriptor with an attributed name for a point in a view.
    @objc(initWithAttributedName:point:inView:) init(attributedName: NSAttributedString, point: CGPoint, in view: UIView) {
        heldView = view
        super.init()
        descriptorRecord.attributedName = attributedName.copy() as! NSAttributedString
        descriptorRecord.point = point
    }

    /// The view, not retained.
    @objc weak var view: UIView? { heldView }
    @nonobjc private final weak var heldView: UIView?
    /// The point in the view.
    @objc var point: CGPoint { descriptorRecord.point }
    /// The plain name.
    @objc var name: String! { descriptorRecord.attributedName?.string }
    /// The name with its attributes.
    @objc var attributedName: NSAttributedString! { descriptorRecord.attributedName }

    /// QUIRK: descriptors of the same name, point and view are equal, and two
    /// made with nothing are not; observed on Mac Catalyst 27.0, pinned by
    /// runNewValueTests.
    @objc(_compatIsEqual:) private func compatIsEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIAccessibilityLocationDescriptor else { return false }
        if other === self { return true }
        guard let attributedName = descriptorRecord.attributedName, let view else { return false }
        return attributedName.isEqual(other.descriptorRecord.attributedName) && other.point == point && other.view === view
    }

    /// The same for equal descriptors.
    @objc(_compatHash) private func compatHash() -> Int { (descriptorRecord.attributedName?.string ?? "").hashValue ^ point.x.hashValue ^ point.y.hashValue }
}

/// A descriptor's values.
final class LocationDescriptorRecord {
    var point = CGPoint.zero
    var attributedName: NSAttributedString?
}
