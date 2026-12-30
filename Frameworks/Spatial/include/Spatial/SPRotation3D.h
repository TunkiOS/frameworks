#pragma once
#include <os/availability.h>
#include <Spatial/Structures.h>
#include <Spatial/SPRotationAxis3D.h>
#include <Spatial/SPAngle.h>
#include <Spatial/SpatialEnumerations.h>
#include <math.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPRotation3D SPRotation3DMake(SPRotationAxis3D axis, SPAngle angle) __attribute__((overloadable)) API_DEPRECATED("No longer supported.", macos(13.0, 13.0), ios(16.0, 16.0), watchos(9.0, 9.0), tvos(16.0, 16.0)) __attribute__((swift_private));
static inline SPRotation3D SPRotation3DMake(SPAngle angle, SPRotationAxis3D axis) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rotation3D.init(angle:axis:)")));
static inline simd_quatd SPRotation3DGetQuaternion(SPRotation3D rotation) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRotation3D SPRotation3DMakeWithQuaternion(simd_quatd quaternion) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPRotation3DEqualToRotation(SPRotation3D rotation1, SPRotation3D rotation2) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRotation3D SPRotation3DMakeLookAt(SPPoint3D position, SPPoint3D target, SPVector3D up) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRotation3D SPRotation3DMakeLookAt(SPPoint3D target, SPVector3D up) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRotation3D SPRotation3DMakeLookAt(SPVector3D forward, SPVector3D up) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rotation3D.init(forward:up:)")));

typedef struct {
    simd_double3 angles;
    SPEulerAngleOrder order;
} SPEulerAngles __attribute__((swift_name("EulerAngles"))) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));
static inline SPRotation3D SPRotation3DMakeWithEulerAngles(SPEulerAngles eulerAngles) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rotation3D.init(eulerAngles:)")));
static inline SPEulerAngles SPRotation3DGetEulerAngles(SPRotation3D rotation, SPEulerAngleOrder order) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rotation3D.eulerAngles(self:order:)")));
static inline SPAngle SPRotation3DGetAngle(SPRotation3D rotation) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline void SPRotation3DSetAngle(SPRotation3D *rotation, SPAngle angle) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRotationAxis3D SPRotation3DGetAxis(SPRotation3D rotation) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline void SPRotation3DSetAxis(SPRotation3D *rotation, SPRotationAxis3D axis) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPRotation3DIsZero(SPRotation3D rotation) __attribute__((overloadable)) API_DEPRECATED("No longer supported.", macos(13.0, 14.0), ios(16.0, 17.0), watchos(9.0, 10.0), tvos(16.0, 17.0)) __attribute__((swift_name("getter:Rotation3D.isZero(self:)")));
static inline bool SPRotation3DIsIdentity(SPRotation3D rotation) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_name("getter:Rotation3D.isIdentity(self:)")));
static inline SPRotation3D SPRotation3DSlerp(SPRotation3D from, SPRotation3D to, double t) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline SPRotation3D SPRotation3DSlerpLongest(SPRotation3D from, SPRotation3D to, double t) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_private));
static inline SPRotation3D SPRotation3DSpline(SPRotation3D r0, SPRotation3D r1, SPRotation3D r2, SPRotation3D r3, double t) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));
static inline SPRotation3D SPRotation3DInverse(SPRotation3D rotation) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_name("getter:Rotation3D.inverse(self:)")));
static inline SPRotation3D SPRotation3DTwist(SPRotation3D rotation, SPRotationAxis3D twistAxis) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_name("Rotation3D.twist(self:twistAxis:)")));
static inline SPRotation3D SPRotation3DSwing(SPRotation3D rotation, SPRotationAxis3D twistAxis) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_name("Rotation3D.swing(self:twistAxis:)")));
static inline bool SPRotation3DAlmostEqualToRotation(SPRotation3D r1, SPRotation3D r2, double tolerance) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));
static inline bool SPRotation3DAlmostEqualToRotation(SPRotation3D r1, SPRotation3D r2) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
