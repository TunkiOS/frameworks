import Foundation

@objc @implementation
extension UIKey {
    @nonobjc final var keyValues = KeyValues()

    /// An empty key: no text, no modifiers and no usage code.
    @objc override init() {
        super.init()
    }

    /// A key of the values.
    @objc(initWithCompatKeyCode:characters:charactersIgnoringModifiers:modifierFlags:)
    init(compatKeyCode keyCode: UIKeyboardHIDUsage, characters: String, charactersIgnoringModifiers: String, modifierFlags: UIKeyModifierFlags) {
        keyValues = KeyValues(keyCode: keyCode.rawValue, characters: characters,
                              charactersIgnoringModifiers: charactersIgnoringModifiers, modifierFlags: modifierFlags.rawValue)
        super.init()
    }

    /// A key read back from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        keyValues = KeyValues(
            keyCode: coder.decodeInteger(forKey: "keyCode"),
            characters: coder.decodeObject(of: NSString.self, forKey: "characters") as String? ?? "",
            charactersIgnoringModifiers: coder.decodeObject(of: NSString.self, forKey: "charactersIgnoringModifiers") as String? ?? "",
            modifierFlags: coder.decodeInteger(forKey: "modifierFlags"))
        super.init()
    }

    /// Writes the key's values to the archive.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(keyValues.keyCode, forKey: "keyCode")
        coder.encode(keyValues.characters, forKey: "characters")
        coder.encode(keyValues.charactersIgnoringModifiers, forKey: "charactersIgnoringModifiers")
        coder.encode(keyValues.modifierFlags, forKey: "modifierFlags")
    }

    /// The text the key types.
    @objc var characters: String { keyValues.characters }
    /// The text the key types without modifiers.
    @objc var charactersIgnoringModifiers: String { keyValues.charactersIgnoringModifiers }
    /// The modifiers held.
    @objc var modifierFlags: UIKeyModifierFlags { UIKeyModifierFlags(rawValue: keyValues.modifierFlags) }
    /// The usage code.
    @objc var keyCode: UIKeyboardHIDUsage { UIKeyboardHIDUsage(rawValue: keyValues.keyCode) ?? .keyboardErrorUndefined }

    /// A new key with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = UIKey()
        copy.keyValues = keyValues
        return copy
    }

    /// Keys are equal when their values are.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        (object as? UIKey)?.keyValues == keyValues
    }

    /// The same for equal keys.
    @objc public override var hash: Int { keyValues.keyCode }

    /// The key's values.
    @objc public override var description: String {
        "<UIKey: \(Unmanaged.passUnretained(self).toOpaque()); keyCode = \(keyValues.keyCode); characters = \"\(characters)\"; charactersIgnoringModifiers = \"\(charactersIgnoringModifiers)\"; modifierFlags = 0x\(String(keyValues.modifierFlags, radix: 16))>"
    }
}

/// The values a key holds.
struct KeyValues: Equatable {
    var keyCode = 0
    var characters = ""
    var charactersIgnoringModifiers = ""
    var modifierFlags = 0
}

@objc @implementation
extension UIPress {
    @nonobjc final var pressTimestamp: TimeInterval = 0
    @nonobjc final var pressPhase = UIPressPhase.began
    @nonobjc final var pressType = UIPressType.upArrow
    @nonobjc final var pressWindow: UIWindow?
    @nonobjc final var pressResponder: UIResponder?
    @nonobjc final var recognizers: [UIGestureRecognizer]?
    @nonobjc final var pressKey: UIKey?

    /// An empty press.
    @objc override init() {
        super.init()
    }

    /// A press of the key.
    @objc(initWithCompatKey:type:phase:timestamp:responder:window:)
    init(compatKey key: UIKey?, type: UIPressType, phase: UIPressPhase, timestamp: TimeInterval, responder: UIResponder?, window: UIWindow?) {
        pressKey = key
        pressType = type
        pressPhase = phase
        pressTimestamp = timestamp
        pressResponder = responder
        pressWindow = window
        super.init()
    }

    /// When the press last changed.
    @objc var timestamp: TimeInterval { pressTimestamp }
    /// Where the press is in its life.
    @objc var phase: UIPressPhase { pressPhase }
    /// The button pressed.
    @objc var type: UIPressType { pressType }
    /// The window the press is sent to.
    @objc var window: UIWindow? { pressWindow }
    /// The responder the press is sent to.
    @objc var responder: UIResponder? { pressResponder }
    /// The recognizers that receive the press.
    @objc var gestureRecognizers: [UIGestureRecognizer]? { recognizers }
    /// A key press is all or nothing.
    @objc var force: CGFloat { pressKey == nil || pressPhase == .ended || pressPhase == .cancelled ? 0 : 1 }
    /// The key pressed.
    @objc var key: UIKey? { pressKey }

    /// Moves the press on.
    @objc(_compatSetPhase:timestamp:) func _compatSetPhase(_ phase: UIPressPhase, timestamp: TimeInterval) {
        pressPhase = phase
        pressTimestamp = timestamp
    }

    /// Sets the recognizers that receive the press.
    @objc(_compatSetGestureRecognizers:) func _compatSetGestureRecognizers(_ gestureRecognizers: [UIGestureRecognizer]?) {
        recognizers = gestureRecognizers
    }
}

@objc @implementation
extension UIPressesEvent {
    @nonobjc final var presses: Set<UIPress> = []
    @nonobjc final var eventTimestamp: TimeInterval = 0

    /// An event of the presses.
    @objc(_compatEventWithPresses:timestamp:) class func _compatEvent(withPresses presses: Set<UIPress>, timestamp: TimeInterval) -> UIPressesEvent {
        let event = UIPressesEvent()
        event.presses = presses
        event.eventTimestamp = timestamp
        return event
    }

    /// A press event.
    @objc public override var type: UIEvent.EventType { .presses }

    /// When the event happened.
    @objc public override var timestamp: TimeInterval { eventTimestamp }

    /// Every press.
    @objc var allPresses: Set<UIPress> { presses }

    /// The presses the recognizer is among the receivers of.
    @objc(pressesForGestureRecognizer:) func presses(for gesture: UIGestureRecognizer) -> Set<UIPress> {
        presses.filter { $0.gestureRecognizers?.contains(gesture) ?? false }
    }
}

@objc(UIPresses) @implementation
extension UIResponder {
    /// Passes the presses on.
    @objc(pressesBegan:withEvent:) func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        next?.pressesBegan(presses, with: event)
    }

    /// Passes the presses on.
    @objc(pressesChanged:withEvent:) func pressesChanged(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        next?.pressesChanged(presses, with: event)
    }

    /// Passes the presses on.
    @objc(pressesEnded:withEvent:) func pressesEnded(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        next?.pressesEnded(presses, with: event)
    }

    /// Passes the presses on.
    @objc(pressesCancelled:withEvent:) func pressesCancelled(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        next?.pressesCancelled(presses, with: event)
    }
}
