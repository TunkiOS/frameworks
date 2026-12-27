import Foundation

// Quick actions: their icons and the items the application keeps in
// `shortcutItems`. Items are values: equal when every value is, and the
// immutable class's copy is the item itself.

/// What an icon shows.
enum ShortcutIconSource: Equatable {
    case system(Int)
    case template(String)
    case symbol(String)
}

@objc @implementation
extension UIApplicationShortcutIcon {
    @nonobjc final var source = ShortcutIconSource.system(0)

    @objc override init() { super.init() }

    @nonobjc fileprivate static func making(_ source: ShortcutIconSource) -> Self {
        let made = (self as NSObject.Type).init() as! Self
        made.source = source
        return made
    }

    // Mac Catalyst's UIKit answers nil from these factories, having no Home
    // Screen; iOS documents an icon, which is what they make here.
    @objc(iconWithType:) class func icon(type: UIApplicationShortcutIcon.IconType) -> Self { making(.system(type.rawValue)) }
    @objc(iconWithTemplateImageName:) class func icon(templateImageName: String) -> Self { making(.template(templateImageName)) }
    @objc(iconWithSystemImageName:) class func icon(systemImageName: String) -> Self { making(.symbol(systemImageName)) }

    /// Icons do not change, so a copy is the icon itself.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }
}

/// An item's values.
final class ShortcutItemRecord {
    var type = ""
    var title = ""
    var subtitle: String?
    var icon: UIApplicationShortcutIcon?
    var userInfo: [String: any NSSecureCoding]?
    var target: Any?

    func copy() -> ShortcutItemRecord {
        let made = ShortcutItemRecord()
        made.type = type
        made.title = title
        made.subtitle = subtitle
        made.icon = icon
        made.userInfo = userInfo
        made.target = target
        return made
    }
}

/// A copy of a value that can be copied, else the value.
func copiedValue(_ value: Any?) -> Any? {
    guard let value else { return nil }
    if let copying = value as? NSCopying { return copying.copy(with: nil) }
    return value
}

@objc @implementation
extension UIApplicationShortcutItem {
    @nonobjc final var record = ShortcutItemRecord()

    /// QUIRK: an item needs a type and a title, so making one with nothing
    /// raises NSInvalidArgumentException; observed on Mac Catalyst 27.0,
    /// pinned by runClassCreationTests.
    @objc override init() {
        super.init()
        NSException(name: .invalidArgumentException,
                    reason: "A \(NSStringFromClass(Swift.type(of: self))) needs a type and a title: make it with init(type:localizedTitle:).").raise()
    }

    @objc(initWithType:localizedTitle:localizedSubtitle:icon:userInfo:)
    init(type: String, localizedTitle: String, localizedSubtitle: String?, icon: UIApplicationShortcutIcon?, userInfo: [String: any NSSecureCoding]?) {
        record.type = type
        record.title = localizedTitle
        record.subtitle = localizedSubtitle
        record.icon = icon
        record.userInfo = userInfo
        super.init()
    }

    @objc(initWithType:localizedTitle:) convenience init(type: String, localizedTitle: String) {
        self.init(type: type, localizedTitle: localizedTitle, localizedSubtitle: nil, icon: nil, userInfo: nil)
    }

    @objc var type: String { record.type }
    @objc var localizedTitle: String { record.title }
    @objc var localizedSubtitle: String? { record.subtitle }
    @objc var icon: UIApplicationShortcutIcon? { record.icon }
    @objc var userInfo: [String: any NSSecureCoding]? { record.userInfo }
    @objc var targetContentIdentifier: Any? { record.target }

    /// The item itself: it does not change.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { self }

    /// A mutable item with the same values.
    @objc(mutableCopyWithZone:) func mutableCopy(with zone: NSZone?) -> Any {
        let made = UIMutableApplicationShortcutItem(type: "", localizedTitle: "")
        made.record = record.copy()
        return made
    }

    /// Items are equal when their types, titles, subtitles, icons, user info
    /// and target identifiers are.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIApplicationShortcutItem else { return false }
        if other === self { return true }
        let a = record, b = other.record
        return a.type == b.type && a.title == b.title && a.subtitle == b.subtitle
            && same(a.icon, b.icon) && same(a.userInfo.map { $0 as NSDictionary }, b.userInfo.map { $0 as NSDictionary })
            && same(a.target as AnyObject?, b.target as AnyObject?)
    }

    @objc public override var hash: Int { record.type.hashValue ^ record.title.hashValue }

    @objc public override var description: String {
        "<\(NSStringFromClass(Swift.type(of: self))): \(Unmanaged.passUnretained(self).toOpaque()); type: \(record.type), title: \(record.title)>"
    }
}

/// Whether two optional objects are both nil or equal.
private func same(_ a: AnyObject?, _ b: AnyObject?) -> Bool {
    switch (a, b) {
    case (nil, nil): return true
    case let (a?, b?): return a.isEqual(b)
    default: return false
    }
}

@objc @implementation
extension UIMutableApplicationShortcutItem {
    @objc public override var type: String {
        get { super.type }
        set { record.type = newValue }
    }
    @objc public override var localizedTitle: String {
        get { super.localizedTitle }
        set { record.title = newValue }
    }
    @objc public override var localizedSubtitle: String? {
        get { record.subtitle }
        set { record.subtitle = newValue }
    }
    @objc public override var icon: UIApplicationShortcutIcon? {
        get { record.icon }
        set { record.icon = newValue }
    }
    @objc public override var userInfo: [String: any NSSecureCoding]? {
        get { record.userInfo }
        set { record.userInfo = newValue }
    }
    @objc public override var targetContentIdentifier: Any? {
        get { record.target }
        set { record.target = copiedValue(newValue) }
    }

    /// An immutable item with the same values.
    @objc(copyWithZone:) public override func copy(with zone: NSZone?) -> Any {
        let made = UIApplicationShortcutItem(type: "", localizedTitle: "")
        made.record = record.copy()
        return made
    }
}

extension UIApplicationShortcutIcon {
    /// The Swift initializer for the class method `+iconWithType:`.
    public convenience init(type: UIApplicationShortcutIcon.IconType) {
        self.init()
        source = .system(type.rawValue)
    }

    /// The Swift initializer for the class method `+iconWithTemplateImageName:`.
    public convenience init(templateImageName: String) {
        self.init()
        source = .template(templateImageName)
    }

    /// The Swift initializer for the class method `+iconWithSystemImageName:`.
    public convenience init(systemImageName: String) {
        self.init()
        source = .symbol(systemImageName)
    }
}
