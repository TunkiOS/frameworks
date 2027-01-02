import UIKit
import QuartzCore

// When the completions of view animations run and whether they hear that the animation finished, what a transition animates, and
// the animations of a property animator that wait. The answers were read on Mac Catalyst 27.0, in a program with a window.
@MainActor func runAnimationEndTests() {
    let (window, host) = makeWindow()
    var log: [String: String] = [:]
    func wait(_ seconds: Double) { RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)) }
    func box() -> UIView {
        let view = UIView(frame: CGRect(x: 10, y: 10, width: 50, height: 50))
        host.addSubview(view)
        return view
    }
    func run(_ view: UIView, _ name: String, _ options: UIView.AnimationOptions = [], _ change: @escaping () -> Void) {
        UIView.animate(withDuration: 0.4, delay: 0, options: options, animations: change, completion: { log[name] = "\($0) \(view.layer.animationKeys()?.sorted() ?? [])" })
    }
    func expect(_ name: String, _ expected: String?) { check(log[name] == expected, "\(name): \(log[name] ?? "nothing") and not \(expected ?? "nothing")") }
    let other = UIView()
    host.addSubview(other)
    let removed = box(), moved = box(), twice = box(), cancelled = box(), hidden = box(), partly = box(), endless = box(), frames = box()
    run(removed, "removed") { removed.center.x = 100 }
    run(moved, "moved to another view") { moved.center.x = 100 }
    run(twice, "replaced") { twice.alpha = 0.5 }
    run(cancelled, "cancelled") { cancelled.center.x = 100; cancelled.alpha = 0 }
    run(hidden, "hidden") { hidden.center.x = 90 }
    run(partly, "one of two taken off") { partly.center.x = 100; partly.alpha = 0.2 }
    run(endless, "repeating", .repeat) { endless.alpha = 0 }
    UIView.animateKeyframes(withDuration: 0.4, delay: 0, options: [], animations: {
        UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.5) { frames.center.x = 90 }
        UIView.addKeyframe(withRelativeStartTime: 0.5, relativeDuration: 0.5) { frames.center.x = 30 }
    }, completion: { log["keyframes"] = "\($0)" })
    wait(0.1)
    check(log.isEmpty, "nothing has ended yet: \(log)")
    removed.removeFromSuperview()
    check(removed.layer.animationKeys() == ["position"], "a view that leaves its window keeps its animations for now")
    other.addSubview(moved)
    run(twice, "the one in its place") { twice.alpha = 1 }
    cancelled.layer.removeAllAnimations()
    check(log["cancelled"] == nil, "a completion is not called at once")
    hidden.isHidden = true
    partly.layer.removeAnimation(forKey: "opacity")
    wait(0.1)
    expect("removed", "false []")
    expect("cancelled", "false []")
    expect("replaced", "false [\"opacity\"]")
    wait(0.35)
    expect("moved to another view", "true []")
    expect("hidden", "true []")
    expect("one of two taken off", "true []")
    expect("keyframes", "true")
    expect("repeating", nil)
    endless.removeFromSuperview()
    wait(0.15)
    expect("repeating", "false []")
    expect("the one in its place", "true []")

    let outside = UIView(), same = box()
    run(outside, "in no window") { outside.alpha = 0 }
    run(same, "without a change") { same.alpha = 1 }
    UIView.setAnimationsEnabled(false)
    run(same, "turned off") { same.alpha = 0 }
    UIView.setAnimationsEnabled(true)
    UIView.animate(withDuration: 0.4, delay: 5, options: [], animations: {}, completion: { log["empty"] = "\($0)" })
    wait(0.05)
    expect("in no window", "false []")
    expect("without a change", "true []")
    expect("turned off", "true []")
    expect("empty", "true")

    // Transitions.
    for (name, options, keys) in [("none", [], "[\"opacity\", \"position\"]"), ("a dissolve", .transitionCrossDissolve, "[\"opacity\", \"position\", \"transition\"]")] as [(String, UIView.AnimationOptions, String)] {
        let view = box(), inner = UIView(frame: CGRect(x: 1, y: 1, width: 5, height: 5))
        view.addSubview(inner)
        UIView.transition(with: view, duration: 0.2, options: options, animations: { view.center.x = 100; view.alpha = 0.5; inner.frame.size.width = 9 }, completion: { log[name] = "\($0)" })
        check("\(view.layer.animationKeys()?.sorted() ?? [])" == keys && inner.layer.animationKeys()?.sorted() == ["bounds.size", "position"], "QUIRK: a transition of \(name) animates \(view.layer.animationKeys() ?? [])")
        check(view.layer.animation(forKey: "opacity")?.duration == 0.2 && (view.layer.animation(forKey: "transition")?.fillMode ?? .both) == .both, "for its time")
        wait(0.3)
        expect(name, "true")
    }

    // A property animator's that wait for a half of its time.
    let late = box(), animator = UIViewPropertyAnimator(duration: 0.4, curve: .linear) { late.center.x = 100 }
    animator.addAnimations({ late.alpha = 0 }, delayFactor: 0.5)
    animator.startAnimation()
    let (whole, part) = (late.layer.animation(forKey: "position"), late.layer.animation(forKey: "opacity"))
    check(whole?.duration == 0.4 && abs((part?.duration ?? 0) - 0.2) < 0.001, "QUIRK: one that waits runs for the rest: \(part?.duration ?? -1)")
    wait(0.1)
    check(late.layer.presentation()?.opacity == 1, "and has not begun before")
    animator.pauseAnimation()
    animator.fractionComplete = 0.75
    wait(0.05)
    check(abs((late.layer.presentation()?.opacity ?? -1) - 0.5) < 0.01, "half way at three quarters: \(late.layer.presentation()?.opacity ?? -1)")
    animator.stopAnimation(true)
    window.isHidden = true
}
