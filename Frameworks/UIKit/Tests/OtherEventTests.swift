import Foundation
import UIKit

// Shakes, remote control buttons and a trackpad's pinch and turn. A program cannot make these events on the system,
// so what is checked follows Apple's documentation.

private final class MotionView: UIView {
    var log: [String] = []
    var passesOn = true
    let manager = UndoManager()
    override var canBecomeFirstResponder: Bool { true }
    override var undoManager: UndoManager? { manager }
    override func motionBegan(_ motion: UIEvent.EventSubtype, with event: UIEvent?) { note("began", motion, event); super.motionBegan(motion, with: event) }
    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) {
        note("ended", motion, event)
        if passesOn { super.motionEnded(motion, with: event) }
    }
    override func motionCancelled(_ motion: UIEvent.EventSubtype, with event: UIEvent?) { note("cancelled", motion, event) }
    override func remoteControlReceived(with event: UIEvent?) { log.append("remote \(event?.subtype.rawValue ?? -1) \(event?.type == .remoteControl)") }
    private func note(_ what: String, _ motion: UIEvent.EventSubtype, _ event: UIEvent?) {
        log.append("\(what) \(motion == .motionShake) \(event?.type == .motion) \(event?.subtype == motion)")
    }
}

private final class MotionController: UIViewController {
    var ended = 0
    override func motionEnded(_ motion: UIEvent.EventSubtype, with event: UIEvent?) { ended += 1; super.motionEnded(motion, with: event) }
}

private final class TransformLog: NSObject {
    var scales: [CGFloat] = [], states: [UIGestureRecognizer.State] = [], angles: [CGFloat] = []
    @objc func pinched(_ pinch: UIPinchGestureRecognizer) { scales.append(pinch.scale); states.append(pinch.state) }
    @objc func turned(_ turn: UIRotationGestureRecognizer) { angles.append(turn.rotation) }
}

