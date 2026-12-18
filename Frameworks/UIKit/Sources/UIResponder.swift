import Foundation

// The first responder is tracked per process until windows exist to hold it.
// The object is not retained: a responder that deallocates while first
// responder simply stops being it.
private enum FirstResponder {
    nonisolated(unsafe) static weak var current: UIResponder?
}

@objc @implementation
extension UIResponder {
    /// Makes a responder that is on no chain and not first responder.
    @objc override init() {
        super.init()
    }

    /// The next responder up the chain; a plain responder has none.
    @objc(nextResponder) var next: UIResponder? { nil }

    /// Whether the responder accepts being first responder; false unless a subclass says otherwise.
    @objc var canBecomeFirstResponder: Bool { false }

    /// Makes this the first responder, after the current one agrees to resign; false if either refuses.
    @objc func becomeFirstResponder() -> Bool {
        if isFirstResponder { return true }
        guard canBecomeFirstResponder else { return false }
        if let previous = FirstResponder.current {
            guard previous.canResignFirstResponder, previous.resignFirstResponder() else { return false }
        }
        FirstResponder.current = self
        return true
    }

    /// Whether the responder agrees to give up being first responder; true by default.
    @objc var canResignFirstResponder: Bool { true }

    /// Gives up being first responder, if it is, and reports success.
    @objc func resignFirstResponder() -> Bool {
        if FirstResponder.current === self { FirstResponder.current = nil }
        return true
    }

    /// Whether this is the first responder.
    @objc var isFirstResponder: Bool { FirstResponder.current === self }

    /// Whether the responder implements the action.
    @objc(canPerformAction:withSender:) func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        responds(to: action)
    }

    /// The first responder up the chain, this one included, that can perform the action.
    @objc(targetForAction:withSender:) func target(forAction action: Selector, withSender sender: Any?) -> Any? {
        if canPerformAction(action, withSender: sender) { return self }
        return next?.target(forAction: action, withSender: sender)
    }

    /// The undo manager of the nearest responder up the chain that has one.
    @objc var undoManager: UndoManager? { next?.undoManager }

    /// Refreshes the input views; there is nothing to refresh yet.
    @objc func reloadInputViews() {}

    /// Editing actions; a responder that edits overrides them, and here they do nothing.
    @objc(copy:) func copy(_ sender: Any?) {}
    @objc(cut:) func cut(_ sender: Any?) {}
    @objc(paste:) func paste(_ sender: Any?) {}
    @objc(delete:) func delete(_ sender: Any?) {}
    @objc(select:) func select(_ sender: Any?) {}
    @objc(selectAll:) func selectAll(_ sender: Any?) {}
}
