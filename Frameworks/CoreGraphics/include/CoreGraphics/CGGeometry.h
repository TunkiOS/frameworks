#pragma once
#include <stdint.h>
#include <stdbool.h>

#if __has_include(<CoreFoundation/CFCGTypes.h>)
#include <CoreFoundation/CFCGTypes.h>
#else
// Core Foundation builds without the geometry types (swift-corelibs-foundation
// on Linux, say): they are declared here instead, with the same layouts.
#include <float.h>
#include <stdint.h>

#if defined(__LP64__) && __LP64__
/// The floating-point type of every Core Graphics coordinate: double on 64-bit targets.
typedef double CGFloat;
/// The smallest positive normal CGFloat.
#define CGFLOAT_MIN DBL_MIN
/// The largest finite CGFloat.
#define CGFLOAT_MAX DBL_MAX
/// The difference between 1 and the next larger CGFloat.
#define CGFLOAT_EPSILON DBL_EPSILON
/// Whether CGFloat is double.
#define CGFLOAT_IS_DOUBLE 1
#else
/// The floating-point type of every Core Graphics coordinate: float on 32-bit targets.
typedef float CGFloat;
/// The smallest positive normal CGFloat.
#define CGFLOAT_MIN FLT_MIN
/// The largest finite CGFloat.
#define CGFLOAT_MAX FLT_MAX
/// The difference between 1 and the next larger CGFloat.
#define CGFLOAT_EPSILON FLT_EPSILON
/// Whether CGFloat is double.
#define CGFLOAT_IS_DOUBLE 0
#endif
/// Marks that CGFloat is declared.
#define CGFLOAT_DEFINED 1

/// A location in a two-dimensional coordinate system.
struct CGPoint {
    /// The horizontal coordinate.
    CGFloat x;
    /// The vertical coordinate.
    CGFloat y;
};
/// A location in a two-dimensional coordinate system.
typedef struct CGPoint CGPoint;

/// A width and a height.
struct CGSize {
    /// The horizontal extent.
    CGFloat width;
    /// The vertical extent.
    CGFloat height;
};
/// A width and a height.
typedef struct CGSize CGSize;

/// Marks that CGVector is declared.
#define CGVECTOR_DEFINED 1
/// A two-dimensional displacement.
struct CGVector {
    /// The horizontal component.
    CGFloat dx;
    /// The vertical component.
    CGFloat dy;
};
/// A two-dimensional displacement.
typedef struct CGVector CGVector;

/// A rectangle given by its origin and its size.
struct CGRect {
    /// The corner the size extends from.
    CGPoint origin;
    /// The extents, which may be negative.
    CGSize size;
};
/// A rectangle given by its origin and its size.
typedef struct CGRect CGRect;

/// An edge of a rectangle, used when dividing one.
enum CGRectEdge : uint32_t {
    /// The edge at the smallest x.
    CGRectMinXEdge,
    /// The edge at the smallest y.
    CGRectMinYEdge,
    /// The edge at the largest x.
    CGRectMaxXEdge,
    /// The edge at the largest y.
    CGRectMaxYEdge
};
/// An edge of a rectangle, used when dividing one.
typedef enum CGRectEdge CGRectEdge;

/// A two-dimensional affine transformation matrix.
typedef struct CGAffineTransform CGAffineTransform;
/// A two-dimensional affine transformation matrix: x' = a x + c y + tx, y' = b x + d y + ty.
struct CGAffineTransform {
    /// The matrix coefficients, column by column.
    CGFloat a, b, c, d;
    /// The translation.
    CGFloat tx, ty;
};

/// The scale, shear, rotation and translation an affine transformation decomposes into.
typedef struct CGAffineTransformComponents CGAffineTransformComponents;
/// The scale, shear, rotation and translation an affine transformation decomposes into.
struct CGAffineTransformComponents {
    /// The scale along each axis; a negative value flips that axis.
    CGSize scale;
    /// The horizontal shear.
    CGFloat horizontalShear;
    /// The rotation in radians.
    CGFloat rotation;
    /// The translation.
    CGVector translation;
};
#endif
#include <CoreFoundation/CFDictionary.h>

/// Constructs a point from its coordinates.
static inline CGPoint CGPointMake(CGFloat x, CGFloat y) { return (CGPoint){x, y}; }
/// Constructs a size from its extents.
static inline CGSize CGSizeMake(CGFloat width, CGFloat height) { return (CGSize){width, height}; }
/// Constructs a vector from its components.
static inline CGVector CGVectorMake(CGFloat dx, CGFloat dy) { return (CGVector){dx, dy}; }
/// Constructs a rectangle from its origin and size.
static inline CGRect CGRectMake(CGFloat x, CGFloat y, CGFloat width, CGFloat height) {
    return (CGRect){CGPointMake(x, y), CGSizeMake(width, height)};
}

