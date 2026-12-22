#pragma once
#include <os/availability.h>
#include <GLUT/glut.h>

typedef struct {
    const GLsizei width;
    const GLsizei height;
    const GLfloat xorig;
    const GLfloat yorig;
    const GLfloat advance;
    const GLubyte *bitmap;
} BitmapCharRec API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef BitmapCharRec *BitmapCharPtr API_DEPRECATED("No longer supported.", macos(10.0, 10.9));

typedef struct {
    const char *name;
    const int num_chars;
    const int first;
    const BitmapCharRec *const *ch;
} BitmapFontRec API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef BitmapFontRec *BitmapFontPtr API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
typedef void *GLUTbitmapFont API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
