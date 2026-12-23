#if !canImport(CoreGraphics)
import Foundation

/// The affine transform of Core Graphics, for systems without it: a point (x, y) becomes (ax + cy + tx, bx + dy + ty).
public struct CGAffineTransform: Equatable, Sendable {
    /// The six numbers of the matrix.
    public var a, b, c, d, tx, ty: CGFloat

    /// Makes a transform from its numbers.
    public init(a: CGFloat, b: CGFloat, c: CGFloat, d: CGFloat, tx: CGFloat, ty: CGFloat) {
        (self.a, self.b, self.c, self.d, self.tx, self.ty) = (a, b, c, d, tx, ty)
    }

    /// Makes a transform that moves points.
    public init(translationX x: CGFloat, y: CGFloat) { self.init(a: 1, b: 0, c: 0, d: 1, tx: x, ty: y) }
    /// Makes a transform that scales points about the origin.
    public init(scaleX x: CGFloat, y: CGFloat) { self.init(a: x, b: 0, c: 0, d: y, tx: 0, ty: 0) }

    /// The transform that changes nothing.
    public static let identity = CGAffineTransform(a: 1, b: 0, c: 0, d: 1, tx: 0, ty: 0)
    /// Whether the transform changes nothing.
    public var isIdentity: Bool { self == .identity }

    /// The transform that undoes this one; the transform itself when there is none.
    public func inverted() -> CGAffineTransform {
        let determinant = a * d - b * c
        guard determinant != 0 else { return self }
        return CGAffineTransform(a: d / determinant, b: -b / determinant, c: -c / determinant, d: a / determinant,
                                 tx: (c * ty - d * tx) / determinant, ty: (b * tx - a * ty) / determinant)
    }
}

extension CGRect {
    /// The bounding box of the rectangle's corners after a transform.
    public func applying(_ t: CGAffineTransform) -> CGRect {
        let xs = [minX, maxX, minX, maxX], ys = [minY, minY, maxY, maxY]
        let points = zip(xs, ys).map { (x, y) in (t.a * x + t.c * y + t.tx, t.b * x + t.d * y + t.ty) }
        let (left, right) = (points.map(\.0).min()!, points.map(\.0).max()!)
        let (bottom, top) = (points.map(\.1).min()!, points.map(\.1).max()!)
        return CGRect(x: left, y: bottom, width: right - left, height: top - bottom)
    }
}
#endif
