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

extern const GLKMatrix4 GLKMatrix4Identity;
GLKMatrix4 GLKMatrix4Invert(GLKMatrix4 matrix, bool * _Nullable isInvertible);
GLKMatrix4 GLKMatrix4InvertAndTranspose(GLKMatrix4 matrix, bool * _Nullable isInvertible);

#ifdef __cplusplus
}
#endif
