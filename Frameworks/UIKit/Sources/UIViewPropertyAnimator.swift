import UIKitPrivate
import Foundation
import CoreGraphics
import QuartzCore

// Timing parameters, and the property animator. An animator runs its
// animation blocks in an animation context at start, so the layers get Core
// Animation animations; it remembers each property's start and end values so
// that it can pause, scrub, reverse, stop and finish by setting model values.

@objc @implementation
extension UICubicTimingParameters {
    @nonobjc private var curveNumber = 5
    @nonobjc private let pointsBox = Held(TimingCurve.systemDefault)
    @nonobjc private final var points: TimingCurve {
        get { pointsBox.value }
        set { pointsBox.value = newValue }
    }
    @nonobjc private var custom = false

    @objc override init() { super.init() }

    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }

    @objc(initWithAnimationCurve:) init(animationCurve curve: UIView.AnimationCurve) {
        curveNumber = curve.rawValue
        pointsBox.value = TimingCurve.named(curve.rawValue)
        super.init()
    }

    @objc(initWithControlPoint1:controlPoint2:) init(controlPoint1 point1: CGPoint, controlPoint2 point2: CGPoint) {
        // QUIRK: parameters made from control points report animation curve 6, and those made with `init` 5; neither
        // is a public curve. Observed on Mac Catalyst 27.0, pinned by testTimingParameters.
        curveNumber = 6
        pointsBox.value = TimingCurve(Double(point1.x), Double(point1.y), Double(point2.x), Double(point2.y))
        custom = true
        super.init()
    }

    @objc var animationCurve: UIView.AnimationCurve { UIView.AnimationCurve(rawValue: curveNumber) ?? .easeInOut }
    @objc var controlPoint1: CGPoint { CGPoint(x: points.x1, y: points.y1) }
    @objc var controlPoint2: CGPoint { CGPoint(x: points.x2, y: points.y2) }
    @objc var timingCurveType: UITimingCurveType { custom ? .cubic : .builtin }
    @objc var cubicTimingParameters: UICubicTimingParameters? { self }

    /// The name of a built-in curve, or the control points of another.
    ///
    /// QUIRK: observed on Mac Catalyst 27.0, where a curve of no public name is "smooth" and the one of parameters made
    /// with `init` "CA Default"; pinned by runObjectDescriptionTests.
    @objc(_compatDescription) private func compatDescription() -> String {
        let names = [0: "EaseInOut", 1: "EaseIn", 2: "EaseOut", 3: "linear", 5: "CA Default", 7: "smooth"]
        func point(_ x: Double, _ y: Double) -> String { String(format: "{%.17g, %.17g}", x, y) }
        let curve = custom
            ? "timing function = <_UIViewCubicTimingFunction point1 = \(point(points.x1, points.y1)) point2 = \(point(points.x2, points.y2))>"
            : "builtin type = \(names[curveNumber] ?? "\(curveNumber)")"
        return "<\(NSStringFromClass(type(of: self))) (\(MenuLeaves.address(self))) \(curve)>"
    }
    @objc var springTimingParameters: UISpringTimingParameters? { nil }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }
}

extension UICubicTimingParameters {
    @nonobjc var curve: TimingCurve { points }
}

@objc @implementation
extension UISpringTimingParameters {
    @nonobjc private var velocityValue = CGVector(dx: 0, dy: 0)
    /// The spring, when it has a mass, stiffness and damping of its own; nil for one that settles in the animator's
    /// duration with a damping ratio.
    @nonobjc private let springBox = Held<SpringSolver?>(SpringSolver(mass: 3, stiffness: 1000, damping: 500, velocity: 0, allowsOverdamping: true))
    @nonobjc private final var springValue: SpringSolver? {
        get { springBox.value }
        set { springBox.value = newValue }
    }
    @nonobjc private var ratioValue = 1.0

    @objc override init() { super.init() }

    @objc(initWithCoder:) public required init?(coder: NSCoder) { super.init() }

