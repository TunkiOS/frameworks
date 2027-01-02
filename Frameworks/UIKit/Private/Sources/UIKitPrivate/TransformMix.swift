import Foundation

/// The transform part of the way from one to another, as sixteen numbers by rows.
///
/// Two transforms in the plane are taken apart into lengths, a slant, an angle and a place, so that a half turn goes round
/// and does not fold up; any others are mixed number by number.
public enum TransformMix {
    private struct Parts {
        var along = 0.0, across = 0.0, slant = 0.0, angle = 0.0, x = 0.0, y = 0.0

        init?(_ m: [Double]) {
            let rest = [m[2], m[3], m[6], m[7], m[8], m[9], m[10] - 1, m[11], m[14], m[15] - 1]
            along = (m[0] * m[0] + m[1] * m[1]).squareRoot()
            guard rest.allSatisfy({ $0 == 0 }), along > 0 else { return nil }
            angle = atan2(m[1], m[0])
            slant = (m[0] * m[4] + m[1] * m[5]) / along
            across = (m[0] * m[5] - m[1] * m[4]) / along
            (x, y) = (m[12], m[13])
        }

        var numbers: [Double] {
            let (c, s) = (cos(angle), sin(angle))
            return [along * c, along * s, 0, 0, slant * c - across * s, slant * s + across * c, 0, 0, 0, 0, 1, 0, x, y, 0, 1]
        }
    }

    /// The transform at a share of the way, `from` at 0 and `to` at 1.
    public static func mix(_ from: [Double], _ to: [Double], _ share: Double) -> [Double] {
        func between(_ a: Double, _ b: Double) -> Double { a + (b - a) * share }
        guard from.count == 16, to.count == 16, var made = Parts(from), let end = Parts(to) else {
            return zip(from, to).map { between($0, $1) }
        }
        // The shorter way round.
        let turn = (end.angle - made.angle).remainder(dividingBy: 2 * .pi)
        made.angle += turn * share
        (made.along, made.across, made.slant) = (between(made.along, end.along), between(made.across, end.across), between(made.slant, end.slant))
        (made.x, made.y) = (between(made.x, end.x), between(made.y, end.y))
        return made.numbers
    }
}
