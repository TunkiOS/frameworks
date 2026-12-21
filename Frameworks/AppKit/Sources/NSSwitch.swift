#if os(macOS)
import Foundation

// A switch keeps its state as its object value and turns over when clicked.

@objc @implementation
extension NSSwitch {
    /// Whether a press began on the switch and the mouse has not come up yet.
    private var switchPressed = false

    /// The state read from the value: zero is off, -1 mixed, anything else on.
    @objc var state: NSControl.StateValue {
        get {
            switch integerValue {
            case 0: return .off
            case -1: return .mixed
            default: return .on
            }
        }
        set {
            objectValue = NSNumber(value: newValue.rawValue)
            needsDisplay = true
        }
    }

    /// A switch has one size.
    /// QUIRK: a switch wants 54 by 24 points at every control size; observed on macOS 27.0.1, pinned by CellTests.
    @objc public override var intrinsicContentSize: NSSize { NSSize(width: 54, height: 24) }

    /// Turns the switch over (a mixed switch turns off) and sends the action.
    /// QUIRK: a disabled switch still turns over and sends its action when told to click; observed on macOS 27.0.1, pinned by CellTests.
    @objc(performClick:) public override func performClick(_ sender: Any?) {
        state = state == .off ? .on : .off
        _ = sendAction(action, to: target)
    }

    /// A press on an enabled switch starts following the mouse.
    @objc(mouseDown:) public override func mouseDown(with event: NSEvent) {
        switchPressed = isEnabled
    }
    /// Dragging changes nothing until the mouse comes up.
    @objc(mouseDragged:) public override func mouseDragged(with event: NSEvent) {}
    /// The mouse coming up inside a pressed switch clicks it.
    @objc(mouseUp:) public override func mouseUp(with event: NSEvent) {
        defer { switchPressed = false }
        if switchPressed && bounds.contains(convert(event.locationInWindow, from: nil)) { performClick(nil) }
    }
}
#endif
