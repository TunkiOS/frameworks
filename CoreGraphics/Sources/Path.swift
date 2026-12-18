import Foundation

/// The `CGPathFillRule` enum.
public enum CGPathFillRule: Int {
    /// The winding case.
    case winding
    /// The even odd case.
    case evenOdd
}

extension CGPath {
    /// Copy, as the framework's Swift API spells it.
    public func copy(dashingWithPhase phase: CGFloat, lengths: [CGFloat], transform: CGAffineTransform = .identity) -> CGPath {
        var transform = transform
        // Dashing with no lengths leaves the path as it is.
        return CGPath(__byDashing: self, transform: &transform, phase: phase, lengths: lengths, count: lengths.count) ?? self
    }

    /// Copy, as the framework's Swift API spells it.
    public func copy(strokingWithWidth lineWidth: CGFloat, lineCap: CGLineCap, lineJoin: CGLineJoin,
                     miterLimit: CGFloat, transform: CGAffineTransform = .identity) -> CGPath {
        var transform = transform
        return CGPath(__byStroking: self, transform: &transform, lineWidth: lineWidth, lineCap: lineCap,
                      lineJoin: lineJoin, miterLimit: miterLimit) ?? CGMutablePath()
    }

    /// Contains, as the framework's Swift API spells it.
    public func contains(_ point: CGPoint, using rule: CGPathFillRule = .winding, transform: CGAffineTransform = .identity) -> Bool {
        var transform = transform
        return __containsPoint(transform: &transform, point: point, eoFill: rule == .evenOdd)
    }
}

@available(iOS 16.0, macOS 13.0, tvOS 16.0, watchOS 9.0, *)
extension CGPath {
    /// Union, as the framework's Swift API spells it.
    public func union(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        __union(other: other, eoFill: rule == .evenOdd) ?? CGMutablePath()
    }

    /// Intersection, as the framework's Swift API spells it.
    public func intersection(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        __intersection(other: other, eoFill: rule == .evenOdd) ?? CGMutablePath()
    }

    /// Subtracting, as the framework's Swift API spells it.
    public func subtracting(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        __subtracting(other: other, eoFill: rule == .evenOdd) ?? CGMutablePath()
    }

    /// Symmetric difference, as the framework's Swift API spells it.
    public func symmetricDifference(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        __symmetricDifference(other: other, eoFill: rule == .evenOdd) ?? CGMutablePath()
    }

    /// Line subtracting, as the framework's Swift API spells it.
    public func lineSubtracting(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        __lineSubtracting(other: other, eoFill: rule == .evenOdd) ?? CGMutablePath()
    }

    /// Line intersection, as the framework's Swift API spells it.
    public func lineIntersection(_ other: CGPath, using rule: CGPathFillRule = .winding) -> CGPath {
        __lineIntersection(other: other, eoFill: rule == .evenOdd) ?? CGMutablePath()
    }

    /// Normalized, as the framework's Swift API spells it.
    public func normalized(using rule: CGPathFillRule = .winding) -> CGPath {
        __normalized(eoFill: rule == .evenOdd) ?? self
    }

    /// Flattened, as the framework's Swift API spells it.
    public func flattened(threshold: CGFloat) -> CGPath {
        __flattened(threshold: threshold) ?? self
    }

    /// Intersects, as the framework's Swift API spells it.
    public func intersects(_ other: CGPath, using rule: CGPathFillRule = .winding) -> Bool {
        __intersects(other: other, eoFill: rule == .evenOdd)
    }

    /// Components separated, as the framework's Swift API spells it.
    public func componentsSeparated(using rule: CGPathFillRule = .winding) -> [CGPath] {
        guard let components = __componentsSeparated(eoFill: rule == .evenOdd) else { return [] }
        return (0 ..< CFArrayGetCount(components)).map {
            unsafeBitCast(CFArrayGetValueAtIndex(components, $0), to: CGPath.self)
        }
    }
}

extension CGMutablePath {
    /// Add rounded rect, as the framework's Swift API spells it.
    public func addRoundedRect(in rect: CGRect, cornerWidth: CGFloat, cornerHeight: CGFloat, transform: CGAffineTransform = .identity) {
        var transform = transform
        __addRoundedRect(transform: &transform, rect: rect, cornerWidth: cornerWidth, cornerHeight: cornerHeight)
    }

    /// Move, as the framework's Swift API spells it.
    public func move(to point: CGPoint, transform: CGAffineTransform = .identity) {
        var transform = transform
        __moveTo(transform: &transform, x: point.x, y: point.y)
    }

    /// Add line, as the framework's Swift API spells it.
    public func addLine(to point: CGPoint, transform: CGAffineTransform = .identity) {
        var transform = transform
        __addLineTo(transform: &transform, x: point.x, y: point.y)
    }

