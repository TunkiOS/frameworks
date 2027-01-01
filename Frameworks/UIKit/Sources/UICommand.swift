import Foundation
import UIKitPrivate

@objc @implementation
extension UICommandAlternate {
    @nonobjc final var alternateTitle: String?
    @nonobjc final var alternateAction: Selector?
    @nonobjc final var flags: UIKeyModifierFlags = []

    /// Makes an alternate from its values.
    @objc(initWithCompatTitle:action:modifierFlags:)
    init(_compatTitle title: String, action: Selector, modifierFlags: UIKeyModifierFlags) {
        alternateTitle = title
        alternateAction = action
        flags = modifierFlags
        super.init()
    }

    /// Makes an alternate for no keys.
    ///
    /// QUIRK: it has neither a title nor an action, though the properties are
    /// not declared so, and is read back from an archive so; observed on Mac
    /// Catalyst 27.0, pinned by runMadeMenuTests.
    @objc override init() {
        super.init()
    }

    /// Reads an alternate from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        alternateTitle = coder.decodeObject(of: NSString.self, forKey: "title") as String?
        if let name = coder.decodeObject(of: NSString.self, forKey: "action") as String? {
            alternateAction = NSSelectorFromString(name)
        }
        flags = UIKeyModifierFlags(rawValue: coder.decodeInteger(forKey: "modifierFlags"))
        super.init()
    }

    /// Writes the alternate's values.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(alternateTitle, forKey: "title")
        coder.encode(alternateAction.map { NSStringFromSelector($0) }, forKey: "action")
        coder.encode(flags.rawValue, forKey: "modifierFlags")
    }

    /// Alternates can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// The text shown while the keys are held.
    @objc var title: String! { alternateTitle }

    /// The action sent instead of the command's.
    @objc var action: Selector! { alternateAction }

    /// The keys that call the alternate up.
    @objc var modifierFlags: UIKeyModifierFlags { flags }

    /// Alternates never change, so a copy is the alternate itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// QUIRK: alternates are equal when their modifier keys are, whatever
    /// their titles and actions; observed on Mac Catalyst 27.0 through
    /// -[UICommandAlternate isEqual:], pinned by runMenuTests.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UICommandAlternate, type(of: other) == type(of: self) else { return false }
        return other.flags == flags
    }

    /// The modifier keys' hash.
    @objc public override var hash: Int { flags.rawValue }
}

@objc @implementation
extension UICommand {
    @nonobjc final let commandRecord = CommandRecord()

    /// Makes a command from its values.
    @objc(initWithCompatTitle:image:action:propertyList:alternates:)
    init(_compatTitle title: String, image: UIImage?, action: Selector, propertyList: Any?, alternates: [UICommandAlternate]) {
        super.init()
        CommandRecord.check(alternates)
        elementRecord.title = title
        elementRecord.image = image
        commandRecord.action = action
        commandRecord.propertyList = propertyList
        commandRecord.alternates = alternates
    }

    /// Makes a command with no title and the action `_nop`.
    @objc override init() {
        super.init()
    }

