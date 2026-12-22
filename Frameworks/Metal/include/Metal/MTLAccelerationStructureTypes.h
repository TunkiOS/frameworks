#pragma once
#include <os/availability.h>
#include <math.h>
#include <stdint.h>
#include <Metal/MTLDefines.h>
#include <Metal/MTL4BufferRange.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Three numbers without space between them.
struct _MTLPackedFloat3 {
    union {
        struct {
            /// The x part.
            float x;
            /// The y part.
            float y;
            /// The z part.
            float z;
        };
        /// The numbers.
        float elements[3];
    };
};
/// The MTL packed float3.
typedef struct _MTLPackedFloat3 MTLPackedFloat3;
/// Makes three numbers into one value.
NS_INLINE MTLPackedFloat3 MTLPackedFloat3Make(float x, float y, float z) {
    MTLPackedFloat3 packed;
    packed.x = x;
    packed.y = y;
    packed.z = z;
    return packed;
}

/// A rotation in four numbers.
struct MTLPackedFloatQuaternion {
    /// The x part.
    float x;
    /// The y part.
    float y;
    /// The z part.
    float z;
    /// The real part.
    float w;
};
typedef struct MTLPackedFloatQuaternion MTLPackedFloatQuaternion;
NS_INLINE MTLPackedFloatQuaternion MTLPackedFloatQuaternionMake(float x, float y, float z, float w) { return (MTLPackedFloatQuaternion){.x = x, .y = y, .z = z, .w = w}; }

/// Four columns of three numbers.
struct _MTLPackedFloat4x3 {
    /// The columns.
    MTLPackedFloat3 columns[4];
};
/// Four columns of three numbers.
typedef struct _MTLPackedFloat4x3 MTLPackedFloat4x3;

/// A box whose edges go along the axes.
struct _MTLAxisAlignedBoundingBox {
    /// The lowest corner.
    MTLPackedFloat3 min;
    /// The highest corner.
    MTLPackedFloat3 max;
};
/// A box whose edges go along the axes.
typedef struct _MTLAxisAlignedBoundingBox MTLAxisAlignedBoundingBox;

/// How something is moved, turned and stretched, in parts.
typedef struct {
    /// The scale.
    MTLPackedFloat3 scale;
    /// The shear.
    MTLPackedFloat3 shear;
    /// The pivot.
    MTLPackedFloat3 pivot;
    /// The rotation.
    MTLPackedFloatQuaternion rotation;
    /// The translation.
    MTLPackedFloat3 translation;
} MTLComponentTransform;

#ifdef __cplusplus
}
#endif