@MainActor func runOtherEventTests() {
    let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 300, height: 400))
    window.windowLevel = .alert
    let controller = MotionController()
    window.rootViewController = controller
    window.makeKeyAndVisible()
    window.layoutIfNeeded()
    defer { window.isHidden = true }
    let view = MotionView(frame: CGRect(x: 0, y: 0, width: 100, height: 100))
    controller.view.addSubview(view)
    check(view.becomeFirstResponder(), "a view to shake")
    var time: TimeInterval = 90_000
    func shake(_ phases: UITouch.Phase...) {
        for phase in phases { time += 0.2; UIApplication.shared.sendEvent(UIEvent._compatMotionEvent(with: .motionShake, phase: phase, timestamp: time)) }
    }
    shake(.began, .ended)
    check(view.log == ["began true true true", "ended true true true"] && controller.ended == 1, "a shake goes to the first responder and up: \(view.log)")
    check(controller.presentedViewController == nil, "with nothing to undo it does no more")
    view.log = []
    shake(.began, .cancelled)
    check(view.log.last == "cancelled true true true", "a shake can be called off")

    // Shaking to undo.
    let manager = view.manager
    var typed = 1
    func set(_ value: Int) {
        let old = typed
        manager.registerUndo(withTarget: view) { _ in MainActor.assumeIsolated { set(old) } }
        manager.setActionName("Typing")
        typed = value
    }
    manager.groupsByEvent = false
    manager.beginUndoGrouping()
    set(2)
    manager.endUndoGrouping()
    view.passesOn = false
    shake(.began, .ended)
    check(controller.presentedViewController == nil, "a view that handles the shake keeps it")
    view.passesOn = true
    UIApplication.shared.applicationSupportsShakeToEdit = false
    shake(.began, .ended)
    check(controller.presentedViewController == nil, "a program can do without")
    UIApplication.shared.applicationSupportsShakeToEdit = true
    shake(.began, .ended)
    let alert = controller.presentedViewController as? UIAlertController
    check(alert?.title == "Undo Typing" && alert?.actions.map(\.title) == ["Cancel", "Undo"], "else shaking asks to undo: \(String(describing: alert?.actions.map(\.title)))")
    controller.dismiss(animated: false)
    finishChanges(0.7)
    check(controller.presentedViewController == nil, "and it can be dismissed again")

    // Remote control events.
    view.log = []
    func remote() { time += 0.1; UIApplication.shared.sendEvent(UIEvent._compatRemoteControlEvent(with: .remoteControlTogglePlayPause, timestamp: time)) }
    _ = view.becomeFirstResponder()
    remote()
    check(view.log.isEmpty, "a program that did not ask gets no remote control events")
    UIApplication.shared.beginReceivingRemoteControlEvents()
    remote()
    check(view.log == ["remote 103 true"], "else the first responder does: \(view.log)")
    UIApplication.shared.endReceivingRemoteControlEvents()
    remote()
    check(view.log.count == 1, "until it asks no more")

    // A trackpad's pinch and turn.
    let log = TransformLog()
    let pinch = UIPinchGestureRecognizer(target: log, action: #selector(TransformLog.pinched(_:)))
    let turn = UIRotationGestureRecognizer(target: log, action: #selector(TransformLog.turned(_:)))
    view.addGestureRecognizer(pinch)
    view.addGestureRecognizer(turn)
    func transform(_ x: CGFloat, _ scale: CGFloat, _ rotation: CGFloat, _ phase: UITouch.Phase) {
        time += 0.1
        UIApplication.shared.sendEvent(UIEvent._compatTransform(withWindowLocation: CGPoint(x: x, y: 50), scale: scale, rotation: rotation, phase: phase, timestamp: time))
    }
    transform(50, 1, 0, .began)
    check(pinch.state == .possible && log.scales.isEmpty, "a gesture that changed nothing yet is none")
    transform(50, 1.5, 0, .moved)
    check(pinch.state == .began && pinch.location(in: view) == CGPoint(x: 50, y: 50) && pinch.numberOfTouches == 0, "a pinch begins under the pointer, without touches")
    transform(250, 2, 0, .moved)
    check(abs(pinch.scale - 3) < 0.001 && abs(pinch.velocity - 15) < 0.01, "its steps multiply, wherever the pointer is: \(pinch.scale) \(pinch.velocity)")
    pinch.scale = 1
    transform(50, 2, 0, .moved)
    transform(50, 1, 0, .ended)
    check(log.states == [.began, .changed, .changed, .ended] && abs((log.scales.last ?? 0) - 2) < 0.001, "from the scale a program sets: \(log.scales)")
    check(log.angles.isEmpty && turn.state == .possible, "a pinch alone turns nothing")
    transform(50, 1, 0.5, .began)
    transform(50, 1, 0.25, .moved)
    check(abs(turn.rotation - 0.75) < 0.001 && log.scales.count == 4, "a turn adds up: \(turn.rotation)")
    transform(50, 1, 0, .cancelled)
    check(turn.state == .possible && log.angles.count == 3, "and ends when called off")
    transform(250, 2, 0, .began)
    transform(50, 2, 0, .ended)
    check(log.scales.count == 4, "a pinch beside the view is not its")

    // A scroll view that zooms.
    final class Zoomed: NSObject, UIScrollViewDelegate { let content = UIView(frame: CGRect(x: 0, y: 0, width: 100, height: 100)); func viewForZooming(in scrollView: UIScrollView) -> UIView? { content } }
    let zoomed = Zoomed(), scroll = UIScrollView(frame: CGRect(x: 0, y: 200, width: 100, height: 100))
    scroll.addSubview(zoomed.content)
    scroll.delegate = zoomed
    scroll.maximumZoomScale = 4
    controller.view.addSubview(scroll)
    time += 1
    for (scale, phase) in [(2.0, UITouch.Phase.began), (1, .ended)] {
        time += 0.1
        UIApplication.shared.sendEvent(UIEvent._compatTransform(withWindowLocation: CGPoint(x: 50, y: 250), scale: scale, rotation: 0, phase: phase, timestamp: time))
    }
    check(abs(scroll.zoomScale - 2) < 0.001, "a trackpad's pinch zooms a scroll view: \(scroll.zoomScale)")
}
