#pragma once
#include <os/availability.h>
#include <Spatial/StructuresFloat.h>
#include <Spatial/SPProjectiveTransform3DFloat.h>
#include <Spatial/SPAffineTransform3DFloat.h>
#include <Spatial/SPAngleFloat.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPPoint3DFloat SPPoint3DFloatMakeWithVector(SPVector3DFloat xyz) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPPoint3DFloat SPPoint3DFloatMakeWithSize(SPSize3DFloat size) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPPoint3DFloat SPPoint3DFloatApplyAffineTransform(SPPoint3DFloat point, SPAffineTransform3DFloat transform) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Point3DFloat.applying(self:_:)")));
static inline SPPoint3DFloat SPPoint3DFloatRotate(SPPoint3DFloat point, SPRotation3DFloat rotation) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Point3DFloat.rotated(self:by:)")));
static inline SPPoint3DFloat SPPoint3DFloatRotateAroundPoint(SPPoint3DFloat point, SPRotation3DFloat rotation, SPPoint3DFloat pivot) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Point3DFloat.rotated(self:by:around:)")));
static inline SPPoint3DFloat SPPoint3DFloatRotateByQuaternion(SPPoint3DFloat point, simd_quatf quaternion) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Point3DFloat.rotated(self:by:)")));
static inline SPPoint3DFloat SPPoint3DFloatRotateByQuaternionAroundPoint(SPPoint3DFloat point, simd_quatf quaternion, SPPoint3DFloat pivot) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Point3DFloat.rotated(self:by:around:)")));
static inline SPPoint3DFloat SPPoint3DFloatTranslate(SPPoint3DFloat point, SPVector3DFloat offset) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Point3DFloat.translated(self:by:)")));
static inline float SPPoint3DFloatDistanceToPoint(SPPoint3DFloat point, SPPoint3DFloat other) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline simd_float3 SPPoint3DFloatGetVector(SPPoint3DFloat point) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPPoint3DFloat SPPoint3DFloatApplyProjectiveTransform(SPPoint3DFloat point, SPProjectiveTransform3DFloat transform) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Point3DFloat.applying(self:_:)")));
static inline SPPoint3DFloat SPPoint3DFloatUnapplyAffineTransform(SPPoint3DFloat point, SPAffineTransform3DFloat transform) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Point3DFloat.unapplying(self:_:)")));
static inline SPPoint3DFloat SPPoint3DFloatUnapplyProjectiveTransform(SPPoint3DFloat point, SPProjectiveTransform3DFloat transform) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Point3DFloat.unapplying(self:_:)")));
static inline SPPoint3DFloat SPPoint3DFloatApplyPose(SPPoint3DFloat point, SPPose3DFloat pose) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPPoint3DFloat SPPoint3DFloatUnapplyPose(SPPoint3DFloat point, SPPose3DFloat pose) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPPoint3DFloat SPPoint3DFloatApplyScaledPose(SPPoint3DFloat point, SPScaledPose3DFloat pose) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPPoint3DFloat SPPoint3DFloatUnapplyScaledPose(SPPoint3DFloat point, SPScaledPose3DFloat pose) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPPoint3DFloatEqualToPoint(SPPoint3DFloat point1, SPPoint3DFloat point2) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPPoint3DFloatAlmostEqualToPoint(SPPoint3DFloat p1, SPPoint3DFloat p2, float tolerance) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPPoint3DFloatAlmostEqualToPoint(SPPoint3DFloat p1, SPPoint3DFloat p2) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPPoint3DFloat SPPoint3DFloatMakeWithSphericalCoordinates(SPSphericalCoordinates3DFloat coords) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