    @objc(initWithDampingRatio:initialVelocity:) init(dampingRatio ratio: CGFloat, initialVelocity velocity: CGVector) {
        velocityValue = velocity
        springBox.value = nil
        ratioValue = Double(ratio)
        super.init()
    }

    @objc(initWithMass:stiffness:damping:initialVelocity:)
    init(mass: CGFloat, stiffness: CGFloat, damping: CGFloat, initialVelocity velocity: CGVector) {
        velocityValue = velocity
        springBox.value = SpringSolver(mass: Double(mass), stiffness: Double(stiffness), damping: Double(damping), velocity: Double(velocity.dx),
                                   allowsOverdamping: true)
        super.init()
    }

    @objc(initWithDampingRatio:) convenience init(dampingRatio ratio: CGFloat) {
        self.init(dampingRatio: ratio, initialVelocity: CGVector(dx: 0, dy: 0))
    }

    @objc(initWithDuration:bounce:initialVelocity:) init(duration: TimeInterval, bounce: CGFloat, initialVelocity velocity: CGVector) {
        velocityValue = velocity
        springBox.value = SpringSolver.perceptual(duration: duration, bounce: Double(bounce))
        super.init()
    }

    @objc(initWithDuration:bounce:) convenience init(duration: TimeInterval, bounce: CGFloat) {
        self.init(duration: duration, bounce: bounce, initialVelocity: CGVector(dx: 0, dy: 0))
    }

    @objc var initialVelocity: CGVector { velocityValue }
    @objc var timingCurveType: UITimingCurveType { .spring }
    @objc var cubicTimingParameters: UICubicTimingParameters? { nil }
    @objc var springTimingParameters: UISpringTimingParameters? { self }

    @objc(encodeWithCoder:) func encode(with coder: NSCoder) {}
    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any { self }

    /// QUIRK: the spring's own numbers, or the ratio it was made with, to three places; observed on Mac Catalyst 27.0,
    /// pinned by runObjectDescriptionTests.
    @objc public override var description: String {
        let start = "<\(NSStringFromClass(type(of: self))) (\(MenuLeaves.address(self)))"
        func number(_ value: Double) -> String { String(format: "%.3f", value) }
        let velocity = "velocity=(\(number(Double(velocityValue.dx))),\(number(Double(velocityValue.dy))))"
        if let spring = springValue {
            return "\(start) mass=\(number(spring.mass)), stiffness=\(number(spring.stiffness)), damping=\(number(spring.damping)), \(velocity)>"
        }
        return "\(start) dampingRatio=\(number(ratioValue)), \(velocity)>"
    }
}

extension UISpringTimingParameters {
    /// The spring an animation of a duration runs with.
    @nonobjc func spring(duration: Double) -> SpringSolver {
        springValue ?? SpringSolver.forDuration(duration, dampingRatio: ratioValue, velocity: Double(velocityValue.dx))
    }

    /// The time the spring takes to settle, when it has a mass, stiffness and damping of its own.
    @nonobjc var ownSettlingDuration: Double? { springValue?.settlingDuration }
}

/// One property an animator moves: the layer, the key, and the values at the start and the end.
struct AnimatedProperty {
    let layer: CALayer
    let key: String
    let from: Any?
    let to: Any?
}

@objc @implementation
extension UIViewPropertyAnimator {
    @nonobjc private var parameters: (any UITimingCurveProvider)?
    @nonobjc private var durationValue: TimeInterval = 0
    @nonobjc private var delayValue: TimeInterval = 0
    @nonobjc private var stateValue = UIViewAnimatingState.inactive
    @nonobjc private var runningFlag = false
    @nonobjc private var reversedFlag = false
    @nonobjc private var fraction: CGFloat = 0
    @nonobjc private var interaction = true
    @nonobjc private var manualHitTesting = false
    @nonobjc private var interruptibleFlag = true
    @nonobjc private var linearScrub = true
    @nonobjc private var pausesAtEnd = false
    @nonobjc private var flushes = false
    @nonobjc private var pending: [(block: () -> Void, delayFactor: CGFloat)] = []
    @nonobjc private var completions: [(UIViewAnimatingPosition) -> Void] = []
    @nonobjc private var properties: [AnimatedProperty] = []
    /// When the running segment started, the fraction it started from, and how long it runs.
    @nonobjc private var segmentStart: CFTimeInterval = 0
    @nonobjc private var segmentFrom: CGFloat = 0
    @nonobjc private var segmentLength: TimeInterval = 0
    @nonobjc private var finishWork: DispatchWorkItem?

