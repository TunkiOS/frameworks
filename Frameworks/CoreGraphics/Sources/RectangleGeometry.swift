import CoreGraphicsPrivate
import Foundation

private extension RectangleGeometry where Scalar == Double {
    init(_ value: CGRect) {
        self.init(x: value.origin.x, y: value.origin.y, width: value.size.width, height: value.size.height)
    }
    var rect: CGRect { CGRect(origin: CGPoint(x: x, y: y), size: CGSize(width: width, height: height)) }
}

/// Returns the minx coordinate.
@c(CGRectGetMinX)
public func rectMinX(_ r: CGRect) -> Double { RectangleGeometry(r).minX }

/// Returns the miny coordinate.
@c(CGRectGetMinY)
public func rectMinY(_ r: CGRect) -> Double { RectangleGeometry(r).minY }

/// Returns the maxx coordinate.
@c(CGRectGetMaxX)
public func rectMaxX(_ r: CGRect) -> Double { RectangleGeometry(r).maxX }

/// Returns the maxy coordinate.
@c(CGRectGetMaxY)
public func rectMaxY(_ r: CGRect) -> Double { RectangleGeometry(r).maxY }

/// Returns the midx coordinate.
@c(CGRectGetMidX)
public func rectMidX(_ r: CGRect) -> Double { RectangleGeometry(r).minX + abs(r.size.width) / 2 }

/// Returns the midy coordinate.
@c(CGRectGetMidY)
public func rectMidY(_ r: CGRect) -> Double { RectangleGeometry(r).minY + abs(r.size.height) / 2 }

/// Returns the nonnegative width.
@c(CGRectGetWidth)
public func rectWidth(_ r: CGRect) -> Double { abs(r.size.width) }

/// Returns the nonnegative height.
@c(CGRectGetHeight)
public func rectHeight(_ r: CGRect) -> Double { abs(r.size.height) }

/// Implements the rectangle standardize operation.
@c(CGRectStandardize)
public func rectStandardize(_ r: CGRect) -> CGRect { RectangleGeometry(r).standardized.rect }

/// Implements the rectangle integral operation.
@c(CGRectIntegral)
public func rectIntegral(_ r: CGRect) -> CGRect { RectangleGeometry(r).integral.rect }

/// Implements the rectangle isempty operation.
@c(CGRectIsEmpty)
public func rectIsEmpty(_ r: CGRect) -> Bool { RectangleGeometry(r).isEmpty }

/// Implements the rectangle isnull operation.
@c(CGRectIsNull)
public func rectIsNull(_ r: CGRect) -> Bool { RectangleGeometry(r).isNull }

/// Implements the rectangle isinfinite operation.
@c(CGRectIsInfinite)
public func rectIsInfinite(_ r: CGRect) -> Bool { RectangleGeometry(r).isInfinite }

/// Evaluates the rectangle equaltorect operation.
@c(CGRectEqualToRect)
public func rectEqualToRect(_ a: CGRect, _ b: CGRect) -> Bool { RectangleGeometry(a).equals(RectangleGeometry(b)) }

/// Evaluates the rectangle union operation.
@c(CGRectUnion)
public func rectUnion(_ a: CGRect, _ b: CGRect) -> CGRect { RectangleGeometry(a).union(RectangleGeometry(b)).rect }

/// Evaluates the rectangle intersection operation.
@c(CGRectIntersection)
public func rectIntersection(_ a: CGRect, _ b: CGRect) -> CGRect { RectangleGeometry(a).intersection(RectangleGeometry(b)).rect }

/// Evaluates the rectangle containsrect operation.
@c(CGRectContainsRect)
public func rectContainsRect(_ a: CGRect, _ b: CGRect) -> Bool { RectangleGeometry(a).contains(RectangleGeometry(b)) }

/// Evaluates the rectangle intersectsrect operation.
@c(CGRectIntersectsRect)
public func rectIntersectsRect(_ a: CGRect, _ b: CGRect) -> Bool { RectangleGeometry(a).intersects(RectangleGeometry(b)) }

