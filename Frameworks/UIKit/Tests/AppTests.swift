import Foundation
import UIKit

// UIApplication (state, delegate, windows, events, actions, URLs) and UIFont.

final class AppDelegate: UIResponder, UIApplicationDelegate {
    var log: [String] = []
    var window: UIWindow?
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        log.append("launch \(application.applicationState.rawValue)")
        return true
    }
    func applicationDidBecomeActive(_ application: UIApplication) { log.append("active") }
    func applicationWillResignActive(_ application: UIApplication) { log.append("resign \(application.applicationState.rawValue)") }
    func applicationDidEnterBackground(_ application: UIApplication) { log.append("background") }
    func applicationWillEnterForeground(_ application: UIApplication) { log.append("foreground") }
    func applicationWillTerminate(_ application: UIApplication) { log.append("terminate") }
    func applicationDidReceiveMemoryWarning(_ application: UIApplication) { log.append("memory") }
    func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any]) -> Bool {
        log.append("open \(url.absoluteString)")
        return true
    }
    @objc func delegateAction(_ sender: Any?) { log.append("delegateAction") }
}

final class ActionTarget: NSObject {
    var log: [String] = []
    @objc func plain() { log.append("plain") }
    @objc func withSender(_ sender: Any?) { log.append("sender") }
    @objc func withEvent(_ sender: Any?, forEvent event: UIEvent?) { log.append(event == nil ? "event nil" : "event") }
}

final class ActionResponder: UIView {
    var log: [String] = []
    override init(frame: CGRect) { super.init(frame: frame) }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    @objc func respond(_ sender: Any?) { log.append("respond") }
}

final class EventWindow: UIWindow {
    override init(frame: CGRect) { super.init(frame: frame) }
    override init() { super.init() }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    var events: [UIEvent] = []
    override func sendEvent(_ event: UIEvent) { events.append(event) }
}

