import Foundation
import UIKit

// Hover and scroll events and pencil values. A program cannot make these events on the system, so what is
// checked is the documented behaviour, except where a check's comment says it was observed.

@MainActor
func runEventDeliveryTests() {
    runHoverDeliveryTests()
    runScrollDeliveryTests()
    runPencilTests()
}

@MainActor
private func eventWindow() -> UIWindow {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    window.windowLevel = .alert
    window.makeKeyAndVisible()
    return window
}

/// The states a recognizer reported.
final class StateLog: NSObject {
    var states: [UIGestureRecognizer.State] = []
    @objc func fire(_ recognizer: UIGestureRecognizer) { states.append(recognizer.state) }
}

/// A recognizer's states and where it was at each.
private final class PlaceLog: NSObject {
    var entries: [String] = []
    @objc func fire(_ recognizer: UIGestureRecognizer) {
        let point = recognizer.location(in: recognizer.view)
        entries.append("\(recognizer.state.rawValue) \(Int(point.x)),\(Int(point.y))")
    }
}

@MainActor
private func runHoverDeliveryTests() {
    let window = eventWindow()
    let outer = UIView(frame: CGRect(x: 50, y: 50, width: 200, height: 200)), inner = UIView(frame: CGRect(x: 100, y: 0, width: 50, height: 50))
    window.addSubview(outer)
    outer.addSubview(inner)
    let log = PlaceLog(), innerLog = PlaceLog()
    let hover = UIHoverGestureRecognizer(target: log, action: #selector(PlaceLog.fire(_:)))
    let innerHover = UIHoverGestureRecognizer(target: innerLog, action: #selector(PlaceLog.fire(_:)))
    outer.addGestureRecognizer(hover)
    inner.addGestureRecognizer(innerHover)
    // Observed on Mac Catalyst 27.0.
    check(!hover.requiresExclusiveTouchType && UIPanGestureRecognizer().requiresExclusiveTouchType, "only a hover recognizer takes mixed touch types at first")

    let touch = UITouch._compatTouch(with: .regionEntered, windowLocation: CGPoint(x: 10, y: 10), timestamp: 1, tapCount: 0)
    touch._compatSetType(.indirectPointer)
    var time = 1.0
    func move(_ x: CGFloat, _ y: CGFloat, _ phase: UITouch.Phase = .regionMoved, distance: CGFloat = 0) {
        time += 0.1
        touch._compatUpdate(with: phase, windowLocation: CGPoint(x: x, y: y), timestamp: time)
        let event = UIEvent._compatHover(with: touch, distance: distance)
        event._compatSetModifierFlags(.shift, buttonMask: [])
        check(event.type == .hover && event.allTouches == [touch], "a hover event has the pointer's touch")
        UIApplication.shared.sendEvent(event)
    }
    move(10, 10)
    check(log.entries.isEmpty, "a pointer elsewhere is not over the view")
    move(60, 60)
    check(hover.modifierFlags == .shift, "the recognizer has the event's modifier keys")
    move(160, 60)
    move(260, 60)
    check(log.entries == ["1 10,10", "2 110,10", "3 110,10"], "the pointer comes, moves and leaves, last seen inside: \(log.entries)")
    check(innerLog.entries == ["1 10,10", "3 10,10"], "the view inside has it over it for its part: \(innerLog.entries)")
    log.entries = []
    move(60, 60)
    move(0, 0, .regionExited)
    check(log.entries.count == 2 && hover.state == .possible, "leaving the window ends hovering, and it can begin again: \(log.entries)")

    // Hovering goes on next to a pan, and a pan's touch does not drive it.
    let pan = UIPanGestureRecognizer()
    outer.addGestureRecognizer(pan)
    move(60, 60)
    let finger = Finger(window, 60, 60, at: time)
    finger.move(90, 60, at: time + 0.01)
    check(pan.state == .began && hover.state == .began, "a pan does not stop hovering: \(pan.state.rawValue) \(hover.state.rawValue)")
    move(70, 60)
    check(pan.state == .began && hover.state == .changed, "nor does hovering stop the pan")
    finger.up(at: time + 0.05)
    move(0, 0, .regionExited)

    touch._compatSetType(.pencil)
    touch._compatSetForce(0, maximumPossibleForce: 4, altitudeAngle: 1, azimuthAngle: .pi / 2, rollAngle: 0.5)
    move(60, 60, .regionEntered, distance: 0.25)
    check(hover.zOffset == 0.25 && hover.altitudeAngle == 1 && hover.rollAngle == 0.5 && abs(hover.azimuthAngle(in: outer) - .pi / 2) < 1e-6,
          "a pencil hovers with its height and angles")
    move(0, 0, .regionExited)
    hover.allowedTouchTypes = [3]
    move(60, 60, .regionEntered)
    check(hover.state == .possible, "a recognizer for pointers does not follow a pencil")
    window.isHidden = true
}

@MainActor
private func runScrollDeliveryTests() {
    let window = eventWindow()
    let view = UIView(frame: CGRect(x: 0, y: 0, width: 300, height: 100))
    window.addSubview(view)
    let sink = StateLog()
    let pan = UIPanGestureRecognizer(target: sink, action: #selector(StateLog.fire(_:)))
    view.addGestureRecognizer(pan)
    func send(y: CGFloat = 50, _ dx: CGFloat, _ dy: CGFloat, discrete: Bool = false, _ phase: UITouch.Phase = .moved, at time: TimeInterval) {
        let event = UIEvent._compatScroll(withWindowLocation: CGPoint(x: 20, y: y), delta: CGPoint(x: dx, y: dy), discrete: discrete, phase: phase, timestamp: time)
        check(event.type == .scroll && event.allTouches == nil, "a scroll event has no touches")
        UIApplication.shared.sendEvent(event)
    }
    send(0, 0, .began, at: 1)
    send(0, 5, at: 1.1)
    send(0, 0, .ended, at: 1.2)
    check(sink.states.isEmpty, "a pan follows no scrolls until told to")
    pan.allowedScrollTypesMask = .continuous
    send(0, 0, .began, at: 2)
    check(sink.states.isEmpty, "a scroll that has not moved is no pan")
    send(0, 5, at: 2.1)
    check(pan.numberOfTouches == 0 && pan.location(in: nil) == CGPoint(x: 20, y: 50), "a scroll is a pan with no touches, at the pointer")
    send(3, 10, at: 2.2)
    check(pan.translation(in: view) == CGPoint(x: 3, y: 15) && abs(pan.velocity(in: view).y - 100) < 1e-6, "the pan moves as the scroll does")
    pan.setTranslation(.zero, in: view)
    send(0, 4, at: 2.3)
    check(pan.translation(in: view) == CGPoint(x: 0, y: 4), "its translation can be set")
    send(0, 0, .ended, at: 2.4)
    check(sink.states == [.began, .changed, .changed, .ended], "it begins, changes and ends: \(sink.states.map(\.rawValue))")
    check(pan.state == .possible, "and can begin again")
    sink.states = []
    send(0, 5, .began, at: 3)
    send(0, 0, .cancelled, at: 3.1)
    check(sink.states == [.began, .cancelled], "a scroll can be cancelled: \(sink.states.map(\.rawValue))")
    sink.states = []
    send(0, 5, discrete: true, at: 4)
    check(sink.states.isEmpty, "a pan for trackpads does not follow a wheel")
    pan.allowedScrollTypesMask = .all
    send(0, 5, discrete: true, at: 5)
    send(0, 5, discrete: true, at: 5.05)
    UIApplication.shared._compatAdvanceTime(to: 5.1)
    check(sink.states == [.began, .changed], "a wheel's steps are one pan: \(sink.states.map(\.rawValue))")
    UIApplication.shared._compatAdvanceTime(to: 5.2)
    check(sink.states.last == .ended, "which ends once the wheel rests: \(sink.states.map(\.rawValue))")

    // A trackpad's scroll stays with the window it began in.
    func sendOutside(_ x: CGFloat, _ dy: CGFloat, _ phase: UITouch.Phase, at time: TimeInterval) {
        UIApplication.shared.sendEvent(UIEvent._compatScroll(withWindowLocation: CGPoint(x: x, y: 50), delta: CGPoint(x: 0, y: dy), discrete: false,
                                                             phase: phase, timestamp: time))
    }
    sink.states = []
    send(0, 5, .began, at: 6)
    sendOutside(9000, 7, .moved, at: 6.1)
    check(sink.states == [.began, .changed] && pan.translation(in: view).y == 12, "a scroll goes on with the pointer outside: \(pan.translation(in: view))")
    sendOutside(9000, 0, .ended, at: 6.2)
    check(sink.states == [.began, .changed, .ended], "and ends there: \(sink.states.map(\.rawValue))")
    let other = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 300))
    other.windowLevel = .alert + 1
    let otherSink = StateLog()
    let otherPan = UIPanGestureRecognizer(target: otherSink, action: #selector(StateLog.fire(_:)))
    otherPan.allowedScrollTypesMask = .all
    other.addGestureRecognizer(otherPan)
    sink.states = []
    send(0, 5, .began, at: 7)
    other.isHidden = false
    send(0, 5, at: 7.1)
    send(0, 0, .ended, at: 7.2)
    check(sink.states == [.began, .changed, .ended] && otherSink.states.isEmpty,
          "a window that comes under the pointer does not take the scroll: \(sink.states.map(\.rawValue)) \(otherSink.states.map(\.rawValue))")
    send(0, 5, .began, at: 7.5)
    send(0, 0, .ended, at: 7.6)
    check(otherSink.states == [.began, .ended] && sink.states.count == 3, "the next scroll is its own: \(otherSink.states.map(\.rawValue))")
    other.isHidden = true

    // A finger landing ends a scroll.
    sink.states = []
    send(0, 5, .began, at: 8)
    check(pan.state == .began, "a scroll is going on")
    let finger = Finger(window, 200, 250, at: 8.1)
    check(sink.states == [.began, .ended], "a finger landing ends it: \(sink.states.map(\.rawValue))")
    finger.up(at: 8.2)

    // Scroll views.
    let outer = UIScrollView(frame: CGRect(x: 0, y: 100, width: 300, height: 200)), inner = UIScrollView(frame: CGRect(x: 0, y: 0, width: 300, height: 100))
    outer.contentSize = CGSize(width: 300, height: 1000)
    inner.contentSize = CGSize(width: 300, height: 1000)
    window.addSubview(outer)
    outer.addSubview(inner)
    // Observed on Mac Catalyst 27.0.
    check(outer.panGestureRecognizer.allowedScrollTypesMask == .all, "a scroll view follows every scroll")
    send(y: 150, 0, -30, discrete: true, at: 10)
    send(y: 150, 0, -30, discrete: true, at: 10.05)
    check(inner.contentOffset.y == 60 && outer.contentOffset.y == 0, "a wheel scrolls the innermost scroll view: \(inner.contentOffset) \(outer.contentOffset)")
    UIApplication.shared._compatAdvanceTime(to: 10.2)
    check(!inner.isDragging && !inner.isDecelerating && inner.contentOffset.y == 60, "which stops with the wheel: \(inner.contentOffset)")
    send(y: 250, 0, 0, .began, at: 11)
    for step in 1...5 { send(y: 250, 0, -20, at: 11 + Double(step) / 60) }
    send(y: 250, 0, 0, .ended, at: 11 + 6.0 / 60)
    check(outer.contentOffset.y >= 100, "a trackpad scrolls the one under the pointer: \(outer.contentOffset)")
    window.isHidden = true
}

/// A view that keeps the touches it is told have better values.
private final class EstimateLog: UIView {
    var updated: [NSNumber?] = []
    override init(frame: CGRect) { super.init(frame: frame) }
    required init?(coder: NSCoder) { fatalError("archives are not read") }
    override func touchesEstimatedPropertiesUpdated(_ touches: Set<UITouch>) { updated += touches.map(\.estimationUpdateIndex) }
}

private final class EstimateRecognizer: UIGestureRecognizer {
    var updates = 0
    override func touchesEstimatedPropertiesUpdated(_ touches: Set<UITouch>) { updates += touches.count }
}

@MainActor
private func runPencilTests() {
    let window = eventWindow()
    let view = EstimateLog(frame: CGRect(x: 100, y: 100, width: 100, height: 100))
    view.transform = CGAffineTransform(rotationAngle: .pi / 2)
    window.addSubview(view)
    let recognizer = EstimateRecognizer()
    view.addGestureRecognizer(recognizer)
    let touch = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 150, y: 150), timestamp: 1, tapCount: 1)
    check(touch.type == .direct && touch.force == 0 && touch.maximumPossibleForce == 0 && touch.azimuthAngle(in: nil) == 0, "a finger has no pencil values")
    touch._compatSetType(.pencil)
    touch._compatSetForce(1.5, maximumPossibleForce: 4, altitudeAngle: 0.7, azimuthAngle: .pi / 2, rollAngle: 0.2)
    touch._compatSetMajorRadius(1, tolerance: 0.5)
    touch._compatSetPreciseWindowLocation(CGPoint(x: 150.25, y: 150.5))
    touch._compatSetEstimatedProperties([.force, .azimuth], expectingUpdates: .force, updateIndex: 7)
    let earlier = UITouch._compatTouch(with: .began, windowLocation: CGPoint(x: 149, y: 150), timestamp: 0.99, tapCount: 1)
    let next = UITouch._compatTouch(with: .moved, windowLocation: CGPoint(x: 152, y: 150), timestamp: 1.01, tapCount: 1)
    let event = UIEvent._compatEvent(withTouches: [touch], timestamp: 1)
    check(event.coalescedTouches(for: touch) == [touch] && event.predictedTouches(for: touch) == [], "a touch without finer samples is its own")
    event._compatSetCoalescedTouches([earlier, touch], predictedTouches: [next], for: touch)
    UIApplication.shared.sendEvent(event)
    check(touch.force == 1.5 && touch.maximumPossibleForce == 4 && touch.altitudeAngle == 0.7 && touch.rollAngle == 0.2, "a pencil has its force and angles")
    check(touch.majorRadius == 1 && touch.majorRadiusTolerance == 0.5, "and the size of its tip")
    check(abs(touch.azimuthAngle(in: nil) - .pi / 2) < 1e-6 && abs(touch.azimuthAngle(in: view)) < 1e-6, "its direction turns with the view: \(touch.azimuthAngle(in: view))")
    check(abs(touch.azimuthUnitVector(in: view).dx - 1) < 1e-6, "and so does the unit vector")
    check(touch.preciseLocation(in: nil) == CGPoint(x: 150.25, y: 150.5) && touch.location(in: nil) == CGPoint(x: 150, y: 150), "the precise location is finer")
    check(event.coalescedTouches(for: touch) == [earlier, touch] && event.predictedTouches(for: touch) == [next], "the event has the samples before and those expected")
    // Observed on Mac Catalyst 27.0.
    check(event.coalescedTouches(for: earlier) == nil && event.predictedTouches(for: earlier) == nil, "a touch that is not the event's has none")
    check(touch.estimatedProperties == [.force, .azimuth] && touch.estimatedPropertiesExpectingUpdates == .force && touch.estimationUpdateIndex == 7, "estimates are marked")

    touch._compatUpdate(with: .moved, windowLocation: CGPoint(x: 151, y: 150), timestamp: 1.02)
    check(touch.preciseLocation(in: nil).x == 151 && touch.precisePreviousLocation(in: nil).x == 150.25, "a move forgets the finer location, and keeps it as the previous one")
    touch._compatSetForce(1.75, maximumPossibleForce: 4, altitudeAngle: 0.7, azimuthAngle: 0, rollAngle: 0.2)
    touch._compatSetEstimatedProperties(.azimuth, expectingUpdates: [], updateIndex: 7)
    UIApplication.shared.sendEvent(UIEvent._compatEstimationUpdate(withTouches: [touch], timestamp: 1.03))
    check(view.updated == [7] && recognizer.updates == 1, "better values are told to the view and its recognizers")
    window.isHidden = true
}
