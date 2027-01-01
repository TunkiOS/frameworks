import Foundation
import CoreGraphics
import UIKitPrivate

// UIBezierPath: a Core Graphics path with the attributes it is filled and
// stroked with, drawn into the current context.

/// A path's values, in an object of their own.
final class BezierPathRecord {
    var path = CGMutablePath()
    var lineWidth: CGFloat = 1
    var lineCap = CGLineCap.butt
    var lineJoin = CGLineJoin.miter
    var miterLimit: CGFloat = 10
    var flatness: CGFloat = 0.6
    var evenOdd = false
    var dash: [CGFloat] = []
    var dashPhase: CGFloat = 0

    func copyAttributes(from other: BezierPathRecord) {
        lineWidth = other.lineWidth
        lineCap = other.lineCap
        lineJoin = other.lineJoin
        miterLimit = other.miterLimit
        flatness = other.flatness
        evenOdd = other.evenOdd
        dash = other.dash
        dashPhase = other.dashPhase
    }

    func sharesAttributes(with other: BezierPathRecord) -> Bool {
        lineWidth == other.lineWidth && lineCap == other.lineCap && lineJoin == other.lineJoin && miterLimit == other.miterLimit
            && flatness == other.flatness && evenOdd == other.evenOdd && dash == other.dash && dashPhase == other.dashPhase
    }
}

@objc @implementation
extension UIBezierPath {
    @nonobjc fileprivate let record = BezierPathRecord()

    /// An empty path.
    @objc override init() { super.init() }

    // MARK: Making paths

    /// An empty path.
    @objc(bezierPath) class func _compatPath() -> Self { unsafeDowncast((self as NSObject.Type).init(), to: self) }

    /// A rectangle.
    @objc(bezierPathWithRect:) class func _compatPath(rect: CGRect) -> Self { made { $0.addRectangle(rect) } }

    /// An ellipse fitting a rectangle.
    @objc(bezierPathWithOvalInRect:) class func _compatPath(ovalIn rect: CGRect) -> Self { made { $0.record.path.addEllipse(in: rect) } }

    /// A rectangle with all four corners rounded.
    @objc(bezierPathWithRoundedRect:cornerRadius:) class func _compatPath(roundedRect rect: CGRect, cornerRadius: CGFloat) -> Self {
        made { $0.addRounded(rect, corners: .allCorners, radii: CGSize(width: cornerRadius, height: cornerRadius)) }
    }

    /// A rectangle with some corners rounded.
    @objc(bezierPathWithRoundedRect:byRoundingCorners:cornerRadii:) class func _compatPath(roundedRect rect: CGRect, byRoundingCorners corners: UIRectCorner,
                                                                                           cornerRadii: CGSize) -> Self {
        made { $0.addRounded(rect, corners: corners, radii: cornerRadii) }
    }

    /// An arc of a circle.
    @objc(bezierPathWithArcCenter:radius:startAngle:endAngle:clockwise:) class func _compatPath(arcCenter center: CGPoint, radius: CGFloat, startAngle: CGFloat,
                                                                                               endAngle: CGFloat, clockwise: Bool) -> Self {
        made { $0.addArc(withCenter: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: clockwise) }
    }

    /// A path with the elements of another.
    @objc(bezierPathWithCGPath:) class func _compatPath(cgPath: CGPath) -> Self { made { $0.record.path.addPath(cgPath) } }

    // MARK: Path

    /// A copy of the path as it is; setting it replaces the elements with a copy of the given path.
    @objc(CGPath) var cgPath: CGPath {
        get { record.path.copy() ?? record.path }
        set { record.path = newValue.mutableCopy() ?? CGMutablePath() }
    }

