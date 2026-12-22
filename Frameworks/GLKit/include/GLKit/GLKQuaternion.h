#pragma once
#include <os/availability.h>
#include <stddef.h>
#include <math.h>
#include <GLKit/GLKMathTypes.h>
#include <GLKit/GLKVector3.h>
#include <GLKit/GLKVector4.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const GLKQuaternion GLKQuaternionIdentity;
GLKQuaternion GLKQuaternionMakeWithMatrix3(GLKMatrix3 matrix);
GLKQuaternion GLKQuaternionMakeWithMatrix4(GLKMatrix4 matrix);
float GLKQuaternionAngle(GLKQuaternion quaternion);
GLKVector3 GLKQuaternionAxis(GLKQuaternion quaternion);
GLKQuaternion GLKQuaternionSlerp(GLKQuaternion quaternionStart, GLKQuaternion quaternionEnd, float t);
void GLKQuaternionRotateVector3Array(GLKQuaternion quaternion, GLKVector3 * _Nonnull vectors, size_t vectorCount);
void GLKQuaternionRotateVector4Array(GLKQuaternion quaternion, GLKVector4 * _Nonnull vectors, size_t vectorCount);

#ifdef __cplusplus
}
#endif
