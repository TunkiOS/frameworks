#pragma once
#include <os/availability.h>
#include <Spatial/Structures.h>
#include <Spatial/SPPoint3D.h>
#include <Spatial/SPVector3D.h>
#include <Spatial/SPRect3D.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPRay3D SPRay3DMake(SPPoint3D origin, SPVector3D direction) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRay3D SPRay3DMakeWithVector(simd_double3 origin, simd_double3 direction) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPRay3DEqualToRay(SPRay3D ray1, SPRay3D ray2) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRay3D SPRay3DTranslate(SPRay3D ray, SPVector3D offset) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Ray3D.translated(self:by:)")));
static inline SPRay3D SPRay3DTranslate(SPRay3D ray, SPSize3D offset) __attribute__((overloadable)) API_DEPRECATED("No longer supported.", macos(13.0, 13.0), ios(16.0, 16.0), watchos(9.0, 9.0), tvos(16.0, 16.0)) __attribute__((swift_private));
static inline SPRay3D SPRay3DRotate(SPRay3D ray, SPRotation3D rotation) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRay3D SPRay3DRotateByQuaternion(SPRay3D ray, simd_quatd quaternion) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRay3D SPRay3DApplyPose(SPRay3D ray, SPPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRay3D SPRay3DUnapplyPose(SPRay3D ray, SPPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline SPRay3D SPRay3DApplyScaledPose(SPRay3D ray, SPScaledPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));
static inline SPRay3D SPRay3DUnapplyScaledPose(SPRay3D ray, SPScaledPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));
static inline bool SPRay3DIntersectsSphere(SPRay3D ray, SPPoint3D sphereOrigin, double sphereRadius) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_name("Ray3D.intersects(self:sphereOrigin:sphereRadius:)")));
static inline bool SPRay3DIntersectsRect(SPRay3D ray, SPRect3D rect) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRay3D SPRay3DApplyAffineTransform(SPRay3D ray, SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline SPRay3D SPRay3DUnapplyAffineTransform(SPRay3D ray, SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline SPRay3D SPRay3DApplyProjectiveTransform(SPRay3D ray, SPProjectiveTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline SPRay3D SPRay3DUnapplyProjectiveTransform(SPRay3D ray, SPProjectiveTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_name("Ray3D.zero"))) static const SPRay3D SPRay3DZero = {.origin = {0, 0, 0}, .direction = {0, 0, 0}};
API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_name("Ray3D.infinity"))) static const SPRay3D SPRay3DInfinity = {.origin = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}, .direction = {__builtin_huge_valf(), __builtin_huge_valf(), __builtin_huge_valf()}};
static inline bool SPRay3DIsNaN(SPRay3D ray) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline bool SPRay3DIsFinite(SPRay3D ray) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline bool SPRay3DIsZero(SPRay3D ray) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline SPRay3D SPRay3DRotateAroundPoint(SPRay3D ray, SPRotation3D rotation, SPPoint3D pivot) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline SPRay3D SPRay3DRotateByQuaternionAroundPoint(SPRay3D ray, simd_quatd quaternion, SPPoint3D pivot) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