    @objc(initWithDuration:timingParameters:) init(duration: TimeInterval, timingParameters parameters: any UITimingCurveProvider) {
        self.parameters = parameters
        // QUIRK: a duration of exactly zero becomes 0.2 seconds, and a spring with a mass, stiffness and damping runs
        // for its settling time whatever the duration. Observed on Mac Catalyst 27.0, pinned by testPropertyAnimatorDefaults.
        if let spring = parameters.springTimingParameters, let settling = spring.ownSettlingDuration {
            durationValue = settling
        } else {
            durationValue = duration == 0 ? 0.2 : duration
        }
        super.init()
    }

    /// An animator of the default duration and curve.
    @objc override convenience init() {
        self.init(duration: 0, timingParameters: UICubicTimingParameters())
    }

    @objc(initWithDuration:curve:animations:)
    convenience init(duration: TimeInterval, curve: UIView.AnimationCurve, animations: (() -> Void)?) {
        self.init(duration: duration, timingParameters: UICubicTimingParameters(animationCurve: curve))
        if let animations { addAnimations(animations) }
    }

    @objc(initWithDuration:controlPoint1:controlPoint2:animations:)
    convenience init(duration: TimeInterval, controlPoint1 point1: CGPoint, controlPoint2 point2: CGPoint, animations: (() -> Void)?) {
        self.init(duration: duration, timingParameters: UICubicTimingParameters(controlPoint1: point1, controlPoint2: point2))
        if let animations { addAnimations(animations) }
    }

    @objc(initWithDuration:dampingRatio:animations:)
    convenience init(duration: TimeInterval, dampingRatio ratio: CGFloat, animations: (() -> Void)?) {
        self.init(duration: duration, timingParameters: UISpringTimingParameters(dampingRatio: ratio))
        if let animations { addAnimations(animations) }
    }

    @objc(runningPropertyAnimatorWithDuration:delay:options:animations:completion:)
    class func runningPropertyAnimator(withDuration duration: TimeInterval, delay: TimeInterval, options: UIView.AnimationOptions,
                                       animations: @escaping () -> Void,
                                       completion: ((UIViewAnimatingPosition) -> Void)?) -> Self {
        let curve = UIView.AnimationCurve(rawValue: Int((options.rawValue >> 16) & 0x7)) ?? .easeInOut
        let animator = self.init(duration: duration, timingParameters: UICubicTimingParameters(animationCurve: curve))
        animator.addAnimations(animations)
        if let completion { animator.addCompletion(completion) }
        animator.startAnimation(afterDelay: delay)
        return animator
    }

    @objc(copyWithZone:) func copy(with zone: NSZone? = nil) -> Any {
        UIViewPropertyAnimator(duration: durationValue, timingParameters: parameters ?? UICubicTimingParameters())
    }

    /// QUIRK: the state, and whether the animator runs, is reversed and may be interrupted, by words given only when they
    /// are true; observed on Mac Catalyst 27.0, pinned by runMadeDynamicsTests.
    @objc public override var description: String {
        let state = stateValue == .active ? "active" : stateValue == .stopped ? "stopped" : "inactive"
        let words = ["[\(state)]"] + [(runningFlag, "running"), (reversedFlag, "reversed"), (interruptibleFlag, "interruptible")].filter(\.0).map(\.1)
        return "<\(NSStringFromClass(type(of: self)))(\(MenuLeaves.address(self))) \(words.joined(separator: " "))>"
    }

    @objc var timingParameters: (any UITimingCurveProvider)? { parameters }
    @objc var duration: TimeInterval { durationValue }
    @objc var delay: TimeInterval { delayValue }

