#pragma once
#include <os/availability.h>
#include <Spatial/StructuresFloat.h>
#include <Spatial/SPRect3DFloat.h>
#include <Spatial/SPAffineTransform3DFloat.h>
#include <Spatial/SPProjectiveTransform3DFloat.h>
#include <math.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPSize3DFloat SPSize3DFloatMakeWithVector(SPVector3DFloat xyz) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSize3DFloat SPSize3DFloatMakeWithPoint(SPPoint3DFloat point) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline simd_float3 SPSize3DFloatGetVector(SPSize3DFloat size) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPSize3DFloatEqualToSize(SPSize3DFloat size1, SPSize3DFloat size2) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSize3DFloat SPSize3DFloatScaleBy(SPSize3DFloat size, float x, float y, float z) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSize3DFloat SPSize3DFloatScaleBySize(SPSize3DFloat size, SPSize3DFloat scale) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Size3DFloat.scaled(self:by:)")));
static inline SPSize3DFloat SPSize3DFloatScaleUniform(SPSize3DFloat size, float scale) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Size3DFloat.uniformlyScaled(self:by:)")));
static inline SPSize3DFloat SPSize3DFloatRotate(SPSize3DFloat size, SPRotation3DFloat rotation) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Size3DFloat.rotated(self:by:)")));
static inline SPSize3DFloat SPSize3DFloatRotateByQuaternion(SPSize3DFloat size, simd_quatf quaternion) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Size3DFloat.rotated(self:by:)")));
static inline SPSize3DFloat SPSize3DFloatApplyAffineTransform(SPSize3DFloat size, SPAffineTransform3DFloat transform) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Size3DFloat.applying(self:_:)")));
static inline SPSize3DFloat SPSize3DFloatApplyProjectiveTransform(SPSize3DFloat size, SPProjectiveTransform3DFloat transform) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Size3DFloat.applying(self:_:)")));
static inline SPSize3DFloat SPSize3DFloatUnapplyAffineTransform(SPSize3DFloat size, SPAffineTransform3DFloat transform) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSize3DFloat SPSize3DFloatUnapplyProjectiveTransform(SPSize3DFloat size, SPProjectiveTransform3DFloat transform) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSize3DFloat SPSize3DFloatShear(SPSize3DFloat size, SPAxis shearAxis, float shearFactor0, float shearFactor1) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSize3DFloat SPSize3DFloatUnion(SPSize3DFloat size, SPSize3DFloat other) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Size3DFloat.union(self:_:)")));
static inline SPSize3DFloat SPSize3DFloatIntersection(SPSize3DFloat size, SPSize3DFloat other) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPSize3DFloatContainsSize(SPSize3DFloat size, SPSize3DFloat other) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Size3DFloat.contains(self:_:)")));
static inline bool SPSize3DFloatContainsPoint(SPSize3DFloat size, SPPoint3DFloat other) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Size3DFloat.contains(self:point:)")));
static inline bool SPSize3DFloatContainsAnyPoint(SPSize3DFloat size, const SPPoint3DFloat *points, int pointCount) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSize3DFloat SPSize3DFloatApplyPose(SPSize3DFloat size, SPPose3DFloat pose) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSize3DFloat SPSize3DFloatUnapplyPose(SPSize3DFloat size, SPPose3DFloat pose) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSize3DFloat SPSize3DFloatApplyScaledPose(SPSize3DFloat size, SPScaledPose3DFloat pose) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPSize3DFloat SPSize3DFloatUnapplyScaledPose(SPSize3DFloat size, SPScaledPose3DFloat pose) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
