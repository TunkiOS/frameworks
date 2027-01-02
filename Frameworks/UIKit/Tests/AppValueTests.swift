import Foundation
import UIKit

// Quick actions, old notifications, screen modes, user activities, scene
// requests and the old web view. The expected values were recorded from the
// system's UIKit on Mac Catalyst 27 through its public API; where Mac
// Catalyst differs from iOS the note says which is followed.

func archived(_ object: Any) -> [String: Any] {
    let data = (try? NSKeyedArchiver.archivedData(withRootObject: object, requiringSecureCoding: false)) ?? Data()
    let plist = (try? PropertyListSerialization.propertyList(from: data, format: nil)) as? [String: Any]
    return ((plist?["$objects"] as? [Any])?.compactMap { $0 as? [String: Any] }.first { $0["$class"] != nil }) ?? [:]
}

func runAppValueTests() {
    testShortcutItems()
    testLocalNotifications()
    testUserNotificationSettings()
    testScreenModes()
    testUserActivities()
    testSceneRequests()
    testWindowSceneActivation()
    testSceneArchives()
    if #available(iOS 27.0, macCatalyst 27.0, *) { testClosureConfirmation() }
}

@available(iOS 27.0, macCatalyst 27.0, *)
/// A closure confirmation made through its class method, which Swift sees
/// under different names in the two UIKits.
func makeConfirmation(_ title: String?, _ message: String?, _ actions: [UIAlertAction]) -> UISceneClosureConfirmation {
    let selector = NSSelectorFromString("confirmationWithTitle:message:actions:")
    typealias Factory = @convention(c) (AnyClass, Selector, NSString?, NSString?, NSArray) -> UISceneClosureConfirmation
    let factory = unsafeBitCast(method_getImplementation(class_getClassMethod(UISceneClosureConfirmation.self, selector)!), to: Factory.self)
    return factory(UISceneClosureConfirmation.self, selector, title as NSString?, message as NSString?, actions as NSArray)
}

/// Whether the work raises an Objective-C exception: it runs in a child
/// process, which exits through the uncaught exception handler if it does.
func raisesInChild(_ work: () -> Void) -> Bool {
    typealias Fork = @convention(c) () -> pid_t
    let child = unsafeBitCast(dlsym(UnsafeMutableRawPointer(bitPattern: -2), "fork"), to: Fork.self)()
    if child == 0 {
        dup2(open("/dev/null", O_WRONLY), STDERR_FILENO)
        NSSetUncaughtExceptionHandler { _ in _exit(42) }
        work()
        _exit(0)
    }
    var status: Int32 = 0
    waitpid(child, &status, 0)
    return (status >> 8) & 0xff == 42
}

func testShortcutItems() {
    let item = UIApplicationShortcutItem(type: "t", localizedTitle: "T")
    check(item.localizedSubtitle == nil && item.icon == nil && item.userInfo == nil && item.targetContentIdentifier == nil,
          "a shortcut item starts with only its type and title")
    let same = UIApplicationShortcutItem(type: "t", localizedTitle: "T", localizedSubtitle: nil, icon: nil, userInfo: nil)
    check(item.isEqual(same) && item.hash == same.hash, "shortcut items with the same values are equal")
    check((item.copy() as AnyObject) === item, "an immutable item's copy is itself")
    let mutable = item.mutableCopy() as! UIMutableApplicationShortcutItem
    check(mutable.isEqual(item), "a mutable copy is equal")
    mutable.localizedTitle = "X"
    check(!mutable.isEqual(item), "changing a value makes it unequal")
    let frozen = mutable.copy() as AnyObject
    check(type(of: frozen) == UIApplicationShortcutItem.self && frozen !== mutable, "a mutable item's copy is a new immutable item")
    check(UIMutableApplicationShortcutItem(type: "t", localizedTitle: "T").isEqual(item), "equality does not look at the class")
    check(item.description.hasSuffix("; type: t, title: T>"), "the description names the type and title")
    // Mac Catalyst's factories answer nil (there is no Home Screen); iOS documents an icon.
    #if !targetEnvironment(macCatalyst)
    let icon = UIApplicationShortcutIcon(type: .play)
    check((icon.copy() as AnyObject) === icon, "an icon's copy is itself")
    #endif
}

