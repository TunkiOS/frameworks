import Foundation
import CoreGraphics
import UIKitPrivate

@objc @implementation
extension UIApplication {
    @nonobjc private let record = ApplicationRecord()

    /// Only UIKit makes the application object: `UIApplicationMain`, or `shared` when it is first asked for.
    ///
    /// QUIRK: a program that makes one, even before there is any, gets an NSInternalInconsistencyException;
    /// observed on Mac Catalyst 27.0, pinned by runClassCreationTests.
    @objc override init() {
        super.init()
        guard !ApplicationHolder.isMaking else { return }
        NSException(name: .internalInconsistencyException,
                    reason: "A program has one \(NSStringFromClass(type(of: self))), which UIApplicationMain makes: use UIApplication.shared.",
                    userInfo: nil).raise()
    }

    /// The application object, made when first asked for.
    @objc(sharedApplication) class var shared: UIApplication {
        if let made = ApplicationHolder.shared { return made }
        let made = ApplicationHolder.make { UIApplication() }
        ApplicationHolder.shared = made
        return made
    }

    /// The delegate, which is not retained.
    @objc unowned(unsafe) var delegate: (any UIApplicationDelegate)?

    /// Inactive until launched.
    @objc var applicationState: UIApplication.State { record.state }

    /// The getter of `idleTimerDisabled`, under the name the header gives it.
    @objc(isIdleTimerDisabled) final func idleTimerGetter() -> Bool { record.idleTimerDisabled }
    /// A flag the platform layer reads; nothing here dims anything.
    @objc(idleTimerDisabled) var isIdleTimerDisabled: Bool {
        get { record.idleTimerDisabled }
        set { record.idleTimerDisabled = newValue }
    }

    /// The window that takes keyboard input.
    @objc var keyWindow: UIWindow? { KeyWindow.current }

    /// Every window of the app that still exists, lowest level first.
    @objc var windows: [UIWindow] { WindowRegistry.all }

    /// The delegate if it is a responder, after the application, so a delegate can take actions.
    @objc(nextResponder) public override var next: UIResponder? { delegate as? UIResponder }

    // MARK: Events

    /// Gives a touch event to the windows it belongs to: each touch goes to the window it began in; one
    /// that has no window yet goes to the front visible window that contains its location, else the key
    /// window. A press goes to the window it is tied to, a new one to the key window; a hover or scroll event
    /// goes to the front window under the pointer, but a trackpad's scroll, pinch or turn stays with the window it
    /// began in. A shake goes to the key window, a remote control's button to the first responder.
    @objc(sendEvent:) func sendEvent(_ event: UIEvent) {
        if let step = event.values.scroll {
            (ScrollDelivery.window(goingOnWith: step) ?? front(containing: step.location))?.sendEvent(event)
            return
        }
        if let step = event.values.transform {
            (TransformDelivery.window(goingOnWith: step) ?? front(containing: step.location))?.sendEvent(event)
            return
        }
        if event.type == .remoteControl {
            MotionDelivery.deliverRemoteControl(event, in: self)
            return
        }
        if event.type == .hover {
            let pointer = event.values.touches.first
            let over = pointer.flatMap { $0.phase == .regionExited ? nil : front(containing: $0.windowLocation) }
            // Leaving every window is told to one of them all the same, so that hovering ends.
            (over ?? keyWindow ?? windows.last)?.sendEvent(event)
            return
        }
        if let event = event as? UIPressesEvent {
            var targets: [UIWindow] = []
            for press in event.allPresses {
                if let window = press.window ?? keyWindow, !targets.contains(where: { $0 === window }) { targets.append(window) }
            }
            for window in targets { window.sendEvent(event) }
            return
        }
        guard event.type == .touches, let touches = event.allTouches else {
            keyWindow?.sendEvent(event)
            return
        }
        var targets: [UIWindow] = []
        for touch in touches {
            let window = touch.window ?? front(containing: touch.windowLocation) ?? keyWindow
            if let window, !targets.contains(where: { $0 === window }) { targets.append(window) }
        }
        for window in targets { window.sendEvent(event) }
    }

