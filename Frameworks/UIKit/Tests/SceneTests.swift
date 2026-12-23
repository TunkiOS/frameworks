import Foundation
import UIKit

// The application's remaining state, the scene lifecycle, UIDevice and
// UIScreen. Runs last: it launches the shared application again with scenes.

final class SceneLog {
    nonisolated(unsafe) static var entries: [String] = []
}

final class LoggingSceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?
    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        SceneLog.entries.append("connect")
    }
    func sceneWillEnterForeground(_ scene: UIScene) { SceneLog.entries.append("foreground") }
    func sceneDidBecomeActive(_ scene: UIScene) { SceneLog.entries.append("active \(scene.activationState.rawValue)") }
    func sceneWillResignActive(_ scene: UIScene) { SceneLog.entries.append("resign") }
    func sceneDidEnterBackground(_ scene: UIScene) { SceneLog.entries.append("background") }
    func sceneDidDisconnect(_ scene: UIScene) { SceneLog.entries.append("disconnect") }
}

final class SceneAppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication, willFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        SceneLog.entries.append("will launch")
        return true
    }
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        SceneLog.entries.append("did launch")
        return true
    }
    func applicationDidBecomeActive(_ application: UIApplication) { SceneLog.entries.append("app active") }
}

func runSceneTests() {
    let app = UIApplication.shared

    // Background tasks and the status bar, as state.
    let first = app.beginBackgroundTask(withName: "upload") {}
    let second = app.beginBackgroundTask(expirationHandler: nil)
    check(first != .invalid && second != first, "background tasks get distinct identifiers")
    app.endBackgroundTask(first)
    app.endBackgroundTask(second)
    app.endBackgroundTask(.invalid)
    var expired = false
    _ = app.beginBackgroundTask { expired = true }
    app._compatExpireBackgroundTasks()
    check(expired, "expiring runs a task's expiration handler")
    check(app.backgroundTimeRemaining == .greatestFiniteMagnitude, "nothing suspends the app")
    check(app.backgroundRefreshStatus == .denied, "background refresh is not offered")

    check(app.statusBarStyle == .default && !app.isStatusBarHidden, "the status bar starts shown, in the default style")
    check(app.statusBarFrame.width == UIScreen.main.bounds.width && app.statusBarFrame.height > 0, "the status bar spans the screen")
    app.setStatusBarHidden(true, with: .fade)
    check(app.isStatusBarHidden && app.statusBarFrame == .zero, "a hidden status bar has no frame")
    app.isStatusBarHidden = false
    app.setStatusBarStyle(.lightContent, animated: true)
    check(app.statusBarStyle == .lightContent, "the style is kept")
    app.statusBarStyle = .default

    app.beginIgnoringInteractionEvents()
    app.beginIgnoringInteractionEvents()
    app.endIgnoringInteractionEvents()
    check(app.isIgnoringInteractionEvents, "ignoring nests")
    app.endIgnoringInteractionEvents()
    check(!app.isIgnoringInteractionEvents, "ignoring ends with the last end")

    check(app.applicationSupportsShakeToEdit, "shake to edit starts on")
    app.applicationIconBadgeNumber = 3
    check(app.applicationIconBadgeNumber == 3, "the badge number is kept")
    app.applicationIconBadgeNumber = 0
    check(!app.supportsAlternateIcons && app.alternateIconName == nil, "alternate icons are not offered")
    var iconError: Error?
    app.setAlternateIconName("Other") { iconError = $0 }
    check(iconError != nil, "setting an alternate icon fails")
    check(app.supportedInterfaceOrientations(for: nil) == .allButUpsideDown, "without a list, all but upside down")
    check(app.preferredContentSizeCategory == .large, "the preferred text size is large")
    check(app.isProtectedDataAvailable, "protected data is available")
    app._compatRegisterScheme("app-scenes")
    check(app.open(URL(string: "app-scenes://x")!) && !app.open(URL(string: "other://x")!), "the old open reports whether it could")

    // Device and screen.
    let device = UIDevice.current
    check(device === UIDevice.current, "there is one device")
    check(!device.isBatteryMonitoringEnabled && device.batteryState == .unknown && device.batteryLevel == -1, "the battery is not known")
    device.isProximityMonitoringEnabled = true
    check(!device.isProximityMonitoringEnabled && !device.proximityState, "proximity monitoring stays off without a sensor")
    check(device.identifierForVendor == device.identifierForVendor, "the vendor identifier is stable")
    var orientationPosts = 0
    let observer = NotificationCenter.default.addObserver(forName: UIDevice.orientationDidChangeNotification, object: device, queue: nil) { _ in
        orientationPosts += 1
    }
    device._compatSetOrientation(.landscapeLeft)
    check(orientationPosts == 0 && device.orientation == .landscapeLeft, "changes are not posted until asked for")
    device.beginGeneratingDeviceOrientationNotifications()
    check(device.isGeneratingDeviceOrientationNotifications, "orientation notifications are on")
    device._compatSetOrientation(.portrait)
    check(orientationPosts == 1, "a change is posted while notifications are on")
    device.endGeneratingDeviceOrientationNotifications()
    check(!device.isGeneratingDeviceOrientationNotifications, "orientation notifications are off again")
    NotificationCenter.default.removeObserver(observer)

    let screen = UIScreen.main
    check(screen.traitCollection.displayScale == screen.scale, "the screen's traits have its scale")
    #if targetEnvironment(macCatalyst)
    check(screen.bounds == CGRect(x: 0, y: 0, width: 960, height: 600) && screen.scale == 2 && screen.nativeScale == 2,
          "the Mac Catalyst main screen is 960 by 600 points at scale 2")
    check(screen.nativeBounds == CGRect(x: 0, y: 0, width: 1920, height: 1200), "its native bounds are in pixels")
    check(screen.traitCollection.horizontalSizeClass == .regular && screen.traitCollection.verticalSizeClass == .regular,
          "that screen is regular both ways")
    #else
    check(screen.traitCollection.horizontalSizeClass == .compact && screen.traitCollection.verticalSizeClass == .regular,
          "a phone-sized screen is compact across and regular down")
    #endif
    check(screen.traitCollection.userInterfaceIdiom == device.userInterfaceIdiom, "the screen's idiom is the device's")
    screen.brightness = 2
    check(screen.brightness == 1, "brightness is clamped")
    check(screen.mirrored == nil && !screen.isCaptured, "the screen is not mirrored or captured")

    // Scenes: a manifest names the delegate class.
    SceneLog.entries = []
    var notes: [String] = []
    let names: [Notification.Name] = [UIScene.willConnectNotification, UIScene.willEnterForegroundNotification,
                                      UIScene.didActivateNotification, UIApplication.didBecomeActiveNotification]
    let observers = names.map { name in
        NotificationCenter.default.addObserver(forName: name, object: nil, queue: nil) { notes.append($0.name.rawValue) }
    }
    let info: [String: Any] = ["UIApplicationSceneManifest": [
        "UIApplicationSupportsMultipleScenes": false,
        "UISceneConfigurations": ["UIWindowSceneSessionRoleApplication": [[
            "UISceneConfigurationName": "Default",
            "UISceneDelegateClassName": NSStringFromClass(LoggingSceneDelegate.self),
        ]]],
    ]]
    app._compatLaunch(withDelegateClassName: NSStringFromClass(SceneAppDelegate.self), info: info)
    check(SceneLog.entries == ["will launch", "did launch", "connect", "foreground", "active 0"],
          "a scene connects, comes forward and becomes active after the launch")
    check(notes == ["UISceneWillConnectNotification", "UISceneWillEnterForegroundNotification",
                    "UISceneDidActivateNotification", "UIApplicationDidBecomeActiveNotification"],
          "scene and application notifications are posted in order")
    observers.forEach(NotificationCenter.default.removeObserver)
    check(app.connectedScenes.count == 1 && app.openSessions.count == 1, "one scene is connected")
    check(!app.supportsMultipleScenes, "the manifest says one scene")
    guard let scene = app.connectedScenes.first as? UIWindowScene else {
        check(false, "the scene is a window scene")
        return
    }
    check(scene.activationState == .foregroundActive, "the scene is active")
    check(scene.session.configuration.name == "Default", "the session keeps the configuration")
    check(scene.session.role == .windowApplication, "the session has the application role")
    check(scene.session.scene === scene, "the session knows its scene")
    check(scene.next === app, "a scene's next responder is the application")
    check(scene.title == "", "a scene's title starts empty")
    scene.title = nil
    check(scene.title == "", "a nil title resets it")

    let window = UIWindow(windowScene: scene)
    check(window.windowScene === scene && window.frame == scene.screen.bounds, "a window made for a scene fills its screen")
    check(scene.windows.contains(window), "the scene lists its window")
    window.makeKeyAndVisible()
    check(scene.keyWindow === window, "the scene's key window")
    runWindowSceneMemberTests(scene)

    var requestError: Error?
    app.requestSceneSessionActivation(nil, userActivity: nil, options: nil) { requestError = $0 }
    check(requestError != nil && app.connectedScenes.count == 1, "a second scene is refused when only one is supported")

    SceneLog.entries = []
    app._compatEnterBackground()
    check(SceneLog.entries == ["resign", "background"], "the scene resigns and goes to the background with the app")
    check(scene.activationState == .background, "the scene is in the background")
    app._compatEnterForeground()
    app._compatBecomeActive()
    check(scene.activationState == .foregroundActive, "the scene comes back with the app")
    SceneLog.entries = []
    app.requestSceneSessionDestruction(scene.session, options: nil, errorHandler: nil)
    check(SceneLog.entries == ["resign", "background", "disconnect"], "destroying a session disconnects its scene")
    check(app.connectedScenes.isEmpty && app.openSessions.isEmpty, "no scenes are left")

    let configuration = UISceneConfiguration(name: "Extra", sessionRole: .windowApplication)
    configuration.delegateClass = LoggingSceneDelegate.self
    let copy = configuration.copy() as! UISceneConfiguration
    check(copy !== configuration && copy.name == "Extra" && copy.delegateClass == LoggingSceneDelegate.self, "a configuration copies")

    let options = UIScene.ConnectionOptions._compatOptions(with: [URL(string: "app-scenes://open")!], userActivities: [], sourceApplication: "com.example.sender")
    check(options.urlContexts.first?.url.absoluteString == "app-scenes://open", "connection options carry their URLs")
    check(options.urlContexts.first?.options.sourceApplication == "com.example.sender", "and where they came from")
}
