#pragma once
#include <os/availability.h>
#include <Spatial/Structures.h>
#include <Spatial/SPAffineTransform3D.h>
#include <Spatial/SPProjectiveTransform3D.h>
#include <Spatial/SPPoint3D.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPVector3D SPVector3DMakeWithRotationAxis(SPRotationAxis3D axis) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DMakeWithSize(SPSize3D size) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DMakeWithPoint(SPPoint3D point) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPVector3DEqualToVector(SPVector3D vector1, SPVector3D vector2) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DScaleBy(SPVector3D vector, double x, double y, double z) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DApplyAffineTransform(SPVector3D vector, SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DApplyProjectiveTransform(SPVector3D vector, SPProjectiveTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DUnapplyAffineTransform(SPVector3D vector, SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DUnapplyProjectiveTransform(SPVector3D vector, SPProjectiveTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPRotation3D SPVector3DRotationToVector(SPVector3D vector, SPVector3D other) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DShear(SPVector3D vector, SPAxis shearAxis, double shearFactor0, double shearFactor1) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DScaleBySize(SPVector3D vector, SPSize3D scale) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DScaleUniform(SPVector3D vector, double scale) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DRotate(SPVector3D vector, SPRotation3D rotation) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DRotateByQuaternion(SPVector3D vector, simd_quatd quaternion) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline double SPVector3DDotProduct(SPVector3D x, SPVector3D y) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DCrossProduct(SPVector3D x, SPVector3D y) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DNormalize(SPVector3D x) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DProject(SPVector3D x, SPVector3D y) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DReflect(SPVector3D x, SPVector3D y) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline double SPVector3DLength(SPVector3D x) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline double SPVector3DLengthSquared(SPVector3D x) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DApplyPose(SPVector3D vector, SPPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DUnapplyPose(SPVector3D vector, SPPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DApplyScaledPose(SPVector3D vector, SPScaledPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DUnapplyScaledPose(SPVector3D vector, SPScaledPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DMakeWithSphericalCoordinates(SPSphericalCoordinates3D coords) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DLerp(SPVector3D from, SPVector3D to, SPVector3D t) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));
static inline SPVector3D SPVector3DSmoothstep(SPVector3D edge0, SPVector3D edge1, SPVector3D x) __attribute__((overloadable)) API_AVAILABLE(macos(26.0), ios(26.0), watchos(26.0), tvos(26.0), visionos(26.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
