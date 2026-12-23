#pragma once
#include <os/availability.h>
#include <stddef.h>
#include <stdbool.h>
#include <string.h>
#include <math.h>
#include <GLKit/GLKMathTypes.h>
#include <GLKit/GLKVector3.h>
#include <GLKit/GLKQuaternion.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The matrix that changes nothing.
extern const GLKMatrix3 GLKMatrix3Identity;
/// The inverse, or the identity when there is none.
GLKMatrix3 GLKMatrix3Invert(GLKMatrix3 matrix, bool *isInvertible);
/// The inverse with rows and columns exchanged, or the identity when there is none.
GLKMatrix3 GLKMatrix3InvertAndTranspose(GLKMatrix3 matrix, bool *isInvertible);

#ifdef __cplusplus
}
#endif