    @objc(userInteractionEnabled) var isUserInteractionEnabled: Bool {
        @objc(isUserInteractionEnabled) get { interaction }
        @objc(setUserInteractionEnabled:) set { interaction = newValue }
    }

    @objc(manualHitTestingEnabled) var isManualHitTestingEnabled: Bool {
        @objc(isManualHitTestingEnabled) get { manualHitTesting }
        @objc(setManualHitTestingEnabled:) set { manualHitTesting = newValue }
    }

    @objc(interruptible) var isInterruptible: Bool {
        @objc(isInterruptible) get { interruptibleFlag }
        @objc(setInterruptible:) set { interruptibleFlag = newValue }
    }

    @objc var scrubsLinearly: Bool {
        get { linearScrub }
        set { linearScrub = newValue }
    }

    @objc var pausesOnCompletion: Bool {
        get { pausesAtEnd }
        set { pausesAtEnd = newValue }
    }

    @objc var flushUpdates: Bool {
        get { flushes }
        set { flushes = newValue }
    }

    // MARK: UIViewAnimating

    @objc var state: UIViewAnimatingState { stateValue }

    @objc(running) var isRunning: Bool {
        @objc(isRunning) get { runningFlag }
    }

    @objc(reversed) var isReversed: Bool {
        @objc(isReversed) get { reversedFlag }
        @objc(setReversed:) set {
            guard newValue != reversedFlag else { return }
            let wasRunning = runningFlag
            if wasRunning { pauseAnimation() }
            reversedFlag = newValue
            if wasRunning { resume(lengthFactor: 1) }
        }
    }

    @objc var fractionComplete: CGFloat {
        get { runningFlag ? currentFraction : fraction }
        set {
            guard stateValue != .stopped else { return }
            if runningFlag { pauseAnimation() }
            activateIfNeeded()
            fraction = min(max(newValue, 0), 1)
            show(fraction: fraction)
        }
    }

    @objc func startAnimation() { startAnimation(afterDelay: 0) }

    @objc(startAnimationAfterDelay:) func startAnimation(afterDelay delay: TimeInterval) {
        guard stateValue != .stopped, !runningFlag else { return }
        delayValue = delay
        activateIfNeeded()
        resume(lengthFactor: 1, delay: delay)
    }

    @objc func pauseAnimation() {
        guard stateValue != .stopped else { return }
        activateIfNeeded()
        guard runningFlag else { return }
        fraction = currentFraction
        runningFlag = false
        finishWork?.cancel()
        finishWork = nil
        show(fraction: fraction)
    }

    @objc(stopAnimation:) func stopAnimation(_ withoutFinishing: Bool) {
        guard stateValue == .active else { return }
        if runningFlag { pauseAnimation() }
        // QUIRK: stopping turns a reversed animation forward again; observed on Mac Catalyst 27.0, pinned by
        // runMadeDynamicsTests.
        reversedFlag = false
        if withoutFinishing {
            stateValue = .inactive
            properties = []
            completions = []
        } else {
            stateValue = .stopped
        }
    }

    @objc(finishAnimationAtPosition:) func finishAnimation(at finalPosition: UIViewAnimatingPosition) {
        guard stateValue == .stopped else { return }
        switch finalPosition {
        case .end: show(fraction: 1)
        case .start: show(fraction: 0)
        default: break
        }
        end(at: finalPosition)
    }

    // MARK: UIViewImplicitlyAnimating

    @objc(addAnimations:delayFactor:) func addAnimations(_ animation: @escaping () -> Void, delayFactor: CGFloat) {
        if stateValue == .inactive {
            pending.append((animation, delayFactor))
        } else {
            capture(animation, delayFactor: delayFactor)
            if runningFlag { resume(lengthFactor: 1) } else { show(fraction: fraction) }
        }
    }

    @objc(addAnimations:) func addAnimations(_ animation: @escaping () -> Void) { addAnimations(animation, delayFactor: 0) }

    @objc(addCompletion:) func addCompletion(_ completion: @escaping (UIViewAnimatingPosition) -> Void) { completions.append(completion) }

