#if os(macOS)
import Foundation

// The responder chain: each event message a responder doesn't handle goes to
// the next responder up the chain, until one handles it or the chain ends.
@objc @implementation
extension NSResponder {
    /// The next responder up the chain, held without a retain: whoever sets it keeps it alive.
    @objc unowned(unsafe) var nextResponder: NSResponder?

    /// Makes a responder on no chain.
    @objc override init() { super.init() }

    /// Whether the responder agrees to be first responder; no here.
    @objc var acceptsFirstResponder: Bool { false }
    /// Agrees to become first responder.
    @objc func becomeFirstResponder() -> Bool { true }
    /// Agrees to stop being first responder.
    @objc func resignFirstResponder() -> Bool { true }
    /// Whether a control may take first responder for the event; yes here.
    @objc(validateProposedFirstResponder:forEvent:) func validateProposedFirstResponder(_ responder: NSResponder, for event: NSEvent?) -> Bool { true }

    /// Performs the action here if the responder implements it, and otherwise asks the next responder.
    @objc(tryToPerform:with:) func tryToPerform(_ action: Selector, with object: Any?) -> Bool {
        if responds(to: action) {
            _ = perform(action, with: object)
            return true
        }
        return nextResponder?.tryToPerform(action, with: object) ?? false
    }
    /// Whether the responder handles the key event as a shortcut; no here.
    @objc(performKeyEquivalent:) func performKeyEquivalent(with event: NSEvent) -> Bool { false }
    /// The first responder up the chain that can supply and take the data types.
    @objc(validRequestorForSendType:returnType:) func validRequestor(forSendType sendType: NSPasteboard.PasteboardType?, returnType: NSPasteboard.PasteboardType?) -> Any? {
        nextResponder?.validRequestor(forSendType: sendType, returnType: returnType)
    }

    /// The undo manager of the nearest responder up the chain that has one.
    @objc var undoManager: UndoManager? { nextResponder?.undoManager }

    /// Called when no responder handled an event message; there is nothing to do.
    @objc(noResponderFor:) func noResponder(for eventSelector: Selector) {}

    /// Passes the event to the next responder.
    @objc(mouseDown:) func mouseDown(with event: NSEvent) { nextResponder?.mouseDown(with: event) }
    /// Passes the event to the next responder.
    @objc(rightMouseDown:) func rightMouseDown(with event: NSEvent) { nextResponder?.rightMouseDown(with: event) }
    /// Passes the event to the next responder.
    @objc(otherMouseDown:) func otherMouseDown(with event: NSEvent) { nextResponder?.otherMouseDown(with: event) }
    /// Passes the event to the next responder.
    @objc(mouseUp:) func mouseUp(with event: NSEvent) { nextResponder?.mouseUp(with: event) }
    /// Passes the event to the next responder.
    @objc(rightMouseUp:) func rightMouseUp(with event: NSEvent) { nextResponder?.rightMouseUp(with: event) }
    /// Passes the event to the next responder.
    @objc(otherMouseUp:) func otherMouseUp(with event: NSEvent) { nextResponder?.otherMouseUp(with: event) }
    /// Passes the event to the next responder.
    @objc(mouseMoved:) func mouseMoved(with event: NSEvent) { nextResponder?.mouseMoved(with: event) }
    /// Passes the event to the next responder.
    @objc(mouseDragged:) func mouseDragged(with event: NSEvent) { nextResponder?.mouseDragged(with: event) }
    /// Passes the event to the next responder.
    @objc(mouseCancelled:) func mouseCancelled(with event: NSEvent) { nextResponder?.mouseCancelled(with: event) }
    /// Passes the event to the next responder.
    @objc(scrollWheel:) func scrollWheel(with event: NSEvent) { nextResponder?.scrollWheel(with: event) }
    /// Passes the event to the next responder.
    @objc(rightMouseDragged:) func rightMouseDragged(with event: NSEvent) { nextResponder?.rightMouseDragged(with: event) }
    /// Passes the event to the next responder.
    @objc(otherMouseDragged:) func otherMouseDragged(with event: NSEvent) { nextResponder?.otherMouseDragged(with: event) }
    /// Passes the event to the next responder.
    @objc(mouseEntered:) func mouseEntered(with event: NSEvent) { nextResponder?.mouseEntered(with: event) }
    /// Passes the event to the next responder.
    @objc(mouseExited:) func mouseExited(with event: NSEvent) { nextResponder?.mouseExited(with: event) }
    /// Passes the event to the next responder.
    @objc(keyDown:) func keyDown(with event: NSEvent) { nextResponder?.keyDown(with: event) }
    /// Passes the event to the next responder.
    @objc(keyUp:) func keyUp(with event: NSEvent) { nextResponder?.keyUp(with: event) }
    /// Passes the event to the next responder.
    @objc(flagsChanged:) func flagsChanged(with event: NSEvent) { nextResponder?.flagsChanged(with: event) }
    /// Passes the event to the next responder.
    @objc(tabletPoint:) func tabletPoint(with event: NSEvent) { nextResponder?.tabletPoint(with: event) }
    /// Passes the event to the next responder.
    @objc(tabletProximity:) func tabletProximity(with event: NSEvent) { nextResponder?.tabletProximity(with: event) }
    /// Passes the event to the next responder.
    @objc(cursorUpdate:) func cursorUpdate(with event: NSEvent) { nextResponder?.cursorUpdate(with: event) }

