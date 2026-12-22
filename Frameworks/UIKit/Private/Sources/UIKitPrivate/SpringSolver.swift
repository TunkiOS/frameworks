#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

// A mass on a spring with damping, pulled from 0 to 1: the motion of a
// spring animation, found in closed form.

public struct SpringSolver {
    public var mass: Double
    public var stiffness: Double
    public var damping: Double
    public var velocity: Double
    public var allowsOverdamping: Bool

    /// Undamped angular frequency.
    private var omega: Double { (stiffness / mass).squareRoot() }
    /// The damping ratio: 1 is critical, under 1 oscillates.
    public var ratio: Double { damping / (2 * (stiffness * mass).squareRoot()) }

    public init(mass: Double, stiffness: Double, damping: Double, velocity: Double, allowsOverdamping: Bool) {
        self.mass = max(mass, 1e-6)
        self.stiffness = max(stiffness, 1e-6)
        self.damping = max(damping, 0)
        self.velocity = velocity
        self.allowsOverdamping = allowsOverdamping
    }

    /// The remaining distance to the end at a time, starting from 1.
    private func remaining(at t: Double) -> Double {
        let w = omega
        var z = ratio
        if !allowsOverdamping { z = min(z, 1) }
        if z < 1 {
            let damped = w * (1 - z * z).squareRoot()
            return exp(-z * w * t) * (cos(damped * t) + (z * w - velocity) / damped * sin(damped * t))
        }
        if z == 1 { return exp(-w * t) * (1 + (w - velocity) * t) }
        // Two decaying exponentials whose weights fit the start and the velocity.
        let root = w * (z * z - 1).squareRoot()
        let (r1, r2) = (-z * w + root, -z * w - root)
        let a = (-velocity - r2) / (r1 - r2)
        return a * exp(r1 * t) + (1 - a) * exp(r2 * t)
    }

    /// How far along the way from 0 to 1 the spring is, `t` seconds after it was let go.
    public func progress(at t: Double) -> Double { 1 - remaining(at: max(t, 0)) }

    /// How long until the spring stays within a thousandth of its end.
    ///
    /// QUIRK: read off `settlingDuration` of the system's spring
    /// animation for a range of mass, stiffness, damping and velocity
    /// (macOS 27.0, a throwaway program): an oscillating spring settles at
    /// `ln((1 + |zeta*w - v| / wd) / 0.001) / (zeta*w)`; a critically
    /// damped one (which includes one held there by `allowsOverdamping`
    /// being off) at the time its distance last crosses a thousandth,
    /// rounded up to a tenth of a second; no damping never settles
    /// (`Float.greatestFiniteMagnitude`), infinite damping at once. The
    /// system's figures for a spring allowed to be overdamped do not follow
    /// that rule (they fall again as the damping grows) and are not
    /// reproduced: those use the same crossing as the critical case.
    /// Pinned by `springs()` in AnimationTests.swift.
    public var settlingDuration: Double {
        if damping == 0 { return Double(Float.greatestFiniteMagnitude) }
        if damping.isInfinite { return 0 }
        let w = omega
        var z = ratio
        if !allowsOverdamping { z = min(z, 1) }
        let threshold = 0.001
        if z < 1 {
            let damped = w * (1 - z * z).squareRoot()
            let amplitude = 1 + abs(z * w - velocity) / damped
            return log(amplitude / threshold) / (z * w)
        }
        // Find a time past which the distance is below the threshold, then
        // look back from there for the last time it is above it.
        // The most the distance can be at a time: a critical spring's is a
        // polynomial times a decaying exponential; a heavier one's is two
        // decaying exponentials, no more than the sum of their weights
        // times the slower one.
        let root = w * (z * z - 1).squareRoot()
        let (slow, fast) = (-z * w + root, -z * w - root)
        let weight = (-velocity - fast) / (slow - fast)
        func bound(_ t: Double) -> Double {
            z == 1 ? (1 + abs(w - velocity) * t) * exp(-w * t) : (abs(weight) + abs(1 - weight)) * exp(slow * t)
        }
        var high = 1.0 / w
        while bound(high) > threshold, high < 1e6 { high *= 2 }
        var low = 0.0
        let step = high / 2000
        var t = high
        while t > 0 {
            if abs(remaining(at: t)) > threshold { low = t; break }
            t -= step
        }
        var hi = low + step
        for _ in 0..<50 {
            let mid = (low + hi) / 2
            if abs(remaining(at: mid)) > threshold { low = mid } else { hi = mid }
        }
        return (hi * 10 - 1e-9).rounded(.up) / 10
    }

