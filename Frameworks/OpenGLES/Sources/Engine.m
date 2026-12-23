// EGL is a standard (https://registry.khronos.org/EGL), of which only what is used here is declared.
#include "Engine.h"
#include <CoreFoundation/CoreFoundation.h>
#include <dlfcn.h>
#include <errno.h>
#include <stdatomic.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

enum {
    EGL_NONE = 0x3038, EGL_EXTENSIONS = 0x3055, EGL_CONTEXT_CLIENT_VERSION = 0x3098, EGL_OPENGL_ES_API = 0x30A0,
    EGL_SURFACE_TYPE = 0x3033, EGL_RENDERABLE_TYPE = 0x3040,
    EGL_PLATFORM_SURFACELESS_MESA = 0x31DD,
};

static struct {
    void *(*getProcAddress)(const char *);
    void *(*getPlatformDisplay)(unsigned, void *, const intptr_t *);
    void *(*getDisplay)(void *);
    unsigned (*initialize)(void *, int *, int *);
    const char *(*queryString)(void *, int);
    unsigned (*bindAPI)(unsigned);
    unsigned (*chooseConfig)(void *, const int *, void **, int, int *);
    void *(*createContext)(void *, void *, void *, const int *);
    unsigned (*destroyContext)(void *, void *);
    unsigned (*makeCurrent)(void *, void *, void *, void *);
    void *display;
    bool hasNoConfigContexts;
    void *libraries[3];
} engine;

static double Now(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW) / 1e9; }

static void *Open(const char *const *names) {
    for (; *names; names++) {
        void *library = dlopen(*names, RTLD_NOW | RTLD_LOCAL);
        if (library) return library;
    }
    return NULL;
}

/// Finds EGL: the library that TKP_EGL_LIBRARY names, or one with a usual name. Its contexts have no window: programs draw into
/// renderbuffers.
static bool Load(void) {
    const char *chosen = getenv("TKP_EGL_LIBRARY");
    void *egl = Open(chosen && *chosen ? (const char *[]){chosen, NULL} : (const char *[]){"libEGL.dylib", "libEGL.so.1", NULL});
    if (!egl) return false;
    engine.libraries[0] = egl;
    engine.libraries[1] = Open((const char *[]){"libGLESv2.dylib", "libGLESv2.so.2", NULL});
    engine.libraries[2] = Open((const char *[]){"libGLESv1_CM.dylib", "libGLESv1_CM.so.1", NULL});
#define FIND(field, name) *(void **)&engine.field = dlsym(egl, name)
    FIND(getProcAddress, "eglGetProcAddress");
    FIND(getPlatformDisplay, "eglGetPlatformDisplay");
    FIND(getDisplay, "eglGetDisplay");
    FIND(initialize, "eglInitialize");
    FIND(queryString, "eglQueryString");
    FIND(bindAPI, "eglBindAPI");
    FIND(chooseConfig, "eglChooseConfig");
    FIND(createContext, "eglCreateContext");
    FIND(destroyContext, "eglDestroyContext");
    FIND(makeCurrent, "eglMakeCurrent");
#undef FIND
    if (!engine.getProcAddress || !engine.initialize || !engine.queryString || !engine.createContext || !engine.destroyContext || !engine.makeCurrent)
        return false;
    // Without a window system if the engine can be, or else as it is by itself.
    void *display = engine.getPlatformDisplay ? engine.getPlatformDisplay(EGL_PLATFORM_SURFACELESS_MESA, NULL, NULL) : NULL;
    if (!display || !engine.initialize(display, NULL, NULL)) {
        display = engine.getDisplay ? engine.getDisplay(NULL) : NULL;
        if (!display || !engine.initialize(display, NULL, NULL)) return false;
    }
    const char *extensions = engine.queryString(display, EGL_EXTENSIONS);
    engine.hasNoConfigContexts = extensions && strstr(extensions, "EGL_KHR_no_config_context");
    engine.display = display;
    return true;
}

bool GLEngineLoad(void) {
    static bool loaded;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ loaded = Load(); });
    return loaded;
}

static void *Find(const char *name) {
    __block void *function = NULL;
    OpenGLESNames(name, ^bool(const char *candidate) {
        for (int i = 0; i < 3 && !function; i++) if (engine.libraries[i]) function = dlsym(engine.libraries[i], candidate);
        if (!function) function = engine.getProcAddress(candidate);
        return function != NULL;
    });
    return function;
}

