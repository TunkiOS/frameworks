import Foundation
import ObjectiveC
import UIKitPrivate

// Scenes: their sessions, configurations and connection options, and the
// registry that connects them and moves them through their lifecycle as
// the application's state changes.

/// The app's scenes and sessions, and how a scene is made.
@MainActor
enum SceneRegistry {
    /// The scene manifest of the `Info.plist`, when there is one.
    static var manifest: SceneManifest?
    /// Whether the app has scenes (a manifest, or a delegate that configures them).
    static var usesScenes = false
    static var sessions: [UISceneSession] = []
    /// The connected scenes, kept alive here: a session only points at its scene.
    static var scenes: [UIScene] = []

    static func reset(manifest: SceneManifest?, usesScenes: Bool) {
        self.manifest = manifest
        self.usesScenes = usesScenes
        sessions = []
        scenes = []
    }

    /// The error of a request the app cannot have.
    static func unsupported() -> NSError {
        NSError(domain: "UISceneErrorDomain", code: 0,
                userInfo: [NSLocalizedDescriptionKey: "The application does not support multiple scenes."])
    }

    /// Connects a scene for a session (a new one when nil), then brings it to
    /// `state`: the configuration comes from the delegate, else the manifest;
    /// the scene is of its class (a window scene by default), its delegate
    /// made from its class, its window from its storyboard.
    static func connect(application: UIApplication, session given: UISceneSession?, options: UIScene.ConnectionOptions, state: SceneActivation) {
        let role = UISceneSession.Role.windowApplication
        let session = given ?? UISceneSession(role: role, configuration: UISceneConfiguration(name: nil, sessionRole: role))
        var configuration = session.configuration
        if given == nil {
            if let answer = application.delegate?.application?(application, configurationForConnecting: session, options: options) {
                configuration = answer
            } else if let entry = manifest?.configuration(role: role.rawValue, name: nil) {
                configuration = UISceneConfiguration(name: entry.name, sessionRole: role)
                configuration.delegateClass = entry.delegateClassName.flatMap(NSClassFromString)
                configuration.sceneClass = entry.sceneClassName.flatMap(NSClassFromString)
            }
            session.record.configuration = configuration
            sessions.append(session)
        }
        let sceneClass = (configuration.sceneClass as? UIScene.Type) ?? UIWindowScene.self
        let scene = sceneClass.init(session: session, connectionOptions: options)
        session.record.scene = scene
        scenes.append(scene)
        if let delegateClass = configuration.delegateClass as? NSObject.Type, let made = delegateClass.init() as? any UISceneDelegate {
            scene.delegate = made
        }
        if let windowScene = scene as? UIWindowScene, let storyboard = configuration.storyboard,
           let windowDelegate = scene.delegate as? NSObject, windowDelegate.responds(to: NSSelectorFromString("setWindow:")),
           (scene.delegate as? any UIWindowSceneDelegate)?.window == nil,
           let root = storyboard.instantiateInitialViewController() as? UIViewController {
            let window = UIWindow(windowScene: windowScene)
            window.rootViewController = root
            windowDelegate.setValue(window, forKey: "window")
            window.makeKeyAndVisible()
        }
        run(SceneLifecycle.steps(from: .unattached, to: state), on: scene)
    }

    /// Disconnects a session's scene and closes the session.
    static func destroy(_ session: UISceneSession, application: UIApplication) {
        if let scene = session.scene {
            run(SceneLifecycle.steps(from: scene.record.state, to: .unattached), on: scene)
            session.record.scene = nil
            scenes.removeAll { $0 === scene }
        }
        sessions.removeAll { $0 === session }
        application.delegate?.application?(application, didDiscardSceneSessions: [session])
    }

    /// Brings every connected scene to a state.
    static func move(to state: SceneActivation) {
        for scene in scenes { run(SceneLifecycle.steps(from: scene.record.state, to: state), on: scene) }
    }

