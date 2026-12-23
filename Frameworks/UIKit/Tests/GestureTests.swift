import Foundation
import UIKit

// Gesture recognizers: the state machine, tap, long press and pan, the delegate, failure
// requirements, and how a window feeds them before the views see the touches.

final class Sink: NSObject {
    var log: [String] = []
    var rawLog: [Int] = []
    @objc func fired(_ recognizer: UIGestureRecognizer) {
        log.append("\(name(recognizer.state))")
        rawLog.append(recognizer.state.rawValue)
    }
    @objc func quiet() { log.append("quiet") }
}

func name(_ state: UIGestureRecognizer.State) -> String {
    switch state {
    case .possible: return "possible"
    case .began: return "began"
    case .changed: return "changed"
    case .ended: return "ended"
    case .cancelled: return "cancelled"
    default: return "failed"
    }
}

final class TouchLog: UIView {
    override init(frame: CGRect) { super.init(frame: frame) }
    override init() { super.init() }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    var log: [String] = []
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) { log.append("began") }
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) { log.append("moved") }
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) { log.append("ended") }
    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) { log.append("cancelled") }
}

/// A finger on a window: sends its phases as events.
final class Finger {
    let window: UIWindow
    let touch: UITouch
    init(_ window: UIWindow, _ x: CGFloat, _ y: CGFloat, at time: TimeInterval) {
        self.window = window
        touch = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: x, y: y), timestamp: time, tapCount: 1)
        window.sendEvent(UIEvent._compatEvent(withTouches: [touch], timestamp: time))
    }
    func move(_ x: CGFloat, _ y: CGFloat, at time: TimeInterval) { send(.moved, x, y, time) }
    func up(at time: TimeInterval) { send(.ended, touch.windowLocation.x, touch.windowLocation.y, time) }
    func cancel(at time: TimeInterval) { send(.cancelled, touch.windowLocation.x, touch.windowLocation.y, time) }
    func send(_ phase: UITouch.Phase, _ x: CGFloat, _ y: CGFloat, _ time: TimeInterval) {
        touch._compatUpdate(with: phase, windowLocation: CGPoint(x: x, y: y), timestamp: time)
        window.sendEvent(UIEvent._compatEvent(withTouches: [touch], timestamp: time))
    }
}

/// A recognizer that follows what a test tells it to, to check the state machine.
final class Scripted: UIGestureRecognizer {
    var resets = 0
    override func reset() { resets += 1 }
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent) { began += 1 }
    var began = 0
}

final class Vetoing: NSObject, UIGestureRecognizerDelegate {
    var begin = true
    var receive = true
    var simultaneous = false
    var asked: [String] = []
    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool { asked.append("begin"); return begin }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool { asked.append("receive"); return receive }
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool { simultaneous }
}

