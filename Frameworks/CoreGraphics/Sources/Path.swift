import CoreFoundation
import CoreGraphicsPrivate
import Foundation
import Silica

private final class NativePath: NSObject {
    let storage: PathStorage
    @objc(_cfTypeID) func cfTypeID() -> UInt { NativeGraphicsTypeID.path }
    init(_ path: Silica.Path = Silica.Path()) { storage = PathStorage(path: path) }
}

private func pathObject(_ handle: OpaquePointer?) -> NativePath? {
    handle.map { Unmanaged<NativePath>.fromOpaque(UnsafeRawPointer($0)).takeUnretainedValue() }
}

func pathValue(_ handle: OpaquePointer?) -> Silica.Path? {
    pathObject(handle)?.storage.path
}

func makePath(_ path: Silica.Path) -> OpaquePointer {
    OpaquePointer(Unmanaged.passRetained(NativePath(path)).toOpaque())
}

private func transform(_ matrix: UnsafePointer<CGAffineTransform>?) -> Silica.AffineTransform? {
    matrix.map { m in
        let v = m.pointee
        return Silica.AffineTransform(a: v.a, b: v.b, c: v.c, d: v.d, tx: v.tx, ty: v.ty)
    }
}

private func rectangle(_ rect: CGRect) -> Silica.Rect {
    Silica.Rect(x: rect.origin.x, y: rect.origin.y, width: rect.size.width, height: rect.size.height)
}

private func rectangle(_ rect: Silica.Rect) -> CGRect {
    CGRect(origin: CGPoint(x: rect.origin.x, y: rect.origin.y), size: CGSize(width: rect.size.width, height: rect.size.height))
}

private func point(_ value: Silica.Point) -> CGPoint { CGPoint(x: value.x, y: value.y) }
private func point(_ value: CGPoint) -> Silica.Point { Silica.Point(x: value.x, y: value.y) }
private func rule(_ evenOdd: Bool) -> Silica.FillRule { evenOdd ? .evenOdd : .winding }

private func edit(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ body: (inout Silica.Path) -> Void) {
    pathObject(handle)?.storage.append(transform: transform(matrix), body)
}

@c(CGPathGetTypeID)
public func pathTypeID() -> UInt { NativeGraphicsTypeID.path }

@c(CGPathCreateMutable)
public func createMutablePath() -> OpaquePointer { makePath(Silica.Path()) }

@c(CGPathCreateCopy)
public func copyPath(_ handle: OpaquePointer?) -> OpaquePointer? {
    pathObject(handle).map { makePath($0.storage.path) }
}

@c(CGPathCreateMutableCopy)
public func copyMutablePath(_ handle: OpaquePointer?) -> OpaquePointer? { copyPath(handle) }

@c(CGPathCreateCopyByTransformingPath)
public func copyTransformedPath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?) -> OpaquePointer? {
    pathObject(handle).map { makePath($0.storage.path.applying(transform(matrix) ?? .identity)) }
}

@c(CGPathCreateMutableCopyByTransformingPath)
public func copyTransformedMutablePath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?) -> OpaquePointer? {
    copyTransformedPath(handle, matrix)
}

@c(CGPathRetain)
public func retainPath(_ handle: OpaquePointer?) -> OpaquePointer? {
    if let handle { _ = Unmanaged<NativePath>.fromOpaque(UnsafeRawPointer(handle)).retain() }
    return handle
}

@c(CGPathRelease)
public func releasePath(_ handle: OpaquePointer?) {
    if let handle { Unmanaged<NativePath>.fromOpaque(UnsafeRawPointer(handle)).release() }
}

@c(CGPathEqualToPath)
public func equalPath(_ left: OpaquePointer?, _ right: OpaquePointer?) -> Bool {
    pathObject(left)?.storage.path == pathObject(right)?.storage.path
}

@c(CGPathCreateWithRect)
public func createRectPath(_ rect: CGRect, _ matrix: UnsafePointer<CGAffineTransform>?) -> OpaquePointer {
    makePath(Silica.Path(rectangle(rect)).applying(transform(matrix) ?? .identity))
}

