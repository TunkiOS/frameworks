#pragma once
#include <os/availability.h>
#include <math.h>
#include <stdint.h>
#include <Metal/MTLDefines.h>
#include <Metal/MTL4BufferRange.h>

#ifdef __cplusplus
extern "C" {
#endif

struct _MTLPackedFloat3 {
    union {
        struct {
            float x;
            float y;
            float z;
        };
        float elements[3];
    };
};
typedef struct _MTLPackedFloat3 MTLPackedFloat3;
NS_INLINE MTLPackedFloat3 MTLPackedFloat3Make(float x, float y, float z) {
    MTLPackedFloat3 packed;
    packed.x = x;
    packed.y = y;
    packed.z = z;
    return packed;
}

struct MTLPackedFloatQuaternion {
    float x;
    float y;
    float z;
    float w;
};
typedef struct MTLPackedFloatQuaternion MTLPackedFloatQuaternion;
NS_INLINE MTLPackedFloatQuaternion MTLPackedFloatQuaternionMake(float x, float y, float z, float w) { return (MTLPackedFloatQuaternion){.x = x, .y = y, .z = z, .w = w}; }

struct _MTLPackedFloat4x3 {
    MTLPackedFloat3 columns[4];
};
typedef struct _MTLPackedFloat4x3 MTLPackedFloat4x3;

struct _MTLAxisAlignedBoundingBox {
    MTLPackedFloat3 min;
    MTLPackedFloat3 max;
};
typedef struct _MTLAxisAlignedBoundingBox MTLAxisAlignedBoundingBox;

typedef struct {
    MTLPackedFloat3 scale;
    MTLPackedFloat3 shear;
    MTLPackedFloat3 pivot;
    MTLPackedFloatQuaternion rotation;
    MTLPackedFloat3 translation;
} MTLComponentTransform;

#ifdef __cplusplus
}
#endif
