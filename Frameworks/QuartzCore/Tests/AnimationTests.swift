import CoreGraphics
import Foundation
import QuartzCore

// The animation classes, checked at chosen times. Numbers marked "system"
// were read from Apple's QuartzCore through its public API (macOS 27.0, a
// throwaway program): the defaults, the control points of the named
// curves, and each spring's settling time and perceptual figures.

private func near(_ a: Double, _ b: Double, _ tolerance: Double = 1e-9) -> Bool { abs(a - b) <= tolerance }

private func number(_ value: Any?) -> Double? { (value as? NSNumber)?.doubleValue }

/// The numbers inside a boxed struct of doubles.
private func scalars(_ value: Any?) -> [Double]? {
    guard let value = value as? NSValue else { return nil }
    let count = String(cString: value.objCType).filter { $0 == "d" }.count
    var buffer = [Double](repeating: 0, count: count)
    value.getValue(&buffer, size: count * 8)
    return buffer
}

private func box(_ numbers: [Double], _ type: String) -> NSValue {
    var copy = numbers
    return type.withCString { NSValue(bytes: &copy, objCType: $0) }
}

private func point(_ x: Double, _ y: Double) -> NSValue { box([x, y], "{CGPoint=dd}") }
private func transform(_ entries: [Double]) -> NSValue { box(entries, "{CATransform3D=dddddddddddddddd}") }

private func linear(_ keyPath: String, from: Double, to: Double, duration: Double) -> CABasicAnimation {
    let animation = CABasicAnimation(keyPath: keyPath)
    animation.fromValue = from
    animation.toValue = to
    animation.duration = duration
    return animation
}

private func progress(_ animation: CAAnimation, _ time: Double) -> Double? { animation._compatProgress(atTime: time)?.doubleValue }

private final class Listener: NSObject, CAAnimationDelegate {}

func runAnimationTests() {
    constantsAndDefaults()
    timingFunctions()
    mediaTiming()
    springs()
    basicValues()
    structuredValues()
    keyframes()
    paths()
    groupsAndCopies()
    valueFunctions()
}

private func constantsAndDefaults() {
    check(CAMediaTimingFillMode.forwards.rawValue == "forwards" && CAMediaTimingFillMode.backwards.rawValue == "backwards"
        && CAMediaTimingFillMode.both.rawValue == "both" && CAMediaTimingFillMode.removed.rawValue == "removed", "fill mode names")
    check(CAAnimationCalculationMode.linear.rawValue == "linear" && CAAnimationCalculationMode.discrete.rawValue == "discrete"
        && CAAnimationCalculationMode.paced.rawValue == "paced" && CAAnimationCalculationMode.cubic.rawValue == "cubic"
        && CAAnimationCalculationMode.cubicPaced.rawValue == "cubicPaced", "calculation mode names")
    check(CAAnimationRotationMode.rotateAuto.rawValue == "auto" && CAAnimationRotationMode.rotateAutoReverse.rawValue == "autoReverse",
          "rotation mode names")
    check(CATransitionType.fade.rawValue == "fade" && CATransitionType.moveIn.rawValue == "moveIn" && CATransitionType.push.rawValue == "push"
        && CATransitionType.reveal.rawValue == "reveal", "transition names")
    check(CATransitionSubtype.fromRight.rawValue == "fromRight" && CATransitionSubtype.fromLeft.rawValue == "fromLeft"
        && CATransitionSubtype.fromTop.rawValue == "fromTop" && CATransitionSubtype.fromBottom.rawValue == "fromBottom", "transition side names")
    check(CAValueFunctionName.rotateZ.rawValue == "rotateZ" && CAValueFunctionName.translate.rawValue == "translate"
        && CAValueFunctionName.scaleX.rawValue == "scaleX", "value function names")
    check(CAMediaTimingFunctionName.easeInEaseOut.rawValue == "easeInEaseOut" && CAMediaTimingFunctionName.default.rawValue == "default",
          "timing function names")

    // System: the defaults of a new animation.
    let plain = CAAnimation()
    check(plain.duration == 0 && plain.speed == 1 && plain.beginTime == 0 && plain.timeOffset == 0, "timing defaults")
    check(plain.repeatCount == 0 && plain.repeatDuration == 0 && !plain.autoreverses, "repeat defaults")
    check(plain.fillMode == .removed && plain.isRemovedOnCompletion && plain.timingFunction == nil && plain.delegate == nil, "other defaults")
    check(CAKeyframeAnimation().calculationMode == .linear && CAKeyframeAnimation().values == nil, "keyframe defaults")
    let transition = CATransition()
    check(transition.type == .fade && transition.startProgress == 0 && transition.endProgress == 1 && transition.subtype == nil,
          "transition defaults")
    check(CAAnimationGroup().animations == nil, "a group starts empty")
    let spring = CASpringAnimation()
    check(spring.mass == 1 && spring.stiffness == 100 && spring.damping == 10 && spring.initialVelocity == 0 && !spring.allowsOverdamping,
          "spring defaults")

    // System: +defaultValueForKey:.
    check(number(CAAnimation.defaultValue(forKey: "speed")) == 1 && CAAnimation.defaultValue(forKey: "fillMode") as? String == "removed",
          "default speed and fill mode")
    check(number(CAAnimation.defaultValue(forKey: "removedOnCompletion")) == 1 && CAAnimation.defaultValue(forKey: "duration") == nil,
          "a zero default is nil")
    check(number(CASpringAnimation.defaultValue(forKey: "stiffness")) == 100 && CAAnimation.defaultValue(forKey: "stiffness") == nil,
          "spring defaults belong to the spring class")

    // System: only a value that differs from its default is archived.
    let changed = CAAnimation()
    changed.duration = 3
    changed.fillMode = .both
    check(changed.shouldArchiveValue(forKey: "duration") && changed.shouldArchiveValue(forKey: "fillMode"), "changed settings archive")
    check(!changed.shouldArchiveValue(forKey: "speed") && !changed.shouldArchiveValue(forKey: "removedOnCompletion")
        && !changed.shouldArchiveValue(forKey: "bogus"), "defaults and unknown keys do not")

    check(type(of: CABasicAnimation.animation()) == CABasicAnimation.self, "+animation makes the class it is sent to")
    check(CAPropertyAnimation(keyPath: "opacity").keyPath == "opacity", "the key path is kept")
    check(CABasicAnimation(keyPath: nil).keyPath == nil, "a nil key path is allowed")
    let flags = CABasicAnimation()
    flags.isAdditive = true
    flags.isCumulative = true
    flags.isRemovedOnCompletion = false
    check(flags.isAdditive && flags.isCumulative && !flags.isRemovedOnCompletion, "flag properties read back")
}

