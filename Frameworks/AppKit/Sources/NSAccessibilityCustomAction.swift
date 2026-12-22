#if os(macOS)
import Foundation

private final class CustomActionState {
    var name = ""
    var handler: (() -> Bool)?
    weak var target: NSObjectProtocol?
    var selector: Selector?
}

@objc @implementation
extension NSAccessibilityCustomAction {
    @nonobjc private var action = CustomActionState()

    /// An action that runs a block.
    @objc(initWithName:handler:) init(name: String, handler: (() -> Bool)?) {
        super.init()
        action.name = name
        action.handler = handler
    }

    /// An action that sends a message to a target.
    @objc(initWithName:target:selector:) init(name: String, target: NSObjectProtocol, selector: Selector) {
        super.init()
        action.name = name
        action.target = target
        action.selector = selector
    }

    /// The words the user is shown.
    @objc var name: String {
        get { action.name }
        set { action.name = newValue }
    }

    /// The block run, if any.
    @objc var handler: (() -> Bool)? {
        get { action.handler }
        set { action.handler = newValue }
    }

    /// The object sent the message; held weakly.
    @objc weak var target: NSObjectProtocol? {
        get { action.target }
        set { action.target = newValue }
    }

    /// The message sent, if any.
    @objc var selector: Selector? {
        get { action.selector }
        set { action.selector = newValue }
    }
}
#endif
