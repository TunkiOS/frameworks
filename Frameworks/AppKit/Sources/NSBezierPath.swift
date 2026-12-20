#if os(macOS)
import Foundation
import CoreGraphics

/// One step of a path: its kind and the points it takes.
private struct Step {
    var kind: NSBezierPath.ElementType
    var points: [CGPoint]
}

/// The line style new paths start with.
private enum Defaults {
    nonisolated(unsafe) static var width: CGFloat = 1
    nonisolated(unsafe) static var cap = NSBezierPath.LineCapStyle.butt
    nonisolated(unsafe) static var join = NSBezierPath.LineJoinStyle.miter
    nonisolated(unsafe) static var miter: CGFloat = 10
    nonisolated(unsafe) static var flatness: CGFloat = 0.6
    nonisolated(unsafe) static var winding = NSBezierPath.WindingRule.nonZero
}

/// The steps of a CoreGraphics path.
private func steps(of path: CGPath) -> [Step] {
    var result: [Step] = []
    path.applyWithBlock { element in
        let points = element.pointee.points
        switch element.pointee.type {
        case .moveToPoint: result.append(Step(kind: .moveTo, points: [points[0]]))
        case .addLineToPoint: result.append(Step(kind: .lineTo, points: [points[0]]))
        case .addQuadCurveToPoint: result.append(Step(kind: .quadraticCurveTo, points: [points[0], points[1]]))
        case .addCurveToPoint: result.append(Step(kind: .cubicCurveTo, points: [points[0], points[1], points[2]]))
        case .closeSubpath: result.append(Step(kind: .closePath, points: []))
        @unknown default: break
        }
    }
    return result
}

/// Whether a curve whose control points are given stays within the distance of the chord from its first to its last point.
private func isFlat(_ points: [CGPoint], within flatness: CGFloat) -> Bool {
    guard let first = points.first, let last = points.last else { return true }
    let dx = last.x - first.x, dy = last.y - first.y
    let length = (dx * dx + dy * dy).squareRoot()
    for point in points.dropFirst().dropLast() {
        let distance = length == 0 ? hypot(point.x - first.x, point.y - first.y) : abs((point.x - first.x) * dy - (point.y - first.y) * dx) / length
        if distance > flatness { return false }
    }
    return true
}

/// Lines that follow the curve whose first point and control points are given, within the flatness: the points after the first.
private func flatten(_ points: [CGPoint], flatness: CGFloat, depth: Int = 0) -> [CGPoint] {
    if depth > 16 || isFlat(points, within: flatness) { return [points[points.count - 1]] }
    // de Casteljau: split at the middle into two curves of the same degree.
    var left = [points[0]], right = [points[points.count - 1]]
    var level = points
    while level.count > 1 {
        level = zip(level, level.dropFirst()).map { CGPoint(x: ($0.x + $1.x) / 2, y: ($0.y + $1.y) / 2) }
        left.append(level[0])
        right.insert(level[level.count - 1], at: 0)
    }
    return flatten(left, flatness: flatness, depth: depth + 1) + flatten(right, flatness: flatness, depth: depth + 1)
}

@objc @implementation
extension NSBezierPath {
    @nonobjc private var pathSteps: [Step] = []
    @nonobjc private var pathLineWidth: CGFloat = Defaults.width
    @nonobjc private var pathCap = Defaults.cap
    @nonobjc private var pathJoin = Defaults.join
    @nonobjc private var pathMiter: CGFloat = Defaults.miter
    @nonobjc private var pathFlatness: CGFloat = Defaults.flatness
    @nonobjc private var pathWinding = Defaults.winding
    @nonobjc private var pathDash: [CGFloat] = []
    @nonobjc private var pathDashPhase: CGFloat = 0

    /// Makes an empty path with the default line style.
    @objc override init() { super.init() }

    /// Makes a path from a CoreGraphics path.
    @objc(initWithCGPath:) convenience init(cgPath: CGPath) {
        self.init()
        pathSteps = steps(of: cgPath)
    }

    /// A closed path around the rectangle.
    @objc(initWithRect:) convenience init(rect: NSRect) {
        self.init()
        appendRect(rect)
    }

    /// A closed path around the ellipse.
    @objc(initWithOvalInRect:) convenience init(ovalIn rect: NSRect) {
        self.init()
        appendOval(in: rect)
    }