    /// The path walked backwards: each subpath from its end to its start, the last subpath first.
    @objc(bezierPathByReversingPath) func reversing() -> UIBezierPath {
        var subpaths: [(start: CGPoint, segments: [[CGPoint]], closed: Bool)] = []
        record.path.applyWithBlock { pointer in
            let element = pointer.pointee
            let points = element.points
            switch element.type {
            case .moveToPoint: subpaths.append((points[0], [], false))
            case .closeSubpath: if !subpaths.isEmpty { subpaths[subpaths.count - 1].closed = true }
            default:
                if subpaths.isEmpty || subpaths[subpaths.count - 1].closed {
                    subpaths.append((subpaths.last?.start ?? .zero, [], false))
                }
                let count = element.type == .addLineToPoint ? 1 : element.type == .addQuadCurveToPoint ? 2 : 3
                subpaths[subpaths.count - 1].segments.append((0..<count).map { points[$0] })
            }
        }
        let reversed = UIBezierPath()
        let path = reversed.record.path
        for subpath in subpaths.reversed() {
            var ends = [subpath.start] + subpath.segments.map { $0[$0.count - 1] }
            path.move(to: ends[ends.count - 1])
            for segment in subpath.segments.reversed() {
                ends.removeLast()
                let to = ends[ends.count - 1]
                switch segment.count {
                case 2: path.addQuadCurve(to: to, control: segment[0])
                case 3: path.addCurve(to: to, control1: segment[1], control2: segment[0])
                default: path.addLine(to: to)
                }
            }
            if subpath.closed { path.closeSubpath() }
        }
        reversed.record.copyAttributes(from: record)
        return reversed
    }

    // MARK: Building

    /// Starts a subpath.
    @objc(moveToPoint:) func move(to point: CGPoint) { record.path.move(to: point) }

    /// Adds a line.
    @objc(addLineToPoint:) func addLine(to point: CGPoint) {
        if record.path.isEmpty { record.path.move(to: point) } else { record.path.addLine(to: point) }
    }

    /// Adds a cubic curve.
    @objc(addCurveToPoint:controlPoint1:controlPoint2:) func addCurve(to endPoint: CGPoint, controlPoint1: CGPoint, controlPoint2: CGPoint) {
        guard !record.path.isEmpty else { return }
        record.path.addCurve(to: endPoint, control1: controlPoint1, control2: controlPoint2)
    }

    /// Adds a quadratic curve.
    @objc(addQuadCurveToPoint:controlPoint:) func addQuadCurve(to endPoint: CGPoint, controlPoint: CGPoint) {
        guard !record.path.isEmpty else { return }
        record.path.addQuadCurve(to: endPoint, control: controlPoint)
    }

    /// Adds an arc, joined to the current point by a line unless the path is empty.
    @objc(addArcWithCenter:radius:startAngle:endAngle:clockwise:) func addArc(withCenter center: CGPoint, radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat,
                                                                             clockwise: Bool) {
        // Core Graphics counts clockwise as it looks with y growing upward, the reverse of UIKit's view.
        record.path.addArc(center: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: !clockwise)
    }

    /// Closes the subpath.
    @objc(closePath) func close() { record.path.closeSubpath() }

    /// Empties the path.
    @objc func removeAllPoints() { record.path = CGMutablePath() }

    /// Adds another path's elements.
    @objc(appendPath:) func append(_ bezierPath: UIBezierPath) { record.path.addPath(bezierPath.record.path) }

    /// Transforms every point.
    @objc(applyTransform:) func apply(_ transform: CGAffineTransform) {
        var t = transform
        guard let moved = record.path.copy(using: &t) else { return }
        record.path = moved.mutableCopy() ?? CGMutablePath()
    }

    // MARK: Inspecting

    /// Whether there are no elements.
    @objc(empty) var isEmpty: Bool { @objc(isEmpty) get { record.path.isEmpty } }
    /// The box around the elements, control points included.
    @objc var bounds: CGRect { record.path.boundingBoxOfPath }
    /// The end of the last element.
    @objc var currentPoint: CGPoint { record.path.currentPoint }

    /// Whether the point is inside, by the fill rule.
    @objc(containsPoint:) func contains(_ point: CGPoint) -> Bool {
        record.path.contains(point, using: record.evenOdd ? .evenOdd : .winding)
    }

    // MARK: Attributes

    /// The stroke width.
    @objc var lineWidth: CGFloat {
        get { record.lineWidth }
        set { record.lineWidth = newValue }
    }

    /// The cap style.
    @objc var lineCapStyle: CGLineCap {
        get { record.lineCap }
        set { record.lineCap = newValue }
    }

    /// The join style.
    @objc var lineJoinStyle: CGLineJoin {
        get { record.lineJoin }
        set { record.lineJoin = newValue }
    }

    /// The miter limit.
    @objc var miterLimit: CGFloat {
        get { record.miterLimit }
        set { record.miterLimit = newValue }
    }