private func timingFunctions() {
    // System: the control points of the named curves.
    let expected: [(CAMediaTimingFunctionName, [Float])] = [
        (.linear, [0, 0, 0, 0, 1, 1, 1, 1]), (.easeIn, [0, 0, 0.42, 0, 1, 1, 1, 1]), (.easeOut, [0, 0, 0, 0, 0.58, 1, 1, 1]),
        (.easeInEaseOut, [0, 0, 0.42, 0, 0.58, 1, 1, 1]), (.default, [0, 0, 0.25, 0.1, 0.25, 1, 1, 1]),
    ]
    for (name, points) in expected {
        let function = CAMediaTimingFunction(name: name)
        var read: [Float] = []
        for index in 0..<4 {
            var pair: [Float] = [-1, -1]
            function.getControlPoint(at: index, values: &pair)
            read += pair
        }
        check(read == points, "control points of \(name.rawValue): \(read)")
    }
    var pair: [Float] = [0, 0]
    CAMediaTimingFunction(controlPoints: 0.1, 0.2, 0.3, 0.4).getControlPoint(at: 2, values: &pair)
    check(pair == [0.3, 0.4], "control points of a custom curve read back")

    // Evaluating: checked against the curve's definition by sampling its parameter.
    let curves: [(Float, Float, Float, Float)] = [(0.42, 0, 0.58, 1), (0.25, 0.1, 0.25, 1), (0, 0, 0.58, 1), (0.9, -0.5, 0.1, 1.5), (0.1, 0.9, 0.9, 0.1)]
    for (x1, y1, x2, y2) in curves {
        let function = CAMediaTimingFunction(controlPoints: x1, y1, x2, y2)
        var worst = 0.0
        for step in 1..<40 {
            let s = Double(step) / 40
            let u = 1 - s
            let x = 3 * u * u * s * Double(x1) + 3 * u * s * s * Double(x2) + s * s * s
            let y = 3 * u * u * s * Double(y1) + 3 * u * s * s * Double(y2) + s * s * s
            worst = max(worst, abs(function._compatValue(atProgress: x) - y))
        }
        check(worst < 1e-6, "the curve (\(x1), \(y1), \(x2), \(y2)) evaluates along its definition, off by \(worst)")
    }
    let linearFunction = CAMediaTimingFunction(name: .linear)
    check(linearFunction._compatValue(atProgress: 0.3) == 0.3, "linear is the identity")
    let ease = CAMediaTimingFunction(name: .easeInEaseOut)
    // The control points are floats, so 0.42 and 0.58 are not quite mirror images.
    check(near(ease._compatValue(atProgress: 0.5), 0.5, 1e-6), "ease in and out is symmetric about the middle")
    check(ease._compatValue(atProgress: 0.25) < 0.25 && ease._compatValue(atProgress: 0.75) > 0.75, "ease in and out starts slow and ends slow")
    check(CAMediaTimingFunction(name: .easeIn)._compatValue(atProgress: 0.5) < 0.5, "ease in lags")
    check(CAMediaTimingFunction(name: .easeOut)._compatValue(atProgress: 0.5) > 0.5, "ease out leads")
    check(ease._compatValue(atProgress: 0) == 0 && ease._compatValue(atProgress: 1) == 1, "the ends map to the ends")
    check(ease._compatValue(atProgress: -1) == 0 && ease._compatValue(atProgress: 2) == 1, "outside 0...1 is held at the ends")
    var last = 0.0
    var rising = true
    for step in 0...100 {
        let value = CAMediaTimingFunction(name: .default)._compatValue(atProgress: Double(step) / 100)
        if value < last { rising = false }
        last = value
    }
    check(rising, "the default curve never falls")
}