    /// A closed path around the rounded rectangle.
    @objc(initWithRoundedRect:xRadius:yRadius:) convenience init(roundedRect rect: NSRect, xRadius: CGFloat, yRadius: CGFloat) {
        self.init()
        appendRoundedRect(rect, xRadius: xRadius, yRadius: yRadius)
    }

    /// An empty path.
    @objc(bezierPath) class func bezierPath() -> NSBezierPath { NSBezierPath() }
    /// A closed path around the rectangle.
    @objc(bezierPathWithRect:) class func bezierPath(rect: NSRect) -> NSBezierPath { NSBezierPath(rect: rect) }
    /// A closed path around the ellipse.
    @objc(bezierPathWithOvalInRect:) class func bezierPath(ovalIn rect: NSRect) -> NSBezierPath { NSBezierPath(ovalIn: rect) }
    /// A closed path around the rounded rectangle.
    @objc(bezierPathWithRoundedRect:xRadius:yRadius:) class func bezierPath(roundedRect rect: NSRect, xRadius: CGFloat, yRadius: CGFloat) -> NSBezierPath {
        NSBezierPath(roundedRect: rect, xRadius: xRadius, yRadius: yRadius)
    }

    /// Fills the rectangle.
    @objc(fillRect:) class func fill(_ rect: NSRect) { graphicsFill(rect, operation: .sourceOver) }

    /// Strokes the rectangle's outline.
    @objc(strokeRect:) class func stroke(_ rect: NSRect) {
        NSBezierPath(rect: rect).stroke()
    }

    /// Clips to the rectangle.
    @objc(clipRect:) class func clip(_ rect: NSRect) { NSGraphicsContext.current?.cgContext.clip(to: rect) }

    /// Strokes a line.
    @objc(strokeLineFromPoint:toPoint:) class func strokeLine(from point1: NSPoint, to point2: NSPoint) {
        let path = NSBezierPath()
        path.move(to: point1)
        path.line(to: point2)
        path.stroke()
    }

    /// The width of new paths' lines.
    @objc class var defaultLineWidth: CGFloat {
        get { Defaults.width }
        set { Defaults.width = newValue }
    }
    /// The cap of new paths.
    @objc class var defaultLineCapStyle: NSBezierPath.LineCapStyle {
        get { Defaults.cap }
        set { Defaults.cap = newValue }
    }
    /// The join of new paths.
    @objc class var defaultLineJoinStyle: NSBezierPath.LineJoinStyle {
        get { Defaults.join }
        set { Defaults.join = newValue }
    }
    /// The miter limit of new paths.
    @objc class var defaultMiterLimit: CGFloat {
        get { Defaults.miter }
        set { Defaults.miter = newValue }
    }
    /// The flatness of new paths.
    @objc class var defaultFlatness: CGFloat {
        get { Defaults.flatness }
        set { Defaults.flatness = newValue }
    }
    /// The winding rule of new paths.
    @objc class var defaultWindingRule: NSBezierPath.WindingRule {
        get { Defaults.winding }
        set { Defaults.winding = newValue }
    }

    // MARK: Building

    /// Where the path is: the end of its last step, or the start of the subpath after a close.
    @nonobjc private final var endPoint: CGPoint? {
        var current: CGPoint?, start: CGPoint?
        for step in pathSteps {
            switch step.kind {
            case .moveTo: current = step.points[0]; start = current
            case .closePath: current = start
            default: current = step.points.last
            }
        }
        return current
    }

    /// Starts a subpath.
    @objc(moveToPoint:) func move(to point: NSPoint) { pathSteps.append(Step(kind: .moveTo, points: [point])) }

    /// Adds a line; the first step of a path is a move.
    @objc(lineToPoint:) func line(to point: NSPoint) {
        pathSteps.append(Step(kind: pathSteps.isEmpty ? .moveTo : .lineTo, points: [point]))
    }

    /// Adds a cubic curve.
    @objc(curveToPoint:controlPoint1:controlPoint2:) func curve(to endPoint: NSPoint, controlPoint1: NSPoint, controlPoint2: NSPoint) {
        if pathSteps.isEmpty { move(to: controlPoint1) }
        pathSteps.append(Step(kind: .cubicCurveTo, points: [controlPoint1, controlPoint2, endPoint]))
    }

    /// Adds a quadratic curve.
    @objc(curveToPoint:controlPoint:) func curve(to endPoint: NSPoint, controlPoint: NSPoint) {
        if pathSteps.isEmpty { move(to: controlPoint) }
        pathSteps.append(Step(kind: .quadraticCurveTo, points: [controlPoint, endPoint]))
    }