    /// The flatness.
    @objc var flatness: CGFloat {
        get { record.flatness }
        set { record.flatness = newValue }
    }

    /// Whether the even-odd rule decides what is inside.
    @objc var usesEvenOddFillRule: Bool {
        get { record.evenOdd }
        set { record.evenOdd = newValue }
    }

    /// Sets the dash pattern; a count of 0 or no pattern ends dashing.
    @objc(setLineDash:count:phase:) func setLineDash(_ pattern: UnsafePointer<CGFloat>?, count: Int, phase: CGFloat) {
        if let pattern, count > 0 { record.dash = Array(UnsafeBufferPointer(start: pattern, count: count)) } else { record.dash = [] }
        record.dashPhase = phase
    }

    /// Reads the dash pattern.
    @objc(getLineDash:count:phase:) func getLineDash(_ pattern: UnsafeMutablePointer<CGFloat>?, count: UnsafeMutablePointer<Int>?, phase: UnsafeMutablePointer<CGFloat>?) {
        if let pattern { for (index, length) in record.dash.enumerated() { pattern[index] = length } }
        count?.pointee = record.dash.count
        phase?.pointee = record.dashPhase
    }

    @objc class var supportsSecureCoding: Bool { true }

    /// Writes the outline and the attributes under the keys the system uses.
    @objc(encodeWithCoder:) public func encode(with coder: NSCoder) {
        let elements = outlineElements()
        coder.encode(NSMutableData(bytes: PathArchive.encode(elements), length: PathArchive.encode(elements).count), forKey: "UIBezierPathCGPathDataKey")
        coder.encode(Double(record.lineWidth), forKey: "UIBezierPathLineWidthKey")
        coder.encode(Int(record.lineCap.rawValue), forKey: "UIBezierPathLineCapStyleKey")
        coder.encode(Int(record.lineJoin.rawValue), forKey: "UIBezierPathLineJoinStyleKey")
        coder.encode(Double(record.miterLimit), forKey: "UIBezierPathMiterLimitKey")
        coder.encode(Double(record.flatness), forKey: "UIBezierPathFlatnessKey")
        coder.encode(record.evenOdd, forKey: "UIBezierPathUsesEvenOddFillRuleKey")
        coder.encode(Double(record.dashPhase), forKey: "UIBezierPathLineDashPhaseKey")
        coder.encode(record.dash.count, forKey: "UIBezierPathLineDashPatternCountKey")
        if !record.dash.isEmpty {
            let floats = record.dash.map { Float($0) }
            coder.encode(floats.withUnsafeBytes { Data($0) }, forKey: "UIBezierPathLineDashPatternKey")
        }
    }

    @objc(initWithCoder:) public required init?(coder: NSCoder) {
        super.init()
        if let data = coder.decodeObject(of: NSData.self, forKey: "UIBezierPathCGPathDataKey") as Data? {
            guard let elements = PathArchive.decode(Array(data)) else { return nil }
            for element in elements {
                let points = element.points.map { CGPoint(x: $0.x, y: $0.y) }
                switch element.kind {
                case 0: record.path.move(to: points[0])
                case 1: record.path.addLine(to: points[0])
                case 2: record.path.addQuadCurve(to: points[1], control: points[0])
                case 3: record.path.addCurve(to: points[2], control1: points[0], control2: points[1])
                default: record.path.closeSubpath()
                }
            }
        }
        if coder.containsValue(forKey: "UIBezierPathLineWidthKey") { record.lineWidth = CGFloat(coder.decodeDouble(forKey: "UIBezierPathLineWidthKey")) }
        record.lineCap = CGLineCap(rawValue: Int32(coder.decodeInteger(forKey: "UIBezierPathLineCapStyleKey"))) ?? .butt
        record.lineJoin = CGLineJoin(rawValue: Int32(coder.decodeInteger(forKey: "UIBezierPathLineJoinStyleKey"))) ?? .miter
        if coder.containsValue(forKey: "UIBezierPathMiterLimitKey") { record.miterLimit = CGFloat(coder.decodeDouble(forKey: "UIBezierPathMiterLimitKey")) }
        if coder.containsValue(forKey: "UIBezierPathFlatnessKey") { record.flatness = CGFloat(coder.decodeDouble(forKey: "UIBezierPathFlatnessKey")) }
        record.evenOdd = coder.decodeBool(forKey: "UIBezierPathUsesEvenOddFillRuleKey")
        record.dashPhase = CGFloat(coder.decodeDouble(forKey: "UIBezierPathLineDashPhaseKey"))
        if let data = coder.decodeObject(of: NSData.self, forKey: "UIBezierPathLineDashPatternKey") as Data? {
            let count = min(coder.decodeInteger(forKey: "UIBezierPathLineDashPatternCountKey"), data.count / 4)
            record.dash = data.withUnsafeBytes { raw in (0..<count).map { CGFloat(raw.loadUnaligned(fromByteOffset: $0 * 4, as: Float.self)) } }
        }
    }

