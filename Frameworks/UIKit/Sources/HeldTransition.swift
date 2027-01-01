import Foundation
import CoreGraphics
import QuartzCore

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
        let restore: () -> Void
        /// Whether the layer still has it, and not another one under its key.
        var isThere: Bool { layer.animation(forKey: key)?.speed == 0 }
    }

    private var held: [Held] = []
    private var fraction = 0.0
    private var completions: [(after: TimeInterval, call: () -> Void)] = []
    private var released = false, over = false

    /// Runs what makes animations, and holds them where the finger is.
    func make(_ animations: () -> Void) {
        let outer = Self.making
        Self.making = self
        animations()
        Self.making = outer
    }

    /// Gives a layer an animation that stands still.
    func add(_ animation: CAAnimation, to layer: CALayer, forKey key: String, restoring restore: @escaping () -> Void) {
        guard !released, !over else { return layer.add(animation, forKey: key) }
        // Where one takes the place of another, the value from before both is the one to go back to.
        let first = held.first { $0.layer === layer && $0.key == key }
        held.removeAll { $0.layer === layer && $0.key == key }
        held.append(Held(layer: layer, key: key, animation: animation, restore: first?.restore ?? restore))
        put(held[held.count - 1], speed: 0)
    }

    /// Keeps what an animation calls once it is over.
    func wait(_ seconds: TimeInterval, _ completion: @escaping () -> Void) { completions.append((seconds, completion)) }

    /// Shows the animations as far as they are at a share of their duration.
    func move(to fraction: Double) {
        guard !released, !over else { return }
        self.fraction = min(max(fraction, 0), 1)
        for one in held where one.isThere { put(one, speed: 0) }
    }

    /// Lets the animations run on to their end, or back to their start, and calls what waited for it.
    func letGo(finishing: Bool, speed: Double) {
        guard !released, !over else { return }
        released = true
        let speed = speed > 0 ? speed : 1, share = (finishing ? 1 - fraction : fraction) / speed
        held.removeAll { !$0.isThere }
        for one in held { put(one, speed: finishing ? speed : -speed) }
        if finishing {
            let calls = completions
            completions = []
            held = []
            for (after, call) in calls { DispatchQueue.main.asyncAfter(deadline: .now() + after * share) { call() } }
        } else {
            let longest = max(held.map(\.animation.duration).max() ?? 0, completions.map(\.after).max() ?? 0)
            DispatchQueue.main.asyncAfter(deadline: .now() + longest * share) { self.end(restoring: true) }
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
        for (_, call) in calls { call() }
    }

    /// Gives the layer the animation from where it is, at a speed.
    private func put(_ one: Held, speed: Double) {
        guard let copy = one.animation.copy() as? CAAnimation else { return }
        copy.speed = Float(speed)
        copy.beginTime = 0
        copy.timeOffset = fraction * copy.duration
        if speed <= 0 {
            copy.fillMode = .both
            copy.isRemovedOnCompletion = false
        }
        one.layer.add(copy, forKey: one.key)
    }
}
