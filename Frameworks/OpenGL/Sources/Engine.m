// EGL is a standard (https://registry.khronos.org/EGL), of which only what is used here is declared.
#include <CoreFoundation/CoreFoundation.h>
#include <OpenGL/CGLContext.h>
#include <OpenGLEngine.h>
#include <dlfcn.h>
#include <errno.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

enum {
    EGL_NONE = 0x3038, EGL_EXTENSIONS = 0x3055, EGL_OPENGL_API = 0x30A2, EGL_OPENGL_BIT = 8,
    EGL_CONTEXT_MAJOR_VERSION = 0x3098, EGL_CONTEXT_MINOR_VERSION = 0x30FB, EGL_CONTEXT_OPENGL_PROFILE_MASK = 0x30FD,
    EGL_CONTEXT_OPENGL_CORE_PROFILE_BIT = 1, EGL_SURFACE_TYPE = 0x3033, EGL_RENDERABLE_TYPE = 0x3040,
    EGL_PLATFORM_SURFACELESS_MESA = 0x31DD,
};

enum { legacyProfile = 0x1000, core3Profile = 0x3200 };

struct GLThread;

struct GLObject {
    /// What programs see through CGLContext.h, whose functions they call.
    struct _CGLContextObject visible;
    void *state;
    void (*release)(void *);
    void *handle;
    struct Group { _Atomic int users; } *group;
    int profile;
    char *texts[3];
    /// The context's own user, and each thread it is current on.
    _Atomic int users;
    /// For the program.
    pthread_mutex_t held;
    /// The engine's context is current on one thread at a time. This one may be on more, so that it moves between them as they call.
    pthread_mutex_t lock;
    pthread_cond_t freed;
    struct GLThread *holder;
    _Atomic int waiting;
};

/// What a thread has.
typedef struct GLThread {
    GLObject *object;
    /// Whether the engine's context is this thread's now.
    bool holds;
    /// When it could last not be had.
    double refused;
    bool watchesRunLoop;
} GLThread;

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
    void *library;
} engine;

static double Now(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW) / 1e9; }

static void *Open(const char *const *names) {
    for (; *names; names++) {
        void *library = dlopen(*names, RTLD_NOW | RTLD_LOCAL);
        if (library) return library;
    }
    return NULL;
}

/// Finds EGL: the library that TKP_EGL_LIBRARY names, or one with a usual name.
static bool Load(void) {
    const char *chosen = getenv("TKP_EGL_LIBRARY");
    void *egl = Open(chosen && *chosen ? (const char *[]){chosen, NULL} : (const char *[]){"libEGL.dylib", "libEGL.so.1", NULL});
    if (!egl) return false;
    engine.library = Open((const char *[]){"libOpenGL.so.0", NULL});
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
    if (!engine.getProcAddress || !engine.initialize || !engine.queryString || !engine.bindAPI || !engine.createContext ||
        !engine.destroyContext || !engine.makeCurrent)
        return false;
    // Without a window system if the engine can be, or else as it is by itself.
    void *display = engine.getPlatformDisplay ? engine.getPlatformDisplay(EGL_PLATFORM_SURFACELESS_MESA, NULL, NULL) : NULL;
    if (!display || !engine.initialize(display, NULL, NULL)) {
        display = engine.getDisplay ? engine.getDisplay(NULL) : NULL;
        if (!display || !engine.initialize(display, NULL, NULL)) return false;
    }
    // Some engines have OpenGL ES only.
    if (!engine.bindAPI(EGL_OPENGL_API)) return false;
    const char *extensions = engine.queryString(display, EGL_EXTENSIONS);
    engine.hasNoConfigContexts = extensions && strstr(extensions, "EGL_KHR_no_config_context");
    engine.display = display;
    return true;
}

static bool HasEngine(void) {
    static bool loaded;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ loaded = Load(); });
    return loaded;
}

static void *Find(const char *name) {
    __block void *function = NULL;
    OpenGLNames(name, ^bool(const char *candidate) {
        if (engine.library) function = dlsym(engine.library, candidate);
        if (!function) function = engine.getProcAddress(candidate);
        return function != NULL;
    });
    return function;
}

// MARK: - Contexts

GLObject *GLObjectCreate(int profile, GLObject *shared, void *state, void (*release)(void *)) {
    if (!HasEngine()) return NULL;
    // Which API a thread makes contexts for is the thread's.
    engine.bindAPI(EGL_OPENGL_API);
    void *config = NULL;
    if (!engine.hasNoConfigContexts) {
        const int wanted[] = {EGL_SURFACE_TYPE, 0, EGL_RENDERABLE_TYPE, EGL_OPENGL_BIT, EGL_NONE};
        int count = 0;
        if (!engine.chooseConfig || !engine.chooseConfig(engine.display, wanted, &config, 1, &count) || !count) return NULL;
    }
    const int legacy[] = {EGL_NONE};
    const int core[] = {
        EGL_CONTEXT_MAJOR_VERSION, profile == core3Profile ? 3 : 4, EGL_CONTEXT_MINOR_VERSION, profile == core3Profile ? 2 : 1,
        EGL_CONTEXT_OPENGL_PROFILE_MASK, EGL_CONTEXT_OPENGL_CORE_PROFILE_BIT, EGL_NONE,
    };
    void *handle = engine.createContext(engine.display, config, shared ? shared->handle : NULL, profile == legacyProfile ? legacy : core);
    if (!handle) return NULL;
    GLObject *object = calloc(1, sizeof *object);
    object->visible.rend = (GLIContext)object;
    object->visible.priv = (CGLPrivateObj)object;
    GLFillTable(&object->visible.disp);
    object->state = state;
    object->release = release;
    object->handle = handle;
    object->profile = profile;
    object->group = shared ? shared->group : calloc(1, sizeof *object->group);
    atomic_fetch_add(&object->group->users, 1);
    atomic_store(&object->users, 1);
    pthread_mutexattr_t attributes;
    pthread_mutexattr_init(&attributes);
    pthread_mutexattr_settype(&attributes, PTHREAD_MUTEX_RECURSIVE);
    pthread_mutex_init(&object->held, &attributes);
    pthread_mutexattr_destroy(&attributes);
    pthread_mutex_init(&object->lock, NULL);
    pthread_cond_init(&object->freed, NULL);
    return object;
}

