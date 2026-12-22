#pragma once
#include <os/availability.h>
#import <Metal/Metal.h>
#import <simd/simd.h>
#import <MPSCore/MPSCoreTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

struct _MPSPackedFloat3 {
    union {
        struct {
            float x;
            float y;
            float z;
        };
        float elements[3];
    };
};
typedef struct _MPSPackedFloat3 MPSPackedFloat3;

struct _MPSAxisAlignedBoundingBox {
    vector_float3 min;
    vector_float3 max;
};
typedef struct _MPSAxisAlignedBoundingBox MPSAxisAlignedBoundingBox;

typedef struct {
    vector_float3 origin;
    vector_float3 direction;
} MPSRayOriginDirection;

typedef struct {
    MPSPackedFloat3 origin;
    MPSPackedFloat3 direction;
} MPSRayPackedOriginDirection;

typedef struct {
    MPSPackedFloat3 origin;
    float minDistance;
    MPSPackedFloat3 direction;
    float maxDistance;
} MPSRayOriginMinDistanceDirectionMaxDistance;

typedef struct {
    MPSPackedFloat3 origin;
    unsigned int mask;
    MPSPackedFloat3 direction;
    float maxDistance;
} MPSRayOriginMaskDirectionMaxDistance;

typedef struct {
    float distance;
} MPSIntersectionDistance;

typedef struct {
    float distance;
    unsigned int primitiveIndex;
} MPSIntersectionDistancePrimitiveIndex;

typedef struct {
    float distance;
    unsigned int primitiveIndex;
    unsigned int bufferIndex;
} MPSIntersectionDistancePrimitiveIndexBufferIndex;

typedef struct {
    float distance;
    unsigned int primitiveIndex;
    vector_float2 coordinates;
} MPSIntersectionDistancePrimitiveIndexCoordinates;

typedef struct {
    float distance;
    unsigned int primitiveIndex;
    unsigned int bufferIndex;
    vector_float2 coordinates;
} MPSIntersectionDistancePrimitiveIndexBufferIndexCoordinates;

typedef struct {
    float distance;
    unsigned int primitiveIndex;
    unsigned int instanceIndex;
} MPSIntersectionDistancePrimitiveIndexInstanceIndex;

typedef struct {
    float distance;
    unsigned int primitiveIndex;
    unsigned int bufferIndex;
    unsigned int instanceIndex;
} MPSIntersectionDistancePrimitiveIndexBufferIndexInstanceIndex;

typedef struct {
    float distance;
    unsigned int primitiveIndex;
    unsigned int instanceIndex;
    vector_float2 coordinates;
} MPSIntersectionDistancePrimitiveIndexInstanceIndexCoordinates;

typedef struct {
    float distance;
    unsigned int primitiveIndex;
    unsigned int bufferIndex;
    unsigned int instanceIndex;
    vector_float2 coordinates;
} MPSIntersectionDistancePrimitiveIndexBufferIndexInstanceIndexCoordinates;

#ifdef __cplusplus
}
#endif
