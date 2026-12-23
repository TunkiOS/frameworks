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

/// Where a point of a scene is in a viewport of x, y, width and height, with its depth from 0 to 1.
GLKVector3 GLKMathProject(GLKVector3 object, GLKMatrix4 model, GLKMatrix4 projection, int * _Nonnull viewport);
#else
/// Where a point of a scene is in a viewport of x, y, width and height, with its depth from 0 to 1.
GLKVector3 GLKMathProject(GLKVector3 object, GLKMatrix4 model, GLKMatrix4 projection, int *viewport);
#endif
#ifdef __OBJC__
/// Which point of a scene is at a place of a viewport. Success is false when the matrices have no inverse.
GLKVector3 GLKMathUnproject(GLKVector3 window, GLKMatrix4 model, GLKMatrix4 projection, int * _Nonnull viewport, bool * _Nullable success);
#else
/// Which point of a scene is at a place of a viewport. Success is false when the matrices have no inverse.
GLKVector3 GLKMathUnproject(GLKVector3 window, GLKMatrix4 model, GLKMatrix4 projection, int *viewport, bool * _Nullable success);
#endif
#ifdef __OBJC__
/// The columns of a matrix, each in braces.
NSString * _Nonnull NSStringFromGLKMatrix2(GLKMatrix2 matrix);
/// The columns of a matrix, each in braces.
NSString * _Nonnull NSStringFromGLKMatrix3(GLKMatrix3 matrix);
/// The columns of a matrix, each in braces.
NSString * _Nonnull NSStringFromGLKMatrix4(GLKMatrix4 matrix);
/// The numbers of a vector in braces.
NSString * _Nonnull NSStringFromGLKVector2(GLKVector2 vector);
/// The numbers of a vector in braces.
NSString * _Nonnull NSStringFromGLKVector3(GLKVector3 vector);
/// The numbers of a vector in braces.
NSString * _Nonnull NSStringFromGLKVector4(GLKVector4 vector);
/// The vector part in braces, and the scalar.
NSString * _Nonnull NSStringFromGLKQuaternion(GLKQuaternion quaternion);
#endif

#ifdef __cplusplus
}
#endif
