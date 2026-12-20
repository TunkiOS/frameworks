import CoreGraphicsPrivate

private typealias Matrix = AffineMatrix<Double>

private func matrix(_ value: CGAffineTransform) -> Matrix {
    Matrix(a: Double(value.a), b: Double(value.b), c: Double(value.c), d: Double(value.d),
           tx: Double(value.tx), ty: Double(value.ty))
}

private func transform(_ value: Matrix) -> CGAffineTransform {
    CGAffineTransform(a: value.a, b: value.b, c: value.c, d: value.d, tx: value.tx, ty: value.ty)
}

/// Constructs a transform from six coefficients.
@c(CGAffineTransformMake)
public func affineMake(_ a: Double, _ b: Double, _ c: Double, _ d: Double, _ tx: Double, _ ty: Double) -> CGAffineTransform {
    transform(Matrix(a: a, b: b, c: c, d: d, tx: tx, ty: ty))
}

/// Constructs a translation.
@c(CGAffineTransformMakeTranslation)
public func affineMakeTranslation(_ tx: Double, _ ty: Double) -> CGAffineTransform {
    transform(.translation(x: tx, y: ty))
}

/// Constructs a scale.
@c(CGAffineTransformMakeScale)
public func affineMakeScale(_ sx: Double, _ sy: Double) -> CGAffineTransform {
    transform(.scale(x: sx, y: sy))
}

/// Constructs a rotation.
@c(CGAffineTransformMakeRotation)
public func affineMakeRotation(_ angle: Double) -> CGAffineTransform {
    transform(.rotation(angle))
}

/// Tests whether all coefficients form the identity.
@c(CGAffineTransformIsIdentity)
public func affineIsIdentity(_ t: CGAffineTransform) -> Bool { matrix(t) == .identity }

/// Prepends a translation.
@c(CGAffineTransformTranslate)
public func affineTranslate(_ t: CGAffineTransform, _ tx: Double, _ ty: Double) -> CGAffineTransform {
    transform(Matrix.translation(x: tx, y: ty).followed(by: matrix(t)))
}

/// Prepends a scale.
@c(CGAffineTransformScale)
public func affineScale(_ t: CGAffineTransform, _ sx: Double, _ sy: Double) -> CGAffineTransform {
    transform(Matrix.scale(x: sx, y: sy).followed(by: matrix(t)))
}

/// Prepends a rotation.
@c(CGAffineTransformRotate)
public func affineRotate(_ t: CGAffineTransform, _ angle: Double) -> CGAffineTransform {
    transform(Matrix.rotation(angle).followed(by: matrix(t)))
}

/// Computes the inverse.
@c(CGAffineTransformInvert)
public func affineInvert(_ t: CGAffineTransform) -> CGAffineTransform { transform(matrix(t).inverse) }

/// Applies the first transform followed by the second.
@c(CGAffineTransformConcat)
public func affineConcat(_ t1: CGAffineTransform, _ t2: CGAffineTransform) -> CGAffineTransform {
    transform(matrix(t1).followed(by: matrix(t2)))
}

/// Compares all coefficients.
@c(CGAffineTransformEqualToTransform)
public func affineEqual(_ t1: CGAffineTransform, _ t2: CGAffineTransform) -> Bool { matrix(t1) == matrix(t2) }

/// Applies the transform to a location.
@c(CGPointApplyAffineTransform)
public func affinePoint(_ point: CGPoint, _ t: CGAffineTransform) -> CGPoint {
    let result = matrix(t).point(x: Double(point.x), y: Double(point.y))
    return CGPoint(x: result.x, y: result.y)
}

/// Applies the linear part of the transform to a size.
@c(CGSizeApplyAffineTransform)
public func affineSize(_ size: CGSize, _ t: CGAffineTransform) -> CGSize {
    let result = matrix(t).vector(x: Double(size.width), y: Double(size.height))
    return CGSize(width: result.x, height: result.y)
}

/// Computes the bounds of a transformed rectangle.
@c(CGRectApplyAffineTransform)
public func affineRect(_ rect: CGRect, _ t: CGAffineTransform) -> CGRect {
    let result = matrix(t).bounds(x: Double(rect.origin.x), y: Double(rect.origin.y),
                                  width: Double(rect.size.width), height: Double(rect.size.height))
    return CGRect(origin: CGPoint(x: result.x, y: result.y), size: CGSize(width: result.width, height: result.height))
}

/// Decomposes a matrix into scale, shear, rotation and translation.
@c(CGAffineTransformDecompose)
public func affineDecompose(_ t: CGAffineTransform) -> CGAffineTransformComponents {
    let parts = matrix(t).components
    return CGAffineTransformComponents(scale: CGSize(width: parts.scaleX, height: parts.scaleY),
                                       horizontalShear: parts.shear, rotation: parts.rotation,
                                       translation: CGVector(dx: parts.translationX, dy: parts.translationY))
}

/// Recombines affine components.
@c(CGAffineTransformMakeWithComponents)
public func affineCompose(_ parts: CGAffineTransformComponents) -> CGAffineTransform {
    transform(AffineComponents(scaleX: Double(parts.scale.width), scaleY: Double(parts.scale.height),
                               shear: Double(parts.horizontalShear), rotation: Double(parts.rotation),
                               translationX: Double(parts.translation.dx), translationY: Double(parts.translation.dy)).matrix)
}
