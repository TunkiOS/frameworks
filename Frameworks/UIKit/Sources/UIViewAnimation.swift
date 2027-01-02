import UIKitPrivate
import Foundation
import CoreGraphics
import QuartzCore

// Block animations. A block runs with an animation context open; while it is,
// a change to an animatable layer property makes the view hand the layer an
// action (ViewAnimationAction) that adds a Core Animation animation from the
// old value once the change is made. Model values change at once, as in
// UIKit. Completions run on the main queue when the animations would end:
// there is no run loop of UIKit's own here.

/// How the animations a context makes are timed.
enum AnimationTiming {
    /// A cubic Bézier curve.
    case curve(TimingCurve)
    /// A spring, with the speed it starts at.
    case spring(SpringSolver, velocity: Double)
}

/// One open animation block.
final class AnimationContext {
    var duration: Double
    var delay: Double
    var timing: AnimationTiming
    var options: UInt
    var repeatCount: Float = 0
    var autoreverses = false
    /// No animations are made: `performWithoutAnimation:` or animations turned off.
    var suppressed = false
    /// For a keyframe animation: the keyframe being added, as start and length shares of the duration.
    var keyframe: (start: Double, length: Double)?
    var keyframeMode: CAAnimationCalculationMode = .linear
    /// The keyframe animations made so far, by layer and key.
    var keyframeAnimations: [String: CAKeyframeAnimation] = [:]
    /// The views whose properties the block changed, and how many animations it made.
    var touched: [UIView] = []
    var made = 0
    /// Whether the one that made it runs it by a clock of its own, and not a finger that moves a change of controllers.
    var ownClock = false
    /// Called with each animation a property change makes, with the value it starts from; property animators
    /// listen here.
    var onAnimation: ((CALayer, String, Any?, CAPropertyAnimation) -> Void)?

    init(duration: Double, delay: Double, timing: AnimationTiming, options: UInt) {
        (self.duration, self.delay, self.timing, self.options) = (duration, delay, timing, options)
    }

    /// The context of a block with what it takes from the block it is run in.
    /// QUIRK: a block inside another one has that one's duration, 0 too, unless its options override it, and its curve unless
    /// they override that; `overrideInheritedOptions` leaves both as they are. A spring stays one, and a curve inside a spring
    /// is the spring. The delay, the repeating and the reversing are the block's own. Observed with the animations of a layer
    /// on Mac Catalyst 27.0, pinned by runNestedAnimationTests.
    static func nested(duration: Double, delay: Double, options: UInt, _ timing: (Double) -> AnimationTiming) -> AnimationContext {
        let asked = UIView.AnimationOptions(rawValue: options)
        guard let outer = ViewAnimation.contexts.last, !outer.suppressed else {
            return AnimationContext(duration: duration, delay: delay, timing: timing(duration), options: options)
        }
        let length = asked.contains(.overrideInheritedDuration) ? duration : outer.duration
        var made = timing(length)
        if case .curve = made, !asked.contains(.overrideInheritedCurve) { made = outer.timing }
        return AnimationContext(duration: length, delay: delay, timing: made, options: options)
    }
}

/// The open animation blocks, innermost last, and the switch that turns animations off.
@MainActor
enum ViewAnimation {
    nonisolated(unsafe) static var contexts: [AnimationContext] = []
    nonisolated(unsafe) static var enabled = true
    /// The blocks of the animation API from before blocks, begun and not yet committed.
    nonisolated(unsafe) static var legacy: [LegacyAnimation] = []

    /// The keys a view animates.
    static let animatableKeys: Set<String> = [
        "position", "bounds", "transform", "opacity", "backgroundColor", "cornerRadius", "borderWidth", "borderColor",
        "shadowColor", "shadowOpacity", "shadowOffset", "shadowRadius", "contentsRect", "contentsCenter", "anchorPoint", "zPosition",
    ]

    /// Runs a block inside a context and gives the context back. Inside a block run without animation, nested
    /// blocks make none either.
    @discardableResult
    static func run(_ context: AnimationContext, _ block: () -> Void) -> AnimationContext {
        if !enabled || contexts.last?.suppressed == true { context.suppressed = true }
        contexts.append(context)
        defer { contexts.removeLast() }
        block()
        return context
    }

