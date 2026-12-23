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

/// The quaternion that turns nothing.
extern const GLKQuaternion GLKQuaternionIdentity;
/// The rotation of a matrix.
GLKQuaternion GLKQuaternionMakeWithMatrix3(GLKMatrix3 matrix);
/// The rotation in the first three rows and columns of a matrix.
GLKQuaternion GLKQuaternionMakeWithMatrix4(GLKMatrix4 matrix);
/// How far a quaternion turns, in radians.
float GLKQuaternionAngle(GLKQuaternion quaternion);
/// What a quaternion turns around.
GLKVector3 GLKQuaternionAxis(GLKQuaternion quaternion);
/// A rotation between two on the shorter way: the first one for 0, the second for 1.
GLKQuaternion GLKQuaternionSlerp(GLKQuaternion quaternionStart, GLKQuaternion quaternionEnd, float t);
/// Turns vectors in place.
void GLKQuaternionRotateVector3Array(GLKQuaternion quaternion, GLKVector3 * _Nonnull vectors, size_t vectorCount);
/// Turns the first three numbers of vectors in place.
void GLKQuaternionRotateVector4Array(GLKQuaternion quaternion, GLKVector4 * _Nonnull vectors, size_t vectorCount);

#ifdef __cplusplus
}
#endif
