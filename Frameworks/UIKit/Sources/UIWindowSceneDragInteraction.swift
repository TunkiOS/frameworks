import Foundation

@objc @implementation
extension UIWindowSceneDragInteraction {
    @nonobjc final weak var interactionView: UIView?
    @nonobjc final let pan = UIPanGestureRecognizer()

    #if !targetEnvironment(macCatalyst)
    /// The drag's recognizer. It is never added to the view, since there is
    /// no scene window to move.
    @objc var gestureForFailureRelationships: UIGestureRecognizer { pan }
    #endif

    /// The view the interaction is in.
    @objc var view: UIView? { interactionView }

    /// Nothing to undo when the view changes.
    @objc(willMoveToView:) func willMove(to view: UIView?) {}

    /// Remembers the view.
    @objc(didMoveToView:) func didMove(to view: UIView?) {
        interactionView = view
    }
}
