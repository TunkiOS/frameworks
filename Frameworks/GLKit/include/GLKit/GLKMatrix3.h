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

/// A matrix with these elements, column after column.
static inline GLKMatrix3 GLKMatrix3Make(float m00, float m01, float m02, float m10, float m11, float m12, float m20, float m21, float m22) {
    GLKMatrix3 made;
    made.m00 = m00;
    made.m01 = m01;
    made.m02 = m02;
    made.m10 = m10;
    made.m11 = m11;
    made.m12 = m12;
    made.m20 = m20;
    made.m21 = m21;
    made.m22 = m22;
    return made;
}

#ifdef __cplusplus
}
#endif
