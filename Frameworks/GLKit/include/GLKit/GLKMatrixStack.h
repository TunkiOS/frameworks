#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <GLKit/GLKMathTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) _GLKMatrixStack;
typedef struct _GLKMatrixStack *GLKMatrixStackRef;
GLKMatrixStackRef _Nullable GLKMatrixStackCreate(CFAllocatorRef _Nullable alloc);
CFTypeID GLKMatrixStackGetTypeID(void);
void GLKMatrixStackPush(GLKMatrixStackRef _Nonnull stack);
void GLKMatrixStackPop(GLKMatrixStackRef _Nonnull stack);
int GLKMatrixStackSize(GLKMatrixStackRef _Nonnull stack);
void GLKMatrixStackLoadMatrix4(GLKMatrixStackRef _Nonnull stack, GLKMatrix4 matrix);
GLKMatrix4 GLKMatrixStackGetMatrix4(GLKMatrixStackRef _Nonnull stack);
GLKMatrix3 GLKMatrixStackGetMatrix3(GLKMatrixStackRef _Nonnull stack);
GLKMatrix2 GLKMatrixStackGetMatrix2(GLKMatrixStackRef _Nonnull stack);
GLKMatrix4 GLKMatrixStackGetMatrix4Inverse(GLKMatrixStackRef _Nonnull stack);
GLKMatrix4 GLKMatrixStackGetMatrix4InverseTranspose(GLKMatrixStackRef _Nonnull stack);
GLKMatrix3 GLKMatrixStackGetMatrix3Inverse(GLKMatrixStackRef _Nonnull stack);
GLKMatrix3 GLKMatrixStackGetMatrix3InverseTranspose(GLKMatrixStackRef _Nonnull stack);
void GLKMatrixStackMultiplyMatrix4(GLKMatrixStackRef _Nonnull stack, GLKMatrix4 matrix);
void GLKMatrixStackMultiplyMatrixStack(GLKMatrixStackRef _Nonnull stackLeft, GLKMatrixStackRef _Nonnull stackRight);
void GLKMatrixStackTranslate(GLKMatrixStackRef _Nonnull stack, float tx, float ty, float tz);
void GLKMatrixStackTranslateWithVector3(GLKMatrixStackRef _Nonnull stack, GLKVector3 translationVector);
void GLKMatrixStackTranslateWithVector4(GLKMatrixStackRef _Nonnull stack, GLKVector4 translationVector);
void GLKMatrixStackScale(GLKMatrixStackRef _Nonnull stack, float sx, float sy, float sz);
void GLKMatrixStackScaleWithVector3(GLKMatrixStackRef _Nonnull stack, GLKVector3 scaleVector);
void GLKMatrixStackScaleWithVector4(GLKMatrixStackRef _Nonnull stack, GLKVector4 scaleVector);
void GLKMatrixStackRotate(GLKMatrixStackRef _Nonnull stack, float radians, float x, float y, float z);
void GLKMatrixStackRotateWithVector3(GLKMatrixStackRef _Nonnull stack, float radians, GLKVector3 axisVector);
void GLKMatrixStackRotateWithVector4(GLKMatrixStackRef _Nonnull stack, float radians, GLKVector4 axisVector);
void GLKMatrixStackRotateX(GLKMatrixStackRef _Nonnull stack, float radians);
void GLKMatrixStackRotateY(GLKMatrixStackRef _Nonnull stack, float radians);
void GLKMatrixStackRotateZ(GLKMatrixStackRef _Nonnull stack, float radians);

#ifdef __cplusplus
}
#endif
