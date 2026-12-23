import Foundation

/// How a fraction of an animation's time becomes a fraction of its change.
public enum TimingCurve: Equatable, Sendable {

    case linear, easeIn, easeOut, easeInEaseOut

    /// A cubic curve from (0, 0) to (1, 1) with two control points.
    case bezier(Double, Double, Double, Double)

    /// The curve of an action's timing mode: 0 linear, 1 ease in, 2 ease out, 3 both.
    public init(mode: Int) {
        self = switch mode {
        case 1: .easeIn
        case 2: .easeOut
        case 3: .easeInEaseOut
        default: .linear
        }
    }

    /// The curve at a fraction of the time. The eased modes are cubic: in is 2t² - t³, out is its mirror image, and
    /// both is 3t² - 2t³, as actions move on macOS 27.
    public func value(at time: Double) -> Double {
        let t = min(max(time, 0), 1)
        switch self {
        case .linear: return t
        case .easeIn: return t * t * (2 - t)
        case .easeOut: return 1 - (1 - t) * (1 - t) * (1 + t)
        case .easeInEaseOut: return t * t * (3 - 2 * t)
        case .bezier(let x1, let y1, let x2, let y2):
            func curve(_ a: Double, _ b: Double, _ s: Double) -> Double {
                3 * a * s * (1 - s) * (1 - s) + 3 * b * s * s * (1 - s) + s * s * s
            }
            var low = 0.0, high = 1.0
            for _ in 0..<40 {
                let middle = (low + high) / 2
                if curve(x1, x2, middle) < t { low = middle } else { high = middle }
            }
            return curve(y1, y2, (low + high) / 2)
        }
    }
}

/// Where an animation is at a time.
public struct AnimationClock: Equatable, Sendable {

    /// Seconds one pass takes.
    public var duration: Double

    /// How many passes there are; 0 is one.
    public var repeatCount: Double = 0

    /// Whether each pass goes back again.
    public var autoreverses = false

    /// Seconds before the first pass.
    public var delay: Double = 0

    /// Where in the first pass it starts.
    public var timeOffset: Double = 0

    public var fillsForward = false
    public var fillsBackward = false

    public init(duration: Double) { self.duration = duration }

    /// What an animation does at a moment.
    public enum Moment: Equatable, Sendable {
        /// It shows nothing: it hasn't started, or it's over.
        case waiting, over
        /// It shows a fraction of its change, in a pass counted from 0.
        case playing(fraction: Double, pass: Int)
        /// It's over, and keeps showing where it ended.
        case holding(fraction: Double)
    }

    /// Seconds from the start to the end, without the delay.
    public var activeDuration: Double {
        let passes = repeatCount > 0 ? repeatCount : 1
        return duration * passes * (autoreverses ? 2 : 1)
    }

    /// Where the animation is, seconds after it was started.
    public func moment(at time: Double) -> Moment {
        let time = time - delay
        if time < 0 { return fillsBackward ? .playing(fraction: fraction(at: 0).0, pass: 0) : .waiting }
        guard duration > 0, time < activeDuration else {
            guard fillsForward else { return .over }
            return .holding(fraction: autoreverses ? 0 : endFraction)
        }
        let (fraction, pass) = fraction(at: time)
        return .playing(fraction: fraction, pass: pass)
    }

    private var endFraction: Double {
        let passes = repeatCount > 0 ? repeatCount : 1
        let part = passes.truncatingRemainder(dividingBy: 1)
        return part > 0 ? part : 1
    }

    private func fraction(at time: Double) -> (Double, Int) {
        guard duration > 0 else { return (1, 0) }
        let position = (time + timeOffset) / duration
        let pass = Int(min(position.rounded(.down), 1e9))
        let part = position - position.rounded(.down)
        guard autoreverses else { return (part, pass) }
        return (pass % 2 == 1 ? 1 - part : part, pass / 2)
    }
}

/// Which two keyframes a moment is between.
public enum Keyframes {

    /// The index of the keyframe before a fraction of the time, and how far on the way to the next it is. Keyframes
    /// without times are evenly apart; a discrete animation's last for equal parts.
    public static func position(at fraction: Double, count: Int, times: [Double]?, isDiscrete: Bool) -> (index: Int, part: Double) {
        guard count > 1 else { return (0, 0) }
        let t = min(max(fraction, 0), 1)
        if isDiscrete {
            if let times, times.count >= count {
                return (max((times.prefix(count).lastIndex { $0 <= t }) ?? 0, 0), 0)
            }
            return (min(Int(t * Double(count)), count - 1), 0)
        }
        guard let times, times.count == count else {
            let position = t * Double(count - 1)
            let index = min(Int(position), count - 2)
            return (index, position - Double(index))
        }
        guard t > times[0] else { return (0, 0) }
        guard t < times[count - 1] else { return (count - 2, 1) }
        let next = times.firstIndex { $0 > t } ?? count - 1
        let span = times[next] - times[next - 1]
        return (next - 1, span > 0 ? (t - times[next - 1]) / span : 1)
    }
}