    /// Sends an action. With a target, the target takes it if it responds. Without, the search starts at
    /// the key window's first responder, or else the sender if that is a responder, and goes up the
    /// responder chain to the first one that can perform the action (`canPerformAction:withSender:`);
    /// the application is the end of that chain. The action takes the sender, or the sender and the event,
    /// or nothing.
    @objc(sendAction:to:from:forEvent:) func sendAction(_ action: Selector, to target: Any?, from sender: Any?, for event: UIEvent?) -> Bool {
        var receiver: NSObject?
        if let target {
            receiver = target as? NSObject
            guard let object = receiver, object.responds(to: action) else { return false }
        } else {
            let start = keyWindow?.windowRecord.firstResponder ?? (sender as? UIResponder)
            receiver = start?.target(forAction: action, withSender: sender) as? NSObject
            if receiver == nil, canPerformAction(action, withSender: sender) { receiver = self }
        }
        guard let receiver else { return false }
        let name = NSStringFromSelector(action)
        switch name.filter({ $0 == ":" }).count {
        case 0: _ = receiver.perform(action)
        case 1: _ = receiver.perform(action, with: sender)
        default: _ = receiver.perform(action, with: sender, with: event)
        }
        return true
    }

    // MARK: URLs

    /// Whether the URL's scheme was registered as one that can be opened.
    @objc(canOpenURL:) func canOpenURL(_ url: URL) -> Bool {
        guard let scheme = url.scheme?.lowercased() else { return false }
        return record.schemes.contains(scheme)
    }

    /// Records the URL, if it can be opened, and reports to the handler whether it could.
    @objc(openURL:options:completionHandler:)
    func open(_ url: URL, options: [UIApplication.OpenExternalURLOptionsKey: Any], completionHandler completion: (@MainActor @Sendable (Bool) -> Void)?) {
        let opened = canOpenURL(url)
        if opened { record.opened.append(url) }
        completion?(opened)
    }

    /// Makes a scheme openable.
    @objc(_compatRegisterScheme:) func _compatRegisterScheme(_ scheme: String) { record.schemes.insert(scheme.lowercased()) }
    /// The URLs opened, in order.
    @objc var _compatOpenedURLs: [URL] { record.opened }

    /// Hands the delegate a URL from outside; false if there is no delegate or it does not take URLs.
    @objc(_compatReceiveURL:options:) func _compatReceive(_ url: URL, options: [UIApplication.OpenURLOptionsKey: Any]?) -> Bool {
        delegate?.application?(self, open: url, options: options ?? [:]) ?? false
    }

    // MARK: Lifecycle

    /// Launches: the delegate is set, told the app finished launching (the app is inactive for that), and
    /// then the app becomes active.
    @objc(_compatLaunchWithDelegate:options:)
    func _compatLaunch(with delegate: (any UIApplicationDelegate)?, options: [UIApplication.LaunchOptionsKey: Any]?) {
        if let delegate { self.delegate = delegate }
        finishLaunching(options: options, info: nil)
    }

    /// Launches as UIApplicationMain does, without running the run loop.
    @objc(_compatLaunchWithDelegateClassName:info:)
    func _compatLaunch(withDelegateClassName delegateClassName: String?, info: [String: Any]?) {
        let info = info ?? Bundle.main.infoDictionary ?? [:]
        if let name = delegateClassName, let type = NSClassFromString(name) as? NSObject.Type,
           let made = type.init() as? any UIApplicationDelegate {
            record.retainedDelegate = made
            delegate = made
        }
        finishLaunching(options: nil, info: info)
    }

    @objc(_compatApplicationOfClassNamed:) class func _compatApplication(ofClassNamed className: String?) -> UIApplication {
        if ApplicationHolder.shared == nil, let className, let type = NSClassFromString(className) as? NSObject.Type,
           type != UIApplication.self, let made = ApplicationHolder.make({ type.init() as? UIApplication }) {
            ApplicationHolder.install(made)
        }
        return shared
    }

    /// Becomes active, telling the delegate (or, in a scene app, the
    /// foreground scenes) and posting the change; nothing if it already is.
    @objc func _compatBecomeActive() {
        guard record.state != .active else { return }
        record.state = .active
        if !SceneRegistry.usesScenes { delegate?.applicationDidBecomeActive?(self) }
        SceneRegistry.move(to: .foregroundActive)
        post(UIApplication.didBecomeActiveNotification)
    }