    /// Reads a command's values from an archive.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        if let name = coder.decodeObject(of: NSString.self, forKey: "action") as String? {
            commandRecord.action = NSSelectorFromString(name)
        }
        commandRecord.propertyList = coder.decodePropertyList(forKey: "propertyList")
        let classes: [AnyClass] = [NSArray.self, UICommandAlternate.self]
        commandRecord.alternates = coder.decodeObject(of: classes, forKey: "alternates") as? [UICommandAlternate] ?? []
        commandRecord.discoverabilityTitle = coder.decodeObject(of: NSString.self, forKey: "discoverabilityTitle") as String?
        commandRecord.attributes = UIMenuElement.Attributes(rawValue: UInt(bitPattern: coder.decodeInteger(forKey: "attributes")))
        commandRecord.state = UIMenuElement.State(rawValue: coder.decodeInteger(forKey: "state")) ?? .off
    }

    /// Read from secure archives as well.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// Writes the command's values.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(NSStringFromSelector(commandRecord.action), forKey: "action")
        coder.encode(commandRecord.propertyList, forKey: "propertyList")
        coder.encode(commandRecord.alternates as NSArray, forKey: "alternates")
        coder.encode(commandRecord.discoverabilityTitle, forKey: "discoverabilityTitle")
        coder.encode(Int(bitPattern: commandRecord.attributes.rawValue), forKey: "attributes")
        coder.encode(commandRecord.state.rawValue, forKey: "state")
    }

    /// The command's text.
    @objc public override var title: String {
        get { elementRecord.title }
        set { elementRecord.title = newValue }
    }

    /// The picture next to the title.
    @objc public override var image: UIImage? {
        get { elementRecord.image }
        set { elementRecord.image = newValue }
    }

    /// The picture shown while the command is on.
    @objc var selectedImage: UIImage? {
        get { commandRecord.selectedImage }
        set { commandRecord.selectedImage = newValue }
    }

    /// The longer title.
    @objc var discoverabilityTitle: String? {
        get { commandRecord.discoverabilityTitle }
        set { commandRecord.discoverabilityTitle = newValue }
    }

    /// The action the command sends.
    @objc var action: Selector { commandRecord.action }

    /// The value that tells commands with the same action apart.
    @objc var propertyList: Any? { commandRecord.propertyList }

    /// How the command behaves and looks.
    @objc var attributes: UIMenuElement.Attributes {
        get { commandRecord.attributes }
        set { commandRecord.attributes = newValue }
    }

    /// Whether the command shows a check mark; turning it on turns off the
    /// others of a single-selection menu it is in.
    @objc var state: UIMenuElement.State {
        get { commandRecord.state }
        set {
            commandRecord.state = newValue
            if newValue == .on { MenuSelectionGroups.turnedOn(self) }
        }
    }

    /// Whether holding the command's keys repeats it.
    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc var repeatBehavior: UIMenuElement.RepeatBehavior {
        get { UIMenuElement.RepeatBehavior(rawValue: commandRecord.repeatBehavior) ?? .automatic }
        set { commandRecord.repeatBehavior = newValue.rawValue }
    }

    /// What is performing the command, while its action is sent.
    @objc var sender: Any? { commandRecord.sender }

    /// Nothing presents popovers from a command here, so there is no source item.
    @objc var presentationSourceItem: (any UIPopoverPresentationControllerSourceItem)? { nil }

    /// The alternates.
    @objc var alternates: [UICommandAlternate] { commandRecord.alternates }

    /// Sends the action, through the application, to the target or up the
    /// responder chain, with `sender` giving the sender meanwhile.
    @objc(performWithSender:target:) func performWithSender(_ sender: Any?, target: Any?) {
        MenuSelectionGroups.chosen(self)
        let previous = commandRecord.sender
        commandRecord.sender = sender
        defer { commandRecord.sender = previous }
        _ = UIApplication.shared.sendAction(commandRecord.action, to: target, from: sender, for: nil)
    }

    /// A new command with the same values. A key command makes its own
    /// copies; the copy of any other subclass is a plain command.
    @objc(copyWithZone:) public override func copy(with zone: NSZone?) -> Any {
        let copy = UICommand(_compatTitle: title, image: image, action: commandRecord.action,
                             propertyList: commandRecord.propertyList, alternates: commandRecord.alternates)
        copy.elementRecord.take(from: elementRecord)
        copy.commandRecord.take(from: commandRecord)
        return copy
    }

    /// QUIRK: commands are equal when their class, action and property list
    /// are, whatever their titles; observed on Mac Catalyst 27.0 through
    /// -[UICommand isEqual:], pinned by runMenuTests.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UICommand, type(of: other) == type(of: self) else { return false }
        return other.commandRecord.action == commandRecord.action
            && CommandRecord.samePropertyList(other.commandRecord.propertyList, commandRecord.propertyList)
    }

    /// The action's hash.
    @objc public override var hash: Int { NSStringFromSelector(commandRecord.action).hash }

    /// QUIRK: the description names the title when there is one and the
    /// action, and a key command's key and modifier keys after them;
    /// observed on Mac Catalyst 27.0 through -[UICommand description],
    /// pinned by runMenuTests. An empty key is `<none>` and a space `<space>`; pinned by runMenuWordingTests.
    @objc public override var description: String {
        var parts = ["<\(String(describing: type(of: self))): \(MenuLeaves.address(self))"]
        if !title.isEmpty { parts.append("title = \(title)") }
        parts.append("action: \(NSStringFromSelector(commandRecord.action))")
        if let key = self as? UIKeyCommand {
            let input = key.input ?? ""
            parts.append("input: \(input.isEmpty ? "<none>" : input == " " ? "<space>" : input)")
            if let names = MenuValues.modifierDescription(key.modifierFlags.rawValue) { parts.append("modifierFlags: \(names)") }
        }
        return parts.joined(separator: "; ") + ">"
    }
}

/// A command's values, in an object of their own.
final class CommandRecord {
    var action: Selector = Selector(("_nop"))
    var propertyList: Any?
    var alternates: [UICommandAlternate] = []
    var discoverabilityTitle: String?
    var selectedImage: UIImage?
    var attributes: UIMenuElement.Attributes = []
    var state: UIMenuElement.State = .off
    var repeatBehavior = 0
    var sender: Any?

    func take(from other: CommandRecord) {
        action = other.action
        propertyList = other.propertyList
        alternates = other.alternates
        discoverabilityTitle = other.discoverabilityTitle
        selectedImage = other.selectedImage
        attributes = other.attributes
        state = other.state
        repeatBehavior = other.repeatBehavior
    }

    /// Raises for alternates that no keys, or the same keys, call up.
    ///
    /// QUIRK: the exception is NSInternalInconsistencyException; observed on
    /// Mac Catalyst 27.0, pinned by runRefusedInitTests.
    static func check(_ alternates: [UICommandAlternate]) {
        var seen: Set<Int> = []
        for alternate in alternates where alternate.flags.isEmpty || !seen.insert(alternate.flags.rawValue).inserted {
            NSException(name: .internalInconsistencyException,
                        reason: "Each alternate of a command needs modifier flags that no other alternate of the command has.").raise()
        }
    }

    /// Whether two property lists are the same: both absent, or equal objects.
    static func samePropertyList(_ one: Any?, _ other: Any?) -> Bool {
        switch (one, other) {
        case (nil, nil): return true
        case let (one?, other?): return (one as AnyObject).isEqual(other)
        default: return false
        }
    }
}