func testLocalNotifications() {
    let note = UILocalNotification()
    check(note.hasAction && note.regionTriggersOnce && note.repeatInterval.rawValue == 0 && note.applicationIconBadgeNumber == 0,
          "a local notification has an action and fires a region once")
    check(note.timeZone == nil && note.soundName == nil && note.repeatCalendar == nil && note.userInfo == nil, "the rest starts empty")
    note.alertBody = "b"
    note.fireDate = Date(timeIntervalSince1970: 0)
    let copy = note.copy() as! UILocalNotification
    check(copy !== note && copy.isEqual(note) && copy.alertBody == "b", "a copy is a new, equal notification")
    let data = try! NSKeyedArchiver.archivedData(withRootObject: note, requiringSecureCoding: false)
    let unarchiver = try! NSKeyedUnarchiver(forReadingFrom: data)
    unarchiver.requiresSecureCoding = false
    let back = unarchiver.decodeObject(forKey: NSKeyedArchiveRootObjectKey) as? UILocalNotification
    check(back?.isEqual(note) == true && back?.fireDate == note.fireDate, "a notification comes back from an archive")
    let keys = archived(note)
    check(keys["_UILocalNotificationHasAction"] as? Bool == true && keys["_UILocalNotificationAlertBody"] != nil
          && keys["_UILocalNotificationRegionTriggersOnceKey"] != nil, "it archives under the system's keys")
    check(UILocalNotificationDefaultSoundName == "UILocalNotificationDefaultSoundName", "the default sound's name")
}

func testUserNotificationSettings() {
    let action = UIUserNotificationAction()
    check(action.identifier == nil && action.title == nil && action.behavior == .default && action.activationMode == .foreground
          && !action.isAuthenticationRequired && !action.isDestructive, "an action starts as a plain foreground button")
    let destroy = UIMutableUserNotificationAction()
    destroy.identifier = "i"
    destroy.title = "t"
    destroy.isDestructive = true
    let frozen = destroy.copy() as AnyObject
    check(type(of: frozen) == UIUserNotificationAction.self && !frozen.isEqual(destroy), "actions are compared by identity")
    check(UIUserNotificationAction.supportsSecureCoding, "actions are securely coded")
    let data = try! NSKeyedArchiver.archivedData(withRootObject: destroy, requiringSecureCoding: true)
    let back = try? NSKeyedUnarchiver.unarchivedObject(ofClass: UIUserNotificationAction.self, from: data)
    check(back?.identifier == "i" && back?.title == "t" && back?.isDestructive == true && type(of: back!) == UIMutableUserNotificationAction.self,
          "an action comes back from an archive as its own class")
    check(archived(destroy)["kIsDestructiveKey"] as? Bool == true, "it archives under the system's keys")

    let category = UIMutableUserNotificationCategory()
    check(category.identifier == nil && category.actions(for: .default) == nil && category.actions(for: .minimal) == nil,
          "a category starts with no actions")
    category.identifier = "c"
    category.setActions([destroy], for: .default)
    check(category.actions(for: .default)?.first === destroy && category.actions(for: .minimal) == nil, "actions are kept per context")
    let copied = category.copy() as AnyObject
    check(type(of: copied) == UIUserNotificationCategory.self && copied.isEqual(category), "a category's copy is equal")
    let other = UIMutableUserNotificationCategory()
    other.identifier = "c"
    check(!other.isEqual(category), "categories with different actions differ")

    let settings = UIUserNotificationSettings(types: .alert, categories: nil)
    check(settings.types == .alert && settings.categories?.isEmpty == true, "no categories make an empty set")
    check(settings.isEqual(UIUserNotificationSettings(types: .alert, categories: nil)), "settings are compared by value")
    let withCategory = UIUserNotificationSettings(types: .alert, categories: [category])
    check(withCategory.categories?.first !== category && withCategory.categories?.first?.isEqual(category) == true,
          "settings keep copies of the categories")
}

