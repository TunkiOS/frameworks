#pragma once
#include <os/availability.h>
#include <Spatial/Structures.h>
#include <Spatial/SPRotation3D.h>

#ifdef __cplusplus
extern "C" {
#endif

static inline SPAffineTransform3D SPAffineTransform3DMakeWith4x3Matrix(simd_double4x3 matrix) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("AffineTransform3D.init(_:)")));
static inline SPAffineTransform3D SPAffineTransform3DMakeWith4x4Matrix(simd_double4x4 matrix) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPAffineTransform3D SPAffineTransform3DMakeWithTruncated4x4Matrix(simd_double4x4 matrix) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_name("AffineTransform3D.init(truncating:)")));
static inline SPAffineTransform3D SPAffineTransform3DMakeWithProjective(SPProjectiveTransform3D transform) __attribute__((overloadable)) API_DEPRECATED("No longer supported.", macos(13.0, 15.0), ios(16.0, 18.0), watchos(9.0, 11.0), tvos(16.0, 18.0)) __attribute__((swift_private));
static inline SPAffineTransform3D SPAffineTransform3DMakeWithTruncatedProjective(SPProjectiveTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(14.0), ios(17.0), watchos(10.0), tvos(17.0)) __attribute__((swift_name("AffineTransform3D.init(truncating:)")));
static inline SPAffineTransform3D SPAffineTransform3DMakeScale(SPSize3D scale) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("AffineTransform3D.init(scale:)")));
static inline SPAffineTransform3D SPAffineTransform3DMakeRotation(SPRotation3D rotation) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("AffineTransform3D.init(rotation:)")));
static inline SPAffineTransform3D SPAffineTransform3DMakeTranslation(SPSize3D translation) __attribute__((overloadable)) API_DEPRECATED("No longer supported.", macos(13.0, 13.0), ios(16.0, 16.0), watchos(9.0, 9.0), tvos(16.0, 16.0)) __attribute__((swift_private));
static inline SPAffineTransform3D SPAffineTransform3DMakeTranslation(SPVector3D offset) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("AffineTransform3D.init(translation:)")));
static inline SPAffineTransform3D SPAffineTransform3DMake(SPSize3D scale, SPRotation3D rotation, SPSize3D translation) __attribute__((overloadable)) API_DEPRECATED("No longer supported.", macos(13.0, 13.0), ios(16.0, 16.0), watchos(9.0, 9.0), tvos(16.0, 16.0)) __attribute__((swift_private));
static inline SPAffineTransform3D SPAffineTransform3DMake(SPSize3D scale, SPRotation3D rotation, SPVector3D translation) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPAffineTransform3D SPAffineTransform3DMakeShear(SPAxis shearAxis, double shearFactor0, double shearFactor1) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline simd_double3x3 SPAffineTransform3DGet3x3Matrix(SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:AffineTransform3D.matrix3x3(self:)")));
static inline simd_double4x4 SPAffineTransform3DGet4x4Matrix(SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:AffineTransform3D.matrix4x4(self:)")));
static inline bool SPAffineTransform3DIsInvertible(SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:AffineTransform3D.isInvertible(self:)")));
static inline bool SPAffineTransform3DIsValid(SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPAffineTransform3DIsTranslation(SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:AffineTransform3D.isTranslation(self:)")));
static inline bool SPAffineTransform3DIsIdentity(SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:AffineTransform3D.isIdentity(self:)")));
static inline bool SPAffineTransform3DIsUniform(SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:AffineTransform3D.isUniform(self:)")));
static inline bool SPAffineTransform3DIsUniformOverDimensions(SPAffineTransform3D transform, SPAxis dimensionFlags) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPAffineTransform3DIsRectilinear(SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:AffineTransform3D.isRectilinear(self:)")));
static inline SPAffineTransform3D SPAffineTransform3DInverted(SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPAffineTransform3D SPAffineTransform3DConcatenation(SPAffineTransform3D t1, SPAffineTransform3D t2) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("AffineTransform3D.concatenating(self:_:)")));
static inline SPSize3D SPAffineTransform3DGetScale(SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("getter:AffineTransform3D.scale(self:)")));
static inline SPRotation3D SPAffineTransform3DGetRotation(SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPAffineTransform3DGetTranslation(SPAffineTransform3D transform) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPVector3D SPAffineTransform3DGetOffset(SPAffineTransform3D transform) __attribute__((overloadable)) API_DEPRECATED("No longer supported.", macos(13.0, 13.0), ios(16.0, 16.0), watchos(9.0, 9.0), tvos(16.0, 16.0)) __attribute__((swift_private));
static inline void SPAffineTransform3DSetOffset(SPAffineTransform3D *transform, SPVector3D offset) __attribute__((overloadable)) API_DEPRECATED("No longer supported.", macos(13.0, 13.0), ios(16.0, 16.0), watchos(9.0, 9.0), tvos(16.0, 16.0)) __attribute__((swift_private));
static inline void SPAffineTransform3DSetTranslation(SPAffineTransform3D *transform, SPVector3D offset) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline bool SPAffineTransform3DAlmostEqualToTransform(SPAffineTransform3D t1, SPAffineTransform3D t2) __attribute__((overloadable)) __attribute__((swift_private)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));
static inline bool SPAffineTransform3DAlmostEqualToTransform(SPAffineTransform3D t1, SPAffineTransform3D t2, double tolerance) __attribute__((overloadable)) __attribute__((swift_private)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0));
static inline SPAffineTransform3D SPAffineTransform3DScaleBy(SPAffineTransform3D transform, double x, double y, double z) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPAffineTransform3D SPAffineTransform3DScaleBySize(SPAffineTransform3D transform, SPSize3D scale) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("AffineTransform3D.scaled(self:by:)")));
static inline SPAffineTransform3D SPAffineTransform3DScaleUniform(SPAffineTransform3D transform, double scale) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("AffineTransform3D.uniformlyScaled(self:by:)")));
static inline SPAffineTransform3D SPAffineTransform3DRotate(SPAffineTransform3D transform, SPRotation3D rotation) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("AffineTransform3D.rotated(self:by:)")));
static inline SPAffineTransform3D SPAffineTransform3DRotateByQuaternion(SPAffineTransform3D transform, simd_quatd quaternion) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("AffineTransform3D.rotated(self:by:)")));
static inline SPAffineTransform3D SPAffineTransform3DTranslate(SPAffineTransform3D transform, SPSize3D size) __attribute__((overloadable)) API_DEPRECATED("No longer supported.", macos(13.0, 13.0), ios(16.0, 16.0), watchos(9.0, 9.0), tvos(16.0, 16.0)) __attribute__((swift_private));
static inline SPAffineTransform3D SPAffineTransform3DTranslate(SPAffineTransform3D transform, SPVector3D offset) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_name("AffineTransform3D.translated(self:by:)")));
static inline SPAffineTransform3D SPAffineTransform3DFlip(SPAffineTransform3D transform, SPAxis flipAxis) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPAffineTransform3D SPAffineTransform3DShear(SPAffineTransform3D transform, SPAxis shearAxis, double shearFactor0, double shearFactor1) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPAffineTransform3D SPAffineTransform3DMakeWithPose(SPPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(13.0), ios(16.0), watchos(9.0), tvos(16.0)) __attribute__((swift_private));
static inline SPAffineTransform3D SPAffineTransform3DMakeWithScaledPose(SPScaledPose3D pose) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));
static inline SPAffineTransform3D SPAffineTransform3DChangeBasis(SPAffineTransform3D transform, SPAffineTransform3D from, SPAffineTransform3D to) __attribute__((overloadable)) API_AVAILABLE(macos(15.0), ios(18.0), watchos(11.0), tvos(18.0)) __attribute__((swift_private));

#ifdef __cplusplus
}
#endif
