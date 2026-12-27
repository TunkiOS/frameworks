#pragma once
#include <CoreGraphics/CGBase.h>
#include <CoreGraphics/CGGeometry.h>

CF_IMPLICIT_BRIDGING_ENABLED

/// The transformation that leaves points unchanged.
CG_EXTERN const CGAffineTransform CGAffineTransformIdentity API_AVAILABLE(macos(10.0), ios(2.0));
/// Constructs a transform from all six coefficients.
CG_EXTERN CGAffineTransform CGAffineTransformMake(CGFloat a, CGFloat b, CGFloat c, CGFloat d, CGFloat tx, CGFloat ty) API_AVAILABLE(macos(10.0), ios(2.0));
/// Constructs a displacement.
CG_EXTERN CGAffineTransform CGAffineTransformMakeTranslation(CGFloat tx, CGFloat ty) API_AVAILABLE(macos(10.0), ios(2.0));
/// Constructs a scale.
CG_EXTERN CGAffineTransform CGAffineTransformMakeScale(CGFloat sx, CGFloat sy) API_AVAILABLE(macos(10.0), ios(2.0));
/// Constructs a rotation in radians.
CG_EXTERN CGAffineTransform CGAffineTransformMakeRotation(CGFloat angle) API_AVAILABLE(macos(10.0), ios(2.0));
/// Tests for an identity transform.
CG_EXTERN bool CGAffineTransformIsIdentity(CGAffineTransform t) API_AVAILABLE(macos(10.4), ios(2.0));
/// Prepends a displacement to the transform.
CG_EXTERN CGAffineTransform CGAffineTransformTranslate(CGAffineTransform t, CGFloat tx, CGFloat ty) API_AVAILABLE(macos(10.0), ios(2.0));
/// Prepends a scale to the transform.
CG_EXTERN CGAffineTransform CGAffineTransformScale(CGAffineTransform t, CGFloat sx, CGFloat sy) API_AVAILABLE(macos(10.0), ios(2.0));
/// Prepends a rotation to the transform.
CG_EXTERN CGAffineTransform CGAffineTransformRotate(CGAffineTransform t, CGFloat angle) API_AVAILABLE(macos(10.0), ios(2.0));
/// Computes the inverse of a transform.
CG_EXTERN CGAffineTransform CGAffineTransformInvert(CGAffineTransform t) API_AVAILABLE(macos(10.0), ios(2.0));
/// Concatenates the two transforms in application order.
CG_EXTERN CGAffineTransform CGAffineTransformConcat(CGAffineTransform t1, CGAffineTransform t2) API_AVAILABLE(macos(10.0), ios(2.0));
/// Compares the coefficients of the two transforms.
CG_EXTERN bool CGAffineTransformEqualToTransform(CGAffineTransform t1, CGAffineTransform t2) API_AVAILABLE(macos(10.4), ios(2.0));
/// Applies a transform to a point.
CG_EXTERN CGPoint CGPointApplyAffineTransform(CGPoint point, CGAffineTransform t) API_AVAILABLE(macos(10.0), ios(2.0));
/// Applies the linear part of a transform to a size.
CG_EXTERN CGSize CGSizeApplyAffineTransform(CGSize size, CGAffineTransform t) API_AVAILABLE(macos(10.0), ios(2.0));
/// Computes the bounding rectangle after applying a transform.
CG_EXTERN CGRect CGRectApplyAffineTransform(CGRect rect, CGAffineTransform t) API_AVAILABLE(macos(10.4), ios(2.0));
/// Decomposes a transform into its constituent operations.
CG_EXTERN CGAffineTransformComponents CGAffineTransformDecompose(CGAffineTransform transform)
    CF_REFINED_FOR_SWIFT __attribute__((availability(macos, introduced=13.0))) __attribute__((availability(ios, introduced=16.0)));
/// Reconstructs a matrix from its components.
CG_EXTERN CGAffineTransform CGAffineTransformMakeWithComponents(CGAffineTransformComponents components)
    CF_REFINED_FOR_SWIFT __attribute__((availability(macos, introduced=13.0))) __attribute__((availability(ios, introduced=16.0)));

CF_IMPLICIT_BRIDGING_DISABLED