    /// Becomes inactive, telling the delegate first; only an active app does.
    @objc func _compatResignActive() {
        guard record.state == .active else { return }
        if !SceneRegistry.usesScenes { delegate?.applicationWillResignActive?(self) }
        SceneRegistry.move(to: .foregroundInactive)
        post(UIApplication.willResignActiveNotification)
        record.state = .inactive
    }

    /// Goes to the background, resigning first if active, then telling the delegate.
    @objc func _compatEnterBackground() {
        guard record.state != .background else { return }
        _compatResignActive()
        record.state = .background
        if !SceneRegistry.usesScenes { delegate?.applicationDidEnterBackground?(self) }
        SceneRegistry.move(to: .background)
        post(UIApplication.didEnterBackgroundNotification)
    }

    /// Returns from the background, telling the delegate; the app is inactive until it is made active.
    @objc func _compatEnterForeground() {
        guard record.state == .background else { return }
        if !SceneRegistry.usesScenes { delegate?.applicationWillEnterForeground?(self) }
        SceneRegistry.move(to: .foregroundInactive)
        post(UIApplication.willEnterForegroundNotification)
        record.state = .inactive
    }

    /// Tells the delegate the app is about to end.
    @objc func _compatTerminate() {
        delegate?.applicationWillTerminate?(self)
        post(UIApplication.willTerminateNotification)
    }

    /// Tells the delegate about a memory warning.
    @objc func _compatReceiveMemoryWarning() {
        delegate?.applicationDidReceiveMemoryWarning?(self)
        post(UIApplication.didReceiveMemoryWarningNotification)
    }

    @objc func _compatExpireBackgroundTasks() { _ = record.backgroundTasks.expireAll() }

    // MARK: Interaction and the status bar

    @objc func beginIgnoringInteractionEvents() { record.ignoringDepth += 1 }
    @objc func endIgnoringInteractionEvents() { record.ignoringDepth = max(record.ignoringDepth - 1, 0) }
    @objc(ignoringInteractionEvents) var isIgnoringInteractionEvents: Bool {
        @objc(isIgnoringInteractionEvents) get { record.ignoringDepth > 0 }
    }

    @objc(openURL:) func open(_ url: URL) -> Bool {
        let opened = canOpenURL(url)
        if opened { record.opened.append(url) }
        return opened
    }

    @objc(networkActivityIndicatorVisible) var isNetworkActivityIndicatorVisible: Bool {
        @objc(isNetworkActivityIndicatorVisible) get { record.networkActivity }
        set { record.networkActivity = newValue }
    }

    // The status bar values; statusBarStyle, statusBarHidden and
    // statusBarOrientation read and set them (UnretainedReferences.m).

    @objc(_compatStatusBarStyle) private var compatStatusBarStyle: UIStatusBarStyle {
        get { UIStatusBarStyle(rawValue: record.statusBar.style) ?? .default }
        set { record.statusBar.style = newValue.rawValue }
    }

    @objc(_compatStatusBarHidden) private var compatStatusBarHidden: Bool {
        get { record.statusBar.hidden }
        set { record.statusBar.hidden = newValue }
    }

    @objc(_compatStatusBarOrientation) private var compatStatusBarOrientation: UIInterfaceOrientation {
        get { UIInterfaceOrientation(rawValue: record.statusBar.orientation) ?? .portrait }
        set { record.statusBar.orientation = newValue.rawValue }
    }

    @objc var statusBarOrientationAnimationDuration: TimeInterval { 0.3 }

    /// The bar across the top of the screen: the screen's width by the
    /// height a status bar takes; empty while hidden.
    @objc var statusBarFrame: CGRect {
        let frame = record.statusBar.frame(screenWidth: UIScreen.main.bounds.width, height: record.statusBarHeight)
        return CGRect(x: frame.x, y: frame.y, width: frame.width, height: frame.height)
    }

    @objc(setStatusBarStyle:animated:) func setStatusBarStyle(_ statusBarStyle: UIStatusBarStyle, animated: Bool) {
        self.statusBarStyle = statusBarStyle
    }

    @objc(setStatusBarHidden:withAnimation:) func setStatusBarHidden(_ hidden: Bool, with animation: UIStatusBarAnimation) {
        isStatusBarHidden = hidden
    }

