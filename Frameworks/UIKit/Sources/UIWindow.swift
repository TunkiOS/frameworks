import Foundation
import CoreGraphics

@objc @implementation
extension UIWindow {
    @nonobjc final let windowRecord = WindowRecord()

    /// A window read from an archive: a view's values, whether it resizes to the full screen, and its root
    /// controller. The controller's view is put in, and the controller appears, when the window is made key
    /// and visible, when it is shown after being hidden, or when it is first laid out while shown. It is
    /// shown unless the archive hides it, and its level is the normal one.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init(coder: coder)
        WindowRegistry.add(self)
        windowRecord.resizesToFullScreen = coder.decodeBool(forKey: "UIResizesToFullScreen")
        windowRecord.root = coder.decodeObject(forKey: "UIRootViewController") as? UIViewController
        windowRecord.rootViewPending = windowRecord.root != nil
    }

    /// Writes a view's values, then the flag, and the root controller as a conditional object.
    @objc(encodeWithCoder:) public override func encode(with coder: NSCoder) {
        super.encode(with: coder)
        if windowRecord.resizesToFullScreen { coder.encode(true, forKey: "UIResizesToFullScreen") }
        if let root = windowRecord.root { coder.encodeConditionalObject(root, forKey: "UIRootViewController") }
    }

    /// Makes a hidden window at a frame (its origin is a place on the screen).
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        isHidden = true
        WindowRegistry.add(self)
    }

    /// The screen the window is on: the main screen until another is assigned.
    @objc var screen: UIScreen {
        get { windowRecord.screen ?? UIScreen.main }
        set { windowRecord.screen = newValue }
    }

    /// A window is its own window.
    @objc public override var window: UIWindow? { self }

    /// The depth of the window among windows.
    @objc var windowLevel: UIWindow.Level {
        get { UIWindow.Level(rawValue: windowRecord.level) }
        set { windowRecord.level = newValue.rawValue }
    }

    /// Whether this is the key window.
    @objc(keyWindow) var isKeyWindow: Bool { @objc(isKeyWindow) get { KeyWindow.current === self } }

    /// Makes this the key window: the old one is told it resigned, then this one that it became key.
    @objc func makeKeyWindow() {
        guard KeyWindow.current !== self else { return }
        let previous = KeyWindow.current
        KeyWindow.current = self
        previous?.resignKeyWindow()
        becomeKeyWindow()
    }

    /// Shows the window and makes it the key one. The root controller appears when this is what shows the
    /// window, or what first puts its view in.
    @objc func makeKeyAndVisible() {
        let wasPending = installArchivedRootView()
        let wasHidden = isHidden
        isHidden = false
        makeKeyWindow()
        if wasHidden || wasPending { windowRecord.root?._compatAppear(animated: false) }
    }

    /// Whether the window is left out. Showing a window read from an archive puts its root controller's
    /// view in, if it is not in yet, and the controller appears.
    @objc(hidden) public override var isHidden: Bool {
        get { super.isHidden }
        set {
            super.isHidden = newValue
            if !newValue { showArchivedRoot() }
        }
    }

    /// Lays out the window; a shown window read from an archive first takes its root controller's view.
    @objc public override func layoutSubviews() {
        if !isHidden { showArchivedRoot() }
        super.layoutSubviews()
    }

    /// The controller whose view fills the window. A new one takes the old one's view out (the old one
    /// disappears if the window is shown), puts its own view in, sized to the window, and appears if the
    /// window is shown.
    @objc var rootViewController: UIViewController? {
        get { windowRecord.root }
        set {
            let old = windowRecord.root
            guard old !== newValue else { return }
            let shown = !isHidden, leaves = shown && old?.isViewAppeared == true
            // QUIRK: the old one is gone only after the new one heard that it appears; observed on Mac Catalyst 27.0, pinned
            // by runControllerCallbackTests.
            if leaves { old?.beginDisappearance(false) }
            old?.viewIfLoaded?.removeFromSuperview()
            windowRecord.root = newValue
            windowRecord.rootViewPending = false
            guard let controller = newValue, let content = controller.view else {
                if leaves { old?.endDisappearance(false) }
                return
            }
            content.frame = bounds
            content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            addSubview(content)
            let arrives = shown && !controller.isViewAppeared
            if arrives { controller.beginAppearance(false); controller.announceAppearance(false) }
            if leaves { old?.endDisappearance(false) }
            if arrives { controller.endAppearance(false) }
        }
    }

    /// The application is next after a window.
    @objc(nextResponder) public override var next: UIResponder? { UIApplication.shared }

    /// Nothing to do here: a subclass overrides it.
    @objc func becomeKeyWindow() {}
    /// Nothing to do here: a subclass overrides it.
    @objc func resignKeyWindow() {}

    /// Delivers a touch event. The window finds the view each new touch landed in (the touch's window
    /// location is hit tested), and ties the touch to it and to the gesture recognizers of that view and its
    /// superviews. Every message about the touch then goes to those recognizers first, and to the view unless
    /// a recognizer holds it back or cancels it; the view passes it up the responder chain if it does not handle it. A touch that hit no view, or
    /// one of another window, is passed over. Messages go in the order began, moved, ended, cancelled.
    ///
    /// Presses go to the recognizers and the responder they are for, then do what their keys do by default;
    /// hover events go to the hover recognizers under the pointer, scroll events to the pan recognizers, a trackpad's
    /// pinch and turn to the pinch and rotation recognizers, and a shake to the first responder.
    @objc(sendEvent:) func sendEvent(_ event: UIEvent) {
        GestureEngine.advance(to: event.timestamp)
        // Anything but the pointer's moves takes a tool tip away.
        if event.type == .hover { ToolTips.advance(to: event.timestamp) } else { ToolTips.end() }
        GestureEngine.run {
            if let presses = event as? UIPressesEvent {
                KeyDelivery.deliver(presses, in: self)
            } else if let step = event.values.scroll {
                ScrollDelivery.deliver(step, event: event, in: self)
            } else if let step = event.values.transform {
                TransformDelivery.deliver(step, event: event, in: self)
            } else if event.type == .motion {
                MotionDelivery.deliver(event, in: self)
            } else if event.type == .hover {
                HoverDelivery.deliver(event, in: self)
            } else if event.type == .touches, let touches = event.allTouches {
                if event.values.correctsEstimates { correctEstimates(touches) } else { deliver(event, touches) }
            }
        }
    }

    // A window's own coordinates are its bounds; the screen's are shifted by the window's frame origin.

    /// A point in another window's coordinates; nil is the screen's.
    @objc(convertPoint:toWindow:) func convert(_ point: CGPoint, to window: UIWindow?) -> CGPoint {
        let origin = frame.origin, target = window?.frame.origin ?? .zero
        return CGPoint(x: point.x + origin.x - target.x, y: point.y + origin.y - target.y)
    }

    /// A point from another window's coordinates.
    @objc(convertPoint:fromWindow:) func convert(_ point: CGPoint, from window: UIWindow?) -> CGPoint {
        let origin = frame.origin, source = window?.frame.origin ?? .zero
        return CGPoint(x: point.x + source.x - origin.x, y: point.y + source.y - origin.y)
    }

    /// A rectangle in another window's coordinates.
    @objc(convertRect:toWindow:) func convert(_ rect: CGRect, to window: UIWindow?) -> CGRect {
        CGRect(origin: convert(rect.origin, to: window), size: rect.size)
    }

    /// A rectangle from another window's coordinates.
    @objc(convertRect:fromWindow:) func convert(_ rect: CGRect, from window: UIWindow?) -> CGRect {
        CGRect(origin: convert(rect.origin, from: window), size: rect.size)
    }
}