    @objc(continueAnimationWithTimingParameters:durationFactor:)
    func continueAnimation(withTimingParameters parameters: (any UITimingCurveProvider)?, durationFactor: CGFloat) {
        guard stateValue == .active, !runningFlag else { return }
        if let parameters { self.parameters = parameters }
        resume(lengthFactor: max(Double(durationFactor), 0))
    }
}

extension UIViewPropertyAnimator {
    /// How far the animation has got while running, by the clock.
    @nonobjc private var currentFraction: CGFloat {
        guard runningFlag, segmentLength > 0 else { return fraction }
        let elapsed = max(0, CACurrentMediaTime() - segmentStart) / segmentLength
        let progress = CGFloat(min(elapsed, 1))
        let target: CGFloat = reversedFlag ? 0 : 1
        return segmentFrom + (target - segmentFrom) * progress
    }

    /// Runs the animation blocks added before the start, noting what they change.
    @nonobjc private func activateIfNeeded() {
        guard stateValue == .inactive else { return }
        stateValue = .active
        fraction = 0
        let blocks = pending
        pending = []
        for item in blocks { capture(item.block, delayFactor: item.delayFactor) }
        show(fraction: 0)
    }

    /// Runs a block with animations off, noting each property it changes with its old and new values.
    @nonobjc private func capture(_ block: () -> Void, delayFactor: CGFloat) {
        let context = AnimationContext(duration: durationValue, delay: 0, timing: .curve(.systemDefault), options: 0)
        context.ownClock = true
        var noted: [(CALayer, String, Any?)] = []
        context.onAnimation = { layer, key, from, _ in
            layer.removeAnimation(forKey: key)
            noted.append((layer, key, from))
        }
        ViewAnimation.run(context, block)
        for (layer, key, from) in noted where !properties.contains(where: { $0.layer === layer && $0.key == key }) {
            properties.append(AnimatedProperty(layer: layer, key: key, from: from, to: layer.value(forKey: key)))
        }
    }

    /// Sets every property to its value a fraction of the way.
    @nonobjc private func show(fraction: CGFloat) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        for property in properties {
            property.layer.removeAnimation(forKey: property.key)
            let value = interpolate(property.from, property.to, Double(fraction))
            property.layer.setValue(value, forKey: property.key)
        }
        CATransaction.commit()
    }

    /// Runs from the current fraction to the end the animator heads for, with layer animations, and finishes there.
    @nonobjc private func resume(lengthFactor: Double, delay: TimeInterval = 0) {
        let target: CGFloat = reversedFlag ? 0 : 1
        let remaining = abs(target - fraction)
        let length = durationValue * Double(remaining) * lengthFactor
        show(fraction: fraction)
        let timing: AnimationTiming
        if let spring = parameters?.springTimingParameters {
            timing = .spring(spring.spring(duration: durationValue), velocity: Double(spring.initialVelocity.dx))
        } else {
            timing = .curve(parameters?.cubicTimingParameters?.curve ?? .systemDefault)
        }
        let context = AnimationContext(duration: length, delay: delay, timing: timing, options: 0)
        context.ownClock = true
        ViewAnimation.run(context) {
            for property in properties {
                let value = interpolate(property.from, property.to, Double(target))
                property.layer.setValue(value, forKey: property.key)
            }
        }
        // The layers ask their delegates for the actions; a layer with no view gets its animation here.
        for property in properties where property.layer.animation(forKey: property.key) == nil && length > 0 {
            let animation = CABasicAnimation(keyPath: property.key)
            animation.fromValue = interpolate(property.from, property.to, Double(fraction))
            animation.duration = length
            property.layer.add(animation, forKey: property.key)
        }
        runningFlag = true
        segmentStart = CACurrentMediaTime() + delay
        segmentFrom = fraction
        segmentLength = length
        let work = DispatchWorkItem { [weak self] in self?.reachedEnd() }
        finishWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay + length, execute: work)
    }

    @nonobjc private func reachedEnd() {
        guard runningFlag else { return }
        runningFlag = false
        finishWork = nil
        fraction = reversedFlag ? 0 : 1
        if pausesAtEnd { return }
        end(at: reversedFlag ? .start : .end)
    }

    @nonobjc private func end(at position: UIViewAnimatingPosition) {
        stateValue = .inactive
        runningFlag = false
        properties = []
        let calls = completions
        completions = []
        for completion in calls { completion(position) }
    }
}

