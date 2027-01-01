import Foundation
import UIKitPrivate

@objc @implementation
extension UIAction {
    @nonobjc final let actionRecord = ActionRecord()

    /// Gives the action its title, image, identifier (generated when nil) and handler.
    @objc(_compatConfigureWithTitle:image:identifier:handler:)
    func _compatConfigure(title: String, image: UIImage?, identifier: UIAction.Identifier?, handler: @escaping (UIAction) -> Void) {
        elementRecord.title = title
        elementRecord.image = image
        actionRecord.identifier = identifier?.rawValue ?? ActionRecord.generatedIdentifier()
        actionRecord.handler = handler
    }

    /// Makes an action with an empty title and a generated identifier, as copying does.
    @objc public override init() {
        super.init()
    }

    /// Reads the identifier along with the element's values.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        if let identifier = coder.decodeObject(of: NSString.self, forKey: "identifier") as String? {
            actionRecord.identifier = identifier
        }
    }

    /// Read from secure archives as well.
    @objc public override class var supportsSecureCoding: Bool { true }

    /// Writes the identifier along with the element's values.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        coder.encode(actionRecord.identifier, forKey: "identifier")
    }

    /// The action's text.
    @objc public override var title: String {
        get { elementRecord.title }
        set { elementRecord.title = newValue }
    }

    /// The picture next to the title.
    @objc public override var image: UIImage? {
        get { elementRecord.image }
        set { elementRecord.image = newValue }
    }

    /// The picture shown while the action is on.
    @objc var selectedImage: UIImage? {
        get { actionRecord.selectedImage }
        set { actionRecord.selectedImage = newValue }
    }

    /// Whether holding the action's keys repeats it.
    @available(iOS 26.0, macCatalyst 26.0, *)
    @objc var repeatBehavior: UIMenuElement.RepeatBehavior {
        get { UIMenuElement.RepeatBehavior(rawValue: actionRecord.repeatBehavior) ?? .automatic }
        set { actionRecord.repeatBehavior = newValue.rawValue }
    }

    /// Nothing presents popovers from an action here, so there is no source item.
    @objc var presentationSourceItem: (any UIPopoverPresentationControllerSourceItem)? { nil }

    /// Runs the handler with the sender; an action ignores the target.
    @objc(performWithSender:target:) func performWithSender(_ sender: Any?, target: Any?) {
        perform(sender: sender)
    }

    /// The longer title.
    @objc var discoverabilityTitle: String? {
        get { actionRecord.discoverabilityTitle }
        set { actionRecord.discoverabilityTitle = newValue }
    }

    /// The action's name.
    @objc var identifier: UIAction.Identifier { UIAction.Identifier(rawValue: actionRecord.identifier) }

    /// How the action behaves and looks.
    @objc var attributes: UIMenuElement.Attributes {
        get { actionRecord.attributes }
        set { actionRecord.attributes = newValue }
    }

    /// Whether the action shows a check mark.
    @objc var state: UIMenuElement.State {
        get { actionRecord.state }
        set {
            actionRecord.state = newValue
            if newValue == .on { MenuSelectionGroups.turnedOn(self) }
        }
    }

    /// What is performing the action, while its handler runs.
    @objc var sender: Any? { actionRecord.sender }

    /// A new action with the same values and handler, and the same identifier.
    @objc(copyWithZone:) public override func copy(with zone: NSZone?) -> Any {
        let copy = super.copy(with: zone) as! UIAction
        copy.actionRecord.take(from: actionRecord)
        return copy
    }

    /// Actions are equal when their class, identifier, titles, attributes and state are.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIAction, type(of: other) == type(of: self) else { return false }
        return other.actionRecord.identifier == actionRecord.identifier && other.title == title
            && other.subtitle == subtitle && other.discoverabilityTitle == discoverabilityTitle
            && other.attributes == attributes && other.state == state
    }

    /// The identifier's hash, so equal actions hash alike.
    @objc public override var hash: Int { actionRecord.identifier.hash }

    /// The title and the image when there are any, and the attributes.
    ///
    /// QUIRK: the other values are left out; observed on Mac Catalyst 27.0, pinned by runObjectDescriptionTests.
    @objc(_compatDescription) private func compatDescription() -> String {
        var parts = ["<\(NSStringFromClass(type(of: self))): \(MenuLeaves.address(self))"]
        if !title.isEmpty { parts.append("title = \(title)") }
        if let image { parts.append("image = \(image.describedInMenu)") }
        if let names = MenuValues.attributeDescription(attributes.rawValue) { parts.append("attributes = \(names)") }
        return parts.joined(separator: "; ") + ">"
    }

    /// Runs the handler with a sender, which `sender` reads while it runs.
    @nonobjc final func perform(sender: Any?) {
        MenuSelectionGroups.chosen(self)
        let previous = actionRecord.sender
        actionRecord.sender = sender
        defer { actionRecord.sender = previous }
        actionRecord.handler?(self)
    }
}

/// An action's values, in an object of their own.
final class ActionRecord {
    /// QUIRK: a generated identifier is "com.apple.action.dynamic." and a UUID string; observed on Mac Catalyst 27.0 through UIAction.identifier, pinned by runControlTests.
    static func generatedIdentifier() -> String { "com.apple.action.dynamic." + UUID().uuidString }

    var identifier = ActionRecord.generatedIdentifier()
    var discoverabilityTitle: String?
    var selectedImage: UIImage?
    var repeatBehavior = 0
    var attributes: UIMenuElement.Attributes = []
    var state: UIMenuElement.State = .off
    var handler: ((UIAction) -> Void)?
    var sender: Any?

    func take(from other: ActionRecord) {
        identifier = other.identifier
        discoverabilityTitle = other.discoverabilityTitle
        selectedImage = other.selectedImage
        repeatBehavior = other.repeatBehavior
        attributes = other.attributes
        state = other.state
        handler = other.handler
    }
}
