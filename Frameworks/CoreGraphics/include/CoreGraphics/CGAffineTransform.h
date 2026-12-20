#pragma once
#include <CoreGraphics/CGGeometry.h>

/// The transformation that leaves points unchanged.
extern const CGAffineTransform CGAffineTransformIdentity API_AVAILABLE(macos(10.0), ios(2.0));
/// Constructs a transform from all six coefficients.
extern CGAffineTransform CGAffineTransformMake(CGFloat a, CGFloat b, CGFloat c, CGFloat d, CGFloat tx, CGFloat ty) API_AVAILABLE(macos(10.0), ios(2.0));
/// Constructs a displacement.
extern CGAffineTransform CGAffineTransformMakeTranslation(CGFloat tx, CGFloat ty) API_AVAILABLE(macos(10.0), ios(2.0));
/// Constructs a scale.
extern CGAffineTransform CGAffineTransformMakeScale(CGFloat sx, CGFloat sy) API_AVAILABLE(macos(10.0), ios(2.0));
/// Constructs a rotation in radians.
extern CGAffineTransform CGAffineTransformMakeRotation(CGFloat angle) API_AVAILABLE(macos(10.0), ios(2.0));
/// Tests for an identity transform.
extern bool CGAffineTransformIsIdentity(CGAffineTransform t) API_AVAILABLE(macos(10.4), ios(2.0));
/// Prepends a displacement to the transform.
extern CGAffineTransform CGAffineTransformTranslate(CGAffineTransform t, CGFloat tx, CGFloat ty) API_AVAILABLE(macos(10.0), ios(2.0));
/// Prepends a scale to the transform.
extern CGAffineTransform CGAffineTransformScale(CGAffineTransform t, CGFloat sx, CGFloat sy) API_AVAILABLE(macos(10.0), ios(2.0));
/// Prepends a rotation to the transform.
extern CGAffineTransform CGAffineTransformRotate(CGAffineTransform t, CGFloat angle) API_AVAILABLE(macos(10.0), ios(2.0));
/// Computes the inverse of a transform.
extern CGAffineTransform CGAffineTransformInvert(CGAffineTransform t) API_AVAILABLE(macos(10.0), ios(2.0));
/// Concatenates the two transforms in application order.
extern CGAffineTransform CGAffineTransformConcat(CGAffineTransform t1, CGAffineTransform t2) API_AVAILABLE(macos(10.0), ios(2.0));
/// Compares the coefficients of the two transforms.
extern bool CGAffineTransformEqualToTransform(CGAffineTransform t1, CGAffineTransform t2) API_AVAILABLE(macos(10.4), ios(2.0));
/// Applies a transform to a point.
extern CGPoint CGPointApplyAffineTransform(CGPoint point, CGAffineTransform t) API_AVAILABLE(macos(10.0), ios(2.0));
/// Applies the linear part of a transform to a size.
extern CGSize CGSizeApplyAffineTransform(CGSize size, CGAffineTransform t) API_AVAILABLE(macos(10.0), ios(2.0));
/// Computes the bounding rectangle after applying a transform.
extern CGRect CGRectApplyAffineTransform(CGRect rect, CGAffineTransform t) API_AVAILABLE(macos(10.4), ios(2.0));
/// Decomposes a transform into its constituent operations.
extern CGAffineTransformComponents CGAffineTransformDecompose(CGAffineTransform transform)
    __attribute__((availability(macos, introduced=13.0))) __attribute__((availability(ios, introduced=16.0)));
/// Reconstructs a matrix from its components.
extern CGAffineTransform CGAffineTransformMakeWithComponents(CGAffineTransformComponents components)
    __attribute__((availability(macos, introduced=13.0))) __attribute__((availability(ios, introduced=16.0)));
