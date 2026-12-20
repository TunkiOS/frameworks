#pragma once
#include <stdint.h>
#include <stdbool.h>

#include <CoreFoundation/CFCGTypes.h>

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