    /// Add quad curve, as the framework's Swift API spells it.
    public func addQuadCurve(to end: CGPoint, control: CGPoint, transform: CGAffineTransform = .identity) {
        var transform = transform
        __addQuadCurve(transform: &transform, cpx: control.x, cpy: control.y, endingAtX: end.x, y: end.y)
    }

    /// Add curve, as the framework's Swift API spells it.
    public func addCurve(to end: CGPoint, control1: CGPoint, control2: CGPoint, transform: CGAffineTransform = .identity) {
        var transform = transform
        __addCurve(transform: &transform, cp1x: control1.x, cp1y: control1.y, cp2x: control2.x, cp2y: control2.y,
                   endingAtX: end.x, y: end.y)
    }

    /// Add rect, as the framework's Swift API spells it.
    public func addRect(_ rect: CGRect, transform: CGAffineTransform = .identity) {
        var transform = transform
        __addRect(transform: &transform, rect: rect)
    }

    /// Add rects, as the framework's Swift API spells it.
    public func addRects(_ rects: [CGRect], transform: CGAffineTransform = .identity) {
        var transform = transform
        __addRects(transform: &transform, rects: rects, count: rects.count)
    }

    /// Add lines, as the framework's Swift API spells it.
    public func addLines(between points: [CGPoint], transform: CGAffineTransform = .identity) {
        var transform = transform
        __addLines(transform: &transform, between: points, count: points.count)
    }

    /// Add ellipse, as the framework's Swift API spells it.
    public func addEllipse(in rect: CGRect, transform: CGAffineTransform = .identity) {
        var transform = transform
        __addEllipse(transform: &transform, rect: rect)
    }

    /// Add relative arc, as the framework's Swift API spells it.
    public func addRelativeArc(center: CGPoint, radius: CGFloat, startAngle: CGFloat, delta: CGFloat, transform: CGAffineTransform = .identity) {
        var transform = transform
        __addRelativeArc(transform: &transform, x: center.x, y: center.y, radius: radius, startAngle: startAngle, delta: delta)
    }

    /// Add arc, as the framework's Swift API spells it.
    public func addArc(center: CGPoint, radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat, clockwise: Bool,
                       transform: CGAffineTransform = .identity) {
        var transform = transform
        __addArc(transform: &transform, x: center.x, y: center.y, radius: radius, startAngle: startAngle,
                 endAngle: endAngle, clockwise: clockwise)
    }

    /// Add arc, as the framework's Swift API spells it.
    public func addArc(tangent1End: CGPoint, tangent2End: CGPoint, radius: CGFloat, transform: CGAffineTransform = .identity) {
        var transform = transform
        __addArc(transform: &transform, x1: tangent1End.x, y1: tangent1End.y, x2: tangent2End.x, y2: tangent2End.y, radius: radius)
    }

    /// Add path, as the framework's Swift API spells it.
    public func addPath(_ path: CGPath, transform: CGAffineTransform = .identity) {
        var transform = transform
        __addPath(transform: &transform, path: path)
    }
}

// The C forms of before.

/// Old spelling of `CGPathCreateCopyByDashingPath` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use copy(byDashingWithPhase:lengths:transform:)")
public func CGPathCreateCopyByDashingPath(_ path: CGPath?, _ transform: UnsafePointer<CGAffineTransform>, _ phase: CGFloat,
                                          _ lengths: UnsafePointer<CGFloat>, _ count: Int) -> CGPath? {
    guard let path else { return nil }
    return CGPath(__byDashing: path, transform: transform, phase: phase, lengths: lengths, count: count)
}

/// Old spelling of `CGPathCreateCopyByStrokingPath` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use copy(byStroking:lineWidth:lineCap:lineJoin:miterLimit:transform:)")
public func CGPathCreateCopyByStrokingPath(_ path: CGPath?, _ transform: UnsafePointer<CGAffineTransform>, _ lineWidth: CGFloat,
                                           _ lineCap: CGLineCap, _ lineJoin: CGLineJoin, _ miterLimit: CGFloat) -> CGPath? {
    guard let path else { return nil }
    return CGPath(__byStroking: path, transform: transform, lineWidth: lineWidth, lineCap: lineCap, lineJoin: lineJoin, miterLimit: miterLimit)
}

/// Old spelling of `CGPathEqualToPath` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use == instead")
public func CGPathEqualToPath(_ path1: CGPath?, _ path2: CGPath?) -> Bool {
    guard let path1, let path2 else { return path1 == nil && path2 == nil }
    return path1.__equalTo(path2)
}

/// Old spelling of `CGPathMoveToPoint` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use move(to:transform:)")
public func CGPathMoveToPoint(_ path: CGMutablePath?, _ m: UnsafePointer<CGAffineTransform>, _ x: CGFloat, _ y: CGFloat) {
    path?.__moveTo(transform: m, x: x, y: y)
}

