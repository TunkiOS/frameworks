#pragma once
#include <os/availability.h>
#include <simd/vector_types.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

/// A box in space, along the axes.
struct GKBox {
    /// The corner with the lowest coordinates.
    vector_float3 boxMin;
    /// The corner with the highest coordinates.
    vector_float3 boxMax;
};
#else
struct GKBox;
#endif
typedef struct GKBox GKBox;

/// A rectangle on a plane, along the axes.
struct GKQuad {
    /// The corner with the lowest coordinates.
    vector_float2 quadMin;
    /// The corner with the highest coordinates.
    vector_float2 quadMax;
};
typedef struct GKQuad GKQuad;

/// A triangle in space.
struct GKTriangle {
    /// The three corners.
    vector_float3 points[3];
};
typedef struct GKTriangle GKTriangle;

#ifdef __cplusplus
}
#endif
