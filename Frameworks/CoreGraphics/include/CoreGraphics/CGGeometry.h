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
extern const CGPoint CGPointZero;
/// Zero extents.
extern const CGSize CGSizeZero;
/// An empty rectangle at the origin.
extern const CGRect CGRectZero;
/// A nonexistent rectangle.
extern const CGRect CGRectNull;
/// The infinite rectangle.
extern const CGRect CGRectInfinite;
/// Returns the rectangle's minx value.
extern CGFloat CGRectGetMinX(CGRect rect);
/// Returns the rectangle's midx value.
extern CGFloat CGRectGetMidX(CGRect rect);
/// Returns the rectangle's maxx value.
extern CGFloat CGRectGetMaxX(CGRect rect);
/// Returns the rectangle's miny value.
extern CGFloat CGRectGetMinY(CGRect rect);
/// Returns the rectangle's midy value.
extern CGFloat CGRectGetMidY(CGRect rect);
/// Returns the rectangle's maxy value.
extern CGFloat CGRectGetMaxY(CGRect rect);
/// Returns the rectangle's width value.
extern CGFloat CGRectGetWidth(CGRect rect);
/// Returns the rectangle's height value.
extern CGFloat CGRectGetHeight(CGRect rect);
/// Compares point coordinates.
extern bool CGPointEqualToPoint(CGPoint point1, CGPoint point2);
/// Compares size dimensions.
extern bool CGSizeEqualToSize(CGSize size1, CGSize size2);
/// Compares standardized rectangles.
extern bool CGRectEqualToRect(CGRect rect1, CGRect rect2);
/// Normalizes the rectangle's dimensions.
extern CGRect CGRectStandardize(CGRect rect);
/// Tests for an empty rectangle.
extern bool CGRectIsEmpty(CGRect rect);
/// Tests for the null rectangle.
extern bool CGRectIsNull(CGRect rect);
/// Tests for the infinite rectangle.
extern bool CGRectIsInfinite(CGRect rect);
/// Insets the rectangle.
extern CGRect CGRectInset(CGRect rect, CGFloat dx, CGFloat dy);
/// Returns the containing integral rectangle.
extern CGRect CGRectIntegral(CGRect rect);
/// Returns the containing rectangle.
extern CGRect CGRectUnion(CGRect r1, CGRect r2);
/// Returns the overlapping rectangle.
extern CGRect CGRectIntersection(CGRect r1, CGRect r2);
/// Translates the rectangle.
extern CGRect CGRectOffset(CGRect rect, CGFloat dx, CGFloat dy);
/// Splits a rectangle along an edge.
extern void CGRectDivide(CGRect rect, CGRect *slice, CGRect *remainder, CGFloat amount, CGRectEdge edge);
/// Tests point membership.
extern bool CGRectContainsPoint(CGRect rect, CGPoint point);
/// Tests rectangle containment.
extern bool CGRectContainsRect(CGRect rect1, CGRect rect2);
/// Tests whether two rectangles have positive overlapping area.
extern bool CGRectIntersectsRect(CGRect rect1, CGRect rect2);
/// Creates a dictionary containing the point values.
extern CFDictionaryRef CGPointCreateDictionaryRepresentation(CGPoint value) CF_RETURNS_RETAINED;
/// Reads the point values from a dictionary.
extern bool CGPointMakeWithDictionaryRepresentation(CFDictionaryRef dict, CGPoint *value);
/// Creates a dictionary containing the size values.
extern CFDictionaryRef CGSizeCreateDictionaryRepresentation(CGSize value) CF_RETURNS_RETAINED;
/// Reads the size values from a dictionary.
extern bool CGSizeMakeWithDictionaryRepresentation(CFDictionaryRef dict, CGSize *value);
/// Creates a dictionary containing the rect values.
extern CFDictionaryRef CGRectCreateDictionaryRepresentation(CGRect value) CF_RETURNS_RETAINED;
/// Reads the rect values from a dictionary.
extern bool CGRectMakeWithDictionaryRepresentation(CFDictionaryRef dict, CGRect *value);