    /// The action a view gives its layer for a key: an animation inside an animation block, none outside one.
    static func action(for view: UIView, layer: CALayer, key: String) -> CAAction {
        guard let context = contexts.last, !context.suppressed, enabled, animatableKeys.contains(key) else { return NSNull() }
        if !context.touched.contains(where: { $0 === view }) { context.touched.append(view) }
        let from = (layer.presentation() ?? layer).value(forKey: key)
        return ViewAnimationAction(context: context, from: from, restore: HeldTransition.making == nil ? nil : restoring(view, layer, key))
    }

    /// What gives a view back the value it has for a key.
    private static func restoring(_ view: UIView, _ layer: CALayer, _ key: String) -> () -> Void {
        switch key {
        case "position":
            let center = view.center
            return { view.center = center }
        case "bounds":
            let bounds = view.bounds
            return { view.bounds = bounds }
        case "backgroundColor":
            // The color itself, which may be a dynamic one.
            let color = view.backgroundColor
            return { view.backgroundColor = color }
        default:
            let value = layer.value(forKey: key)
            return { layer.setValue(value, forKey: key) }
        }
    }

    /// Gives a layer a transition, which waits for a finger that moves the change it is part of.
    static func add(_ transition: CATransition, to layer: CALayer) {
        if let held = HeldTransition.making { return held.add(transition, to: layer, forKey: "transition") {} }
        layer.add(transition, forKey: "transition")
    }

    /// The media timing function of a curve.
    nonisolated static func timingFunction(_ curve: TimingCurve) -> CAMediaTimingFunction {
        if curve == .named(0) { return CAMediaTimingFunction(name: .easeInEaseOut) }
        if curve == .named(1) { return CAMediaTimingFunction(name: .easeIn) }
        if curve == .named(2) { return CAMediaTimingFunction(name: .easeOut) }
        if curve == .named(3) { return CAMediaTimingFunction(name: .linear) }
        if curve == .systemDefault { return CAMediaTimingFunction(name: .default) }
        return CAMediaTimingFunction(controlPoints: Float(curve.x1), Float(curve.y1), Float(curve.x2), Float(curve.y2))
    }

    /// The curve an options value names.
    nonisolated static func curve(options: UInt) -> TimingCurve { .named(Int((options >> 16) & 0x7)) }

    /// Calls a completion on the main queue when a context's animations would end. The animations finished when
    /// the block changed something and every view it changed is in a window.
    static func complete(_ context: AnimationContext, _ completion: ((Bool) -> Void)?) {
        guard let completion else { return }
        let finished = context.touched.allSatisfy { $0.window != nil } && !context.suppressed
        let wait = context.made > 0 && finished ? context.delay + context.totalDuration : 0
        if wait > 0, let held = HeldTransition.making { return held.wait(context.totalDuration, context.curve) { completion(finished) } }
        DispatchQueue.main.asyncAfter(deadline: .now() + wait) { completion(finished) }
    }
}

extension AnimationContext {
    /// The curve the context's animations run on once, each from a value to another.
    var curve: TimingCurve? {
        guard case .curve(let curve) = timing, keyframeAnimations.isEmpty, keyframe == nil, repeatCount == 0, !autoreverses,
              options & (UIView.AnimationOptions.repeat.rawValue | UIView.AnimationOptions.autoreverse.rawValue) == 0 else { return nil }
        return curve
    }

    /// How long the context's animations run, springs to their settling time.
    var totalDuration: Double {
        var length = duration
        if repeatCount > 0, repeatCount.isFinite { length *= Double(repeatCount) }
        if autoreverses { length *= 2 }
        return length
    }
}

/// The action an animation block gives a layer: once the property has its new value, it adds an animation from
/// the old one.
final class ViewAnimationAction: NSObject, CAAction {
    let context: AnimationContext
    let from: Any?
    /// What gives the view back its old value, while the animation is to be held.
    let restore: (() -> Void)?

    init(context: AnimationContext, from: Any?, restore: (() -> Void)?) {
        self.context = context
        self.from = from
        self.restore = restore
    }

