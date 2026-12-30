#pragma once
#include <os/availability.h>
#include <Spatial/StructuresFloat.h>
#include <Spatial/SPAffineTransform3DFloat.h>
#include <Spatial/SPProjectiveTransform3DFloat.h>
#include <Spatial/SPPoint3DFloat.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPRect3DFloat SPRect3DFloatMakeAtOrigin(SPPoint3DFloat origin, SPSize3DFloat size) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rect3DFloat.init(origin:size:)")));
static inline SPRect3DFloat SPRect3DFloatMakeAtCenter(SPPoint3DFloat center, SPSize3DFloat size) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rect3DFloat.init(center:size:)")));
static inline SPRect3DFloat SPRect3DFloatMakeAtOriginWithVector(simd_float3 origin, simd_float3 size) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRect3DFloat SPRect3DFloatMakeAtOriginWithVector(SPVector3DFloat origin, SPVector3DFloat size) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRect3DFloat SPRect3DFloatMakeAtCenterWithVector(simd_float3 center, simd_float3 size) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRect3DFloat SPRect3DFloatMakeAtCenterWithVector(SPVector3DFloat center, SPVector3DFloat size) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPPoint3DFloat SPPoint3DFloatClampToRect(SPPoint3DFloat point, SPRect3DFloat rect) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Point3DFloat.clamped(self:to:)")));
static inline bool SPRect3DFloatContainsAnyPoint(SPRect3DFloat rect, const SPPoint3DFloat *points, int pointCount) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPRect3DFloatContainsPoint(SPRect3DFloat rect, SPPoint3DFloat other) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rect3DFloat.contains(self:point:)")));
static inline SPRect3DFloat SPRect3DFloatMakeBoundingFromPoints(SPPoint3DFloat points[], int pointCount) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline void SPRect3DFloatGetCornerPoints(SPRect3DFloat rect, SPPoint3DFloat points[]) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPPoint3DFloat SPRect3DFloatGetCenter(SPRect3DFloat rect) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Rect3DFloat.center(self:)")));
static inline bool SPRect3DFloatIsEmpty(SPRect3DFloat rect) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Rect3DFloat.isEmpty(self:)")));
static inline SPPoint3DFloat SPRect3DFloatGetMinimum(SPRect3DFloat rect) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Rect3DFloat.min(self:)")));
static inline SPPoint3DFloat SPRect3DFloatGetMaximum(SPRect3DFloat rect) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Rect3DFloat.max(self:)")));
static inline bool SPRect3DFloatEqualToRect(SPRect3DFloat rect1, SPRect3DFloat rect2) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRect3DFloat SPRect3DFloatIntegral(SPRect3DFloat rect) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Rect3DFloat.integral(self:)")));
static inline SPRect3DFloat SPRect3DFloatInset(SPRect3DFloat rect, SPSize3DFloat dXYZ) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rect3DFloat.inset(self:by:)")));
static inline SPRect3DFloat SPRect3DFloatUnion(SPRect3DFloat rect, SPRect3DFloat other) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rect3DFloat.union(self:_:)")));
static inline SPRect3DFloat SPRect3DFloatIntersection(SPRect3DFloat rect, SPRect3DFloat other) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRect3DFloat SPRect3DFloatStandardize(SPRect3DFloat rect) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("getter:Rect3DFloat.standardized(self:)")));
static inline SPRect3DFloat SPRect3DFloatScaleBy(SPRect3DFloat rect, float x, float y, float z) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRect3DFloat SPRect3DFloatScaleBySize(SPRect3DFloat rect, SPSize3DFloat scale) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rect3DFloat.scaled(self:by:)")));
static inline SPRect3DFloat SPRect3DFloatScaleUniform(SPRect3DFloat rect, float scale) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rect3DFloat.uniformlyScaled(self:by:)")));
static inline SPRect3DFloat SPRect3DFloatRotateByQuaternion(SPRect3DFloat rect, simd_quatf quaternion) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rect3DFloat.rotated(self:by:)")));
static inline SPRect3DFloat SPRect3DFloatRotate(SPRect3DFloat rect, SPRotation3DFloat rotation) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rect3DFloat.rotated(self:by:)")));
static inline SPRect3DFloat SPRect3DFloatRotateAroundPoint(SPRect3DFloat rect, SPRotation3DFloat rotation, SPPoint3DFloat pivot) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rect3DFloat.rotated(self:by:around:)")));
static inline SPRect3DFloat SPRect3DFloatRotateByQuaternionAroundPoint(SPRect3DFloat rect, simd_quatf quaternion, SPPoint3DFloat pivot) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rect3DFloat.rotated(self:by:around:)")));
static inline SPRect3DFloat SPRect3DFloatTranslate(SPRect3DFloat rect, SPVector3DFloat offset) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rect3DFloat.translated(self:by:)")));
static inline SPRect3DFloat SPRect3DFloatApplyAffineTransform(SPRect3DFloat rect, SPAffineTransform3DFloat transform) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rect3DFloat.applying(self:_:)")));
static inline SPRect3DFloat SPRect3DFloatApplyProjectiveTransform(SPRect3DFloat rect, SPProjectiveTransform3DFloat transform) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rect3DFloat.applying(self:_:)")));
static inline SPRect3DFloat SPRect3DFloatUnapplyAffineTransform(SPRect3DFloat rect, SPAffineTransform3DFloat transform) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRect3DFloat SPRect3DFloatUnapplyProjectiveTransform(SPRect3DFloat rect, SPProjectiveTransform3DFloat transform) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRect3DFloat SPRect3DFloatShear(SPRect3DFloat rect, SPAxis shearAxis, float shearFactor0, float shearFactor1) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline bool SPRect3DFloatIntersectsRect(SPRect3DFloat rect, SPRect3DFloat other) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rect3DFloat.intersects(self:_:)")));
static inline bool SPRect3DFloatContainsRect(SPRect3DFloat rect, SPRect3DFloat other) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_name("Rect3DFloat.contains(self:_:)")));
static inline SPRect3DFloat SPRect3DFloatApplyPose(SPRect3DFloat rect, SPPose3DFloat pose) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRect3DFloat SPRect3DFloatUnapplyPose(SPRect3DFloat rect, SPPose3DFloat pose) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRect3DFloat SPRect3DFloatApplyScaledPose(SPRect3DFloat rect, SPScaledPose3DFloat pose) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPRect3DFloat SPRect3DFloatUnapplyScaledPose(SPRect3DFloat rect, SPScaledPose3DFloat pose) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