    /// Takes a scene through steps: each sets its state, tells its delegate
    /// and posts its notification.
    static func run(_ steps: [SceneStep], on scene: UIScene) {
        for step in steps {
            let delegate = scene.delegate
            switch step {
            case .willConnect:
                scene.record.state = step.resultingState
                delegate?.scene?(scene, willConnectTo: scene.session, options: scene.record.options ?? UIScene.ConnectionOptions())
            case .willEnterForeground:
                delegate?.sceneWillEnterForeground?(scene)
                scene.record.state = step.resultingState
            case .didBecomeActive:
                scene.record.state = step.resultingState
                delegate?.sceneDidBecomeActive?(scene)
            case .willResignActive:
                delegate?.sceneWillResignActive?(scene)
                scene.record.state = step.resultingState
            case .didEnterBackground:
                scene.record.state = step.resultingState
                delegate?.sceneDidEnterBackground?(scene)
            case .didDisconnect:
                scene.record.state = step.resultingState
                delegate?.sceneDidDisconnect?(scene)
            }
            NotificationCenter.default.post(name: Notification.Name(step.notificationName), object: scene)
        }
    }
}

// MARK: - Configuration and session

/// A configuration's values.
final class SceneConfigurationRecord {
    var name: String?
    var role: UISceneSession.Role
    var sceneClass: AnyClass?
    var delegateClass: AnyClass?
    var storyboard: UIStoryboard?

    init(name: String?, role: UISceneSession.Role) {
        self.name = name
        self.role = role
    }
}

@objc @implementation
extension UISceneConfiguration {
    @nonobjc final let record: SceneConfigurationRecord

    @objc(configurationWithName:sessionRole:)
    class func configuration(name: String?, sessionRole: UISceneSession.Role) -> Self {
        let made = (self as NSObject.Type).init() as! Self
        made.record.name = name
        made.record.role = sessionRole
        return made
    }

    @objc(initWithName:sessionRole:)
    init(name: String?, sessionRole: UISceneSession.Role) {
        record = SceneConfigurationRecord(name: name, role: sessionRole)
        super.init()
    }

    /// A configuration with no name, for no role.
    ///
    /// QUIRK: the role is "UISceneSessionRoleNone", which no header names; observed on Mac Catalyst 27.0, pinned by
    /// runObjectDefaultTests.
    @objc convenience override init() { self.init(name: nil, sessionRole: UISceneSession.Role(rawValue: "UISceneSessionRoleNone")) }

    @objc(initWithName:) convenience init(name: String?) { self.init(name: name, sessionRole: .windowApplication) }

    @objc var name: String? { record.name }
    @objc var role: UISceneSession.Role { record.role }

    /// The configuration's name.
    ///
    /// QUIRK: the system's has the address of the name there, by a slip that no program can use; observed on Mac Catalyst
    /// 27.0. Here it is the name itself. Pinned by runObjectDescriptionTests.
    @objc(_compatDescription) private func compatDescription() -> String {
        "<\(NSStringFromClass(type(of: self))): 0x\(String(addressNumber(self), radix: 16)); name: \(record.name ?? "0x0")>"
    }

    @objc var sceneClass: AnyClass? {
        get { record.sceneClass }
        set { record.sceneClass = newValue }
    }

    @objc var delegateClass: AnyClass? {
        get { record.delegateClass }
        set { record.delegateClass = newValue }
    }

    @objc var storyboard: UIStoryboard? {
        get { record.storyboard }
        set { record.storyboard = newValue }
    }

    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = type(of: self).configuration(name: record.name, sessionRole: record.role)
        made.record.sceneClass = record.sceneClass
        made.record.delegateClass = record.delegateClass
        made.record.storyboard = record.storyboard
        return made
    }

    // The system's archive keeps the role and the class names, not the name
    // or the storyboard object; observed by archiving one on Mac Catalyst 27.
    @objc class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(record.role.rawValue, forKey: SceneCodingKey.role)
        coder.encode(record.sceneClass.map { NSStringFromClass($0) }, forKey: SceneCodingKey.sceneClass)
        coder.encode(record.delegateClass.map { NSStringFromClass($0) }, forKey: SceneCodingKey.delegateClass)
        coder.encode(record.name, forKey: SceneCodingKey.name)
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        let role = coder.decodeObject(of: NSString.self, forKey: SceneCodingKey.role) as String?
        record = SceneConfigurationRecord(name: coder.decodeObject(of: NSString.self, forKey: SceneCodingKey.name) as String?,
                                          role: UISceneSession.Role(rawValue: role ?? UISceneSession.Role.windowApplication.rawValue))
        record.sceneClass = (coder.decodeObject(of: NSString.self, forKey: SceneCodingKey.sceneClass) as String?).flatMap(NSClassFromString)
        record.delegateClass = (coder.decodeObject(of: NSString.self, forKey: SceneCodingKey.delegateClass) as String?).flatMap(NSClassFromString)
        super.init()
    }
}