    func run(forKey event: String, object anObject: Any, arguments dict: [AnyHashable: Any]?) {
        guard let layer = anObject as? CALayer else { return }
        let animation: CAPropertyAnimation
        if let keyframe = context.keyframe {
            let identity = "\(ObjectIdentifier(layer).hashValue).\(event)"
            let made = context.keyframeAnimations[identity] ?? {
                let fresh = CAKeyframeAnimation(keyPath: event)
                fresh.values = [from as Any]
                fresh.keyTimes = [0]
                fresh.calculationMode = context.keyframeMode
                context.keyframeAnimations[identity] = fresh
                return fresh
            }()
            let end = min(1, keyframe.start + keyframe.length)
            var values = made.values ?? []
            var times = made.keyTimes ?? []
            if let last = times.last?.doubleValue, keyframe.start > last, let previous = values.last {
                values.append(previous)
                times.append(NSNumber(value: keyframe.start))
            }
            values.append(layer.value(forKey: event) as Any)
            times.append(NSNumber(value: end))
            made.values = values
            made.keyTimes = times
            if case .curve(let curve) = context.timing { made.timingFunction = ViewAnimation.timingFunction(curve) }
            animation = made
        } else {
            switch context.timing {
            case .curve(let curve):
                let basic = CABasicAnimation(keyPath: event)
                basic.fromValue = from
                basic.timingFunction = ViewAnimation.timingFunction(curve)
                animation = basic
            case .spring(let spring, let velocity):
                let bouncy = CASpringAnimation(keyPath: event)
                bouncy.fromValue = from
                bouncy.mass = CGFloat(spring.mass)
                bouncy.stiffness = CGFloat(spring.stiffness)
                bouncy.damping = CGFloat(spring.damping)
                bouncy.initialVelocity = CGFloat(velocity)
                animation = bouncy
            }
        }
        animation.duration = context.duration
        animation.fillMode = .both
        if context.delay > 0 { animation.beginTime = layer.convertTime(CACurrentMediaTime(), from: nil) + context.delay }
        let options = context.options
        if options & UIView.AnimationOptions.repeat.rawValue != 0 { animation.repeatCount = .greatestFiniteMagnitude }
        if options & UIView.AnimationOptions.autoreverse.rawValue != 0 { animation.autoreverses = true }
        if context.repeatCount > 0 { animation.repeatCount = context.repeatCount }
        if context.autoreverses { animation.autoreverses = true }
        // Core Animation runs the actions of a view's layer where the view is changed, on the main thread.
        let isHeld = restore != nil && !context.ownClock && MainActor.assumeIsolated {
            guard let restore, let held = HeldTransition.making else { return false }
            held.add(animation, to: layer, forKey: event, on: context.curve, restoring: restore)
            return true
        }
        if !isHeld { layer.add(animation, forKey: event) }
        context.made += 1
        context.onAnimation?(layer, event, from, animation)
    }
}

/// A block of the animation API from before blocks.
final class LegacyAnimation {
    var identifier: String?
    var context: UnsafeMutableRawPointer?
    var duration = 0.2
    var delay = 0.0
    var curve = 0
    var repeatCount: Float = 0
    var autoreverses = false
    weak var delegate: AnyObject?
    var willStart: Selector?
    var didStop: Selector?
    var animation: AnimationContext
    init(_ identifier: String?, _ context: UnsafeMutableRawPointer?) {
        self.identifier = identifier
        self.context = context
        animation = AnimationContext(duration: 0.2, delay: 0, timing: .curve(.named(0)), options: 0)
    }
}

// MARK: Turning animations on and off

@objc(UIViewAnimation) @implementation
extension UIView {
    @objc(setAnimationsEnabled:) class func setAnimationsEnabled(_ enabled: Bool) { ViewAnimation.enabled = enabled }

    @objc class var areAnimationsEnabled: Bool { ViewAnimation.enabled }

    /// Runs a block with animations turned off, and has them as they were after it.
    /// QUIRK: `areAnimationsEnabled` is false in the block, and a block that turns animations on animates what it changes then.
    /// Observed on Mac Catalyst 27.0, pinned by runNestedAnimationTests.
    @objc(performWithoutAnimation:) class func performWithoutAnimation(_ actionsWithoutAnimation: () -> Void) {
        let before = ViewAnimation.enabled
        ViewAnimation.enabled = false
        defer { ViewAnimation.enabled = before }
        actionsWithoutAnimation()
    }

    @objc class var inheritedAnimationDuration: TimeInterval {
        guard let context = ViewAnimation.contexts.last, !context.suppressed, ViewAnimation.enabled else { return 0 }
        return context.duration
    }
}

// MARK: Block animations