    @objc(setStatusBarOrientation:animated:) func setStatusBarOrientation(_ interfaceOrientation: UIInterfaceOrientation, animated: Bool) {
        statusBarOrientation = interfaceOrientation
    }

    @objc(supportedInterfaceOrientationsForWindow:)
    func supportedInterfaceOrientations(for window: UIWindow?) -> UIInterfaceOrientationMask {
        if let answer = delegate?.application?(self, supportedInterfaceOrientationsFor: window) { return answer }
        let info = record.info ?? Bundle.main.infoDictionary ?? [:]
        let idiomKey = UIDevice.current.userInterfaceIdiom == .pad ? "UISupportedInterfaceOrientations~ipad" : "UISupportedInterfaceOrientations~iphone"
        if let names = (info[idiomKey] ?? info["UISupportedInterfaceOrientations"]) as? [String], !names.isEmpty {
            return UIInterfaceOrientationMask(rawValue: InterfaceOrientations.mask(names: names))
        }
        return UIInterfaceOrientationMask(rawValue: InterfaceOrientations.allButUpsideDown)
    }

    @objc var applicationIconBadgeNumber: Int {
        get { record.badge }
        set { record.badge = newValue }
    }

    @objc var applicationSupportsShakeToEdit: Bool {
        get { record.shakeToEdit }
        set { record.shakeToEdit = newValue }
    }

    // MARK: Background work

    /// Nothing suspends the app here, so the time left never runs out.
    @objc var backgroundTimeRemaining: TimeInterval { .greatestFiniteMagnitude }

    @objc(beginBackgroundTaskWithExpirationHandler:)
    func beginBackgroundTask(expirationHandler handler: (@MainActor @Sendable () -> Void)?) -> UIBackgroundTaskIdentifier {
        beginBackgroundTask(withName: nil, expirationHandler: handler)
    }

    @objc(beginBackgroundTaskWithName:expirationHandler:)
    func beginBackgroundTask(withName taskName: String?, expirationHandler handler: (@MainActor @Sendable () -> Void)?) -> UIBackgroundTaskIdentifier {
        // Tasks expire on the main thread, where the handler expects to run.
        let expiration = handler.map { handler in { MainActor.assumeIsolated { handler() } } }
        return UIBackgroundTaskIdentifier(rawValue: record.backgroundTasks.begin(name: taskName, expiration: expiration))
    }

    @objc(endBackgroundTask:) func endBackgroundTask(_ identifier: UIBackgroundTaskIdentifier) {
        guard identifier.rawValue > 0 else { return }
        _ = record.backgroundTasks.end(identifier.rawValue)
    }

    @objc(setMinimumBackgroundFetchInterval:) func setMinimumBackgroundFetchInterval(_ minimumBackgroundFetchInterval: TimeInterval) {}

    @objc var backgroundRefreshStatus: UIBackgroundRefreshStatus { .denied }
    @objc(protectedDataAvailable) var isProtectedDataAvailable: Bool {
        @objc(isProtectedDataAvailable) get { true }
    }

    @objc var userInterfaceLayoutDirection: UIUserInterfaceLayoutDirection {
        let language = Locale.preferredLanguages.first ?? "en"
        return Locale.Language(identifier: language).characterDirection == .rightToLeft ? .rightToLeft : .leftToRight
    }

    @objc var preferredContentSizeCategory: UIContentSizeCategory { UIContentSizeCategory(rawValue: ContentSizeCategories.large) }
    @objc var systemPrefersReducedResourceUsage: Bool { false }

    // MARK: Scenes

    @objc var connectedScenes: Set<UIScene> { Set(SceneRegistry.scenes) }
    @objc var openSessions: Set<UISceneSession> { Set(SceneRegistry.sessions) }
    @objc var supportsMultipleScenes: Bool { SceneRegistry.manifest?.supportsMultipleScenes ?? false }

    /// The platform cannot open another scene: the handler hears so.
    @objc(activateSceneSessionForRequest:errorHandler:)
    func activateSceneSession(for request: __UISceneSessionActivationRequest, errorHandler: ((any Error) -> Void)?) {
        errorHandler?(SceneRegistry.unsupported())
    }

