#if os(macOS) || targetEnvironment(macCatalyst)
import FoundationPrivate

private extension GeometryRect where Scalar == Double {
    init(_ value: NSRect) {
        self.init(x: value.origin.x, y: value.origin.y,
                  width: value.size.width, height: value.size.height)
    }

    var rect: NSRect { NSRect(origin: NSPoint(x: x, y: y), size: NSSize(width: width, height: height)) }
}

/// Compares two point coordinates.
@c(NSEqualPoints)
public func equalPoints(_ a: NSPoint, _ b: NSPoint) -> Bool { a.x == b.x && a.y == b.y }

/// Compares two size dimensions.
@c(NSEqualSizes)
public func equalSizes(_ a: NSSize, _ b: NSSize) -> Bool { a.width == b.width && a.height == b.height }

/// Compares two rectangles.
@c(NSEqualRects)
public func equalRects(_ a: NSRect, _ b: NSRect) -> Bool { GeometryRect(a) == GeometryRect(b) }

/// Compares the four edge offsets.
@c(NSEdgeInsetsEqual)
public func equalEdgeInsets(_ a: NSEdgeInsets, _ b: NSEdgeInsets) -> Bool {
    a.top == b.top && a.left == b.left && a.bottom == b.bottom && a.right == b.right
}

/// Tests whether the rectangle has area.
@c(NSIsEmptyRect)
public func isEmptyRect(_ value: NSRect) -> Bool { GeometryRect(value).isEmpty }

/// Insets a rectangle.
@c(NSInsetRect)
public func insetRect(_ value: NSRect, _ dx: Double, _ dy: Double) -> NSRect {
    GeometryRect(value).inset(dx: dx, dy: dy).rect
}

/// Aligns a rectangle to outward integral edges.
@c(NSIntegralRect)
public func integralRect(_ value: NSRect) -> NSRect { GeometryRect(value).integral.rect }

/// Aligns a rectangle according to the provided options.
@c(NSIntegralRectWithOptions)
public func integralRectWithOptions(_ value: NSRect, _ options: UInt64) -> NSRect {
    GeometryRect(value).integral(options: options).rect
}

/// Translates a rectangle.
@c(NSOffsetRect)
public func offsetRect(_ value: NSRect, _ dx: Double, _ dy: Double) -> NSRect {
    GeometryRect(value).offset(dx: dx, dy: dy).rect
}

/// Returns the smallest rectangle enclosing the inputs.
@c(NSUnionRect)
public func unionRect(_ a: NSRect, _ b: NSRect) -> NSRect {
    GeometryRect(a).union(GeometryRect(b)).rect
}

/// Returns the overlap of two rectangles.
@c(NSIntersectionRect)
public func intersectionRect(_ a: NSRect, _ b: NSRect) -> NSRect {
    GeometryRect(a).intersection(GeometryRect(b)).rect
}

/// Divides a rectangle at the specified distance from an edge.
@c(NSDivideRect)
public func divideRect(_ value: NSRect, _ slice: UnsafeMutablePointer<NSRect>?,
                       _ remainder: UnsafeMutablePointer<NSRect>?, _ amount: Double, _ edge: UInt) {
    let result = GeometryRect(value).divided(amount: amount, edge: edge)
    slice?.pointee = result.slice.rect
    remainder?.pointee = result.remainder.rect
}

/// Tests point membership.
@c(NSPointInRect)
public func pointInRect(_ point: NSPoint, _ value: NSRect) -> Bool {
    GeometryRect(value).contains(x: point.x, y: point.y)
}

/// Tests point membership in the selected view orientation.
@c(NSMouseInRect)
public func mouseInRect(_ point: NSPoint, _ value: NSRect, _ flipped: Bool) -> Bool {
    GeometryRect(value).contains(x: point.x, y: point.y, flipped: flipped)
}

/// Tests containment of a rectangle.
@c(NSContainsRect)
public func containsRect(_ a: NSRect, _ b: NSRect) -> Bool { GeometryRect(a).contains(GeometryRect(b)) }

/// Tests for a nonempty intersection.
@c(NSIntersectsRect)
public func intersectsRect(_ a: NSRect, _ b: NSRect) -> Bool {
    !GeometryRect(a).intersection(GeometryRect(b)).isEmpty
}

/// Formats a point.
@c(NSStringFromPoint)
public func stringFromPoint(_ value: NSPoint) -> UnsafeMutableRawPointer? {
    makeNSString("{\(GeometryText.number(value.x)), \(GeometryText.number(value.y))}")
}

/// Formats a size.
@c(NSStringFromSize)
public func stringFromSize(_ value: NSSize) -> UnsafeMutableRawPointer? {
    makeNSString("{\(GeometryText.number(value.width)), \(GeometryText.number(value.height))}")
}

/// Formats a rectangle.
@c(NSStringFromRect)
public func stringFromRect(_ value: NSRect) -> UnsafeMutableRawPointer? {
    let x = GeometryText.number(value.origin.x), y = GeometryText.number(value.origin.y)
    let width = GeometryText.number(value.size.width), height = GeometryText.number(value.size.height)
    return makeNSString("{{\(x), \(y)}, {\(width), \(height)}}")
}

/// Reads a point from a string.
@c(NSPointFromString)
public func pointFromString(_ text: UnsafeMutableRawPointer?) -> NSPoint {
    let values = GeometryText.numbers(readNSString(text), count: 2)
    return NSPoint(x: values[0], y: values[1])
}

/// Reads a size from a string.
@c(NSSizeFromString)
public func sizeFromString(_ text: UnsafeMutableRawPointer?) -> NSSize {
    let values = GeometryText.numbers(readNSString(text), count: 2)
    return NSSize(width: values[0], height: values[1])
}

/// Reads a rectangle from a string.
@c(NSRectFromString)
public func rectFromString(_ text: UnsafeMutableRawPointer?) -> NSRect {
    let values = GeometryText.numbers(readNSString(text), count: 4)
    return NSRect(origin: NSPoint(x: values[0], y: values[1]), size: NSSize(width: values[2], height: values[3]))
}
#endif
