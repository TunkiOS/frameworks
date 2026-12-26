// The functions that need more than to go on to the engine: what a context says of itself, Apple's own extensions, and what
// textures over surfaces have to know of.
#include "Calls.h"
#include <stdatomic.h>
#include <stdlib.h>
#include <string.h>

// MARK: - What a context says of itself

const GLubyte *glGetString(GLenum name) {
    int index = name == GL_VERSION ? 0 : name == GL_SHADING_LANGUAGE_VERSION ? 1 : name == GL_EXTENSIONS ? 2 : -1;
    char **text = index < 0 ? NULL : GLCurrentText(index);
    if (text && *text) return (const GLubyte *)*text;
    static void *function;
    const GLubyte *result = NULL;
    if (GLEnter(&function, "glGetString")) {
        result = ((__typeof__(&glGetString))function)(name);
        GLLeave();
    }
    if (!result || !text) return result;
    *text = OpenGLText(index, GLCurrentIsCore(), (const char *)result);
    return (const GLubyte *)*text;
}

static bool IsMoreThan(double value, GLenum name, int *limit) {
    *limit = OpenGLLimit(name, GLCurrentIsCore());
    if (name == GL_MINOR_VERSION && *limit >= 0) {
        // Version 3.3 is less than 4.1.
        GLint major = 0;
        glGetIntegerv(GL_MAJOR_VERSION, &major);
        if (major < 4) return false;
    }
    return *limit >= 0 && value > *limit;
}

void glGetIntegerv(GLenum name, GLint *params) {
    CALL(glGetIntegerv, name, params)
    int limit;
    if (params && GLCurrentText(0) && IsMoreThan(*params, name, &limit)) *params = limit;
}

void glGetFloatv(GLenum name, GLfloat *params) {
    CALL(glGetFloatv, name, params)
    int limit;
    if (params && GLCurrentText(0) && IsMoreThan(*params, name, &limit)) *params = limit;
}

void glGetDoublev(GLenum name, GLdouble *params) {
    CALL(glGetDoublev, name, params)
    int limit;
    if (params && GLCurrentText(0) && IsMoreThan(*params, name, &limit)) *params = limit;
}

void glProgramStringARB(GLenum target, GLenum format, GLsizei len, const GLvoid *string) {
    char *fitted = string && len > 0 && format == GL_PROGRAM_FORMAT_ASCII_ARB ? OpenGLFittedProgram(string, len) : NULL;
    if (fitted) {
        string = fitted;
        len = (GLsizei)strlen(fitted);
    }
    CALL(glProgramStringARB, target, format, len, string)
    free(fitted);
}

/// The engine's handles are half as wide.
void glGetAttachedObjectsARB(GLhandleARB container, GLsizei maxCount, GLsizei *count, GLhandleARB *objects) {
    GLsizei found = 0;
    GLuint *numbers = maxCount > 0 && objects ? calloc((size_t)maxCount, sizeof *numbers) : NULL;
    CALL_AS(void (*)(GLuint, GLsizei, GLsizei *, GLuint *), glGetAttachedObjectsARB, NUMBER(container), maxCount, &found, numbers)
    for (GLsizei i = 0; numbers && i < found && i < maxCount; i++) objects[i] = (GLhandleARB)(uintptr_t)numbers[i];
    if (count) *count = found;
    free(numbers);
}

// MARK: - The end of a frame, and surfaces

void glFlush(void) {
    GLSurfacesWrite();
    CALL(glFlush)
}

void glFinish(void) {
    GLSurfacesWrite();
    CALL(glFinish)
}

void glFlushRenderAPPLE(void) { glFlush(); }
void glFinishRenderAPPLE(void) { glFinish(); }
void glSwapAPPLE(void) { CGLContextObj context = CGLGetCurrentContext(); if (context) CGLFlushDrawable(context); }

void glBindTexture(GLenum target, GLuint texture) {
    CALL(glBindTexture, target, texture)
    GLSurfacesBind(target, texture);
}

void glDeleteTextures(GLsizei n, const GLuint *textures) {
    GLSurfacesForget(n, textures);
    CALL(glDeleteTextures, n, textures)
}