@objc(UIViewAnimationWithBlocks) @implementation
extension UIView {
    @objc(animateWithDuration:delay:options:animations:completion:)
    class func animate(withDuration duration: TimeInterval, delay: TimeInterval, options: UIView.AnimationOptions,
                       animations: () -> Void, completion: ((Bool) -> Void)?) {
        let context = AnimationContext.nested(duration: duration, delay: delay, options: options.rawValue) { _ in .curve(ViewAnimation.curve(options: options.rawValue)) }
        ViewAnimation.run(context, animations)
        ViewAnimation.complete(context, completion)
    }

    @objc(animateWithDuration:animations:completion:)
    class func animate(withDuration duration: TimeInterval, animations: () -> Void, completion: ((Bool) -> Void)?) {
        animate(withDuration: duration, delay: 0, options: [], animations: animations, completion: completion)
    }

    @objc(animateWithDuration:animations:)
    class func animate(withDuration duration: TimeInterval, animations: () -> Void) {
        animate(withDuration: duration, delay: 0, options: [], animations: animations, completion: nil)
    }

    @objc(animateWithSpringDuration:bounce:initialSpringVelocity:delay:options:animations:completion:)
    class func __animate(withSpringDuration duration: TimeInterval, bounce: CGFloat, initialSpringVelocity velocity: CGFloat,
                         delay: TimeInterval, options: UIView.AnimationOptions, animations: () -> Void, completion: ((Bool) -> Void)?) {
        let spring = SpringSolver.perceptual(duration: duration, bounce: Double(bounce))
        let context = AnimationContext.nested(duration: spring.settlingDuration, delay: delay, options: options.rawValue) { _ in .spring(spring, velocity: Double(velocity)) }
        ViewAnimation.run(context, animations)
        ViewAnimation.complete(context, completion)
    }

    @objc(animateWithDuration:delay:usingSpringWithDamping:initialSpringVelocity:options:animations:completion:)
    class func animate(withDuration duration: TimeInterval, delay: TimeInterval, usingSpringWithDamping dampingRatio: CGFloat,
                       initialSpringVelocity velocity: CGFloat, options: UIView.AnimationOptions, animations: () -> Void,
                       completion: ((Bool) -> Void)?) {
        let context = AnimationContext.nested(duration: duration, delay: delay, options: options.rawValue) {
            .spring(SpringSolver.forDuration($0, dampingRatio: Double(dampingRatio), velocity: Double(velocity)), velocity: Double(velocity))
        }
        ViewAnimation.run(context, animations)
        ViewAnimation.complete(context, completion)
    }

    /// Runs a transition of a view, and changes in it with their own animations at the same time.
    ///
    /// QUIRK: what the block changes is animated whether the options allow animated content or not; observed with the layers'
    /// animations on Mac Catalyst 27.0, pinned by runInteractiveEndTests.
    @objc(transitionWithView:duration:options:animations:completion:)
    class func transition(with view: UIView, duration: TimeInterval, options: UIView.AnimationOptions, animations: (() -> Void)?,
                          completion: ((Bool) -> Void)?) {
        let context = AnimationContext(duration: duration, delay: 0, timing: .curve(ViewAnimation.curve(options: options.rawValue)),
                                       options: options.rawValue)
        context.touched = [view]
        if let animations { ViewAnimation.run(context, animations) }
        if ViewAnimation.enabled, duration > 0 {
            // QUIRK: with no kind of transition named there is none; observed with the layers' animations on Mac Catalyst 27.0,
            // pinned by runInteractiveEndTests.
            if (options.rawValue >> 20) & 0x7 != 0 { ViewAnimation.add(transitionAnimation(options: options, duration: duration), to: view.layer) }
            context.made += 1
        }
        ViewAnimation.complete(context, completion)
    }

    @objc(transitionFromView:toView:duration:options:completion:)
    class func transition(from fromView: UIView, to toView: UIView, duration: TimeInterval, options: UIView.AnimationOptions,
                          completion: ((Bool) -> Void)?) {
        let container = fromView.superview
        let context = AnimationContext(duration: duration, delay: 0, timing: .curve(ViewAnimation.curve(options: options.rawValue)),
                                       options: options.rawValue)
        context.touched = [fromView]
        if let container, ViewAnimation.enabled, duration > 0 {
            ViewAnimation.add(transitionAnimation(options: options, duration: duration), to: container.layer)
            context.made = 1
        }
        if options.contains(.showHideTransitionViews) {
            fromView.isHidden = true
            toView.isHidden = false
        } else if let container {
            let index = container.subviews.firstIndex { $0 === fromView } ?? container.subviews.count
            container.insertSubview(toView, at: index)
            fromView.removeFromSuperview()
        }
        ViewAnimation.complete(context, completion)
    }

