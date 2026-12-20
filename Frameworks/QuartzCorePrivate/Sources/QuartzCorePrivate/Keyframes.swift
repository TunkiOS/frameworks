import CoreGraphics
import Foundation

// Where a keyframe animation is at a fraction of its pass, from its
// calculation mode, key times, and the pacing of each stretch.

public struct KeyframeSolver {
    public var mode: String
    public var keyTimes: [Double]
    /// How each stretch between two stops is eased; a stretch without one is not.
    public var easing: [(Double) -> Double]
    public var tension: [Double] = []
    public var continuity: [Double] = []
    public var bias: [Double] = []

    public init(mode: String, keyTimes: [Double], easing: [(Double) -> Double], tension: [Double] = [],
                continuity: [Double] = [], bias: [Double] = []) {
        (self.mode, self.keyTimes, self.easing) = (mode, keyTimes, easing)
        (self.tension, self.continuity, self.bias) = (tension, continuity, bias)
    }

    /// The stretch a fraction falls in and how far through it, clamped to 0...1.
    private func locate(_ f: Double, times: [Double]) -> (segment: Int, local: Double)? {
        guard times.count > 1, f > times[0] else { return nil }
        guard let segment = (0..<times.count - 1).first(where: { f <= times[$0 + 1] }) else { return nil }
        let span = times[segment + 1] - times[segment]
        let local = span > 0 ? (f - times[segment]) / span : 1
        return (segment, min(max(local, 0), 1))
    }

    private func eased(_ local: Double, in segment: Int) -> Double {
        segment < easing.count ? easing[segment](local) : local
    }

    /// The times of `count` stops: the key times if they match, else evenly spread.
    private func times(count: Int) -> [Double] {
        if keyTimes.count == count { return keyTimes }
        return (0..<count).map { Double($0) / Double(count - 1) }
    }

    // MARK: Values

    public func value(among values: [AnimatedValue], at f: Double) -> AnimatedValue? {
        guard let first = values.first else { return nil }
        guard values.count > 1 else { return first }
        let n = values.count
        if mode == "discrete" { return values[discreteIndex(count: n, f)] }
        let paced = mode == "paced" || mode == "cubicPaced"
        let stops = paced ? pacedTimes(values) : times(count: n)
        guard let (segment, local) = locate(f, times: stops) else { return f <= stops[0] ? first : values.last }
        let u = paced ? local : eased(local, in: segment)
        if mode == "cubic" || mode == "cubicPaced", let curved = cubic(values, segment, u) { return curved }
        return AnimatedValue.interpolate(values[segment], values[segment + 1], u)
    }

    /// Which value shows with stepped animation. Key times may be one
    /// more than the values, each value lasting from its time to the next
    /// (one whose stretch is empty never shows); otherwise a value lasts
    /// from its time to the next, spread evenly when none are given.
    private func discreteIndex(count n: Int, _ f: Double) -> Int {
        if keyTimes.count == n + 1 {
            return (0..<n).last { keyTimes[$0] <= f && keyTimes[$0] < keyTimes[$0 + 1] } ?? 0
        }
        let stops = keyTimes.count == n ? keyTimes : (0..<n).map { Double($0) / Double(n) }
        return min(stops.lastIndex { $0 <= f } ?? 0, n - 1)
    }

    /// Stop times for pacing: spread over the whole pass in proportion
    /// to how far apart consecutive values are.
    private func pacedTimes(_ values: [AnimatedValue]) -> [Double] {
        var distances = [0.0]
        for i in 1..<values.count { distances.append(distances[i - 1] + values[i - 1].distance(to: values[i])) }
        guard let total = distances.last, total > 0 else { return times(count: values.count).map { _ in 0 } }
        return distances.map { $0 / total }
    }

    /// A smooth curve through the values: each stretch is a Hermite curve
    /// whose tangents at the ends come from the neighbouring values, as
    /// adjusted by the tension, continuity and bias of each value.
    private func cubic(_ values: [AnimatedValue], _ segment: Int, _ u: Double) -> AnimatedValue? {
        guard values.allSatisfy({ $0.isNumeric && $0.scalars.count == values[0].scalars.count }) else { return nil }
        let n = values.count
        func parameter(_ list: [Double], _ i: Int) -> Double { i < list.count ? list[i] : 0 }
        func point(_ i: Int) -> [Double] { values[i].scalars }
        func difference(_ a: [Double], _ b: [Double]) -> [Double] { zip(a, b).map { $0 - $1 } }
        // The step into a value and out of it; at the ends, the one step there is.
        func into(_ i: Int) -> [Double] { i > 0 ? difference(point(i), point(i - 1)) : difference(point(1), point(0)) }
        func out(_ i: Int) -> [Double] { i < n - 1 ? difference(point(i + 1), point(i)) : difference(point(n - 1), point(n - 2)) }
        func tangent(_ i: Int, incoming: Bool) -> [Double] {
            let (t, c, b) = (parameter(tension, i), parameter(continuity, i), parameter(bias, i))
            let toward = (1 - t) * (1 + b) * (incoming ? 1 + c : 1 - c) / 2
            let away = (1 - t) * (1 - b) * (incoming ? 1 - c : 1 + c) / 2
            return zip(into(i), out(i)).map { toward * $0 + away * $1 }
        }
        let (p0, p1) = (point(segment), point(segment + 1))
        let m0 = tangent(segment, incoming: false)
        let m1 = tangent(segment + 1, incoming: true)
        let (u2, u3) = (u * u, u * u * u)
        let (h00, h10, h01, h11) = (2 * u3 - 3 * u2 + 1, u3 - 2 * u2 + u, -2 * u3 + 3 * u2, u3 - u2)
        var result = values[segment]
        result.scalars = (0..<p0.count).map { h00 * p0[$0] + h10 * m0[$0] + h01 * p1[$0] + h11 * m1[$0] }
        return result
    }

    // MARK: Paths

    /// The point of a path at a fraction. Paced animations go by length;
    /// the others treat each stop as a keyframe and follow the path's own
    /// line or curve between two.
    public func point(along track: PathTrack, at f: Double) -> CGPoint {
        if mode == "paced" || mode == "cubicPaced" { return track.point(atFraction: f) }
        let n = track.stopCount
        guard n > 1 else { return track.origin }
        if mode == "discrete" { return track.stop(discreteIndex(count: n, f)) }
        let stops = times(count: n)
        guard let (segment, local) = locate(f, times: stops) else { return f <= stops[0] ? track.origin : track.stop(n - 1) }
        return track.point(inPiece: segment, at: eased(local, in: segment))
    }
}
