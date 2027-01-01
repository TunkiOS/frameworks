// HIShape.h in HIServices on Linux: HIView's shapes,
// over Graphite's. What the documentation leaves open is as macOS 27.0.1's
// library does it, called through these functions (Tests/Load32.c, and
// Graphite's ShapeTests); where that stops the program for a NULL shape, this
// answers as for an empty one.
#if !canImport(Darwin)
import CoreFoundation
import Foundation
import Graphite2D
import GraphiteCore

private let noError: Int32 = 0
private let parameterError: Int32 = -50

/// An HIShapeRef.
public typealias ShapeReference = OpaquePointer
/// A CGFloat: a double where pointers are of 64 bits, and a float elsewhere.
#if _pointerBitWidth(_64)
public typealias Component = Double
#else
public typealias Component = Float
#endif
/// A CGRect: four CGFloats. C's structures can't be named in a function Swift exports to it.
public typealias RectanglePointer = UnsafePointer<Component>
public typealias MutableRectanglePointer = UnsafeMutablePointer<Component>

@_silgen_name("HIServicesCreateShapeObject")
private func createObject() -> ShapeReference?
@_silgen_name("CFRetain")
private func retainObject(_ object: ShapeReference) -> ShapeReference

// QuickDraw's, of the same Graphite library, and Core Graphics'.
@_silgen_name("NewRgn")
private func newRegion() -> OpaquePointer?
@_silgen_name("DisposeRgn")
private func disposeRegion(_ region: OpaquePointer)
@_silgen_name("SetEmptyRgn")
private func setEmptyRegion(_ region: OpaquePointer)
@_silgen_name("RectRgn")
private func setRectangle(_ region: OpaquePointer, _ rectangle: UnsafePointer<Int16>)
@_silgen_name("UnionRgn")
private func uniteRegions(_ first: OpaquePointer, _ second: OpaquePointer, _ result: OpaquePointer)
@_silgen_name("SetPortClipRegion")
private func setClip(_ port: OpaquePointer, _ region: OpaquePointer)
private typealias RegionProcedure = @convention(c) (UInt16, OpaquePointer?, UnsafePointer<Int16>?, UnsafeMutableRawPointer?) -> Int32
@_silgen_name("QDRegionToRects")
private func enumerateRegion(_ region: OpaquePointer, _ direction: Int32, _ procedure: RegionProcedure, _ data: UnsafeMutableRawPointer?) -> Int32
@_silgen_name("CGContextBeginPath")
private func beginPath(_ context: OpaquePointer)
@_silgen_name("CGContextAddRects")
private func addRectangles(_ context: OpaquePointer, _ rectangles: UnsafePointer<Component>, _ count: Int)

// MARK: Objects

/// The shapes, by their objects' addresses.
private final class ShapeTable: @unchecked Sendable {

    static let shared = ShapeTable()

    struct Entry {
        var shape: Shape
        let isMutable: Bool
    }

    private let lock = NSLock()
    private var entries: [ShapeReference: Entry] = [:]

    subscript(_ reference: ShapeReference?) -> Entry? {
        get {
            guard let reference else { return nil }
            lock.lock()
            defer { lock.unlock() }
            return entries[reference]
        }
        set {
            guard let reference else { return }
            lock.lock()
            defer { lock.unlock() }
            entries[reference] = newValue
        }
    }
}

private var table: ShapeTable { .shared }

private func make(_ shape: Shape, mutable: Bool = false) -> ShapeReference? {
    guard let object = createObject() else { return nil }
    table[object] = ShapeTable.Entry(shape: shape, isMutable: mutable)
    return object
}

/// A new shape of a region, for the exports outside this file that make shapes.
func shapeObject(of region: Graphite2D.Region) -> ShapeReference? { make(Shape(region)) }

/// Gives a mutable shape another area, which the caller works out from what it was.
private func change(_ reference: ShapeReference?, _ body: (Shape) -> Shape?) -> Int32 {
    guard var entry = table[reference], entry.isMutable, let shape = body(entry.shape) else { return parameterError }
    entry.shape = shape
    table[reference] = entry
    return noError
}

private func combine(_ first: ShapeReference?, _ second: ShapeReference?, _ body: (Shape, Shape) -> Shape) -> Shape? {
    guard let one = table[first], let other = table[second] else { return nil }
    return body(one.shape, other.shape)
}

@c(HIServicesShapeEnded)
public func shapeEnded(_ reference: ShapeReference?) { table[reference] = nil }

@c(HIServicesShapesEqual)
public func shapesEqual(_ first: ShapeReference?, _ second: ShapeReference?) -> UInt8 { table[first]?.shape == table[second]?.shape ? 1 : 0 }