void *GLObjectState(GLObject *object) { return object->state; }
void *GLObjectGroup(GLObject *object) { return object->group; }
void GLObjectLock(GLObject *object) { pthread_mutex_lock(&object->held); }
void GLObjectUnlock(GLObject *object) { pthread_mutex_unlock(&object->held); }

static void Drop(GLObject *object) {
    if (atomic_fetch_sub(&object->users, 1) != 1) return;
    engine.destroyContext(engine.display, object->handle);
    object->release(object->state);
    if (atomic_fetch_sub(&object->group->users, 1) == 1) free(object->group);
    for (int i = 0; i < 3; i++) free(object->texts[i]);
    pthread_cond_destroy(&object->freed);
    pthread_mutex_destroy(&object->lock);
    pthread_mutex_destroy(&object->held);
    free(object);
}

// MARK: - Threads

static pthread_key_t key;
static __thread GLThread *here;

static void EndThread(void *value) {
    here = value;
    GLSetCurrentObject(NULL);
    here = NULL;
    free(value);
}

static GLThread *Thread(void) {
    if (here) return here;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ pthread_key_create(&key, EndThread); });
    here = calloc(1, sizeof *here);
    pthread_setspecific(key, here);
    return here;
}

/// Lets other threads have the thread's context.
static void Release(GLThread *thread) {
    if (!thread->holds) return;
    GLObject *object = thread->object;
    engine.makeCurrent(engine.display, NULL, NULL, NULL);
    thread->holds = false;
    pthread_mutex_lock(&object->lock);
    object->holder = NULL;
    pthread_cond_broadcast(&object->freed);
    pthread_mutex_unlock(&object->lock);
}

GLObject *GLCurrentObject(void) { return here ? here->object : NULL; }

void GLSetCurrentObject(GLObject *object) {
    if (!here && !object) return;
    GLThread *thread = Thread();
    GLObject *old = thread->object;
    if (old == object) return;
    Release(thread);
    if (object) atomic_fetch_add(&object->users, 1);
    thread->object = object;
    thread->refused = 0;
    if (old) Drop(old);
}

void GLObjectDestroy(GLObject *object) {
    if (GLCurrentObject() == object) GLSetCurrentObject(NULL);
    Drop(object);
}

/// The main thread lets go of its context whenever it has nothing to do: programs set one up there and draw on another thread.
static void WatchRunLoop(GLThread *thread) {
    thread->watchesRunLoop = true;
    if (!pthread_main_np()) return;
    CFRunLoopObserverRef observer = CFRunLoopObserverCreateWithHandler(NULL, kCFRunLoopBeforeWaiting, true, 0, ^(CFRunLoopObserverRef o, CFRunLoopActivity a) {
        Release(thread);
    });
    CFRunLoopAddObserver(CFRunLoopGetMain(), observer, kCFRunLoopCommonModes);
    CFRelease(observer);
}

/// Has the engine's context for the thread. Another thread that has it gives it up after its next call; one that makes none for a
/// second keeps it, and this thread goes without.
static bool Hold(GLThread *thread) {
    GLObject *object = thread->object;
    if (thread->refused && Now() - thread->refused < 0.1) return false;
    struct timespec limit;
    clock_gettime(CLOCK_REALTIME, &limit);
    limit.tv_sec += 1;
    pthread_mutex_lock(&object->lock);
    atomic_fetch_add(&object->waiting, 1);
    while (object->holder && pthread_cond_timedwait(&object->freed, &object->lock, &limit) != ETIMEDOUT) {}
    atomic_fetch_sub(&object->waiting, 1);
    bool isFree = !object->holder;
    if (isFree) object->holder = thread;
    pthread_mutex_unlock(&object->lock);
    thread->holds = isFree;
    if (isFree) engine.bindAPI(EGL_OPENGL_API);
    if (isFree && !engine.makeCurrent(engine.display, NULL, NULL, object->handle)) {
        Release(thread);
        isFree = false;
    }
    thread->refused = isFree ? 0 : Now();
    if (isFree && !thread->watchesRunLoop) WatchRunLoop(thread);
    return isFree;
}

bool GLEnter(void **function, const char *name) {
    static char missing;
    GLThread *thread = here;
    if (!thread || !thread->object) return false;
    if (!*function) {
        void *found = Find(name);
        *function = found ? found : &missing;
    }
    return *function != &missing && (thread->holds || Hold(thread));
}

void GLLeave(void) {
    if (atomic_load_explicit(&here->object->waiting, memory_order_relaxed)) Release(here);
}

bool GLCurrentIsCore(void) { return here && here->object && here->object->profile != legacyProfile; }

char **GLCurrentText(int index) { return here && here->object ? &here->object->texts[index] : NULL; }
