import Foundation

// The notification settings an app registered before the UserNotifications
// framework: actions, the categories that group them, and the settings that
// name the kinds of notification. Actions are compared by identity, the
// categories and settings by value; all archive under the keys the system's
// UIKit writes (observed by archiving them on Mac Catalyst 27).

/// An action's values.
struct NotificationActionValues {
    var identifier: String?
    var title: String?
    var behavior: UInt = 0
    var parameters: [AnyHashable: Any]?
    var activationMode: UInt = 0
    var authenticationRequired = false
    var destructive = false
}

private enum ActionKey {
    static let identifier = "kIdentifierKey"
    static let title = "kTitleKey"
    static let behavior = "kBehaviorKey"
    static let parameters = "kParametersKey"
    static let activationMode = "kActivationModeKey"
    static let authenticationRequired = "kIsAuthenticationRequiredKey"
    static let destructive = "kIsDestructiveKey"
    static let categoryIdentifier = "kCategoryIdentifierKey"
    static let actionsByContext = "kActionsByContextKey"
}

@objc @implementation
extension UIUserNotificationAction {
    @nonobjc final var values = NotificationActionValues()

    @objc override init() { super.init() }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        values.identifier = coder.decodeObject(of: NSString.self, forKey: ActionKey.identifier) as String?
        values.title = coder.decodeObject(of: NSString.self, forKey: ActionKey.title) as String?
        values.behavior = UInt(max(coder.decodeInteger(forKey: ActionKey.behavior), 0))
        values.parameters = coder.decodeObject(of: [NSDictionary.self, NSString.self, NSNumber.self, NSArray.self, NSDate.self, NSData.self], forKey: ActionKey.parameters) as? [AnyHashable: Any]
        values.activationMode = UInt(max(coder.decodeInteger(forKey: ActionKey.activationMode), 0))
        values.authenticationRequired = coder.decodeBool(forKey: ActionKey.authenticationRequired)
        values.destructive = coder.decodeBool(forKey: ActionKey.destructive)
    }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(Int(values.activationMode), forKey: ActionKey.activationMode)
        coder.encode(Int(values.behavior), forKey: ActionKey.behavior)
        coder.encode(values.identifier, forKey: ActionKey.identifier)
        coder.encode(values.authenticationRequired, forKey: ActionKey.authenticationRequired)
        coder.encode(values.destructive, forKey: ActionKey.destructive)
        coder.encode(values.parameters.map { $0 as NSDictionary }, forKey: ActionKey.parameters)
        coder.encode(values.title, forKey: ActionKey.title)
    }

    @objc class var supportsSecureCoding: Bool { true }

    /// A new action with the same values.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = UIUserNotificationAction()
        made.values = values
        return made
    }

    /// A new mutable action with the same values.
    @objc(mutableCopyWithZone:) func mutableCopy(with zone: NSZone?) -> Any {
        let made = UIMutableUserNotificationAction()
        made.values = values
        return made
    }

    @objc var identifier: String? { values.identifier }
    @objc var title: String? { values.title }
    @objc var behavior: UIUserNotificationActionBehavior { UIUserNotificationActionBehavior(rawValue: values.behavior) ?? .default }
    /// Empty until set.
    @objc var parameters: [AnyHashable: Any] { values.parameters ?? [:] }
    @objc var activationMode: UIUserNotificationActivationMode { UIUserNotificationActivationMode(rawValue: values.activationMode) ?? .foreground }
    @objc(authenticationRequired) var isAuthenticationRequired: Bool {
        @objc(isAuthenticationRequired) get { values.authenticationRequired }
    }
    @objc(destructive) var isDestructive: Bool {
        @objc(isDestructive) get { values.destructive }
    }

    @objc public override var description: String {
        let behavior = values.behavior == 1 ? "UIUserNotificationActionBehaviorTextInput" : "UIUserNotificationActionBehaviorDefault"
        let mode = values.activationMode == 1 ? "UIUserNotificationActivationModeBackground" : "UIUserNotificationActivationModeForeground"
        return "<\(NSStringFromClass(type(of: self))): \(Unmanaged.passUnretained(self).toOpaque()); identifier: \(values.identifier ?? "(null)"), title: \(values.title ?? "(null)"), behavior: \(behavior), activationMode: \(mode), isAuthenticationRequired:\(values.authenticationRequired ? "YES" : "NO"), isDestructive:\(values.destructive ? "YES" : "NO"), parameters: \(values.parameters.map { "\($0 as NSDictionary)" } ?? "(null)")>"
    }
}

