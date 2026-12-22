#pragma once
#include <os/availability.h>
#include <math.h>
#include <GLUT/port.h>
#include <GLUT/vvector.h>
#include <OpenGL/OpenGLAvailability.h>

#define BACKWARDS_INTERSECT (2)
#define DEGENERATE_TOLERANCE (0.000002)

#ifdef __cplusplus
extern "C" {
#endif

extern int bisecting_plane(double n[3], double v1[3], double v2[3], double v3[3]) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

#ifdef __cplusplus
}
#endif