    /// Seconds of one swing with no damping: 2 pi over the angular frequency.
    public var perceptualDuration: Double { 2 * Double.pi / omega }

    /// 1 minus the damping ratio while it oscillates; past critical, the
    /// ratio's reciprocal minus 1, which is negative.
    public var bounce: Double { ratio < 1 ? 1 - ratio : 1 / ratio - 1 }

    /// The spring that takes `duration` for a swing with a given bounce:
    /// unit mass, and the damping ratio read back from the bounce.
    public static func perceptual(duration: Double, bounce: Double) -> SpringSolver {
        let d = max(duration, 1e-6)
        let stiffness = pow(2 * Double.pi / d, 2)
        let b = min(max(bounce, -1), 1)
        let ratio = b >= 0 ? 1 - b : 1 / (1 + b)
        let damping = b <= -1 ? Double.infinity : 4 * Double.pi * ratio / d
        return SpringSolver(mass: 1, stiffness: stiffness, damping: damping, velocity: 0, allowsOverdamping: true)
    }
}

extension SpringSolver {
    /// The spring UIKit's older spring animations use: unit mass, the given
    /// damping ratio (at most critical) and initial velocity, and the
    /// stiffness at which it comes within a thousandth of its end after
    /// `duration`.
    ///
    /// QUIRK: the angular frequency w is the one for which, at the duration
    /// d, `exp(-zeta*w*d) * |zeta*w - v| / wd` is 0.001 while the spring
    /// oscillates (wd being the damped frequency), and
    /// `exp(-w*d) * (1 + (w - v)*d)` is 0.001 when it is critically damped;
    /// a ratio above 1 counts as 1. Read off the stiffness and damping of
    /// the animations `animateWithDuration:delay:usingSpringWithDamping:…`
    /// adds, for ratios from 0.1 to 1.5, durations from 0.5 to 2 and
    /// velocities 0 and 2, on Mac Catalyst 27.0; pinned by
    /// `springForDuration` in UIKitPrivateTests.
    public static func forDuration(_ duration: Double, dampingRatio: Double, velocity: Double) -> SpringSolver {
        let d = max(duration, 1e-6)
        let z = min(max(dampingRatio, 1e-6), 1)
        func residual(_ w: Double) -> Double {
            if z < 1 {
                let damped = w * (1 - z * z).squareRoot()
                return exp(-z * w * d) * abs(z * w - velocity) / damped - 0.001
            }
            return exp(-w * d) * (1 + (w - velocity) * d) - 0.001
        }
        // The fastest spring still short of the target: scan up the frequencies for the last one above it, then narrow
        // down between it and the next. (With a velocity the residual can dip below the target at a slow spring too.)
        var low = 1e-3 / d, high = low
        var w = low
        while w < 1e7 / d {
            let next = w * 1.05
            if residual(w) > 0, residual(next) <= 0 { (low, high) = (w, next) }
            w = next
        }
        for _ in 0..<200 {
            let mid = (low + high) / 2
            if residual(mid) > 0 { low = mid } else { high = mid }
        }
        w = (low + high) / 2
        return SpringSolver(mass: 1, stiffness: w * w, damping: 2 * z * w, velocity: velocity, allowsOverdamping: true)
    }
}