@c(CGPathCreateWithEllipseInRect)
public func createEllipsePath(_ rect: CGRect, _ matrix: UnsafePointer<CGAffineTransform>?) -> OpaquePointer {
    makePath(Silica.Path(ellipseIn: rectangle(rect)).applying(transform(matrix) ?? .identity))
}

@c(CGPathCreateWithRoundedRect)
public func createRoundedRectPath(_ rect: CGRect, _ width: Double, _ height: Double, _ matrix: UnsafePointer<CGAffineTransform>?) -> OpaquePointer {
    let path = Silica.Path(roundedRect: rectangle(rect), cornerSize: Silica.Size(width: width, height: height))
    return makePath(path.applying(transform(matrix) ?? .identity))
}

@c(CGPathMoveToPoint)
public func movePath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ x: Double, _ y: Double) {
    edit(handle, matrix) { $0.move(to: Silica.Point(x: x, y: y)) }
}

@c(CGPathAddLineToPoint)
public func linePath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ x: Double, _ y: Double) {
    edit(handle, matrix) { $0.addLine(to: Silica.Point(x: x, y: y)) }
}

@c(CGPathAddQuadCurveToPoint)
public func quadPath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ cx: Double, _ cy: Double, _ x: Double, _ y: Double) {
    edit(handle, matrix) { $0.addQuadCurve(to: Silica.Point(x: x, y: y), control: Silica.Point(x: cx, y: cy)) }
}

@c(CGPathAddCurveToPoint)
public func cubicPath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ ax: Double, _ ay: Double, _ bx: Double, _ by: Double, _ x: Double, _ y: Double) {
    edit(handle, matrix) { $0.addCurve(to: Silica.Point(x: x, y: y), control1: Silica.Point(x: ax, y: ay), control2: Silica.Point(x: bx, y: by)) }
}

@c(CGPathCloseSubpath)
public func closePath(_ handle: OpaquePointer?) { edit(handle, nil) { $0.closeSubpath() } }

@c(CGPathAddRect)
public func addRectPath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ rect: CGRect) {
    edit(handle, matrix) { $0.addRect(rectangle(rect)) }
}

@c(CGPathAddRects)
public func addRectsPath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ rects: UnsafePointer<CGRect>?, _ count: Int) {
    guard let rects, count > 0 else { return }
    edit(handle, matrix) { $0.addRects(UnsafeBufferPointer(start: rects, count: count).map(rectangle)) }
}

@c(CGPathAddLines)
public func addLinesPath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ points: UnsafePointer<CGPoint>?, _ count: Int) {
    guard let points, count > 0 else { return }
    edit(handle, matrix) { $0.addLines(UnsafeBufferPointer(start: points, count: count).map(point)) }
}

@c(CGPathAddRoundedRect)
public func addRoundedRectPath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ rect: CGRect, _ width: Double, _ height: Double) {
    edit(handle, matrix) { $0.addRoundedRect(in: rectangle(rect), cornerSize: Silica.Size(width: width, height: height)) }
}

@c(CGPathAddEllipseInRect)
public func addEllipsePath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ rect: CGRect) {
    edit(handle, matrix) { $0.addEllipse(in: rectangle(rect)) }
}

@c(CGPathAddArc)
public func addArcPath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ x: Double, _ y: Double, _ radius: Double, _ start: Double, _ end: Double, _ clockwise: Bool) {
    edit(handle, matrix) { $0.addArc(center: Silica.Point(x: x, y: y), radius: radius, startAngle: start, endAngle: end, clockwise: clockwise) }
}

@c(CGPathAddRelativeArc)
public func addRelativeArcPath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ x: Double, _ y: Double, _ radius: Double, _ start: Double, _ delta: Double) {
    addArcPath(handle, matrix, x, y, radius, start, start + delta, delta < 0)
}

@c(CGPathAddArcToPoint)
public func addTangentArcPath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double, _ radius: Double) {
    edit(handle, matrix) { $0.addArc(tangent1End: Silica.Point(x: x1, y: y1), tangent2End: Silica.Point(x: x2, y: y2), radius: radius) }
}

