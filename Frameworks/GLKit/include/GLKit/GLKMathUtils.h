#pragma once
#include <os/availability.h>
#include <math.h>
#include <stdbool.h>
#include <GLKit/GLKMathTypes.h>
#ifdef __OBJC__
#include <Foundation/Foundation.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

GLKVector3 GLKMathProject(GLKVector3 object, GLKMatrix4 model, GLKMatrix4 projection, int * _Nonnull viewport);
#else
GLKVector3 GLKMathProject(GLKVector3 object, GLKMatrix4 model, GLKMatrix4 projection, int *viewport);
#endif
#ifdef __OBJC__
GLKVector3 GLKMathUnproject(GLKVector3 window, GLKMatrix4 model, GLKMatrix4 projection, int * _Nonnull viewport, bool * _Nullable success);
#else
GLKVector3 GLKMathUnproject(GLKVector3 window, GLKMatrix4 model, GLKMatrix4 projection, int *viewport, bool * _Nullable success);
#endif
#ifdef __OBJC__
NSString * _Nonnull NSStringFromGLKMatrix2(GLKMatrix2 matrix);
NSString * _Nonnull NSStringFromGLKMatrix3(GLKMatrix3 matrix);
NSString * _Nonnull NSStringFromGLKMatrix4(GLKMatrix4 matrix);
NSString * _Nonnull NSStringFromGLKVector2(GLKVector2 vector);
NSString * _Nonnull NSStringFromGLKVector3(GLKVector3 vector);
NSString * _Nonnull NSStringFromGLKVector4(GLKVector4 vector);
NSString * _Nonnull NSStringFromGLKQuaternion(GLKQuaternion quaternion);
#endif

#ifdef __cplusplus
}
#endif
