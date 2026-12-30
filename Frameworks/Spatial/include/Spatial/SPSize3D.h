#pragma once
#include <os/availability.h>
#include <Spatial/Structures.h>
#include <Spatial/SPRect3D.h>
#include <Spatial/SPAffineTransform3D.h>
#include <Spatial/SPProjectiveTransform3D.h>
#include <math.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPSize3D SPSize3DMakeWithVector(SPVector3D xyz) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPSize3D SPSize3DMakeWithPoint(SPPoint3D point) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline simd_double3 SPSize3DGetVector(SPSize3D size) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPSize3DEqualToSize(SPSize3D size1, SPSize3D size2) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPSize3D SPSize3DScaleBy(SPSize3D size, double x, double y, double z) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPSize3D SPSize3DScaleBySize(SPSize3D size, SPSize3D scale) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Size3D.scaled(self:by:)")));
static inline SPSize3D SPSize3DScaleUniform(SPSize3D size, double scale) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Size3D.uniformlyScaled(self:by:)")));
static inline SPSize3D SPSize3DRotate(SPSize3D size, SPRotation3D rotation) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Size3D.rotated(self:by:)")));
static inline SPSize3D SPSize3DRotateByQuaternion(SPSize3D size, simd_quatd quaternion) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Size3D.rotated(self:by:)")));
static inline SPSize3D SPSize3DApplyAffineTransform(SPSize3D size, SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Size3D.applying(self:_:)")));
static inline SPSize3D SPSize3DApplyProjectiveTransform(SPSize3D size, SPProjectiveTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Size3D.applying(self:_:)")));
static inline SPSize3D SPSize3DUnapplyAffineTransform(SPSize3D size, SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPSize3D SPSize3DUnapplyProjectiveTransform(SPSize3D size, SPProjectiveTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPSize3D SPSize3DShear(SPSize3D size, SPAxis shearAxis, double shearFactor0, double shearFactor1) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPSize3D SPSize3DUnion(SPSize3D size, SPSize3D other) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Size3D.union(self:_:)")));
static inline SPSize3D SPSize3DIntersection(SPSize3D size, SPSize3D other) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPSize3DContainsSize(SPSize3D size, SPSize3D other) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Size3D.contains(self:_:)")));
static inline bool SPSize3DContainsPoint(SPSize3D size, SPPoint3D other) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("Size3D.contains(self:point:)")));
static inline bool SPSize3DContainsAnyPoint(SPSize3D size, const SPPoint3D *points, int pointCount) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPSize3D SPSize3DApplyPose(SPSize3D size, SPPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPSize3D SPSize3DUnapplyPose(SPSize3D size, SPPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPSize3D SPSize3DApplyScaledPose(SPSize3D size, SPScaledPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));
static inline SPSize3D SPSize3DUnapplyScaledPose(SPSize3D size, SPScaledPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
