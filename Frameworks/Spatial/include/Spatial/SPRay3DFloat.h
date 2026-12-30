#pragma once
#include <os/availability.h>
#include <Spatial/StructuresFloat.h>
#include <Spatial/SPPoint3DFloat.h>
#include <Spatial/SPVector3DFloat.h>
#include <Spatial/SPRect3DFloat.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPRay3DFloat SPRay3DFloatMake(SPPoint3DFloat origin, SPVector3DFloat direction) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRay3DFloat SPRay3DFloatMakeWithVector(simd_float3 origin, simd_float3 direction) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPRay3DFloatEqualToRay(SPRay3DFloat ray1, SPRay3DFloat ray2) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRay3DFloat SPRay3DFloatTranslate(SPRay3DFloat ray, SPVector3DFloat offset) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Ray3DFloat.translated(self:by:)")));
static inline SPRay3DFloat SPRay3DFloatRotate(SPRay3DFloat ray, SPRotation3DFloat rotation) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRay3DFloat SPRay3DFloatRotateByQuaternion(SPRay3DFloat ray, simd_quatf quaternion) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRay3DFloat SPRay3DFloatApplyPose(SPRay3DFloat ray, SPPose3DFloat pose) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRay3DFloat SPRay3DFloatApplyScaledPose(SPRay3DFloat ray, SPScaledPose3DFloat pose) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRay3DFloat SPRay3DFloatUnapplyScaledPose(SPRay3DFloat ray, SPScaledPose3DFloat pose) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPRay3DFloatIntersectsSphere(SPRay3DFloat ray, SPPoint3DFloat sphereOrigin, float sphereRadius) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Ray3DFloat.intersects(self:sphereOrigin:sphereRadius:)")));
static inline bool SPRay3DFloatIntersectsRect(SPRay3DFloat ray, SPRect3DFloat rect) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRay3DFloat SPRay3DFloatApplyAffineTransform(SPRay3DFloat ray, SPAffineTransform3DFloat transform) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRay3DFloat SPRay3DFloatUnapplyAffineTransform(SPRay3DFloat ray, SPAffineTransform3DFloat transform) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRay3DFloat SPRay3DFloatApplyProjectiveTransform(SPRay3DFloat ray, SPProjectiveTransform3DFloat transform) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRay3DFloat SPRay3DFloatUnapplyProjectiveTransform(SPRay3DFloat ray, SPProjectiveTransform3DFloat transform) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRay3DFloat SPRay3DFloatUnapplyPose(SPRay3DFloat ray, SPPose3DFloat pose) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_name("Ray3DFloat.zero"))) static const SPRay3DFloat SPRay3DFloatZero = {.origin = {0, 0, 0}, .direction = {0, 0, 0}};
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_name("Ray3DFloat.infinity"))) static const SPRay3DFloat SPRay3DFloatInfinity = {.origin = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, .direction = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}};
static inline bool SPRay3DFloatIsNaN(SPRay3DFloat ray) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPRay3DFloatIsFinite(SPRay3DFloat ray) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPRay3DFloatIsZero(SPRay3DFloat ray) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRay3DFloat SPRay3DFloatRotateAroundPoint(SPRay3DFloat ray, SPRotation3DFloat rotation, SPPoint3DFloat pivot) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRay3DFloat SPRay3DFloatRotateByQuaternionAroundPoint(SPRay3DFloat ray, simd_quatf quaternion, SPPoint3DFloat pivot) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
