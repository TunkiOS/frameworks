#pragma once
#include <stdint.h>
#include <stdbool.h>

#ifndef CGFLOAT_DEFINED
#if __LP64__
/// The coordinate scalar on 64-bit targets.
typedef double CGFloat;
#else
/// The coordinate scalar on 32-bit targets.
typedef float CGFloat;
#endif
#define CGFLOAT_DEFINED 1
#endif

/// A location in two dimensions.
typedef struct CGPoint { CGFloat x, y; } CGPoint;
/// Two-dimensional extents.
typedef struct CGSize { CGFloat width, height; } CGSize;
/// A displacement along two axes.
typedef struct CGVector { CGFloat dx, dy; } CGVector;
/// An origin and its extents.
typedef struct CGRect { CGPoint origin; CGSize size; } CGRect;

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
