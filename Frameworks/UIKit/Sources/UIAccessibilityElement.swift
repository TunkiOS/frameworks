import Foundation
import CoreGraphics

@objc @implementation
extension UIAccessibilityElement {
    @nonobjc final let elementRecord = AccessibilityElementRecord()

    /// QUIRK: an element made with no container is not seen by assistive
    /// technologies until told otherwise, and its frame in the container's
    /// space is the zero rectangle rather than the null one; observed on Mac
    /// Catalyst 27.0, pinned by runNewValueTests.
    @objc override init() {
        super.init()
        elementRecord.isElement = false
        elementRecord.frameInContainer = .zero
    }

    /// Makes an element of a container.
    @objc(initWithAccessibilityContainer:) init(accessibilityContainer container: Any) {
        self.accessibilityContainer = container as AnyObject
        super.init()
    }

    /// The container, not retained.
    @objc weak var accessibilityContainer: AnyObject?

    /// The container is the next responder, when it is one.
    @objc(nextResponder) public override var next: UIResponder? { accessibilityContainer as? UIResponder }

    /// QUIRK: an element is seen by assistive technologies until told
    /// otherwise; observed on Mac Catalyst 27.0, pinned by
    /// runAccessibilityTests.
    @objc public override var isAccessibilityElement: Bool {
        get { elementRecord.isElement }
        set { elementRecord.isElement = newValue }
    }

    /// The element's name.
    @objc public override var accessibilityLabel: String? {
        get { elementRecord.label }
        set { elementRecord.label = newValue }
    }

    /// What using the element does.
    @objc public override var accessibilityHint: String? {
        get { elementRecord.hint }
        set { elementRecord.hint = newValue }
    }

    /// The element's value.
    @objc public override var accessibilityValue: String? {
        get { elementRecord.value }
        set { elementRecord.value = newValue }
    }

    /// The element's traits.
    @objc public override var accessibilityTraits: UIAccessibilityTraits {
        get { elementRecord.traits }
        set { elementRecord.traits = newValue }
    }

    /// The screen frame: worked out from the frame in the container's space
    /// while that is set and the container is a view in a window, and
    /// otherwise the frame set last.
    @objc public override var accessibilityFrame: CGRect {
        get {
            let local = elementRecord.frameInContainer
            guard !local.isNull else { return elementRecord.frame }
            // QUIRK: with a container frame set and a container that is in no
            // window, the screen frame is the one set last, or zero; observed on
            // Mac Catalyst 27.0, pinned by runAccessibilityTests and
            // runNewValueTests.
            guard let view = accessibilityContainer as? UIView, view.window != nil else { return elementRecord.frame }
            return UIAccessibility.convertToScreenCoordinates(local, in: view)
        }
        set {
            elementRecord.frame = newValue
            elementRecord.frameInContainer = .null
        }
    }

    /// The frame in the container view's coordinates, or the null
    /// rectangle.
    @objc var accessibilityFrameInContainerSpace: CGRect {
        get { elementRecord.frameInContainer }
        set { elementRecord.frameInContainer = newValue }
    }
}

/// An element's values.
final class AccessibilityElementRecord {
    var isElement = true
    var label: String?
    var hint: String?
    var value: String?
    var traits = UIAccessibilityTraits(rawValue: 0)
    var frame = CGRect.zero
    var frameInContainer = CGRect.null
}