GLEngineContext *GLEngineContextCreate(int api, GLEngineContext *shared) {
    if (api < 1 || api > 3 || !GLEngineLoad()) return NULL;
    if (engine.bindAPI) engine.bindAPI(EGL_OPENGL_ES_API);
    void *config = NULL;
    if (!engine.hasNoConfigContexts) {
        const int wanted[] = {EGL_SURFACE_TYPE, 0, EGL_RENDERABLE_TYPE, api == 1 ? 1 : api == 2 ? 4 : 0x40, EGL_NONE};
        int count = 0;
        if (!engine.chooseConfig || !engine.chooseConfig(engine.display, wanted, &config, 1, &count) || !count) return NULL;
    }
    const int attributes[] = {EGL_CONTEXT_CLIENT_VERSION, api, EGL_NONE};
    void *handle = engine.createContext(engine.display, config, shared ? shared->handle : NULL, attributes);
    if (!handle) return NULL;
    GLEngineContext *context = calloc(1, sizeof *context);
    context->handle = handle;
    context->api = api;
    pthread_mutex_init(&context->lock, NULL);
    pthread_cond_init(&context->freed, NULL);
    return context;
}

void GLEngineContextDestroy(GLEngineContext *context) {
    if (!context) return;
    engine.destroyContext(engine.display, context->handle);
    pthread_cond_destroy(&context->freed);
    pthread_mutex_destroy(&context->lock);
    free(context);
}

// MARK: - Threads

static pthread_key_t key;
static __thread GLThread *here;

static void EndThread(void *value) {
    GLThread *thread = value;
    here = thread;
    GLThreadSetCurrent(nil, NULL);
    here = NULL;
    free(thread);
}

GLThread *GLThreadCurrent(void) {
    if (here) return here;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ pthread_key_create(&key, EndThread); });
    here = calloc(1, sizeof *here);
    pthread_setspecific(key, here);
    return here;
}

void GLThreadRelease(GLThread *thread) {
    if (!thread->holds) return;
    GLEngineContext *context = thread->context;
    engine.makeCurrent(engine.display, NULL, NULL, NULL);
    thread->holds = false;
    pthread_mutex_lock(&context->lock);
    context->holder = NULL;
    pthread_cond_broadcast(&context->freed);
    pthread_mutex_unlock(&context->lock);
}

void GLThreadSetCurrent(EAGLContext *object, GLEngineContext *context) {
    GLThread *thread = GLThreadCurrent();
    if (thread->context != context) {
        GLThreadRelease(thread);
        if (thread->context) atomic_fetch_sub(&thread->context->users, 1);
        if (context) atomic_fetch_add(&context->users, 1);
        thread->context = context;
        thread->refused = 0;
    }
    void *old = thread->current;
    thread->current = (void *)CFBridgingRetain(object);
    if (old) CFRelease(old);
}

/// The main thread lets go of its context whenever it has nothing to do: programs set one up there and draw on another thread.
static void WatchRunLoop(GLThread *thread) {
    thread->watchesRunLoop = true;
    if (!pthread_main_np()) return;
    CFRunLoopObserverRef observer = CFRunLoopObserverCreateWithHandler(NULL, kCFRunLoopBeforeWaiting, true, 0, ^(CFRunLoopObserverRef o, CFRunLoopActivity a) {
        GLThreadRelease(thread);
    });
    CFRunLoopAddObserver(CFRunLoopGetMain(), observer, kCFRunLoopCommonModes);
    CFRelease(observer);
}

/// Has the engine's context for the thread. Another thread that has it gives it up after its next call; one that makes none for a
/// second keeps it, and this thread goes without.
static bool Hold(GLThread *thread) {
    GLEngineContext *context = thread->context;
    if (thread->refused && Now() - thread->refused < 0.1) return false;
    struct timespec limit;
    clock_gettime(CLOCK_REALTIME, &limit);
    limit.tv_sec += 1;
    pthread_mutex_lock(&context->lock);
    atomic_fetch_add(&context->waiting, 1);
    while (context->holder && pthread_cond_timedwait(&context->freed, &context->lock, &limit) != ETIMEDOUT) {}
    atomic_fetch_sub(&context->waiting, 1);
    bool isFree = !context->holder;
    if (isFree) context->holder = thread;
    pthread_mutex_unlock(&context->lock);
    thread->holds = isFree;
    if (isFree && !engine.makeCurrent(engine.display, NULL, NULL, context->handle)) {
        GLThreadRelease(thread);
        isFree = false;
    }
    thread->refused = isFree ? 0 : Now();
    if (isFree && !thread->watchesRunLoop) WatchRunLoop(thread);
    return isFree;
}

bool GLEnter(void **function, const char *name) {
    static char missing;
    GLThread *thread = here;
    if (!thread || !thread->context) return false;
    if (!*function) {
        void *found = Find(name);
        *function = found ? found : &missing;
    }
    return *function != &missing && (thread->holds || Hold(thread));
}

void GLLeave(void) {
    if (atomic_load_explicit(&here->context->waiting, memory_order_relaxed)) GLThreadRelease(here);
}
