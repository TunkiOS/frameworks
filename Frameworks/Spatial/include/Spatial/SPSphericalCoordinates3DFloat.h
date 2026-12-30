#pragma once
#include <os/availability.h>
#include <Spatial/StructuresFloat.h>
#include <Spatial/SPAngleFloat.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPSphericalCoordinates3DFloat SPSphericalCoordinates3DFloatMakeWithCartesianPoint(SPPoint3DFloat xyz) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSphericalCoordinates3DFloat SPSphericalCoordinates3DFloatMakeWithCartesianVector(simd_float3 xyz) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSphericalCoordinates3DFloat SPSphericalCoordinates3DFloatMakeWithCartesianVector(SPVector3DFloat xyz) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
