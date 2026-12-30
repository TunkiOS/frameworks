#pragma once
#include <os/availability.h>
#include <Spatial/Structures.h>
#include <Spatial/SPRotation3D.h>
#include <Spatial/SPPoint3D.h>
#include <Spatial/SPAffineTransform3D.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private)) static const SPPose3D SPPose3DIdentity = {.position = (SPPoint3D){0, 0, 0, 1.}, .rotation = (SPRotation3D){.quaternion = (simd_quatd){.vector = {0, 0, 0, 1}}}};
static inline SPPose3D SPPose3DMake(SPPoint3D position, SPRotation3D rotation) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPose3D SPPose3DMakeWithVector(simd_double3 position, simd_quatd rotation) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline simd_double4x4 SPPose3DGet4x4Matrix(SPPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPPose3DEqualToPose(SPPose3D pose1, SPPose3D pose2) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPPose3DAlmostEqualToPose(SPPose3D p1, SPPose3D p2, double tolerance) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPPose3DAlmostEqualToPose(SPPose3D p1, SPPose3D p2) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPPose3DIsIdentity(SPPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPose3D SPPose3DMakeLookAt(SPPoint3D position, SPPoint3D target, SPVector3D up) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPose3D SPPose3DMakeLookAt(SPPoint3D target, SPVector3D up) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPose3D SPPose3DMakeLookAt(SPVector3D forward, SPVector3D up) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPose3D SPPose3DMakeWithProjectiveTransform(SPProjectiveTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPose3D SPPose3DMakeWith4x4Matrix(simd_double4x4 matrix) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPose3D SPPose3DGetInverse(SPPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPose3D SPPose3DConcatenation(SPPose3D lhs, SPPose3D rhs) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPose3D SPPose3DRotateByQuaternion(SPPose3D pose, simd_quatd quaternion) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPose3D SPPose3DRotate(SPPose3D pose, SPRotation3D rotation) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPose3D SPPose3DTranslate(SPPose3D pose, SPVector3D offset) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPose3D SPPose3DTranslate(SPPose3D pose, SPSize3D offset) __attribute__((overloadable)) API_DEPRECATED("No longer supported.", macos(13.0, 13.0), ios(16.0, 16.0), watchos(9.0, 9.0), tvos(16.0, 16.0)) __attribute__((swift_private));
static inline SPPose3D SPPose3DMakeWithAffineTransform(SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPose3D SPPose3DFlip(SPPose3D pose, SPAxis flipAxis) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
