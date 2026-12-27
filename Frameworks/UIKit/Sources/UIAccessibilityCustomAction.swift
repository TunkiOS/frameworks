import Foundation

@objc @implementation
extension UIAccessibilityCustomAction {
    @nonobjc final let actionRecord = AccessibilityActionRecord()

    /// QUIRK: an action needs a name and something to do, so making one with
    /// nothing raises NSInvalidArgumentException; observed on Mac Catalyst
    /// 27.0, pinned by runClassCreationTests.
    @objc override init() {
        super.init()
        NSException(name: .invalidArgumentException,
                    reason: "A UIAccessibilityCustomAction needs a name: make it with init(name:target:selector:) or init(name:actionHandler:).").raise()
    }

    /// Makes an action that sends a selector to a target.
    @objc(initWithName:target:selector:) convenience init(name: String, target: Any?, selector: Selector) {
        self.init(attributedName: NSAttributedString(string: name), image: nil, target: target, selector: selector)
    }

    /// Makes an action with an attributed name that sends a selector.
    @objc(initWithAttributedName:target:selector:) convenience init(attributedName: NSAttributedString, target: Any?, selector: Selector) {
        self.init(attributedName: attributedName, image: nil, target: target, selector: selector)
    }

    /// Makes an action with an image that sends a selector.
    @objc(initWithName:image:target:selector:) convenience init(name: String, image: UIImage?, target: Any?, selector: Selector) {
        self.init(attributedName: NSAttributedString(string: name), image: image, target: target, selector: selector)
    }

    /// Makes an action with an attributed name and an image that sends a
    /// selector.
    @objc(initWithAttributedName:image:target:selector:) init(attributedName: NSAttributedString, image: UIImage?, target: Any?, selector: Selector) {
        self.target = target as AnyObject?
        super.init()
        actionRecord.attributedName = attributedName.copy() as! NSAttributedString
        actionRecord.image = image
        actionRecord.selector = selector
    }

    /// Makes an action that runs a block.
    @objc(initWithName:actionHandler:) convenience init(name: String, actionHandler: @escaping UIAccessibilityCustomActionHandler) {
        self.init(attributedName: NSAttributedString(string: name), image: nil, actionHandler: actionHandler)
    }

    /// Makes an action with an attributed name that runs a block.
    @objc(initWithAttributedName:actionHandler:) convenience init(attributedName: NSAttributedString,
                                                                 actionHandler: @escaping UIAccessibilityCustomActionHandler) {
        self.init(attributedName: attributedName, image: nil, actionHandler: actionHandler)
    }

    /// Makes an action with an image that runs a block.
    @objc(initWithName:image:actionHandler:) convenience init(name: String, image: UIImage?,
                                                             actionHandler: @escaping UIAccessibilityCustomActionHandler) {
        self.init(attributedName: NSAttributedString(string: name), image: image, actionHandler: actionHandler)
    }

    /// Makes an action with an attributed name and an image that runs a
    /// block.
    @objc(initWithAttributedName:image:actionHandler:) init(attributedName: NSAttributedString, image: UIImage?,
                                                           actionHandler: @escaping UIAccessibilityCustomActionHandler) {
        super.init()
        actionRecord.attributedName = attributedName.copy() as! NSAttributedString
        actionRecord.image = image
        actionRecord.handler = actionHandler
    }

    /// The plain name, the attributed name's text.
    @objc var name: String {
        get { actionRecord.attributedName.string }
        set { actionRecord.attributedName = NSAttributedString(string: newValue) }
    }

    /// The image.
    @objc var image: UIImage? {
        get { actionRecord.image }
        set { actionRecord.image = newValue }
    }

    /// The name with its attributes.
    @objc var attributedName: NSAttributedString {
        get { actionRecord.attributedName }
        set { actionRecord.attributedName = newValue.copy() as! NSAttributedString }
    }

    /// The target, not retained.
    @objc weak var target: AnyObject?

    /// The selector; nil for an action made with a block.
    @objc var selector: Selector {
        get { actionRecord.selector ?? Selector(("")) }
        set { actionRecord.selector = newValue }
    }

    /// The block.
    @objc var actionHandler: UIAccessibilityCustomActionHandler? {
        get { actionRecord.handler }
        set { actionRecord.handler = newValue }
    }

    /// The group the action is listed in.
    @objc var category: String? {
        get { actionRecord.category }
        set { actionRecord.category = newValue }
    }
}

/// An action's values.
final class AccessibilityActionRecord {
    var attributedName = NSAttributedString()
    var image: UIImage?
    var selector: Selector?
    var handler: UIAccessibilityCustomActionHandler?
    var category: String?
}
