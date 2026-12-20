#pragma once
#include <CoreGraphics/CGGeometry.h>

/// Four linear coefficients followed by horizontal and vertical translation.
typedef struct CGAffineTransform { CGFloat a, b, c, d, tx, ty; } CGAffineTransform;
/// Decomposition into scale, shear, rotation and translation.
typedef struct CGAffineTransformComponents {
    CGSize scale;
    CGFloat horizontalShear;
    CGFloat rotation;
    CGVector translation;
} CGAffineTransformComponents;

/// The transformation that leaves points unchanged.
extern const CGAffineTransform CGAffineTransformIdentity;
/// Constructs a transform from all six coefficients.
extern CGAffineTransform CGAffineTransformMake(CGFloat a, CGFloat b, CGFloat c, CGFloat d, CGFloat tx, CGFloat ty);
/// Constructs a displacement.
extern CGAffineTransform CGAffineTransformMakeTranslation(CGFloat tx, CGFloat ty);
/// Constructs a scale.
extern CGAffineTransform CGAffineTransformMakeScale(CGFloat sx, CGFloat sy);
/// Constructs a rotation in radians.
extern CGAffineTransform CGAffineTransformMakeRotation(CGFloat angle);
/// Tests for an identity transform.
extern bool CGAffineTransformIsIdentity(CGAffineTransform t);
/// Prepends a displacement to the transform.
extern CGAffineTransform CGAffineTransformTranslate(CGAffineTransform t, CGFloat tx, CGFloat ty);
/// Prepends a scale to the transform.
extern CGAffineTransform CGAffineTransformScale(CGAffineTransform t, CGFloat sx, CGFloat sy);
/// Prepends a rotation to the transform.
extern CGAffineTransform CGAffineTransformRotate(CGAffineTransform t, CGFloat angle);
/// Computes the inverse of a transform.
extern CGAffineTransform CGAffineTransformInvert(CGAffineTransform t);
/// Concatenates the two transforms in application order.
extern CGAffineTransform CGAffineTransformConcat(CGAffineTransform t1, CGAffineTransform t2);
/// Compares the coefficients of the two transforms.
extern bool CGAffineTransformEqualToTransform(CGAffineTransform t1, CGAffineTransform t2);
/// Applies a transform to a point.
extern CGPoint CGPointApplyAffineTransform(CGPoint point, CGAffineTransform t);
/// Applies the linear part of a transform to a size.
extern CGSize CGSizeApplyAffineTransform(CGSize size, CGAffineTransform t);
/// Computes the bounding rectangle after applying a transform.
extern CGRect CGRectApplyAffineTransform(CGRect rect, CGAffineTransform t);
/// Decomposes a transform into its constituent operations.
extern CGAffineTransformComponents CGAffineTransformDecompose(CGAffineTransform transform)
    __attribute__((availability(macos, introduced=13.0))) __attribute__((availability(ios, introduced=16.0)));
/// Reconstructs a matrix from its components.
extern CGAffineTransform CGAffineTransformMakeWithComponents(CGAffineTransformComponents components)
    __attribute__((availability(macos, introduced=13.0))) __attribute__((availability(ios, introduced=16.0)));