/// The keys of scene archives. The configuration and condition keys are the
/// system's; the name and the session keys are ours.
enum SceneCodingKey {
    static let role = "_UISceneConfigurationSessionRole"
    static let sceneClass = "_UISceneConfigurationSceneClassName"
    static let delegateClass = "_UISceneConfigurationDelegateClassName"
    static let name = "UISceneConfigurationName"
    static let canActivate = "_UISceneActivationConditionsCanActivatePredicate"
    static let prefers = "_UISceneActivationConditionsPrefersPredicate"
    static let sessionRole = "UISceneSessionRole"
    static let sessionConfiguration = "UISceneSessionConfiguration"
    static let sessionIdentifier = "UISceneSessionPersistentIdentifier"
    static let sessionUserInfo = "UISceneSessionUserInfo"
}

/// A session's values.
final class SceneSessionRecord {
    weak var scene: UIScene?
    var role = UISceneSession.Role.windowApplication
    var configuration = UISceneConfiguration(name: nil, sessionRole: .windowApplication)
    var identifier = UUID().uuidString
    var restoration: NSUserActivity?
    /// QUIRK: a new session's is empty, not nil, so a program can add to it at once; observed on Mac Catalyst 27.0, pinned
    /// by runObjectDefaultTests.
    var userInfo: [String: Any]? = [:]
}

@objc @implementation
extension UISceneSession {
    @nonobjc final let record = SceneSessionRecord()

    @objc override init() { super.init() }

    @nonobjc convenience init(role: UISceneSession.Role, configuration: UISceneConfiguration) {
        self.init()
        record.role = role
        record.configuration = configuration
    }

    @objc var scene: UIScene? { record.scene }
    @objc var role: UISceneSession.Role { record.role }
    @objc var configuration: UISceneConfiguration { record.configuration.copy() as! UISceneConfiguration }
    @objc var persistentIdentifier: String { record.identifier }

    /// The session's role and identifier, then its scene, configuration and user info by their classes and addresses; the
    /// words were observed on Mac Catalyst 27.0, and runObjectDescriptionTests pins them.
    @objc(_compatDescription) private func compatDescription() -> String {
        "\(briefly(self).dropLast()); role: \(record.role.rawValue); persistentIdentifier: \(record.identifier); scene: \(record.scene.map { briefly($0) } ?? "(nil)"); "
            + "configuration: \(briefly(record.configuration)); userInfo: \(record.userInfo.map { briefly($0 as NSDictionary) } ?? "(nil)")>"
    }

    @objc var stateRestorationActivity: NSUserActivity? {
        get { record.restoration }
        set { record.restoration = newValue }
    }

    @objc var userInfo: [String: Any]? {
        get { record.userInfo }
        set { record.userInfo = newValue }
    }

    /// An archived session keeps its role, configuration, identifier and the
    /// property-list values of its user info; it comes back with no scene and
    /// no restoration activity, which is not archivable.
    @objc class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(record.role.rawValue, forKey: SceneCodingKey.sessionRole)
        coder.encode(record.configuration, forKey: SceneCodingKey.sessionConfiguration)
        coder.encode(record.identifier, forKey: SceneCodingKey.sessionIdentifier)
        if let info = record.userInfo, PropertyListSerialization.propertyList(info, isValidFor: .binary) {
            coder.encode(info as NSDictionary, forKey: SceneCodingKey.sessionUserInfo)
        }
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        if let role = coder.decodeObject(of: NSString.self, forKey: SceneCodingKey.sessionRole) as String? {
            record.role = UISceneSession.Role(rawValue: role)
        }
        if let configuration = coder.decodeObject(of: UISceneConfiguration.self, forKey: SceneCodingKey.sessionConfiguration) {
            record.configuration = configuration
        }
        if let identifier = coder.decodeObject(of: NSString.self, forKey: SceneCodingKey.sessionIdentifier) as String? {
            record.identifier = identifier
        }
        let plist: [AnyClass] = [NSDictionary.self, NSArray.self, NSString.self, NSNumber.self, NSDate.self, NSData.self]
        record.userInfo = coder.decodeObject(of: plist, forKey: SceneCodingKey.sessionUserInfo) as? [String: Any]
    }
}

