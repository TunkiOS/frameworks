import Foundation
import ObjectiveC

@objc(UIFocus) @implementation
extension UIView {
    /// A plain view cannot hold focus.
    ///
    /// QUIRK: of UIKit's own views, a text field can while it is enabled, and a text view, but no other control,
    /// scroll view, table or cell; observed on Mac Catalyst 27.0, pinned by runFocusValueTests.
    @objc var canBecomeFocused: Bool { (self as? UITextField)?.isEnabled ?? (self is UITextView) }

    /// Whether the focus system of the view's scene has the view focused.
    @objc(focused) var isFocused: Bool { @objc(isFocused) get { UIFocusSystem.__focusSystem(for: self)?.focusedItem === self } }

    /// The name of the view's focus group.
    ///
    /// QUIRK: a control and a scroll view are a group of their own, named by their class and address, but not a
    /// date picker or a picker view; other views have none. Observed on Mac Catalyst 27.0, pinned by
    /// runFocusValueTests.
    @objc var focusGroupIdentifier: String? {
        get {
            if let name = focusValues.groupIdentifier { return name }
            guard (self is UIControl && !(self is UIDatePicker)) || self is UIScrollView else { return nil }
            return "<\(NSStringFromClass(type(of: self))): \(Unmanaged.passUnretained(self).toOpaque())>"
        }
        set { focusValues.groupIdentifier = newValue }
    }

    /// The priority of the view's group.
    @objc var focusGroupPriority: UIFocusGroupPriority {
        get { focusValues.groupPriority }
        set { focusValues.groupPriority = newValue }
    }

    /// QUIRK: a view with no effect set gives a new plain effect each time it
    /// is asked, never nil; observed through -[UIView focusEffect] on Mac
    /// Catalyst 27.0, pinned by runInteractionTests.
    @objc var focusEffect: UIFocusEffect? {
        get { focusValues.effect ?? UIFocusEffect.effect() }
        set { focusValues.effect = newValue?.copy() as? UIFocusEffect }
    }

    /// Whether the view hands focus on to the items inside it.
    ///
    /// QUIRK: always for a text field and a text view; observed on Mac Catalyst 27.0, pinned by runFocusValueTests.
    @objc var focusItemDeferralMode: UIFocusItemDeferralMode {
        get { focusValues.deferralMode ?? (self is UITextField || self is UITextView ? .always : .automatic) }
        set { focusValues.deferralMode = newValue }
    }

    /// A view offers no preferred environments of its own.
    @objc var preferredFocusEnvironments: [any UIFocusEnvironment] { [] }

    /// The view controller whose root view this is, else the superview.
    @objc weak var parentFocusEnvironment: (any UIFocusEnvironment)? {
        if let controller = next as? UIViewController, controller.viewIfLoaded === self { return controller }
        return superview
    }

    /// The view holds its own focus items.
    @objc var focusItemContainer: (any UIFocusItemContainer)? { self }

    /// Asks for an update from the view, which counts only while the focused item is in it.
    @objc func setNeedsFocusUpdate() {
        UIFocusSystem.updateNeeded(by: self)
    }

    /// Carries out the update the view's focus system was asked for.
    @objc func updateFocusIfNeeded() {
        UIFocusSystem.__focusSystem(for: self)?.updateFocusIfNeeded()
    }

    /// A view lets focus move.
    @objc(shouldUpdateFocusInContext:) func shouldUpdateFocus(in context: UIFocusUpdateContext) -> Bool { true }

    /// A view does nothing when focus moves.
    @objc(didUpdateFocusInContext:withAnimationCoordinator:) func didUpdateFocus(in context: UIFocusUpdateContext, with coordinator: UIFocusAnimationCoordinator) {}

    /// QUIRK: a view reports itself transparent to focus, whether or not it
    /// can be focused, except a text view, a table and a collection view; observed
    /// through -[UIView isTransparentFocusItem] on Mac Catalyst 27.0, pinned by
    /// runInteractionTests and runFocusValueTests.
    @objc var isTransparentFocusItem: Bool { !(self is UITextView || self is UITableView || self is UICollectionView) }

    /// The view is the space its subviews' frames are in.
    @objc var coordinateSpace: any UICoordinateSpace { self }

    /// The subviews whose frames meet the rectangle. The documentation
    /// describes the items in the rectangle; Mac Catalyst 27.0 gives every
    /// subview, which runInteractionTests notes.
    @objc(focusItemsInRect:) func focusItems(in rect: CGRect) -> [any UIFocusItem] {
        subviews.filter { $0.frame.intersects(rect) }
    }
}

extension UIView {
    /// The view's focus values, made the first time they are asked for.
    @nonobjc var focusValues: ViewFocusValues {
        if let values = objc_getAssociatedObject(self, &viewFocusKey) as? ViewFocusValues { return values }
        let values = ViewFocusValues()
        objc_setAssociatedObject(self, &viewFocusKey, values, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return values
    }
}

/// The focus values a view keeps.
final class ViewFocusValues {
    var groupIdentifier: String?
    var groupPriority = UIFocusGroupPriority(rawValue: 0)
    var effect: UIFocusEffect?
    var deferralMode: UIFocusItemDeferralMode?
}

private nonisolated(unsafe) var viewFocusKey: UInt8 = 0