private func mediaTiming() {
    // A pass of 2 seconds starting at 1, with no fill.
    let a = CAAnimation()
    a.duration = 2
    a.beginTime = 1
    check(progress(a, 0.5) == nil, "no effect before the begin time")
    check(progress(a, 1) == 0 && progress(a, 2) == 0.5, "progress runs through the pass")
    check(progress(a, 3) == nil && progress(a, 10) == nil, "no effect at and after the end")
    check(a._compatEndTime() == 3, "the end time is begin plus duration")
    a.fillMode = .forwards
    check(progress(a, 0.5) == nil && progress(a, 3) == 1 && progress(a, 10) == 1, "forwards holds the end")
    a.fillMode = .backwards
    check(progress(a, 0.5) == 0 && progress(a, 3) == nil, "backwards holds the start")
    a.fillMode = .both
    check(progress(a, -5) == 0 && progress(a, 30) == 1, "both holds both")

    // Without a duration a quarter second is used.
    let unset = CAAnimation()
    check(unset._compatResolvedDuration() == 0.25 && progress(unset, 0.125) == 0.5, "the default duration is a quarter second")

    // Repeating.
    let r = CAAnimation()
    r.duration = 1
    r.repeatCount = 2
    check(progress(r, 1.5) == 0.5 && progress(r, 2) == nil && r._compatEndTime() == 2, "two passes")
    r.fillMode = .forwards
    check(progress(r, 2) == 1, "held at the end of the last pass")
    r.repeatCount = 2.5
    check(near(progress(r, 2.25)!, 0.25) && r._compatEndTime() == 2.5, "a fractional count")
    check(near(progress(r, 3)!, 0.5), "held part way through the last pass")
    r.repeatCount = .infinity
    check(r._compatEndTime() == .infinity && near(progress(r, 1000.25)!, 0.25), "repeats for ever")
    r.repeatCount = 0
    r.repeatDuration = 3
    r.duration = 2
    check(near(progress(r, 2.5)!, 0.25) && r._compatEndTime() == 3, "a repeat duration ends the repeating")
    r.fillMode = .removed
    check(progress(r, 3) == nil, "no effect past the repeat duration")

    // Reversing.
    let v = CAAnimation()
    v.duration = 1
    v.autoreverses = true
    check(progress(v, 0.5) == 0.5 && progress(v, 1) == 1 && near(progress(v, 1.25)!, 0.75), "the second pass runs backwards")
    check(progress(v, 2) == nil && v._compatEndTime() == 2, "out and back takes two durations")
    v.fillMode = .forwards
    check(progress(v, 2) == 0, "held back at the start")
    v.repeatCount = 1.5
    check(near(progress(v, 3)!, 1), "a reversed animation repeated 1.5 times ends at its far end")

    // Speed and offset.
    let s = CAAnimation()
    s.duration = 4
    s.speed = 2
    check(progress(s, 1) == 0.5 && s._compatEndTime() == 2, "double speed halves the time")
    s.speed = 1
    s.timeOffset = 1
    check(progress(s, 0) == 0.25 && s._compatEndTime() == 3, "an offset starts part way through")
    s.speed = 0
    check(s._compatEndTime() == .infinity, "a stopped animation never ends")
    s.speed = -1
    check(progress(s, 0.5) == 0.125 && s._compatEndTime() == .infinity, "negative speed runs time backwards")

    // Completed passes count for cumulative animations.
    let c = linear("x", from: 0, to: 1, duration: 1)
    c.repeatCount = 3
    c.isCumulative = true
    check(number(c._compatValue(atTime: 2.5, modelValue: nil)) == 2.5, "a cumulative animation adds the passes before it")
}

