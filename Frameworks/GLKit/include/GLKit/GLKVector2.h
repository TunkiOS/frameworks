#pragma once
#include <os/availability.h>
#include <stdbool.h>
#include <math.h>
#include <GLKit/GLKMathTypes.h>

/// A vector with these components.
static inline GLKVector2 GLKVector2Make(float x, float y) {
    GLKVector2 made;
    made.x = x;
    made.y = y;
    return made;
}