    /// A copy has the path and the attributes.
    @objc(copyWithZone:) func copy(with zone: NSZone?) -> Any {
        let copy = (type(of: self) as NSObject.Type).init() as! UIBezierPath
        copy.record.path.addPath(record.path)
        copy.record.copyAttributes(from: record)
        return copy
    }

    /// The class's name, the address and the outline's elements.
    /// QUIRK: the elements are listed one to a line after the first (`<MoveTo {0, 0}>`, `<LineTo {3, 0}>`, `<QuadCurveTo {10, 0} - {5, 5.5}>`, `<CurveTo {10, 0} {2, 5.5} {8, -5.125}>`, `<Close>`), no bracket closes the list, and an empty path is `<UIBezierPath: 0x…;>`; observed through `description` on Mac Catalyst 27.0, pinned by BezierPathDescriptionTests and PathDescriptionTests.
    @objc public override var description: String {
        PathDescription.text(name: NSStringFromClass(type(of: self)), address: UInt(bitPattern: Unmanaged.passUnretained(self).toOpaque()),
                             elements: outlineElements())
    }

    /// Paths are equal with the same outline and attributes.
    /// QUIRK: every attribute counts, the flatness and the dashes too, while the hash is the object's own, so that equal paths have different ones; observed on Mac Catalyst 27.0, pinned by runBackgroundShadowTests in Tests/BackgroundDrawingTests.swift.
    @objc public override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? UIBezierPath else { return false }
        return other === self || record.path == other.record.path && record.sharesAttributes(with: other.record)
    }

    // MARK: Drawing

    /// Fills with the current fill color.
    @objc func fill() { fill(blendMode: nil, alpha: 1) }

    /// Fills in a blend mode with an opacity.
    @objc(fillWithBlendMode:alpha:) func fill(with blendMode: CGBlendMode, alpha: CGFloat) { fill(blendMode: blendMode, alpha: alpha) }

    /// Strokes with the current stroke color.
    @objc func stroke() { stroke(blendMode: nil, alpha: 1) }

    /// Strokes in a blend mode with an opacity.
    @objc(strokeWithBlendMode:alpha:) func stroke(with blendMode: CGBlendMode, alpha: CGFloat) { stroke(blendMode: blendMode, alpha: alpha) }

    /// Intersects the clip of the current context with the inside of the path.
    @objc func addClip() {
        guard let context = GraphicsContexts.current else { return }
        context.addPath(record.path)
        if record.evenOdd { context.clip(using: .evenOdd) } else { context.clip() }
    }
}

extension UIBezierPath {
    /// A closed path of a rectangle, from its top left and clockwise.
    public convenience init(rect: CGRect) {
        self.init()
        addRectangle(rect)
    }

    /// A path of the ellipse fitting a rectangle.
    public convenience init(ovalIn rect: CGRect) {
        self.init()
        record.path.addEllipse(in: rect)
    }

    /// A rectangle with all four corners rounded.
    public convenience init(roundedRect rect: CGRect, cornerRadius: CGFloat) {
        self.init()
        addRounded(rect, corners: .allCorners, radii: CGSize(width: cornerRadius, height: cornerRadius))
    }

    /// A rectangle with some corners rounded; radii are limited to half a side.
    public convenience init(roundedRect rect: CGRect, byRoundingCorners corners: UIRectCorner, cornerRadii: CGSize) {
        self.init()
        addRounded(rect, corners: corners, radii: cornerRadii)
    }

