import Foundation
import CoreGraphics
import ObjectiveC
import QuartzCore

// The Swift face of scenes: activation requests and placements as values
// over the Objective-C objects, the optional geometry preferences, the
// destruction conditions, the Swift initializers of window scene
// actions and configurations, and display links that call a closure.

@available(iOS 16.0, *)
extension UIWindowScene.GeometryPreferences.iOS {
  /// The orientations the scene asks for; nil when it asks for none, which an
  /// empty mask also reads as.
  public var interfaceOrientations: UIInterfaceOrientationMask? {
    get { __interfaceOrientations.isEmpty ? nil : __interfaceOrientations }
    set { __interfaceOrientations = newValue ?? [] }
  }
}
@available(iOS 16.0, macCatalyst 16.0, *)
extension UIWindowScene.GeometryPreferences.Mac {
  /// The frame the scene asks for in the system's coordinates; nil when it
  /// asks for none, kept as the null rectangle.
  public var systemFrame: CoreFoundation.CGRect? {
    get { __systemFrame.isNull ? nil : __systemFrame }
    set { __systemFrame = newValue ?? .null }
  }
}
@available(iOS 18.0, *)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIDocumentViewController.LaunchOptions {
  /// The launch screen's background.
  @_Concurrency.MainActor @preconcurrency public var background: UIKit.UIBackgroundConfiguration {
    get { backgroundValue(__background) ?? .clear() }
    set { __background = backgroundObject(newValue)! }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
extension UIWindowScene.ActivationRequestOptions {
  /// Where the new window scene should appear; nil until set.
  @_Concurrency.MainActor @preconcurrency public var placement: (any UIKit.UIWindowScenePlacement)? {
    get { __placement.flatMap(_UIWindowScenePlacementBridge.value(of:)) }
    set { __placement = newValue.flatMap(_UIWindowScenePlacementBridge.object(of:)) }
  }
}

/// Turns placements into the Objective-C objects the options keep, and back.
internal enum _UIWindowScenePlacementBridge {
  /// The Swift value of a kept placement.
  static func value(of object: __UIWindowScenePlacement) -> (any UIWindowScenePlacement)? {
    if object is __UIWindowSceneProminentPlacement { return UIWindowSceneProminentPlacement() }
    if object is __UIWindowSceneStandardPlacement { return UIWindowSceneStandardPlacement() }
    return nil
  }
  /// The object kept for a placement; the visionOS placements have none here.
  static func object(of value: any UIWindowScenePlacement) -> __UIWindowScenePlacement? {
    if value is UIWindowSceneProminentPlacement { return __UIWindowSceneProminentPlacement.prominentPlacement() }
    if value is UIWindowSceneStandardPlacement { return __UIWindowSceneStandardPlacement.standardPlacement() }
    return nil
  }
}

@available(iOS 17.0, tvOS 17.0, *)
public struct UISceneSessionActivationRequest : Swift.Hashable {
  /// The request object; copied before a change when another value shares it.
  internal var _object: __UISceneSessionActivationRequest
  private mutating func _unique() -> __UISceneSessionActivationRequest {
    if !isKnownUniquelyReferenced(&_object) {
      _object = _object.copy() as! __UISceneSessionActivationRequest
    }
    return _object
  }
  /// The role of the scene asked for.
  public var role: UISceneSession.Role {
    get { _object.role }
  }
  /// The session to bring back, if any.
  public var session: UISceneSession? {
    get { _object.session }
  }
  /// An activity handed to the scene.
  public var userActivity: Foundation.NSUserActivity? {
    get { _object.userActivity }
    set { _unique().userActivity = newValue }
  }
  /// The options of the request, copied when set.
  public var options: UIScene.ActivationRequestOptions? {
    get { _object.options }
    set { _unique().options = newValue }
  }
  /// A request for a new scene of a role.
  public init(role: UISceneSession.Role = .windowApplication, userActivity: Foundation.NSUserActivity? = nil, options: UIScene.ActivationRequestOptions? = nil) {
    _object = __UISceneSessionActivationRequest.request(role: role)
    _object.userActivity = userActivity
    _object.options = options
  }
  /// A request for an existing session's scene.
  public init(session: UISceneSession, userActivity: Foundation.NSUserActivity? = nil, options: UIScene.ActivationRequestOptions? = nil) {
    _object = __UISceneSessionActivationRequest.request(session: session)
    _object.userActivity = userActivity
    _object.options = options
  }
  /// QUIRK: requests are equal only when they are the same request (or an
  /// unchanged copy of it); two made alike are not. Observed through `==` on
  /// Mac Catalyst 27.0, pinned by runSceneOverlayTests.
  public static func == (a: UIKit.UISceneSessionActivationRequest, b: UIKit.UISceneSessionActivationRequest) -> Swift.Bool {
    a._object.isEqual(b._object)
  }
  /// Hashes the request object.
  public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_object.hash) }
  /// The hash of the request object.
  public var hashValue: Swift.Int {
    get { _object.hash }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
extension UIApplication {
  /// Asks for the scene a request describes; failures go to the error handler.
  @_Concurrency.MainActor @preconcurrency public func activateSceneSession(for request: UIKit.UISceneSessionActivationRequest, errorHandler: ((any Swift.Error) -> Swift.Void)? = nil) {
    activateSceneSession(for: request._object, errorHandler: errorHandler.map { handler in { (error: any Error) in handler(error) } })
  }
}
@available(iOS 16.0, *)
@available(watchOS, unavailable)
extension UIApplication {
  /// The address that opens the app's notification settings.
  @available(iOS 16.0, *)
  @available(watchOS, unavailable)
  nonisolated public static var openNotificationSettingsURLString: Swift.String { UIApplicationOpenNotificationSettingsURLString }
}
@available(iOS 18.2, *)
@available(visionOS, unavailable)
@available(macCatalyst, unavailable)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIApplication {
  /// Whether the app is the user's default of a category; errors from the
  /// system are thrown.
  @available(iOS 18.2, *)
  @available(visionOS, unavailable)
  @available(macCatalyst, unavailable)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  nonisolated public func isDefault(_ category: UIApplication.Category) throws -> Swift.Bool {
    var error: NSError?
    let status = _Concurrency.MainActor.assumeIsolated { self.__defaultStatus(for: category, error: &error) }
    if let error { throw error }
    return status == .isDefault
  }
}
#if !targetEnvironment(macCatalyst)
@available(iOS 18.2, *)
@available(visionOS, unavailable)
@available(macCatalyst, unavailable)
@available(tvOS, unavailable)
@available(watchOS, unavailable)
extension UIApplication.CategoryDefaultError {
  /// The user-info key of the date of the last status given.
  @available(iOS 18.2, *)
  @available(visionOS, unavailable)
  @available(macCatalyst, unavailable)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  nonisolated public static var statusLastProvidedDateErrorKey: Swift.String { __UIApplicationCategoryDefaultStatusLastProvidedDateErrorKey }
  /// The user-info key of the date after which the app may ask again.
  @available(iOS 18.2, *)
  @available(visionOS, unavailable)
  @available(macCatalyst, unavailable)
  @available(tvOS, unavailable)
  @available(watchOS, unavailable)
  nonisolated public static var retryAvailableDateErrorKey: Swift.String { __UIApplicationCategoryDefaultRetryAvailabilityDateErrorKey }
}
#endif
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIScene {
  /// A condition under which the system destroys a scene's session.
  @available(iOS 26.0, visionOS 26.0, tvOS 26.0, *)
  @available(watchOS, unavailable)
  public struct DestructionCondition : Swift.Hashable, Swift.Equatable, Swift.Sendable, Swift.CustomStringConvertible {
    /// The condition object, which never changes.
    nonisolated(unsafe) internal let _object: __UISceneDestructionCondition
    internal init(_object: __UISceneDestructionCondition) { self._object = _object }
    /// When the user dismisses the scene.
    @available(visionOS 26.0, *)
    @available(iOS, unavailable)
    @available(watchOS, unavailable)
    @available(tvOS, unavailable)
    public static var userInitiatedDismissal: UIScene.DestructionCondition {
    get { DestructionCondition(_object: __UISceneDestructionCondition.userInitiatedDismissal()) }
  }
    /// When the system disconnects the scene.
    @available(visionOS 26.0, *)
    @available(iOS, unavailable)
    @available(watchOS, unavailable)
    @available(tvOS, unavailable)
    public static var systemDisconnection: UIScene.DestructionCondition {
    get { DestructionCondition(_object: __UISceneDestructionCondition.systemDisconnection()) }
  }
    /// The name of the condition.
    public var description: Swift.String {
    get { _object.value(forKey: "kind") as? String ?? "" }
  }
    /// Conditions are equal when they are of the same kind.
    public static func == (a: UIScene.DestructionCondition, b: UIScene.DestructionCondition) -> Swift.Bool { a._object.isEqual(b._object) }
    /// Hashes the kind.
    public func hash(into hasher: inout Swift.Hasher) { hasher.combine(_object.hash) }
    /// The hash of the kind.
    public var hashValue: Swift.Int {
    get { _object.hash }
  }
  }
}
@available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
@available(watchOS, unavailable)
extension UIScene {
  /// The conditions under which the system destroys the scene's session;
  /// empty until set.
  @available(iOS 26.0, tvOS 26.0, visionOS 26.0, *)
  @available(watchOS, unavailable)
  @_Concurrency.MainActor @preconcurrency public var destructionConditions: Swift.Set<UIScene.DestructionCondition> {
    get { Set(__destructionConditions.map { DestructionCondition(_object: $0) }) }
    set { __destructionConditions = Set(newValue.map(\._object)) }
  }
}
@available(iOS 17.0, *)
public struct UIWindowSceneProminentPlacement : UIKit.UIWindowScenePlacement {
  /// A placement in front, drawing attention.
  public init() {}
  /// Prominent placements are all equal.
  public static func == (a: UIKit.UIWindowSceneProminentPlacement, b: UIKit.UIWindowSceneProminentPlacement) -> Swift.Bool { true }
  /// Hashes nothing: prominent placements are all alike.
  public func hash(into hasher: inout Swift.Hasher) {}
  /// The hash every prominent placement has.
  public var hashValue: Swift.Int {
    get {
      var hasher = Swift.Hasher()
      hash(into: &hasher)
      return hasher.finalize()
    }
  }
}
@available(iOS 17.0, *)
extension UIKit.UIWindowScenePlacement where Self == UIKit.UIWindowSceneProminentPlacement {
  /// A placement in front, drawing attention.
  public static func prominent() -> Self { UIWindowSceneProminentPlacement() }
}
@available(iOS 17.0, tvOS 17.0, *)
public struct UIWindowSceneStandardPlacement : UIKit.UIWindowScenePlacement {
  /// The system's usual place for a new window.
  public init() {}
  /// Standard placements are all equal.
  public static func == (a: UIKit.UIWindowSceneStandardPlacement, b: UIKit.UIWindowSceneStandardPlacement) -> Swift.Bool { true }
  /// Hashes nothing: standard placements are all alike.
  public func hash(into hasher: inout Swift.Hasher) {}
  /// The hash every standard placement has.
  public var hashValue: Swift.Int {
    get {
      var hasher = Swift.Hasher()
      hash(into: &hasher)
      return hasher.finalize()
    }
  }
}
@available(iOS 17.0, tvOS 17.0, *)
extension UIKit.UIWindowScenePlacement where Self == UIKit.UIWindowSceneStandardPlacement {
  /// The system's usual place for a new window.
  public static func standard() -> Self { UIWindowSceneStandardPlacement() }
}
@available(visionOS, introduced: 2.0, deprecated: 2.0, message: "UIWindowSceneReplacePlacement is deprecated. Use UIWindowScenePushPlacement instead.")
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(macCatalyst, unavailable)
public struct UIWindowSceneReplacePlacement : UIKit.UIWindowScenePlacement {
  internal let _session: UISceneSession
  /// A placement that takes the place of a session's window.
  public init(replacing sceneSession: UISceneSession) { _session = sceneSession }
  /// Placements are equal when they replace the same session.
  public static func == (a: UIKit.UIWindowSceneReplacePlacement, b: UIKit.UIWindowSceneReplacePlacement) -> Swift.Bool { a._session === b._session }
  /// Hashes the session.
  public func hash(into hasher: inout Swift.Hasher) { hasher.combine(ObjectIdentifier(_session)) }
  /// The hash of the session.
  public var hashValue: Swift.Int {
    get { ObjectIdentifier(_session).hashValue }
  }
}
@available(visionOS, introduced: 2.0, deprecated: 2.0, message: "UIWindowSceneReplacePlacement is deprecated. Use UIWindowScenePushPlacement instead.")
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(macCatalyst, unavailable)
extension UIKit.UIWindowScenePlacement where Self == UIKit.UIWindowSceneReplacePlacement {
  /// A placement that takes the place of a session's window.
  public static func replacing(_ sceneSession: UISceneSession) -> Self { UIWindowSceneReplacePlacement(replacing: sceneSession) }
}
@available(visionOS 2.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(macCatalyst, unavailable)
public struct UIWindowScenePushPlacement : UIKit.UIWindowScenePlacement {
  internal let _session: UISceneSession
  /// A placement over a session's window, which comes back when the new one closes.
  public init(target sceneSession: UISceneSession) { _session = sceneSession }
  /// Placements are equal when they go over the same session.
  public static func == (a: UIKit.UIWindowScenePushPlacement, b: UIKit.UIWindowScenePushPlacement) -> Swift.Bool { a._session === b._session }
  /// Hashes the session.
  public func hash(into hasher: inout Swift.Hasher) { hasher.combine(ObjectIdentifier(_session)) }
  /// The hash of the session.
  public var hashValue: Swift.Int {
    get { ObjectIdentifier(_session).hashValue }
  }
}
@available(visionOS 2.0, *)
@available(iOS, unavailable)
@available(tvOS, unavailable)
@available(macCatalyst, unavailable)
extension UIKit.UIWindowScenePlacement where Self == UIKit.UIWindowScenePushPlacement {
  /// A placement over a session's window.
  public static func push(onto sceneSession: UISceneSession) -> Self { UIWindowScenePushPlacement(target: sceneSession) }
}
extension UIStoryboard {
  /// The storyboard's first controller, made by the block when one is
  /// given; nil when there is none or it is not of the type asked for.
  @available(iOS 13.0, tvOS 13.0, *)
  @_Concurrency.MainActor @preconcurrency public func instantiateInitialViewController<ViewController>(creator: ((Foundation.NSCoder) -> ViewController?)? = nil) -> ViewController? where ViewController : UIViewController {
    let block: ((NSCoder) -> UIViewController?)? = creator.map { make in { coder in make(coder) } }
    let made: UIViewController? = instantiateInitialViewController(creator: block)
    return made as? ViewController
  }
  /// The controller with an identifier, made by the block when one is
  /// given. Stops the program when it is not of the type asked for.
  @available(iOS 13.0, tvOS 13.0, *)
  @_Concurrency.MainActor @preconcurrency public func instantiateViewController<ViewController>(identifier: Swift.String, creator: ((Foundation.NSCoder) -> ViewController?)? = nil) -> ViewController where ViewController : UIViewController {
    let block: ((NSCoder) -> UIViewController?)? = creator.map { make in { coder in make(coder) } }
    let made: UIViewController = instantiateViewController(withIdentifier: identifier, creator: block)
    guard let typed = made as? ViewController else {
      fatalError("the controller \(identifier) is a \(type(of: made)), not a \(ViewController.self)")
    }
    return typed
  }
}
@available(iOS 15.0, *)
extension UIWindowScene.ActivationConfiguration {
  /// A configuration for an activity, with options and the preview the new
  /// window grows from.
  convenience public init(userActivity: Foundation.NSUserActivity, options: UIWindowScene.ActivationRequestOptions? = nil, preview: UITargetedPreview? = nil) {
    self.init(__userActivity: userActivity)
    self.options = options
    self.preview = preview
  }
}
@available(iOS 15.0, *)
extension UIWindowScene.ActivationAction {
  /// An action that opens a new window from the configuration the block
  /// gives.
  ///
  /// QUIRK: in an app that shows one scene, an action with an alternate
  /// takes the alternate's title, image and nothing else given here, and
  /// one without is hidden in addition to the attributes given; observed by
  /// making them on Mac Catalyst 27.0 in a program with no scene manifest,
  /// pinned by runSceneOverlayTests.
  @_Concurrency.MainActor @preconcurrency convenience public init(title: Swift.String? = nil, subtitle: Swift.String? = nil, image: UIImage? = nil, identifier: UIAction.Identifier? = nil, discoverabilityTitle: Swift.String? = nil, attributes: UIMenuElement.Attributes = [], alternate: UIAction? = nil, _ configuration: @escaping UIWindowScene.ActivationAction.ConfigurationProvider) {
    self.init(_compatIdentifier: identifier, alternate: alternate, configurationProvider: configuration)
    if alternate != nil && !UIApplication.shared.supportsMultipleScenes { return }
    if let title { self.title = title }
    self.subtitle = subtitle
    if let image { self.image = image }
    self.discoverabilityTitle = discoverabilityTitle
    self.attributes.formUnion(attributes)
  }
}

@available(iOS 27.0, tvOS 27.0, visionOS 27.0, *)
@available(watchOS, unavailable)
extension UIWindowScene {
  /// A display link for the scene's display that calls the action with
  /// itself on each frame, or nil when the scene cannot make one. It is not
  /// yet added to a run loop.
  @_Concurrency.MainActor @preconcurrency public func displayLink(action: @escaping @Sendable (QuartzCore.CADisplayLink) -> Swift.Void) -> QuartzCore.CADisplayLink? {
    displayLink(target: _UIDisplayLinkAction(action), selector: #selector(_UIDisplayLinkAction.step(_:)))
  }
}

/// The target of a display link made with an action; the link keeps it.
private final class _UIDisplayLinkAction: NSObject {
  let action: @Sendable (QuartzCore.CADisplayLink) -> Void
  init(_ action: @escaping @Sendable (QuartzCore.CADisplayLink) -> Void) { self.action = action }
  @objc func step(_ link: QuartzCore.CADisplayLink) { action(link) }
}
