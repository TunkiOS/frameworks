import Foundation

@objc @implementation
extension UIKey {
    @nonobjc final var keyValues = KeyValues()

    /// An empty key: no text, no modifiers and no usage code.
    ///
    /// QUIRK: the text is nil, though the properties are declared non-null;
    /// observed on Mac Catalyst 27.0, pinned by runNewValueTests.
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
            keyCode: coder.decodeInteger(forKey: KeyArchiveKey.code),
            characters: coder.decodeObject(of: NSString.self, forKey: KeyArchiveKey.characters) as String?,
            charactersIgnoringModifiers: coder.decodeObject(of: NSString.self, forKey: KeyArchiveKey.plain) as String?,
            modifierFlags: coder.decodeInteger(forKey: KeyArchiveKey.modifiers))
        super.init()
    }

    /// Writes the key's values to the archive.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(keyValues.keyCode, forKey: KeyArchiveKey.code)
        coder.encode(keyValues.characters, forKey: KeyArchiveKey.characters)
        coder.encode(keyValues.charactersIgnoringModifiers, forKey: KeyArchiveKey.plain)
        coder.encode(keyValues.modifierFlags, forKey: KeyArchiveKey.modifiers)
    }

    /// The text the key types.
    @objc var characters: String! { keyValues.characters }
    /// The text the key types without modifiers.
    @objc var charactersIgnoringModifiers: String! { keyValues.charactersIgnoringModifiers }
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

    /// The key's values, in the system's form (observed on Mac Catalyst 27.0
    /// with a key read from an archive, pinned by runNewValueTests).
    ///
    /// QUIRK: a key without text cannot be described: it raises an invalid argument exception. Observed on Mac Catalyst 27.0,
    /// pinned by runEmptyKeyTests.
    @objc public override var description: String {
        if keyValues.characters == nil || keyValues.charactersIgnoringModifiers == nil {
            NSException(name: .invalidArgumentException, reason: "a key without text has no description", userInfo: nil).raise()
        }
        return "<UIKey: \(Unmanaged.passUnretained(self).toOpaque()): characters=\(keyValues.characters ?? "(null)"), unmodified=\(keyValues.charactersIgnoringModifiers ?? "(null)"), keyCode=\(keyValues.keyCode), modifierFlags=\(keyValues.modifierFlags)>"
    }
}

/// The keys of a key's archive, as the system's UIKit writes them.
private enum KeyArchiveKey {
    static let code = "_keyCode"
    static let characters = "_modifiedInput"
    static let plain = "_unmodifiedInput"
    static let modifiers = "_modifierFlags"
}

/// The values a key holds.
struct KeyValues: Equatable {
    var keyCode = 0
    var characters: String?
    var charactersIgnoringModifiers: String?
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

    /// A key going down, with no responder yet.
    ///
    /// QUIRK: a key's press has a type of its own, 2000 and the key's usage code, which is what a recognizer's
    /// allowed press types name it by; observed with key events on Mac Catalyst 27.0, pinned by runPressDeliveryTests.
    @objc(_compatPressWithKey:timestamp:) class func _compatPress(with key: UIKey, timestamp: TimeInterval) -> UIPress {
        UIPress(compatKey: key, type: UIPressType(rawValue: 2000 + key.keyValues.keyCode) ?? .select, phase: .began,
                timestamp: timestamp, responder: nil, window: nil)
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
    ///
    /// QUIRK: a press that was cut short keeps its force; observed on Mac Catalyst 27.0, pinned by
    /// runPressDeliveryTests.
    @objc var force: CGFloat { pressKey == nil || pressPhase == .ended ? 0 : 1 }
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

    /// The modifier keys held with the keys pressed.
    @objc public override var modifierFlags: UIKeyModifierFlags {
        presses.reduce(super.modifierFlags) { $0.union($1.key?.modifierFlags ?? []) }
    }

    /// Every press.
    @objc var allPresses: Set<UIPress> { presses }

    /// The presses the recognizer is among the receivers of.
    @objc(pressesForGestureRecognizer:) func presses(for gesture: UIGestureRecognizer) -> Set<UIPress> {
        presses.filter { $0.gestureRecognizers?.contains(gesture) ?? false }
    }
}

@objc(UIPresses) @implementation
extension UIResponder {
    /// Passes the presses on. Those that reach the end of the chain do what the key does by default, so a
    /// responder that does not pass a press on keeps its key from doing anything else.
    @objc(pressesBegan:withEvent:) func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        if let next { next.pressesBegan(presses, with: event) } else { KeyDelivery.reachedEnd(presses) }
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
