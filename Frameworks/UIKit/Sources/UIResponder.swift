import Foundation
import ObjectiveC
import UIKitPrivate

// A view's first responder is held by its window, one for each window; any
// other responder's is held by the process. The object is not retained: a
// responder that deallocates while first responder simply stops being it.
@MainActor
enum FirstResponder {
    static weak var global: UIResponder?

    /// The window a responder is held in: the one a view is in.
    static func scope(of responder: UIResponder) -> UIWindow? { (responder as? UIView)?.window }

    static func current(in window: UIWindow?) -> UIResponder? {
        window.map { $0.windowRecord.firstResponder } ?? global
    }

    static func set(_ responder: UIResponder?, in window: UIWindow?) {
        if let window { window.windowRecord.firstResponder = responder } else { global = responder }
    }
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
        let scope = FirstResponder.scope(of: self)
        if let previous = FirstResponder.current(in: scope) {
            guard previous.canResignFirstResponder, previous.resignFirstResponder() else { return false }
        }
        FirstResponder.set(self, in: scope)
        FocusMovement.follow(self)
        // What focus moving tells may have made another the first responder.
        return FirstResponder.current(in: scope) === self
    }

    /// Whether the responder agrees to give up being first responder; true by default.
    @objc var canResignFirstResponder: Bool { true }

    /// Gives up being first responder, if it is, and reports success.
    @objc func resignFirstResponder() -> Bool {
        let scope = FirstResponder.scope(of: self)
        if FirstResponder.current(in: scope) === self { FirstResponder.set(nil, in: scope) }
        return true
    }

    /// Whether this is the first responder.
    @objc var isFirstResponder: Bool { FirstResponder.current(in: FirstResponder.scope(of: self)) === self }

    /// Whether the responder implements the action. The editing actions below count only when a subclass
    /// implements them, as the system's UIResponder has none of its own.
    @objc(canPerformAction:withSender:) func canPerformAction(_ action: Selector, withSender sender: Any?) -> Bool {
        guard responds(to: action) else { return false }
        // QUIRK: camera text capture, like the editing actions, counts only where a subclass implements it;
        // observed on Mac Catalyst 27.0, pinned by runTextOverlayTests.
        if TextEditAction(selectorName: NSStringFromSelector(action)) != nil || action == Selector(("captureTextFromCamera:")) {
            return class_getMethodImplementation(object_getClass(self), action) != class_getMethodImplementation(UIResponder.self, action)
        }
        return true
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

    /// Touch messages go on to the next responder; an override that handles a touch does not call up.
    @objc(touchesBegan:withEvent:) func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        next?.touchesBegan(touches, with: event)
    }
    @objc(touchesMoved:withEvent:) func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        next?.touchesMoved(touches, with: event)
    }
    @objc(touchesEnded:withEvent:) func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        next?.touchesEnded(touches, with: event)
    }
    @objc(touchesCancelled:withEvent:) func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        next?.touchesCancelled(touches, with: event)
    }
    /// Corrections of estimated values go the way the touches went.
    @objc(touchesEstimatedPropertiesUpdated:) func touchesEstimatedPropertiesUpdated(_ touches: Set<UITouch>) {
        next?.touchesEstimatedPropertiesUpdated(touches)
    }

    /// Motion messages go on to the next responder in the same way.
    @objc(motionBegan:withEvent:) func motionBegan(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        next?.motionBegan(motion, with: event)
    }
    @objc(motionEnded:withEvent:) func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        if let next { next.motionEnded(motion, with: event) } else { MotionDelivery.leftChain(event) }
    }
    @objc(motionCancelled:withEvent:) func motionCancelled(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        next?.motionCancelled(motion, with: event)
    }

    /// Remote-control commands go on to the next responder in the same way.
    @objc(remoteControlReceivedWithEvent:) func remoteControlReceived(with event: UIEvent?) {
        next?.remoteControlReceived(with: event)
    }

    /// Every responder takes part as the system decides.
    @objc var editingInteractionConfiguration: UIEditingInteractionConfiguration { .default }
}