    /// Brings an open session's scene forward; a new scene is connected only
    /// when the app supports more than one.
    @objc(requestSceneSessionActivation:userActivity:options:errorHandler:)
    func requestSceneSessionActivation(_ sceneSession: UISceneSession?, userActivity: NSUserActivity?, options: UIScene.ActivationRequestOptions?, errorHandler: ((any Error) -> Void)?) {
        if let sceneSession, sceneSession.scene != nil { return }
        guard supportsMultipleScenes else {
            errorHandler?(SceneRegistry.unsupported())
            return
        }
        let connection = UIScene.ConnectionOptions(urls: [], activities: userActivity.map { [$0] } ?? [], source: nil)
        SceneRegistry.connect(application: self, session: sceneSession, options: connection, state: SceneLifecycle.sceneState(forApplicationState: record.state.rawValue))
    }

    @objc(requestSceneSessionDestruction:options:errorHandler:)
    func requestSceneSessionDestruction(_ sceneSession: UISceneSession, options: UISceneDestructionRequestOptions?, errorHandler: ((any Error) -> Void)?) {
        SceneRegistry.destroy(sceneSession, application: self)
    }

    @objc(requestSceneSessionRefresh:) func requestSceneSessionRefresh(_ sceneSession: UISceneSession) {}

    // MARK: Notifications

    /// There is no push service: registering fails, and the delegate hears it after this call returns.
    @objc func registerForRemoteNotifications() {
        DispatchQueue.main.async { [self] in
            let error = NSError(domain: NSCocoaErrorDomain, code: 3010,
                                userInfo: [NSLocalizedDescriptionKey: "Remote notifications are not supported here."])
            delegate?.application?(self, didFailToRegisterForRemoteNotificationsWithError: error)
        }
    }

    @objc func unregisterForRemoteNotifications() {}
    @objc(registeredForRemoteNotifications) var isRegisteredForRemoteNotifications: Bool {
        @objc(isRegisteredForRemoteNotifications) get { false }
    }
    @objc(registerForRemoteNotificationTypes:) func register(forRemoteNotificationTypes types: UIRemoteNotificationType) {}
    @objc func enabledRemoteNotificationTypes() -> UIRemoteNotificationType { [] }

    @objc(presentLocalNotificationNow:) func presentLocalNotificationNow(_ notification: UILocalNotification) {}

    @objc(scheduleLocalNotification:) func scheduleLocalNotification(_ notification: UILocalNotification) {
        record.localNotifications.append(notification)
    }

    @objc(cancelLocalNotification:) func cancel(_ notification: UILocalNotification) {
        record.localNotifications.removeAll { $0 === notification }
    }

    @objc func cancelAllLocalNotifications() { record.localNotifications.removeAll() }

    @objc var scheduledLocalNotifications: [UILocalNotification]? {
        get { record.localNotifications }
        set { record.localNotifications = newValue ?? [] }
    }

    @objc(registerUserNotificationSettings:) func register(_ notificationSettings: UIUserNotificationSettings) {
        record.notificationSettings = notificationSettings
    }

    @objc var currentUserNotificationSettings: UIUserNotificationSettings? { record.notificationSettings }

    /// Has remote control events given to the first responder from now on.
    @objc func beginReceivingRemoteControlEvents() { record.takesRemoteControl = true }
    /// Has remote control events passed over again, as at first.
    @objc func endReceivingRemoteControlEvents() { record.takesRemoteControl = false }
    @objc(setNewsstandIconImage:) func setNewsstandIconImage(_ image: UIImage?) {}

    // MARK: Icons and restoration

    @objc var shortcutItems: [UIApplicationShortcutItem]? {
        get { record.shortcutItems }
        set { record.shortcutItems = newValue }
    }

    @objc var supportsAlternateIcons: Bool { false }

    @objc(setAlternateIconName:completionHandler:)
    func setAlternateIconName(_ alternateIconName: String?, completionHandler: (((any Error)?) -> Void)?) {
        completionHandler?(NSError(domain: NSCocoaErrorDomain, code: NSFeatureUnsupportedError, userInfo: nil))
    }

    @objc var alternateIconName: String? { nil }

    @objc func extendStateRestoration() {}
    @objc func completeStateRestoration() {}
    @objc func ignoreSnapshotOnNextApplicationLaunch() {}
    @objc(registerObjectForStateRestoration:restorationIdentifier:)
    class func registerObject(forStateRestoration object: any UIStateRestoring, restorationIdentifier: String) {}