    @objc(performSystemAnimation:onViews:options:animations:completion:)
    class func perform(_ animation: UIView.SystemAnimation, on views: [UIView], options: UIView.AnimationOptions,
                       animations parallelAnimations: (() -> Void)?, completion: ((Bool) -> Void)?) {
        let context = AnimationContext(duration: 0.3, delay: 0, timing: .curve(.named(0)), options: options.rawValue)
        ViewAnimation.run(context) {
            for view in views { view.alpha = 0 }
            parallelAnimations?()
        }
        ViewAnimation.complete(context) { finished in
            for view in views { view.removeFromSuperview() }
            completion?(finished)
        }
    }

    @objc(modifyAnimationsWithRepeatCount:autoreverses:animations:)
    class func modifyAnimations(withRepeatCount count: CGFloat, autoreverses: Bool, animations: () -> Void) {
        guard let outer = ViewAnimation.contexts.last else {
            animations()
            return
        }
        let inner = AnimationContext(duration: outer.duration, delay: outer.delay, timing: outer.timing, options: outer.options)
        inner.suppressed = outer.suppressed
        inner.repeatCount = Float(count)
        inner.autoreverses = autoreverses
        inner.onAnimation = outer.onAnimation
        inner.ownClock = outer.ownClock
        ViewAnimation.run(inner, animations)
        outer.made += inner.made
        outer.touched += inner.touched.filter { view in !outer.touched.contains { $0 === view } }
    }
}

/// The transition animation of a transition option.
@MainActor
private func transitionAnimation(options: UIView.AnimationOptions, duration: TimeInterval) -> CATransition {
    let transition = CATransition()
    transition.duration = duration
    transition.type = .fade
    switch (options.rawValue >> 20) & 0x7 {
    case 1: transition.subtype = .fromLeft
    case 2: transition.subtype = .fromRight
    case 3, 6: transition.subtype = .fromTop
    case 4, 7: transition.subtype = .fromBottom
    default: break
    }
    transition.timingFunction = ViewAnimation.timingFunction(ViewAnimation.curve(options: options.rawValue))
    return transition
}

// MARK: Keyframe animations

@objc(UIViewKeyframeAnimations) @implementation
extension UIView {
    @objc(animateKeyframesWithDuration:delay:options:animations:completion:)
    class func animateKeyframes(withDuration duration: TimeInterval, delay: TimeInterval, options: UIView.KeyframeAnimationOptions,
                                animations: () -> Void, completion: ((Bool) -> Void)?) {
        // The curve is that of the whole, as the options of other animations name it in the bits that are free in these.
        let context = AnimationContext.nested(duration: duration, delay: delay, options: options.rawValue & 0x7_03FF) { _ in .curve(ViewAnimation.curve(options: options.rawValue)) }
        switch (options.rawValue >> 10) & 0x7 {
        case 1: context.keyframeMode = .discrete
        case 2: context.keyframeMode = .paced
        case 3: context.keyframeMode = .cubic
        case 4: context.keyframeMode = .cubicPaced
        default: context.keyframeMode = .linear
        }
        // Changes made outside any keyframe run over the whole duration.
        context.keyframe = (0, 1)
        ViewAnimation.run(context, animations)
        ViewAnimation.complete(context, completion)
    }

    @objc(addKeyframeWithRelativeStartTime:relativeDuration:animations:)
    class func addKeyframe(withRelativeStartTime frameStartTime: Double, relativeDuration frameDuration: Double, animations: () -> Void) {
        guard let context = ViewAnimation.contexts.last, context.keyframe != nil else {
            animations()
            return
        }
        let outer = context.keyframe
        context.keyframe = (max(0, frameStartTime), max(0, frameDuration))
        animations()
        context.keyframe = outer
    }
}

// MARK: The animation API from before blocks

@objc(UIViewAnimationsWithoutBlocks) @implementation
extension UIView {
    @objc(beginAnimations:context:) class func beginAnimations(_ animationID: String?, context: UnsafeMutableRawPointer?) {
        let block = LegacyAnimation(animationID, context)
        ViewAnimation.legacy.append(block)
        ViewAnimation.contexts.append(block.animation)
    }

