#if os(macOS)
import Foundation
import ObjectiveC
import AppKitPrivate

/// What the responder's further category keeps.
final class ResponderExtras {
    var menu: NSMenu?
    var userActivity: NSUserActivity?
    var touchBar: NSTouchBar?
    var touchBarMade = false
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
            var modifiers: KeyBindings.Modifiers = []
            let flags = event.modifierFlags
            if flags.contains(.shift) { modifiers.insert(.shift) }
            if flags.contains(.control) { modifiers.insert(.control) }
            if flags.contains(.option) { modifiers.insert(.option) }
            if flags.contains(.command) { modifiers.insert(.command) }
            if let command = KeyBindings.command(characters: event.charactersIgnoringModifiers ?? "", modifiers: modifiers) {
                let selector = NSSelectorFromString(command)
                let doCommand = NSSelectorFromString("doCommandBySelector:")
                if responds(to: doCommand) {
                    typealias Call = @convention(c) (AnyObject, Selector, Selector) -> Void
                    unsafeBitCast(method(for: doCommand), to: Call.self)(self, doCommand, selector)
                } else {
                    _ = tryToPerform(selector, with: nil)
                }
            } else if let text = KeyBindings.text(characters: event.characters ?? "", modifiers: modifiers) {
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

    @objc var touchBar: NSTouchBar? {
        get {
            let extras = responderExtras
            if extras.touchBar == nil, !extras.touchBarMade {
                extras.touchBarMade = true
                extras.touchBar = makeTouchBar()
            }
            return extras.touchBar
        }
        set {
            responderExtras.touchBarMade = true
            responderExtras.touchBar = newValue
        }
    }

    @objc func makeTouchBar() -> NSTouchBar? { nil }
    @objc func invalidateRestorableState() {}
}
#endif
