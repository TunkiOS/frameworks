#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <GLKit/GLKMathTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) _GLKMatrixStack;
/// A stack of 4 by 4 matrices, whose top one is worked with.
typedef struct _GLKMatrixStack *GLKMatrixStackRef;
/// A stack with the identity on it.
GLKMatrixStackRef _Nullable GLKMatrixStackCreate(CFAllocatorRef _Nullable alloc);
/// The Core Foundation type of matrix stacks.
CFTypeID GLKMatrixStackGetTypeID(void);
/// Puts the top matrix on the stack once more.
void GLKMatrixStackPush(GLKMatrixStackRef _Nonnull stack);
/// Takes the top matrix away, unless it is the only one.
void GLKMatrixStackPop(GLKMatrixStackRef _Nonnull stack);
/// How many matrices there are.
int GLKMatrixStackSize(GLKMatrixStackRef _Nonnull stack);
/// Replaces the top matrix.
void GLKMatrixStackLoadMatrix4(GLKMatrixStackRef _Nonnull stack, GLKMatrix4 matrix);
/// The top matrix.
GLKMatrix4 GLKMatrixStackGetMatrix4(GLKMatrixStackRef _Nonnull stack);
/// Its first three rows and columns.
GLKMatrix3 GLKMatrixStackGetMatrix3(GLKMatrixStackRef _Nonnull stack);
/// Its first two rows and columns.
GLKMatrix2 GLKMatrixStackGetMatrix2(GLKMatrixStackRef _Nonnull stack);
/// The inverse of the top matrix.
GLKMatrix4 GLKMatrixStackGetMatrix4Inverse(GLKMatrixStackRef _Nonnull stack);
/// The inverse of the top matrix with rows and columns exchanged.
GLKMatrix4 GLKMatrixStackGetMatrix4InverseTranspose(GLKMatrixStackRef _Nonnull stack);
/// The inverse of its first three rows and columns.
GLKMatrix3 GLKMatrixStackGetMatrix3Inverse(GLKMatrixStackRef _Nonnull stack);
/// The same of the first three rows and columns, which is what normals are turned with.
GLKMatrix3 GLKMatrixStackGetMatrix3InverseTranspose(GLKMatrixStackRef _Nonnull stack);
/// Multiplies the top matrix by another, on the right.
void GLKMatrixStackMultiplyMatrix4(GLKMatrixStackRef _Nonnull stack, GLKMatrix4 matrix);
/// Multiplies the top matrix by the top one of another stack.
void GLKMatrixStackMultiplyMatrixStack(GLKMatrixStackRef _Nonnull stackLeft, GLKMatrixStackRef _Nonnull stackRight);
/// Moves what is drawn after.
void GLKMatrixStackTranslate(GLKMatrixStackRef _Nonnull stack, float tx, float ty, float tz);
/// Moves what is drawn after.
void GLKMatrixStackTranslateWithVector3(GLKMatrixStackRef _Nonnull stack, GLKVector3 translationVector);
/// Moves what is drawn after.
void GLKMatrixStackTranslateWithVector4(GLKMatrixStackRef _Nonnull stack, GLKVector4 translationVector);
/// Scales what is drawn after.
void GLKMatrixStackScale(GLKMatrixStackRef _Nonnull stack, float sx, float sy, float sz);
/// Scales what is drawn after.
void GLKMatrixStackScaleWithVector3(GLKMatrixStackRef _Nonnull stack, GLKVector3 scaleVector);
/// Scales what is drawn after.
void GLKMatrixStackScaleWithVector4(GLKMatrixStackRef _Nonnull stack, GLKVector4 scaleVector);
/// Turns what is drawn after around an axis, in radians.
void GLKMatrixStackRotate(GLKMatrixStackRef _Nonnull stack, float radians, float x, float y, float z);
/// Turns what is drawn after around an axis, in radians.
void GLKMatrixStackRotateWithVector3(GLKMatrixStackRef _Nonnull stack, float radians, GLKVector3 axisVector);
/// Turns what is drawn after around an axis, in radians.
void GLKMatrixStackRotateWithVector4(GLKMatrixStackRef _Nonnull stack, float radians, GLKVector4 axisVector);
/// Turns what is drawn after around an axis of the coordinates, in radians.
void GLKMatrixStackRotateX(GLKMatrixStackRef _Nonnull stack, float radians);
/// Turns what is drawn after around an axis of the coordinates, in radians.
void GLKMatrixStackRotateY(GLKMatrixStackRef _Nonnull stack, float radians);
/// Turns what is drawn after around an axis of the coordinates, in radians.
void GLKMatrixStackRotateZ(GLKMatrixStackRef _Nonnull stack, float radians);

#ifdef __cplusplus
}
#endif