    @objc class func commitAnimations() {
        guard let block = ViewAnimation.legacy.popLast() else { return }
        ViewAnimation.contexts.removeAll { $0 === block.animation }
        let identifier = block.identifier as NSString?
        if let delegate = block.delegate, let selector = block.willStart, delegate.responds(to: selector) {
            _ = delegate.perform(selector, with: identifier, with: nil)
        }
        ViewAnimation.complete(block.animation) { finished in
            guard let delegate = block.delegate, let selector = block.didStop, delegate.responds(to: selector) else { return }
            _ = delegate.perform(selector, with: identifier, with: NSNumber(value: finished))
        }
    }

    @objc(setAnimationDelegate:) class func setAnimationDelegate(_ delegate: Any?) {
        ViewAnimation.legacy.last?.delegate = delegate as AnyObject?
    }

    @objc(setAnimationWillStartSelector:) class func setAnimationWillStart(_ selector: Selector?) {
        ViewAnimation.legacy.last?.willStart = selector
    }

    @objc(setAnimationDidStopSelector:) class func setAnimationDidStop(_ selector: Selector?) {
        ViewAnimation.legacy.last?.didStop = selector
    }

    @objc(setAnimationDuration:) class func setAnimationDuration(_ duration: TimeInterval) {
        ViewAnimation.legacy.last?.animation.duration = duration
    }

    @objc(setAnimationDelay:) class func setAnimationDelay(_ delay: TimeInterval) {
        ViewAnimation.legacy.last?.animation.delay = delay
    }

    @objc(setAnimationStartDate:) class func setAnimationStart(_ startDate: Date) {
        ViewAnimation.legacy.last?.animation.delay = max(0, startDate.timeIntervalSinceNow)
    }

    @objc(setAnimationCurve:) class func setAnimationCurve(_ curve: UIView.AnimationCurve) {
        ViewAnimation.legacy.last?.animation.timing = .curve(.named(curve.rawValue))
    }

    @objc(setAnimationRepeatCount:) class func setAnimationRepeatCount(_ repeatCount: Float) {
        ViewAnimation.legacy.last?.animation.repeatCount = repeatCount
    }

    @objc(setAnimationRepeatAutoreverses:) class func setAnimationRepeatAutoreverses(_ repeatAutoreverses: Bool) {
        ViewAnimation.legacy.last?.animation.autoreverses = repeatAutoreverses
    }

    @objc(setAnimationBeginsFromCurrentState:) class func setAnimationBeginsFromCurrentState(_ fromCurrentState: Bool) {}

    @objc(setAnimationTransition:forView:cache:) class func setAnimationTransition(_ transition: UIView.AnimationTransition, for view: UIView,
                                                                                  cache: Bool) {
        guard let block = ViewAnimation.legacy.last, transition != .none else { return }
        let options = UIView.AnimationOptions(rawValue: UInt([0, 1, 2, 3, 4][transition.rawValue]) << 20)
        ViewAnimation.add(transitionAnimation(options: options, duration: block.animation.duration), to: view.layer)
        block.animation.made += 1
    }
}

// MARK: Touches, content mode and tint

/// What a view keeps for its appearance, in an object of its own.
final class ViewAppearanceRecord {
    var multipleTouch = false
    var exclusiveTouch = false
    var contentMode = UIView.ContentMode.scaleToFill
    var tint: UIColor?
    var tintMode = UIView.TintAdjustmentMode.automatic
}

private nonisolated(unsafe) var appearanceRecordKey: UInt8 = 0

extension UIView {
    @nonobjc var appearanceRecord: ViewAppearanceRecord {
        if let record = objc_getAssociatedObject(self, &appearanceRecordKey) as? ViewAppearanceRecord { return record }
        let record = ViewAppearanceRecord()
        objc_setAssociatedObject(self, &appearanceRecordKey, record, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return record
    }
}

@objc(UIViewAppearanceCore) @implementation
extension UIView {
    /// Whether the view gets more than one touch at a time.
    @objc(multipleTouchEnabled) var isMultipleTouchEnabled: Bool {
        @objc(isMultipleTouchEnabled) get { appearanceRecord.multipleTouch }
        @objc(setMultipleTouchEnabled:) set { appearanceRecord.multipleTouch = newValue }
    }

