#pragma once
#include <os/availability.h>
#import <stdint.h>
#import <Availability.h>
#import <Metal/Metal.h>
#import <simd/simd.h>

typedef struct {
    vector_float4 max;
    vector_float4 min;
} MPSFunctions_AABB;
