import Foundation
import CoreGraphics

@objc @implementation
extension UIApplication {
    @nonobjc private let record = ApplicationRecord()

    @objc override init() { super.init() }

    /// The application object, made when first asked for.
    @objc(sharedApplication) class var shared: UIApplication {
        if let made = ApplicationHolder.shared { return made }
        let made = UIApplication()
        ApplicationHolder.shared = made
        return made
    }

    /// The delegate, which is not retained.
    @objc var delegate: (any UIApplicationDelegate)? {
        get { record.delegate }
        set { record.delegate = newValue }
    }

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
    @objc(nextResponder) public override var next: UIResponder? { record.delegate as? UIResponder }

    // MARK: Events

    /// Gives a touch event to the windows it belongs to: each touch goes to the window it began in; one
    /// that has no window yet goes to the front visible window that contains its location, else the key
    /// window. Other events go to the key window.
    @objc(sendEvent:) func sendEvent(_ event: UIEvent) {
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
    func open(_ url: URL, options: [UIApplication.OpenExternalURLOptionsKey: Any], completionHandler completion: ((Bool) -> Void)?) {
        let opened = canOpenURL(url)
        if opened { record.opened.append(url) }
        completion?(opened)
    }

    /// Makes a scheme openable.
    @objc(_compatRegisterScheme:) func _compatRegisterScheme(_ scheme: String) { record.schemes.insert(scheme.lowercased()) }
    /// The URLs opened, in order.
    @objc var _compatOpenedURLs: [URL] { record.opened }

    /// Hands the delegate a URL from outside; false if there is no delegate or it does not take URLs.
    @objc(_compatReceiveURL:options:) func _compatReceive(_ url: URL, options: [UIApplication.OpenExternalURLOptionsKey: Any]?) -> Bool {
        record.delegate?.application?(self, open: url, options: options ?? [:]) ?? false
    }

    // MARK: Lifecycle

    /// Launches: the delegate is set, told the app finished launching (the app is inactive for that), and
    /// then the app becomes active.
    @objc(_compatLaunchWithDelegate:options:)
    func _compatLaunch(with delegate: (any UIApplicationDelegate)?, options: [UIApplication.LaunchOptionsKey: Any]?) {
        if let delegate { record.delegate = delegate }
        record.state = .inactive
        _ = record.delegate?.application?(self, didFinishLaunchingWithOptions: options)
        _compatBecomeActive()
    }

    /// Becomes active, telling the delegate; nothing if it already is.
    @objc func _compatBecomeActive() {
        guard record.state != .active else { return }
        record.state = .active
        record.delegate?.applicationDidBecomeActive?(self)
    }

    /// Becomes inactive, telling the delegate first; only an active app does.
    @objc func _compatResignActive() {
        guard record.state == .active else { return }
        record.delegate?.applicationWillResignActive?(self)
        record.state = .inactive
    }

    /// Goes to the background, resigning first if active, then telling the delegate.
    @objc func _compatEnterBackground() {
        guard record.state != .background else { return }
        _compatResignActive()
        record.state = .background
        record.delegate?.applicationDidEnterBackground?(self)
    }

    /// Returns from the background, telling the delegate; the app is inactive until it is made active.
    @objc func _compatEnterForeground() {
        guard record.state == .background else { return }
        record.delegate?.applicationWillEnterForeground?(self)
        record.state = .inactive
    }

    /// Tells the delegate the app is about to end.
    @objc func _compatTerminate() { record.delegate?.applicationWillTerminate?(self) }

    /// Tells the delegate about a memory warning.
    @objc func _compatReceiveMemoryWarning() { record.delegate?.applicationDidReceiveMemoryWarning?(self) }

    // MARK: Driving

    /// The hook that brings events in. The platform layer sets it; each call of `_compatPumpEvents` runs it once.
    @objc var _compatEventPump: ((UIApplication) -> Void)? {
        get { record.pump }
        set { record.pump = newValue }
    }

    /// Runs the event pump once, if there is one.
    @objc func _compatPumpEvents() { record.pump?(self) }

    /// Lets holds and waits of gesture recognizers end as time reaches the moment.
    @objc(_compatAdvanceTimeTo:) func _compatAdvanceTime(to time: TimeInterval) { GestureEngine.advance(to: time) }
}

extension UIApplication {
    /// The front visible window that contains a point of the screen.
    @nonobjc fileprivate func front(containing point: CGPoint) -> UIWindow? {
        windows.last { !$0.isHidden && $0.frame.contains(point) }
    }
}

/// The application's mutable values, in an object of their own.
final class ApplicationRecord {
    weak var delegate: (any UIApplicationDelegate)?
    var state: UIApplication.State = .inactive
    var idleTimerDisabled = false
    var schemes: Set<String> = []
    var opened: [URL] = []
    var pump: ((UIApplication) -> Void)?
}

@MainActor
private enum ApplicationHolder {
    static var shared: UIApplication?
}