void glFramebufferTexture2D(GLenum target, GLenum attachment, GLenum textarget, GLuint texture, GLint level) {
    CALL(glFramebufferTexture2D, target, attachment, textarget, texture, level)
    GLSurfacesAttach(textarget, texture);
}

void glFramebufferTexture2DEXT(GLenum target, GLenum attachment, GLenum textarget, GLuint texture, GLint level) {
    CALL(glFramebufferTexture2DEXT, target, attachment, textarget, texture, level)
    GLSurfacesAttach(textarget, texture);
}

// MARK: - GL_APPLE_fence. All there is to wait for is that the engine is done, so that a test waits and says yes.

static _Atomic GLuint lastFence;

void glGenFencesAPPLE(GLsizei n, GLuint *fences) {
    if (GLCurrentText(0)) for (GLsizei i = 0; i < n; i++) fences[i] = atomic_fetch_add(&lastFence, 1) + 1;
}
void glDeleteFencesAPPLE(GLsizei n, const GLuint *fences) {}
void glSetFenceAPPLE(GLuint fence) { glFlush(); }
GLboolean glIsFenceAPPLE(GLuint fence) { return fence && fence <= atomic_load(&lastFence); }
GLboolean glTestFenceAPPLE(GLuint fence) { glFinish(); return GL_TRUE; }
void glFinishFenceAPPLE(GLuint fence) { glFinish(); }
GLboolean glTestObjectAPPLE(GLenum object, GLuint name) { glFinish(); return GL_TRUE; }
void glFinishObjectAPPLE(GLenum object, GLuint name) { glFinish(); }

// MARK: - GL_APPLE_object_purgeable. Nothing is ever purged.

GLenum glObjectPurgeableAPPLE(GLenum objectType, GLuint name, GLenum option) { return option; }
GLenum glObjectUnpurgeableAPPLE(GLenum objectType, GLuint name, GLenum option) { return GL_RETAINED_APPLE; }
void glGetObjectParameterivAPPLE(GLenum objectType, GLuint name, GLenum pname, GLint *params) {
    if (params && pname == GL_PURGEABLE_APPLE) *params = GL_FALSE;
}

// MARK: - GL_APPLE_element_array: the indices are a pointer of the thread's.

static __thread struct { GLenum type; const char *pointer; } elements;

static const GLvoid *Elements(GLint first) {
    int size = elements.type == GL_UNSIGNED_BYTE ? 1 : elements.type == GL_UNSIGNED_SHORT ? 2 : 4;
    return elements.pointer + (intptr_t)first * size;
}

void glElementPointerAPPLE(GLenum type, const GLvoid *pointer) {
    elements.type = type;
    elements.pointer = pointer;
}
void glDrawElementArrayAPPLE(GLenum mode, GLint first, GLsizei count) { glDrawElements(mode, count, elements.type, Elements(first)); }
void glDrawRangeElementArrayAPPLE(GLenum mode, GLuint start, GLuint end, GLint first, GLsizei count) {
    glDrawRangeElements(mode, start, end, count, elements.type, Elements(first));
}
void glMultiDrawElementArrayAPPLE(GLenum mode, const GLint *first, const GLsizei *count, GLsizei primcount) {
    for (GLsizei i = 0; i < primcount; i++) glDrawElementArrayAPPLE(mode, first[i], count[i]);
}
void glMultiDrawRangeElementArrayAPPLE(GLenum mode, GLuint start, GLuint end, const GLint *first, const GLsizei *count, GLsizei primcount) {
    for (GLsizei i = 0; i < primcount; i++) glDrawRangeElementArrayAPPLE(mode, start, end, first[i], count[i]);
}

// MARK: - Hints about memory, which change nothing that can be seen.

void glBufferParameteriAPPLE(GLenum target, GLenum pname, GLint param) {}
void glTextureRangeAPPLE(GLenum target, GLsizei length, const GLvoid *pointer) {}
void glVertexArrayRangeAPPLE(GLsizei length, const GLvoid *pointer) {}
void glFlushVertexArrayRangeAPPLE(GLsizei length, const GLvoid *pointer) {}
void glVertexArrayParameteriAPPLE(GLenum pname, GLint param) {}