func runAppTests() {
    // The shared application.
    let app = UIApplication.shared
    check(app === UIApplication.shared, "there is one application")
    check(app.applicationState == .inactive, "the application is inactive before launch")
    check(app.next == nil, "with no delegate, nothing follows the application")

    // Lifecycle.
    let delegate = AppDelegate()
    app._compatLaunch(with: delegate, options: nil)
    check(app.delegate === delegate, "the delegate is set")
    check(delegate.log == ["launch 1", "active"] && app.applicationState == .active, "launch tells the delegate while inactive, then becomes active")
    check(app.next === delegate, "a delegate that is a responder follows the application")
    app._compatBecomeActive()
    check(delegate.log.count == 2, "becoming active twice tells once")
    app._compatEnterBackground()
    check(delegate.log.suffix(2) == ["resign 0", "background"] && app.applicationState == .background, "backgrounding resigns, then enters the background")
    app._compatEnterForeground()
    check(delegate.log.last == "foreground" && app.applicationState == .inactive, "foregrounding leaves the app inactive")
    app._compatBecomeActive()
    app._compatResignActive()
    check(app.applicationState == .inactive && delegate.log.last == "resign 0", "resigning makes it inactive")
    app._compatBecomeActive()
    app._compatReceiveMemoryWarning()
    app._compatTerminate()
    check(delegate.log.suffix(2) == ["memory", "terminate"], "memory warnings and termination reach the delegate")
    app.isIdleTimerDisabled = true
    check(app.isIdleTimerDisabled, "the idle timer flag reads back")
    app.isIdleTimerDisabled = false

    // Windows.
    let low = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let high = EventWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    high.windowLevel = UIWindow.Level(rawValue: 10)
    let before = app.windows.count
    check(app.windows.contains { $0 === low } && app.windows.contains { $0 === high }, "windows are listed")
    check(app.windows.firstIndex { $0 === low }! < app.windows.firstIndex { $0 === high }!, "windows are in level order")
    check(before >= 2, "hidden windows are listed too")
    low.makeKeyAndVisible()
    check(app.keyWindow === low, "the key window")
    check(low.next === app, "a window's next responder is the application")

    // Events go to the window of their touches.
    let touch = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 10, y: 10), timestamp: 1, tapCount: 1)
    touch._compatAttach(to: high, view: nil)
    let event = UIEvent._compatEvent(withTouches: [touch], timestamp: 1)
    app.sendEvent(event)
    check(high.events.count == 1 && high.events[0] === event, "a touch event goes to its touch's window")
    // A touch without a window goes to the front visible window containing it.
    let fresh = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 10, y: 10), timestamp: 2, tapCount: 1)
    let freshEvent = UIEvent._compatEvent(withTouches: [fresh], timestamp: 2)
    high.isHidden = false
    app.sendEvent(freshEvent)
    check(high.events.count == 2, "a new touch goes to the front window that contains it")
    high.isHidden = true
    let hit = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    low.addSubview(hit)
    let third = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 10, y: 10), timestamp: 3, tapCount: 1)
    app.sendEvent(UIEvent._compatEvent(withTouches: [third], timestamp: 3))
    check(high.events.count == 2 && third.window === low && third.view === hit, "a hidden window gets nothing; the next one down does")
    hit.removeFromSuperview()

    // Actions.
    let target = ActionTarget()
    check(app.sendAction(#selector(ActionTarget.plain), to: target, from: nil, for: nil), "an action with a target")
    check(app.sendAction(#selector(ActionTarget.withSender(_:)), to: target, from: app, for: nil), "an action with a sender")
    check(app.sendAction(#selector(ActionTarget.withEvent(_:forEvent:)), to: target, from: app, for: event), "an action with an event")
    check(target.log == ["plain", "sender", "event"], "actions take what their selectors take")
    check(!app.sendAction(#selector(ActionTarget.plain), to: UIView(), from: nil, for: nil), "a target that does not respond refuses")
    check(!app.sendAction(#selector(ActionTarget.plain), to: nil, from: nil, for: nil), "no responder takes an action nobody implements")

    let outer = ActionResponder(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let inner = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    low.addSubview(outer); outer.addSubview(inner)
    check(app.sendAction(#selector(ActionResponder.respond(_:)), to: nil, from: inner, for: nil), "a nil target is looked for from the sender up")
    check(outer.log == ["respond"], "the sender's chain found the superview")
    delegate.log = []
    check(app.sendAction(#selector(AppDelegate.delegateAction(_:)), to: nil, from: inner, for: nil), "the chain ends at the delegate")
    check(delegate.log == ["delegateAction"], "the delegate took it")
    class Focus: UIView { override init(frame: CGRect) { super.init(frame: frame) }; required init?(coder: NSCoder) { fatalError() }; override var canBecomeFirstResponder: Bool { true }; var log: [String] = []; @objc func respond(_ sender: Any?) { log.append("focus") } }
    let focus = Focus(frame: .zero)
    low.addSubview(focus)
    check(focus.becomeFirstResponder(), "a view can become first responder")
    outer.log = []
    check(app.sendAction(#selector(ActionResponder.respond(_:)), to: nil, from: inner, for: nil) && focus.log == ["focus"] && outer.log.isEmpty, "the first responder is asked before the sender")
    focus.removeFromSuperview(); outer.removeFromSuperview()

    // URLs.
    let url = URL(string: "tunki://open?x=1")!
    check(!app.canOpenURL(url), "an unregistered scheme cannot be opened")
    var result: Bool?
    app.open(url, options: [:]) { result = $0 }
    check(result == false && app._compatOpenedURLs.isEmpty, "refused URLs are not recorded")
    app._compatRegisterScheme("Tunki")
    check(app.canOpenURL(url), "a registered scheme can be opened, whatever its case")
    app.open(url, options: [:]) { result = $0 }
    check(result == true && app._compatOpenedURLs == [url], "an opened URL is recorded")
    delegate.log = []
    check(app._compatReceive(url, options: nil) && delegate.log == ["open tunki://open?x=1"], "an incoming URL goes to the delegate")

    // The event pump hook.
    var pumped = 0
    app._compatPumpEvents()
    app._compatEventPump = { _ in pumped += 1 }
    app._compatPumpEvents(); app._compatPumpEvents()
    check(pumped == 2, "the pump runs once for each call")
    app._compatEventPump = nil
    app.delegate = nil
    check(app.next == nil, "without a delegate nothing follows")

    // Fonts.
    let font = UIFont.systemFont(ofSize: 17)
    check(font.pointSize == 17 && font.fontName == ".SFUI-Regular", "the system font")
    check(UIFont.boldSystemFont(ofSize: 17).fontName == ".SFUI-Bold" && UIFont.italicSystemFont(ofSize: 17).fontName == ".SFUI-RegularItalic", "bold and italic system fonts")
    check(UIFont.systemFont(ofSize: 12, weight: .light).fontName == ".SFUI-Light" && UIFont.systemFont(ofSize: 12, weight: .black).fontName == ".SFUI-Black", "system fonts by weight")
    check(UIFont.systemFont(ofSize: 12, weight: .ultraLight).fontName == ".SFUI-Ultralight" && UIFont.systemFont(ofSize: 12, weight: .semibold).fontName == ".SFUI-Semibold", "the weight constants map to their names")
    check(UIFont.monospacedSystemFont(ofSize: 12, weight: .regular).fontName == ".SFNSMono-Regular", "monospaced system font")
    check(font.ascender > 0 && font.descender < 0 && font.lineHeight == font.ascender.rounded() + (-font.descender).rounded(), "line height is the rise and the fall, each a whole point")
    check(font.capHeight < font.ascender && font.xHeight < font.capHeight, "letter heights are ordered")
    check(UIFont.systemFont(ofSize: 34).ascender == 2 * UIFont.systemFont(ofSize: 17).ascender, "metrics scale with size")
    let resized = font.withSize(30)
    check(resized.pointSize == 30 && resized.fontName == font.fontName, "withSize keeps the name")
    check(font == UIFont.systemFont(ofSize: 17) && font != resized && font.hashValue == UIFont.systemFont(ofSize: 17).hashValue, "fonts are equal by name and size")
    check(font.copy() as AnyObject === font, "a copy is the font")
    check(UIFont(name: "Helvetica-Bold", size: 10)?.familyName == "Helvetica", "a named font knows its family")
    check(UIFont(name: "NoSuchFont", size: 10) == nil, "an unknown name makes no font")
    check(UIFont.familyNames.contains("Helvetica") && UIFont.fontNames(forFamilyName: "Helvetica").contains("Helvetica-Light"), "families list their fonts")
    check(UIFont.fontNames(forFamilyName: "Nobody").isEmpty, "an unknown family has none")
    check(UIFont.systemFontSize == 14 && UIFont.labelFontSize == 17 && UIFont.buttonFontSize == 18 && UIFont.smallSystemFontSize == 12, "standard sizes")
    check(font.familyName == ".AppleSystemUIFont", "system fonts share a family")
}
