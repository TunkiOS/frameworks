// Bodies that stop the program, for the functions named in placeholder-bodies.txt: the ones that
// the Swift overlay's protocol conformances call, which it can't be linked without.
// Written by Frameworks/Spatial/generate.py.
#pragma once

__attribute__((overloadable)) static inline SPAffineTransform3D SPAffineTransform3DConcatenation(SPAffineTransform3D t1, SPAffineTransform3D t2) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3DFloat SPAffineTransform3DFloatConcatenation(SPAffineTransform3DFloat t1, SPAffineTransform3DFloat t2) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPAffineTransform3DFloatIsIdentity(SPAffineTransform3DFloat transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPAffineTransform3DFloatIsRectilinear(SPAffineTransform3DFloat transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPAffineTransform3DFloatIsTranslation(SPAffineTransform3DFloat transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPAffineTransform3DFloatIsUniform(SPAffineTransform3DFloat transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3DFloat SPAffineTransform3DFloatMakeRotation(SPRotation3DFloat rotation) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3DFloat SPAffineTransform3DFloatMakeScale(SPSize3DFloat scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3DFloat SPAffineTransform3DFloatMakeTranslation(SPVector3DFloat offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3DFloat SPAffineTransform3DFloatRotate(SPAffineTransform3DFloat transform, SPRotation3DFloat rotation) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3DFloat SPAffineTransform3DFloatRotateByQuaternion(SPAffineTransform3DFloat transform, simd_quatf quaternion) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3DFloat SPAffineTransform3DFloatScaleBySize(SPAffineTransform3DFloat transform, SPSize3DFloat scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3DFloat SPAffineTransform3DFloatScaleUniform(SPAffineTransform3DFloat transform, float scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3DFloat SPAffineTransform3DFloatTranslate(SPAffineTransform3DFloat transform, SPVector3DFloat offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPAffineTransform3DIsIdentity(SPAffineTransform3D transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPAffineTransform3DIsRectilinear(SPAffineTransform3D transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPAffineTransform3DIsTranslation(SPAffineTransform3D transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPAffineTransform3DIsUniform(SPAffineTransform3D transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3D SPAffineTransform3DMakeRotation(SPRotation3D rotation) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3D SPAffineTransform3DMakeScale(SPSize3D scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3D SPAffineTransform3DMakeTranslation(SPSize3D translation) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3D SPAffineTransform3DMakeTranslation(SPVector3D offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3D SPAffineTransform3DRotate(SPAffineTransform3D transform, SPRotation3D rotation) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3D SPAffineTransform3DRotateByQuaternion(SPAffineTransform3D transform, simd_quatd quaternion) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3D SPAffineTransform3DScaleBySize(SPAffineTransform3D transform, SPSize3D scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3D SPAffineTransform3DScaleUniform(SPAffineTransform3D transform, double scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3D SPAffineTransform3DTranslate(SPAffineTransform3D transform, SPSize3D size) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPAffineTransform3D SPAffineTransform3DTranslate(SPAffineTransform3D transform, SPVector3D offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3D SPPoint3DApplyAffineTransform(SPPoint3D point, SPAffineTransform3D transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3D SPPoint3DApplyProjectiveTransform(SPPoint3D point, SPProjectiveTransform3D transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3D SPPoint3DClampToRect(SPPoint3D point, SPRect3D rect) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3DFloat SPPoint3DFloatApplyAffineTransform(SPPoint3DFloat point, SPAffineTransform3DFloat transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3DFloat SPPoint3DFloatApplyProjectiveTransform(SPPoint3DFloat point, SPProjectiveTransform3DFloat transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3DFloat SPPoint3DFloatClampToRect(SPPoint3DFloat point, SPRect3DFloat rect) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPPoint3DFloatIsFinite(SPPoint3DFloat point) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPPoint3DFloatIsNaN(SPPoint3DFloat point) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPPoint3DFloatIsZero(SPPoint3DFloat point) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3DFloat SPPoint3DFloatRotate(SPPoint3DFloat point, SPRotation3DFloat rotation) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3DFloat SPPoint3DFloatRotateByQuaternion(SPPoint3DFloat point, simd_quatf quaternion) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3DFloat SPPoint3DFloatTranslate(SPPoint3DFloat point, SPVector3DFloat offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3DFloat SPPoint3DFloatUnapplyAffineTransform(SPPoint3DFloat point, SPAffineTransform3DFloat transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3DFloat SPPoint3DFloatUnapplyProjectiveTransform(SPPoint3DFloat point, SPProjectiveTransform3DFloat transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPPoint3DIsFinite(SPPoint3D point) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPPoint3DIsNaN(SPPoint3D point) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPPoint3DIsZero(SPPoint3D point) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3D SPPoint3DRotate(SPPoint3D point, SPRotation3D rotation) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3D SPPoint3DRotateByQuaternion(SPPoint3D point, simd_quatd quaternion) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3D SPPoint3DTranslate(SPPoint3D point, SPSize3D offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3D SPPoint3DTranslate(SPPoint3D point, SPVector3D offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3D SPPoint3DUnapplyAffineTransform(SPPoint3D point, SPAffineTransform3D transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPPoint3D SPPoint3DUnapplyProjectiveTransform(SPPoint3D point, SPProjectiveTransform3D transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3D SPProjectiveTransform3DConcatenation(SPProjectiveTransform3D t1, SPProjectiveTransform3D t2) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3DFloat SPProjectiveTransform3DFloatConcatenation(SPProjectiveTransform3DFloat t1, SPProjectiveTransform3DFloat t2) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPProjectiveTransform3DFloatIsIdentity(SPProjectiveTransform3DFloat transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPProjectiveTransform3DFloatIsRectilinear(SPProjectiveTransform3DFloat transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPProjectiveTransform3DFloatIsTranslation(SPProjectiveTransform3DFloat transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPProjectiveTransform3DFloatIsUniform(SPProjectiveTransform3DFloat transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3DFloat SPProjectiveTransform3DFloatMakeRotation(SPRotation3DFloat rotation) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3DFloat SPProjectiveTransform3DFloatMakeScale(SPSize3DFloat scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3DFloat SPProjectiveTransform3DFloatMakeTranslation(SPVector3DFloat offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3DFloat SPProjectiveTransform3DFloatRotate(SPProjectiveTransform3DFloat transform, SPRotation3DFloat rotation) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3DFloat SPProjectiveTransform3DFloatRotateByQuaternion(SPProjectiveTransform3DFloat transform, simd_quatf quaternion) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3DFloat SPProjectiveTransform3DFloatScaleBySize(SPProjectiveTransform3DFloat transform, SPSize3DFloat scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3DFloat SPProjectiveTransform3DFloatScaleUniform(SPProjectiveTransform3DFloat transform, float scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3DFloat SPProjectiveTransform3DFloatTranslate(SPProjectiveTransform3DFloat transform, SPVector3DFloat offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPProjectiveTransform3DIsIdentity(SPProjectiveTransform3D transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPProjectiveTransform3DIsRectilinear(SPProjectiveTransform3D transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPProjectiveTransform3DIsTranslation(SPProjectiveTransform3D transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPProjectiveTransform3DIsUniform(SPProjectiveTransform3D transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3D SPProjectiveTransform3DMakeRotation(SPRotation3D rotation) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3D SPProjectiveTransform3DMakeScale(SPSize3D scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3D SPProjectiveTransform3DMakeTranslation(SPSize3D translation) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3D SPProjectiveTransform3DMakeTranslation(SPVector3D offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3D SPProjectiveTransform3DRotate(SPProjectiveTransform3D transform, SPRotation3D rotation) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3D SPProjectiveTransform3DRotateByQuaternion(SPProjectiveTransform3D transform, simd_quatd quaternion) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3D SPProjectiveTransform3DScaleBySize(SPProjectiveTransform3D transform, SPSize3D scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3D SPProjectiveTransform3DScaleUniform(SPProjectiveTransform3D transform, double scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3D SPProjectiveTransform3DTranslate(SPProjectiveTransform3D transform, SPSize3D size) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPProjectiveTransform3D SPProjectiveTransform3DTranslate(SPProjectiveTransform3D transform, SPVector3D offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRay3DFloat SPRay3DFloatTranslate(SPRay3DFloat ray, SPVector3DFloat offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRay3D SPRay3DTranslate(SPRay3D ray, SPVector3D offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRay3D SPRay3DTranslate(SPRay3D ray, SPSize3D offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3D SPRect3DApplyAffineTransform(SPRect3D rect, SPAffineTransform3D transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3D SPRect3DApplyProjectiveTransform(SPRect3D rect, SPProjectiveTransform3D transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPRect3DContainsPoint(SPRect3D rect, SPPoint3D other) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPRect3DContainsRect(SPRect3D rect, SPRect3D other) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3DFloat SPRect3DFloatApplyAffineTransform(SPRect3DFloat rect, SPAffineTransform3DFloat transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3DFloat SPRect3DFloatApplyProjectiveTransform(SPRect3DFloat rect, SPProjectiveTransform3DFloat transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPRect3DFloatContainsPoint(SPRect3DFloat rect, SPPoint3DFloat other) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPRect3DFloatContainsRect(SPRect3DFloat rect, SPRect3DFloat other) { __builtin_trap(); }
static inline bool SPRect3DFloatIsFinite(SPRect3DFloat rect) { __builtin_trap(); }
static inline bool SPRect3DFloatIsNaN(SPRect3DFloat rect) { __builtin_trap(); }
static inline bool SPRect3DFloatIsZero(SPRect3DFloat rect) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3DFloat SPRect3DFloatRotate(SPRect3DFloat rect, SPRotation3DFloat rotation) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3DFloat SPRect3DFloatRotateByQuaternion(SPRect3DFloat rect, simd_quatf quaternion) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3DFloat SPRect3DFloatScaleBySize(SPRect3DFloat rect, SPSize3DFloat scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3DFloat SPRect3DFloatScaleUniform(SPRect3DFloat rect, float scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3DFloat SPRect3DFloatTranslate(SPRect3DFloat rect, SPVector3DFloat offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3DFloat SPRect3DFloatUnion(SPRect3DFloat rect, SPRect3DFloat other) { __builtin_trap(); }
static inline bool SPRect3DIsFinite(SPRect3D rect) { __builtin_trap(); }
static inline bool SPRect3DIsNaN(SPRect3D rect) { __builtin_trap(); }
static inline bool SPRect3DIsZero(SPRect3D rect) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3D SPRect3DRotate(SPRect3D rect, SPRotation3D rotation) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3D SPRect3DRotateByQuaternion(SPRect3D rect, simd_quatd quaternion) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3D SPRect3DScaleBySize(SPRect3D rect, SPSize3D scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3D SPRect3DScaleUniform(SPRect3D rect, double scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3D SPRect3DTranslate(SPRect3D rect, SPSize3D offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3D SPRect3DTranslate(SPRect3D rect, SPVector3D offset) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPRect3D SPRect3DUnion(SPRect3D rect, SPRect3D other) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPSize3D SPSize3DApplyAffineTransform(SPSize3D size, SPAffineTransform3D transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPSize3D SPSize3DApplyProjectiveTransform(SPSize3D size, SPProjectiveTransform3D transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPSize3DContainsPoint(SPSize3D size, SPPoint3D other) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPSize3DContainsSize(SPSize3D size, SPSize3D other) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPSize3DFloat SPSize3DFloatApplyAffineTransform(SPSize3DFloat size, SPAffineTransform3DFloat transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPSize3DFloat SPSize3DFloatApplyProjectiveTransform(SPSize3DFloat size, SPProjectiveTransform3DFloat transform) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPSize3DFloatContainsPoint(SPSize3DFloat size, SPPoint3DFloat other) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPSize3DFloatContainsSize(SPSize3DFloat size, SPSize3DFloat other) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPSize3DFloatIsFinite(SPSize3DFloat size) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPSize3DFloatIsNaN(SPSize3DFloat size) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPSize3DFloatIsZero(SPSize3DFloat size) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPSize3DFloat SPSize3DFloatRotate(SPSize3DFloat size, SPRotation3DFloat rotation) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPSize3DFloat SPSize3DFloatRotateByQuaternion(SPSize3DFloat size, simd_quatf quaternion) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPSize3DFloat SPSize3DFloatScaleBySize(SPSize3DFloat size, SPSize3DFloat scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPSize3DFloat SPSize3DFloatScaleUniform(SPSize3DFloat size, float scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPSize3DFloat SPSize3DFloatUnion(SPSize3DFloat size, SPSize3DFloat other) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPSize3DIsFinite(SPSize3D size) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPSize3DIsNaN(SPSize3D size) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPSize3DIsZero(SPSize3D size) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPSize3D SPSize3DRotate(SPSize3D size, SPRotation3D rotation) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPSize3D SPSize3DRotateByQuaternion(SPSize3D size, simd_quatd quaternion) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPSize3D SPSize3DScaleBySize(SPSize3D size, SPSize3D scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPSize3D SPSize3DScaleUniform(SPSize3D size, double scale) { __builtin_trap(); }
__attribute__((overloadable)) static inline SPSize3D SPSize3DUnion(SPSize3D size, SPSize3D other) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPVector3DFloatIsFinite(SPVector3DFloat vector) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPVector3DFloatIsNaN(SPVector3DFloat vector) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPVector3DFloatIsZero(SPVector3DFloat vector) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPVector3DIsFinite(SPVector3D vector) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPVector3DIsNaN(SPVector3D vector) { __builtin_trap(); }
__attribute__((overloadable)) static inline bool SPVector3DIsZero(SPVector3D vector) { __builtin_trap(); }