@c(CGPathAddPath)
public func appendPath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ other: OpaquePointer?) {
    guard let other = pathObject(other)?.storage.path else { return }
    pathObject(handle)?.storage.path.addPath(other, transform: transform(matrix) ?? .identity)
}

@c(CGPathIsEmpty)
public func emptyPath(_ handle: OpaquePointer?) -> Bool { pathObject(handle)?.storage.path.isEmpty ?? true }

@c(CGPathIsRect)
public func rectangularPath(_ handle: OpaquePointer?, _ result: UnsafeMutablePointer<CGRect>?) -> Bool {
    guard let rect = pathObject(handle)?.storage.rectangle else { return false }
    result?.pointee = rectangle(rect)
    return true
}

@c(CGPathGetCurrentPoint)
public func currentPathPoint(_ handle: OpaquePointer?) -> CGPoint {
    pathObject(handle)?.storage.path.currentPoint.map(point) ?? CGPoint(x: 0, y: 0)
}

@c(CGPathGetBoundingBox)
public func boundingPath(_ handle: OpaquePointer?) -> CGRect {
    guard let path = pathObject(handle)?.storage.path, !path.isEmpty else { return CGRectNull }
    return rectangle(path.controlPointBounds)
}

@c(CGPathGetPathBoundingBox)
public func tightBoundingPath(_ handle: OpaquePointer?) -> CGRect {
    guard let path = pathObject(handle)?.storage.path, !path.isEmpty else { return CGRectNull }
    return rectangle(path.boundingRect)
}

@c(CGPathContainsPoint)
public func pathContainsPoint(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ value: CGPoint, _ evenOdd: Bool) -> Bool {
    let transformed = point(value).applying(transform(matrix) ?? .identity)
    return pathObject(handle)?.storage.path.contains(transformed, using: rule(evenOdd)) ?? false
}

@c(CGPathApply)
public func applyPath(_ handle: OpaquePointer?, _ info: UnsafeMutableRawPointer?, _ callback: (@convention(c) (UnsafeMutableRawPointer?, UnsafePointer<CGPathElement>) -> Void)?) {
    guard let callback, let elements = pathObject(handle)?.storage.path.elements else { return }
    for element in elements {
        let kind: CGPathElementType
        var points: [CGPoint]
        switch element {
        case .move(let value): kind = .moveToPoint; points = [point(value)]
        case .line(let value): kind = .addLineToPoint; points = [point(value)]
        case .quadCurve(let value, let control): kind = .addQuadCurveToPoint; points = [point(control), point(value)]
        case .curve(let value, let first, let second): kind = .addCurveToPoint; points = [point(first), point(second), point(value)]
        case .closeSubpath: kind = .closeSubpath; points = []
        }
        // An element without points still needs an address, which nothing is read from.
        if points.isEmpty { points = [CGPoint(x: 0, y: 0)] }
        points.withUnsafeMutableBufferPointer { buffer in
            guard let start = buffer.baseAddress else { return }
            var record = CGPathElement(type: kind, points: start)
            callback(info, &record)
        }
    }
}

@c(CGPathCreateCopyByDashingPath)
public func dashedPath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ phase: Double, _ lengths: UnsafePointer<Double>?, _ count: Int) -> OpaquePointer? {
    guard let path = pathObject(handle)?.storage.path else { return nil }
    let lengths = lengths.map { Array(UnsafeBufferPointer(start: $0, count: max(0, count))) } ?? []
    return makePath(path.applying(transform(matrix) ?? .identity).dashed(phase: phase, lengths: lengths))
}

@c(CGPathCreateCopyByStrokingPath)
public func strokedPath(_ handle: OpaquePointer?, _ matrix: UnsafePointer<CGAffineTransform>?, _ width: Double, _ cap: CGLineCap, _ join: CGLineJoin, _ miterLimit: Double) -> OpaquePointer? {
    guard let path = pathObject(handle)?.storage.path else { return nil }
    let style = Silica.StrokeStyle(lineWidth: width, lineCap: Silica.LineCap(rawValue: UInt8(clamping: cap.rawValue)) ?? .butt,
                                  lineJoin: Silica.LineJoin(rawValue: UInt8(clamping: join.rawValue)) ?? .miter, miterLimit: miterLimit)
    return makePath(path.applying(transform(matrix) ?? .identity).strokedPath(style))
}

