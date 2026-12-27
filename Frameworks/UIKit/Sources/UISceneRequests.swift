import Foundation
import ObjectiveC

// Requests to open and close scenes, and the values they carry: options,
// placements, destruction conditions, closure confirmations and scene
// accessories. Only one scene can be shown here, so these are kept and
// handed back as given; the application refuses what it cannot open.

nonisolated(unsafe) private var joinBehaviorKey: UInt8 = 0

@objc(UISceneCollectionJoining) @implementation
extension UIScene.ActivationRequestOptions {
    @objc var collectionJoinBehavior: UIScene.CollectionJoinBehavior {
        get { UIScene.CollectionJoinBehavior(rawValue: (objc_getAssociatedObject(self, &joinBehaviorKey) as? Int) ?? 0)! }
        set { objc_setAssociatedObject(self, &joinBehaviorKey, newValue.rawValue, .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
}

extension UIScene.ActivationRequestOptions {
    /// A new options object of the same class with the same values, as a copying property keeps.
    @nonobjc func duplicate() -> UIScene.ActivationRequestOptions {
        let made = (type(of: self) as NSObject.Type).init() as! UIScene.ActivationRequestOptions
        made.requestingScene = requestingScene
        made.collectionJoinBehavior = collectionJoinBehavior
        if let window = self as? UIWindowScene.ActivationRequestOptions, let copy = made as? UIWindowScene.ActivationRequestOptions {
            copy.preferredPresentationStyle = window.preferredPresentationStyle
            copy.__placement = window.__placement
        }
        return made
    }

    /// A copy, which the SDK does not declare and the system's class makes (UndeclaredConformances.m).
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { duplicate() }
}

// MARK: - Requests

@objc @implementation
extension __UISceneSessionActivationRequest {
    @nonobjc final var sessionRole = UISceneSession.Role.windowApplication
    @nonobjc final var existing: UISceneSession?
    @nonobjc final var requestOptions: UIScene.ActivationRequestOptions?

    @objc override init() { super.init() }

    @nonobjc fileprivate static func making(role: UISceneSession.Role, session: UISceneSession?) -> Self {
        let made = (self as NSObject.Type).init() as! Self
        made.sessionRole = role
        made.existing = session
        return made
    }

    @objc class func request() -> Self { making(role: .windowApplication, session: nil) }
    @objc(requestWithRole:) class func request(role: UISceneSession.Role) -> Self { making(role: role, session: nil) }
    @objc(requestWithSession:) class func request(session: UISceneSession) -> Self { making(role: session.role, session: session) }

    @objc var role: UISceneSession.Role { sessionRole }
    @objc var session: UISceneSession? { existing }
    @objc var userActivity: NSUserActivity?

    @objc var options: UIScene.ActivationRequestOptions? {
        get { requestOptions }
        set { requestOptions = newValue?.duplicate() }
    }

    /// A new request with the same values; requests are compared by identity.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = Self.making(role: sessionRole, session: existing)
        made.userActivity = userActivity
        made.requestOptions = requestOptions
        return made
    }

    @objc public override var description: String {
        "<UISceneSessionActivationRequest: \(Unmanaged.passUnretained(self).toOpaque()); role: \(sessionRole.rawValue)>"
    }
}

// MARK: - Closure confirmation

/// One button of a closure confirmation.
struct ClosureButton: Equatable {
    var title: String
    var style: Int
}

private enum ClosureKey {
    static let title = "_UISceneClosureConfirmationTitle"
    static let message = "_UISceneClosureConfirmationMessage"
    static let actions = "_UISceneClosureConfirmationActions"
    static let actionTitle = "_UISceneClosureActionTitle"
    static let actionStyle = "_UISceneClosureActionStyle"
}

@objc @implementation
@available(iOS 27.0, macCatalyst 27.0, *)
extension UISceneClosureConfirmation {
    @nonobjc final var title: String?
    @nonobjc final var message: String?
    @nonobjc final var buttons: [ClosureButton] = []

    @objc override init() { super.init() }

    // QUIRK: a confirmation ends with a destructive Close and a cancelling
    // Cancel button after the app's own; observed by archiving one on Mac
    // Catalyst 27, pinned by testClosureConfirmation in Tests/AppValueTests.swift.
    @objc(confirmationWithTitle:message:actions:)
    class func confirmation(title: String?, message: String?, actions: [UIAlertAction]) -> Self {
        let made = (self as NSObject.Type).init() as! Self
        made.title = title
        made.message = message
        made.buttons = actions.map { ClosureButton(title: $0.title ?? "", style: $0.style.rawValue) }
            + [ClosureButton(title: "Close", style: UIAlertAction.Style.destructive.rawValue),
               ClosureButton(title: "Cancel", style: UIAlertAction.Style.cancel.rawValue)]
        return made
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        title = coder.decodeObject(of: NSString.self, forKey: ClosureKey.title) as String?
        message = coder.decodeObject(of: NSString.self, forKey: ClosureKey.message) as String?
        let rows = coder.decodeObject(of: [NSArray.self, NSDictionary.self, NSString.self, NSNumber.self], forKey: ClosureKey.actions) as? [[String: Any]] ?? []
        buttons = rows.map { ClosureButton(title: $0[ClosureKey.actionTitle] as? String ?? "", style: $0[ClosureKey.actionStyle] as? Int ?? 0) }
    }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(title, forKey: ClosureKey.title)
        coder.encode(message, forKey: ClosureKey.message)
        let rows = buttons.map { [ClosureKey.actionTitle: $0.title, ClosureKey.actionStyle: $0.style] as NSDictionary }
        coder.encode(rows as NSArray, forKey: ClosureKey.actions)
    }

    @objc class var supportsSecureCoding: Bool { true }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = UISceneClosureConfirmation()
        made.title = title
        made.message = message
        made.buttons = buttons
        return made
    }