@objc @implementation
extension UIMutableUserNotificationAction {
    /// Archives of the mutable class are read as securely as the immutable one's.
    @objc public override class var supportsSecureCoding: Bool { true }

    @objc public override var identifier: String? {
        get { values.identifier }
        set { values.identifier = newValue }
    }
    @objc public override var title: String? {
        get { values.title }
        set { values.title = newValue }
    }
    @objc public override var behavior: UIUserNotificationActionBehavior {
        get { UIUserNotificationActionBehavior(rawValue: values.behavior) ?? .default }
        set { values.behavior = newValue.rawValue }
    }
    @objc public override var parameters: [AnyHashable: Any] {
        get { values.parameters ?? [:] }
        set { values.parameters = newValue }
    }
    @objc public override var activationMode: UIUserNotificationActivationMode {
        get { UIUserNotificationActivationMode(rawValue: values.activationMode) ?? .foreground }
        set { values.activationMode = newValue.rawValue }
    }
    @objc(authenticationRequired) public override var isAuthenticationRequired: Bool {
        @objc(isAuthenticationRequired) get { values.authenticationRequired }
        @objc(setAuthenticationRequired:) set { values.authenticationRequired = newValue }
    }
    @objc(destructive) public override var isDestructive: Bool {
        @objc(isDestructive) get { values.destructive }
        @objc(setDestructive:) set { values.destructive = newValue }
    }
}

// MARK: - Categories

@objc @implementation
extension UIUserNotificationCategory {
    @nonobjc final var categoryIdentifier: String?
    /// The actions of each context that has some.
    @nonobjc final var actionsByContext: [UInt: [UIUserNotificationAction]] = [:]

    @objc override init() { super.init() }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        categoryIdentifier = coder.decodeObject(of: NSString.self, forKey: ActionKey.categoryIdentifier) as String?
        let classes: [AnyClass] = [NSDictionary.self, NSNumber.self, NSArray.self, UIUserNotificationAction.self]
        if let table = coder.decodeObject(of: classes, forKey: ActionKey.actionsByContext) as? [NSNumber: [UIUserNotificationAction]] {
            for (context, actions) in table { actionsByContext[context.uintValue] = actions }
        }
    }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        var table: [NSNumber: [UIUserNotificationAction]] = [:]
        for (context, actions) in actionsByContext { table[NSNumber(value: context)] = actions }
        coder.encode(table as NSDictionary, forKey: ActionKey.actionsByContext)
        coder.encode(categoryIdentifier, forKey: ActionKey.categoryIdentifier)
    }

    @objc class var supportsSecureCoding: Bool { true }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = UIUserNotificationCategory()
        made.categoryIdentifier = categoryIdentifier
        made.actionsByContext = actionsByContext
        return made
    }

    @objc(mutableCopyWithZone:) func mutableCopy(with zone: NSZone?) -> Any {
        let made = UIMutableUserNotificationCategory()
        made.categoryIdentifier = categoryIdentifier
        made.actionsByContext = actionsByContext
        return made
    }

    @objc var identifier: String? { categoryIdentifier }

    @objc(actionsForContext:) func actions(for context: UIUserNotificationActionContext) -> [UIUserNotificationAction]? {
        actionsByContext[context.rawValue]
    }

    /// Categories are equal when their identifiers and actions are.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIUserNotificationCategory else { return false }
        return other.categoryIdentifier == categoryIdentifier && other.actionsByContext == actionsByContext
    }

    @objc public override var hash: Int { categoryIdentifier?.hashValue ?? 0 }

    @objc public override var description: String {
        var table: [NSNumber: [UIUserNotificationAction]] = [:]
        for (context, actions) in actionsByContext { table[NSNumber(value: context)] = actions }
        return "<\(NSStringFromClass(type(of: self))): \(Unmanaged.passUnretained(self).toOpaque()); identifier: \(categoryIdentifier ?? "(null)"), actions: \(table as NSDictionary)>"
    }
}