func testScreenModes() {
    let screen = UIScreen.main
    check((screen.coordinateSpace as AnyObject) === screen, "a screen is its own coordinate space")
    check((screen.fixedCoordinateSpace as AnyObject) !== screen && screen.fixedCoordinateSpace.bounds == screen.bounds,
          "the fixed space is another object with the screen's bounds")
    guard let mode = screen.currentMode else { return check(false, "the screen has a mode") }
    check(mode === screen.preferredMode && screen.availableModes.contains(mode), "the current mode is the preferred one, and listed")
    check(mode.pixelAspectRatio == 1, "pixels are square")
    check(mode.description.contains("size = "), "a mode's description gives its size")
    let point = CGPoint(x: 12, y: 34)
    check(screen.coordinateSpace.convert(point, to: screen.fixedCoordinateSpace) == point, "nothing turns the screen")
    // Observed on Mac Catalyst 27.0: the class adopts the protocol at run time, though its header does not say so.
    check(UIScreen.self.conforms(to: UICoordinateSpace.self), "QUIRK: a screen is a coordinate space")
    check(raisesInChild { _ = UIScreen.main.focusedItem }, "asking a screen for its focused item raises")
    check(raisesInChild { _ = UIContentSizeCategory.large < UIContentSizeCategory(rawValue: "no category") }, "ordering a string that is no size category raises (system)")
}

func testUserActivities() {
    let responder = UIResponder()
    check(responder.userActivity == nil, "a responder has no user activity at first")
    let activity = NSUserActivity(activityType: "com.x.y")
    responder.userActivity = activity
    check(responder.userActivity === activity, "the activity is kept")
    check(NSUserActivity.readableTypeIdentifiersForItemProvider == ["com.apple.uikit.useractivity"]
          && NSUserActivity.writableTypeIdentifiersForItemProvider == ["com.apple.uikit.useractivity"], "activities travel under one type")
    activity.title = "T"
    activity.userInfo = ["a": 1]
    activity.targetContentIdentifier = "tc"
    var data: Data?
    _ = activity.loadData(withTypeIdentifier: "com.apple.uikit.useractivity") { made, _ in data = made }
    let back = data.flatMap { try? NSUserActivity.object(withItemProviderData: $0, typeIdentifier: "com.apple.uikit.useractivity") }
    check(back?.activityType == "com.x.y" && back?.title == "T" && back?.targetContentIdentifier == "tc"
          && (back?.userInfo?["a"] as? Int) == 1, "an activity comes back from its item provider data")
}