    @objc(setKeepAliveTimeout:handler:) func setKeepAliveTimeout(_ timeout: TimeInterval, handler keepAliveHandler: (() -> Void)?) -> Bool { false }
    @objc func clearKeepAliveTimeout() {}

    // MARK: Driving

    /// The hook that brings events in. The platform layer sets it; each call of `_compatPumpEvents` runs it once.
    @objc var _compatEventPump: ((UIApplication) -> Void)? {
        get { record.pump }
        set { record.pump = newValue }
    }

    /// Runs the event pump once, if there is one.
    @objc func _compatPumpEvents() { record.pump?(self) }

    /// Lets holds and waits of gesture recognizers end as time reaches the moment, and what is held at an edge scroll.
    @objc(_compatAdvanceTimeTo:) func _compatAdvanceTime(to time: TimeInterval) {
        ScrollDelivery.advance(to: time)
        KeyDelivery.advance(to: time)
        GestureEngine.advance(to: time)
        DragClock.advance(to: time)
        ScrollClock.advance(to: time)
        ToolTips.advance(to: time)
    }
}

extension UIApplication {
    /// Whether the program asked for remote control events.
    @nonobjc var takesRemoteControlEvents: Bool { record.takesRemoteControl }

    /// Tells the delegate of the launch and brings the app up: the first scene
    /// when the app uses scenes, else the app itself becomes active.
    @nonobjc fileprivate func finishLaunching(options: [UIApplication.LaunchOptionsKey: Any]?, info: [String: Any]?) {
        record.info = info
        record.state = .inactive
        let manifest = info.flatMap { SceneManifest(info: $0) }
        let configures = (delegate as? NSObject)?.responds(to: #selector(UIApplicationDelegate.application(_:configurationForConnecting:options:))) ?? false
        SceneRegistry.reset(manifest: manifest, usesScenes: manifest != nil || configures)
        _ = delegate?.application?(self, willFinishLaunchingWithOptions: options)
        if let finished = delegate?.application?(self, didFinishLaunchingWithOptions: options) {
            _ = finished
        } else {
            delegate?.applicationDidFinishLaunching?(self)
        }
        post(UIApplication.didFinishLaunchingNotification)
        if SceneRegistry.usesScenes {
            SceneRegistry.connect(application: self, session: nil, options: UIScene.ConnectionOptions(urls: [], activities: [], source: nil), state: .foregroundInactive)
        }
        _compatBecomeActive()
    }

    @nonobjc fileprivate func post(_ name: Notification.Name) {
        NotificationCenter.default.post(name: name, object: self)
    }

    /// The front visible window that contains a point of the screen.
    @nonobjc fileprivate func front(containing point: CGPoint) -> UIWindow? {
        windows.last { !$0.isHidden && $0.frame.contains(point) }
    }
}

/// The application's mutable values, in an object of their own.
final class ApplicationRecord {
    var state: UIApplication.State = .inactive
    var retainedDelegate: AnyObject?
    var info: [String: Any]?
    var ignoringDepth = 0
    var networkActivity = false
    var statusBar = StatusBarState()
    /// The height the status bar takes when shown, in points.
    var statusBarHeight: CGFloat = 20
    var badge = 0
    var shakeToEdit = true
    /// Whether the program asked for remote control events.
    var takesRemoteControl = false
    var backgroundTasks = BackgroundTaskLedger()
    var localNotifications: [UILocalNotification] = []
    var notificationSettings: UIUserNotificationSettings?
    var shortcutItems: [UIApplicationShortcutItem]?
    var idleTimerDisabled = false
    var schemes: Set<String> = []
    var opened: [URL] = []
    var pump: ((UIApplication) -> Void)?
}

@MainActor
enum ApplicationHolder {
    static var shared: UIApplication?
    /// Whether UIKit is making the application now, which nothing else may.
    private(set) static var isMaking = false

    /// Makes the application.
    static func make<Application>(_ body: () -> Application) -> Application {
        isMaking = true
        defer { isMaking = false }
        return body()
    }

    /// Makes an application of a subclass the shared one, if none was made yet.
    static func install(_ application: UIApplication) {
        if shared == nil { shared = application }
    }
}
