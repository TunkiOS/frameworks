#pragma once
#include <os/availability.h>
#include <Spatial/Structures.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPRotationAxis3D SPRotationAxis3DMake(double x, double y, double z) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRotationAxis3D SPRotationAxis3DMakeWithVector(simd_double3 xyz) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRotationAxis3D SPRotationAxis3DMakeWithVector(SPVector3D xyz) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline simd_double3 SPRotationAxis3DGetVector(SPRotationAxis3D axis) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPRotationAxis3DEqualToRotationAxis(SPRotationAxis3D axis1, SPRotationAxis3D axis2) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
