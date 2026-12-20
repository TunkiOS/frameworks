import Foundation

// The clock of an animation: how a time of its parent turns into a place in
// one pass of the animation. Everything here is a pure function of the
// settings and the time, so it can be checked with chosen times.

/// The timing settings of one animation, copied out of it.
public struct AnimationTiming {
    public var beginTime: Double = 0
    public var duration: Double = 0
    public var speed: Float = 1
    public var timeOffset: Double = 0
    public var repeatCount: Float = 0
    public var repeatDuration: Double = 0
    public var autoreverses = false
    public var fillMode = "removed"

    public init() {}

    /// The length of a pass out and, when reversing, back.
    public func cycle(duration d: Double) -> Double { d * (autoreverses ? 2 : 1) }

    /// How long the animation is active, in its own time, for a pass of
    /// `d` seconds: a repeat duration wins over a count, and a count of
    /// zero is one pass.
    public func activeDuration(duration d: Double) -> Double {
        if repeatDuration > 0 { return repeatDuration }
        let count = repeatCount > 0 ? Double(repeatCount) : 1
        return count.isInfinite ? .infinity : cycle(duration: d) * count
    }

    /// The animation's own time at a time of its parent's clock.
    public func localTime(at parentTime: Double) -> Double {
        (parentTime - beginTime) * Double(speed) + timeOffset
    }

    /// The time of the parent's clock when the animation ends; infinity
    /// when it never does (it repeats for ever, or does not move forward).
    public func endTime(duration d: Double) -> Double {
        let rate = Double(speed)
        guard rate > 0 else { return .infinity }
        return beginTime + max(activeDuration(duration: d) - timeOffset, 0) / rate
    }

    /// How far through a pass the animation is at a time of its parent's
    /// clock, 0 to 1 and counting back down on a reversed pass; nil when it
    /// has no effect then. `holdsEnd` makes the end count as a time at
    /// which the animation still has effect, which an animation inside a
    /// group needs while the group is still running.
    public func progress(at parentTime: Double, duration d: Double, holdsEnd: Bool = false) -> Double? {
        let fillsBackwards = fillMode == "backwards" || fillMode == "both"
        var fillsForwards = fillMode == "forwards" || fillMode == "both"
        var t = localTime(at: parentTime)
        guard d > 0 else { return t >= 0 || fillsBackwards ? 1 : nil }
        let cycle = cycle(duration: d)
        let total = activeDuration(duration: d)
        if holdsEnd, t <= total + 1e-9 { fillsForwards = true }
        if t < 0 {
            guard fillsBackwards else { return nil }
            t = 0
        }
        if t >= total {
            guard fillsForwards else { return nil }
            // The end of the last pass: back at the start if it was a reversed one.
            let passes = total / cycle
            if passes == passes.rounded(.down) { return autoreverses ? 0 : 1 }
            t = total
        }
        let within = t.truncatingRemainder(dividingBy: cycle)
        return within <= d ? within / d : (2 * d - within) / d
    }

    /// How many whole passes have been completed at a time of the
    /// parent's clock, for cumulative animations; passes are counted
    /// to where the animation ends.
    public func completedPasses(at parentTime: Double, duration d: Double) -> Double {
        guard d > 0 else { return 0 }
        let t = min(max(localTime(at: parentTime), 0), activeDuration(duration: d))
        return (t / cycle(duration: d)).rounded(.down)
    }
}