    /// An arc of a circle. Angles are in radians from the positive x axis; clockwise is as seen with y growing downward.
    public convenience init(arcCenter center: CGPoint, radius: CGFloat, startAngle: CGFloat, endAngle: CGFloat, clockwise: Bool) {
        self.init()
        addArc(withCenter: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: clockwise)
    }

    /// A path with the elements of a Core Graphics path.
    public convenience init(cgPath: CGPath) {
        self.init()
        record.path.addPath(cgPath)
    }

    /// The outline's elements in order, each with its points as Core Graphics keeps them.
    @nonobjc fileprivate func outlineElements() -> [PathArchive.Element] {
        var elements: [PathArchive.Element] = []
        record.path.applyWithBlock { element in
            let kind = Int(element.pointee.type.rawValue)
            let count = kind == 4 ? 0 : kind == 3 ? 3 : kind == 2 ? 2 : 1
            let points = (0..<count).map { PathArchive.Point(x: Double(element.pointee.points[$0].x), y: Double(element.pointee.points[$0].y)) }
            elements.append(PathArchive.Element(kind: kind, points: points))
        }
        return elements
    }

    @nonobjc fileprivate class func made(_ build: (UIBezierPath) -> Void) -> Self {
        let path = _compatPath()
        build(path)
        return path
    }

    @nonobjc fileprivate func addRectangle(_ rect: CGRect) {
        record.path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        record.path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        record.path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        record.path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        record.path.closeSubpath()
    }

    /// Adds a rectangle with corners whose curve grows gently from the sides.
    ///
    /// QUIRK: a corner takes more than one and a half times its radius of each side, which is the width of the radii alone: two curves with a short
    /// one of a circle's between them. The outline ends with a line to where it began, and is not closed. Observed by reading the elements
    /// of such paths on Mac Catalyst 27.0, pinned by runRoundedPathTests. Where a side has no room for those of its corners that are round the
    /// system squeezes them; here all are quarters of ellipses then, as before.
    /// - Returns: false where a side has no room for its corners.
    @nonobjc private func addGentlyRounded(_ rect: CGRect, corners: UIRectCorner, radius: CGFloat) -> Bool {
        // From the corner along either side, in radii: where the curve starts and its points up to the middle part, which is the same backward.
        let start = 1.528665, points: [(along: CGFloat, off: CGFloat)] = [(1.088493, 0), (0.868407, 0), (0.631494, 0.074911), (0.372824, 0.16906)]
        func hasRoom(_ length: CGFloat, _ one: UIRectCorner, _ other: UIRectCorner) -> Bool {
            CGFloat((corners.contains(one) ? 1 : 0) + (corners.contains(other) ? 1 : 0)) * start * radius <= length
        }
        guard hasRoom(rect.width, .topLeft, .topRight), hasRoom(rect.width, .bottomLeft, .bottomRight),
              hasRoom(rect.height, .topLeft, .bottomLeft), hasRoom(rect.height, .topRight, .bottomRight) else { return false }
        let path = record.path
        // Each corner as it is come to, with the ways back along the side before it and on along the one after.
        let turns: [(UIRectCorner, CGPoint, back: CGVector, on: CGVector)] = [
            (.topRight, CGPoint(x: rect.maxX, y: rect.minY), CGVector(dx: -1, dy: 0), CGVector(dx: 0, dy: 1)),
            (.bottomRight, CGPoint(x: rect.maxX, y: rect.maxY), CGVector(dx: 0, dy: -1), CGVector(dx: -1, dy: 0)),
            (.bottomLeft, CGPoint(x: rect.minX, y: rect.maxY), CGVector(dx: 1, dy: 0), CGVector(dx: 0, dy: -1)),
            (.topLeft, CGPoint(x: rect.minX, y: rect.minY), CGVector(dx: 0, dy: 1), CGVector(dx: 1, dy: 0)),
        ]
        let first = CGPoint(x: rect.minX + (corners.contains(.topLeft) ? start * radius : 0), y: rect.minY)
        path.move(to: first)
        for (corner, place, back, on) in turns {
            guard corners.contains(corner) else {
                path.addLine(to: place)
                continue
            }
            func point(_ along: CGFloat, _ off: CGFloat, _ way: CGVector, _ other: CGVector) -> CGPoint {
                CGPoint(x: place.x + (way.dx * along + other.dx * off) * radius, y: place.y + (way.dy * along + other.dy * off) * radius)
            }
            func before(_ index: Int) -> CGPoint { point(points[index].along, points[index].off, back, on) }
            func after(_ index: Int) -> CGPoint { point(points[index].along, points[index].off, on, back) }
            path.addLine(to: point(start, 0, back, on))
            path.addCurve(to: before(2), control1: before(0), control2: before(1))
            path.addLine(to: before(2))
            path.addCurve(to: after(2), control1: before(3), control2: after(3))
            path.addCurve(to: point(start, 0, on, back), control1: after(1), control2: after(0))
        }
        path.addLine(to: first)
        return true
    }

