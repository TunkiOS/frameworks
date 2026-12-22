#pragma once
#include <os/availability.h>
#include <OpenGL/OpenGLAvailability.h>

typedef struct {
    float x;
    float y;
} CoordRec API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef CoordRec *CoordPtr API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

typedef struct {
    int num_coords;
    const CoordRec *coord;
} StrokeRec API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef StrokeRec *StrokePtr API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

typedef struct {
    int num_strokes;
    const StrokeRec *stroke;
    float center;
    float right;
} StrokeCharRec API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef StrokeCharRec *StrokeCharPtr API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

typedef struct {
    const char *name;
    int num_chars;
    const StrokeCharRec *ch;
    float top;
    float bottom;
} StrokeFontRec API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef StrokeFontRec *StrokeFontPtr API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void *GLUTstrokeFont API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