private func rectangle(_ pointer: RectanglePointer) -> ShapeRectangle {
    ShapeRectangle(x: Double(pointer[0]), y: Double(pointer[1]), width: Double(pointer[2]), height: Double(pointer[3]))
}

private func components(_ rectangle: ShapeRectangle) -> [Component] {
    [Component(rectangle.x), Component(rectangle.y), Component(rectangle.width), Component(rectangle.height)]
}

// MARK: Regions

/// The area of a QuickDraw region.
private func region(_ handle: OpaquePointer) -> Region {
    final class Collected { var region = Region() }
    let collected = Collected()
    let parse: RegionProcedure = { message, _, rectangle, data in
        guard message == 2, let rectangle, let data else { return 0 }
        let collected = Unmanaged<Collected>.fromOpaque(data).takeUnretainedValue()
        collected.region = collected.region.union(Region(rect: Rect(top: rectangle[0], left: rectangle[1], bottom: rectangle[2], right: rectangle[3])))
        return 0
    }
    // From the top left.
    _ = enumerateRegion(handle, 5, parse, Unmanaged.passUnretained(collected).toOpaque())
    return collected.region
}

/// Makes a QuickDraw region a shape's whole pixels, as far as its 16 bits go.
private func store(_ shape: Shape, in handle: OpaquePointer) -> Bool {
    guard let piece = newRegion() else { return false }
    defer { disposeRegion(piece) }
    setEmptyRegion(handle)
    for rectangle in shape.region.rectangles {
        setRectangle(piece, [rectangle.top, rectangle.left, rectangle.bottom, rectangle.right])
        uniteRegions(handle, piece, handle)
    }
    return true
}

// MARK: Making shapes

@c(HIShapeCreateEmpty)
public func shapeCreateEmpty() -> ShapeReference? { make(Shape()) }

@c(HIShapeCreateWithQDRgn)
public func shapeCreate(region handle: OpaquePointer?) -> ShapeReference? { handle.flatMap { make(Shape(region($0))) } }

@c(HIShapeCreateWithRect)
public func shapeCreate(rectangle given: RectanglePointer?) -> ShapeReference? { make(given.map { Shape(rectangle($0)) } ?? Shape()) }

@c(HIShapeCreateCopy)
public func shapeCreateCopy(_ reference: ShapeReference?) -> ShapeReference? {
    guard let reference, let entry = table[reference] else { return nil }
    return entry.isMutable ? make(entry.shape) : retainObject(reference)
}

@c(HIShapeCreateIntersection)
public func shapeCreateIntersection(_ first: ShapeReference?, _ second: ShapeReference?) -> ShapeReference? {
    combine(first, second) { $0.intersection($1) }.flatMap { make($0) }
}

@c(HIShapeCreateDifference)
public func shapeCreateDifference(_ first: ShapeReference?, _ second: ShapeReference?) -> ShapeReference? {
    combine(first, second) { $0.subtracting($1) }.flatMap { make($0) }
}

@c(HIShapeCreateUnion)
public func shapeCreateUnion(_ first: ShapeReference?, _ second: ShapeReference?) -> ShapeReference? {
    combine(first, second) { $0.union($1) }.flatMap { make($0) }
}

@c(HIShapeCreateXor)
public func shapeCreateXor(_ first: ShapeReference?, _ second: ShapeReference?) -> ShapeReference? {
    combine(first, second) { $0.symmetricDifference($1) }.flatMap { make($0) }
}

@c(HIShapeCreateMutable)
public func shapeCreateMutable() -> ShapeReference? { make(Shape(), mutable: true) }

@c(HIShapeCreateMutableCopy)
public func shapeCreateMutableCopy(_ reference: ShapeReference?) -> ShapeReference? {
    table[reference].flatMap { make($0.shape.wholePixels, mutable: true) }
}

@c(HIShapeCreateMutableWithRect)
public func shapeCreateMutable(rectangle given: RectanglePointer?) -> ShapeReference? {
    make(given.map { Shape(rectangle($0)) } ?? Shape(), mutable: true)
}

// MARK: Asking about shapes

@c(HIShapeIsEmpty)
public func shapeIsEmpty(_ reference: ShapeReference?) -> UInt8 { table[reference]?.shape.isEmpty ?? true ? 1 : 0 }

@c(HIShapeIsRectangular)
public func shapeIsRectangular(_ reference: ShapeReference?) -> UInt8 { table[reference]?.shape.isRectangular ?? true ? 1 : 0 }

@c(HIShapeContainsPoint)
public func shapeContains(_ reference: ShapeReference?, _ point: UnsafePointer<Component>?) -> UInt8 {
    guard let point, let shape = table[reference]?.shape else { return 0 }
    return shape.contains(x: Double(point[0]), y: Double(point[1])) ? 1 : 0
}

