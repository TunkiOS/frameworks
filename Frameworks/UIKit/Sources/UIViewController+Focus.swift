import Foundation
import ObjectiveC

@objc(UIFocus) @implementation
extension UIViewController {
    /// Whether focus goes back to where it was when the controller comes back.
    @objc var restoresFocusAfterTransition: Bool {
        get { focusValues.restoresFocus }
        set { focusValues.restoresFocus = newValue }
    }

    /// The name of the controller's focus group.
    @objc var focusGroupIdentifier: String? {
        get { focusValues.groupIdentifier }
        set { focusValues.groupIdentifier = newValue }
    }

    /// The controller's view once it is loaded, and nothing before; asking does not load it.
    ///
    /// QUIRK: a controller whose view is not loaded prefers nothing and its view stays unloaded; observed on
    /// Mac Catalyst 27.0, pinned by runControllerServiceTests.
    @objc var preferredFocusEnvironments: [any UIFocusEnvironment] { viewIfLoaded.map { [$0] } ?? [] }

    /// The superview of the controller's view, else the parent controller.
    @objc weak var parentFocusEnvironment: (any UIFocusEnvironment)? {
        viewIfLoaded?.superview ?? parent
    }

    /// The superview of the controller's view.
    @objc var focusItemContainer: (any UIFocusItemContainer)? { viewIfLoaded?.superview }

    /// Asks for an update from the controller, which counts only while the focused item is in it.
    @objc func setNeedsFocusUpdate() {
        UIFocusSystem.updateNeeded(by: self)
    }

    /// Carries out the update the focus system was asked for.
    @objc func updateFocusIfNeeded() {
        UIFocusSystem.__focusSystem(for: self)?.updateFocusIfNeeded()
    }

    /// A view controller lets focus move.
    @objc(shouldUpdateFocusInContext:) func shouldUpdateFocus(in context: UIFocusUpdateContext) -> Bool { true }

    /// A view controller does nothing when focus moves.
    @objc(didUpdateFocusInContext:withAnimationCoordinator:) func didUpdateFocus(in context: UIFocusUpdateContext, with coordinator: UIFocusAnimationCoordinator) {}
}

extension UIViewController {
    /// The controller's focus values, made the first time they are asked for.
    @nonobjc var focusValues: ControllerFocusValues {
        if let values = objc_getAssociatedObject(self, &controllerFocusKey) as? ControllerFocusValues { return values }
        let values = ControllerFocusValues()
        objc_setAssociatedObject(self, &controllerFocusKey, values, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return values
    }
}

/// The focus values a view controller keeps.
final class ControllerFocusValues {
    // QUIRK: a new controller restores focus after transitions in a program with an application, and says it does not in
    // one without; observed on Mac Catalyst 27.0. The first is the documented one, pinned by runControllerServiceTests.
    var restoresFocus = true
    var groupIdentifier: String?
    /// The item inside the controller that had focus last.
    var last: WeakFocusItem?
}

private nonisolated(unsafe) var controllerFocusKey: UInt8 = 0