// MARK: - Options

/// Connection options' values.
final class ConnectionOptionsRecord {
    var contexts: Set<UIOpenURLContext> = []
    var activities: Set<NSUserActivity> = []
    var source: String?
}

@objc @implementation
extension UIScene.ConnectionOptions {
    @nonobjc final let record = ConnectionOptionsRecord()

    @objc override init() { super.init() }

    @nonobjc convenience init(urls: [URL], activities: [NSUserActivity], source: String?) {
        self.init()
        record.contexts = Set(urls.map { UIOpenURLContext(url: $0, source: source) })
        record.activities = Set(activities)
        record.source = source
    }

    @objc(_compatOptionsWithURLs:userActivities:sourceApplication:)
    class func _compatOptions(with urls: [URL], userActivities activities: [NSUserActivity], sourceApplication: String?) -> Self {
        let made = (self as NSObject.Type).init() as! Self
        made.record.contexts = Set(urls.map { UIOpenURLContext(url: $0, source: sourceApplication) })
        made.record.activities = Set(activities)
        made.record.source = sourceApplication
        return made
    }

    @objc(URLContexts) var urlContexts: Set<UIOpenURLContext> { record.contexts }
    @objc var sourceApplication: String? { record.source }
    @objc var handoffUserActivityType: String? { record.activities.first?.activityType }
    @objc var userActivities: Set<NSUserActivity> { record.activities }
    @objc var notificationResponse: UNNotificationResponse? { nil }
    @objc var shortcutItem: UIApplicationShortcutItem? { nil }
}

@objc @implementation
extension UIScene.OpenURLOptions {
    @nonobjc private final var source: String?

    @objc override init() { super.init() }

    @nonobjc convenience init(source: String?) {
        self.init()
        self.source = source
    }

    @objc var sourceApplication: String? { source }
    @objc var annotation: Any? { nil }
    @objc var openInPlace: Bool { false }
    @objc var eventAttribution: UIEventAttribution? { nil }
}

@objc @implementation
extension UIOpenURLContext {
    @nonobjc private final var link: NSURL?
    @nonobjc private final var openOptions = UIScene.OpenURLOptions()

    @objc override init() { super.init() }

    @nonobjc convenience init(url: URL, source: String?) {
        self.init()
        link = url as NSURL
        openOptions = UIScene.OpenURLOptions(source: source)
    }

    @objc(URL) var url: URL { (link ?? NSURL(fileURLWithPath: "/")) as URL }
    @objc var options: UIScene.OpenURLOptions { openOptions }
}

@objc @implementation
extension UIScene.OpenExternalURLOptions {
    @objc var universalLinksOnly = false
    @objc var eventAttribution: UIEventAttribution?

    @objc override init() { super.init() }
}

@objc @implementation
extension UIScene.ActivationRequestOptions {
    @objc var requestingScene: UIScene?

    @objc override init() { super.init() }
}

@objc @implementation
extension UISceneDestructionRequestOptions {
    @objc override init() { super.init() }
}

@objc @implementation
extension UISceneActivationConditions {
    /// Every content identifier can activate the scene; none is preferred.
    @objc var canActivateForTargetContentIdentifierPredicate = NSPredicate(value: true)
    @objc var prefersToActivateForTargetContentIdentifierPredicate = NSPredicate(value: false)

    @objc override init() { super.init() }

    @objc class var supportsSecureCoding: Bool { true }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {
        coder.encode(canActivateForTargetContentIdentifierPredicate, forKey: SceneCodingKey.canActivate)
        coder.encode(prefersToActivateForTargetContentIdentifierPredicate, forKey: SceneCodingKey.prefers)
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        if let can = coder.decodeObject(of: NSPredicate.self, forKey: SceneCodingKey.canActivate) {
            can.allowEvaluation()
            canActivateForTargetContentIdentifierPredicate = can
        }
        if let prefers = coder.decodeObject(of: NSPredicate.self, forKey: SceneCodingKey.prefers) {
            prefers.allowEvaluation()
            prefersToActivateForTargetContentIdentifierPredicate = prefers
        }
    }