func testSceneRequests() {
    let requestClass = NSClassFromString("UISceneSessionActivationRequest") as! NSObject.Type
    let request = requestClass.perform(NSSelectorFromString("request"))!.takeUnretainedValue() as! NSObject
    check(request.value(forKey: "role") as? String == UISceneSession.Role.windowApplication.rawValue && request.value(forKey: "session") == nil
          && request.value(forKey: "userActivity") == nil && request.value(forKey: "options") == nil,
          "a request is for a new application scene")
    let requestCopy = request.copy() as AnyObject
    check(requestCopy !== request && !requestCopy.isEqual(request), "requests are compared by identity")
    let options = UIWindowScene.ActivationRequestOptions()
    check(options.preferredPresentationStyle == .automatic && options.value(forKey: "placement") == nil, "window options start automatic")
    options.preferredPresentationStyle = .prominent
    request.setValue(options, forKey: "options")
    let kept = request.value(forKey: "options") as? UIWindowScene.ActivationRequestOptions
    check(kept !== options && kept?.preferredPresentationStyle == .prominent, "a request keeps a copy of its options")
    let standardClass = NSClassFromString("UIWindowSceneStandardPlacement") as! NSObject.Type
    let prominentClass = NSClassFromString("UIWindowSceneProminentPlacement") as! NSObject.Type
    let standard = standardClass.perform(NSSelectorFromString("standardPlacement"))!.takeUnretainedValue() as! NSObject
    let standardAgain = standardClass.perform(NSSelectorFromString("standardPlacement"))!.takeUnretainedValue() as! NSObject
    let prominent = prominentClass.perform(NSSelectorFromString("prominentPlacement"))!.takeUnretainedValue() as! NSObject
    check(standard !== standardAgain && standard.isEqual(standardAgain) && !standard.isEqual(prominent), "placements are equal by class")
    check(type(of: prominent.copy() as AnyObject) == prominentClass, "a placement's copy is of its class")
    #if targetEnvironment(macCatalyst)
    check(options.collectionJoinBehavior == .automatic, "and join tab groups automatically")
    #endif
    let destruction = UIWindowSceneDestructionRequestOptions()
    check(destruction.windowDismissalAnimation.rawValue == 0, "the dismissal animation starts at zero, none of the named ones")
    let preferences = UIWindowScene.GeometryPreferences.iOS()
    check(preferences.value(forKey: "interfaceOrientations") as? UInt == 0, "iPhone preferences start with no orientations")
    let landscape = UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: .landscape)
    check(landscape.value(forKey: "interfaceOrientations") as? UInt == UIInterfaceOrientationMask.landscape.rawValue,
          "they keep the orientations given")
    let mac = UIWindowScene.GeometryPreferences.Mac()
    check((mac.value(forKey: "systemFrame") as? CGRect)?.isNull == true, "Mac preferences start with the null frame")
}

@available(iOS 27.0, macCatalyst 27.0, *)
func testClosureConfirmation() {
    let save = UIAlertAction(title: "Save", style: .default)
    let confirmation = makeConfirmation("T", "M", [save])
    check(UISceneClosureConfirmation.supportsSecureCoding, "a confirmation is securely coded")
    let copy = confirmation.copy() as AnyObject
    check(copy !== confirmation && copy.isEqual(confirmation), "its copy is new and equal")
    check(makeConfirmation("T", "M", [save]).isEqual(confirmation), "confirmations with the same values are equal")
    check(!makeConfirmation(nil, nil, []).isEqual(makeConfirmation("a", nil, [])),
          "confirmations with different titles differ")
    let keys = archived(confirmation)
    check(keys["_UISceneClosureConfirmationTitle"] != nil && keys["_UISceneClosureConfirmationActions"] != nil,
          "it archives under the system's keys")
}

