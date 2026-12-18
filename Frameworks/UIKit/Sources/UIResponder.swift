import Foundation

// The first responder is tracked per process until windows exist to hold it.
// The object is not retained: a responder that deallocates while first
// responder simply stops being it.
private enum FirstResponder {
    nonisolated(unsafe) static weak var current: UIResponder?
}

@objc @implementation
extension UIResponder {
    @objc override init() {
        super.init()
    }

    @objc(nextResponder) var next: UIResponder? { nil }

    @objc var canBecomeFirstResponder: Bool { false }

    @objc func becomeFirstResponder() -> Bool {
        if isFirstResponder { return true }
        guard canBecomeFirstResponder else { return false }
        if let previous = FirstResponder.current {
            guard previous.canResignFirstResponder, previous.resignFirstResponder() else { return false }
        }
        FirstResponder.current = self
        return true
    }

    @objc var canResignFirstResponder: Bool { true }

    @objc func resignFirstResponder() -> Bool {
        if FirstResponder.current === self { FirstResponder.current = nil }
        return true
    }

    @objc var isFirstResponder: Bool { FirstResponder.current === self }

    @objc(canPerformAction:withSender:) func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        responds(to: action)
    }

    @objc(targetForAction:withSender:) func target(forAction action: Selector, withSender sender: Any?) -> Any? {
        if canPerformAction(action, withSender: sender) { return self }
        return next?.target(forAction: action, withSender: sender)
    }

    @objc var undoManager: UndoManager? { next?.undoManager }

    @objc func reloadInputViews() {}

    @objc(copy:) func copy(_ sender: Any?) {}
    @objc(cut:) func cut(_ sender: Any?) {}
    @objc(paste:) func paste(_ sender: Any?) {}
    @objc(delete:) func delete(_ sender: Any?) {}
    @objc(select:) func select(_ sender: Any?) {}
    @objc(selectAll:) func selectAll(_ sender: Any?) {}
}
