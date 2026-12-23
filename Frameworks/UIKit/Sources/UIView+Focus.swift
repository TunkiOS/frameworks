import Foundation
import ObjectiveC

@objc(UIFocus) @implementation
extension UIView {
    /// A plain view cannot hold focus.
    @objc var canBecomeFocused: Bool { false }

    /// Nothing holds focus here.
    @objc(focused) var isFocused: Bool { @objc(isFocused) get { false } }

    /// The name of the view's focus group.
    @objc var focusGroupIdentifier: String? {
        get { focusValues.groupIdentifier }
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
    @objc var focusItemDeferralMode: UIFocusItemDeferralMode {
        get { focusValues.deferralMode }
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

    /// Asks the view's focus system for an update from the view.
    @objc func setNeedsFocusUpdate() {
        UIFocusSystem.__focusSystem(for: self)?.requestFocusUpdate(to: self)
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
    /// can be focused; observed through -[UIView isTransparentFocusItem] on
    /// Mac Catalyst 27.0, pinned by runInteractionTests.
    @objc var isTransparentFocusItem: Bool { true }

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
    var deferralMode = UIFocusItemDeferralMode.automatic
}

private nonisolated(unsafe) var viewFocusKey: UInt8 = 0