private func springs() {
    // System: the settling time and perceptual figures of springs.
    let readings: [(mass: Double, stiffness: Double, damping: Double, settle: Double, perceptual: Double, bounce: Double)] = [
        (1, 100, 10, 1.4727003346780927, 0.6283185307179586, 0.5),
        (2, 200, 5, 5.621133033181711, 0.6283185307179586, 0.875),
        (1, 300, 2, 6.9639763305432245, 0.3627598728468436, 0.9422649730810374),
        (1, 100, 20, 1.0, 0.6283185307179586, 0),
        (1, 100, 40, 1.0, 0.6283185307179586, -0.5),
        (1, 1000, 500, 0.3, 0.198691765315922, -0.8735088935932648),
    ]
    for r in readings {
        let spring = CASpringAnimation()
        (spring.mass, spring.stiffness, spring.damping) = (r.mass, r.stiffness, r.damping)
        check(near(spring.settlingDuration, r.settle, 1e-6), "settling time of \(r): \(spring.settlingDuration)")
        check(near(spring.perceptualDuration, r.perceptual, 1e-9) && near(spring.bounce, r.bounce, 1e-9), "perceptual figures of \(r)")
    }
    // A spring pushed past critical damping settles later than the critical one, when it may be overdamped.
    let free = CASpringAnimation()
    free.damping = 40
    let capped = free.settlingDuration
    free.allowsOverdamping = true
    check(capped == 1.0 || near(capped, 1.0, 1e-6), "overdamping is capped at critical damping unless allowed")
    check(free.settlingDuration > capped, "an overdamped spring settles later than a critical one")
    // System: a critical spring's settling with a start velocity.
    for (velocity, settle) in [(0.0, 1.0), (5.0, 0.9), (-5.0, 1.0), (20.0, 0.9)] {
        let spring = CASpringAnimation()
        spring.damping = 20
        spring.initialVelocity = velocity
        check(near(spring.settlingDuration, settle, 1e-6), "a critical spring pushed at \(velocity) settles in \(settle), not \(spring.settlingDuration)")
    }
    let fast = CASpringAnimation()
    fast.initialVelocity = 5
    check(near(fast.settlingDuration, 1.3815510557964275, 1e-9), "an initial velocity shortens the settling")

    // System: springs made from a perceptual duration and a bounce.
    let made = CASpringAnimation(perceptualDuration: 0.5, bounce: 0.3)
    check(near(made.stiffness, 157.91367041742973, 1e-9) && near(made.damping, 17.59291886010284, 1e-9) && made.mass == 1,
          "stiffness and damping from a perceptual duration and bounce")
    check(near(made.settlingDuration, 0.8629552831744205, 1e-6) && near(made.duration, made.settlingDuration, 1e-12) && made.allowsOverdamping,
          "it lasts until it settles, and may be overdamped")
    check(near(CASpringAnimation(perceptualDuration: 0.5, bounce: -0.3).damping, 35.90391604102621, 1e-9), "negative bounce damps harder")
    check(near(CASpringAnimation(perceptualDuration: 0.5, bounce: 0).settlingDuration, 0.8, 1e-6), "no bounce is critical damping")
    check(CASpringAnimation(perceptualDuration: 0.3, bounce: 1).settlingDuration == Double(Float.greatestFiniteMagnitude),
          "a spring with no damping never settles")
    check(CASpringAnimation(perceptualDuration: 0.5, bounce: -1).settlingDuration == 0, "a spring damped without limit is at rest at once")

    // The motion: starts at 0, overshoots when underdamped, ends at 1.
    let bouncy = CASpringAnimation()
    check(bouncy._compatProgress(atElapsedTime: 0) == 0, "starts at the start")
    // The first peak of a spring with damping ratio 0.5 is 1 + exp(-pi * zeta / sqrt(1 - zeta^2)), at pi / damped frequency.
    let peakTime = Double.pi / (10 * (1 - 0.25).squareRoot())
    check(near(bouncy._compatProgress(atElapsedTime: peakTime), 1 + exp(-Double.pi * 0.5 / (0.75).squareRoot()), 1e-9), "the first overshoot")
    check(near(bouncy._compatProgress(atElapsedTime: bouncy.settlingDuration + 0.1), 1, 2e-3), "ends at the end")
    let critical = CASpringAnimation()
    critical.damping = 20
    var monotone = true
    var before = 0.0
    for step in 0...300 {
        let value = critical._compatProgress(atElapsedTime: Double(step) / 100)
        if value < before - 1e-12 || value > 1 + 1e-12 { monotone = false }
        before = value
    }
    check(monotone, "a critically damped spring never overshoots")
    // A start velocity of 1 per second moves the start by that much.
    let pushed = CASpringAnimation()
    pushed.initialVelocity = 3
    check(near(pushed._compatProgress(atElapsedTime: 1e-6) / 1e-6, 3, 1e-3), "the initial velocity is the slope at the start")

    // As an animation: the spring replaces the curve and sets the duration.
    let withSpring = CASpringAnimation(keyPath: "x")
    withSpring.fromValue = 0
    withSpring.toValue = 100
    check(near(withSpring._compatResolvedDuration(), withSpring.settlingDuration), "without a duration a spring lasts until it settles")
    let fraction = peakTime / withSpring.settlingDuration
    let time = fraction * withSpring._compatResolvedDuration()
    check(near(number(withSpring._compatValue(atTime: time, modelValue: nil)) ?? 0, 100 * (1 + exp(-Double.pi * 0.5 / (0.75).squareRoot())), 1e-6),
          "a spring animation overshoots its to value")
}

