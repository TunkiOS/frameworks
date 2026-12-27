#pragma once
#include <os/availability.h>
#include <stddef.h>
#include <stdbool.h>
#include <math.h>
#include <GLKit/GLKMathTypes.h>
#include <GLKit/GLKVector3.h>
#include <GLKit/GLKVector4.h>
#include <GLKit/GLKQuaternion.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The matrix that changes nothing.
extern const GLKMatrix4 GLKMatrix4Identity;
/// The inverse, or the identity when there is none.
GLKMatrix4 GLKMatrix4Invert(GLKMatrix4 matrix, bool * _Nullable isInvertible);
/// The inverse with rows and columns exchanged, or the identity when there is none.
GLKMatrix4 GLKMatrix4InvertAndTranspose(GLKMatrix4 matrix, bool * _Nullable isInvertible);

/// A matrix with these elements, column after column.
static inline GLKMatrix4 GLKMatrix4Make(float m00, float m01, float m02, float m03, float m10, float m11, float m12, float m13, float m20, float m21, float m22, float m23, float m30, float m31, float m32, float m33) {
    GLKMatrix4 made;
    made.m00 = m00;
    made.m01 = m01;
    made.m02 = m02;
    made.m03 = m03;
    made.m10 = m10;
    made.m11 = m11;
    made.m12 = m12;
    made.m13 = m13;
    made.m20 = m20;
    made.m21 = m21;
    made.m22 = m22;
    made.m23 = m23;
    made.m30 = m30;
    made.m31 = m31;
    made.m32 = m32;
    made.m33 = m33;
    return made;
}

#ifdef __cplusplus
}
#endif