    /// Closes the subpath.
    @objc(closePath) func close() { if !pathSteps.isEmpty { pathSteps.append(Step(kind: .closePath, points: [])) } }

    private func offset(_ point: NSPoint) -> NSPoint {
        let origin = endPoint ?? .zero
        return NSPoint(x: origin.x + point.x, y: origin.y + point.y)
    }

    /// Starts a subpath at an offset from the current point.
    @objc(relativeMoveToPoint:) func relativeMove(to point: NSPoint) { move(to: offset(point)) }
    /// Adds a line to an offset from the current point.
    @objc(relativeLineToPoint:) func relativeLine(to point: NSPoint) { line(to: offset(point)) }
    /// Adds a cubic curve with offsets from the current point.
    @objc(relativeCurveToPoint:controlPoint1:controlPoint2:) func relativeCurve(to endPoint: NSPoint, controlPoint1: NSPoint, controlPoint2: NSPoint) {
        curve(to: offset(endPoint), controlPoint1: offset(controlPoint1), controlPoint2: offset(controlPoint2))
    }

    /// Takes out every step.
    @objc func removeAllPoints() { pathSteps.removeAll() }

    /// Adds the steps of another path.
    @objc(appendBezierPath:) func append(_ path: NSBezierPath) { pathSteps += path.pathSteps }

    /// Adds a closed rectangle.
    @objc(appendBezierPathWithRect:) func appendRect(_ rect: NSRect) { pathSteps += steps(of: CGPath(rect: rect, transform: nil)) }

    /// Adds a closed ellipse.
    @objc(appendBezierPathWithOvalInRect:) func appendOval(in rect: NSRect) { pathSteps += steps(of: CGPath(ellipseIn: rect, transform: nil)) }

    /// Adds a closed rounded rectangle; a radius is kept to half the side.
    @objc(appendBezierPathWithRoundedRect:xRadius:yRadius:) func appendRoundedRect(_ rect: NSRect, xRadius: CGFloat, yRadius: CGFloat) {
        let x = max(0, min(xRadius, rect.width / 2)), y = max(0, min(yRadius, rect.height / 2))
        if x == 0 || y == 0 { return appendRect(rect) }
        pathSteps += steps(of: CGPath(roundedRect: rect, cornerWidth: x, cornerHeight: y, transform: nil))
    }

    /// Adds lines through the points.
    @objc(appendBezierPathWithPoints:count:) func appendPoints(_ points: UnsafeMutablePointer<NSPoint>, count: Int) {
        guard count > 0 else { return }
        for index in 0..<count {
            if index == 0 && pathSteps.isEmpty { move(to: points[index]) } else { line(to: points[index]) }
        }
    }

    /// Adds the steps a CoreGraphics path built after the current point makes, leaving the move that seeded it out.
    @nonobjc private final func appendBuilt(seededAt seed: CGPoint?, _ build: (CGMutablePath) -> Void) {
        let scratch = CGMutablePath()
        if let seed { scratch.move(to: seed) }
        build(scratch)
        var built = steps(of: scratch)
        if seed != nil, built.first?.kind == .moveTo { built.removeFirst() }
        pathSteps += built
    }

    /// Adds an arc, in degrees counterclockwise from the positive x axis.
    @objc(appendBezierPathWithArcWithCenter:radius:startAngle:endAngle:clockwise:)
    func appendArc(withCenter center: NSPoint, radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat, clockwise: Bool) {
        appendBuilt(seededAt: endPoint) {
            $0.addArc(center: center, radius: radius, startAngle: startAngle * .pi / 180, endAngle: endAngle * .pi / 180, clockwise: clockwise)
        }
    }

    /// Adds a counterclockwise arc.
    @objc(appendBezierPathWithArcWithCenter:radius:startAngle:endAngle:)
    func appendArc(withCenter center: NSPoint, radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat) {
        appendArc(withCenter: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: false)
    }

    /// Adds an arc tangent to two lines; there must be a current point.
    @objc(appendBezierPathWithArcFromPoint:toPoint:radius:) func appendArc(from point1: NSPoint, to point2: NSPoint, radius: CGFloat) {
        guard let seed = endPoint else { return }
        appendBuilt(seededAt: seed) { $0.addArc(tangent1End: point1, tangent2End: point2, radius: radius) }
    }

    // MARK: Reading

