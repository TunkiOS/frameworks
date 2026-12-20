import CoreGraphics
import Foundation

// A shape layer's path, filled and stroked.

/// The part of a path between two fractions of its length, kept as a path
/// of its own so that it can be stroked with joins, caps and dashes.
private func trimmed(_ path: CGPath, from start: CGFloat, to end: CGFloat) -> CGPath {
    let track = PathTrack(path)
    let total = track.length
    let result = CGMutablePath()
    guard total > 0 else { return result }
    let low = Double(min(max(start, 0), 1)) * total, high = Double(min(max(end, 0), 1)) * total
    var walked = 0.0
    var penDown = false
    for piece in track.pieces {
        defer { walked += piece.length }
        if piece.shape == .jump { penDown = false; continue }
        let from = max(low, walked), to = min(high, walked + piece.length)
        guard to > from || (to == from && piece.length == 0) else { continue }
        let part = piece.slice(from: (from - walked) / piece.length, to: (to - walked) / piece.length)
        if !penDown || from > walked {
            result.move(to: part.start)
            penDown = true
        }
        switch part.shape {
        case .line, .jump: result.addLine(to: part.end)
        case .quad: result.addQuadCurve(to: part.end, control: part.control1)
        case .cubic: result.addCurve(to: part.end, control1: part.control1, control2: part.control2)
        }
        // A piece cut short ends the stroke there; the next piece starts a new one.
        if to < walked + piece.length { penDown = false }
    }
    return result
}

extension PathTrack.Piece {
    /// The sub-piece between two fractions of the piece's length. Lengths
    /// are measured along the curve, so the fractions are turned into
    /// curve parameters by walking the piece's sampled lengths.
    fileprivate func slice(from a: Double, to b: Double) -> PathTrack.Piece {
        guard shape != .jump, length > 0 else { return self }
        let u0 = parameter(atLengthFraction: a), u1 = parameter(atLengthFraction: b)
        var part = self
        func lerp(_ p: CGPoint, _ q: CGPoint, _ t: Double) -> CGPoint {
            CGPoint(x: p.x + (q.x - p.x) * CGFloat(t), y: p.y + (q.y - p.y) * CGFloat(t))
        }
        switch shape {
        case .line, .jump:
            part.start = point(at: u0)
            part.end = point(at: u1)
        case .quad:
            // The sub-curve's ends are the curve's points at both parameters, and its
            // control is where the tangents there meet: a blend of the three originals.
            let w0 = CGFloat((1 - u0) * (1 - u1)), w1 = CGFloat((1 - u0) * u1 + u0 * (1 - u1)), w2 = CGFloat(u0 * u1)
            part.start = point(at: u0)
            part.end = point(at: u1)
            part.control1 = CGPoint(x: w0 * start.x + w1 * control1.x + w2 * end.x, y: w0 * start.y + w1 * control1.y + w2 * end.y)
        case .cubic:
            // De Casteljau at u0 keeps the back part; at the rescaled u1 the front of that is the answer.
            func split(_ p: [CGPoint], _ t: Double) -> (front: [CGPoint], back: [CGPoint]) {
                let a = lerp(p[0], p[1], t), b = lerp(p[1], p[2], t), c = lerp(p[2], p[3], t)
                let d = lerp(a, b, t), e = lerp(b, c, t), f = lerp(d, e, t)
                return ([p[0], a, d, f], [f, e, c, p[3]])
            }
            let back = split([start, control1, control2, end], u0).back
            let rest = u0 >= 1 ? 0 : (u1 - u0) / (1 - u0)
            let cut = split(back, rest).front
            part.start = cut[0]; part.control1 = cut[1]; part.control2 = cut[2]; part.end = cut[3]
        }
        return part
    }

    /// The curve parameter at a fraction of the piece's length, by interpolating between sampled points.
    private func parameter(atLengthFraction f: Double) -> Double {
        let fraction = min(max(f, 0), 1)
        guard length > 0 else { return fraction }
        let samples = 48
        let wanted = fraction * length
        var walked = 0.0
        var previous = start
        for i in 1...samples {
            let p = point(at: Double(i) / Double(samples))
            let step = hypot(Double(p.x - previous.x), Double(p.y - previous.y))
            if walked + step >= wanted, step > 0 {
                return (Double(i - 1) + (wanted - walked) / step) / Double(samples)
            }
            walked += step
            previous = p
        }
        return 1
    }
}

extension LayerRenderer {
    func paintShape(_ shape: CAShapeLayer, tint: Tint) {
        guard let path = shape.path else { return }
        if let fill = shape.fillColor {
            ctx.addPath(path)
            ctx.setFillColor(tinted(fill, by: tint))
            if shape.fillRule.rawValue == "even-odd" { ctx.fillPath(using: .evenOdd) } else { ctx.fillPath() }
        }
        guard let stroke = shape.strokeColor, shape.lineWidth > 0 else { return }
        var outline = path
        if shape.strokeStart != 0 || shape.strokeEnd != 1 {
            guard shape.strokeStart < shape.strokeEnd else { return }
            outline = trimmed(path, from: shape.strokeStart, to: shape.strokeEnd)
        }
        ctx.saveGState()
        defer { ctx.restoreGState() }
        ctx.addPath(outline)
        ctx.setStrokeColor(tinted(stroke, by: tint))
        ctx.setLineWidth(shape.lineWidth)
        ctx.setMiterLimit(shape.miterLimit)
        switch shape.lineCap.rawValue {
        case "round": ctx.setLineCap(.round)
        case "square": ctx.setLineCap(.square)
        default: ctx.setLineCap(.butt)
        }
        switch shape.lineJoin.rawValue {
        case "round": ctx.setLineJoin(.round)
        case "bevel": ctx.setLineJoin(.bevel)
        default: ctx.setLineJoin(.miter)
        }
        if let pattern = shape.lineDashPattern?.map({ CGFloat($0.doubleValue) }), !pattern.isEmpty, pattern.contains(where: { $0 > 0 }) {
            ctx.setLineDash(phase: shape.lineDashPhase, lengths: pattern)
        }
        ctx.strokePath()
    }
}
