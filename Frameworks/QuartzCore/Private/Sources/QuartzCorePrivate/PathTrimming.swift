import CoreGraphics
import Foundation

/// Cutting a stretch out of a path by its length, as a shape layer's stroke start and end do.
public enum PathTrimming {
    /// The path's subpaths as polylines, curves cut into `curveSteps` straight pieces and closed subpaths ended where they began.
    public static func polylines(of path: CGPath, curveSteps: Int = 24) -> [[CGPoint]] {
        var lines: [[CGPoint]] = []
        var current = CGPoint.zero
        func sample(_ f: (CGFloat) -> CGPoint) {
            for step in 1...curveSteps { lines[lines.count - 1].append(f(CGFloat(step) / CGFloat(curveSteps))) }
        }
        path.applyWithBlock { pointer in
            let element = pointer.pointee
            let p = element.points
            switch element.type {
            case .moveToPoint:
                lines.append([p[0]]); current = p[0]
            case .addLineToPoint:
                if lines.isEmpty { lines.append([current]) }
                lines[lines.count - 1].append(p[0]); current = p[0]
            case .addQuadCurveToPoint:
                if lines.isEmpty { lines.append([current]) }
                let a = current, c = p[0], e = p[1]
                sample { t in
                    let u = 1 - t
                    return CGPoint(x: u * u * a.x + 2 * u * t * c.x + t * t * e.x, y: u * u * a.y + 2 * u * t * c.y + t * t * e.y)
                }
                current = e
            case .addCurveToPoint:
                if lines.isEmpty { lines.append([current]) }
                let a = current, c1 = p[0], c2 = p[1], e = p[2]
                sample { t in
                    let u = 1 - t
                    let w0 = u * u * u, w1 = 3 * u * u * t, w2 = 3 * u * t * t, w3 = t * t * t
                    return CGPoint(x: w0 * a.x + w1 * c1.x + w2 * c2.x + w3 * e.x, y: w0 * a.y + w1 * c1.y + w2 * c2.y + w3 * e.y)
                }
                current = e
            case .closeSubpath:
                if let first = lines.last?.first {
                    lines[lines.count - 1].append(first); current = first
                }
            @unknown default: break
            }
        }
        return lines
    }

    /// The length of a polyline.
    public static func length(of line: [CGPoint]) -> CGFloat {
        var total: CGFloat = 0
        for (a, b) in zip(line, line.dropFirst()) { total += hypot(b.x - a.x, b.y - a.y) }
        return total
    }

    /// The part of the polylines between two fractions of their total length; the stretch stays in pieces where it crosses from one subpath to the next.
    public static func trim(_ lines: [[CGPoint]], from start: CGFloat, to end: CGFloat) -> [[CGPoint]] {
        let total = lines.reduce(0) { $0 + length(of: $1) }
        guard total > 0, end > start else { return [] }
        let from = start * total, to = end * total
        var travelled: CGFloat = 0
        var result: [[CGPoint]] = []
        for line in lines {
            var piece: [CGPoint] = []
            for (a, b) in zip(line, line.dropFirst()) {
                let length = hypot(b.x - a.x, b.y - a.y)
                defer { travelled += length }
                guard length > 0, travelled + length > from, travelled < to else { continue }
                func point(_ distance: CGFloat) -> CGPoint {
                    let t = min(max((distance - travelled) / length, 0), 1)
                    return CGPoint(x: a.x + (b.x - a.x) * t, y: a.y + (b.y - a.y) * t)
                }
                if piece.isEmpty { piece.append(point(max(from, travelled))) }
                piece.append(point(min(to, travelled + length)))
            }
            if piece.count > 1 { result.append(piece) }
        }
        return result
    }
}
