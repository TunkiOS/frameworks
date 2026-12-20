import CoreGraphics
import QuartzCorePrivate

// The matrix functions behind CATransform3D.h. Points are row vectors, so
// transforms combine left to right: a point goes through the first factor
// of a product before the second.

extension CATransform3D {
    /// The sixteen elements as doubles, row by row.
    var doubles: [Double] { elements.map { Double($0) } }

    init(doubles e: [Double]) { self.init(elements: e.map { CGFloat($0) }) }

    /// The sixteen elements, row by row.
    var elements: [CGFloat] {
        [m11, m12, m13, m14, m21, m22, m23, m24, m31, m32, m33, m34, m41, m42, m43, m44]
    }

    init(elements e: [CGFloat]) {
        self.init(m11: e[0], m12: e[1], m13: e[2], m14: e[3], m21: e[4], m22: e[5], m23: e[6], m24: e[7],
                  m31: e[8], m32: e[9], m33: e[10], m34: e[11], m41: e[12], m42: e[13], m43: e[14], m44: e[15])
    }

    static let unit = CATransform3D(elements: [1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1])
}

/// Whether every element is that of the identity.
@c @implementation
public func CATransform3DIsIdentity(_ t: CATransform3D) -> Bool { t.elements == CATransform3D.unit.elements }

/// Whether all sixteen elements match.
@c @implementation
public func CATransform3DEqualToTransform(_ a: CATransform3D, _ b: CATransform3D) -> Bool { a.elements == b.elements }

/// A transform that moves points by the given distances.
@c @implementation
public func CATransform3DMakeTranslation(_ tx: CGFloat, _ ty: CGFloat, _ tz: CGFloat) -> CATransform3D {
    var t = CATransform3D.unit
    t.m41 = tx
    t.m42 = ty
    t.m43 = tz
    return t
}

/// A transform that scales each axis by its factor.
@c @implementation
public func CATransform3DMakeScale(_ sx: CGFloat, _ sy: CGFloat, _ sz: CGFloat) -> CATransform3D {
    var t = CATransform3D.unit
    t.m11 = sx
    t.m22 = sy
    t.m33 = sz
    return t
}

/// A transform that turns points by the angle about the normalised axis; the identity for an axis of no length.
@c @implementation
public func CATransform3DMakeRotation(_ angle: CGFloat, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CATransform3D {
    let length = (x * x + y * y + z * z).squareRoot()
    guard length > 0 else { return .unit }
    let (ax, ay, az) = (x / length, y / length, z / length)
    let c = cos(angle), s = sin(angle), k = 1 - c
    return CATransform3D(elements: [
        k * ax * ax + c, k * ax * ay + az * s, k * ax * az - ay * s, 0,
        k * ax * ay - az * s, k * ay * ay + c, k * ay * az + ax * s, 0,
        k * ax * az + ay * s, k * ay * az - ax * s, k * az * az + c, 0,
        0, 0, 0, 1,
    ])
}

/// The matrix product a times b: a point goes through a first.
@c @implementation
public func CATransform3DConcat(_ a: CATransform3D, _ b: CATransform3D) -> CATransform3D {
    let (p, q) = (a.elements, b.elements)
    var product = [CGFloat](repeating: 0, count: 16)
    for row in 0..<4 {
        for column in 0..<4 {
            var sum: CGFloat = 0
            for k in 0..<4 { sum += p[row * 4 + k] * q[k * 4 + column] }
            product[row * 4 + column] = sum
        }
    }
    return CATransform3D(elements: product)
}

/// The transform with a translation applied before it.
@c @implementation
public func CATransform3DTranslate(_ t: CATransform3D, _ tx: CGFloat, _ ty: CGFloat, _ tz: CGFloat) -> CATransform3D {
    CATransform3DConcat(CATransform3DMakeTranslation(tx, ty, tz), t)
}

/// The transform with a scale applied before it.
@c @implementation
public func CATransform3DScale(_ t: CATransform3D, _ sx: CGFloat, _ sy: CGFloat, _ sz: CGFloat) -> CATransform3D {
    CATransform3DConcat(CATransform3DMakeScale(sx, sy, sz), t)
}

/// The transform with a rotation applied before it.
@c @implementation
public func CATransform3DRotate(_ t: CATransform3D, _ angle: CGFloat, _ x: CGFloat, _ y: CGFloat, _ z: CGFloat) -> CATransform3D {
    CATransform3DConcat(CATransform3DMakeRotation(angle, x, y, z), t)
}

/// The inverse; the transform itself when it is singular.
@c @implementation
public func CATransform3DInvert(_ t: CATransform3D) -> CATransform3D {
    // Gauss-Jordan elimination with partial pivoting, on the matrix beside
    // the identity; a column with no usable pivot means there is no inverse.
    var m = t.elements
    var inverse = CATransform3D.unit.elements
    for column in 0..<4 {
        var pivot = column
        for row in (column + 1)..<4 where abs(m[row * 4 + column]) > abs(m[pivot * 4 + column]) { pivot = row }
        guard abs(m[pivot * 4 + column]) > 1e-12 else { return t }
        if pivot != column {
            for k in 0..<4 {
                m.swapAt(column * 4 + k, pivot * 4 + k)
                inverse.swapAt(column * 4 + k, pivot * 4 + k)
            }
        }
        let divisor = m[column * 4 + column]
        for k in 0..<4 {
            m[column * 4 + k] /= divisor
            inverse[column * 4 + k] /= divisor
        }
        for row in 0..<4 where row != column {
            let factor = m[row * 4 + column]
            guard factor != 0 else { continue }
            for k in 0..<4 {
                m[row * 4 + k] -= factor * m[column * 4 + k]
                inverse[row * 4 + k] -= factor * inverse[column * 4 + k]
            }
        }
    }
    return CATransform3D(elements: inverse)
}

/// The 3D form of a planar transform.
@c @implementation
public func CATransform3DMakeAffineTransform(_ m: CGAffineTransform) -> CATransform3D {
    CATransform3D(m11: m.a, m12: m.b, m13: 0, m14: 0, m21: m.c, m22: m.d, m23: 0, m24: 0,
                  m31: 0, m32: 0, m33: 1, m34: 0, m41: m.tx, m42: m.ty, m43: 0, m44: 1)
}

/// Whether the transform has no depth or perspective part.
@c @implementation
public func CATransform3DIsAffine(_ t: CATransform3D) -> Bool {
    t.m13 == 0 && t.m14 == 0 && t.m23 == 0 && t.m24 == 0 && t.m31 == 0 && t.m32 == 0
        && t.m33 == 1 && t.m34 == 0 && t.m43 == 0 && t.m44 == 1
}

/// The planar part: m11, m12, m21, m22, m41 and m42.
@c @implementation
public func CATransform3DGetAffineTransform(_ t: CATransform3D) -> CGAffineTransform {
    CGAffineTransform(a: t.m11, b: t.m12, c: t.m21, d: t.m22, tx: t.m41, ty: t.m42)
}
