import Foundation
import CoreGraphics
import QuartzCore
import UIKitPrivate

/// The animations of a change that a finger, and not the clock, moves. Each stands still, goes to where the finger is, and
/// runs on or back from there when it lifts; all else in the window goes on. What is to be called when they are over waits
/// for that.
///
/// QUIRK: those of `UIView`'s blocks are held, each at the finger's share of its own duration and without its delay, in any
/// view; one a program gives a layer itself and a property animator's are not. Going back gives the views the values they
/// had before the completions run. Observed on Mac Catalyst 27.0, pinned by runTransitionCoordinatorTests.
@MainActor
final class HeldTransition {
    /// The one that holds the animations being made.
    private(set) static var making: HeldTransition?

    private struct Held {
        let layer: CALayer
        let key: String
        let animation: CAAnimation
        /// The curve the animation runs on, when it is one from a value to another.
        let curve: TimingCurve?
        let restore: () -> Void
        /// Whether the layer still has it, and not another one under its key.
        var isThere: Bool { layer.animation(forKey: key)?.speed == 0 }
    }

    private var held: [Held] = []
    private var fraction = 0.0
    private var completions: [(after: TimeInterval, curve: TimingCurve?, call: () -> Void)] = []
    private var released = false, over = false

    /// Runs what makes animations, and holds them where the finger is.
    func make(_ animations: () -> Void) {
        let outer = Self.making
        Self.making = self
        animations()
        Self.making = outer
    }

    /// Gives a layer an animation that stands still.
    func add(_ animation: CAAnimation, to layer: CALayer, forKey key: String, on curve: TimingCurve? = nil, restoring restore: @escaping () -> Void) {
        guard !released, !over else { return layer.add(animation, forKey: key) }
        // Where one takes the place of another, the value from before both is the one to go back to.
        let first = held.first { $0.layer === layer && $0.key == key }
        held.removeAll { $0.layer === layer && $0.key == key }
        held.append(Held(layer: layer, key: key, animation: animation, curve: curve, restore: first?.restore ?? restore))
        put(held[held.count - 1], speed: 0)
    }

    /// Keeps what an animation calls once it is over.
    func wait(_ seconds: TimeInterval, _ curve: TimingCurve?, _ completion: @escaping () -> Void) { completions.append((seconds, curve, completion)) }

    /// Shows the animations as far as they are at a share of their duration.
    func move(to fraction: Double) {
        guard !released, !over else { return }
        self.fraction = min(max(fraction, 0), 1)
        for one in held where one.isThere { put(one, speed: 0) }
    }

    /// Where on a curve that takes over a change is that has run to the finger's share of its time on its own curve. One that
    /// has no single curve, as a spring, keeps its time.
    private func place(_ own: TimingCurve?, on rest: TimingCurve?) -> Double {
        guard let own, let rest else { return fraction }
        return rest.time(at: own.value(at: fraction))
    }

    /// Lets the animations run on to their end, or back to their start, and calls what waited for it.
    ///
    /// QUIRK: on a named curve each goes on from where that has the value shown, for the rest of that curve's time. On none,
    /// which is the default, it goes as a critically damped spring that has come to a thousandth of its way in the share of
    /// the time that is left. A speed of 0 is that of 1. Observed with the layers' animations on Mac Catalyst 27.0, pinned
    /// by runInteractiveEndTests.
    func letGo(finishing: Bool, speed: Double, curve: TimingCurve?) {
        guard !released, !over else { return }
        released = true
        let speed = speed > 0 ? speed : 1
        func share(_ place: Double) -> Double { (finishing ? 1 - place : place) / speed }
        held.removeAll { !$0.isThere }
        var longest = 0.0
        for one in held {
            let own = one.curve, place = place(own, on: curve)
            longest = max(longest, one.animation.duration * share(place))
            if own != nil, curve == nil {
                settle(one, finishing: finishing, for: one.animation.duration * share(fraction))
            } else {
                put(one, speed: finishing ? speed : -speed, at: place, on: own == nil ? nil : curve)
            }
        }
        if finishing {
            let calls = completions
            completions = []
            held = []
            for (after, own, call) in calls { DispatchQueue.main.asyncAfter(deadline: .now() + after * share(place(own, on: curve))) { call() } }
        } else {
            for (after, own, _) in completions { longest = max(longest, after * share(place(own, on: curve))) }
            DispatchQueue.main.asyncAfter(deadline: .now() + longest) { self.end(restoring: true) }
        }
    }

