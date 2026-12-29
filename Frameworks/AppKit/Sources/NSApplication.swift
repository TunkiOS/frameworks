#if os(macOS)
import Foundation
import AppKitPrivate

// The one application. Its event queue and loop are state and logic only:
// a platform backend posts events (from any thread) or installs a function
// that waits for them, and everything the program calls behaves as it does
// on a Mac, down to the order of the delegate's messages.
private enum ApplicationState {
    nonisolated(unsafe) static var shared: NSApplication?
}

private func applicationNotification(_ name: String) -> Notification.Name { Notification.Name("NSApplication" + name + "Notification") }

/// Whether a property-list value is a true flag: a boolean, a number or a string such as "1" or "YES".
private func isTrue(_ value: Any?) -> Bool {
    if let flag = value as? Bool { return flag }
    if let text = value as? String { return ["1", "yes", "true"].contains(text.lowercased()) }
    return (value as? NSNumber)?.boolValue ?? false
}

/// The policy the main bundle asks for.
/// QUIRK: a program that is not in an .app bundle is prohibited, not regular; observed with NSApplication.shared.activationPolicy() in a command line tool on macOS 27.0.1, pinned by AppTests. The property-list keys are those the documentation names: LSBackgroundOnly for prohibited and LSUIElement for accessory.
private func bundlePolicy() -> NSApplication.ActivationPolicy {
    let bundle = Bundle.main
    guard bundle.bundlePath.hasSuffix(".app") else { return .prohibited }
    let info = bundle.infoDictionary
    if isTrue(info?["LSBackgroundOnly"]) { return .prohibited }
    if isTrue(info?["LSUIElement"]) { return .accessory }
    return .regular
}

private let everyEvent: UInt64 = .max

private func bit(of type: NSEvent.EventType) -> UInt64 { UInt64(1) << UInt64(type.rawValue) }

@objc @implementation
extension NSApplication {
    private var applicationAppearance: NSAppearance?
    private var appMainMenu: NSMenu?
    private var appWindowsMenu: NSMenu?
    private var appHelpMenu: NSMenu?
    @nonobjc private var appPolicy: NSApplication.ActivationPolicy?
    private var appLaunched = false
    /// What the settings category of the application keeps.
    @nonobjc final let settings = ApplicationSettings()
    private var appDidFinishPending = false
    private var appRunning = false
    private var appActive = false
    private var appHidden = false
    private var appTerminationPending = false
    private var appCurrentEvent: NSEvent?
    private var appQueue: [NSEvent] = []
    private let appQueueLock = NSLock()
    private var appStopEvent: NSEvent?
    private var appEventSource: ((Date) -> Void)?
    private var appTerminationHandler: (() -> Void)?

    /// Makes the application, and the shared one if there is none yet.
    @objc override init() {
        super.init()
        if ApplicationState.shared == nil {
            ApplicationState.shared = self
            AppKitPlatform.attach(to: self)
        }
    }

    /// The application, made from the class asked on the first call.
    @objc(sharedApplication) class var shared: NSApplication {
        if let shared = ApplicationState.shared { return shared }
        let made = (self as NSObject.Type).init()
        if ApplicationState.shared == nil { ApplicationState.shared = made as? NSApplication }
        return ApplicationState.shared ?? NSApplication()
    }

    /// The delegate; not retained.
    @objc weak var delegate: (any NSApplicationDelegate)?

    /// Tells the delegate and then everyone who observes the notification.
    private func post(_ name: String, userInfo: [AnyHashable: Any]? = nil, _ call: (any NSApplicationDelegate, Notification) -> Void) {
        let notification = Notification(name: applicationNotification(name), object: self, userInfo: userInfo)
        if let delegate = delegate { call(delegate, notification) }
        NotificationCenter.default.post(notification)
    }

    // MARK: State

    /// Whether the application is active.
    @objc(active) var isActive: Bool { @objc(isActive) get { appActive } }
    /// Whether the application is hidden.
    @objc(hidden) var isHidden: Bool { @objc(isHidden) get { appHidden } }
    /// Whether run is going.
    @objc(running) var isRunning: Bool { @objc(isRunning) get { appRunning } }

    /// How the program shows itself.
    @objc func activationPolicy() -> NSApplication.ActivationPolicy {
        if let policy = appPolicy { return policy }
        let policy = bundlePolicy()
        appPolicy = policy
        return policy
    }

    /// Changes the policy.
    @objc(setActivationPolicy:) func setActivationPolicy(_ activationPolicy: NSApplication.ActivationPolicy) -> Bool {
        appPolicy = activationPolicy
        return true
    }

