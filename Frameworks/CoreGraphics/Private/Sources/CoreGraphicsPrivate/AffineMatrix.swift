#if canImport(Darwin)
import Darwin
#elseif canImport(Glibc)
import Glibc
#endif

/// A two-dimensional affine transformation in row-vector order.
public struct AffineMatrix<Scalar: BinaryFloatingPoint & Sendable>: Equatable, Sendable {
    /// First row of the linear transformation.
    public var a: Scalar
    /// Second coefficient of the first row.
    public var b: Scalar
    /// First coefficient of the second row.
    public var c: Scalar
    /// Second coefficient of the second row.
    public var d: Scalar
    /// Horizontal displacement.
    public var tx: Scalar
    /// Vertical displacement.
    public var ty: Scalar

    /// Constructs a matrix from its six coefficients.
    public init(a: Scalar, b: Scalar, c: Scalar, d: Scalar, tx: Scalar, ty: Scalar) {
        self.a = a
        self.b = b
        self.c = c
        self.d = d
        self.tx = tx
        self.ty = ty
    }

    /// The transform that preserves its input.
    public static var identity: Self { Self(a: 1, b: 0, c: 0, d: 1, tx: 0, ty: 0) }

    /// Creates a translation.
    public static func translation(x: Scalar, y: Scalar) -> Self {
        Self(a: 1, b: 0, c: 0, d: 1, tx: x, ty: y)
    }

    /// Creates an axis-aligned scale.
    public static func scale(x: Scalar, y: Scalar) -> Self {
        Self(a: x, b: 0, c: 0, d: y, tx: 0, ty: 0)
    }

    /// Creates a rotation by an angle in radians.
    public static func rotation(_ angle: Scalar) -> Self {
        let cosine = Scalar(cos(Double(angle)))
        let sine = Scalar(sin(Double(angle)))
        return Self(a: cosine, b: sine, c: -sine, d: cosine, tx: 0, ty: 0)
    }

    /// Applies this matrix followed by another matrix.
    public func followed(by next: Self) -> Self {
        let aa = a * next.a + b * next.c
        let bb = a * next.b + b * next.d
        let cc = c * next.a + d * next.c
        let dd = c * next.b + d * next.d
        let xx = tx * next.a + ty * next.c + next.tx
        let yy = tx * next.b + ty * next.d + next.ty
        return Self(a: aa, b: bb, c: cc, d: dd, tx: xx, ty: yy)
    }

    /// Returns the inverse, or the original matrix when it is singular.
    public var inverse: Self {
        let determinant = a * d - b * c
        guard determinant != 0 else { return self }
        let aa = d / determinant
        let bb = -b / determinant
        let cc = -c / determinant
        let dd = a / determinant
        return Self(a: aa, b: bb, c: cc, d: dd,
                    tx: -(tx * aa + ty * cc), ty: -(tx * bb + ty * dd))
    }

    /// Transforms a location, including the translation.
    public func point(x: Scalar, y: Scalar) -> (x: Scalar, y: Scalar) {
        (a * x + c * y + tx, b * x + d * y + ty)
    }

    /// Transforms a displacement using the linear part of the matrix.
    public func vector(x: Scalar, y: Scalar) -> (x: Scalar, y: Scalar) {
        (a * x + c * y, b * x + d * y)
    }

    /// Returns the axis-aligned bounds of a transformed rectangle.
    public func bounds(x: Scalar, y: Scalar, width: Scalar, height: Scalar)
        -> (x: Scalar, y: Scalar, width: Scalar, height: Scalar) {
        guard !x.isInfinite, !y.isInfinite else { return (x, y, width, height) }
        let p0 = point(x: x, y: y)
        let p1 = point(x: x + width, y: y)
        let p2 = point(x: x, y: y + height)
        let p3 = point(x: x + width, y: y + height)
        let minX = min(p0.x, p1.x, p2.x, p3.x)
        let minY = min(p0.y, p1.y, p2.y, p3.y)
        let maxX = max(p0.x, p1.x, p2.x, p3.x)
        let maxY = max(p0.y, p1.y, p2.y, p3.y)
        return (minX, minY, maxX - minX, maxY - minY)
    }

    /// Decomposes the matrix in scale, shear, rotation and translation order.
    public var components: AffineComponents<Scalar> {
        let determinant = a * d - b * c
        var sx = Scalar(hypot(Double(a), Double(b)))
        if determinant < 0 || (sx == 0 && d < 0) { sx = -sx }
        let angle: Scalar
        if sx == 0 {
            angle = d < 0 ? -Scalar.pi : 0
        } else {
            angle = Scalar(atan2(Double(b / sx), Double(a / sx)))
        }
        let rotation = Self.rotation(-angle)
        let unrotated = followed(by: rotation)
        let sy = unrotated.d
        let shear = sy == 0 ? 0 : unrotated.c / sy
        return AffineComponents(scaleX: sx, scaleY: sy, shear: shear,
                                rotation: angle, translationX: tx, translationY: ty)
    }
}

/// The scale, shear, rotation and translation of an affine transform.
public struct AffineComponents<Scalar: BinaryFloatingPoint & Sendable>: Equatable, Sendable {
    /// Horizontal scale.
    public var scaleX: Scalar
    /// Vertical scale.
    public var scaleY: Scalar
    /// Amount of horizontal shear per unit of vertical displacement.
    public var shear: Scalar
    /// Signed rotation in radians.
    public var rotation: Scalar
    /// Horizontal translation.
    public var translationX: Scalar
    /// Vertical translation.
    public var translationY: Scalar

    /// Creates components in the order specified by the public CoreGraphics ABI.
    public init(scaleX: Scalar, scaleY: Scalar, shear: Scalar, rotation: Scalar,
                translationX: Scalar, translationY: Scalar) {
        self.scaleX = scaleX
        self.scaleY = scaleY
        self.shear = shear
        self.rotation = rotation
        self.translationX = translationX
        self.translationY = translationY
    }

    /// Recombines the components into a single affine transform.
    public var matrix: AffineMatrix<Scalar> {
        let scaleAndShear = AffineMatrix(a: scaleX, b: 0, c: scaleY * shear, d: scaleY, tx: 0, ty: 0)
        return scaleAndShear.followed(by: .rotation(rotation))
            .followed(by: .translation(x: translationX, y: translationY))
    }
}
