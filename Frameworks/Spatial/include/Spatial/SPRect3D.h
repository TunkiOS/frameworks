#pragma once
#include <os/availability.h>
#include <Spatial/Structures.h>
#include <Spatial/SPAffineTransform3D.h>
#include <Spatial/SPProjectiveTransform3D.h>
#include <Spatial/SPPoint3D.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPRect3D SPRect3DMakeAtOrigin(SPPoint3D origin, SPSize3D size) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.init(origin:size:)")));
static inline SPRect3D SPRect3DMakeAtCenter(SPPoint3D center, SPSize3D size) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.init(center:size:)")));
static inline SPRect3D SPRect3DMakeAtOriginWithVector(simd_double3 origin, simd_double3 size) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRect3D SPRect3DMakeAtOriginWithVector(SPVector3D origin, SPVector3D size) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRect3D SPRect3DMakeAtCenterWithVector(simd_double3 center, simd_double3 size) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRect3D SPRect3DMakeAtCenterWithVector(SPVector3D center, SPVector3D size) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPoint3D SPPoint3DClampToRect(SPPoint3D point, SPRect3D rect) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Point3D.clamped(self:to:)")));
static inline bool SPRect3DContainsAnyPoint(SPRect3D rect, const SPPoint3D *points, int pointCount) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPRect3DContainsPoint(SPRect3D rect, SPPoint3D other) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.contains(self:point:)")));
static inline SPRect3D SPRect3DMakeBoundingFromPoints(SPPoint3D points[], int pointCount) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline void SPRect3DGetCornerPoints(SPRect3D rect, SPPoint3D points[]) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPPoint3D SPRect3DGetCenter(SPRect3D rect) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Rect3D.center(self:)")));
static inline bool SPRect3DIsEmpty(SPRect3D rect) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Rect3D.isEmpty(self:)")));
static inline double SPRect3DDistanceToRect(SPRect3D rect, SPRect3D other) API_DEPRECATED("No longer supported.", macos(13.0, 13.0), ios(16.0, 16.0), watchos(9.0, 9.0), tvos(16.0, 16.0)) __attribute__((swift_private));
static inline double SPRect3DDistanceBetweenOrigins(SPRect3D rect, SPRect3D other) API_DEPRECATED("No longer supported.", macos(13.0, 13.0), ios(16.0, 16.0), watchos(9.0, 9.0), tvos(16.0, 16.0)) __attribute__((swift_private));
static inline SPRotation3D SPRect3DRotationToRect(SPRect3D rect, SPRect3D other) API_DEPRECATED("No longer supported.", macos(13.0, 13.0), ios(16.0, 16.0), watchos(9.0, 9.0), tvos(16.0, 16.0)) __attribute__((swift_private));
static inline SPPoint3D SPRect3DGetMinimum(SPRect3D rect) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Rect3D.min(self:)")));
static inline SPPoint3D SPRect3DGetMaximum(SPRect3D rect) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Rect3D.max(self:)")));
static inline bool SPRect3DEqualToRect(SPRect3D rect1, SPRect3D rect2) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRect3D SPRect3DIntegral(SPRect3D rect) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Rect3D.integral(self:)")));
static inline SPRect3D SPRect3DInset(SPRect3D rect, SPSize3D dXYZ) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.inset(self:by:)")));
static inline SPRect3D SPRect3DUnion(SPRect3D rect, SPRect3D other) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.union(self:_:)")));
static inline SPRect3D SPRect3DIntersection(SPRect3D rect, SPRect3D other) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRect3D SPRect3DStandardize(SPRect3D rect) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:Rect3D.standardized(self:)")));
static inline SPRect3D SPRect3DScaleBy(SPRect3D rect, double x, double y, double z) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRect3D SPRect3DScaleBySize(SPRect3D rect, SPSize3D scale) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.scaled(self:by:)")));
static inline SPRect3D SPRect3DScaleUniform(SPRect3D rect, double scale) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.uniformlyScaled(self:by:)")));
static inline SPRect3D SPRect3DRotateByQuaternion(SPRect3D rect, simd_quatd quaternion) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.rotated(self:by:)")));
static inline SPRect3D SPRect3DRotate(SPRect3D rect, SPRotation3D rotation) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.rotated(self:by:)")));
static inline SPRect3D SPRect3DRotateAroundPoint(SPRect3D rect, SPRotation3D rotation, SPPoint3D pivot) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.rotated(self:by:around:)")));
static inline SPRect3D SPRect3DRotateByQuaternionAroundPoint(SPRect3D rect, simd_quatd quaternion, SPPoint3D pivot) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.rotated(self:by:around:)")));
static inline SPRect3D SPRect3DTranslate(SPRect3D rect, SPSize3D offset) __attribute__((overloadable)) API_DEPRECATED("No longer supported.", macos(13.0, 13.0), ios(16.0, 16.0), watchos(9.0, 9.0), tvos(16.0, 16.0)) __attribute__((swift_private));
static inline SPRect3D SPRect3DTranslate(SPRect3D rect, SPVector3D offset) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.translated(self:by:)")));
static inline SPRect3D SPRect3DApplyAffineTransform(SPRect3D rect, SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.applying(self:_:)")));
static inline SPRect3D SPRect3DApplyProjectiveTransform(SPRect3D rect, SPProjectiveTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.applying(self:_:)")));
static inline SPRect3D SPRect3DUnapplyAffineTransform(SPRect3D rect, SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRect3D SPRect3DUnapplyProjectiveTransform(SPRect3D rect, SPProjectiveTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRect3D SPRect3DShear(SPRect3D rect, SPAxis shearAxis, double shearFactor0, double shearFactor1) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPRect3DIntersectsRect(SPRect3D rect, SPRect3D other) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.intersects(self:_:)")));
static inline bool SPRect3DContainsRect(SPRect3D rect, SPRect3D other) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Rect3D.contains(self:_:)")));
static inline SPRect3D SPRect3DApplyPose(SPRect3D rect, SPPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRect3D SPRect3DUnapplyPose(SPRect3D rect, SPPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRect3D SPRect3DApplyScaledPose(SPRect3D rect, SPScaledPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));
static inline SPRect3D SPRect3DUnapplyScaledPose(SPRect3D rect, SPScaledPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
