#pragma once
#include <os/availability.h>
#include <Spatial/StructuresFloat.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPRotationAxis3DFloat SPRotationAxis3DFloatMake(float x, float y, float z) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRotationAxis3DFloat SPRotationAxis3DFloatMakeWithVector(simd_float3 xyz) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRotationAxis3DFloat SPRotationAxis3DFloatMakeWithVector(SPVector3DFloat xyz) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline simd_float3 SPRotationAxis3DFloatGetVector(SPRotationAxis3DFloat axis) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPRotationAxis3DFloatEqualToRotationAxis(SPRotationAxis3DFloat axis1, SPRotationAxis3DFloat axis2) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