/// A value kept in an object, for stored state whose type may change size between library versions.
final class Held<Value> {
    var value: Value
    init(_ value: Value) { self.value = value }
}

/// A value part of the way from one to another: numbers, points, sizes, rectangles, transforms and colors move
/// evenly; anything else jumps at the end.
func interpolate(_ from: Any?, _ to: Any?, _ t: Double) -> Any? {
    if t <= 0 { return from }
    if t >= 1 { return to }
    func mix(_ a: Double, _ b: Double) -> Double { a + (b - a) * t }
    // By their bytes: Foundation's names for a value's point, size and rectangle are the Mac's only.
    func plain<Structure>(_ value: NSValue, _ initial: Structure) -> Structure {
        var structure = initial
        value.getValue(&structure, size: MemoryLayout<Structure>.size)
        return structure
    }
    func boxed<Structure>(_ structure: Structure, like value: NSValue) -> NSValue {
        withUnsafeBytes(of: structure) { NSValue(bytes: $0.baseAddress!, objCType: value.objCType) }
    }
    if let a = from as? NSNumber, let b = to as? NSNumber, !(from is NSValue && !(from is NSNumber)) {
        return NSNumber(value: mix(a.doubleValue, b.doubleValue))
    }
    if let a = from as? NSValue, let b = to as? NSValue {
        let type = String(cString: a.objCType)
        if type.hasPrefix("{CGPoint") {
            let p = plain(a, .zero as CGPoint), q = plain(b, .zero as CGPoint)
            return boxed(CGPoint(x: mix(p.x, q.x), y: mix(p.y, q.y)), like: a)
        }
        if type.hasPrefix("{CGSize") {
            let p = plain(a, .zero as CGSize), q = plain(b, .zero as CGSize)
            return boxed(CGSize(width: mix(p.width, q.width), height: mix(p.height, q.height)), like: a)
        }
        if type.hasPrefix("{CGRect") {
            let p = plain(a, .zero as CGRect), q = plain(b, .zero as CGRect)
            return boxed(CGRect(x: mix(p.minX, q.minX), y: mix(p.minY, q.minY), width: mix(p.width, q.width),
                                height: mix(p.height, q.height)), like: a)
        }
        if type.hasPrefix("{CATransform3D") {
            let p = a.caTransform3DValue, q = b.caTransform3DValue
            var r = p
            withUnsafeMutableBytes(of: &r) { out in
                withUnsafeBytes(of: p) { left in
                    withUnsafeBytes(of: q) { right in
                        let l = left.bindMemory(to: CGFloat.self), rr = right.bindMemory(to: CGFloat.self)
                        let o = out.bindMemory(to: CGFloat.self)
                        for i in 0..<16 { o[i] = CGFloat(mix(Double(l[i]), Double(rr[i]))) }
                    }
                }
            }
            return NSValue(caTransform3D: r)
        }
        return t < 1 ? from : to
    }
    if let a = from, let b = to, CFGetTypeID(a as CFTypeRef) == CGColor.typeID, CFGetTypeID(b as CFTypeRef) == CGColor.typeID {
        let p = a as! CGColor, q = b as! CGColor
        guard let space = CGColorSpace(name: CGColorSpace.sRGB),
              let left = p.converted(to: space, intent: .defaultIntent, options: nil)?.components,
              let right = q.converted(to: space, intent: .defaultIntent, options: nil)?.components,
              left.count == 4, right.count == 4 else { return t < 1 ? from : to }
        let parts = (0..<4).map { CGFloat(mix(Double(left[$0]), Double(right[$0]))) }
        return CGColor(colorSpace: space, components: parts)
    }
    return t < 1 ? from : to
}
