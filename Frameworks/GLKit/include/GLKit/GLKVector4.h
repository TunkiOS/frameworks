#pragma once
#include <os/availability.h>
#include <stdbool.h>
#include <math.h>
#include <GLKit/GLKMathTypes.h>

/// A vector with these components.
static inline GLKVector4 GLKVector4Make(float x, float y, float z, float w) {
    GLKVector4 made;
    made.x = x;
    made.y = y;
    made.z = z;
    made.w = w;
    return made;
}