func makeWindow() -> (UIWindow, TouchLog) {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    let view = TouchLog(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.addSubview(view)
    window.makeKeyAndVisible()
    return (window, view)
}

func runGestureTests() {
    runStateMachineTests()
    runTapTests()
    runLongPressTests()
    runPanTests()
    runCoordinationTests()
}

func runStateMachineTests() {
    check(UIGestureRecognizer.State.recognized == .ended, "recognized is ended")
    let sink = Sink()
    let recognizer = Scripted(target: sink, action: #selector(Sink.fired(_:)))
    check(recognizer.state == .possible && recognizer.isEnabled && recognizer.view == nil, "a new recognizer is possible, enabled and unattached")
    check(recognizer.cancelsTouchesInView && !recognizer.delaysTouchesBegan && recognizer.delaysTouchesEnded, "the defaults")
    let (window, view) = makeWindow()
    view.addGestureRecognizer(recognizer)
    check(recognizer.view === view && view.gestureRecognizers?.count == 1, "adding attaches")

    // Steps the machine does not have are ignored.
    recognizer.state = .changed
    recognizer.state = .cancelled
    check(recognizer.state == .possible && sink.log.isEmpty, "from possible, changed and cancelled are not steps")
    // A continuous run.
    recognizer.state = .began
    recognizer.state = .changed
    recognizer.state = .changed
    recognizer.state = .ended
    check(sink.log == ["began", "changed", "changed", "ended"], "a continuous gesture reports each step")
    recognizer.state = .changed
    check(sink.log.count == 4, "nothing follows ended")
    // Hand the machine its touches: it goes back to possible once they are up, and reset is called.
    let finger = Finger(window, 5, 5, at: 1)
    check(recognizer.numberOfTouches == 1, "a touch is tracked")
    finger.up(at: 1.1)
    check(recognizer.state == .possible && recognizer.resets == 1 && recognizer.numberOfTouches == 0, "once the touches are up the recognizer is reset")
    recognizer.state = .began
    recognizer.state = .cancelled
    check(Array(sink.log.suffix(2)) == ["began", "cancelled"], "began can be cancelled")
    // Failing reports nothing.
    let before = sink.log.count
    let failing = Scripted(target: sink, action: #selector(Sink.fired(_:)))
    failing.state = .failed
    check(sink.log.count == before, "failed sends no action")
    // Discrete: possible straight to ended.
    let discrete = Scripted(target: sink, action: #selector(Sink.fired(_:)))
    discrete.state = .ended
    check(sink.log.last == "ended", "possible goes straight to ended")
    // Targets.
    let multi = Scripted(target: sink, action: #selector(Sink.quiet))
    multi.addTarget(sink, action: #selector(Sink.fired(_:)))
    multi.addTarget(sink, action: #selector(Sink.fired(_:)))
    sink.log = []
    multi.state = .ended
    check(sink.log == ["quiet", "ended"], "an action may take nothing; a pair is added once")
    multi.removeTarget(sink, action: #selector(Sink.quiet))
    multi.state = .possible
    let other = Scripted()
    other.addTarget(sink, action: #selector(Sink.fired(_:)))
    other.removeTarget(nil, action: nil)
    other.state = .ended
    check(sink.log == ["quiet", "ended"], "removeTarget with nil removes everything")
    // Moving between views.
    let second = UIView()
    second.addGestureRecognizer(recognizer)
    check(recognizer.view === second && view.gestureRecognizers == nil && second.gestureRecognizers?.count == 1, "a recognizer is on one view at a time")
    second.removeGestureRecognizer(recognizer)
    check(recognizer.view == nil && second.gestureRecognizers == nil, "removing detaches")
    second.gestureRecognizers = [recognizer, failing]
    check(second.gestureRecognizers?.count == 2 && failing.view === second, "setting the list attaches each")
    second.gestureRecognizers = [failing]
    check(recognizer.view == nil && second.gestureRecognizers?.count == 1, "setting the list detaches the others")
    // Name and the touches' recognizers.
    recognizer.name = "mine"
    check(recognizer.name == "mine", "the name reads back")
    view.addGestureRecognizer(recognizer)
    let probe = Finger(window, 5, 5, at: 5)
    check(probe.touch.gestureRecognizers?.count == 1 && probe.touch.gestureRecognizers?[0] === recognizer, "a touch knows its recognizers")
    // Disabling cancels a gesture that began.
    recognizer.state = .began
    sink.log = []
    recognizer.isEnabled = false
    check(sink.log == ["cancelled"] && !recognizer.isEnabled, "disabling cancels a gesture in progress")
    probe.up(at: 6)
    check(recognizer.state == .possible, "and it resets once the touches are over")
    view.removeGestureRecognizer(recognizer)
}

func runTapTests() {
    // One tap.
    let (window, view) = makeWindow()
    let sink = Sink()
    let tap = UITapGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    check(tap.numberOfTapsRequired == 1 && tap.numberOfTouchesRequired == 1, "tap defaults")
    view.addGestureRecognizer(tap)
    var finger = Finger(window, 50, 50, at: 1)
    check(view.log == ["began"] && sink.log.isEmpty && tap.state == .possible, "the view sees the touch begin while the tap waits")
    finger.up(at: 1.1)
    check(sink.log == ["ended"], "lifting completes the tap")
    check(view.log == ["began", "cancelled"], "the view's touch is cancelled when the tap is recognized")
    check(tap.state == .possible, "the tap is possible again")

    // Not cancelling the view's touches.
    view.log = []; sink.log = []
    tap.cancelsTouchesInView = false
    finger = Finger(window, 50, 50, at: 2)
    finger.up(at: 2.1)
    check(sink.log == ["ended"] && view.log == ["began", "ended"], "with cancelsTouchesInView off the view sees the end")
    tap.cancelsTouchesInView = true

    // Moving too far fails it, and the view gets the end.
    view.log = []; sink.log = []
    finger = Finger(window, 50, 50, at: 3)
    finger.move(80, 50, at: 3.05)
    finger.up(at: 3.1)
    check(sink.log.isEmpty && view.log == ["began", "moved", "ended"], "a finger that strays makes no tap")
    // A small movement is fine.
    view.log = []; sink.log = []
    finger = Finger(window, 50, 50, at: 4)
    finger.move(55, 52, at: 4.05)
    finger.up(at: 4.1)
    check(sink.log == ["ended"], "a little movement is still a tap")
    // Cancelled.
    sink.log = []
    finger = Finger(window, 50, 50, at: 5)
    finger.cancel(at: 5.1)
    check(sink.log.isEmpty && tap.state == .possible, "a cancelled touch is no tap")
    // Location.
    var seen = CGPoint.zero
    final class Locator: NSObject {
        var point = CGPoint.zero
        @objc func got(_ recognizer: UIGestureRecognizer) { point = recognizer.location(in: recognizer.view) }
    }
    let locator = Locator()
    tap.addTarget(locator, action: #selector(Locator.got(_:)))
    finger = Finger(window, 70, 80, at: 6)
    finger.up(at: 6.1)
    seen = locator.point
    check(seen == CGPoint(x: 70, y: 80), "the location of the tap in the view")

    // Two taps.
    let (window2, view2) = makeWindow()
    let double = UITapGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    double.numberOfTapsRequired = 2
    view2.addGestureRecognizer(double)
    sink.log = []
    finger = Finger(window2, 50, 50, at: 10)
    finger.up(at: 10.05)
    check(sink.log.isEmpty && double.state == .possible, "one tap is not two")
    finger = Finger(window2, 52, 50, at: 10.2)
    finger.up(at: 10.25)
    check(sink.log == ["ended"], "two taps in quick succession")
    // Too slow, or too far.
    sink.log = []
    finger = Finger(window2, 50, 50, at: 20)
    finger.up(at: 20.05)
    finger = Finger(window2, 50, 50, at: 21)
    finger.up(at: 21.05)
    check(sink.log.isEmpty, "a second tap after the wait is a first one")
    finger = Finger(window2, 50, 50, at: 30)
    finger.up(at: 30.05)
    finger = Finger(window2, 250, 250, at: 30.1)
    finger.up(at: 30.15)
    check(sink.log.isEmpty, "a second tap far away is no second tap")
    // Time passing fails the wait.
    finger = Finger(window2, 50, 50, at: 40)
    finger.up(at: 40.05)
    check(double.state == .possible, "after one tap it waits")
    UIApplication.shared._compatAdvanceTime(to: 41)
    check(double.state == .possible, "waiting too long fails and resets it")

    // Two fingers.
    let (window3, view3) = makeWindow()
    let two = UITapGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    two.numberOfTouchesRequired = 2
    view3.addGestureRecognizer(two)
    sink.log = []
    let a = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 50, y: 50), timestamp: 50, tapCount: 1)
    let b = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 90, y: 50), timestamp: 50, tapCount: 1)
    window3.sendEvent(UIEvent._compatEvent(withTouches: [a, b], timestamp: 50))
    check(two.numberOfTouches == 2, "two fingers tracked")
    a._compatUpdate(with: .ended, windowLocation: a.windowLocation, timestamp: 50.1)
    window3.sendEvent(UIEvent._compatEvent(withTouches: [a], timestamp: 50.1))
    check(sink.log.isEmpty, "not until the last finger is up")
    b._compatUpdate(with: .ended, windowLocation: b.windowLocation, timestamp: 50.12)
    window3.sendEvent(UIEvent._compatEvent(withTouches: [b], timestamp: 50.12))
    check(sink.log == ["ended"], "a two-finger tap")
    finger = Finger(window3, 50, 50, at: 51)
    finger.up(at: 51.1)
    check(sink.log == ["ended"], "one finger is not a two-finger tap")
    check(two.location(ofTouch: 3, in: nil) == .zero, "a touch index out of range")
}

func runLongPressTests() {
    let (window, view) = makeWindow()
    let sink = Sink()
    let press = UILongPressGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    check(press.minimumPressDuration == 0.5 && press.allowableMovement == 10 && press.numberOfTouchesRequired == 1 && press.numberOfTapsRequired == 0, "long press defaults")
    view.addGestureRecognizer(press)
    // Held long enough, by time passing.
    var finger = Finger(window, 100, 100, at: 1)
    UIApplication.shared._compatAdvanceTime(to: 1.3)
    check(sink.log.isEmpty, "not yet")
    UIApplication.shared._compatAdvanceTime(to: 1.6)
    check(sink.log == ["began"], "held long enough, the press begins")
    check(view.log == ["began", "cancelled"], "the view's touch is cancelled when it begins")
    finger.move(102, 101, at: 1.7)
    finger.move(140, 140, at: 1.8)
    check(sink.log == ["began", "changed", "changed"], "moving after the press began changes it, whatever the distance")
    finger.up(at: 1.9)
    check(sink.log.last == "ended" && press.state == .possible, "lifting ends it")

    // Lifted too soon.
    sink.log = []
    finger = Finger(window, 100, 100, at: 5)
    finger.up(at: 5.2)
    check(sink.log.isEmpty && press.state == .possible, "lifted too soon is no press")
    // Moved too soon.
    finger = Finger(window, 100, 100, at: 6)
    finger.move(130, 100, at: 6.1)
    UIApplication.shared._compatAdvanceTime(to: 7)
    finger.up(at: 7.1)
    check(sink.log.isEmpty, "moving more than allowed before the duration fails it")
    // Event timestamps count as time passing.
    finger = Finger(window, 100, 100, at: 10)
    finger.move(101, 100, at: 10.6)
    check(sink.log == ["began", "changed"], "a later event shows the hold was long enough")
    finger.up(at: 10.7)
    // A shorter duration and a larger movement.
    sink.log = []
    press.minimumPressDuration = 0.1
    press.allowableMovement = 50
    finger = Finger(window, 100, 100, at: 20)
    finger.move(130, 100, at: 20.05)
    UIApplication.shared._compatAdvanceTime(to: 20.2)
    check(sink.log == ["began"], "configured duration and movement")
    finger.cancel(at: 20.3)
    check(sink.log.last == "cancelled", "a recognized press is cancelled when its touch is")
    // Two fingers where one is needed.
    sink.log = []
    let a = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 50, y: 50), timestamp: 30, tapCount: 1)
    let b = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 90, y: 50), timestamp: 30, tapCount: 1)
    window.sendEvent(UIEvent._compatEvent(withTouches: [a, b], timestamp: 30))
    UIApplication.shared._compatAdvanceTime(to: 31)
    check(sink.log.isEmpty, "a second finger fails a one-finger press")
}

func runPanTests() {
    let (window, view) = makeWindow()
    let sink = Sink()
    let pan = UIPanGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    check(pan.minimumNumberOfTouches == 1 && pan.maximumNumberOfTouches == UInt(UInt32.max), "pan defaults")
    view.addGestureRecognizer(pan)
    var finger = Finger(window, 100, 100, at: 1)
    finger.move(104, 100, at: 1.1)
    check(sink.log.isEmpty && view.log == ["began", "moved"], "a few points do not begin a pan, and the view sees them")
    finger.move(120, 100, at: 1.2)
    check(sink.log == ["began"] && view.log.last == "cancelled", "enough movement begins it, and cancels the view's touch")
    check(pan.translation(in: nil) == CGPoint(x: 20, y: 0), "the translation counts from where the finger landed")
    finger.move(130, 110, at: 1.3)
    check(sink.log == ["began", "changed"] && pan.translation(in: nil) == CGPoint(x: 30, y: 10), "moving changes it")
    let velocity = pan.velocity(in: nil)
    check(abs(velocity.x - 100) < 0.001 && abs(velocity.y - 100) < 0.001, "velocity is points a second between reports")
    pan.setTranslation(.zero, in: nil)
    check(pan.translation(in: nil) == .zero, "the translation can be reset")
    finger.move(140, 110, at: 1.4)
    check(pan.translation(in: nil) == CGPoint(x: 10, y: 0), "and counts on from there")
    check(pan.location(in: nil) == CGPoint(x: 140, y: 110), "the location of the finger")
    finger.up(at: 1.5)
    check(sink.log.last == "ended" && pan.state == .possible, "lifting ends the pan")

    // In a view with its own space.
    let host = UIView(frame: CGRect(x: 100, y: 50, width: 200, height: 200))
    view.addSubview(host)
    host.transform = CGAffineTransform(scaleX: 2, y: 2)
    sink.log = []
    let recognizer = UIPanGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    host.addGestureRecognizer(recognizer)
    finger = Finger(window, 200, 150, at: 10)
    finger.move(240, 150, at: 10.1)
    check(sink.log == ["began"], "a pan in a transformed view")
    let inHost = recognizer.translation(in: host)
    check(abs(inHost.x - 20) < 0.001, "the translation is in the view's points (scaled by two)")
    finger.up(at: 10.2)
    host.removeFromSuperview()

    // Never began: fails, the view sees the end.
    view.log = []; sink.log = []
    finger = Finger(window, 100, 100, at: 20)
    finger.move(103, 100, at: 20.1)
    finger.up(at: 20.2)
    check(sink.log.isEmpty && view.log == ["began", "moved", "ended"], "a pan that never began fails and the view sees the whole touch")
    // Cancelled while panning.
    finger = Finger(window, 100, 100, at: 30)
    finger.move(150, 100, at: 30.1)
    finger.cancel(at: 30.2)
    check(sink.log == ["began", "cancelled"], "cancelled while panning")
    // Touch counts.
    sink.log = []
    pan.minimumNumberOfTouches = 2
    finger = Finger(window, 100, 100, at: 40)
    finger.move(150, 100, at: 40.1)
    check(sink.log.isEmpty, "one finger is too few for a two-finger pan")
    finger.up(at: 40.2)
    pan.minimumNumberOfTouches = 1
    pan.maximumNumberOfTouches = 1
    let a = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 50, y: 50), timestamp: 50, tapCount: 1)
    let b = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 90, y: 50), timestamp: 50, tapCount: 1)
    window.sendEvent(UIEvent._compatEvent(withTouches: [a, b], timestamp: 50))
    a._compatUpdate(with: .moved, windowLocation: CGPoint(x: 80, y: 50), timestamp: 50.1)
    window.sendEvent(UIEvent._compatEvent(withTouches: [a], timestamp: 50.1))
    check(sink.log.isEmpty, "two fingers are too many for a one-finger pan")
}

