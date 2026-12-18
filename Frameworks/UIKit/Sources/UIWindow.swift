import Foundation
import CoreGraphics

@objc @implementation
extension UIWindow {
    @nonobjc final let windowRecord = WindowRecord()

    /// Makes a hidden window the size of the screen.
    @objc override init() {
        super.init(frame: UIScreen.main.bounds)
        isHidden = true
    }

    /// Makes a hidden window at a frame (its origin is a place on the screen).
    @objc(initWithFrame:) override init(frame: CGRect) {
        super.init(frame: frame)
        isHidden = true
    }

    /// The main screen.
    @objc var screen: UIScreen { UIScreen.main }

    /// A window is its own window.
    @objc public override var window: UIWindow? { self }

    /// The depth of the window among windows.
    @objc var windowLevel: CGFloat {
        get { windowRecord.level }
        set { windowRecord.level = newValue }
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
        isHidden = false
        makeKeyWindow()
    }

    /// Nothing to do here: a subclass overrides it.
    @objc func becomeKeyWindow() {}
    /// Nothing to do here: a subclass overrides it.
    @objc func resignKeyWindow() {}

    /// Delivers a touch event. The window finds the view each new touch landed in (the touch's window
    /// location is hit tested), and ties the touch to it; every message about the touch then goes to that
    /// view, which passes it up the responder chain if it does not handle it. A touch that hit no view, or
    /// one of another window, is passed over. Messages go in the order began, moved, ended, cancelled.
    @objc(sendEvent:) func sendEvent(_ event: UIEvent) {
        guard event.type == .touches, let touches = event.allTouches else { return }
        let phases: [UITouch.Phase] = [.began, .moved, .ended, .cancelled]
        var groups: [UITouch.Phase: [(view: UIView, touches: Set<UITouch>)]] = [:]
        for touch in touches {
            if touch.window == nil, touch.phase == .began {
                touch._compatAttach(to: self, view: hitTest(touch.windowLocation, with: event))
            }
            guard touch.window === self, let view = touch.view, phases.contains(touch.phase) else { continue }
            var list = groups[touch.phase] ?? []
            if let index = list.firstIndex(where: { $0.view === view }) {
                list[index].touches.insert(touch)
            } else {
                list.append((view, [touch]))
            }
            groups[touch.phase] = list
        }
        for phase in phases {
            for group in groups[phase] ?? [] {
                switch phase {
                case .began: group.view.touchesBegan(group.touches, with: event)
                case .moved: group.view.touchesMoved(group.touches, with: event)
                case .ended: group.view.touchesEnded(group.touches, with: event)
                default: group.view.touchesCancelled(group.touches, with: event)
                }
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
    /// The window's first responder; not retained.
    weak var firstResponder: UIResponder?
}

/// The key window, which is not retained.
@MainActor
private enum KeyWindow {
    static weak var current: UIWindow?
}
