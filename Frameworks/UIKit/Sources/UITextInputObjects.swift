import Foundation

// The small value classes of text input. A program cannot make most of them
// with values of its own; the system hands them out. What a bare instance
// holds was read from the system's classes on Mac Catalyst 27.0 and is pinned
// by TextInputTests.

// UIDictationPhrase is in UIDictationPhrase.m: the SDK's header gives it two instance variables, which an
// Objective-C implementation can declare by their names.

@objc @implementation
extension UITextInputAssistantItem {
    @nonobjc final var hidingAllowed = true
    @nonobjc final var leading: [UIBarButtonItemGroup] = []
    @nonobjc final var trailing: [UIBarButtonItemGroup] = []
    @nonobjc final var actionItem: UIBarButtonItem?

    @objc var allowsHidingShortcuts: Bool {
        get { hidingAllowed }
        set { hidingAllowed = newValue }
    }

    @objc var leadingBarButtonGroups: [UIBarButtonItemGroup] {
        get { leading }
        set { leading = newValue }
    }

    @objc var trailingBarButtonGroups: [UIBarButtonItemGroup] {
        get { trailing }
        set { trailing = newValue }
    }

    @objc(keyboardActionButtonItem) var keyboardAction: UIBarButtonItem? {
        get { actionItem }
        set { actionItem = newValue }
    }
}

@objc @implementation
extension UITextPlaceholder {
    /// Where the placeholder is; none until a text input that made it says so.
    @objc var rects: [UITextSelectionRect] { [] }
}

@objc @implementation
extension UITextInputMode {
    @nonobjc final var language: String?

    @objc var primaryLanguage: String? { language }

    /// QUIRK: the active modes are a keyboard for the person's first preferred language, then the emoji keyboard;
    /// observed on Mac Catalyst 27.0 (en-US and emoji), pinned by TextInputTests.
    @objc class var activeInputModes: [UITextInputMode] {
        InputModes.shared.withLock { modes in
            if modes.isEmpty {
                let first = Locale.preferredLanguages.first ?? "en-US"
                modes = [first, "emoji"].map { name in
                    let mode = UITextInputMode()
                    mode.language = name
                    return mode
                }
            }
            return modes
        }
    }

    /// Makes a mode with no language.
    public override init() {
        super.init()
    }

    /// Reads the language from an archive.
    ///
    /// QUIRK: an archive with no language gives no mode; observed on Mac Catalyst 27.0, pinned by
    /// runValueArchivingTests.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        guard let kept = coder.decodeObject(of: NSString.self, forKey: "primaryLanguage") as String? else { return nil }
        super.init()
        language = kept
    }

    /// Writes the language.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(language, forKey: "primaryLanguage")
    }

    @objc class var supportsSecureCoding: Bool { true }

    /// QUIRK: modes of one language are equal, so that one read from an archive is the one written; observed on Mac
    /// Catalyst 27.0, pinned by runValueArchivingTests.
    @objc(_compatIsEqual:) private func compatIsEqual(_ object: Any?) -> Bool {
        guard let other = object as? UITextInputMode else { return false }
        return other === self || (language != nil && other.language == language)
    }

    /// The same for equal modes.
    @objc(_compatHash) private func compatHash() -> Int { language?.hashValue ?? 0 }
}

/// The input modes, made once.
enum InputModes {
    static let shared = Locked<[UITextInputMode]>([])
}

/// A value behind a lock.
final class Locked<Value>: @unchecked Sendable {
    private var value: Value
    private let lock = NSLock()
    init(_ value: Value) { self.value = value }
    func withLock<Result>(_ body: (inout Value) -> Result) -> Result {
        lock.lock()
        defer { lock.unlock() }
        return body(&value)
    }
}

@objc @implementation
extension UITextInputContext {
    @nonobjc final var pencil = false
    @nonobjc final var dictation = false
    @nonobjc final var hardwareKeyboard = false

    @objc(isPencilInputExpected) final func pencilGetter() -> Bool { pencil }
    @objc(pencilInputExpected) var isPencilInputExpected: Bool {
        get { pencil }
        set { pencil = newValue }
    }

    @objc(isDictationInputExpected) final func dictationGetter() -> Bool { dictation }
    @objc(dictationInputExpected) var isDictationInputExpected: Bool {
        get { dictation }
        set { dictation = newValue }
    }

    @objc(isHardwareKeyboardInputExpected) final func hardwareKeyboardGetter() -> Bool { hardwareKeyboard }
    @objc(hardwareKeyboardInputExpected) var isHardwareKeyboardInputExpected: Bool {
        get { hardwareKeyboard }
        set { hardwareKeyboard = newValue }
    }

    /// QUIRK: each call makes a new context with nothing expected; observed on Mac Catalyst 27.0, pinned by
    /// TextInputTests.
    @objc class func current() -> UITextInputContext! {
        UITextInputContext.makeContext()
    }

    @nonobjc static func makeContext() -> UITextInputContext {
        (UITextInputContext.self as NSObject.Type).init() as! UITextInputContext
    }
}

@objc @implementation
extension UITextInputPasswordRules {
    @nonobjc final var descriptorText: String?

    /// Rules without a descriptor.
    ///
    /// QUIRK: the descriptor is nil, though the property is not declared so, and stays so in a copy and an archive;
    /// observed on Mac Catalyst 27.0, pinned by runMadeInteractionTests.
    @objc override init() {
        super.init()
    }

    @objc var passwordRulesDescriptor: String! { descriptorText }

    @objc(initWithCompatDescriptor:) init(_compatDescriptor descriptor: String) {
        descriptorText = descriptor
        super.init()
    }

    /// Reads the descriptor from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        descriptorText = coder.decodeObject(of: NSString.self, forKey: "passwordRulesDescriptor") as String?
    }

    /// Writes the descriptor under the key the system uses.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        if let descriptorText { coder.encode(descriptorText, forKey: "passwordRulesDescriptor") }
    }

    @objc class var supportsSecureCoding: Bool { true }

    /// QUIRK: a copy is a new object; observed on Mac Catalyst 27.0, pinned by TextInputTests.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        descriptorText.map { UITextInputPasswordRules(_compatDescriptor: $0) } ?? (UITextInputPasswordRules.self as NSObject.Type).init()
    }

    /// QUIRK: rules are equal when their descriptors are, but the hash stays the object's own; observed on Mac
    /// Catalyst 27.0, pinned by TextInputTests.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        (object as? UITextInputPasswordRules)?.descriptorText == descriptorText
    }

    /// The descriptor, if there is one, after the address.
    @objc public override var description: String {
        "<UITextInputPasswordRules: \(Unmanaged.passUnretained(self).toOpaque())\(descriptorText.map { "; passwordRulesDescriptor = \($0)" } ?? "")>"
    }
}