    /// Moves every point through the transform.
    @objc(transformUsingAffineTransform:) func transform(using transform: AffineTransform) {
        let matrix = CGAffineTransform(a: transform.m11, b: transform.m12, c: transform.m21, d: transform.m22, tx: transform.tX, ty: transform.tY)
        for index in pathSteps.indices { pathSteps[index].points = pathSteps[index].points.map { $0.applying(matrix) } }
    }

    /// Whether there are no steps.
    @objc(empty) var isEmpty: Bool { @objc(isEmpty) get { pathSteps.isEmpty } }

    /// The current point; the origin if there is none.
    @objc var currentPoint: NSPoint { endPoint ?? .zero }

    /// The box around the drawn shape.
    @objc var bounds: NSRect {
        let box = cgPath.boundingBoxOfPath
        return box.isNull ? .zero : box
    }

    /// The box around every point.
    @objc var controlPointBounds: NSRect {
        let box = cgPath.boundingBox
        return box.isNull ? .zero : box
    }

    /// The number of steps.
    @objc var elementCount: Int { pathSteps.count }

    /// The kind of a step, with its points.
    @objc(elementAtIndex:associatedPoints:) func element(at index: Int, associatedPoints points: UnsafeMutablePointer<NSPoint>?) -> NSBezierPath.ElementType {
        let step = pathSteps[index]
        if let points { for (offset, point) in step.points.enumerated() { points[offset] = point } }
        return step.kind
    }

    /// The kind of a step.
    @objc(elementAtIndex:) func element(at index: Int) -> NSBezierPath.ElementType { pathSteps[index].kind }

    /// Replaces a step's points.
    @objc(setAssociatedPoints:atIndex:) func setAssociatedPoints(_ points: UnsafeMutablePointer<NSPoint>?, at index: Int) {
        guard let points, pathSteps.indices.contains(index) else { return }
        for offset in pathSteps[index].points.indices { pathSteps[index].points[offset] = points[offset] }
    }

    /// Whether the point is inside.
    @objc(containsPoint:) func contains(_ point: NSPoint) -> Bool {
        cgPath.contains(point, using: pathWinding == .evenOdd ? .evenOdd : .winding, transform: .identity)
    }

    /// The path as a CoreGraphics path.
    @objc(CGPath) var cgPath: CGPath {
        @objc(CGPath) get {
            let path = CGMutablePath()
            for step in pathSteps {
                let p = step.points
                switch step.kind {
                case .moveTo: path.move(to: p[0])
                case .lineTo: path.addLine(to: p[0])
                case .cubicCurveTo: path.addCurve(to: p[2], control1: p[0], control2: p[1])
                case .quadraticCurveTo: path.addQuadCurve(to: p[1], control: p[0])
                case .closePath: path.closeSubpath()
                @unknown default: break
                }
            }
            return path
        }
        set { pathSteps = steps(of: newValue) }
    }

    /// A copy with the curves cut into lines.
    @objc(bezierPathByFlatteningPath) var flattened: NSBezierPath {
        let result = NSBezierPath()
        copyStyle(to: result)
        var current = CGPoint.zero, start = CGPoint.zero
        for step in pathSteps {
            switch step.kind {
            case .moveTo: result.move(to: step.points[0]); current = step.points[0]; start = current
            case .lineTo: result.line(to: step.points[0]); current = step.points[0]
            case .closePath: result.close(); current = start
            case .cubicCurveTo, .quadraticCurveTo:
                for point in flatten([current] + step.points, flatness: max(pathFlatness, 0.001)) { result.line(to: point) }
                current = step.points[step.points.count - 1]
            @unknown default: break
            }
        }
        return result
    }

    /// A copy that runs the other way, each subpath from its end back to its start.
    @objc(bezierPathByReversingPath) var reversed: NSBezierPath {
        let result = NSBezierPath()
        copyStyle(to: result)
        var subpaths: [(start: CGPoint, steps: [Step], closed: Bool)] = []
        for step in pathSteps {
            switch step.kind {
            case .moveTo: subpaths.append((step.points[0], [], false))
            case .closePath: if !subpaths.isEmpty { subpaths[subpaths.count - 1].closed = true }
            default:
                if subpaths.isEmpty { subpaths.append((step.points[0], [], false)) }
                subpaths[subpaths.count - 1].steps.append(step)
            }
        }
        for subpath in subpaths {
            var ends = [subpath.start]
            for step in subpath.steps { ends.append(step.points[step.points.count - 1]) }
            result.move(to: ends[ends.count - 1])
            for index in stride(from: subpath.steps.count - 1, through: 0, by: -1) {
                let step = subpath.steps[index], target = ends[index]
                switch step.kind {
                case .cubicCurveTo: result.curve(to: target, controlPoint1: step.points[1], controlPoint2: step.points[0])
                case .quadraticCurveTo: result.curve(to: target, controlPoint: step.points[0])
                default: result.line(to: target)
                }
            }
            if subpath.closed { result.close() }
        }
        return result
    }