    /// Conditions are equal when their predicates are; observed on Mac
    /// Catalyst 27, where two new conditions compare equal.
    @objc(isEqual:) public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UISceneActivationConditions else { return false }
        return other.canActivateForTargetContentIdentifierPredicate == canActivateForTargetContentIdentifierPredicate
            && other.prefersToActivateForTargetContentIdentifierPredicate == prefersToActivateForTargetContentIdentifierPredicate
    }

    @objc public override var hash: Int { canActivateForTargetContentIdentifierPredicate.hash }

    /// Both predicates.
    @objc(_compatDescription) private func compatDescription() -> String {
        "<\(NSStringFromClass(type(of: self))): \(Unmanaged.passUnretained(self).toOpaque()) can=\(canActivateForTargetContentIdentifierPredicate), prefers=\(prefersToActivateForTargetContentIdentifierPredicate)>"
    }
}

/// Copies, which the SDK does not declare and the system's class makes (UndeclaredConformances.m).
extension UISceneActivationConditions {
    /// New conditions with the same predicates.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let made = (type(of: self) as NSObject.Type).init() as! UISceneActivationConditions
        made.canActivateForTargetContentIdentifierPredicate = canActivateForTargetContentIdentifierPredicate
        made.prefersToActivateForTargetContentIdentifierPredicate = prefersToActivateForTargetContentIdentifierPredicate
        return made
    }
}

// MARK: - Scenes

/// A scene's values.
final class SceneRecord {
    var state = SceneActivation.unattached
    /// The session and options the scene was made with; none for a scene made with nothing.
    var session: UISceneSession?
    var options: UIScene.ConnectionOptions?
    var title: String?
    var subtitle: String?
    var conditions: UISceneActivationConditions?

    init() {}

    init(session: UISceneSession, options: UIScene.ConnectionOptions) {
        self.session = session
        self.options = options
        title = ""
        subtitle = ""
        conditions = UISceneActivationConditions()
    }
}

@objc @implementation
extension UIScene {
    @nonobjc final let record: SceneRecord

    /// QUIRK: a scene made with nothing belongs to no session, stays
    /// unattached, and has no title, subtitle, activation conditions or, for a
    /// window scene, screen and windows, though the properties are declared
    /// non-null; observed on Mac Catalyst 27.0, pinned by runNewSceneTests.
    @objc override init() {
        record = SceneRecord()
        super.init()
    }

    @objc(initWithSession:connectionOptions:)
    init(session: UISceneSession, connectionOptions: UIScene.ConnectionOptions) {
        record = SceneRecord(session: session, options: connectionOptions)
        super.init()
    }

    @objc var session: UISceneSession! { record.session }
    @objc var delegate: (any UISceneDelegate)?
    @objc var activationState: UIScene.ActivationState { UIScene.ActivationState(rawValue: record.state.rawValue) ?? .unattached }

    /// The application, so that actions go on from the scene to it.
    @objc(nextResponder) public override var next: UIResponder? { UIApplication.shared }

    @objc(openURL:options:completionHandler:)
    func open(_ url: URL, options: UIScene.OpenExternalURLOptions?, completionHandler completion: ((Bool) -> Void)?) {
        UIApplication.shared.open(url, options: [:], completionHandler: completion)
    }

    @objc var title: String! {
        get { record.title }
        set { record.title = newValue ?? (record.session == nil ? nil : "") }
    }

    @objc var subtitle: String! {
        get { record.subtitle }
        set { record.subtitle = newValue }
    }

    @objc var activationConditions: UISceneActivationConditions! {
        get { record.conditions }
        set { record.conditions = newValue }
    }

    /// The scene's role, identifier and state.
    ///
    /// QUIRK: a scene with no session shows a null pointer for its role and
    /// identifier; observed on Mac Catalyst 27.0, pinned by runNewSceneTests.
    @objc(_compatDescription) private func compatDescription() -> String {
        let state: String
        switch record.state {
        case .unattached: state = "Unattached"
        case .foregroundActive: state = "ForegroundActive"
        case .foregroundInactive: state = "ForegroundInactive"
        case .background: state = "Background"
        }
        let role = record.session?.role.rawValue ?? "0x0", identifier = record.session?.persistentIdentifier ?? "0x0"
        return "<\(NSStringFromClass(type(of: self))): \(Unmanaged.passUnretained(self).toOpaque()); role: \(role); persistentIdentifier: \(identifier); activationState: UISceneActivationState\(state)>"
    }
}

