#pragma once
#include <os/availability.h>
#include <Spatial/StructuresFloat.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPPoint3DFloat SPPoint3DFloatMakeWithPackedVector(simd_packed_float4 source) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline simd_packed_float4 SPPoint3DFloatGetPackedVector(SPPoint3DFloat point) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPVector3DFloat SPVector3DFloatMakeWithPackedVector(simd_packed_float4 source) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline simd_packed_float4 SPVector3DFloatGetPackedVector(SPVector3DFloat vector) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSize3DFloat SPSize3DFloatMakeWithPackedVector(simd_packed_float4 source) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline simd_packed_float4 SPSize3DFloatGetPackedVector(SPSize3DFloat size) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSphericalCoordinates3DFloat SPSphericalCoordinates3DFloatMakeWithPackedVector(simd_packed_float4 source) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline simd_packed_float4 SPSphericalCoordinates3DFloatGetPackedVector(SPSphericalCoordinates3DFloat coords) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRotation3DFloat SPRotation3DFloatMakeWithPackedVector(simd_packed_float4 source) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline simd_packed_float4 SPRotation3DFloatGetPackedVector(SPRotation3DFloat rotation) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRotationAxis3DFloat SPRotationAxis3DFloatMakeWithPackedVector(simd_packed_float4 source) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline simd_packed_float4 SPRotationAxis3DFloatGetPackedVector(SPRotationAxis3DFloat axis) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