    /// Passes the event to the next responder.
    @objc(magnifyWithEvent:) func magnify(with event: NSEvent) { nextResponder?.magnify(with: event) }
    /// Passes the event to the next responder.
    @objc(rotateWithEvent:) func rotate(with event: NSEvent) { nextResponder?.rotate(with: event) }
    /// Passes the event to the next responder.
    @objc(swipeWithEvent:) func swipe(with event: NSEvent) { nextResponder?.swipe(with: event) }
    /// Passes the event to the next responder.
    @objc(smartMagnifyWithEvent:) func smartMagnify(with event: NSEvent) { nextResponder?.smartMagnify(with: event) }
    /// Passes the event to the next responder.
    @objc(changeModeWithEvent:) func changeMode(with event: NSEvent) { nextResponder?.changeMode(with: event) }
    /// Passes the event to the next responder.
    @objc(touchesBeganWithEvent:) func touchesBegan(with event: NSEvent) { nextResponder?.touchesBegan(with: event) }
    /// Passes the event to the next responder.
    @objc(touchesMovedWithEvent:) func touchesMoved(with event: NSEvent) { nextResponder?.touchesMoved(with: event) }
    /// Passes the event to the next responder.
    @objc(touchesEndedWithEvent:) func touchesEnded(with event: NSEvent) { nextResponder?.touchesEnded(with: event) }
    /// Passes the event to the next responder.
    @objc(touchesCancelledWithEvent:) func touchesCancelled(with event: NSEvent) { nextResponder?.touchesCancelled(with: event) }
    /// Passes the event to the next responder.
    @objc(quickLookWithEvent:) func quickLook(with event: NSEvent) { nextResponder?.quickLook(with: event) }
    /// Passes the event to the next responder.
    @objc(pressureChangeWithEvent:) func pressureChange(with event: NSEvent) { nextResponder?.pressureChange(with: event) }

    /// Passes the key event for a context menu to the next responder.
    @objc(contextMenuKeyDown:) func contextMenuKeyDown(_ event: NSEvent) { nextResponder?.contextMenuKeyDown(event) }
    /// Passes the help request to the next responder.
    @objc(helpRequested:) func helpRequested(_ event: NSEvent) { nextResponder?.helpRequested(event) }
    /// Whether a pen event is for handwriting; no here.
    @objc(shouldBeTreatedAsInkEvent:) func shouldBeTreatedAsInkEvent(_ event: NSEvent) -> Bool { false }

    /// Makes a responder from an archive. The next responder is left unset: it is not retained,
    /// so one read back here would outlive nothing that keeps it.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }

    /// Writes the next responder under NSNextResponder, as a reference kept only if something else
    /// in the archive writes it.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        guard coder.allowsKeyedCoding else { return }
        coder.encodeConditionalObject(nextResponder, forKey: "NSNextResponder")
    }
}
#endif