func runCoordinationTests() {
    let sink = Sink()
    // Delegate: should begin, should receive touch.
    let (window, view) = makeWindow()
    let tap = UITapGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    let delegate = Vetoing()
    tap.delegate = delegate
    view.addGestureRecognizer(tap)
    delegate.begin = false
    var finger = Finger(window, 10, 10, at: 1)
    finger.up(at: 1.1)
    check(sink.log.isEmpty && delegate.asked == ["receive", "begin"], "shouldBegin can refuse")
    check(view.log == ["began", "ended"], "a refused gesture leaves the touch to the view")
    delegate.begin = true; delegate.receive = false
    view.log = []
    finger = Finger(window, 10, 10, at: 2)
    finger.up(at: 2.1)
    check(sink.log.isEmpty && finger.touch.gestureRecognizers?.isEmpty == true, "shouldReceiveTouch can refuse the touch")
    delegate.receive = true
    finger = Finger(window, 10, 10, at: 3)
    finger.up(at: 3.1)
    check(sink.log == ["ended"], "accepted")
    tap.delegate = nil

    // Recognizers of superviews see the touches of subviews.
    let (outerWindow, outer) = makeWindow()
    let child = TouchLog(frame: CGRect(x: 50, y: 50, width: 100, height: 100))
    outer.addSubview(child)
    let outerTap = UITapGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    outer.addGestureRecognizer(outerTap)
    sink.log = []
    finger = Finger(outerWindow, 60, 60, at: 5)
    check(finger.touch.view === child && finger.touch.gestureRecognizers?.count == 1, "a touch in a subview goes to the superview's recognizer")
    finger.up(at: 5.1)
    check(sink.log == ["ended"] && child.log == ["began", "cancelled"], "the subview's touch is cancelled")

    // Failure requirement: single waits for double.
    let (w2, v2) = makeWindow()
    let single = UITapGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    let double = UITapGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    let doubleSink = Sink()
    double.removeTarget(nil, action: nil)
    double.addTarget(doubleSink, action: #selector(Sink.fired(_:)))
    double.numberOfTapsRequired = 2
    single.require(toFail: double)
    v2.addGestureRecognizer(single)
    v2.addGestureRecognizer(double)
    sink.log = []
    finger = Finger(w2, 50, 50, at: 10)
    finger.up(at: 10.05)
    check(sink.log.isEmpty && single.state == .possible, "the single tap waits for the double tap to fail")
    check(v2.log == ["began"], "and the view's end is held back meanwhile")
    UIApplication.shared._compatAdvanceTime(to: 11)
    check(sink.log == ["ended"] && doubleSink.log.isEmpty, "when the wait is over the single tap is recognized")
    check(v2.log == ["began", "cancelled"], "and then the view's touch is cancelled")
    sink.log = []
    finger = Finger(w2, 50, 50, at: 20)
    finger.up(at: 20.05)
    finger = Finger(w2, 50, 50, at: 20.2)
    finger.up(at: 20.25)
    check(doubleSink.log == ["ended"] && sink.log.isEmpty, "a double tap is recognized, and the single tap fails")

    // Priority: a long press that begins fails the tap; a pan that begins fails the tap.
    let (w3, v3) = makeWindow()
    let tapper = UITapGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    let presser = UILongPressGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    v3.addGestureRecognizer(tapper)
    v3.addGestureRecognizer(presser)
    sink.log = []
    finger = Finger(w3, 50, 50, at: 30)
    UIApplication.shared._compatAdvanceTime(to: 31)
    check(sink.log == ["began"] && tapper.state == .failed, "a recognized long press fails the tap")
    finger.up(at: 31.1)
    check(sink.log == ["began", "ended"] && tapper.state == .possible, "and the tap is possible again afterwards")

    // Simultaneous recognition by delegate: two pans.
    let (w4, v4) = makeWindow()
    let inner = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    v4.addSubview(inner)
    let outerPan = UIPanGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    let innerPan = UIPanGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    v4.addGestureRecognizer(outerPan)
    inner.addGestureRecognizer(innerPan)
    sink.log = []
    finger = Finger(w4, 50, 50, at: 40)
    finger.move(90, 50, at: 40.1)
    check(sink.log == ["began"] && (innerPan.state == .began) != (outerPan.state == .began), "only one of two pans on a chain recognizes")
    finger.up(at: 40.2)
    let simultaneous = Vetoing()
    simultaneous.simultaneous = true
    outerPan.delegate = simultaneous
    sink.log = []
    finger = Finger(w4, 50, 50, at: 50)
    finger.move(90, 50, at: 50.1)
    check(sink.log == ["began", "began"] && innerPan.state == .began && outerPan.state == .began, "a delegate lets both recognize")
    finger.up(at: 50.2)
    outerPan.delegate = nil

    // Delaying the start of the touch.
    let (w5, v5) = makeWindow()
    let delaying = UITapGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    delaying.delaysTouchesBegan = true
    v5.addGestureRecognizer(delaying)
    finger = Finger(w5, 50, 50, at: 60)
    check(v5.log.isEmpty, "the view does not see the start while the recognizer is undecided")
    finger.move(100, 50, at: 60.1)
    check(v5.log == ["began", "moved"] && delaying.state == .failed, "it does once the recognizer fails")
    finger.up(at: 60.2)
    check(v5.log == ["began", "moved", "ended"], "and the rest follows")
    // Delayed start, then recognized: the view never sees it.
    v5.log = []
    finger = Finger(w5, 50, 50, at: 61)
    finger.up(at: 61.1)
    check(v5.log.isEmpty, "a recognized tap with a delayed start is never seen by the view")

    // delaysTouchesEnded off.
    let (w6, v6) = makeWindow()
    let eager = UITapGestureRecognizer(target: sink, action: #selector(Sink.fired(_:)))
    let eagerDouble = UITapGestureRecognizer()
    eagerDouble.numberOfTapsRequired = 2
    eager.cancelsTouchesInView = false
    eager.require(toFail: eagerDouble)
    eager.delaysTouchesEnded = false
    eagerDouble.delaysTouchesEnded = false
    v6.addGestureRecognizer(eager)
    v6.addGestureRecognizer(eagerDouble)
    finger = Finger(w6, 50, 50, at: 70)
    finger.up(at: 70.1)
    check(v6.log == ["began", "ended"], "with delaysTouchesEnded off the view sees the end right away")
    UIApplication.shared._compatAdvanceTime(to: 80)
}
