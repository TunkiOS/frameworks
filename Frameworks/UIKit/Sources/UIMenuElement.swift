import Foundation

@objc @implementation
extension UIMenuElement {
    @nonobjc final let elementRecord = MenuElementRecord()

    /// Makes an element with an empty title.
    @objc override init() {
        super.init()
    }

    /// Reads the title, subtitle and accessibility identifier an element was archived with.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        elementRecord.title = coder.decodeObject(of: NSString.self, forKey: "title") as String? ?? ""
        elementRecord.subtitle = coder.decodeObject(of: NSString.self, forKey: "subtitle") as String?
        elementRecord.accessibilityIdentifier = coder.decodeObject(of: NSString.self, forKey: "accessibilityIdentifier") as String?
    }

    /// Writes the title, subtitle and accessibility identifier.
    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(title, forKey: "title")
        coder.encode(subtitle, forKey: "subtitle")
        coder.encode(elementRecord.accessibilityIdentifier, forKey: "accessibilityIdentifier")
    }

    /// Elements can be read from secure archives.
    @objc class var supportsSecureCoding: Bool { true }

    /// A new element of the same class with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = (type(of: self) as NSObject.Type).init() as! UIMenuElement
        copy.elementRecord.take(from: elementRecord)
        return copy
    }

    /// The element's text.
    ///
    /// QUIRK: nil for a menu made with `init`, though the property is not declared so; observed on Mac Catalyst 27.0,
    /// pinned by runMadeMenuTests.
    @objc var title: String! { elementRecord.isUntitled ? nil : elementRecord.title }

    /// The second line of text.
    @objc var subtitle: String? {
        get { elementRecord.subtitle }
        set { elementRecord.subtitle = newValue }
    }

    /// The picture next to the title.
    @objc var image: UIImage? { elementRecord.image }

    /// Whether the image is shown.
    @available(iOS 27.0, macCatalyst 27.0, *)
    @objc var preferredImageVisibility: UIMenuElement.ImageVisibility {
        get { UIMenuElement.ImageVisibility(rawValue: elementRecord.imageVisibility) ?? .automatic }
        set { elementRecord.imageVisibility = newValue.rawValue }
    }

    /// The block told of highlighting.
    @objc var highlightStateUpdateHandler: ((UIMenuElement, Bool) -> Void)? {
        get { elementRecord.highlightHandler }
        set { elementRecord.highlightHandler = newValue }
    }
}

@objc(UIAccessibility) @implementation
extension UIMenuElement {
    /// The name tests find the element by. Copies keep it, and so does a menu made from this one with other children.
    @objc var accessibilityIdentifier: String? {
        get { elementRecord.accessibilityIdentifier }
        set { elementRecord.accessibilityIdentifier = newValue }
    }
}

/// A menu element's values, in an object of their own.
final class MenuElementRecord {
    var title = ""
    /// Whether the title was never given and reads nil.
    var isUntitled = false
    var subtitle: String?
    var image: UIImage?
    var imageVisibility = 0
    var highlightHandler: ((UIMenuElement, Bool) -> Void)?
    var accessibilityIdentifier: String?

    func take(from other: MenuElementRecord) {
        title = other.title
        isUntitled = other.isUntitled
        subtitle = other.subtitle
        image = other.image
        imageVisibility = other.imageVisibility
        highlightHandler = other.highlightHandler
        accessibilityIdentifier = other.accessibilityIdentifier
    }
}