private func basicValues() {
    let a = linear("opacity", from: 0, to: 10, duration: 2)
    check(number(a._compatValue(atTime: 1, modelValue: nil)) == 5, "halfway between from and to")
    check(number(a._compatValue(atTime: 0, modelValue: nil)) == 0, "from at the start")
    check(a._compatValue(atTime: 2, modelValue: nil) == nil && a._compatValue(atTime: -1, modelValue: nil) == nil, "no value outside the pass")
    a.fillMode = .both
    check(number(a._compatValue(atTime: 5, modelValue: nil)) == 10 && number(a._compatValue(atTime: -5, modelValue: nil)) == 0,
          "filled values outside the pass")

    // Pacing.
    a.timingFunction = CAMediaTimingFunction(name: .easeIn)
    check(number(a._compatValue(atTime: 1, modelValue: nil))! < 5, "the timing function paces the value")
    a.timingFunction = nil

    // Missing ends come from the model, or from a difference.
    let to = CABasicAnimation(keyPath: "x")
    to.toValue = 10
    to.duration = 1
    check(number(to._compatValue(atTime: 0.5, modelValue: 4)) == 7, "from the model's value to a to value")
    check(to._compatValue(atTime: 0.5, modelValue: nil) == nil, "no model value, no from")
    let from = CABasicAnimation(keyPath: "x")
    from.fromValue = 10
    from.duration = 1
    check(number(from._compatValue(atTime: 0.5, modelValue: 20)) == 15, "from a from value to the model's")
    let by = CABasicAnimation(keyPath: "x")
    by.byValue = 10
    by.duration = 1
    check(number(by._compatValue(atTime: 0.5, modelValue: 5)) == 10, "a by value goes from the model's value by that much")
    by.fromValue = 100
    check(number(by._compatValue(atTime: 0.5, modelValue: 5)) == 105, "from and by")
    by.fromValue = nil
    by.toValue = 100
    check(number(by._compatValue(atTime: 0, modelValue: 5)) == 90, "to and by start by before the end")
    let nothing = CABasicAnimation(keyPath: "x")
    nothing.duration = 1
    check(nothing._compatValue(atTime: 0.5, modelValue: 5) == nil, "no values, no value")

    // Additive: the values are changes to the model's value.
    let additive = linear("x", from: 0, to: 10, duration: 2)
    additive.isAdditive = true
    check(number(additive._compatValue(atTime: 1, modelValue: 100)) == 105, "additive adds to the model value")
    let additiveTo = CABasicAnimation(keyPath: "x")
    additiveTo.toValue = 10
    additiveTo.duration = 2
    additiveTo.isAdditive = true
    check(number(additiveTo._compatValue(atTime: 1, modelValue: 100)) == 105, "an additive to value starts from no change")

    // Cumulative values add up and are asked from a key path.
    check(a.keyPath == "opacity", "key path")
    let values = a._compatValues(atTime: 1, modelValues: [:])
    check(values.count == 1 && number(values["opacity"]) == 5, "the values by key path")
    check(CATransition()._compatValues(atTime: 0.1, modelValues: [:]).isEmpty, "a transition gives no values")
}

private func structuredValues() {
    let p = CABasicAnimation(keyPath: "position")
    p.fromValue = point(0, 0)
    p.toValue = point(10, 20)
    p.duration = 1
    check(scalars(p._compatValue(atTime: 0.5, modelValue: nil)) == [5, 10], "points mix in each coordinate")
    let r = CABasicAnimation(keyPath: "bounds")
    r.fromValue = box([0, 0, 100, 100], "{CGRect={CGPoint=dd}{CGSize=dd}}")
    r.toValue = box([10, 20, 200, 300], "{CGRect={CGPoint=dd}{CGSize=dd}}")
    r.duration = 1
    check(scalars(r._compatValue(atTime: 0.5, modelValue: nil)) == [5, 10, 150, 200], "rects mix in each part")
    let back = p._compatValue(atTime: 0.5, modelValue: nil) as? NSValue
    check(back.map { String(cString: $0.objCType) } == "{CGPoint=dd}", "the result is boxed the way the values were")

    // Colors mix in their components.
    let space = CGColorSpace(name: CGColorSpace.sRGB)!
    let red = CGColor(colorSpace: space, components: [1, 0, 0, 1])!
    let blue = CGColor(colorSpace: space, components: [0, 0, 1, 1])!
    let c = CABasicAnimation(keyPath: "backgroundColor")
    c.fromValue = red
    c.toValue = blue
    c.duration = 1
    let mixed = c._compatValue(atTime: 0.25, modelValue: nil)
    check(mixed != nil && CFGetTypeID(mixed as CFTypeRef) == CGColor.typeID, "a color gives a color")
    check((mixed as! CGColor).components.map { $0.map(Double.init) } == [0.75, 0, 0.25, 1], "colors mix in their components")

    // Transforms: a turn and a move mix by parts, so the turn stays a turn.
    func rotation(_ angle: Double, tx: Double = 0) -> NSValue {
        transform([cos(angle), sin(angle), 0, 0, -sin(angle), cos(angle), 0, 0, 0, 0, 1, 0, tx, 0, 0, 1])
    }
    let t = CABasicAnimation(keyPath: "transform")
    t.fromValue = rotation(0)
    t.toValue = rotation(Double.pi / 2, tx: 100)
    t.duration = 1
    let half = scalars(t._compatValue(atTime: 0.5, modelValue: nil))!
    check(near(half[0], cos(Double.pi / 4), 1e-9) && near(half[1], sin(Double.pi / 4), 1e-9) && near(half[12], 50, 1e-9),
          "a transform turns half way and moves half way")
    // Transforms add by applying one after the other.
    let moved = CABasicAnimation(keyPath: "transform")
    moved.fromValue = rotation(0, tx: 10)
    moved.toValue = rotation(0, tx: 10)
    moved.duration = 1
    moved.isAdditive = true
    let sum = scalars(moved._compatValue(atTime: 0.5, modelValue: rotation(0, tx: 5)))!
    check(near(sum[12], 15, 1e-9), "additive transforms combine")

    // Values with no number in them switch at the middle.
    let s = CABasicAnimation(keyPath: "contents")
    s.fromValue = "a"
    s.toValue = "b"
    s.duration = 1
    check(s._compatValue(atTime: 0.25, modelValue: nil) as? String == "a" && s._compatValue(atTime: 0.75, modelValue: nil) as? String == "b",
          "other values switch at the middle")
}