    /// Whether a touch on the view keeps other views of the window from getting any, and the other way around.
    @objc(exclusiveTouch) var isExclusiveTouch: Bool {
        @objc(isExclusiveTouch) get { appearanceRecord.exclusiveTouch }
        @objc(setExclusiveTouch:) set { appearanceRecord.exclusiveTouch = newValue }
    }

    @objc var contentMode: UIView.ContentMode {
        get { appearanceRecord.contentMode }
        set {
            appearanceRecord.contentMode = newValue
            if let gravity = UIKitPrivate.ContentMode.gravity(mode: newValue.rawValue) {
                layer.contentsGravity = CALayerContentsGravity(rawValue: gravity)
            }
            layer.needsDisplayOnBoundsChange = newValue == .redraw
        }
    }

    @objc var tintColor: UIColor! {
        get {
            let mode = tintAdjustmentMode
            let base = resolvedTint
            guard mode == .dimmed else { return base }
            var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
            base.getRed(&red, green: &green, blue: &blue, alpha: &alpha)
            let dimmed = ViewInsets.dimmed(red: Double(red), green: Double(green), blue: Double(blue), alpha: Double(alpha))
            return UIColor(white: CGFloat(dimmed.white), alpha: CGFloat(dimmed.alpha))
        }
        set {
            let old = appearanceRecord.tint
            appearanceRecord.tint = newValue
            // Observed: setting a color equal to the one set, or nil where none is, tells nobody.
            if old != newValue { tintChanged(.color) }
        }
    }

    @objc var tintAdjustmentMode: UIView.TintAdjustmentMode {
        get {
            var view: UIView? = self
            while let current = view {
                let mode = current.appearanceRecord.tintMode
                if mode != .automatic { return mode }
                view = current.superview
            }
            return .normal
        }
        set {
            let old = appearanceRecord.tintMode
            appearanceRecord.tintMode = newValue
            if old != newValue { tintChanged(.mode) }
        }
    }

    @objc func tintColorDidChange() {}
}

extension UIView {
    /// The tint before dimming: the first one set on the view or above it, else the system's blue.
    @nonobjc var resolvedTint: UIColor {
        var view: UIView? = self
        while let current = view {
            if let tint = current.appearanceRecord.tint { return tint }
            view = current.superview
        }
        // QUIRK: the tint of a view with none set anywhere above it is the system blue, red 0, green 0.533,
        // blue 1 in sRGB; observed by reading tintColor of a new view on Mac Catalyst 27.0, pinned by
        // testViewTintInheritance.
        return UIColor(red: 0, green: 0x88 / 255.0, blue: 1, alpha: 1)
    }
}

// MARK: Coordinate spaces

@objc(UICoordinateSpace) @implementation
extension UIView {
    @objc(convertPoint:toCoordinateSpace:) func convert(_ point: CGPoint, to coordinateSpace: any UICoordinateSpace) -> CGPoint {
        if let view = coordinateSpace as? UIView { return convert(point, to: view as UIView?) }
        let inRoot = convert(point, to: nil as UIView?)
        return coordinateSpace.convert(inRoot, from: topmost)
    }

    @objc(convertPoint:fromCoordinateSpace:) func convert(_ point: CGPoint, from coordinateSpace: any UICoordinateSpace) -> CGPoint {
        if let view = coordinateSpace as? UIView { return convert(point, from: view as UIView?) }
        let inRoot = coordinateSpace.convert(point, to: topmost)
        return convert(inRoot, from: nil as UIView?)
    }

    @objc(convertRect:toCoordinateSpace:) func convert(_ rect: CGRect, to coordinateSpace: any UICoordinateSpace) -> CGRect {
        if let view = coordinateSpace as? UIView { return convert(rect, to: view as UIView?) }
        let inRoot = convert(rect, to: nil as UIView?)
        return coordinateSpace.convert(inRoot, from: topmost)
    }

    @objc(convertRect:fromCoordinateSpace:) func convert(_ rect: CGRect, from coordinateSpace: any UICoordinateSpace) -> CGRect {
        if let view = coordinateSpace as? UIView { return convert(rect, from: view as UIView?) }
        let inRoot = coordinateSpace.convert(rect, to: topmost)
        return convert(inRoot, from: nil as UIView?)
    }
}
