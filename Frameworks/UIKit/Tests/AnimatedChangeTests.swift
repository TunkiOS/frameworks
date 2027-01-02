import UIKit
import Foundation

// What the animations of a view's layer go between, and what its views have while an animator stands still. Every value was recorded
// with UIKit on Mac Catalyst 27.0.

private func number(_ value: Double) -> String {
    let text = String(format: "%g", (value * 1000).rounded() / 1000)
    return text == "-0" ? "0" : text
}

/// The numbers of a value, the moving ones of a transform.
private func text(_ value: Any?) -> String {
    guard let value else { return "-" }
    if let one = value as? NSNumber { return number(one.doubleValue) }
    guard let value = value as? NSValue else { return "color" }
    let type = String(cString: value.objCType)
    if type.hasPrefix("{CATransform3D") {
        let t = value.caTransform3DValue
        return [t.m11, t.m12, t.m21, t.m22, t.m41, t.m42].map { number($0) }.joined(separator: ",")
    }
    var pair: [Double] = [0, 0]
    value.getValue(&pair, size: 16)
    return pair.map(number).joined(separator: ",")
}

/// Each animation of a view's layer by key: its path where that is another, what it goes between, and its length.
@MainActor private func animations(_ view: UIView) -> String {
    (view.layer.animationKeys() ?? []).sorted().map { key in
        guard let made = view.layer.animation(forKey: key) as? CABasicAnimation else { return key }
        var parts = [key]
        if let path = made.keyPath, path != key { parts.append("of \(path)") }
        parts.append("\(text(made.fromValue)) to \(text(made.toValue))\(made.isAdditive ? " added" : "") in \(number(made.duration))")
        if let spring = made as? CASpringAnimation { parts.append("spring \(number(spring.stiffness)) \(number(spring.damping)) \(number(spring.initialVelocity))") }
        return parts.joined(separator: " ")
    }.joined(separator: "; ")
}

private func expect(_ name: String, _ got: String, _ wanted: String) { check(got == wanted, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)") }

@MainActor func runAnimatedChangeTests() {
    let wasEnabled = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(true)
    defer { UIView.setAnimationsEnabled(wasEnabled) }
    func view() -> UIView { UIView(frame: CGRect(x: 10, y: 10, width: 50, height: 40)) }
    func trial(_ name: String, _ wanted: String, _ change: (UIView) -> Void) {
        let view = view()
        UIView.animate(withDuration: 0.5) { change(view) }
        expect(name, animations(view), wanted)
    }
    trial("a place", "position -55,0 to 0,0 added in 0.5") { $0.center.x = 90 }
    trial("bounds", "bounds.origin -5,-6 to 0,0 added in 0.5; bounds.size -20,-40 to 0,0 added in 0.5") { $0.bounds = CGRect(x: 5, y: 6, width: 70, height: 80) }
    trial("a frame", "bounds.size -20,-40 to 0,0 added in 0.5; position -20,-30 to 0,0 added in 0.5") { $0.frame = CGRect(x: 20, y: 20, width: 70, height: 80) }
    trial("a scroll", "bounds.origin 0,-9 to 0,0 added in 0.5; bounds.size 0,0 to 0,0 added in 0.5") { $0.bounds.origin.y = 9 }
    trial("a frame set twice", "position -40,0 to 0,0 added in 0.5; position-2 of position -40,0 to 0,0 added in 0.5") { $0.frame.origin.x = 50; $0.frame.origin.x = 90 }
    trial("opacity set twice", "opacity 0.5 to - in 0.5") { $0.alpha = 0.5; $0.alpha = 0.2 }
    trial("opacity from what is shown", "opacity 1 to - in 0.5") { view in UIView.animate(withDuration: 0.5, delay: 0, options: .beginFromCurrentState) { view.alpha = 0.5 } }
    trial("what stays the same", "") { $0.alpha = 1; $0.center = $0.center; $0.bounds = $0.bounds; $0.transform = .identity }
    trial("a transform", "transform 0.5,0,0,0.25,-5,0 to 1,0,0,1,0,0 added in 0.5") { $0.transform = CGAffineTransform(a: 2, b: 0, c: 0, d: 4, tx: 10, ty: 0) }
    trial("a scale to nothing", "transform 0,0,0,0,0,0 to 0,0,0,0,0,0 added in 0.5") { $0.transform = CGAffineTransform(scaleX: 0, y: 0) }
    trial("half a turn", "transform -1,0,0,-1,0,0 to 1,0,0,1,0,0 added in 0.5") { $0.transform = CGAffineTransform(rotationAngle: .pi) }
    trial("rounder corners", "cornerRadius -8 to 0 added in 0.5") { $0.layer.cornerRadius = 8 }
    trial("a border", "borderWidth 0 to - in 0.5") { $0.layer.borderWidth = 3 }
    trial("a part of the contents", "contentsRect.size 0.5,0 to 0,0 added in 0.5") { $0.layer.contentsRect = CGRect(x: 0, y: 0, width: 0.5, height: 1) }
    let turned = view()
    turned.transform = CGAffineTransform(rotationAngle: 1)
    UIView.animate(withDuration: 0.5) { turned.transform = CGAffineTransform(translationX: 10, y: 0) }
    expect("another transform", animations(turned), "transform 0.54,0.841,-0.841,0.54,-5.403,-8.415 to 1,0,0,1,0,0 added in 0.5")
    let again = view()
    UIView.animate(withDuration: 1) { again.center.x = 135; again.bounds.size.width = 70 }
    UIView.animate(withDuration: 0.5) { again.center.x = 35; again.bounds.size.width = 50 }
    expect("a change of a change", animations(again), "bounds.size -20,0 to 0,0 added in 1; bounds.size-2 of bounds.size 20,0 to 0,0 added in 0.5; position -100,0 to 0,0 added in 1; position-2 of position 100,0 to 0,0 added in 0.5")
    let quick = view()
    UIView.animate(withDuration: 0) { quick.alpha = 0.2; quick.center.x = 99 }
    expect("one of no time", animations(quick), "opacity 1 to - in 0.001; position -64,0 to 0,0 added in 0.001")
    let sprung = view()
    UIView.animate(withDuration: 0.5, delay: 0, options: .curveLinear) {
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 1) { sprung.center.x = 80 }
    }
    expect("a spring inside another block", animations(sprung), "position -45,0 to 0,0 added in 0.5 spring 1769.46 42.065 1")
    check(sprung.layer.animation(forKey: "position")?.timingFunction == CAMediaTimingFunction(name: .linear), "QUIRK: with the linear curve")
}

