import UIKitPrivate
import Foundation
import CoreGraphics
import QuartzCore

// Timing parameters, and the property animator. An animator runs its
// animation blocks when it starts, which gives the views their new values, and
// remembers what each layer showed before; its layer animations show the way
// there, and stand still while it is paused or scrubbed. Stopping leaves the
// views with what they show.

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

@objc @implementation
extension UIViewPropertyAnimator {
    @nonobjc private var parameters: (any UITimingCurveProvider)?
    @nonobjc private var durationValue: TimeInterval = 0
    @nonobjc private var delayValue: TimeInterval = 0
    @nonobjc private var stateValue = UIViewAnimatingState.inactive
    @nonobjc private var runningFlag = false
    @nonobjc private var reversedFlag = false
    /// How far the way from the start to the end the animation is, in whichever direction it heads.
    @nonobjc private var place: CGFloat = 0
    @nonobjc private var interaction = true
    @nonobjc private var manualHitTesting = false
    @nonobjc private var interruptibleFlag = true
    @nonobjc private var linearScrub = true
    @nonobjc private var pausesAtEnd = false
    @nonobjc private var flushes = false
    @nonobjc private var pending: [(block: () -> Void, delayFactor: CGFloat)] = []
    @nonobjc private var completions: [(UIViewAnimatingPosition) -> Void] = []
    @nonobjc private var properties: [AnimatedProperty] = []
    /// What gives the views of a stopped animation their final values.
    @nonobjc private var ends: [() -> Void] = []
    /// When the running segment started, the place it started from, how long it runs, and how.
    @nonobjc private var segmentStart: CFTimeInterval = 0
    @nonobjc private var segmentFrom: CGFloat = 0
    @nonobjc private var segmentLength: TimeInterval = 0
    @nonobjc private var segmentTiming = AnimationTiming.curve(.systemDefault)
    @nonobjc private var finishWork: DispatchWorkItem?
    /// The animator itself while it runs, as nobody else may keep it.
    @nonobjc private var ownHold: UIViewPropertyAnimator?
    /// Whether it runs as it was started, with what its blocks ask for, and what tells those that are over before it.
    @nonobjc private var isFirstRun = false
    @nonobjc private var earlyEnds: [DispatchWorkItem] = []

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

    /// QUIRK: it tells how much of what is shown is done, along the curve, and for a reversed animation from the end back; the
    /// views have their final values whatever it is. Observed on Mac Catalyst 27.0, pinned by runPausedAnimatorTests.
    @objc var fractionComplete: CGFloat {
        get {
            guard stateValue != .inactive else { return 0 }
            let shown = runningFlag ? currentPlace : place
            return reversedFlag ? 1 - shown : shown
        }
        set {
            guard stateValue != .stopped else { return }
            if runningFlag { pauseAnimation() }
            activateIfNeeded()
            let asked = min(max(newValue, 0), 1)
            place = reversedFlag ? 1 - asked : asked
            for index in properties.indices { properties[index].stood = nil }
            hold()
        }
    }

    @objc func startAnimation() { startAnimation(afterDelay: 0) }

    @objc(startAnimationAfterDelay:) func startAnimation(afterDelay delay: TimeInterval) {
        guard stateValue != .stopped, !runningFlag else { return }
        delayValue = delay
        let isFirst = stateValue == .inactive && !reversedFlag
        activateIfNeeded()
        resume(lengthFactor: 1, delay: delay, isFirst: isFirst)
    }

    @objc func pauseAnimation() {
        guard stateValue != .stopped else { return }
        activateIfNeeded()
        guard runningFlag else { return }
        if isFirstRun {
            let passed = CACurrentMediaTime() - segmentStart
            for index in properties.indices where properties[index].delay > 0 || !properties[index].own.isPlain {
                properties[index].stood = properties[index].place(after: passed, in: segmentLength, segmentTiming)
            }
        }
        place = currentPlace
        runningFlag = false
        endFirstRun()
        finishWork?.cancel()
        finishWork = nil
        ownHold = nil
        hold()
    }