/// A window's own values, in an object of their own.
final class WindowRecord {
    var level: CGFloat = 0
    var screen: UIScreen?
    /// The window's first responder; not retained.
    weak var firstResponder: UIResponder?
    var root: UIViewController?
    /// Whether the root controller came from an archive and its view is not in the window yet.
    var rootViewPending = false
    /// Whether the archive asked for the window to fill the screen; kept and written back.
    var resizesToFullScreen = false
}

extension UIWindow {
    /// Puts the view of a root controller read from an archive in the window, sized to it; whether it did.
    @nonobjc func installArchivedRootView() -> Bool {
        guard windowRecord.rootViewPending, let controller = windowRecord.root else { return false }
        windowRecord.rootViewPending = false
        guard let content = controller.view else { return true }
        content.frame = bounds
        content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        addSubview(content)
        return true
    }

    /// Puts the archived root controller's view in a window that is shown, and the controller appears.
    @nonobjc fileprivate func showArchivedRoot() {
        if installArchivedRootView() { windowRecord.root?._compatAppear(animated: false) }
    }
}

/// Every window made, in the order made, not retained.
@MainActor
enum WindowRegistry {
    private final class Entry { weak var window: UIWindow?; init(_ window: UIWindow) { self.window = window } }
    private static var entries: [Entry] = []

