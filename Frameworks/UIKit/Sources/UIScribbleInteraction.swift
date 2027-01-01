import Foundation

@objc @implementation
extension UIScribbleInteraction {
    @nonobjc final weak var interactionView: UIView?

    /// An interaction with the delegate.
    @objc(initWithDelegate:) init(delegate: any UIScribbleInteractionDelegate) {
        heldDelegate = delegate
        super.init()
    }

    /// An interaction with no delegate.
    @objc override init() {
        super.init()
    }

    /// The object asked about writing.
    @objc weak var delegate: (any UIScribbleInteractionDelegate)? { heldDelegate }
    @nonobjc private final weak var heldDelegate: (any UIScribbleInteractionDelegate)?

    /// Nothing is written here.
    @objc(handlingWriting) var isHandlingWriting: Bool { @objc(isHandlingWriting) get { false } }

    /// No pencil input is expected.
    @objc(pencilInputExpected) class var isPencilInputExpected: Bool { @objc(isPencilInputExpected) get { false } }

    /// The view the interaction is in.
    @objc var view: UIView? { interactionView }

    /// Nothing to undo when the view changes.
    @objc(willMoveToView:) func willMove(to view: UIView?) {}

    /// Remembers the view.
    @objc(didMoveToView:) func didMove(to view: UIView?) {
        interactionView = view
    }
}

@objc @implementation
extension __UIIndirectScribbleInteraction {
    @nonobjc final weak var interactionView: UIView?

    /// An interaction with the delegate.
    @objc(initWithDelegate:) init(delegate: any __UIIndirectScribbleInteractionDelegate) {
        heldDelegate = delegate
        super.init()
    }

    /// An interaction with no delegate.
    @objc override init() {
        super.init()
    }

    /// The object that names elements.
    @objc weak var delegate: (any __UIIndirectScribbleInteractionDelegate)? { heldDelegate }
    @nonobjc private final weak var heldDelegate: (any __UIIndirectScribbleInteractionDelegate)?

    /// Nothing is written here.
    @objc(handlingWriting) var isHandlingWriting: Bool { @objc(isHandlingWriting) get { false } }

    /// The view the interaction is in.
    @objc var view: UIView? { interactionView }

    /// Nothing to undo when the view changes.
    @objc(willMoveToView:) func willMove(to view: UIView?) {}

    /// Remembers the view.
    @objc(didMoveToView:) func didMove(to view: UIView?) {
        interactionView = view
    }
}