@c(HIShapeIntersectsRect)
public func shapeIntersects(_ reference: ShapeReference?, _ given: RectanglePointer?) -> UInt8 {
    guard let given, let shape = table[reference]?.shape else { return 0 }
    return shape.intersects(rectangle(given)) ? 1 : 0
}

@c(HIShapeGetBounds)
public func shapeBounds(_ reference: ShapeReference?, _ output: MutableRectanglePointer?) -> MutableRectanglePointer? {
    guard let output, let shape = table[reference]?.shape else { return output }
    for (index, value) in components(shape.bounds).enumerated() { output[index] = value }
    return output
}

@c(HIShapeGetAsQDRgn)
public func shapeRegion(_ reference: ShapeReference?, _ output: OpaquePointer?) -> Int32 {
    guard let output, let shape = table[reference]?.shape else { return parameterError }
    return store(shape, in: output) ? noError : -108
}

@c(HIShapeSetQDClip)
public func shapeSetClip(_ reference: ShapeReference?, _ port: OpaquePointer?) -> Int32 {
    guard let port, let shape = table[reference]?.shape else { return parameterError }
    guard let clip = newRegion() else { return -108 }
    defer { disposeRegion(clip) }
    guard store(shape, in: clip) else { return -108 }
    setClip(port, clip)
    return noError
}

@c(HIShapeReplacePathInCGContext)
public func shapeReplacePath(_ reference: ShapeReference?, _ context: OpaquePointer?) -> Int32 {
    guard let context, let shape = table[reference]?.shape else { return parameterError }
    beginPath(context)
    let rectangles = shape.isEmpty ? [] : shape.rectangles()
    if !rectangles.isEmpty { addRectangles(context, rectangles.flatMap(components), rectangles.count) }
    return noError
}

public typealias EnumerateProcedure = @convention(c) (Int32, ShapeReference?, RectanglePointer?, UnsafeMutableRawPointer?) -> Int32

/// The function hears of the start, each rectangle and the end. Its first error is the answer: one at the start ends it there,
/// and one at a rectangle goes on to the end.
@c(HIShapeEnumerate)
public func shapeEnumerate(_ reference: ShapeReference?, _ options: UInt32, _ procedure: EnumerateProcedure?,
                           _ data: UnsafeMutableRawPointer?) -> Int32 {
    guard let procedure, let shape = table[reference]?.shape else { return parameterError }
    var status = procedure(1, reference, nil, data)
    guard status == noError else { return status }
    for rectangle in shape.rectangles(fromBottom: options & 1 != 0, fromRight: options & 2 != 0) {
        status = procedure(2, reference, components(rectangle), data)
        if status != noError { break }
    }
    let end = procedure(3, reference, nil, data)
    return status != noError ? status : end
}

// MARK: Changing shapes

@c(HIShapeSetEmpty)
public func shapeSetEmpty(_ reference: ShapeReference?) -> Int32 { change(reference) { _ in Shape() } }

@c(HIShapeSetWithShape)
public func shapeSet(_ reference: ShapeReference?, _ source: ShapeReference?) -> Int32 {
    let shape = table[source]?.shape.wholePixels
    return change(reference) { _ in shape }
}

@c(HIShapeIntersect)
public func shapeIntersect(_ first: ShapeReference?, _ second: ShapeReference?, _ result: ShapeReference?) -> Int32 {
    change(result) { _ in combine(first, second) { $0.intersection($1) } }
}

@c(HIShapeDifference)
public func shapeDifference(_ first: ShapeReference?, _ second: ShapeReference?, _ result: ShapeReference?) -> Int32 {
    change(result) { _ in combine(first, second) { $0.subtracting($1) } }
}

@c(HIShapeUnion)
public func shapeUnion(_ first: ShapeReference?, _ second: ShapeReference?, _ result: ShapeReference?) -> Int32 {
    change(result) { _ in combine(first, second) { $0.union($1) } }
}

@c(HIShapeXor)
public func shapeXor(_ first: ShapeReference?, _ second: ShapeReference?, _ result: ShapeReference?) -> Int32 {
    change(result) { _ in combine(first, second) { $0.symmetricDifference($1) } }
}

@c(HIShapeOffset)
public func shapeOffset(_ reference: ShapeReference?, _ dx: Component, _ dy: Component) -> Int32 {
    change(reference) { $0.offsetBy(dx: Double(dx), dy: Double(dy)) }
}

@c(HIShapeInset)
public func shapeInset(_ reference: ShapeReference?, _ dx: Component, _ dy: Component) -> Int32 {
    change(reference) { $0.insetBy(dx: Double(dx), dy: Double(dy)) }
}

@c(HIShapeUnionWithRect)
public func shapeUnion(_ reference: ShapeReference?, rectangle given: RectanglePointer?) -> Int32 {
    change(reference) { shape in given.map { shape.union(Shape(rectangle($0))) } }
}
#endif