    static func add(_ window: UIWindow) {
        entries.removeAll { $0.window == nil }
        entries.append(Entry(window))
    }

    /// The windows that still exist, lowest level first and, within a level, in the order made.
    static var all: [UIWindow] {
        let windows = entries.compactMap(\.window)
        return windows.enumerated().sorted { ($0.element.windowLevel.rawValue, $0.offset) < ($1.element.windowLevel.rawValue, $1.offset) }.map(\.element)
    }
}

/// The key window, which is not retained.
@MainActor
enum KeyWindow {
    static weak var current: UIWindow?
}

extension UIWindow {
    /// Hands better values of touches sent before to the recognizers and the view that had them.
    @nonobjc fileprivate func correctEstimates(_ touches: Set<UITouch>) {
        for touch in touches where touch.window === self {
            for recognizer in touch.gestureState.recognizers where recognizer.isEnabled { recognizer.touchesEstimatedPropertiesUpdated([touch]) }
            touch.view?.touchesEstimatedPropertiesUpdated([touch])
        }
    }

    /// Whether a new touch may go to the view it hit, next to the event's others that are down. A view gets one touch at a time
    /// unless it takes several, and an exclusive view shares the window with no other view, whichever is touched first.
    /// Gesture recognizers get every touch.
    /// https://developer.apple.com/documentation/uikit/uiview/ismultipletouchenabled
    /// https://developer.apple.com/documentation/uikit/uiview/isexclusivetouch
    @nonobjc private func admits(_ new: UITouch, to view: UIView, besides touches: Set<UITouch>) -> Bool {
        touches.allSatisfy { touch in
            guard touch !== new, touch.window === self, !touch.gestureState.closed, touch.phase != .ended, touch.phase != .cancelled,
                  let other = touch.view else { return true }
            return other === view ? view.isMultipleTouchEnabled : !other.isExclusiveTouch && !view.isExclusiveTouch
        }
    }

    /// Ties new touches to their hit views and recognizers, then goes through the phases.
    @nonobjc fileprivate func deliver(_ event: UIEvent, _ touches: Set<UITouch>) {
        if touches.contains(where: { $0.window == nil && $0.phase == .began }) { ScrollDelivery.stop(at: event.timestamp) }
        let new = touches.filter { $0.window == nil && $0.phase == .began }.sorted { $0.timestamp < $1.timestamp }
        for touch in new {
            var hit = hitTest(touch.windowLocation, with: event)
            // A touch beside an edit menu ends the menu, and goes on to what it hit.
            if EditMenuBar.touch(touch, landedIn: self, on: hit) { hit = hitTest(touch.windowLocation, with: event) }
            touch._compatAttach(to: self, view: hit)
            GestureEngine.attach(touch, hitView: hit, event: event)
            if let hit, !admits(touch, to: hit, besides: touches) { touch.gestureState.closed = true }
        }
        for phase in [UITouch.Phase.began, .moved, .ended, .cancelled] {
            let ofPhase = Array(touches.filter { $0.window === self && $0.view != nil && $0.phase == phase })
            guard !ofPhase.isEmpty else { continue }
            GestureEngine.feed(phase, ofPhase, event: event)
            GestureEngine.settle(event: event)
            var groups: [(view: UIView, touches: Set<UITouch>)] = []
            for touch in ofPhase where GestureEngine.shouldDeliver(touch, phase) {
                guard let view = touch.view else { continue }
                if let index = groups.firstIndex(where: { $0.view === view }) {
                    groups[index].touches.insert(touch)
                } else {
                    groups.append((view, [touch]))
                }
            }
            for group in groups {
                switch phase {
                case .began: group.view.touchesBegan(group.touches, with: event)
                case .moved: group.view.touchesMoved(group.touches, with: event)
                case .ended: group.view.touchesEnded(group.touches, with: event)
                default: group.view.touchesCancelled(group.touches, with: event)
                }
            }
            GestureEngine.finish()
        }
    }
}