    /// Confirmations are equal when their titles, messages and buttons are.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UISceneClosureConfirmation else { return false }
        return other.title == title && other.message == message && other.buttons == buttons
    }

    @objc public override var hash: Int { (title?.hashValue ?? 0) ^ buttons.count }
}

// MARK: - Placements

@objc @implementation
extension __UIWindowScenePlacement {
    @objc override init() { super.init() }

    /// A new placement of the same class.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { (type(of: self) as NSObject.Type).init() }

    /// Placements are equal when they are of the same class.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSObject else { return false }
        return type(of: other) == type(of: self)
    }

    @objc public override var hash: Int { ObjectIdentifier(type(of: self)).hashValue }
}

@objc @implementation
extension __UIWindowSceneStandardPlacement {
    @objc class func standardPlacement() -> Self { (self as NSObject.Type).init() as! Self }
}

@objc @implementation
extension __UIWindowSceneProminentPlacement {
    @objc class func prominentPlacement() -> Self { (self as NSObject.Type).init() as! Self }
}

// MARK: - Window scene options

@objc @implementation
extension UIWindowScene.ActivationRequestOptions {
    @nonobjc final var storedPlacement: __UIWindowScenePlacement?

    @objc override init() { super.init() }

    @objc var preferredPresentationStyle: UIWindowScene.PresentationStyle = .automatic

    @objc(placement) var __placement: __UIWindowScenePlacement? {
        get { storedPlacement }
        set { storedPlacement = newValue?.copy() as? __UIWindowScenePlacement }
    }
}

@objc @implementation
extension UIWindowSceneDestructionRequestOptions {
    @nonobjc final var animation = 0

    @objc override init() { super.init() }

    /// Zero, none of the named animations, until set.
    @objc var windowDismissalAnimation: UIWindowScene.DismissalAnimation {
        get { UIWindowScene.DismissalAnimation(rawValue: animation)! }
        set { animation = newValue.rawValue }
    }
}

@objc @implementation
extension UIWindowScene.ActivationConfiguration {
    @nonobjc final var activity: NSUserActivity?

    /// QUIRK: a configuration made with nothing has no activity, though the
    /// property is declared non-null; observed on Mac Catalyst 27.0, pinned by
    /// runNewValueTests.
    @objc override init() { super.init() }

    @objc(initWithUserActivity:) init(__userActivity userActivity: NSUserActivity) {
        activity = userActivity
        super.init()
    }

    @objc var userActivity: NSUserActivity! { activity }
    @objc var options: UIWindowScene.ActivationRequestOptions?
    @objc var preview: UITargetedPreview?

    /// Names the activity's type.
    @objc(_compatDescription) private func compatDescription() -> String {
        "<\(NSStringFromClass(type(of: self))): \(Unmanaged.passUnretained(self).toOpaque()); activityType = \(activity?.activityType ?? "(null)")>"
    }
}

extension UIWindowScene.ActivationConfiguration {
    /// A new configuration of the same class with the same activity, a copy of the options and the same preview.
    @nonobjc func duplicate() -> UIWindowScene.ActivationConfiguration {
        let made = (type(of: self) as NSObject.Type).init() as! UIWindowScene.ActivationConfiguration
        made.activity = activity
        made.options = options?.duplicate() as? UIWindowScene.ActivationRequestOptions
        made.preview = preview
        return made
    }

    /// A copy, which the SDK does not declare and the system's class makes (UndeclaredConformances.m).
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any { duplicate() }
}