private func keyframes() {
    func frames(_ values: [Double], times: [Double]? = nil, mode: CAAnimationCalculationMode = .linear) -> CAKeyframeAnimation {
        let k = CAKeyframeAnimation(keyPath: "x")
        k.values = values
        k.keyTimes = times?.map { NSNumber(value: $0) }
        k.calculationMode = mode
        k.duration = 4
        return k
    }
    func at(_ k: CAKeyframeAnimation, _ fraction: Double) -> Double? { number(k._compatValue(atTime: fraction * 4, modelValue: nil)) }

    let k = frames([0, 10, 0])
    check(at(k, 0.25) == 5 && at(k, 0.5) == 10 && at(k, 0.75) == 5, "evenly spaced values")
    check(at(frames([7]), 0.5) == 7, "one value holds")
    check(frames([])._compatValue(atTime: 1, modelValue: nil) == nil, "no values, no value")

    let timed = frames([0, 10, 20], times: [0, 0.25, 1])
    check(at(timed, 0.125) == 5 && at(timed, 0.625) == 15, "key times place the values")
    let before = frames([0, 10, 20], times: [0.5, 0.75, 1])
    check(at(before, 0.25) == 0, "before the first key time the first value holds")
    check(at(frames([0, 10, 20], times: [0, 0.5]), 0.75) == 15, "key times that do not match the values are ignored")

    // Each segment has its own pacing.
    let eased = frames([0, 10, 20])
    eased.timingFunctions = [CAMediaTimingFunction(name: .easeIn), CAMediaTimingFunction(name: .linear)]
    check(at(eased, 0.25)! < 5 && at(eased, 0.75) == 15, "a timing function for each stretch")
    let wholeCurve = frames([0, 10])
    wholeCurve.timingFunction = CAMediaTimingFunction(name: .easeOut)
    check(at(wholeCurve, 0.5)! > 5, "the animation's own timing function applies first")

    // Discrete.
    let d = frames([1, 2, 3, 4], mode: .discrete)
    check(at(d, 0) == 1 && at(d, 0.3) == 2 && at(d, 0.55) == 3 && at(d, 0.99) == 4, "discrete values step evenly")
    let stepped = frames([1, 2, 3], times: [0, 0.5, 0.5, 1], mode: .discrete)
    check(at(stepped, 0.2) == 1 && at(stepped, 0.6) == 3, "a stretch with equal ends never shows")
    let keyed = frames([1, 2, 3], times: [0, 0.2, 0.9], mode: .discrete)
    check(at(keyed, 0.1) == 1 && at(keyed, 0.5) == 2 && at(keyed, 0.95) == 3, "discrete values change at their key times")

    // Paced: the same speed all along, wherever the values lie.
    let paced = frames([0, 10, 110], times: [0, 0.9, 1], mode: .paced)
    check(near(at(paced, 0.5)!, 55) && near(at(paced, 1 / 11)!, 10), "paced ignores key times and moves at one speed")

    // Cubic: a smooth curve through the values.
    let cubic = frames([0, 0, 10, 10], mode: .cubic)
    check(near(at(cubic, 1 / 3)!, 0) && near(at(cubic, 2 / 3)!, 10) && near(at(cubic, 0.5)!, 5), "a cubic curve passes through its values")
    let corner = frames([0, 10, 0, 10], mode: .linear)
    let round = frames([0, 10, 0, 10], mode: .cubic)
    check(near(at(corner, 1 / 3)!, 10) && near(at(round, 1 / 3)!, 10), "both modes reach a value at its time")
    check(at(round, 1 / 6)! > at(corner, 1 / 6)!, "the cubic curve bulges past the straight line up to a peak")
    let tense = frames([0, 10, 0, 10], mode: .cubic)
    tense.tensionValues = [1, 1, 1, 1]
    check(near(at(tense, 1 / 6)!, 5, 1e-9), "full tension makes straight stretches")
    let cubicPaced = frames([0, 1, 11], mode: .cubicPaced)
    check(near(at(cubicPaced, 1 / 11)!, 1) && near(at(cubicPaced, 0.99999)!, 11, 1e-3), "cubic paced reaches its values at paced times")

    // The animation's key path animates two numbers at a time just as well.
    let p = CAKeyframeAnimation(keyPath: "position")
    p.values = [point(0, 0), point(10, 0), point(10, 10)]
    p.duration = 1
    check(scalars(p._compatValue(atTime: 0.75, modelValue: nil)) == [10, 5], "keyframes of points")
}

