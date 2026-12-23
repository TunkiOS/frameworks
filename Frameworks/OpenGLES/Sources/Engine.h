// The engine: an implementation of EGL and OpenGL ES that is found when the first context is made, and the contexts it has.
#import <OpenGLES/EAGL.h>
#include <pthread.h>
#include <stdbool.h>

/// A context of the engine, which is current on one thread at a time there. An `EAGLContext` may be on more, so that it moves
/// between them as they call.
typedef struct GLEngineContext {
    void *handle;
    int api;
    pthread_mutex_t lock;
    pthread_cond_t freed;
    /// The thread that has it, if one does.
    struct GLThread *holder;
    /// How many threads wait for it, and on how many its `EAGLContext` is current.
    _Atomic int waiting, users;
} GLEngineContext;

/// What a thread has.
typedef struct GLThread {
    /// The current `EAGLContext`, which is retained, and its context.
    void *current;
    GLEngineContext *context;
    /// Whether the engine's context is this thread's now.
    bool holds;
    /// When it could last not be had.
    double refused;
    bool watchesRunLoop;
} GLThread;

/// Whether there is an engine.
__attribute__((visibility("hidden"))) bool GLEngineLoad(void);
/// A context for a version of OpenGL ES that shares its objects with another one, or NULL.
__attribute__((visibility("hidden"))) GLEngineContext *GLEngineContextCreate(int api, GLEngineContext *shared);
__attribute__((visibility("hidden"))) void GLEngineContextDestroy(GLEngineContext *context);

/// The calling thread.
__attribute__((visibility("hidden"))) GLThread *GLThreadCurrent(void);
/// Makes a context the thread's, or none. The engine's context follows with the first call.
__attribute__((visibility("hidden"))) void GLThreadSetCurrent(EAGLContext *object, GLEngineContext *context);
/// Lets other threads have the thread's context.
__attribute__((visibility("hidden"))) void GLThreadRelease(GLThread *thread);

/// Begins a call of a function: finds it, and has the thread's context current. False if that can't be done; the call is left out.
__attribute__((visibility("hidden"))) bool GLEnter(void **function, const char *name);
/// Ends it.
__attribute__((visibility("hidden"))) void GLLeave(void);

// What the private module does (Bridge.swift).

/// Calls the block with each name that a function may have, until it returns true.
extern void OpenGLESNames(const char *name, bool (^body)(const char *name));
/// New strings, which the caller frees, or NULL.
extern char *OpenGLESVersion(int api, const char *engine);
extern char *OpenGLESShadingLanguageVersion(int api);
extern char *OpenGLESExtensions(const char *engine, bool multisample);
extern char *OpenGLESFittedShader(const char *source);
/// New pixels, which the caller frees, or NULL.
extern void *OpenGLESDecodePVRTC(const void *data, long size, int width, int height, int bitsPerPixel);
/// How long to wait before a frame. `last` becomes the frame's time.
extern double OpenGLESFrameWait(double now, double *last);
