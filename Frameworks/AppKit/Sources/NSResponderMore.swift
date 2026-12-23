#if os(macOS)
import Foundation
import ObjectiveC
import AppKitPrivate

/// What the responder's further category keeps.
final class ResponderExtras {
    var menu: NSMenu?
    var userActivity: NSUserActivity?
}

private let extrasKey = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)

extension NSResponder {
    /// The side object of the responder, made the first time it is needed.
    @nonobjc final var responderExtras: ResponderExtras {
        if let found = objc_getAssociatedObject(self, extrasKey) as? ResponderExtras { return found }
        let made = ResponderExtras()
        objc_setAssociatedObject(self, extrasKey, made, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return made
    }
}

@objc(NSResponderMore) @implementation
extension NSResponder {
    @objc(interpretKeyEvents:) func interpretKeyEvents(_ eventArray: [NSEvent]) {
        for event in eventArray where event.type == .keyDown {
            let modifiers = KeyBindings.Modifiers(event.modifierFlags)
            let commands = KeyBindings.commands(characters: event.charactersIgnoringModifiers ?? "", modifiers: modifiers)
            for command in commands {
                let selector = NSSelectorFromString(command)
                let doCommand = NSSelectorFromString("doCommandBySelector:")
                if responds(to: doCommand) {
                    ObjCMessage.send(self, doCommand, selector: selector)
                } else {
                    _ = tryToPerform(selector, with: nil)
                }
            }
            if commands.isEmpty, let text = KeyBindings.text(characters: event.characters ?? "", modifiers: modifiers) {
                let insert = NSSelectorFromString("insertText:")
                if responds(to: insert) { _ = perform(insert, with: text) }
            }
        }
    }

    @objc var menu: NSMenu? {
        get { responderExtras.menu }
        set { responderExtras.menu = newValue }
    }

    @objc var userActivity: NSUserActivity? {
        get { responderExtras.userActivity }
        set { responderExtras.userActivity = newValue }
    }

    @objc(updateUserActivityState:) func updateUserActivityState(_ userActivity: NSUserActivity) {}

    @objc func invalidateRestorableState() {}
}
#endif