/// The views of an animator that is paused have their final values, and show where it is.
@MainActor func runPausedAnimatorTests() {
    let wasEnabled = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(true)
    defer { UIView.setAnimationsEnabled(wasEnabled) }
    func box() -> UIView { UIView(frame: CGRect(x: 10, y: 10, width: 50, height: 50)) }
    func state(_ animator: UIViewPropertyAnimator, _ view: UIView) -> String {
        "\(animator.state.rawValue) \(animator.isReversed) \(number(Double(animator.fractionComplete))) has \(number(Double(view.center.x))) \(number(Double(view.alpha))) \(number(Double(view.bounds.width)))"
    }
    /// What the layer shows; the system's has this only in a window.
    func shown(_ view: UIView) -> String {
        guard let layer = view.layer.presentation() else { return "nothing" }
        return "\(number(Double(layer.position.x))) \(number(Double(layer.opacity))) \(number(Double(layer.bounds.width)))"
    }
    let moved = box()
    let animator = UIViewPropertyAnimator(duration: 1, curve: .easeIn) { moved.center.x = 135; moved.alpha = 0; moved.frame.size.width = 100 }
    var ended: UIViewAnimatingPosition?
    animator.addCompletion { ended = $0 }
    check(state(animator, moved) == "0 false 0 has 35 1 50", "before the start: \(state(animator, moved))")
    animator.fractionComplete = 0.5
    check(state(animator, moved) == "1 false 0.5 has 160 0 100", "QUIRK: half way, the views have their final values: \(state(animator, moved))")
    check(shown(moved) == "97.5 0.5 75", "and show half of it: \(shown(moved))")
    animator.fractionComplete = 0.25
    check(shown(moved) == "66.25 0.75 62.5", "a quarter: \(shown(moved))")
    animator.isReversed = true
    check(state(animator, moved) == "1 true 0.75 has 160 0 100", "QUIRK: reversed, the rest is what is done: \(state(animator, moved))")
    check(shown(moved) == "66.25 0.75 62.5", "and the same is shown: \(shown(moved))")
    animator.isReversed = false
    animator.stopAnimation(false)
    check(state(animator, moved) == "2 false 0.25 has 66.25 0.75 62.5", "QUIRK: stopped, the views have what they showed: \(state(animator, moved))")
    check(moved.layer.animationKeys()?.isEmpty != false, "and no animations")
    animator.finishAnimation(at: .start)
    check(ended == .start && state(animator, moved) == "0 false 0 has 35 1 50", "back at the start: \(state(animator, moved))")

    // At its end, and with what is added and set while it stands still.
    let other = box()
    let second = UIViewPropertyAnimator(duration: 1, curve: .linear) { other.center.x = 135 }
    second.fractionComplete = 0.5
    second.addAnimations { other.alpha = 0 }
    check(state(second, other) == "1 false 0.5 has 135 0 50" && shown(other) == "85 0.5 50", "QUIRK: what is added is as far: \(shown(other))")
    second.fractionComplete = 0.75
    other.center.x = 235
    check(shown(other) == "210 0.25 50", "QUIRK: a place set meanwhile moves all the way there: \(shown(other))")
    second.stopAnimation(true)
    check(state(second, other) == "0 false 0 has 210 0.25 50", "stopped there: \(state(second, other))")
    let third = box()
    third.backgroundColor = .red
    let last = UIViewPropertyAnimator(duration: 1, curve: .linear) { third.backgroundColor = .blue; third.transform = CGAffineTransform(rotationAngle: 1) }
    last.fractionComplete = 0.5
    let layer = third.layer.presentation() ?? third.layer
    check(third.backgroundColor == .blue && abs(layer.affineTransform().a - 0.878) < 0.001 && abs(layer.affineTransform().b - 0.479) < 0.001,
          "a turn is shown half way round: \(layer.affineTransform())")
    last.stopAnimation(false)
    check(abs(third.transform.a - 0.878) < 0.001 && third.backgroundColor != .blue, "kept when it is stopped: \(third.transform)")
    last.finishAnimation(at: .end)
    check(third.backgroundColor == .blue && abs(third.transform.a - cos(1)) < 1e-9, "and the end when it finishes there")
}
