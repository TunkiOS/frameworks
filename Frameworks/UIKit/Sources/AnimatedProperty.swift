import UIKitPrivate
import Foundation
import CoreGraphics
import QuartzCore

/// A change of a layer's key that a block of an animator made.
struct LayerChange {
    let layer: CALayer
    let key: String
    /// What the layer showed, and its value, before the change.
    let shown: Any?, old: Any?
    /// The keyframes or the transition it is shown with; nil for a plain change.
    var animation: CAAnimation?
    /// What gives the view the value from before.
    let restore: () -> Void
    /// The innermost block it was made in.
    let context: AnimationContext
}

/// What a block inside an animator's asks for in place of the animator's own duration and curve.
struct OwnTiming {
    var duration: Double?
    var timing: AnimationTiming?
    var repeats = false
    var autoreverses = false

    var isPlain: Bool { duration == nil && timing == nil && !repeats }
}

/// One property an animator moves: the layer and its key, how it moves, and the keys its animations are under now.
struct AnimatedProperty {
    enum Motion {
        case change([AnimatedChange])
        case frames(CAKeyframeAnimation)
        case transition(CATransition)
    }

    let layer: CALayer
    let key: String
    var motion: Motion
    /// What gives the view the value from before.
    let restore: () -> Void
    /// The share of the whole that passes before it starts.
    var delay: CGFloat = 0
    var own = OwnTiming()
    /// What tells the completions of the blocks it was made in.
    var ends: [AnimationEnd] = []
    var keys: [String] = []
    /// How far it was when the animator was paused, where the animator's own place does not say that.
    var stood: CGFloat?

    /// How far it is where the whole is at a place.
    func place(_ whole: CGFloat) -> CGFloat { delay < 1 ? max(0, (whole - delay) / (1 - delay)) : whole < 1 ? 0 : 1 }

    /// How long it runs when the animator starts it, in an animation of a length.
    func length(in whole: Double) -> Double { own.duration ?? whole * Double(1 - delay) }

    /// When it is over then, and whether that is before the animator takes it off.
    func end(in whole: Double) -> Double { whole * Double(delay) + length(in: whole) }
    func runsOut(in whole: Double) -> Bool { !own.repeats && delay < 1 && end(in: whole) <= whole + 1e-6 }

    /// How far it is some time after the animator started it.
    func place(after seconds: Double, in whole: Double, _ timing: AnimationTiming) -> CGFloat {
        let length = length(in: whole), passed = seconds - whole * Double(delay)
        guard passed > 0, delay < 1 else { return 0 }
        guard length > 0 else { return 1 }
        var share = passed / length
        if own.repeats {
            let isBack = own.autoreverses && Int(share) % 2 == 1
            share -= share.rounded(.down)
            if isBack { share = 1 - share }
        }
        return CGFloat((own.timing ?? timing).progress(at: share, duration: length))
    }
}

extension CAKeyframeAnimation {
    /// The keyframes between two places of the whole, from the first to the second, which may be the earlier one.
    func part(from start: Double, to end: Double) -> CAKeyframeAnimation {
        let part = copy() as! CAKeyframeAnimation
        var frames = Array(zip((keyTimes ?? []).map(\.doubleValue), values ?? []))
        guard let first = frames.first, let last = frames.last else { return part }
        if first.0 > 0 { frames.insert((0, first.1), at: 0) }
        if last.0 < 1 { frames.append((1, last.1)) }
        if start != 0 || end != 1 {
            func value(at time: Double) -> Any {
                let index = frames.lastIndex { $0.0 <= time } ?? 0
                guard index + 1 < frames.count, calculationMode != .discrete else { return frames[index].1 }
                let (from, to) = (frames[index], frames[index + 1])
                return interpolate(from.1, to.1, (time - from.0) / (to.0 - from.0)) ?? from.1
            }
            let between = frames.filter { $0.0 > min(start, end) && $0.0 < max(start, end) }
            let length = end - start
            frames = [(0, value(at: start))] + (length < 0 ? between.reversed() : between).map { (($0.0 - start) / length, $0.1) } + [(1, value(at: end))]
        }
        part.keyTimes = frames.map { NSNumber(value: $0.0) }
        part.values = frames.map(\.1)
        return part
    }
}