@c(CGPathCreateCopyByNormalizing)
public func normalizePath(_ handle: OpaquePointer?, _ evenOdd: Bool) -> OpaquePointer? {
    pathObject(handle).map { makePath($0.storage.path.normalized(using: rule(evenOdd))) }
}

private func combinePath(_ left: OpaquePointer?, _ right: OpaquePointer?, _ operation: (Silica.Path, Silica.Path) -> Silica.Path) -> OpaquePointer? {
    guard let left = pathObject(left)?.storage.path, let right = pathObject(right)?.storage.path else { return nil }
    return makePath(operation(left, right))
}

@c(CGPathCreateCopyByUnioningPath)
public func unionPath(_ left: OpaquePointer?, _ right: OpaquePointer?, _ evenOdd: Bool) -> OpaquePointer? {
    combinePath(left, right) { $0.union($1, using: rule(evenOdd)) }
}
@c(CGPathCreateCopyByIntersectingPath)
public func intersectPath(_ left: OpaquePointer?, _ right: OpaquePointer?, _ evenOdd: Bool) -> OpaquePointer? {
    combinePath(left, right) { $0.intersection($1, using: rule(evenOdd)) }
}
@c(CGPathCreateCopyBySubtractingPath)
public func subtractPath(_ left: OpaquePointer?, _ right: OpaquePointer?, _ evenOdd: Bool) -> OpaquePointer? {
    combinePath(left, right) { $0.subtracting($1, using: rule(evenOdd)) }
}
@c(CGPathCreateCopyBySymmetricDifferenceOfPath)
public func differencePath(_ left: OpaquePointer?, _ right: OpaquePointer?, _ evenOdd: Bool) -> OpaquePointer? {
    combinePath(left, right) { $0.symmetricDifference($1, using: rule(evenOdd)) }
}
@c(CGPathCreateCopyOfLineBySubtractingPath)
public func subtractLinePath(_ left: OpaquePointer?, _ right: OpaquePointer?, _ evenOdd: Bool) -> OpaquePointer? {
    combinePath(left, right) { $0.lineSubtraction($1, using: rule(evenOdd)) }
}
@c(CGPathCreateCopyOfLineByIntersectingPath)
public func intersectLinePath(_ left: OpaquePointer?, _ right: OpaquePointer?, _ evenOdd: Bool) -> OpaquePointer? {
    combinePath(left, right) { $0.lineIntersection($1, using: rule(evenOdd)) }
}
@c(CGPathCreateCopyByFlattening)
public func flattenPath(_ handle: OpaquePointer?, _ threshold: Double) -> OpaquePointer? {
    pathObject(handle).map { makePath($0.storage.path.flattened(threshold: threshold)) }
}
@c(CGPathIntersectsPath)
public func pathsIntersect(_ left: OpaquePointer?, _ right: OpaquePointer?, _ evenOdd: Bool) -> Bool {
    guard let left = pathObject(left)?.storage.path, let right = pathObject(right)?.storage.path else { return false }
    return left.intersects(right, using: rule(evenOdd))
}
@c(CGPathCreateSeparateComponents)
public func pathComponents(_ handle: OpaquePointer?, _ evenOdd: Bool) -> UnsafeMutableRawPointer? {
    guard let path = pathObject(handle)?.storage.path else { return nil }
    let paths = path.componentsSeparated(using: rule(evenOdd)).map { NativePath($0) }
    var values = paths.map { Optional(UnsafeRawPointer(Unmanaged.passUnretained($0).toOpaque())) }
    var callbacks = kCFTypeArrayCallBacks
    return withExtendedLifetime(paths) {
        values.withUnsafeMutableBufferPointer { buffer in
            CFArrayCreate(nil, buffer.baseAddress, buffer.count, &callbacks).map { Unmanaged.passRetained($0).toOpaque() }
        }
    }
}