/// A point at the origin.
extern const CGPoint CGPointZero API_AVAILABLE(macos(10.0), ios(2.0));
/// Zero extents.
extern const CGSize CGSizeZero API_AVAILABLE(macos(10.0), ios(2.0));
/// An empty rectangle at the origin.
extern const CGRect CGRectZero API_AVAILABLE(macos(10.0), ios(2.0));
/// A nonexistent rectangle.
extern const CGRect CGRectNull API_AVAILABLE(macos(10.0), ios(2.0));
/// The infinite rectangle.
extern const CGRect CGRectInfinite API_AVAILABLE(macos(10.4), ios(2.0));
/// Returns the rectangle's minx value.
extern CGFloat CGRectGetMinX(CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the rectangle's midx value.
extern CGFloat CGRectGetMidX(CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the rectangle's maxx value.
extern CGFloat CGRectGetMaxX(CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the rectangle's miny value.
extern CGFloat CGRectGetMinY(CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the rectangle's midy value.
extern CGFloat CGRectGetMidY(CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the rectangle's maxy value.
extern CGFloat CGRectGetMaxY(CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the rectangle's width value.
extern CGFloat CGRectGetWidth(CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the rectangle's height value.
extern CGFloat CGRectGetHeight(CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Compares point coordinates.
extern bool CGPointEqualToPoint(CGPoint point1, CGPoint point2) API_AVAILABLE(macos(10.0), ios(2.0));
/// Compares size dimensions.
extern bool CGSizeEqualToSize(CGSize size1, CGSize size2) API_AVAILABLE(macos(10.0), ios(2.0));
/// Compares standardized rectangles.
extern bool CGRectEqualToRect(CGRect rect1, CGRect rect2) API_AVAILABLE(macos(10.0), ios(2.0));
/// Normalizes the rectangle's dimensions.
extern CGRect CGRectStandardize(CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Tests for an empty rectangle.
extern bool CGRectIsEmpty(CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Tests for the null rectangle.
extern bool CGRectIsNull(CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Tests for the infinite rectangle.
extern bool CGRectIsInfinite(CGRect rect) API_AVAILABLE(macos(10.4), ios(2.0));
/// Insets the rectangle.
extern CGRect CGRectInset(CGRect rect, CGFloat dx, CGFloat dy) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the containing integral rectangle.
extern CGRect CGRectIntegral(CGRect rect) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the containing rectangle.
extern CGRect CGRectUnion(CGRect r1, CGRect r2) API_AVAILABLE(macos(10.0), ios(2.0));
/// Returns the overlapping rectangle.
extern CGRect CGRectIntersection(CGRect r1, CGRect r2) API_AVAILABLE(macos(10.0), ios(2.0));
/// Translates the rectangle.
extern CGRect CGRectOffset(CGRect rect, CGFloat dx, CGFloat dy) API_AVAILABLE(macos(10.0), ios(2.0));
/// Splits a rectangle along an edge.
extern void CGRectDivide(CGRect rect, CGRect *slice, CGRect *remainder, CGFloat amount, CGRectEdge edge) API_AVAILABLE(macos(10.0), ios(2.0));
/// Tests point membership.
extern bool CGRectContainsPoint(CGRect rect, CGPoint point) API_AVAILABLE(macos(10.0), ios(2.0));
/// Tests rectangle containment.
extern bool CGRectContainsRect(CGRect rect1, CGRect rect2) API_AVAILABLE(macos(10.0), ios(2.0));
/// Tests whether two rectangles have positive overlapping area.
extern bool CGRectIntersectsRect(CGRect rect1, CGRect rect2) API_AVAILABLE(macos(10.0), ios(2.0));
/// Creates a dictionary containing the point values.
extern CFDictionaryRef CGPointCreateDictionaryRepresentation(CGPoint value) CF_RETURNS_RETAINED API_AVAILABLE(macos(10.5), ios(2.0));
/// Reads the point values from a dictionary.
extern bool CGPointMakeWithDictionaryRepresentation(CFDictionaryRef dict, CGPoint *value) API_AVAILABLE(macos(10.5), ios(2.0));
/// Creates a dictionary containing the size values.
extern CFDictionaryRef CGSizeCreateDictionaryRepresentation(CGSize value) CF_RETURNS_RETAINED API_AVAILABLE(macos(10.5), ios(2.0));
/// Reads the size values from a dictionary.
extern bool CGSizeMakeWithDictionaryRepresentation(CFDictionaryRef dict, CGSize *value) API_AVAILABLE(macos(10.5), ios(2.0));
/// Creates a dictionary containing the rect values.
extern CFDictionaryRef CGRectCreateDictionaryRepresentation(CGRect value) CF_RETURNS_RETAINED API_AVAILABLE(macos(10.5), ios(2.0));
/// Reads the rect values from a dictionary.
extern bool CGRectMakeWithDictionaryRepresentation(CFDictionaryRef dict, CGRect *value) API_AVAILABLE(macos(10.5), ios(2.0));
