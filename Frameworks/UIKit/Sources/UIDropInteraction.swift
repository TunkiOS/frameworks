import Foundation

@objc @implementation
extension UIDropInteraction {
    @nonobjc final let interactionRecord = DropInteractionRecord()

    /// An interaction whose delegate, not retained, handles the drops.
    @objc(initWithDelegate:) init(delegate: any UIDropInteractionDelegate) {
        heldDelegate = delegate
        super.init()
    }

    /// An interaction with no delegate, which takes no drop.
    @objc override init() {
        super.init()
    }

    /// The object that handles the drops.
    @objc weak var delegate: (any UIDropInteractionDelegate)? { heldDelegate }
    @nonobjc private final weak var heldDelegate: (any UIDropInteractionDelegate)?

    /// Whether several drags may be over the view at once; else only the first has it.
    @objc var allowsSimultaneousDropSessions: Bool {
        get { interactionRecord.simultaneous }
        set { interactionRecord.simultaneous = newValue }
    }

    /// The view the interaction is in.
    @objc var view: UIView? { interactionRecord.view }

    /// Nothing to do before a move.
    @objc(willMoveToView:) func willMove(to view: UIView?) {}

    /// Remembers the view.
    @objc(didMoveToView:) func didMove(to view: UIView?) {
        interactionRecord.view = view
    }
}

/// A drop interaction's values.
final class DropInteractionRecord {
    weak var view: UIView?
    var simultaneous = false
    /// The drag that is over the view.
    weak var session: DragSessionObject?
}
