#pragma once
#include <stdint.h>
#include <stdbool.h>

#include <CoreFoundation/CFCGTypes.h>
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
