#pragma once
#include <os/availability.h>
#include <Spatial/Structures.h>
#include <Spatial/SPProjectiveTransform3D.h>
#include <Spatial/SPAffineTransform3D.h>
#include <Spatial/SPAngle.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPPoint3D SPPoint3DMakeWithVector(SPVector3D xyz) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPoint3D SPPoint3DMakeWithSize(SPSize3D size) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPoint3D SPPoint3DRotateByQuaternion(SPPoint3D point, simd_quatd quaternion) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Point3D.rotated(self:by:)")));
static inline SPPoint3D SPPoint3DRotate(SPPoint3D point, SPRotation3D rotation) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Point3D.rotated(self:by:)")));
static inline SPPoint3D SPPoint3DRotateAroundPoint(SPPoint3D point, SPRotation3D rotation, SPPoint3D pivot) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Point3D.rotated(self:by:around:)")));
static inline SPPoint3D SPPoint3DRotateByQuaternionAroundPoint(SPPoint3D point, simd_quatd quaternion, SPPoint3D pivot) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Point3D.rotated(self:by:around:)")));
static inline SPPoint3D SPPoint3DTranslate(SPPoint3D point, SPSize3D offset) __attribute__((overloadable)) API_DEPRECATED("No longer supported.", macos(13.0, 13.0), ios(16.0, 16.0), watchos(9.0, 9.0), tvos(16.0, 16.0)) __attribute__((swift_private));
static inline SPPoint3D SPPoint3DTranslate(SPPoint3D point, SPVector3D offset) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Point3D.translated(self:by:)")));
static inline SPPoint3D SPPoint3DGetOrigin(SPPoint3D point) __attribute__((overloadable)) API_DEPRECATED("No longer supported.", macos(13.0, 13.0), ios(16.0, 16.0), watchos(9.0, 9.0), tvos(16.0, 16.0)) __attribute__((swift_private));
static inline double SPPoint3DDistanceToPoint(SPPoint3D point, SPPoint3D other) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Point3D.distance(self:to:)")));
static inline SPRotation3D SPPoint3DRotationToPoint(SPPoint3D point, SPPoint3D other) __attribute__((overloadable)) API_DEPRECATED("No longer supported.", macos(13.0, 14.0), ios(16.0, 17.0), watchos(9.0, 10.0), tvos(16.0, 17.0)) __attribute__((swift_name("Point3D.rotation(self:to:)")));
static inline simd_double3 SPPoint3DGetVector(SPPoint3D point) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPoint3D SPPoint3DApplyAffineTransform(SPPoint3D point, SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Point3D.applying(self:_:)")));
static inline SPPoint3D SPPoint3DApplyProjectiveTransform(SPPoint3D point, SPProjectiveTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Point3D.applying(self:_:)")));
static inline SPPoint3D SPPoint3DUnapplyAffineTransform(SPPoint3D point, SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Point3D.unapplying(self:_:)")));
static inline SPPoint3D SPPoint3DUnapplyProjectiveTransform(SPPoint3D point, SPProjectiveTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Point3D.unapplying(self:_:)")));
static inline bool SPPoint3DEqualToPoint(SPPoint3D point1, SPPoint3D point2) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPoint3D SPPoint3DApplyPose(SPPoint3D point, SPPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPoint3D SPPoint3DUnapplyPose(SPPoint3D point, SPPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPoint3D SPPoint3DApplyScaledPose(SPPoint3D point, SPScaledPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));
static inline SPPoint3D SPPoint3DUnapplyScaledPose(SPPoint3D point, SPScaledPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));
static inline bool SPPoint3DAlmostEqualToPoint(SPPoint3D p1, SPPoint3D p2, double tolerance) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));
static inline bool SPPoint3DAlmostEqualToPoint(SPPoint3D p1, SPPoint3D p2) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));
static inline SPPoint3D SPPoint3DMakeWithSphericalCoordinates(SPSphericalCoordinates3D coords) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