    @nonobjc fileprivate func addRounded(_ rect: CGRect, corners: UIRectCorner, radii: CGSize) {
        if radii.width > 0, !corners.isEmpty, addGentlyRounded(rect.standardized, corners: corners, radius: radii.width) { return }
        let rx = min(max(radii.width, 0), rect.width / 2), ry = min(max(radii.height, 0), rect.height / 2)
        let path = record.path
        guard rx > 0, ry > 0, !corners.isEmpty else {
            path.addRect(rect)
            return
        }
        let topLeft = corners.contains(.topLeft), topRight = corners.contains(.topRight)
        let bottomLeft = corners.contains(.bottomLeft), bottomRight = corners.contains(.bottomRight)
        // A quarter ellipse is a cubic curve with control points this share of the way along the radii.
        let k: CGFloat = 0.5522847498
        path.move(to: CGPoint(x: rect.minX + (topLeft ? rx : 0), y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX - (topRight ? rx : 0), y: rect.minY))
        if topRight {
            path.addCurve(to: CGPoint(x: rect.maxX, y: rect.minY + ry), control1: CGPoint(x: rect.maxX - rx + rx * k, y: rect.minY),
                          control2: CGPoint(x: rect.maxX, y: rect.minY + ry - ry * k))
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY - (bottomRight ? ry : 0)))
        if bottomRight {
            path.addCurve(to: CGPoint(x: rect.maxX - rx, y: rect.maxY), control1: CGPoint(x: rect.maxX, y: rect.maxY - ry + ry * k),
                          control2: CGPoint(x: rect.maxX - rx + rx * k, y: rect.maxY))
        }
        path.addLine(to: CGPoint(x: rect.minX + (bottomLeft ? rx : 0), y: rect.maxY))
        if bottomLeft {
            path.addCurve(to: CGPoint(x: rect.minX, y: rect.maxY - ry), control1: CGPoint(x: rect.minX + rx - rx * k, y: rect.maxY),
                          control2: CGPoint(x: rect.minX, y: rect.maxY - ry + ry * k))
        }
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY + (topLeft ? ry : 0)))
        if topLeft {
            path.addCurve(to: CGPoint(x: rect.minX + rx, y: rect.minY), control1: CGPoint(x: rect.minX, y: rect.minY + ry - ry * k),
                          control2: CGPoint(x: rect.minX + rx - rx * k, y: rect.minY))
        }
        path.closeSubpath()
    }

    @nonobjc fileprivate func fill(blendMode: CGBlendMode?, alpha: CGFloat) {
        guard let context = GraphicsContexts.current, !record.path.isEmpty else { return }
        context.saveGState()
        if let blendMode { context.setBlendMode(blendMode) }
        context.setAlpha(alpha)
        context.addPath(record.path)
        context.fillPath(using: record.evenOdd ? .evenOdd : .winding)
        context.restoreGState()
    }

    @nonobjc fileprivate func stroke(blendMode: CGBlendMode?, alpha: CGFloat) {
        guard let context = GraphicsContexts.current, !record.path.isEmpty else { return }
        context.saveGState()
        if let blendMode { context.setBlendMode(blendMode) }
        context.setAlpha(alpha)
        context.setLineWidth(record.lineWidth)
        context.setLineCap(record.lineCap)
        context.setLineJoin(record.lineJoin)
        context.setMiterLimit(record.miterLimit)
        context.setFlatness(record.flatness)
        if !record.dash.isEmpty { context.setLineDash(phase: record.dashPhase, lengths: record.dash) }
        context.addPath(record.path)
        context.strokePath()
        context.restoreGState()
    }
}