    /// Makes the application active.
    @objc(activateIgnoringOtherApps:) func activate(ignoringOtherApps flag: Bool) { _compatSetActive(true) }
    /// Makes the application active.
    @objc func activate() { _compatSetActive(true) }
    /// Makes the application inactive.
    @objc func deactivate() { _compatSetActive(false) }

    /// Records a change of activation and tells the delegate and observers.
    @objc(_compatSetActive:) func _compatSetActive(_ active: Bool) {
        guard active != appActive else { return }
        if active {
            post("WillBecomeActive") { $0.applicationWillBecomeActive?($1) }
            appActive = true
            post("DidBecomeActive") { $0.applicationDidBecomeActive?($1) }
        } else {
            post("WillResignActive") { $0.applicationWillResignActive?($1) }
            appActive = false
            post("DidResignActive") { $0.applicationDidResignActive?($1) }
        }
    }

    /// Hides the application.
    @objc(hide:) func hide(_ sender: Any?) {
        guard !appHidden else { return }
        post("WillHide") { $0.applicationWillHide?($1) }
        appHidden = true
        post("DidHide") { $0.applicationDidHide?($1) }
    }
    /// Shows the application again.
    @objc(unhide:) func unhide(_ sender: Any?) {
        guard appHidden else { return }
        post("WillUnhide") { $0.applicationWillUnhide?($1) }
        appHidden = false
        post("DidUnhide") { $0.applicationDidUnhide?($1) }
    }
    /// Shows the application again.
    @objc func unhideWithoutActivation() { unhide(nil) }

    // MARK: Windows and menus

    /// Every window that exists.
    @objc var windows: [NSWindow] { NSWindow._compatWindows() }
    /// The window with the number.
    @objc(windowWithWindowNumber:) func window(withWindowNumber windowNum: Int) -> NSWindow? { NSWindow._compatWindow(withNumber: windowNum) }

    /// The main menu.
    @objc var mainMenu: NSMenu? {
        get { appMainMenu }
        set { appMainMenu = newValue }
    }
    /// The windows menu; only kept.
    @objc var windowsMenu: NSMenu? {
        get { appWindowsMenu }
        set { appWindowsMenu = newValue }
    }
    /// The help menu; only kept.
    @objc var helpMenu: NSMenu? {
        get { appHelpMenu }
        set { appHelpMenu = newValue }
    }

    /// Sends the will-update and did-update messages around updating the windows, which has nothing to do.
    @objc func updateWindows() {
        post("WillUpdate") { $0.applicationWillUpdate?($1) }
        post("DidUpdate") { $0.applicationDidUpdate?($1) }
    }
    /// Does nothing; windows are updated each time through the loop.
    @objc(setWindowsNeedUpdate:) func setWindowsNeedUpdate(_ needUpdate: Bool) {}

    // MARK: Running

    /// Tells the delegate and observers that launching is about to finish, and arranges for did-finish to follow when events are first asked for.
    /// QUIRK: finishLaunching sends only the will-finish message; did-finish-launching comes later, from the run loop, with NSApplicationLaunchIsDefaultLaunchKey in the user info; and calling it again sends will-finish again. Observed with a delegate that logs its messages, in run and in a direct call, on macOS 27.0.1; pinned by AppTests.
    @objc func finishLaunching() {
        appLaunched = true
        appDidFinishPending = true
        // AppKit's handler of the open application event (NSApplicationLaunchEvent.m), over any the program installed before.
        let install = Selector(("_compatInstallOpenApplicationHandler"))
        if responds(to: install) { _ = perform(install) }
        post("WillFinishLaunching") { $0.applicationWillFinishLaunching?($1) }
    }

    private func deliverDidFinishLaunching() {
        guard appDidFinishPending else { return }
        appDidFinishPending = false
        // The event a launch with no files brings, to AppKit's handler or the one the program installed as launching was about to finish.
        let send = Selector(("_compatSendOpenApplicationEvent"))
        if responds(to: send) { _ = perform(send) }
        post("DidFinishLaunching", userInfo: ["NSApplicationLaunchIsDefaultLaunchKey": NSNumber(value: true)]) { $0.applicationDidFinishLaunching?($1) }
    }

    /// Runs the event loop: updates the windows, takes the next event, sends it, until stop: is called.
    @objc func run() {
        appRunning = true
        if !appLaunched { finishLaunching() }
        while appRunning {
            autoreleasepool {
                updateWindows()
                if let event = nextEvent(matching: NSEvent.EventTypeMask(rawValue: everyEvent), until: .distantFuture, inMode: .default, dequeue: true) {
                    sendEvent(event)
                }
            }
        }
        // The event that woke the loop for stop: is of no use to whoever asks next.
        if let stop = appStopEvent {
            appQueueLock.lock()
            appQueue.removeAll { $0 === stop }
            appQueueLock.unlock()
            appStopEvent = nil
        }
    }

