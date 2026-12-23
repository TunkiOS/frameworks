import Foundation
import CoreGraphics

@objc @implementation
extension UIAccessibilityLocationDescriptor {
    @nonobjc final let descriptorRecord = LocationDescriptorRecord()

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
        self.view = view
        super.init()
        descriptorRecord.attributedName = attributedName.copy() as! NSAttributedString
        descriptorRecord.point = point
    }

    /// The view, not retained.
    @objc private(set) weak var view: UIView?
    /// The point in the view.
    @objc var point: CGPoint { descriptorRecord.point }
    /// The plain name.
    @objc var name: String { descriptorRecord.attributedName.string }
    /// The name with its attributes.
    @objc var attributedName: NSAttributedString { descriptorRecord.attributedName }
}

/// A descriptor's values.
final class LocationDescriptorRecord {
    var point = CGPoint.zero
    var attributedName = NSAttributedString()
}
