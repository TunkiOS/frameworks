#if os(macOS)
import Foundation
import ObjectiveC
import AppKitPrivate

// The text input context. Without input methods a key down event becomes
// either text or a command by the standard key bindings, and the client gets
// insertText:replacementRange: or doCommandBySelector:. The behaviour was read
// from the system's AppKit (macOS 27.0.1) and is pinned by TextInputTests.

private let contextKey = UnsafeMutableRawPointer.allocate(byteCount: 1, alignment: 1)

/// The modifier keys of an event, as the key bindings name them.
private func bindingModifiers(_ flags: NSEvent.ModifierFlags) -> KeyBindings.Modifiers {
    var modifiers: KeyBindings.Modifiers = []
    if flags.contains(.shift) { modifiers.insert(.shift) }
    if flags.contains(.control) { modifiers.insert(.control) }
    if flags.contains(.option) { modifiers.insert(.option) }
    if flags.contains(.command) { modifiers.insert(.command) }
    return modifiers
}

@objc @implementation
extension NSTextInputContext {
    private weak var heldClient: AnyObject?
    private var glyphInfo = false
    private var locales: [String]?
    private var inputSource: String? = "com.apple.keylayout.US"

    /// The input context of the key window's first responder.
    /// QUIRK: activate does not make a context current; it is the first responder's of the key window; observed on macOS 27.0.1, pinned by TextInputTests.
    @objc(currentInputContext) class var current: NSTextInputContext? {
        (NSWindow._compatKeyWindow()?.firstResponder as? NSView)?.inputContext
    }

    /// A context for the client.
    @objc(initWithClient:) init(client: any NSTextInputClient) {
        heldClient = client
        super.init()
    }

    @objc var client: any NSTextInputClient {
        unsafeBitCast(heldClient, to: (any NSTextInputClient).self)
    }

    @objc var acceptsGlyphInfo: Bool { get { glyphInfo } set { glyphInfo = newValue } }
    @objc var allowedInputSourceLocales: [String]? { get { locales } set { locales = newValue } }

    /// Nothing to switch: there are no input methods.
    @objc func activate() {}
    /// Nothing to switch: there are no input methods.
    @objc func deactivate() {}

    /// A key down event becomes a command when the key bindings give one, else text when the key types some, else the noop: command; every key down is taken.
    /// QUIRK: a key with no binding and no text, such as a command key or a function key, is sent as doCommandBySelector: with noop:, and the event counts as handled; text is inserted with the replacement range {NSNotFound, 0}; observed on macOS 27.0.1, pinned by TextInputTests.
    @objc(handleEvent:) func handle(_ event: NSEvent) -> Bool {
        guard event.type == .keyDown, let target = heldClient else { return false }
        let client = unsafeBitCast(target, to: (any NSTextInputClient).self)
        let modifiers = bindingModifiers(event.modifierFlags)
        let plain = event.charactersIgnoringModifiers ?? ""
        let commands = KeyBindings.commands(characters: plain, modifiers: modifiers)
        if !commands.isEmpty {
            for command in commands { client.doCommand(by: NSSelectorFromString(command)) }
        } else if let text = KeyBindings.text(characters: event.characters ?? "", modifiers: modifiers) {
            client.insertText(text, replacementRange: NSRange(location: NSNotFound, length: 0))
        } else {
            client.doCommand(by: NSSelectorFromString("noop:"))
        }
        return true
    }

    /// The client keeps its composed text as it is.
    @objc func discardMarkedText() {
        guard let target = heldClient else { return }
        let client = unsafeBitCast(target, to: (any NSTextInputClient).self)
        if client.hasMarkedText() { client.unmarkText() }
    }

    /// Nothing is cached, so there is nothing to recompute.
    @objc func invalidateCharacterCoordinates() {}
    /// Nothing to do without input methods.
    @objc func textInputClientWillStartScrollingOrZooming() {}
    /// Nothing to do without input methods.
    @objc func textInputClientDidEndScrollingOrZooming() {}
    /// Nothing to do without input methods.
    @objc func textInputClientDidUpdateSelection() {}
    /// Nothing to do without input methods.
    @objc func textInputClientDidScroll() {}

    /// The one input source: the U.S. keyboard layout.
    @objc var keyboardInputSources: [String]? { ["com.apple.keylayout.US"] }
    @objc var selectedKeyboardInputSource: String? { get { inputSource } set { inputSource = newValue } }

    /// The source's identifier, after its last dot.
    @objc(localizedNameForInputSource:) class func localizedName(forInputSource inputSourceIdentifier: String) -> String? {
        inputSourceIdentifier.split(separator: ".").last.map(String.init)
    }
}

@objc(NSTextInputContext) @implementation
extension NSView {
    /// A context for a view that takes text input (one that answers insertText:replacementRange:), kept with the view; nil for other views.
    /// QUIRK: a plain view has no input context, and a text input client gets the same one each time; observed on macOS 27.0.1, pinned by TextInputTests.
    @objc var inputContext: NSTextInputContext? {
        guard responds(to: NSSelectorFromString("insertText:replacementRange:")) else { return nil }
        if let context = objc_getAssociatedObject(self, contextKey) as? NSTextInputContext { return context }
        let context = NSTextInputContext(client: unsafeBitCast(self, to: (any NSTextInputClient).self))
        objc_setAssociatedObject(self, contextKey, context, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return context
    }
}
#endif