    @objc(stopAnimation:) func stopAnimation(_ withoutFinishing: Bool) {
        guard stateValue == .active else { return }
        if runningFlag { pauseAnimation() }
        // QUIRK: stopping turns a reversed animation forward again; observed on Mac Catalyst 27.0, pinned by
        // runMadeDynamicsTests.
        reversedFlag = false
        keepShown()
        if withoutFinishing {
            stateValue = .inactive
            tellEnds { _ in false }
            (properties, completions, ends) = ([], [], [])
        } else {
            stateValue = .stopped
        }
    }

    @objc(finishAnimationAtPosition:) func finishAnimation(at finalPosition: UIViewAnimatingPosition) {
        guard stateValue == .stopped else { return }
        switch finalPosition {
        case .end: ends.forEach { $0() }
        case .start: properties.reversed().forEach { $0.restore() }
        default: break
        }
        tellEnds { _ in finalPosition == .end }
        end(at: finalPosition)
    }

    // MARK: UIViewImplicitlyAnimating

    @objc(addAnimations:delayFactor:) func addAnimations(_ animation: @escaping () -> Void, delayFactor: CGFloat) {
        if stateValue == .inactive {
            pending.append((animation, delayFactor))
        } else {
            // What is added to a running animation has the rest of its time.
            let gone = runningFlag && !reversedFlag ? currentPlace : 0
            capture(animation, delayFactor: gone + (1 - gone) * delayFactor)
            if runningFlag { pauseAnimation(); resume(lengthFactor: 1) } else { hold() }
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
    /// Where the animation has got while running, by the clock and its curve.
    @nonobjc private var currentPlace: CGFloat {
        guard runningFlag, segmentLength > 0 else { return place }
        let share = max(0, CACurrentMediaTime() - segmentStart) / segmentLength
        let target: CGFloat = reversedFlag ? 0 : 1
        return segmentFrom + (target - segmentFrom) * CGFloat(segmentTiming.progress(at: share, duration: segmentLength))
    }

    /// Runs the animation blocks added before the start, noting what they change.
    @nonobjc private func activateIfNeeded() {
        guard stateValue == .inactive else { return }
        stateValue = .active
        place = 0
        let blocks = pending
        pending = []
        for item in blocks { capture(item.block, delayFactor: item.delayFactor) }
        hold()
    }

    /// Runs a block, noting what each property it changes showed and had before.
    @nonobjc private func capture(_ block: () -> Void, delayFactor: CGFloat) {
        let context = AnimationContext(duration: durationValue, delay: 0, timing: .curve(.systemDefault), options: 0)
        context.ownClock = true
        let whole = ObjectIdentifier(context), length = durationValue
        var noted: [AnimatedProperty] = []
        context.onChange = { change in
            let (layer, key) = (change.layer, change.key)
            let motion: AnimatedProperty.Motion
            switch change.animation {
            case let frames as CAKeyframeAnimation:
                // One more keyframe of those noted.
                if noted.contains(where: { if case .frames(let those) = $0.motion { those === frames } else { false } }) { return }
                motion = .frames(frames)
            case let transition as CATransition: motion = .transition(transition)
            default: motion = .change(AnimatedChange.parts(of: key, shown: change.shown, old: change.old, new: layer.value(forKey: key)))
            }
            let inner = change.context
            let isInner = ObjectIdentifier(inner) != whole
            let ends = isInner ? [inner.watch.expect()] : []
            // One that is not added to the value takes the place of the one before it, and starts where that did.
            if case .change(let parts) = motion, !parts.contains(where: \.isAdditive), let index = noted.firstIndex(where: { $0.layer === layer && $0.key == key }) {
                if case .change = noted[index].motion {} else { noted[index].motion = motion }
                noted[index].own = inner.ownTiming
                noted[index].ends += ends
                return
            }
            let waited = length > 0 ? CGFloat((inner.delayBefore + inner.delay) / length) : 0
            noted.append(AnimatedProperty(layer: layer, key: key, motion: motion, restore: change.restore, delay: min(max(delayFactor + waited, 0), 1),
                                          own: inner.ownTiming, ends: ends))
        }
        ViewAnimation.run(context, block)
        properties += noted
    }

    /// Shows every property where the animation is, standing still. The layers keep their values.
    @nonobjc private func hold() {
        animate { property, part in
            let animation: CAAnimation
            switch property.motion {
            case .frames(let frames):
                let whole = frames.part(from: 0, to: 1)
                whole.timingFunction = nil
                animation = whole
            case .transition(let transition):
                animation = transition.copy() as! CAAnimation
                animation.timingFunction = nil
            case .change:
                let basic = CABasicAnimation(keyPath: part?.path)
                (basic.fromValue, basic.toValue, basic.isAdditive) = (part?.from, part?.to, part?.isAdditive == true)
                animation = basic
            }
            (animation.duration, animation.timeOffset, animation.speed) = (1, CFTimeInterval(property.stood ?? property.place(place)), 0)
            return animation
        }
    }

    /// Gives the layers the animation made for each part of what changed, in place of the ones they had.
    @nonobjc private func animate(_ make: (AnimatedProperty, AnimatedChange?) -> CAAnimation) {
        for index in properties.indices {
            let property = properties[index]
            takeAnimations(from: index)
            var parts: [AnimatedChange?] = [nil]
            if case .change(let changed) = property.motion { parts = changed }
            for part in parts {
                let animation = make(property, part)
                animation.fillMode = .both
                animation.isRemovedOnCompletion = false
                properties[index].keys.append(AnimatedChange.add(animation, to: property.layer, path: part?.path ?? property.key, isAdditive: part?.isAdditive == true))
            }
        }
    }

    @nonobjc private func takeAnimations(from index: Int) {
        for key in properties[index].keys { properties[index].layer.removeAnimation(forKey: key) }
        properties[index].keys = []
    }

    /// Runs from where the animation is to the end it heads for, with layer animations, and finishes there. The first time each
    /// property has the duration, the curve and the repeating its block asked for.
    @nonobjc private func resume(lengthFactor: Double, delay: TimeInterval = 0, isFirst: Bool = false) {
        let target: CGFloat = reversedFlag ? 0 : 1
        let length = durationValue * Double(abs(target - place)) * lengthFactor
        if let spring = parameters?.springTimingParameters {
            segmentTiming = .spring(spring.spring(duration: durationValue), velocity: Double(spring.initialVelocity.dx))
        } else {
            segmentTiming = .curve(parameters?.cubicTimingParameters?.curve ?? .systemDefault)
        }
        let begin = CACurrentMediaTime() + delay
        let whole = place, covered = abs(target - whole)
        for index in properties.indices { properties[index].stood = nil }
        animate { property, part in
            let layer = property.layer, from = Double(property.place(whole))
            let timing = (isFirst ? property.own.timing : nil) ?? segmentTiming
            // QUIRK: one with a delay runs for the rest of the time, so half a second of one that waits for a half of it. Observed
            // with the layer's animations on Mac Catalyst 27.0, pinned by runAnimationEndTests.
            let wait = reversedFlag || covered == 0 ? 0 : max(0, property.delay - whole) / covered
            let share = covered == 0 ? 1 : reversedFlag ? max(0, whole - property.delay) / covered : 1 - wait
            let duration = max(isFirst ? property.length(in: length) : length * Double(share), 0.001)
            let animation: CAAnimation
            switch property.motion {
            case .change:
                // The layer's own value is the end of a part without one.
                let end = part?.to ?? layer.value(forKeyPath: part?.path ?? property.key)
                let basic = part.map { timing.animation(of: $0) } ?? CABasicAnimation(keyPath: property.key)
                (basic.fromValue, basic.toValue) = (interpolate(part?.from, end, from), reversedFlag ? part?.from : part?.to)
                animation = basic
            case .frames(let frames):
                animation = frames.part(from: from, to: Double(target))
                animation.timingFunction = timing.function
            case .transition(let transition):
                // It cannot be cut, so it is begun where it is and runs at a speed that has the rest take its time.
                animation = transition.copy() as! CAAnimation
                animation.timingFunction = timing.function
            }
            animation.duration = duration
            if case .transition = property.motion, from != Double(target) {
                animation.duration = duration / abs(Double(target) - from)
                animation.timeOffset = animation.duration * from
                animation.speed = reversedFlag ? -1 : 1
            }
            if isFirst, property.own.repeats { (animation.repeatCount, animation.autoreverses) = (.greatestFiniteMagnitude, property.own.autoreverses) }
            let later = delay + length * Double(wait)
            if later > 0 { animation.beginTime = layer.convertTime(begin - delay + later, from: nil) }
            return animation
        }
        runningFlag = true
        segmentStart = begin
        segmentFrom = place
        segmentLength = length
        isFirstRun = isFirst
        ownHold = self
        let work = DispatchWorkItem { [weak self] in self?.reachedEnd() }
        finishWork = work
        DispatchQueue.main.asyncAfter(deadline: .now() + delay + length, execute: work)
        guard isFirst else { return }
        for property in properties where !property.ends.isEmpty && property.runsOut(in: length) && property.end(in: length) < length {
            let work = DispatchWorkItem { property.ends.forEach { $0.stop(true) } }
            earlyEnds.append(work)
            DispatchQueue.main.asyncAfter(deadline: .now() + delay + property.end(in: length), execute: work)
        }
    }

    @nonobjc private func endFirstRun() {
        isFirstRun = false
        earlyEnds.forEach { $0.cancel() }
        earlyEnds = []
    }

    /// Tells the completions of the blocks inside the animator's whether their animations finished.
    @nonobjc private func tellEnds(_ finished: (AnimatedProperty) -> Bool) {
        for property in properties { for end in property.ends { end.stop(finished(property)) } }
    }

    /// Takes the animations away and leaves the views with what they showed.
    @nonobjc private func keepShown() {
        var ends: [() -> Void] = []
        UIView.performWithoutAnimation {
            var shown: [(layer: CALayer, key: String, value: Any?)] = []
            for property in properties where !shown.contains(where: { $0.layer === property.layer && $0.key == property.key }) {
                if case .transition = property.motion { continue }
                shown.append((property.layer, property.key, (property.layer.presentation() ?? property.layer).value(forKey: property.key)))
                if let view = property.layer.delegate as? UIView {
                    ends.append(ViewAnimation.restoring(view, property.layer, property.key))
                }
            }
            for index in properties.indices { takeAnimations(from: index) }
            for (layer, key, value) in shown { Self.give(layer, value, key) }
        }
        self.ends = ends
    }

    /// Sets a layer's value, through its view where the view keeps one of its own.
    @nonobjc private static func give(_ layer: CALayer, _ value: Any?, _ key: String) {
        if key == "backgroundColor", let view = layer.delegate as? UIView {
            view.backgroundColor = value.map { UIColor(cgColor: $0 as! CGColor) }
        } else {
            layer.setValue(value, forKey: key)
        }
    }

    @nonobjc private func reachedEnd() {
        guard runningFlag else { return }
        runningFlag = false
        finishWork = nil
        ownHold = nil
        place = reversedFlag ? 0 : 1
        let wasFirst = isFirstRun
        endFirstRun()
        if pausesAtEnd { return hold() }
        for index in properties.indices { takeAnimations(from: index) }
        if reversedFlag { UIView.performWithoutAnimation { properties.reversed().forEach { $0.restore() } } }
        // QUIRK: a block whose animations had more to do when the animator ended hears that they did not finish; observed on
        // Mac Catalyst 27.0, pinned by runAnimatorBlockTests.
        tellEnds { !$0.own.repeats && $0.delay < 1 && (!wasFirst || $0.runsOut(in: segmentLength)) }
        end(at: reversedFlag ? .start : .end)
    }

    @nonobjc private func end(at position: UIViewAnimatingPosition) {
        stateValue = .inactive
        runningFlag = false
        properties = []
        ends = []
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
            let (left, right) = (withUnsafeBytes(of: p) { Array($0.bindMemory(to: CGFloat.self)) }, withUnsafeBytes(of: q) { Array($0.bindMemory(to: CGFloat.self)) })
            var r = p
            let mixed = TransformMix.mix(left.map { Double($0) }, right.map { Double($0) }, t).map { CGFloat($0) }
            withUnsafeMutableBytes(of: &r) { $0.copyBytes(from: mixed.withUnsafeBytes { Array($0) }) }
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