private func paths() {
    let path = CGMutablePath()
    path.move(to: CGPoint(x: 0, y: 0))
    path.addLine(to: CGPoint(x: 100, y: 0))
    path.addLine(to: CGPoint(x: 100, y: 50))
    let k = CAKeyframeAnimation(keyPath: "position")
    k.path = path
    k.duration = 1
    check(k.path != nil, "the path is kept")
    func at(_ f: Double) -> [Double] { scalars(k._compatValue(atTime: f, modelValue: nil)) ?? [] }
    check(at(0) == [0, 0] && at(0.25) == [50, 0] && at(0.75) == [100, 25], "each point of the path is a keyframe, evenly timed")
    k.calculationMode = .paced
    check(at(0.5) == [75, 0] && near(at(0.9)[1], 35, 1e-6) && at(0.9)[0] == 100, "paced goes by length")
    k.calculationMode = .discrete
    check(at(0.3) == [0, 0] && at(0.5) == [100, 0] && at(0.9) == [100, 50], "discrete jumps from point to point")
    k.calculationMode = .linear
    k.keyTimes = [0, 0.8, 1]
    check(at(0.4) == [50, 0] && at(0.9) == [100, 25], "key times place the path's points")

    // A curve is followed along its curve.
    let curve = CGMutablePath()
    curve.move(to: CGPoint(x: 0, y: 0))
    curve.addQuadCurve(to: CGPoint(x: 100, y: 0), control: CGPoint(x: 50, y: 100))
    let c = CAKeyframeAnimation(keyPath: "position")
    c.path = curve
    c.duration = 1
    let middle = scalars(c._compatValue(atTime: 0.5, modelValue: nil))!
    check(near(middle[0], 50, 1e-6) && near(middle[1], 50, 1e-6), "a curved piece is followed along its curve")
    c.calculationMode = .paced
    let pacedMiddle = scalars(c._compatValue(atTime: 0.5, modelValue: nil))!
    check(near(pacedMiddle[0], 50, 0.5) && pacedMiddle[1] > 45, "paced along a curve is half way along its length")
}

private func groupsAndCopies() {
    let fade = linear("opacity", from: 0, to: 1, duration: 0)
    let slide = linear("position.x", from: 0, to: 100, duration: 1)
    slide.beginTime = 1
    let group = CAAnimationGroup()
    group.animations = [fade, slide]
    group.duration = 4
    check(group.animations?.count == 2, "the group keeps its animations")
    let atTwo = group._compatValues(atTime: 2, modelValues: [:])
    check(number(atTwo["opacity"]) == 0.5 && number(atTwo["position.x"]) == 100, "a child without a duration lasts as long as the group")
    let atThree = group._compatValues(atTime: 3, modelValues: [:])
    check(number(atThree["opacity"]) == 0.75 && atThree["position.x"] == nil, "a child that has ended no longer gives a value")
    check(group._compatValues(atTime: 4, modelValues: [:]).isEmpty && group._compatEndTime() == 4, "the group ends and takes its children with it")
    group.fillMode = .forwards
    check(number(group._compatValues(atTime: 9, modelValues: [:])["opacity"]) == 1, "a group that holds its end holds its children's")
    group.fillMode = .removed
    group.speed = 2
    check(number(group._compatValues(atTime: 1, modelValues: [:])["opacity"]) == 0.5, "the group's speed applies to its children")
    group.speed = 1
    group.autoreverses = true
    check(number(group._compatValues(atTime: 6, modelValues: [:])["opacity"]) == 0.5, "the group's reversal applies to its children")
    let outer = CAAnimationGroup()
    outer.duration = 2
    let inner = CAAnimationGroup()
    inner.animations = [linear("y", from: 0, to: 8, duration: 0)]
    outer.animations = [inner]
    check(number(outer._compatValues(atTime: 1, modelValues: [:])["y"]) == 4, "groups nest and share their length")

    // Copies.
    let listener = Listener()
    let original = CABasicAnimation(keyPath: "opacity")
    original.fromValue = 1
    original.toValue = 0
    original.duration = 3
    original.beginTime = 2
    original.speed = 2
    original.fillMode = .both
    original.autoreverses = true
    original.repeatCount = 4
    original.isRemovedOnCompletion = false
    original.delegate = listener
    original.timingFunction = CAMediaTimingFunction(name: .easeIn)
    original.isAdditive = true
    let copy = original.copy() as! CABasicAnimation
    check(type(of: copy) == CABasicAnimation.self && copy !== original, "a copy is a new object of the same class")
    check(copy.keyPath == "opacity" && number(copy.fromValue) == 1 && number(copy.toValue) == 0 && copy.isAdditive, "the copy's values")
    check(copy.duration == 3 && copy.beginTime == 2 && copy.speed == 2 && copy.fillMode == .both && copy.autoreverses && copy.repeatCount == 4,
          "the copy's timing")
    check(!copy.isRemovedOnCompletion && copy.delegate === listener && copy.timingFunction === original.timingFunction, "the copy's other settings")
    copy.duration = 9
    copy.fromValue = 5
    check(original.duration == 3 && number(original.fromValue) == 1, "changing the copy leaves the original")
    let spring = CASpringAnimation(perceptualDuration: 0.5, bounce: 0.2)
    spring.initialVelocity = 2
    let springCopy = spring.copy() as! CASpringAnimation
    check(springCopy.stiffness == spring.stiffness && springCopy.damping == spring.damping && springCopy.initialVelocity == 2
        && springCopy.allowsOverdamping && springCopy.duration == spring.duration, "a spring's copy has its spring")
    let groupCopy = group.copy() as! CAAnimationGroup
    check(groupCopy.animations?.first === fade && groupCopy.duration == 4, "a group's copy shares its animations")
    let keyed = CAKeyframeAnimation(keyPath: "x")
    keyed.values = [1, 2]
    keyed.keyTimes = [0, 1]
    keyed.calculationMode = .cubic
    keyed.rotationMode = .rotateAuto
    keyed.tensionValues = [0.5]
    let keyedCopy = keyed.copy() as! CAKeyframeAnimation
    check(keyedCopy.values?.count == 2 && keyedCopy.keyTimes == [0, 1] && keyedCopy.calculationMode == .cubic
        && keyedCopy.rotationMode == .rotateAuto && keyedCopy.tensionValues == [0.5], "a keyframe animation's copy")
    let transition = CATransition()
    transition.type = .push
    transition.subtype = .fromLeft
    transition.startProgress = 0.25
    transition.endProgress = 0.75
    let transitionCopy = transition.copy() as! CATransition
    check(transitionCopy.type == .push && transitionCopy.subtype == .fromLeft && transitionCopy.startProgress == 0.25
        && transitionCopy.endProgress == 0.75, "a transition's copy")
    transition.type = CATransitionType(rawValue: "custom")
    check(transition.type.rawValue == "custom", "any type name is kept")
}

