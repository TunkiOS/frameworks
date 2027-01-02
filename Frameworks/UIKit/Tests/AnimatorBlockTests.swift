import UIKit
import QuartzCore

// Animation blocks inside those of a property animator, and animators and views that nobody keeps. Every value was read on Mac
// Catalyst 27.0, in a program with a window.

private func number(_ value: Double) -> String {
    let text = String(format: "%g", (value * 100).rounded() / 100)
    return text == "-0" ? "0" : text
}

/// A view that keeps its animator, as programs' views do.
private final class AnimatedView: UIView { var animator: UIViewPropertyAnimator? }

@MainActor func runAnimatorBlockTests() {
    let wasEnabled = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(true)
    defer { UIView.setAnimationsEnabled(wasEnabled) }
    let (window, host) = makeWindow()
    func wait(_ seconds: Double) { RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)) }
    func box() -> UIView {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
        host.addSubview(view)
        return view
    }
    func keys(_ view: UIView) -> [String] { (view.layer.animationKeys() ?? []).filter { !$0.hasPrefix("UIPacing") }.sorted() }

    // What is shown at five places of a second, from 25 to 125.
    func places(_ name: String, _ expected: String, curve: UIView.AnimationCurve = .linear, duration: Double = 1, _ change: @escaping (UIView) -> Void) {
        let view = box(), animator = UIViewPropertyAnimator(duration: duration, curve: curve) { change(view) }
        animator.fractionComplete = 0
        CATransaction.flush()
        var shown: [String] = []
        for place in [0.1, 0.25, 0.5, 0.75, 0.9] {
            animator.fractionComplete = CGFloat(place)
            CATransaction.flush()
            guard let layer = view.layer.presentation() else { continue }
            shown.append(number(Double(layer.position.x)) + (layer.opacity < 1 ? "/" + number(Double(layer.opacity)) : ""))
        }
        check(shown.joined(separator: " ") == expected, "QUIRK: \(name) in a paused animator shows\n\(shown.joined(separator: " "))\nand not\n\(expected)")
        animator.stopAnimation(true)
        view.removeFromSuperview()
    }
    func move(_ view: UIView, to x: CGFloat = 125) { view.center.x = x }
    typealias Options = UIView.AnimationOptions
    places("a block", "35 50 75 100 115") { view in UIView.animate(withDuration: 0.3) { move(view) } }
    places("a longer block", "35 50 75 100 115") { view in UIView.animate(withDuration: 3) { move(view) } }
    places("a block of an animator that eases in", "35 50 75 100 115", curve: .easeIn) { view in UIView.animate(withDuration: 1) { move(view) } }
    for length in [0.5, 2] {
        places("a block with a duration of its own", "35 50 75 100 115") { view in
            UIView.animate(withDuration: length, delay: 0, options: .overrideInheritedDuration) { move(view) }
        }
    }
    places("a block with a curve of its own", "35 50 75 100 115") { view in
        UIView.animate(withDuration: 1, delay: 0, options: [.overrideInheritedCurve, .curveEaseIn]) { move(view) }
    }
    places("a block that waits", "25 25 25 75 105") { view in UIView.animate(withDuration: 1, delay: 0.5, options: []) { move(view) } }
    places("one that waits in a longer animator", "25 25 58.33 91.67 111.67", duration: 2) { view in UIView.animate(withDuration: 1, delay: 0.5, options: []) { move(view) } }
    places("a block that waits in one that does", "25/0.9 25/0.75 25/0.5 75/0.25 105/0.1") { view in
        view.alpha = 0
        UIView.animate(withDuration: 1, delay: 0.25, options: []) { UIView.animate(withDuration: 1, delay: 0.25, options: []) { move(view) } }
    }
    places("a repeating block", "35 50 75 100 115") { view in UIView.animate(withDuration: 0.5, delay: 0, options: [.repeat, .autoreverse]) { move(view) } }
    places("a spring", "35 50 75 100 115") { view in
        UIView.animate(withDuration: 0.5, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0) { move(view) }
    }
    places("a transition", "35 50 75 100 115") { view in UIView.transition(with: view, duration: 0.3, options: .transitionCrossDissolve, animations: { move(view) }) }
    places("keyframes without any", "35 50 75 100 115") { view in UIView.animateKeyframes(withDuration: 1, delay: 0, options: []) { move(view) } }
    places("a keyframe", "45 75 125 125 125") { view in
        UIView.animateKeyframes(withDuration: 1, delay: 0, options: []) { UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.5) { move(view) } }
    }
    places("a late keyframe", "25 25 25 75 105") { view in
        UIView.animateKeyframes(withDuration: 1, delay: 0, options: []) { UIView.addKeyframe(withRelativeStartTime: 0.5, relativeDuration: 0.5) { move(view) } }
    }
    places("two keyframes", "45 75 125 175 205") { view in
        UIView.animateKeyframes(withDuration: 0.4, delay: 0, options: []) {
            UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.5) { move(view) }
            UIView.addKeyframe(withRelativeStartTime: 0.5, relativeDuration: 0.5) { move(view, to: 225) }
        }
    }
    places("keyframes that wait", "25 25 25 125 125") { view in
        UIView.animateKeyframes(withDuration: 1, delay: 0.5, options: []) { UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.5) { move(view) } }
    }

    // It stands still by the clock, runs back to where it began, and tells the completions of what it holds.
    var log: [String: String] = [:]
    let held = box()
    let back = UIViewPropertyAnimator(duration: 0.3, curve: .linear) {
        UIView.animateKeyframes(withDuration: 1, delay: 0, options: [], animations: {
            UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 0.5) { move(held) }
        }, completion: { log["back"] = "\($0)" })
    }
    back.fractionComplete = 0.25
    wait(0.1)
    check(held.layer.presentation()?.position.x == 75 && held.center.x == 125 && log.isEmpty, "held: \(held.layer.presentation()?.position.x ?? -1)")
    back.isReversed = true
    back.startAnimation()
    wait(0.3)
    check(held.center.x == 25 && keys(held) == [] && log["back"] == "true", "QUIRK: back at the start, finished: \(held.center.x) \(log)")

    // Run from the start, each block has what it asked for.
    func ends(_ name: String, _ inner: String, after early: String? = nil, _ change: @escaping (UIView, @escaping (Bool) -> Void) -> Void) {
        let view = box()
        var told: String?
        let animator = UIViewPropertyAnimator(duration: 0.4, curve: .linear) { change(view) { told = "\($0)" } }
        var outer: UIViewAnimatingPosition?
        animator.addCompletion { outer = $0 }
        animator.startAnimation()
        wait(0.25)
        check(told == early && outer == nil, "QUIRK: after a part, \(name): \(told ?? "nothing")")
        wait(0.3)
        check(told == inner && outer == .end && view.center.x == 125 && keys(view) == [], "QUIRK: at the end, \(name): \(told ?? "nothing") \(keys(view))")
        view.removeFromSuperview()
    }
    ends("a block", "true") { view, done in UIView.animate(withDuration: 0.1, animations: { move(view) }, completion: done) }
    ends("a shorter one", "true", after: "true") { view, done in
        UIView.animate(withDuration: 0.1, delay: 0, options: .overrideInheritedDuration, animations: { move(view) }, completion: done)
    }
    ends("a longer one", "false") { view, done in
        UIView.animate(withDuration: 2, delay: 0, options: .overrideInheritedDuration, animations: { move(view) }, completion: done)
    }
    ends("one that waits too long", "false") { view, done in UIView.animate(withDuration: 0.1, delay: 1, options: [], animations: { move(view) }, completion: done) }
    ends("a repeating one", "false") { view, done in UIView.animate(withDuration: 0.1, delay: 0, options: .repeat, animations: { move(view) }, completion: done) }
    ends("an empty one", "true", after: "true") { view, done in
        move(view)
        UIView.animate(withDuration: 0.1, animations: {}, completion: done)
    }
    let own = box()
    let started = UIViewPropertyAnimator(duration: 1, curve: .easeIn) {
        move(own)
        UIView.animate(withDuration: 0.25, delay: 0.5, options: .overrideInheritedDuration) { own.alpha = 0 }
        UIView.beginAnimations(nil, context: nil)
        UIView.setAnimationDuration(0.3)
        own.layer.cornerRadius = 9
        UIView.commitAnimations()
    }
    started.startAnimation()
    func curve(_ key: String) -> CAMediaTimingFunction? { own.layer.animation(forKey: key)?.timingFunction }
    let lengths = ["position", "opacity", "cornerRadius"].map { number(own.layer.animation(forKey: $0)?.duration ?? -1) }
    check(lengths == ["1", "0.25", "0.3"], "QUIRK: their own durations: \(lengths)")
    check(curve("opacity") === CAMediaTimingFunction(name: .easeIn) && curve("cornerRadius") === CAMediaTimingFunction(name: .easeInEaseOut),
          "QUIRK: the animator's curve, and that of the older API")
    started.stopAnimation(true)
    for (position, expected) in [(UIViewAnimatingPosition.end, "true"), (.start, "false"), (.current, "false")] {
        let view = box()
        let animator = UIViewPropertyAnimator(duration: 1, curve: .linear) { UIView.animate(withDuration: 1, animations: { move(view) }, completion: { log["stopped"] = "\($0)" }) }
        animator.startAnimation()
        animator.stopAnimation(false)
        log["stopped"] = nil
        wait(0.05)
        check(log["stopped"] == nil, "a stopped one tells nothing yet")
        animator.finishAnimation(at: position)
        wait(0.05)
        check(log["stopped"] == expected, "QUIRK: finished at \(position.rawValue): \(log["stopped"] ?? "nothing")")
    }

    // Animators nobody keeps run to their end.
    func drops(_ name: String, x: CGFloat = 125, _ start: (UIView) -> Void) {
        let view = box()
        autoreleasepool { start(view) }
        check(!keys(view).isEmpty, "\(name) runs")
        wait(0.45)
        check(log[name] == (x == 125 ? "0" : "1") && keys(view) == [] && view.center.x == x, "\(name) ends: \(log[name] ?? "nothing") \(keys(view)) \(view.center.x)")
        view.removeFromSuperview()
    }
    drops("an animator nobody keeps") { view in
        let animator = UIViewPropertyAnimator(duration: 0.2, curve: .linear) { move(view) }
        animator.addCompletion { log["an animator nobody keeps"] = "\($0.rawValue)" }
        animator.startAnimation()
    }
    drops("one that is thrown away") { view in
        _ = UIViewPropertyAnimator.runningPropertyAnimator(withDuration: 0.2, delay: 0, options: [], animations: { move(view) },
                                                           completion: { log["one that is thrown away"] = "\($0.rawValue)" })
    }
    drops("one that waits") { view in
        let animator = UIViewPropertyAnimator(duration: 0.2, curve: .linear) { move(view) }
        animator.addCompletion { log["one that waits"] = "\($0.rawValue)" }
        animator.startAnimation(afterDelay: 0.1)
    }
    drops("a reversed one", x: 25) { view in
        let animator = UIViewPropertyAnimator(duration: 0.2, curve: .linear) { move(view) }
        animator.addCompletion { log["a reversed one"] = "\($0.rawValue)" }
        animator.fractionComplete = 0.5
        animator.isReversed = true
        animator.startAnimation()
    }

    // A view that keeps its animator is let go of with it.
    func freed(_ name: String, _ use: (UIViewPropertyAnimator) -> Void) {
        weak var gone: UIView?
        autoreleasepool {
            let view = AnimatedView(frame: CGRect(x: 0, y: 0, width: 50, height: 50))
            host.addSubview(view)
            gone = view
            let animator = UIViewPropertyAnimator(duration: 0.2, curve: .linear) { [weak view] in
                view?.center.x = 125
                view?.bounds.size.width = 70
                view?.backgroundColor = .red
            }
            view.animator = animator
            use(animator)
            view.removeFromSuperview()
        }
        wait(0.3)
        check(gone == nil, "a view is let go of after its animator \(name)")
    }
    freed("was stopped") { $0.startAnimation(); wait(0.05); $0.stopAnimation(true) }
    freed("was scrubbed and stopped") { $0.fractionComplete = 0.5; $0.stopAnimation(true) }
    freed("was stopped and finished") { $0.startAnimation(); $0.stopAnimation(false); $0.finishAnimation(at: .end) }
    freed("ran") { $0.startAnimation() }
    window.isHidden = true
}