@objc @implementation
extension UIMutableUserNotificationCategory {
    /// Archives of the mutable class are read as securely as the immutable one's.
    @objc public override class var supportsSecureCoding: Bool { true }

    @objc public override var identifier: String? {
        get { categoryIdentifier }
        set { categoryIdentifier = newValue }
    }

    @objc(setActions:forContext:) func setActions(_ actions: [UIUserNotificationAction]?, for context: UIUserNotificationActionContext) {
        actionsByContext[context.rawValue] = actions
    }
}

// MARK: - Settings

@objc @implementation
extension UIUserNotificationSettings {
    @nonobjc final var kinds: UIUserNotificationType = []
    @nonobjc final var categorySet: Set<UIUserNotificationCategory>?

    @objc override init() { super.init() }

    /// Settings holding copies of the categories.
    @objc(settingsForTypes:categories:) class func settings(types: UIUserNotificationType, categories: Set<UIUserNotificationCategory>?) -> Self {
        let made = (self as NSObject.Type).init() as! Self
        made.kinds = types
        made.categorySet = Set((categories ?? []).map { $0.copy() as! UIUserNotificationCategory })
        return made
    }

    @objc var types: UIUserNotificationType { kinds }
    @objc var categories: Set<UIUserNotificationCategory>? { categorySet }

    /// Settings are equal when they have the same types and categories.
    ///
    /// QUIRK: settings made with `init` have no set of categories, and are equal to none, not even to themselves; observed on
    /// Mac Catalyst 27.0, pinned by runValueOddityTests.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIUserNotificationSettings, let categorySet else { return false }
        return other.kinds == kinds && other.categorySet == categorySet
    }

    @objc public override var hash: Int { Int(kinds.rawValue) }

    @objc public override var description: String {
        let names = [(UIUserNotificationType.alert, "UIUserNotificationTypeAlert"), (.badge, "UIUserNotificationTypeBadge"), (.sound, "UIUserNotificationTypeSound")]
            .filter { kinds.contains($0.0) }.map(\.1)
        let categories = (categorySet ?? []).isEmpty ? "" : "categories: \(categorySet! as NSSet);"
        return "<\(NSStringFromClass(type(of: self))): \(Unmanaged.passUnretained(self).toOpaque()); types: (\(names.isEmpty ? "none" : names.joined(separator: " ")));\(categories)>"
    }
}

/// Copies and archives, which the SDK does not declare and the system's class has (UndeclaredConformances.m).
extension UIUserNotificationSettings {
    private enum Key {
        static let categories = "kUserNotificationCategoriesKey"
        static let types = "kUserNotificationTypesKey"
    }

    /// New settings of the same class with the same types and categories.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = (type(of: self) as NSObject.Type).init() as! UIUserNotificationSettings
        made.kinds = kinds
        made.categorySet = categorySet
        return made
    }

    @objc class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(categorySet.map { $0 as NSSet }, forKey: Key.categories)
        coder.encode(Int(kinds.rawValue), forKey: Key.types)
    }

    @objc(initWithCoder:) convenience init?(coder: NSCoder) {
        self.init()
        kinds = UIUserNotificationType(rawValue: UInt(truncatingIfNeeded: coder.decodeInteger(forKey: Key.types)))
        categorySet = coder.decodeObject(of: [NSSet.self, UIUserNotificationCategory.self], forKey: Key.categories) as? Set<UIUserNotificationCategory>
    }
}

extension UIUserNotificationSettings {
    /// The Swift initializer for the class method `+settingsForTypes:categories:`.
    public convenience init(types: UIUserNotificationType, categories: Set<UIUserNotificationCategory>?) {
        self.init()
        kinds = types
        categorySet = Set((categories ?? []).map { $0.copy() as! UIUserNotificationCategory })
    }
}