/// The old web view, reached through the runtime because Mac Catalyst's SDK
/// marks it unavailable. The system's still loads on Mac Catalyst; iOS no
/// longer supports it, and here every load fails.
func runWebViewTests() {
    guard let type = NSClassFromString("UIWebView") as? UIView.Type else { return check(false, "UIWebView exists") }
    let view = type.init(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    for key in ["allowsInlineMediaPlayback", "allowsPictureInPictureMediaPlayback", "detectsPhoneNumbers",
                "keyboardDisplayRequiresUserAction", "mediaPlaybackAllowsAirPlay", "mediaPlaybackRequiresUserAction"] {
        check(view.value(forKey: key) as? Bool == true, "a web view's \(key) starts on")
    }
    for key in ["allowsLinkPreview", "scalesPageToFit", "suppressesIncrementalRendering", "canGoBack", "canGoForward", "loading"] {
        check(view.value(forKey: key) as? Bool == false, "a web view's \(key) starts off")
    }
    check(view.value(forKey: "pageCount") as? Int == 0, "a web view has no pages")
    check(view.value(forKey: "scrollView") is UIScrollView, "a web view has a scroll view")

    check(view.value(forKey: "dataDetectorTypes") as? UInt == UIDataDetectorTypes.phoneNumber.rawValue, "a web view detects phone numbers at first")
    view.setValue(UIDataDetectorTypes.link.rawValue, forKey: "dataDetectorTypes")
    check(view.value(forKey: "detectsPhoneNumbers") as? Bool == false, "phone numbers stop being detected with the types")
    view.setValue(true, forKey: "detectsPhoneNumbers")
    check(view.value(forKey: "dataDetectorTypes") as? UInt == UIDataDetectorTypes.phoneNumber.rawValue, "detecting phone numbers makes them the only type")
    view.setValue(UIDataDetectorTypes([.link, .phoneNumber]).rawValue, forKey: "dataDetectorTypes")
    view.setValue(false, forKey: "detectsPhoneNumbers")
    check(view.value(forKey: "dataDetectorTypes") as? UInt == 0, "not detecting phone numbers clears every type")
    view.setValue(UInt.max, forKey: "dataDetectorTypes")
    check(view.value(forKey: "dataDetectorTypes") as? UInt == UInt.max, "the types are kept as they are given")
}

/// The members of a connected window scene, its status bar and its windows.
func runWindowSceneMemberTests(_ scene: UIWindowScene) {
    let app = UIApplication.shared
    guard let statusBar = scene.statusBarManager else { return check(false, "a window scene has a status bar manager") }
    check(statusBar === scene.statusBarManager, "the scene keeps one status bar manager")
    check(statusBar.statusBarStyle == app.statusBarStyle && statusBar.isStatusBarHidden == app.isStatusBarHidden
          && statusBar.statusBarFrame == app.statusBarFrame, "the manager reports the application's status bar")
    check((scene.coordinateSpace as AnyObject) === scene.screen.coordinateSpace as AnyObject, "the scene's space is its screen's")
    let geometry = scene.effectiveGeometry
    check(geometry !== scene.effectiveGeometry, "each geometry is a new object")
    if #available(iOS 26.0, macCatalyst 26.0, *) {
        check(!geometry.isInteractivelyResizing && !geometry.isInterfaceOrientationLocked, "nothing resizes or locks the scene")
    }
    check(scene.screenshotService?.windowScene === scene, "the screenshot service belongs to the scene")
    check(scene.windowingBehaviors?.isClosable == true && scene.windowingBehaviors?.isMiniaturizable == true,
          "the window can be closed and minimized")
    #if targetEnvironment(macCatalyst)
    check(scene.titlebar?.titleVisibility == .visible, "a Mac scene's title bar shows its title")
    #endif
    if #available(iOS 27.0, macCatalyst 27.0, *) {
        check(scene.closureConfirmation == nil, "a scene asks nothing before closing at first")
    }
    check(scene.systemProtectionManager?.isUserAuthenticationEnabled == false, "the app is not locked")
    scene.extendStateRestoration()
    scene.completeStateRestoration()

    // Geometry requests turn the interface to a supported orientation.
    var failure: Error?
    scene.requestGeometryUpdate(with: UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: .portraitUpsideDown)) { failure = $0 }
    check((failure as NSError?)?.code == 101, "a request for an unsupported orientation is denied")
    failure = nil
    scene.requestGeometryUpdate(with: UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: .landscape)) { failure = $0 }
    check(failure == nil && [.landscapeLeft, .landscapeRight].contains(scene.effectiveGeometry.interfaceOrientation), "a supported orientation is taken")
    scene.requestGeometryUpdate(with: UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: .portrait)) { _ in }
    check(scene.effectiveGeometry.interfaceOrientation == .portrait, "and back")

    let window = UIWindow(windowScene: scene)
    check(window.canBecomeKey && !window.canResizeToFitContent, "a window can become key and does not grow to fit")
}

