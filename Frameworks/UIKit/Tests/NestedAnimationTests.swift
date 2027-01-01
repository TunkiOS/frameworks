import UIKit

// Animation blocks inside one another, and with animations off. Every value was recorded with the animations of a layer with UIKit on
// Mac Catalyst 27.0.

private func number(_ value: Double) -> String { String(format: "%g", (value * 1000).rounded() / 1000) }
private func expect(_ name: String, _ got: String, _ wanted: String) { check(got == wanted, "QUIRK: \(name) is\n\(got)\nand not\n\(wanted)") }

/// The kind of the animation of a view's place, its length, its repeating and its curve, a spring's left out.
@MainActor private func moved(_ view: UIView) -> String {
    guard let animation = view.layer.animation(forKey: "position") else { return "none" }
    var parts = [animation is CASpringAnimation ? "spring" : animation is CAKeyframeAnimation ? "keyframes" : "basic", number(animation.duration)]
    if animation.repeatCount != 0 { parts.append("times \(animation.repeatCount > 1e6 ? -1 : Int(animation.repeatCount))") }
    if animation.autoreverses { parts.append("and back") }
    if !(animation is CASpringAnimation), let curve = animation.timingFunction {
        for index in 1...2 {
            var point: [Float] = [0, 0]
            curve.getControlPoint(at: index, values: &point)
            parts.append("\(number(Double(point[0]))),\(number(Double(point[1])))")
        }
    }
    parts.append(animation.fillMode.rawValue)
    return parts.joined(separator: " ")
}

@MainActor func runNestedAnimationTests() {
    let wasEnabled = UIView.areAnimationsEnabled
    UIView.setAnimationsEnabled(true)
    defer { UIView.setAnimationsEnabled(wasEnabled) }
    func state() -> String { "\(UIView.areAnimationsEnabled) \(number(UIView.inheritedAnimationDuration))" }
    func trial(_ name: String, _ wanted: String, _ body: (UIView, () -> Void) -> Void) {
        let view = UIView(frame: CGRect(x: 0, y: 0, width: 10, height: 10))
        var inside = ""
        body(view) {
            view.center.x += 30
            inside = state()
        }
        expect(name, inside + " | " + moved(view), wanted)
    }
    typealias Options = UIView.AnimationOptions
    for (name, options, alone, within) in [
        ("no options", [], "true 0.05 | basic 0.05 0.42,0 0.58,1 both", "true 0.3 | basic 0.3 0,0 1,1 both"), ("a duration of its own", .overrideInheritedDuration, "true 0.05 | basic 0.05 0.42,0 0.58,1 both", "true 0.05 | basic 0.05 0,0 1,1 both"), ("a curve of its own", [.curveEaseIn, .overrideInheritedCurve], "true 0.05 | basic 0.05 0.42,0 1,1 both", "true 0.3 | basic 0.3 0.42,0 1,1 both"),
        ("a curve it does not say is its own", .curveEaseIn, "true 0.05 | basic 0.05 0.42,0 1,1 both", "true 0.3 | basic 0.3 0,0 1,1 both"), ("options of its own", .overrideInheritedOptions, "true 0.05 | basic 0.05 0.42,0 0.58,1 both", "true 0.3 | basic 0.3 0,0 1,1 both"),
        ("all of its own", [.overrideInheritedDuration, .overrideInheritedCurve, .overrideInheritedOptions], "true 0.05 | basic 0.05 0.42,0 0.58,1 both", "true 0.05 | basic 0.05 0.42,0 0.58,1 both"), ("repeating", .repeat, "true 0.05 | basic 0.05 times -1 0.42,0 0.58,1 both", "true 0.3 | basic 0.3 times -1 0,0 1,1 both"),
    ] as [(String, Options, String, String)] {
        trial("a block with \(name)", alone) { _, move in UIView.animate(withDuration: 0.05, delay: 0, options: options, animations: move) }
        trial("one in another with \(name)", within) { _, move in
            UIView.animate(withDuration: 0.3, delay: 0, options: [.curveLinear, .repeat, .autoreverse], animations: {
                UIView.animate(withDuration: 0.05, delay: 0, options: options, animations: move)
            })
        }
    }
    trial("a spring in a curve", "true 0.3 | spring 0.3 both") { _, move in
        UIView.animate(withDuration: 0.3) { UIView.animate(withDuration: 0.05, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0, options: [], animations: move) }
    }
    trial("a curve in a spring", "true 0.3 | spring 0.3 both") { _, move in
        UIView.animate(withDuration: 0.3, delay: 0, usingSpringWithDamping: 0.5, initialSpringVelocity: 0, options: [], animations: { UIView.animate(withDuration: 0.05, animations: move) })
    }
    trial("a block without a duration in one with", "true 0.3 | basic 0.3 0.42,0 0.58,1 both") { _, move in UIView.animate(withDuration: 0.3) { UIView.animate(withDuration: 0, animations: move) } }
    trial("keyframes", "true 0.4 | keyframes 0.4 0.42,0 0.58,1 both") { _, move in
        UIView.animateKeyframes(withDuration: 0.4, delay: 0, options: [], animations: { UIView.addKeyframe(withRelativeStartTime: 0.5, relativeDuration: 0.25, animations: move) })
    }
    trial("keyframes in a block", "true 0.3 | keyframes 0.3 0,0 1,1 both") { _, move in
        UIView.animate(withDuration: 0.3, delay: 0, options: .curveLinear, animations: {
            UIView.animateKeyframes(withDuration: 0.1, delay: 0, options: [], animations: { UIView.addKeyframe(withRelativeStartTime: 0, relativeDuration: 1, animations: move) })
        })
    }
    trial("a repeated part of a block", "true 0.3 | basic 0.3 times 3 and back 0.42,0 0.58,1 both") { _, move in UIView.animate(withDuration: 0.3) { UIView.modifyAnimations(withRepeatCount: 3, autoreverses: true, animations: move) } }
    trial("a block without animation", "false 0 | none") { _, move in UIView.performWithoutAnimation(move) }
    trial("one in an animation", "false 0 | none") { _, move in UIView.animate(withDuration: 0.3) { UIView.performWithoutAnimation(move) } }
    trial("an animation in one", "false 0 | none") { _, move in UIView.performWithoutAnimation { UIView.animate(withDuration: 0.3, animations: move) } }
    trial("one that turns animations on", "true 0.3 | basic 0.3 0.42,0 0.58,1 both") { _, move in
        UIView.animate(withDuration: 0.3) { UIView.performWithoutAnimation { UIView.setAnimationsEnabled(true); move() } }
    }
    expect("after them", state(), "true 0")
    UIView.setAnimationsEnabled(false)
    UIView.performWithoutAnimation {}
    trial("an animation with them off", "false 0 | none") { _, move in UIView.animate(withDuration: 0.3, animations: move) }
    expect("and after it", state(), "false 0")
    UIView.setAnimationsEnabled(true)
}
