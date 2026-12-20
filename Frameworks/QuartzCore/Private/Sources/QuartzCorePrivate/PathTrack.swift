import CoreGraphics
import Foundation

// A path read as a track to travel along: one stop for the start and one
// for the end of each piece of the path, so that an animation along it
// can treat the stops as keyframes, or move at one speed over its length.

public struct PathTrack {
    /// One piece of the path, from where the previous one ended.
    public struct Piece {
        public enum Shape { case jump, line, quad, cubic }
        public var shape: Shape
        public var start: CGPoint
        public var control1: CGPoint
        public var control2: CGPoint
        public var end: CGPoint
        /// How long the piece is, found by walking points along it.
        public var length: Double = 0

        public func point(at u: Double) -> CGPoint {
            let t = CGFloat(u)
            switch shape {
            case .jump: return u >= 1 ? end : start
            case .line: return CGPoint(x: start.x + (end.x - start.x) * t, y: start.y + (end.y - start.y) * t)
            case .quad:
                let v = 1 - t
                return CGPoint(x: v * v * start.x + 2 * v * t * control1.x + t * t * end.x,
                               y: v * v * start.y + 2 * v * t * control1.y + t * t * end.y)
            case .cubic:
                let v = 1 - t
                let (a, b, c, d) = (v * v * v, 3 * v * v * t, 3 * v * t * t, t * t * t)
                return CGPoint(x: a * start.x + b * control1.x + c * control2.x + d * end.x,
                               y: a * start.y + b * control1.y + c * control2.y + d * end.y)
            }
        }
    }

    public private(set) var pieces: [Piece] = []
    /// Where the path begins.
    public private(set) var origin = CGPoint.zero

    public init(_ path: CGPath) {
        var subpathStart = CGPoint.zero
        var current = CGPoint.zero
        var started = false
        path.applyWithBlock { pointer in
            let element = pointer.pointee
            let p = element.points
            switch element.type {
            case .moveToPoint:
                if started { pieces.append(Piece(shape: .jump, start: current, control1: current, control2: current, end: p[0])) }
                else { origin = p[0]; started = true }
                subpathStart = p[0]
                current = p[0]
            case .addLineToPoint:
                pieces.append(Piece(shape: .line, start: current, control1: current, control2: p[0], end: p[0]))
                current = p[0]
            case .addQuadCurveToPoint:
                pieces.append(Piece(shape: .quad, start: current, control1: p[0], control2: p[0], end: p[1]))
                current = p[1]
            case .addCurveToPoint:
                pieces.append(Piece(shape: .cubic, start: current, control1: p[0], control2: p[1], end: p[2]))
                current = p[2]
            case .closeSubpath:
                pieces.append(Piece(shape: .line, start: current, control1: current, control2: subpathStart, end: subpathStart))
                current = subpathStart
            @unknown default: break
            }
        }
        for index in pieces.indices { pieces[index].length = PathTrack.measure(pieces[index]) }
    }

    /// The number of stops: the start, and the end of every piece.
    public var stopCount: Int { started ? pieces.count + 1 : 0 }
    private var started: Bool { !pieces.isEmpty || origin != .zero }

    /// The stop at an index.
    public func stop(_ index: Int) -> CGPoint { index == 0 ? origin : pieces[index - 1].end }

    /// The point a fraction of the way along a piece, following its own line or curve.
    public func point(inPiece index: Int, at u: Double) -> CGPoint { pieces[index].point(at: u) }

    /// Total length of all the pieces, jumps counting for nothing.
    public var length: Double { pieces.reduce(0) { $0 + $1.length } }

    /// The point a fraction of the whole length along the path.
    public func point(atFraction fraction: Double) -> CGPoint {
        guard !pieces.isEmpty else { return origin }
        let total = length
        guard total > 0 else { return origin }
        var remaining = min(max(fraction, 0), 1) * total
        for piece in pieces where piece.length > 0 {
            if remaining <= piece.length { return PathTrack.point(on: piece, travelled: remaining) }
            remaining -= piece.length
        }
        return pieces.last!.end
    }

    // MARK: Lengths

    private static let samples = 48

    private static func measure(_ piece: Piece) -> Double {
        if piece.shape == .jump { return 0 }
        var total = 0.0
        var previous = piece.start
        for i in 1...samples {
            let p = piece.point(at: Double(i) / Double(samples))
            total += hypot(Double(p.x - previous.x), Double(p.y - previous.y))
            previous = p
        }
        return total
    }

    /// The point `distance` along a piece, by walking its sampled polyline.
    private static func point(on piece: Piece, travelled distance: Double) -> CGPoint {
        var previous = piece.start
        var walked = 0.0
        for i in 1...samples {
            let p = piece.point(at: Double(i) / Double(samples))
            let step = hypot(Double(p.x - previous.x), Double(p.y - previous.y))
            if walked + step >= distance, step > 0 {
                let f = CGFloat((distance - walked) / step)
                return CGPoint(x: previous.x + (p.x - previous.x) * f, y: previous.y + (p.y - previous.y) * f)
            }
            walked += step
            previous = p
        }
        return piece.end
    }
}
