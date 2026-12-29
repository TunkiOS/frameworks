#pragma once
#include <os/availability.h>
#include <Spatial/Structures.h>
#include <Spatial/SPAngle.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPSphericalCoordinates3D SPSphericalCoordinates3DMakeWithCartesianPoint(SPPoint3D xyz) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));
static inline SPSphericalCoordinates3D SPSphericalCoordinates3DMakeWithCartesianVector(simd_double3 xyz) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));
static inline SPSphericalCoordinates3D SPSphericalCoordinates3DMakeWithCartesianVector(SPVector3D xyz) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
