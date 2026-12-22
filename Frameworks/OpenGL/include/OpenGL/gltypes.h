#pragma once
#include <os/availability.h>
#include <stdint.h>

typedef uint32_t GLbitfield;
typedef uint8_t GLboolean;
typedef int8_t GLbyte;
typedef float GLclampf;
typedef uint32_t GLenum;
typedef float GLfloat;
typedef int32_t GLint;
typedef int16_t GLshort;
typedef int32_t GLsizei;
typedef uint8_t GLubyte;
typedef uint32_t GLuint;
typedef uint16_t GLushort;
typedef void GLvoid;
typedef char GLchar;
typedef char GLcharARB;
typedef void *GLhandleARB;
typedef double GLdouble;
typedef double GLclampd;
typedef int32_t GLfixed;
typedef uint16_t GLhalf;
typedef uint16_t GLhalfARB;
typedef int64_t GLint64;

#ifdef __cplusplus
extern "C" {
#endif

struct __GLsync;
typedef struct __GLsync *GLsync;
typedef uint64_t GLuint64;
typedef int64_t GLint64EXT;
typedef uint64_t GLuint64EXT;
typedef intptr_t GLintptr;
typedef intptr_t GLsizeiptr;
typedef intptr_t GLintptrARB;
typedef intptr_t GLsizeiptrARB;

#ifdef __cplusplus
}
#endif
