#pragma once
#include <os/availability.h>
#include <ComputeGraph/ComputeGraphTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

struct MouseParams {
    simd_float3 position;
    simd_float3 direction;
    bool has_value;
};

struct Viewpoint {
    simd_float3 position;
    simd_float3 direction;
    bool has_position;
    bool has_direction;
};

#ifdef __cplusplus
}
#endif
