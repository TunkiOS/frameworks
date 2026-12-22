#pragma once
#include <os/availability.h>
#include <simd/vector_types.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

struct GKBox {
    vector_float3 boxMin;
    vector_float3 boxMax;
};
#else
struct GKBox;
#endif
typedef struct GKBox GKBox;

struct GKQuad {
    vector_float2 quadMin;
    vector_float2 quadMax;
};
typedef struct GKQuad GKQuad;

struct GKTriangle {
    vector_float3 points[3];
};
typedef struct GKTriangle GKTriangle;

#ifdef __cplusplus
}
#endif