/// Insets a rectangle.
@c(CGRectInset)
public func rectInset(_ r: CGRect, _ dx: Double, _ dy: Double) -> CGRect { RectangleGeometry(r).inset(dx: dx, dy: dy).rect }

/// Offsets a rectangle.
@c(CGRectOffset)
public func rectOffset(_ r: CGRect, _ dx: Double, _ dy: Double) -> CGRect { RectangleGeometry(r).offset(dx: dx, dy: dy).rect }

/// Compares two point coordinates.
@c(CGPointEqualToPoint)
public func equalPoint(_ a: CGPoint, _ b: CGPoint) -> Bool { a.x == b.x && a.y == b.y }

/// Compares two sizes.
@c(CGSizeEqualToSize)
public func equalSize(_ a: CGSize, _ b: CGSize) -> Bool { a.width == b.width && a.height == b.height }

/// Tests a point against the rectangle.
@c(CGRectContainsPoint)
public func rectContainsPoint(_ value: CGRect, _ point: CGPoint) -> Bool {
    RectangleGeometry(value).contains(x: point.x, y: point.y)
}

/// Divides a rectangle into a slice and remainder.
@c(CGRectDivide)
public func rectDivide(_ value: CGRect, _ slice: UnsafeMutablePointer<CGRect>?,
                       _ remainder: UnsafeMutablePointer<CGRect>?, _ amount: Double, _ edge: UInt32) {
    let result = RectangleGeometry(value).divided(amount: amount, edge: edge)
    slice?.pointee = result.slice.rect
    remainder?.pointee = result.remainder.rect
}

private func dictionary(_ values: [String: Double]) -> UnsafeRawPointer {
    UnsafeRawPointer(Unmanaged.passRetained(values as NSDictionary).toOpaque())
}

private func number(_ key: String, in dictionary: UnsafeRawPointer?) -> Double? {
    guard let dictionary else { return nil }
    let values = Unmanaged<NSDictionary>.fromOpaque(dictionary).takeUnretainedValue()
    return (values[key] as? NSNumber)?.doubleValue
}

/// Creates a dictionary containing the point coordinates.
@c(CGPointCreateDictionaryRepresentation)
public func pointDictionary(_ value: CGPoint) -> UnsafeRawPointer { dictionary(["X": value.x, "Y": value.y]) }

/// Creates a dictionary containing the size dimensions.
@c(CGSizeCreateDictionaryRepresentation)
public func sizeDictionary(_ value: CGSize) -> UnsafeRawPointer { dictionary(["Width": value.width, "Height": value.height]) }

/// Creates a dictionary containing all rectangle coordinates.
@c(CGRectCreateDictionaryRepresentation)
public func rectDictionary(_ value: CGRect) -> UnsafeRawPointer {
    dictionary(["X": value.origin.x, "Y": value.origin.y, "Width": value.size.width, "Height": value.size.height])
}

/// Reads point coordinates, preserving prior fields if the dictionary is incomplete.
@c(CGPointMakeWithDictionaryRepresentation)
public func pointFromDictionary(_ value: UnsafeRawPointer?, _ point: UnsafeMutablePointer<CGPoint>?) -> Bool {
    guard let point, let x = number("X", in: value) else { return false }
    point.pointee.x = x
    guard let y = number("Y", in: value) else { return false }
    point.pointee.y = y
    return true
}

/// Reads size components.
@c(CGSizeMakeWithDictionaryRepresentation)
public func sizeFromDictionary(_ value: UnsafeRawPointer?, _ size: UnsafeMutablePointer<CGSize>?) -> Bool {
    guard let size, let width = number("Width", in: value) else { return false }
    size.pointee.width = width
    guard let height = number("Height", in: value) else { return false }
    size.pointee.height = height
    return true
}

/// Reads rectangle components.
@c(CGRectMakeWithDictionaryRepresentation)
public func rectFromDictionary(_ value: UnsafeRawPointer?, _ rect: UnsafeMutablePointer<CGRect>?) -> Bool {
    guard let rect else { return false }
    return withUnsafeMutablePointer(to: &rect.pointee.origin) { pointFromDictionary(value, $0) }
        && withUnsafeMutablePointer(to: &rect.pointee.size) { sizeFromDictionary(value, $0) }
}
