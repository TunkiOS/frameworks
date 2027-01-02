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
    /// one of a circle's between them. On a side that has no room for that the corner takes half of the side, whatever its radius, and no longer
    /// grows from it: a capsule is as long as its side allows. A corner without room on both sides is a quarter of a circle, a little wider than
    /// one where another side has room; where none has, all four corners are round, asked for or not. Curves of no length stand where the system has them. The outline ends with a line to where it
    /// began, and is not closed. Observed by reading the elements of such paths, with seven choices of corners and sides from 10 to 100
    /// for a radius of 10, on Mac Catalyst 27.0, pinned by runRoundedPathTests and runSqueezedPathTests.
    @nonobjc private func addGentlyRounded(_ rect: CGRect, corners asked: UIRectCorner, radius: CGFloat) {
        // From the corner along either side, in radii: where the curve starts and its points up to the middle part, which is the same backward.
        let start = 1.528665, points: [(along: CGFloat, off: CGFloat)] = [(1.088493, 0), (0.868407, 0), (0.631494, 0.074911), (0.372824, 0.16906)]
        // The same for a corner that one of the sides has no room for, in halves of that side, and from there on the points to that side.
        let free: [(along: CGFloat, off: CGFloat)] = [(1.509915, 0), (1.069743, 0), (0.849657, 0), (0.612744, 0.074911), (0.244858, 0.208811)]
        let squeezed: [CGFloat] = [0.558504, 0.95]
        // Each corner as it is come to, with the ways back along the side before it and on along the one after, and their lengths.
        let turns: [(corner: UIRectCorner, place: CGPoint, back: CGVector, on: CGVector, before: CGFloat, after: CGFloat)] = [
            (.topRight, CGPoint(x: rect.maxX, y: rect.minY), CGVector(dx: -1, dy: 0), CGVector(dx: 0, dy: 1), rect.width, rect.height),
            (.bottomRight, CGPoint(x: rect.maxX, y: rect.maxY), CGVector(dx: 0, dy: -1), CGVector(dx: -1, dy: 0), rect.height, rect.width),
            (.bottomLeft, CGPoint(x: rect.minX, y: rect.maxY), CGVector(dx: 1, dy: 0), CGVector(dx: 0, dy: -1), rect.width, rect.height),
            (.topLeft, CGPoint(x: rect.minX, y: rect.minY), CGVector(dx: 0, dy: 1), CGVector(dx: 1, dy: 0), rect.height, rect.width),
        ]
        /// Whether the side between two corners has no room for those of them that are round.
        func isShort(_ length: CGFloat, _ one: UIRectCorner, _ other: UIRectCorner) -> Bool {
            CGFloat((asked.contains(one) ? 1 : 0) + (asked.contains(other) ? 1 : 0)) * start * radius > length
        }
        // The side before each corner.
        let short = [isShort(rect.width, .topLeft, .topRight), isShort(rect.height, .topRight, .bottomRight),
                     isShort(rect.width, .bottomLeft, .bottomRight), isShort(rect.height, .topLeft, .bottomLeft)]
        let isShortAround = !short.contains(false), corners: UIRectCorner = isShortAround ? .allCorners : asked
        // For a corner that neither side has room for: where the arc starts, and its control points.
        let arc: (start: CGFloat, control: CGFloat) = isShortAround ? (1, 0.447715) : (0.93125, 0.416934)
        let path = record.path
        let first = CGPoint(x: rect.minX + (short[0] ? rect.width / 2 : corners.contains(.topLeft) ? start * radius : 0), y: rect.minY)
        path.move(to: first)
        for (index, turn) in turns.enumerated() {
            let isRound = corners.contains(turn.corner), isShortBefore = short[index], isShortAfter = short[(index + 1) % 4]
            func point(_ along: CGFloat, _ off: CGFloat, _ way: CGVector, _ other: CGVector, _ unit: CGFloat) -> CGPoint {
                CGPoint(x: turn.place.x + (way.dx * along + other.dx * off) * unit, y: turn.place.y + (way.dy * along + other.dy * off) * unit)
            }
            func stay(at place: CGPoint) { path.addCurve(to: place, control1: place, control2: place) }
            guard isShortBefore || isShortAfter else {
                guard isRound else {
                    path.addLine(to: turn.place)
                    continue
                }
                func before(_ index: Int) -> CGPoint { point(points[index].along, points[index].off, turn.back, turn.on, radius) }
                func after(_ index: Int) -> CGPoint { point(points[index].along, points[index].off, turn.on, turn.back, radius) }
                path.addLine(to: point(start, 0, turn.back, turn.on, radius))
                path.addCurve(to: before(2), control1: before(0), control2: before(1))
                path.addLine(to: before(2))
                path.addCurve(to: after(2), control1: before(3), control2: after(3))
                path.addCurve(to: point(start, 0, turn.on, turn.back, radius), control1: after(1), control2: after(0))
                continue
            }
            // What the corner takes of its short sides; nothing if it is not round.
            let unit = isRound ? min(isShortBefore ? turn.before / 2 : .infinity, isShortAfter ? turn.after / 2 : .infinity) : 0
            func before(_ along: CGFloat, _ off: CGFloat = 0) -> CGPoint { point(along, off, turn.back, turn.on, unit) }
            func after(_ along: CGFloat, _ off: CGFloat = 0) -> CGPoint { point(along, off, turn.on, turn.back, unit) }
            if isShortBefore {
                path.addLine(to: point(turn.before / 2, 0, turn.back, turn.on, 1))
                stay(at: before(1))
            } else if isRound {
                path.addLine(to: point(start, 0, turn.back, turn.on, radius))
                path.addCurve(to: before(free[3].along, free[3].off), control1: before(free[1].along), control2: before(free[2].along))
            } else {
                path.addLine(to: turn.place)
                stay(at: turn.place)
            }
            switch (isShortBefore, isShortAfter) {
            case _ where !isRound:
                path.addLine(to: turn.place)
                stay(at: turn.place)
                stay(at: turn.place)
            case (true, true):
                path.addLine(to: before(arc.start))
                path.addCurve(to: after(arc.start), control1: before(arc.control), control2: after(arc.control))
                stay(at: after(1))
            case (true, false):
                path.addLine(to: before(squeezed[1]))
                path.addCurve(to: after(free[3].along, free[3].off), control1: before(squeezed[0]), control2: after(free[4].along, free[4].off))
                path.addCurve(to: after(free[0].along), control1: after(free[2].along), control2: after(free[1].along))
            default:
                path.addLine(to: before(free[3].along, free[3].off))
                path.addCurve(to: after(squeezed[1]), control1: before(free[4].along, free[4].off), control2: after(squeezed[0]))
                stay(at: after(1))
            }
        }
        path.addLine(to: first)
    }

    @nonobjc fileprivate func addRounded(_ rect: CGRect, corners: UIRectCorner, radii: CGSize) {
        let rect = rect.standardized
        guard radii.width > 0, !corners.isEmpty, rect.width > 0, rect.height > 0 else {
            record.path.addRect(rect)
            return
        }
        addGentlyRounded(rect, corners: corners, radius: radii.width)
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
