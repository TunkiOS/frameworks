import Foundation
import CoreGraphics

@objc @implementation
extension UIWindow {
    @nonobjc final let windowRecord = WindowRecord()

    /// Reading from an archive is not written yet; this stops the program with a message.
    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        fatalError("UIKit: UIWindow initWithCoder: is declared but has no implementation yet")
    }

    /// Makes a hidden window the size of the screen.
    @objc override init() {
        super.init(frame: UIScreen.main.bounds)
        isHidden = true
        WindowRegistry.add(self)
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

    /// The getter of `keyWindow`, under the name the header gives it.
    @objc(isKeyWindow) final func keyWindowGetter() -> Bool { KeyWindow.current === self }
    /// Whether this is the key window.
    @objc(keyWindow) var isKeyWindow: Bool { KeyWindow.current === self }

    /// Makes this the key window: the old one is told it resigned, then this one that it became key.
    @objc func makeKeyWindow() {
        guard KeyWindow.current !== self else { return }
        let previous = KeyWindow.current
        KeyWindow.current = self
        previous?.resignKeyWindow()
        becomeKeyWindow()
    }

    /// Shows the window and makes it the key one.
    @objc func makeKeyAndVisible() {
        let wasHidden = isHidden
        isHidden = false
        makeKeyWindow()
        if wasHidden { windowRecord.root?._compatAppear(animated: false) }
    }

    /// The controller whose view fills the window. A new one takes the old one's view out (the old one
    /// disappears if the window is shown), puts its own view in, sized to the window, and appears if the
    /// window is shown.
    @objc var rootViewController: UIViewController? {
        get { windowRecord.root }
        set {
            let old = windowRecord.root
            guard old !== newValue else { return }
            let shown = !isHidden
            if shown { old?._compatDisappear(animated: false) }
            old?.viewIfLoaded?.removeFromSuperview()
            windowRecord.root = newValue
            guard let controller = newValue else { return }
            guard let content = controller.view else { return }
            content.frame = bounds
            content.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            addSubview(content)
            if shown { controller._compatAppear(animated: false) }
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
    @objc(sendEvent:) func sendEvent(_ event: UIEvent) {
        guard event.type == .touches, let touches = event.allTouches else { return }
        GestureEngine.advance(to: event.timestamp)
        GestureEngine.run { deliver(event, touches) }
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
    /// Ties new touches to their hit views and recognizers, then goes through the phases.
    @nonobjc fileprivate func deliver(_ event: UIEvent, _ touches: Set<UITouch>) {
        for touch in touches where touch.window == nil && touch.phase == .began {
            let hit = hitTest(touch.windowLocation, with: event)
            touch._compatAttach(to: self, view: hit)
            GestureEngine.attach(touch, hitView: hit, event: event)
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