@objc @implementation
extension UIWindowScene {
    /// The one screen; none for a scene of no session.
    @objc var screen: UIScreen! { record.session == nil ? nil : UIScreen.main }

    /// The application's; unknown for a scene of no session.
    @objc var interfaceOrientation: UIInterfaceOrientation { record.session == nil ? .unknown : UIApplication.shared.statusBarOrientation }

    /// The screen's traits with the scene's overrides laid over them.
    @objc var traitCollection: UITraitCollection { TraitEnvironments.collection(of: self) }

    @objc(traitCollectionDidChange:) func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {}

    /// The windows given to this scene, lowest level first.
    @objc var windows: [UIWindow]! {
        let own = WindowRegistry.all.filter { $0.windowScene === self }
        return own.isEmpty && record.session == nil ? nil : own
    }

    @objc var keyWindow: UIWindow? {
        guard let key = KeyWindow.current, key.windowScene === self else { return nil }
        return key
    }

    @objc(fullScreen) var isFullScreen: Bool {
        @objc(isFullScreen) get { record.session != nil }
    }
    @objc var sizeRestrictions: UISceneSizeRestrictions? { nil }

    /// An iPhone or iPad request turns the interface to an orientation the
    /// scene supports among those asked for (the delegate's answer, else the
    /// application's) and tells the delegate the geometry changed; the
    /// handler hears when there is none. A Mac request is refused: windows
    /// cannot be moved here.
    @objc(requestGeometryUpdateWithPreferences:errorHandler:)
    func requestGeometryUpdate(with geometryPreferences: UIWindowScene.GeometryPreferences, errorHandler: ((any Error) -> Void)?) {
        guard let preferences = geometryPreferences as? UIWindowScene.GeometryPreferences.iOS else {
            errorHandler?(NSError(domain: "UISceneErrorDomain", code: 100,
                                  userInfo: [NSLocalizedDescriptionKey: "The requested geometry update is not supported."]))
            return
        }
        let application = UIApplication.shared
        let delegate = self.delegate as? any UIWindowSceneDelegate
        var supported = application.supportedInterfaceOrientations(for: keyWindow).rawValue
        if #available(iOS 27.0, macCatalyst 27.0, *), let answer = delegate?.supportedInterfaceOrientations?(for: self) {
            supported = answer.rawValue
        }
        switch OrientationRequest.resolve(requested: preferences.__interfaceOrientations.rawValue, supported: supported,
                                          current: application.statusBarOrientation.rawValue) {
        case .turn(let orientation):
            let previous = effectiveGeometry
            application.statusBarOrientation = UIInterfaceOrientation(rawValue: orientation) ?? .portrait
            if #available(iOS 26.0, macCatalyst 26.0, *), previous.interfaceOrientation.rawValue != orientation {
                delegate?.windowScene?(self, didUpdateEffectiveGeometry: previous)
            }
        case .denied:
            errorHandler?(NSError(domain: "UISceneErrorDomain", code: 101,
                                  userInfo: [NSLocalizedDescriptionKey: "None of the requested orientations are supported by the app."]))
        }
    }
}

// MARK: - Windows in scenes

/// A weak reference kept as an associated object.
private final class WeakScene: NSObject {
    weak var scene: UIWindowScene?
    init(_ scene: UIWindowScene?) { self.scene = scene }
}

nonisolated(unsafe) private var windowSceneKey: UInt8 = 0

@objc(UIWindowSceneAdditions) @implementation
extension UIWindow {
    @objc(initWithWindowScene:) convenience init(windowScene: UIWindowScene) {
        self.init(frame: windowScene.screen.bounds)
        self.windowScene = windowScene
    }

    @objc weak var windowScene: UIWindowScene? {
        get { (objc_getAssociatedObject(self, &windowSceneKey) as? WeakScene)?.scene }
        set { objc_setAssociatedObject(self, &windowSceneKey, WeakScene(newValue), .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
    }
}