    /// Ends run after the current event, waking it if it is waiting.
    @objc(stop:) func stop(_ sender: Any?) {
        guard appRunning else { return }
        appRunning = false
        if let wake = NSEvent.otherEvent(with: .applicationDefined, location: .zero, modifierFlags: [], timestamp: 0, windowNumber: 0, context: nil, subtype: 0, data1: 0, data2: 0) {
            appStopEvent = wake
            postEvent(wake, atStart: false)
        }
    }

    /// Asks the delegate and, unless it says no, quits.
    @objc(terminate:) func terminate(_ sender: Any?) {
        guard !appTerminationPending else { return }
        guard let delegate = delegate, (delegate as AnyObject).responds(to: Selector(("applicationShouldTerminate:"))),
              let answer = delegate.applicationShouldTerminate?(self) else {
            finishTerminating()
            return
        }
        switch answer {
        case .terminateNow: finishTerminating()
        case .terminateLater: appTerminationPending = true
        default: break
        }
    }

    /// Answers a delegate that asked to be waited for.
    @objc(replyToApplicationShouldTerminate:) func reply(toApplicationShouldTerminate shouldTerminate: Bool) {
        guard appTerminationPending else { return }
        appTerminationPending = false
        if shouldTerminate { finishTerminating() }
    }

    /// Tells everyone the application will terminate, ends the loop, and ends the program.
    private func finishTerminating() {
        post("WillTerminate") { $0.applicationWillTerminate?($1) }
        stop(nil)
        if let handler = appTerminationHandler { handler() } else { exit(0) }
    }

    // MARK: Events

    /// Sends a key-down to the key window's views and the main menu as a key equivalent before the window itself; other events to their window.
    @objc(sendEvent:) func sendEvent(_ sent: NSEvent) {
        EventTracking.note(sent)
        guard let event = EventTracking.filter(sent) else { return }
        switch event.type {
        case .keyDown:
            let key = NSWindow._compatKeyWindow()
            if let content = key?.contentView, content.performKeyEquivalent(with: event) { return }
            if appMainMenu?.performKeyEquivalent(with: event) == true { return }
            (event.window ?? key)?.sendEvent(event)
        case .keyUp, .flagsChanged:
            (event.window ?? NSWindow._compatKeyWindow())?.sendEvent(event)
        case .appKitDefined, .systemDefined, .applicationDefined, .periodic:
            break
        default:
            event.window?.sendEvent(event)
        }
    }

    /// Puts the event first or last in the queue.
    @objc(postEvent:atStart:) func postEvent(_ event: NSEvent, atStart: Bool) {
        appQueueLock.lock()
        if atStart { appQueue.insert(event, at: 0) } else { appQueue.append(event) }
        appQueueLock.unlock()
    }

    /// The event last taken from the queue.
    @objc var currentEvent: NSEvent? { appCurrentEvent }

    /// Takes the first queued event in the mask, or waits for one; see the header.
    @objc(nextEventMatchingMask:untilDate:inMode:dequeue:)
    func nextEvent(matching mask: NSEvent.EventTypeMask, until expiration: Date?, inMode mode: RunLoop.Mode, dequeue deqFlag: Bool) -> NSEvent? {
        let deadline = expiration ?? .distantPast
        var waited = false
        while true {
            if let event = takeEvent(in: mask, remove: deqFlag) {
                if deqFlag { appCurrentEvent = event }
                return event
            }
            let now = Date()
            if waited && now >= deadline { return nil }
            let until = now >= deadline ? now : min(deadline, now.addingTimeInterval(0.01))
            if let source = appEventSource {
                source(until)
                _ = RunLoop.current.run(mode: mode, before: now)
            } else if !RunLoop.current.run(mode: mode, before: until), until > now {
                Thread.sleep(until: until)
            }
            waited = true
            deliverDidFinishLaunching()
        }
    }

    private func takeEvent(in mask: NSEvent.EventTypeMask, remove: Bool) -> NSEvent? {
        appQueueLock.lock()
        defer { appQueueLock.unlock() }
        guard let index = appQueue.firstIndex(where: { mask.rawValue & bit(of: $0.type) != 0 }) else { return nil }
        let event = appQueue[index]
        if remove { appQueue.remove(at: index) }
        return event
    }