/// Old spelling of `CGPathAddLineToPoint` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addLine(to:transform:)")
public func CGPathAddLineToPoint(_ path: CGMutablePath?, _ m: UnsafePointer<CGAffineTransform>, _ x: CGFloat, _ y: CGFloat) {
    path?.__addLineTo(transform: m, x: x, y: y)
}

/// Old spelling of `CGPathAddCurveToPoint` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addCurve(to:control1:control2:transform:)")
public func CGPathAddCurveToPoint(_ path: CGMutablePath?, _ m: UnsafePointer<CGAffineTransform>, _ cp1x: CGFloat, _ cp1y: CGFloat,
                                  _ cp2x: CGFloat, _ cp2y: CGFloat, _ x: CGFloat, _ y: CGFloat) {
    path?.__addCurve(transform: m, cp1x: cp1x, cp1y: cp1y, cp2x: cp2x, cp2y: cp2y, endingAtX: x, y: y)
}

/// Old spelling of `CGPathAddQuadCurveToPoint` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addQuadCurve(to:control:transform:)")
public func CGPathAddQuadCurveToPoint(_ path: CGMutablePath?, _ m: UnsafePointer<CGAffineTransform>, _ cpx: CGFloat, _ cpy: CGFloat,
                                      _ x: CGFloat, _ y: CGFloat) {
    path?.__addQuadCurve(transform: m, cpx: cpx, cpy: cpy, endingAtX: x, y: y)
}

/// Old spelling of `CGPathAddRect` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addRect(_:transform:)")
public func CGPathAddRect(_ path: CGMutablePath?, _ m: UnsafePointer<CGAffineTransform>, _ rect: CGRect) {
    path?.__addRect(transform: m, rect: rect)
}

/// Old spelling of `CGPathAddRects` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addRects(_:transform:)")
public func CGPathAddRects(_ path: CGMutablePath?, _ m: UnsafePointer<CGAffineTransform>, _ rects: UnsafePointer<CGRect>, _ count: Int) {
    path?.__addRects(transform: m, rects: rects, count: count)
}

/// Old spelling of `CGPathAddLines` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addLines(between:transform:)")
public func CGPathAddLines(_ path: CGMutablePath?, _ m: UnsafePointer<CGAffineTransform>, _ points: UnsafePointer<CGPoint>, _ count: Int) {
    path?.__addLines(transform: m, between: points, count: count)
}

/// Old spelling of `CGPathAddEllipseInRect` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addEllipse(rect:transform:)")
public func CGPathAddEllipseInRect(_ path: CGMutablePath?, _ m: UnsafePointer<CGAffineTransform>, _ rect: CGRect) {
    path?.__addEllipse(transform: m, rect: rect)
}

/// Old spelling of `CGPathAddRelativeArc` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addRelativeArc(center:radius:startAngle:delta:transform:)")
public func CGPathAddRelativeArc(_ path: CGMutablePath?, _ matrix: UnsafePointer<CGAffineTransform>, _ x: CGFloat, _ y: CGFloat,
                                 _ radius: CGFloat, _ startAngle: CGFloat, _ delta: CGFloat) {
    path?.__addRelativeArc(transform: matrix, x: x, y: y, radius: radius, startAngle: startAngle, delta: delta)
}

/// Old spelling of `CGPathAddArc` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addArc(center:radius:startAngle:endAngle:clockwise:transform:)")
public func CGPathAddArc(_ path: CGMutablePath?, _ m: UnsafePointer<CGAffineTransform>, _ x: CGFloat, _ y: CGFloat, _ radius: CGFloat,
                         _ startAngle: CGFloat, _ endAngle: CGFloat, _ clockwise: Bool) {
    path?.__addArc(transform: m, x: x, y: y, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: clockwise)
}

/// Old spelling of `CGPathAddArcToPoint` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addArc(tangent1End:tangent2End:radius:transform:)")
public func CGPathAddArcToPoint(_ path: CGMutablePath?, _ m: UnsafePointer<CGAffineTransform>, _ x1: CGFloat, _ y1: CGFloat,
                                _ x2: CGFloat, _ y2: CGFloat, _ radius: CGFloat) {
    path?.__addArc(transform: m, x1: x1, y1: y1, x2: x2, y2: y2, radius: radius)
}

/// Old spelling of `CGPathAddPath` kept so existing code still resolves; it cannot be used.
@available(*, unavailable, message: "Use addPath(_:transform:)")
public func CGPathAddPath(_ path1: CGMutablePath?, _ m: UnsafePointer<CGAffineTransform>, _ path2: CGPath?) {
    guard let path2 else { return }
    path1?.__addPath(transform: m, path: path2)
}
