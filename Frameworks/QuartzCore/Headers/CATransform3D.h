#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>

NS_ASSUME_NONNULL_BEGIN

/// A 4x4 matrix that moves points in three dimensions. A point is a row
/// vector multiplied on the left, so the translation lives in the fourth
/// row (m41, m42, m43) and perspective in the fourth column.
typedef struct CATransform3D {
    CGFloat m11, m12, m13, m14;
    CGFloat m21, m22, m23, m24;
    CGFloat m31, m32, m33, m34;
    CGFloat m41, m42, m43, m44;
} CATransform3D;

/// The transform that leaves every point where it is.
static const CATransform3D CATransform3DIdentity = {
    1, 0, 0, 0,
    0, 1, 0, 0,
    0, 0, 1, 0,
    0, 0, 0, 1
};

CF_EXTERN_C_BEGIN

/// Whether the transform is exactly the identity.
CG_EXTERN bool CATransform3DIsIdentity(CATransform3D t);
/// Whether every element of the two transforms is equal.
CG_EXTERN bool CATransform3DEqualToTransform(CATransform3D a, CATransform3D b);

/// A transform that moves by the given distances.
CG_EXTERN CATransform3D CATransform3DMakeTranslation(CGFloat tx, CGFloat ty, CGFloat tz);
/// A transform that scales by the given factors along each axis.
CG_EXTERN CATransform3D CATransform3DMakeScale(CGFloat sx, CGFloat sy, CGFloat sz);
/// A transform that turns by an angle in radians about the axis (x, y, z);
/// the identity if the axis has no length.
CG_EXTERN CATransform3D CATransform3DMakeRotation(CGFloat angle, CGFloat x, CGFloat y, CGFloat z);

/// The transform followed by a translation: the translation is applied first.
CG_EXTERN CATransform3D CATransform3DTranslate(CATransform3D t, CGFloat tx, CGFloat ty, CGFloat tz);
/// The transform with a scale applied before it.
CG_EXTERN CATransform3D CATransform3DScale(CATransform3D t, CGFloat sx, CGFloat sy, CGFloat sz);
/// The transform with a rotation applied before it.
CG_EXTERN CATransform3D CATransform3DRotate(CATransform3D t, CGFloat angle, CGFloat x, CGFloat y, CGFloat z);

/// The product a x b: a point goes through a, then through b.
CG_EXTERN CATransform3D CATransform3DConcat(CATransform3D a, CATransform3D b);
/// The inverse of the transform; the transform itself when it has none.
CG_EXTERN CATransform3D CATransform3DInvert(CATransform3D t);

/// The 3D form of a two-dimensional transform.
CG_EXTERN CATransform3D CATransform3DMakeAffineTransform(CGAffineTransform m);
/// Whether the transform acts on the plane alone: no depth, no perspective.
CG_EXTERN bool CATransform3DIsAffine(CATransform3D t);
/// The planar part of the transform (m11, m12, m21, m22, m41, m42).
CG_EXTERN CGAffineTransform CATransform3DGetAffineTransform(CATransform3D t);

CF_EXTERN_C_END

NS_ASSUME_NONNULL_END
