import Foundation

@objc @implementation
extension UIKeyCommand {
    @nonobjc final let keyRecord = KeyCommandRecord()

    /// QUIRK: a key command made with init has no key, no title and the
    /// action `_nop`; observed on Mac Catalyst 27.0 through -[UIKeyCommand
    /// action], pinned by runMenuTests.
    @objc override init() {
        super.init()
    }

    /// Reads a key command's values from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        keyRecord.input = coder.decodeObject(of: NSString.self, forKey: "input") as String?
        keyRecord.modifierFlags = UIKeyModifierFlags(rawValue: coder.decodeInteger(forKey: "modifierFlags"))
        keyRecord.wantsPriority = coder.decodeBool(forKey: "wantsPriorityOverSystemBehavior")
        if coder.containsValue(forKey: "allowsAutomaticLocalization") {
            keyRecord.localizes = coder.decodeBool(forKey: "allowsAutomaticLocalization")
            keyRecord.mirrors = coder.decodeBool(forKey: "allowsAutomaticMirroring")
        }
    }

    /// Read from secure archives as well.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// Writes the key command's values.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(keyRecord.input, forKey: "input")
        coder.encode(keyRecord.modifierFlags.rawValue, forKey: "modifierFlags")
        coder.encode(keyRecord.wantsPriority, forKey: "wantsPriorityOverSystemBehavior")
        coder.encode(keyRecord.localizes, forKey: "allowsAutomaticLocalization")
        coder.encode(keyRecord.mirrors, forKey: "allowsAutomaticMirroring")
    }

    /// Gives a new key command its values.
    @objc(_compatConfigureWithTitle:image:action:input:modifierFlags:propertyList:alternates:)
    func _compatConfigure(title: String, image: UIImage?, action: Selector, input: String, modifierFlags: UIKeyModifierFlags, propertyList: Any?, alternates: [UICommandAlternate]) {
        elementRecord.title = title
        elementRecord.image = image
        commandRecord.action = action
        commandRecord.propertyList = propertyList
        commandRecord.alternates = alternates
        keyRecord.input = input
        keyRecord.modifierFlags = modifierFlags
    }

    /// The command's text.
    @objc public override var title: String {
        get { super.title }
        set { super.title = newValue }
    }

    /// The picture next to the title.
    @objc public override var image: UIImage? {
        get { super.image }
        set { super.image = newValue }
    }

    /// The longer title.
    @objc public override var discoverabilityTitle: String? {
        get { super.discoverabilityTitle }
        set { super.discoverabilityTitle = newValue }
    }

    /// The action the keys send.
    @objc public override var action: Selector { super.action }

    /// The value that tells commands apart.
    @objc public override var propertyList: Any? { super.propertyList }

    /// How the command behaves and looks.
    @objc public override var attributes: UIMenuElement.Attributes {
        get { super.attributes }
        set { super.attributes = newValue }
    }

    /// Whether the command shows a check mark.
    @objc public override var state: UIMenuElement.State {
        get { super.state }
        set { super.state = newValue }
    }

    /// The alternates.
    @objc public override var alternates: [UICommandAlternate] { super.alternates }

    /// The key.
    @objc var input: String? { keyRecord.input }

    /// The modifier keys.
    @objc var modifierFlags: UIKeyModifierFlags { keyRecord.modifierFlags }

    /// Whether the command wins over the system's use of its keys; off at first.
    @objc var wantsPriorityOverSystemBehavior: Bool {
        get { keyRecord.wantsPriority }
        set { keyRecord.wantsPriority = newValue }
    }

    /// Whether the keys may follow the keyboard's layout; on at first.
    @objc var allowsAutomaticLocalization: Bool {
        get { keyRecord.localizes }
        set { keyRecord.localizes = newValue }
    }

    /// Whether the keys may be mirrored in right-to-left layouts; on at first.
    @objc var allowsAutomaticMirroring: Bool {
        get { keyRecord.mirrors }
        set { keyRecord.mirrors = newValue }
    }

    /// A new key command with the same values.
    @objc(copyWithZone:) public override func copy(with zone: NSZone?) -> Any {
        let copy = UIKeyCommand()
        copy.elementRecord.take(from: elementRecord)
        copy.commandRecord.take(from: commandRecord)
        copy.keyRecord.take(from: keyRecord)
        return copy
    }

    /// QUIRK: key commands are equal when their class, key and modifier keys
    /// are, whatever their actions and property lists; observed on Mac
    /// Catalyst 27.0 through -[UIKeyCommand isEqual:], pinned by runMenuTests.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIKeyCommand, type(of: other) == type(of: self) else { return false }
        return other.keyRecord.input == keyRecord.input && other.keyRecord.modifierFlags == keyRecord.modifierFlags
    }

    /// The key's and modifier keys' hash.
    @objc public override var hash: Int { (keyRecord.input ?? "").hash ^ keyRecord.modifierFlags.rawValue }
}

@objc(UIResponderKeyCommands) @implementation
extension UIResponder {
    /// A plain responder offers no key commands.
    @objc var keyCommands: [UIKeyCommand]? { nil }
}

/// A key command's values, in an object of their own.
final class KeyCommandRecord {
    var input: String?
    var modifierFlags: UIKeyModifierFlags = []
    var wantsPriority = false
    var localizes = true
    var mirrors = true

    func take(from other: KeyCommandRecord) {
        input = other.input
        modifierFlags = other.modifierFlags
        wantsPriority = other.wantsPriority
        localizes = other.localizes
        mirrors = other.mirrors
    }
}
