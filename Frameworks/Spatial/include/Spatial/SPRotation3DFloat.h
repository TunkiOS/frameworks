#pragma once
#include <os/availability.h>
#include <Spatial/StructuresFloat.h>
#include <Spatial/SPRotationAxis3DFloat.h>
#include <Spatial/SPAngleFloat.h>
#include <Spatial/SpatialEnumerations.h>
#include <math.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPRotation3DFloat SPRotation3DFloatMake(SPAngleFloat angle, SPRotationAxis3DFloat axis) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline simd_quatf SPRotation3DFloatGetQuaternion(SPRotation3DFloat rotation) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRotation3DFloat SPRotation3DFloatMakeWithQuaternion(simd_quatf quaternion) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPRotation3DFloatEqualToRotation(SPRotation3DFloat rotation1, SPRotation3DFloat rotation2) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRotation3DFloat SPRotation3DFloatMakeLookAt(SPPoint3DFloat position, SPPoint3DFloat target, SPVector3DFloat up) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRotation3DFloat SPRotation3DFloatMakeLookAt(SPPoint3DFloat target, SPVector3DFloat up) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRotation3DFloat SPRotation3DFloatMakeLookAt(SPVector3DFloat forward, SPVector3DFloat up) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));

typedef struct {
    simd_float3 angles;
    SPEulerAngleOrder order;
} SPEulerAnglesFloat __attribute__((swift_name("EulerAnglesFloat"))) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0));
static inline SPRotation3DFloat SPRotation3DFloatMakeWithEulerAngles(SPEulerAnglesFloat eulerAngles) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rotation3DFloat.init(eulerAngles:)")));
static inline SPEulerAnglesFloat SPRotation3DFloatGetEulerAngles(SPRotation3DFloat rotation, SPEulerAngleOrder order) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rotation3DFloat.eulerAngles(self:order:)")));
static inline SPAngleFloat SPRotation3DFloatGetAngle(SPRotation3DFloat rotation) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline void SPRotation3DFloatSetAngle(SPRotation3DFloat *rotation, SPAngleFloat angle) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRotationAxis3DFloat SPRotation3DFloatGetAxis(SPRotation3DFloat rotation) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline void SPRotation3DFloatSetAxis(SPRotation3DFloat *rotation, SPRotationAxis3DFloat axis) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPRotation3DFloatIsIdentity(SPRotation3DFloat rotation) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Rotation3DFloat.isIdentity(self:)")));
static inline SPRotation3DFloat SPRotation3DFloatSlerp(SPRotation3DFloat from, SPRotation3DFloat to, float t) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRotation3DFloat SPRotation3DFloatSlerpLongest(SPRotation3DFloat from, SPRotation3DFloat to, float t) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRotation3DFloat SPRotation3DFloatSpline(SPRotation3DFloat r0, SPRotation3DFloat r1, SPRotation3DFloat r2, SPRotation3DFloat r3, float t) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRotation3DFloat SPRotation3DFloatInverse(SPRotation3DFloat rotation) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Rotation3DFloat.inverse(self:)")));
static inline SPRotation3DFloat SPRotation3DFloatTwist(SPRotation3DFloat rotation, SPRotationAxis3DFloat twistAxis) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rotation3DFloat.twist(self:twistAxis:)")));
static inline SPRotation3DFloat SPRotation3DFloatSwing(SPRotation3DFloat rotation, SPRotationAxis3DFloat twistAxis) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rotation3DFloat.swing(self:twistAxis:)")));
static inline bool SPRotation3DFloatAlmostEqualToRotation(SPRotation3DFloat r1, SPRotation3DFloat r2, float tolerance) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPRotation3DFloatAlmostEqualToRotation(SPRotation3DFloat r1, SPRotation3DFloat r2) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