/// The new-window action, made through its class method, which Swift does
/// not see. In an app showing one scene it is hidden, or stands in for its
/// alternate action.
func testWindowSceneActivation() {
    let selector = NSSelectorFromString("actionWithIdentifier:alternateAction:configurationProvider:")
    typealias Provider = @convention(block) (AnyObject) -> AnyObject?
    typealias Factory = @convention(c) (AnyClass, Selector, NSString?, UIAction?, @escaping Provider) -> UIAction
    let type: AnyClass = UIWindowScene.ActivationAction.self
    let factory = unsafeBitCast(method_getImplementation(class_getClassMethod(type, selector)!), to: Factory.self)
    var asked = 0
    let plain = factory(type, selector, nil, nil) { _ in asked += 1; return nil }
    check(plain.title == "Open in New Window" && plain.attributes.contains(.hidden), "a lone action is hidden")
    plain.title = "X"
    check(plain.title == "X", "its title can be set")
    plain.setValue(nil, forKey: "title")
    check(plain.title == "Open in New Window", "and reset")
    var ran = false
    let alternate = makeAction("Alt", image: nil, identifier: nil) { _ in ran = true }
    let standIn = factory(type, selector, "i" as NSString, alternate) { _ in asked += 1; return nil }
    check(standIn.identifier.rawValue == "i" && standIn.title == "Alt" && !standIn.attributes.contains(.hidden),
          "an action with an alternate takes its title")
    check(asked == 0, "making an action asks for no configuration")
    standIn.performWithSender(nil, target: nil)
    check(ran && asked == 0, "performing it runs the alternate")
}

/// Scene configurations and activation conditions archive under the
/// system's keys and come back from secure archives.
func testSceneArchives() {
    let configuration = UISceneConfiguration(name: nil, sessionRole: .windowApplication)
    configuration.delegateClass = NSObject.self
    configuration.sceneClass = UIWindowScene.self
    check(UISceneConfiguration.supportsSecureCoding && UISceneActivationConditions.supportsSecureCoding
          && UISceneSession.supportsSecureCoding, "scene values are securely coded")
    let data = try! NSKeyedArchiver.archivedData(withRootObject: configuration, requiringSecureCoding: true)
    let back = try? NSKeyedUnarchiver.unarchivedObject(ofClass: UISceneConfiguration.self, from: data)
    check(back?.role == .windowApplication && back?.delegateClass == NSObject.self && back?.sceneClass == UIWindowScene.self,
          "a configuration comes back with its role and classes")
    let keys = archived(configuration)
    check(keys["_UISceneConfigurationSessionRole"] != nil && keys["_UISceneConfigurationDelegateClassName"] != nil,
          "it archives under the system's keys")
    let conditions = UISceneActivationConditions()
    conditions.canActivateForTargetContentIdentifierPredicate = NSPredicate(format: "self == 'a'")
    let conditionData = try! NSKeyedArchiver.archivedData(withRootObject: conditions, requiringSecureCoding: true)
    let conditionsBack = try? NSKeyedUnarchiver.unarchivedObject(ofClass: UISceneActivationConditions.self, from: conditionData)
    check(conditionsBack?.canActivateForTargetContentIdentifierPredicate.evaluate(with: "a") == true
          && conditionsBack?.prefersToActivateForTargetContentIdentifierPredicate.evaluate(with: "a") == false,
          "conditions come back with their predicates")
    check(UISceneActivationConditions().isEqual(UISceneActivationConditions()), "new conditions are equal")
}

/// A key that was made with no text cannot be described, as on Mac Catalyst 27.0.
@MainActor func runEmptyKeyTests() {
    check(raisesInChild { _ = UIKey().description }, "describing an empty key raises")
    check(UIKey().isEqual(UIKey()) && UIKey().hash == UIKey().hash, "empty keys are equal")
}