    /// Drops queued events in the mask that were queued before the event.
    @objc(discardEventsMatchingMask:beforeEvent:)
    func discardEvents(matching mask: NSEvent.EventTypeMask, before lastEvent: NSEvent?) {
        appQueueLock.lock()
        defer { appQueueLock.unlock() }
        let limit = lastEvent.flatMap { last in appQueue.firstIndex { $0 === last } } ?? appQueue.count
        var index = 0
        appQueue.removeAll { event in
            defer { index += 1 }
            return index < limit && mask.rawValue & bit(of: event.type) != 0
        }
    }

    // MARK: Actions

    /// Sends the action to the target, or to the object that would get it.
    @objc(sendAction:to:from:) func sendAction(_ action: Selector, to target: Any?, from sender: Any?) -> Bool {
        let receiver: AnyObject?
        if let target { receiver = target as AnyObject } else { receiver = self.target(forAction: action) as AnyObject? }
        guard let receiver = receiver as? NSObject, receiver.responds(to: action) else { return false }
        _ = receiver.perform(action, with: sender)
        return true
    }

    /// Looks for an object that responds to the action.
    @objc(targetForAction:) func target(forAction action: Selector) -> Any? {
        var candidates: [AnyObject] = []
        func add(_ object: AnyObject?) {
            if let object, !candidates.contains(where: { $0 === object }) { candidates.append(object) }
        }
        var windows: [NSWindow] = []
        for window in [NSWindow._compatKeyWindow(), NSWindow._compatMainWindow()] {
            if let window, !windows.contains(where: { $0 === window }) { windows.append(window) }
        }
        for window in windows {
            var responder: NSResponder? = window.firstResponder
            while let current = responder {
                add(current)
                responder = current.nextResponder
            }
            add(window)
            add(window.delegate as AnyObject?)
        }
        add(self)
        add(delegate as AnyObject?)
        return candidates.first { ($0 as? NSObject)?.responds(to: action) ?? false }
    }

    /// The target if there is one, whether or not it responds, and otherwise what targetForAction: finds.
    @objc(targetForAction:to:from:) func target(forAction action: Selector, to target: Any?, from sender: Any?) -> Any? {
        if let target { return target }
        return self.target(forAction: action)
    }

    // MARK: Validation

    /// Yes for every action: the application does not veto its own.
    @objc(validateMenuItem:) func validateMenuItem(_ menuItem: NSMenuItem) -> Bool { true }
    /// Yes for every action.
    @objc(validateUserInterfaceItem:) func validateUserInterfaceItem(_ item: any NSValidatedUserInterfaceItem) -> Bool { true }

    @objc(tryToPerform:with:) public override func tryToPerform(_ action: Selector, with object: Any?) -> Bool {
        if super.tryToPerform(action, with: object) { return true }
        guard let delegate = delegate as? NSObject, delegate.responds(to: action) else { return false }
        _ = delegate.perform(action, with: object)
        return true
    }

    @objc(validRequestorForSendType:returnType:)
    public override func validRequestor(forSendType sendType: NSPasteboard.PasteboardType?, returnType: NSPasteboard.PasteboardType?) -> Any? {
        let selector = #selector(NSResponder.validRequestor(forSendType:returnType:))
        guard let delegate = delegate as? NSObject, delegate.responds(to: selector) else { return nil }
        typealias Ask = @convention(c) (AnyObject, Selector, NSString?, NSString?) -> AnyObject?
        return unsafeBitCast(delegate.method(for: selector), to: Ask.self)(delegate, selector, sendType?.rawValue as NSString?, returnType?.rawValue as NSString?)
    }

    // MARK: For a platform backend

    /// Installs the function that waits for events.
    @objc(_compatSetEventSource:) func _compatSetEventSource(_ source: ((Date) -> Void)?) { appEventSource = source }
    /// Installs what ends the program.
    @objc(_compatSetTerminationHandler:) func _compatSetTerminationHandler(_ handler: (() -> Void)?) { appTerminationHandler = handler }

    /// Makes an application object from an archive; the shared application is made with +sharedApplication.
    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init(coder: coder) }
}
@objc(NSAppearanceCustomization) @implementation
extension NSApplication {
    @objc var appearance: NSAppearance? {
        get { applicationAppearance }
        set {
            let oldName = effectiveAppearance.name
            applicationAppearance = newValue
            if oldName != effectiveAppearance.name {
                for window in windows where window.appearance == nil {
                    window.contentView?.notifyInheritedAppearanceChange()
                }
            }
        }
    }

    @objc var effectiveAppearance: NSAppearance {
        applicationAppearance ?? NSAppearance.systemAppearance
    }
}
#endif
