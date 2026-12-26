// How a function goes on to the engine's of the same name, with the thread's context current (Engine.m). Without a context, or
// where the engine has no such function, a call does nothing and gives 0.
#define GL_SILENCE_DEPRECATION 1
#include <OpenGL/OpenGL.h>
#include <OpenGL/gl.h>
#include <OpenGL/gl3.h>
#include <OpenGL/gl3ext.h>
#include <OpenGL/glext.h>
#include <OpenGLEngine.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

/// Calls the engine's function as one of another type.
#define CALL_AS(type, name, ...) \
    static void *function; \
    if (GLEnter(&function, #name)) { ((type)function)(__VA_ARGS__); GLLeave(); }
#define RESULT_AS(result_type, type, name, ...) \
    static void *function; \
    result_type result = 0; \
    if (GLEnter(&function, #name)) { result = (result_type)((type)function)(__VA_ARGS__); GLLeave(); } \
    return result;

#define CALL(name, ...) CALL_AS(__typeof__(&name), name, __VA_ARGS__)
#define RESULT(type, name, ...) RESULT_AS(type, __typeof__(&name), name, __VA_ARGS__)

/// A handle is a pointer on macOS, and a number of 32 bits in every other OpenGL.
#define NUMBER(handle) ((GLuint)(uintptr_t)(handle))
