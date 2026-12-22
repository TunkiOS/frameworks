import Foundation
import UIKit

// UIScreen, UIWindow, event routing and the touch's view and location.

final class Recorder: UIView {
    override init(frame: CGRect) { super.init(frame: frame) }
    override init() { super.init() }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    var log: [String] = []
    var handles = true
    var accepts = false
    override var canBecomeFirstResponder: Bool { accepts }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        log.append("began \(tag)")
        if !handles { super.touchesBegan(touches, with: event) }
    }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { log.append("moved \(tag)") }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { log.append("ended \(tag)") }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { log.append("cancelled \(tag)") }
}

final class KeyWatcher: UIWindow {
    override init(frame: CGRect) { super.init(frame: frame) }
    override init() { super.init() }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    var log: [String] = []
    override func becomeKeyWindow() { log.append("become") }
    override func resignKeyWindow() { log.append("resign") }
}

func runWindowTests() {
    // The screen.
    let screen = UIScreen.main
    check(screen === UIScreen.main && UIScreen.screens == [screen], "there is one screen")
    check(screen.bounds.origin == .zero && screen.bounds.width > 0 && screen.scale > 0 && screen.nativeScale == screen.scale, "a screen has a size and a scale")
    check(screen.nativeBounds.width == screen.bounds.width * screen.scale, "native bounds are the points times the scale")
    let saved = screen.bounds, savedScale = screen.scale
    screen._compatConfigure(withBounds: CGRect(x: 0, y: 0, width: 100, height: 200), scale: 2)
    check(screen.bounds == CGRect(x: 0, y: 0, width: 100, height: 200) && screen.nativeBounds.height == 400, "the screen can be configured")
    screen._compatConfigure(withBounds: .zero, scale: 0)
    check(screen.bounds.width == 100 && screen.scale == 2, "an empty size or a zero scale is ignored")
    let window = UIWindow()
    check(window.frame == screen.bounds && window.screen === screen, "a window is the size of the screen")
    screen._compatConfigure(withBounds: saved, scale: savedScale)

    // Windows start hidden, and are shown and made key by makeKeyAndVisible.
    let first = KeyWatcher(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    let second = KeyWatcher(frame: CGRect(x: 0, y: 0, width: 200, height: 200))
    check(first.isHidden && !first.isKeyWindow && first.windowLevel.rawValue == 0, "a new window is hidden, not key, at level zero")
    first.makeKeyAndVisible()
    check(!first.isHidden && first.isKeyWindow && first.log == ["become"], "makeKeyAndVisible shows it and makes it key")
    second.makeKeyAndVisible()
    check(!first.isKeyWindow && second.isKeyWindow && first.log == ["become", "resign"] && second.log == ["become"], "the previous key window resigns")
    first.makeKeyWindow()
    check(first.isKeyWindow && !second.isKeyWindow, "makeKeyWindow takes the key back")
    first.makeKeyWindow()
    check(first.log == ["become", "resign", "become"], "making the key window key again changes nothing")
    first.windowLevel = UIWindow.Level(rawValue: 1000)
    check(first.windowLevel.rawValue == 1000, "the level reads back")

    // Event routing.
    let win = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    win.makeKeyAndVisible()
    let outer = Recorder(frame: CGRect(x: 50, y: 50, width: 200, height: 200)); outer.tag = 1
    let inner = Recorder(frame: CGRect(x: 20, y: 20, width: 100, height: 100)); inner.tag = 2
    win.addSubview(outer); outer.addSubview(inner)
    // inner covers window points (70..170).
    let touch = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 100, y: 100), timestamp: 1, tapCount: 1)
    check(touch.window == nil && touch.view == nil, "a new touch has no window or view")
    check(touch.location(in: nil) == CGPoint(x: 100, y: 100) && touch.location(in: inner) == CGPoint(x: 100, y: 100), "without a window a location is the window's")
    var event = UIEvent._compatEvent(withTouches: [touch], timestamp: 1)
    win.sendEvent(event)
    check(touch.window === win && touch.view === inner, "the window ties the touch to the hit view")
    check(inner.log == ["began 2"] && outer.log.isEmpty, "touchesBegan goes to the hit view")
    check(touch.location(in: nil) == CGPoint(x: 100, y: 100), "location in nil is the window's")
    check(touch.location(in: win) == CGPoint(x: 100, y: 100), "location in the window")
    check(touch.location(in: outer) == CGPoint(x: 50, y: 50) && touch.location(in: inner) == CGPoint(x: 30, y: 30), "location in views")
    check(event.touches(for: inner) == [touch] && event.touches(for: outer) == [], "touches for a view")
    check(event.touches(for: win) == [touch], "touches for a window")
    touch._compatUpdate(with: .moved, windowLocation: CGPoint(x: 120, y: 90), timestamp: 2)
    event = UIEvent._compatEvent(withTouches: [touch], timestamp: 2)
    win.sendEvent(event)
    check(inner.log == ["began 2", "moved 2"], "later phases go to the same view")
    check(touch.previousLocation(in: inner) == CGPoint(x: 30, y: 30) && touch.location(in: inner) == CGPoint(x: 50, y: 20), "the previous location is in the view's space")
    // A touch that moved out of the view still goes to it.
    touch._compatUpdate(with: .ended, windowLocation: CGPoint(x: 290, y: 290), timestamp: 3)
    win.sendEvent(UIEvent._compatEvent(withTouches: [touch], timestamp: 3))
    check(inner.log.last == "ended 2" && touch.view === inner, "a touch stays with its view")
    let again = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 100, y: 100), timestamp: 4, tapCount: 1)
    win.sendEvent(UIEvent._compatEvent(withTouches: [again], timestamp: 4))
    again._compatUpdate(with: .cancelled, windowLocation: CGPoint(x: 100, y: 100), timestamp: 5)
    win.sendEvent(UIEvent._compatEvent(withTouches: [again], timestamp: 5))
    check(inner.log.suffix(2) == ["began 2", "cancelled 2"], "cancelled is delivered too")

    // A view that does not handle a touch passes it up the chain.
    inner.handles = false; inner.log = []; outer.log = []
    let third = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 100, y: 100), timestamp: 6, tapCount: 1)
    win.sendEvent(UIEvent._compatEvent(withTouches: [third], timestamp: 6))
    check(inner.log == ["began 2"] && outer.log == ["began 1"], "an unhandled touch goes to the superview")
    // A touch that lands where nothing is.
    outer.log = []
    let miss = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 5, y: 5), timestamp: 7, tapCount: 1)
    win.sendEvent(UIEvent._compatEvent(withTouches: [miss], timestamp: 7))
    check(miss.window === win && miss.view === win && outer.log.isEmpty, "the window is hit where no subview is")
    let off = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 500, y: 500), timestamp: 8, tapCount: 1)
    win.sendEvent(UIEvent._compatEvent(withTouches: [off], timestamp: 8))
    check(off.view == nil, "a touch outside the window hits no view")
    // Views that refuse touches.
    inner.isUserInteractionEnabled = false; inner.log = []; outer.log = []
    let refused = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 100, y: 100), timestamp: 9, tapCount: 1)
    win.sendEvent(UIEvent._compatEvent(withTouches: [refused], timestamp: 9))
    check(refused.view === outer && inner.log.isEmpty && outer.log == ["began 1"], "a view with interaction off lets the touch through")
    inner.isUserInteractionEnabled = true
    // Another window's touch is not this window's to deliver.
    let other = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    let foreign = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 100, y: 100), timestamp: 10, tapCount: 1)
    foreign._compatAttach(to: other, view: other)
    inner.log = []
    win.sendEvent(UIEvent._compatEvent(withTouches: [foreign], timestamp: 10))
    check(inner.log.isEmpty, "a touch of another window is passed over")
    // Two touches in two views arrive as two messages.
    inner.handles = true; outer.log = []; inner.log = []
    let t1 = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 100, y: 100), timestamp: 11, tapCount: 1)
    let t2 = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 60, y: 60), timestamp: 11, tapCount: 1)
    win.sendEvent(UIEvent._compatEvent(withTouches: [t1, t2], timestamp: 11))
    check(t1.view === inner && t2.view === outer && inner.log == ["began 2"] && outer.log == ["began 1"], "each touch goes to its own view")
    // Motion events and others are not touches.
    win.sendEvent(UIEvent())
    // Window locations with a window that sits somewhere on the screen.
    let placed = UIWindow(frame: CGRect(x: 40, y: 60, width: 100, height: 100))
    check(placed.convert(CGPoint(x: 1, y: 2), to: nil) == CGPoint(x: 41, y: 62), "a point to the screen")
    check(placed.convert(CGPoint(x: 41, y: 62), from: nil) == CGPoint(x: 1, y: 2), "a point from the screen")
    check(placed.convert(CGPoint(x: 0, y: 0), to: win) == CGPoint(x: 40, y: 60), "a point to another window")
    check(placed.convert(CGRect(x: 0, y: 0, width: 5, height: 5), to: win) == CGRect(x: 40, y: 60, width: 5, height: 5), "a rect to another window")
    check(placed.convert(CGRect(x: 40, y: 60, width: 5, height: 5), from: win) == CGRect(x: 0, y: 0, width: 5, height: 5), "a rect from another window")
    let sub = UIView(frame: CGRect(x: 10, y: 10, width: 10, height: 10))
    placed.addSubview(sub)
    check(sub.convert(CGPoint(x: 0, y: 0), to: nil) == CGPoint(x: 10, y: 10), "nil is the window's own coordinates, not the screen's")
    let farSub = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
    win.addSubview(farSub)
    check(sub.convert(CGPoint(x: 0, y: 0), to: farSub) == CGPoint(x: 50, y: 70), "views of two windows convert through the windows")

    // First responders: one for each window, handed over within it, resigned when the view leaves.
    let w1 = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100)), w2 = UIWindow(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    let r1 = Recorder(frame: .zero), r2 = Recorder(frame: .zero), r3 = Recorder(frame: .zero), loose = Recorder(frame: .zero)
    [r1, r2, r3, loose].forEach { $0.accepts = true }
    w1.addSubview(r1); w1.addSubview(r2); w2.addSubview(r3)
    check(!loose.becomeFirstResponder() && !loose.isFirstResponder, "a view outside any window can't be first responder")
    check(r1.becomeFirstResponder() && r1.isFirstResponder, "a view in a window can")
    check(r3.becomeFirstResponder() && r1.isFirstResponder && r3.isFirstResponder, "each window has its own first responder")
    check(r2.becomeFirstResponder() && r2.isFirstResponder && !r1.isFirstResponder && r3.isFirstResponder, "becoming first responder takes it from the window's previous one")
    r2.removeFromSuperview()
    check(!r2.isFirstResponder, "a view that leaves its window resigns")
    w1.addSubview(r1)
    check(r1.isFirstResponder == false, "the old first responder stays resigned")
    let holder = UIView(frame: .zero), nestedR = Recorder(frame: .zero)
    nestedR.accepts = true
    holder.addSubview(nestedR); w1.addSubview(holder)
    check(nestedR.becomeFirstResponder(), "a nested view becomes first responder")
    holder.removeFromSuperview()
    check(!nestedR.isFirstResponder, "a view below the removed one resigns")
    w2.addSubview(nestedR)
    check(nestedR.becomeFirstResponder() && !r3.isFirstResponder && nestedR.isFirstResponder, "moved to another window, it takes that window's first responder")
    check(r3.isFirstResponder == false, "the previous one in that window resigned")
}
