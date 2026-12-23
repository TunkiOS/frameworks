import Foundation

@available(iOS 26.0, macCatalyst 26.0, tvOS 26.0, visionOS 26.0, *)
@objc @implementation
extension UIScrollEdgeElementContainerInteraction {
    @nonobjc final weak var interactionView: UIView?
    @nonobjc final weak var scroll: UIScrollView?
    @nonobjc final var interactionEdge = UIRectEdge()

    /// The scroll view whose edge the view sits over.
    @objc weak var scrollView: UIScrollView? {
        get { scroll }
        set { scroll = newValue }
    }

    /// The edge.
    @objc var edge: UIRectEdge {
        get { interactionEdge }
        set { interactionEdge = newValue }
    }

    /// The view the interaction is in.
    @objc var view: UIView? { interactionView }

    /// Nothing to undo when the view changes.
    @objc(willMoveToView:) func willMove(to view: UIView?) {}

    /// Remembers the view.
    @objc(didMoveToView:) func didMove(to view: UIView?) {
        interactionView = view
    }
}
