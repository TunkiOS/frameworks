#pragma once
#include <os/availability.h>
#include <stdint.h>
#ifdef __OBJC__

typedef uint32_t GLbitfield;
#endif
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
typedef int32_t GLclampx;
typedef int32_t GLfixed;
typedef uint16_t GLhalf;
typedef int64_t GLint64;

#ifdef __cplusplus
extern "C" {
#endif

struct __GLsync;
typedef struct __GLsync *GLsync;
typedef uint64_t GLuint64;
typedef intptr_t GLintptr;
typedef intptr_t GLsizeiptr;

#ifdef __cplusplus
}
#endif