private func valueFunctions() {
    check(CAValueFunction(name: .rotateZ)?.name == .rotateZ && CAValueFunction(name: CAValueFunctionName(rawValue: "spin")) == nil,
          "a function is made from a name, and only a known one")
    func entries(_ name: CAValueFunctionName, _ values: [Double]) -> [Double] {
        CAValueFunction(name: name)!._compatTransformEntries(forValues: values.map { NSNumber(value: $0) }).map { $0.doubleValue }
    }
    let quarter = Double.pi / 2
    let z = entries(.rotateZ, [quarter])
    check(near(z[0], 0, 1e-12) && near(z[1], 1, 1e-12) && near(z[4], -1, 1e-12) && near(z[5], 0, 1e-12) && z[10] == 1 && z[15] == 1, "rotation about z")
    let x = entries(.rotateX, [quarter])
    check(near(x[5], 0, 1e-12) && near(x[6], 1, 1e-12) && near(x[9], -1, 1e-12) && x[0] == 1, "rotation about x")
    let y = entries(.rotateY, [quarter])
    check(near(y[0], 0, 1e-12) && near(y[2], -1, 1e-12) && near(y[8], 1, 1e-12) && y[5] == 1, "rotation about y")
    check(entries(.scale, [2, 3, 4]).enumerated().filter { [0, 5, 10].contains($0.offset) }.map { $0.element } == [2, 3, 4], "scale by three factors")
    check(entries(.scale, [2])[5] == 2 && entries(.scale, [2])[10] == 2, "scale by one factor on every axis")
    check(entries(.scaleY, [3])[5] == 3 && entries(.scaleY, [3])[0] == 1, "scale on one axis")
    check(Array(entries(.translate, [5, 6, 7])[12...14]) == [5, 6, 7], "translate by three numbers")
    check(entries(.translateX, [9])[12] == 9 && entries(.translateY, [9])[13] == 9 && entries(.translateZ, [9])[14] == 9, "translate on one axis")
    check(entries(.translate, [5]) [13] == 0, "missing numbers are zero")

    // An animation with a value function turns its numbers into transforms.
    let spin = CABasicAnimation(keyPath: "transform")
    spin.valueFunction = CAValueFunction(name: .rotateZ)
    spin.fromValue = 0
    spin.toValue = Double.pi
    spin.duration = 1
    let half = scalars(spin._compatValue(atTime: 0.5, modelValue: nil))!
    check(half.count == 16 && near(half[0], 0, 1e-12) && near(half[1], 1, 1e-12), "half a turn's worth of progress is a quarter turn")
    let slide = CABasicAnimation(keyPath: "transform")
    slide.valueFunction = CAValueFunction(name: .translate)
    slide.fromValue = [0, 0, 0]
    slide.toValue = [10, 20, 30]
    slide.duration = 1
    check(Array(scalars(slide._compatValue(atTime: 0.5, modelValue: nil))![12...14]) == [5, 10, 15], "lists of numbers go through the function too")
}