    private func copyStyle(to other: NSBezierPath) {
        other.pathLineWidth = pathLineWidth
        other.pathCap = pathCap
        other.pathJoin = pathJoin
        other.pathMiter = pathMiter
        other.pathFlatness = pathFlatness
        other.pathWinding = pathWinding
        other.pathDash = pathDash
        other.pathDashPhase = pathDashPhase
    }

    /// A copy with the same steps and line style.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let result = NSBezierPath()
        copyStyle(to: result)
        result.pathSteps = pathSteps
        return result
    }

    // MARK: Line style

    /// The width of stroked lines.
    @objc var lineWidth: CGFloat {
        get { pathLineWidth }
        set { pathLineWidth = newValue }
    }
    /// How stroked lines end.
    @objc var lineCapStyle: NSBezierPath.LineCapStyle {
        get { pathCap }
        set { pathCap = newValue }
    }
    /// How stroked segments join.
    @objc var lineJoinStyle: NSBezierPath.LineJoinStyle {
        get { pathJoin }
        set { pathJoin = newValue }
    }
    /// The miter limit.
    @objc var miterLimit: CGFloat {
        get { pathMiter }
        set { pathMiter = newValue }
    }
    /// The flatness.
    @objc var flatness: CGFloat {
        get { pathFlatness }
        set { pathFlatness = newValue }
    }
    /// The winding rule.
    @objc var windingRule: NSBezierPath.WindingRule {
        get { pathWinding }
        set { pathWinding = newValue }
    }

    /// Sets the dash pattern; a nil pattern or a count of 0 makes it solid.
    @objc(setLineDash:count:phase:) func setLineDash(_ pattern: UnsafePointer<CGFloat>?, count: Int, phase: CGFloat) {
        if let pattern, count > 0 { pathDash = Array(UnsafeBufferPointer(start: pattern, count: count)) } else { pathDash = [] }
        pathDashPhase = phase
    }

    /// Reads the dash pattern.
    @objc(getLineDash:count:phase:) func getLineDash(_ pattern: UnsafeMutablePointer<CGFloat>?, count: UnsafeMutablePointer<Int>?, phase: UnsafeMutablePointer<CGFloat>?) {
        if let pattern { for (index, length) in pathDash.enumerated() { pattern[index] = length } }
        count?.pointee = pathDash.count
        phase?.pointee = pathDashPhase
    }

    // MARK: Drawing

    /// Fills with the fill color.
    @objc func fill() {
        guard let context = NSGraphicsContext.current, !pathSteps.isEmpty else { return }
        let cg = context.cgContext
        cg.saveGState()
        cg.setFlatness(pathFlatness)
        cg.addPath(cgPath)
        cg.fillPath(using: pathWinding == .evenOdd ? .evenOdd : .winding)
        cg.restoreGState()
    }

    /// Strokes with the stroke color and the line style.
    @objc func stroke() {
        guard let context = NSGraphicsContext.current, !pathSteps.isEmpty else { return }
        let cg = context.cgContext
        cg.saveGState()
        cg.setFlatness(pathFlatness)
        cg.setLineWidth(pathLineWidth)
        cg.setLineCap(CGLineCap(rawValue: Int32(pathCap.rawValue)) ?? .butt)
        cg.setLineJoin(CGLineJoin(rawValue: Int32(pathJoin.rawValue)) ?? .miter)
        cg.setMiterLimit(pathMiter)
        if !pathDash.isEmpty { cg.setLineDash(phase: pathDashPhase, lengths: pathDash) }
        cg.addPath(cgPath)
        cg.strokePath()
        cg.restoreGState()
    }

    /// Narrows the clip to the shape.
    @objc func addClip() {
        guard let context = NSGraphicsContext.current else { return }
        let cg = context.cgContext
        cg.addPath(cgPath)
        cg.clip(using: pathWinding == .evenOdd ? .evenOdd : .winding)
    }

    /// Replaces the clip with the shape.
    @objc func setClip() {
        guard let context = NSGraphicsContext.current else { return }
        context.cgContext.resetClip()
        addClip()
    }
}
#endif