    /// Ends what is still held or goes back, for a change that is over before.
    func settle(completed: Bool) { end(restoring: released || !completed) }

    private func end(restoring: Bool) {
        guard !over else { return }
        over = true
        let ended = held, calls = completions
        (held, completions) = ([], [])
        for one in ended { one.layer.removeAnimation(forKey: one.key) }
        if restoring { UIView.performWithoutAnimation { for one in ended.reversed() { one.restore() } } }
        for (_, _, call) in calls { call() }
    }

    /// Gives the layer the animation from where it is, at a speed, and on another curve if there is one.
    private func put(_ one: Held, speed: Double, at place: Double? = nil, on curve: TimingCurve? = nil) {
        guard let copy = one.animation.copy() as? CAAnimation else { return }
        copy.speed = Float(speed)
        copy.beginTime = 0
        copy.timeOffset = (place ?? fraction) * copy.duration
        if let curve { copy.timingFunction = ViewAnimation.timingFunction(curve) }
        if speed <= 0 {
            copy.fillMode = .both
            copy.isRemovedOnCompletion = false
        }
        one.layer.add(copy, forKey: one.key)
    }

    /// Gives the layer a spring from the value it shows to the one it had or is to have.
    private func settle(_ one: Held, finishing: Bool, for seconds: TimeInterval) {
        guard seconds > 0, let old = one.animation as? CABasicAnimation, let path = old.keyPath, let own = one.curve else {
            return put(one, speed: finishing ? 1 : -1)
        }
        // A critically damped spring is within a thousandth after 9.2334 of its own units of time.
        let spring = CASpringAnimation(keyPath: path), rate = 9.2334 / seconds, end = old.toValue ?? one.layer.value(forKeyPath: path)
        (spring.mass, spring.stiffness, spring.damping) = (1, rate * rate, 2 * rate)
        spring.fromValue = Self.between(old.fromValue, end, own.value(at: fraction)) ?? one.layer.presentation()?.value(forKeyPath: path) ?? old.fromValue
        spring.toValue = finishing ? old.toValue : old.fromValue
        (spring.duration, spring.fillMode, spring.isRemovedOnCompletion) = (seconds, .both, finishing)
        one.layer.add(spring, forKey: one.key)
    }

    /// The value at a share of the way between two numbers, points, sizes or rectangles.
    private static func between(_ old: Any?, _ new: Any?, _ share: Double) -> Any? {
        func mix(_ a: CGFloat, _ b: CGFloat) -> CGFloat { a + (b - a) * share }
        guard let old = old as? NSValue, let new = new as? NSValue else { return nil }
        if let old = old as? NSNumber, let new = new as? NSNumber { return NSNumber(value: old.doubleValue + (new.doubleValue - old.doubleValue) * share) }
        guard String(cString: old.objCType) == String(cString: new.objCType) else { return nil }
        switch String(cString: old.objCType) {
        case let type where type.hasPrefix("{CGPoint="):
            let (a, b) = (old.cgPointValue, new.cgPointValue)
            return NSValue(cgPoint: CGPoint(x: mix(a.x, b.x), y: mix(a.y, b.y)))
        case let type where type.hasPrefix("{CGSize="):
            let (a, b) = (old.cgSizeValue, new.cgSizeValue)
            return NSValue(cgSize: CGSize(width: mix(a.width, b.width), height: mix(a.height, b.height)))
        case let type where type.hasPrefix("{CGRect="):
            let (a, b) = (old.cgRectValue, new.cgRectValue)
            return NSValue(cgRect: CGRect(x: mix(a.minX, b.minX), y: mix(a.minY, b.minY), width: mix(a.width, b.width), height: mix(a.height, b.height)))
        default:
            return nil
        }
    }
}
