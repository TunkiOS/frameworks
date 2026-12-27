#pragma once
#include <os/availability.h>
#include <stdbool.h>
#include <math.h>
#include <GLKit/GLKMathTypes.h>

/// A vector with these components.
static inline GLKVector3 GLKVector3Make(float x, float y, float z) {
    GLKVector3 made;
    made.x = x;
    made.y = y;
    made.z = z;
    return made;
}
