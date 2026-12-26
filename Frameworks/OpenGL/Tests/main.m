// The tests run over MockPlatform.c. Compiled with -DSYSTEM they run against the system's framework, where nothing is shown: contexts
// have no drawable, and draw into textures only.
#define GL_SILENCE_DEPRECATION 1
#import <Foundation/Foundation.h>
#import <IOSurface/IOSurface.h>
#import <OpenGL/CGLContext.h>
#import <OpenGL/CGLIOSurface.h>
#import <OpenGL/CGLDevice.h>
#import <OpenGL/OpenGL.h>
#import <OpenGL/gl.h>
#import <OpenGL/glext.h>
#import <OpenGL/glu.h>
#import <dlfcn.h>
#import <math.h>
#import <pthread.h>

__asm__(".linker_option \"-framework\", \"IOSurface\"");

static int checks, failures;
#define CHECK(...) do { checks++; if (!(__VA_ARGS__)) { failures++; printf("%d: %s\n", __LINE__, #__VA_ARGS__); } } while (0)

typedef void (*Function)(void);

static CGLPixelFormatObj Format(CGLPixelFormatAttribute profile) {
    CGLPixelFormatAttribute attributes[] = {kCGLPFAColorSize, 24, kCGLPFADepthSize, 16, kCGLPFAOpenGLProfile, profile, 0};
    CGLPixelFormatObj format = NULL;
    GLint count = 0;
    CGLChoosePixelFormat(attributes, &format, &count);
    return format;
}

static CGLContextObj Make(CGLPixelFormatAttribute profile, CGLContextObj shared) {
    CGLPixelFormatObj format = Format(profile);
    CGLContextObj context = NULL;
    CGLCreateContext(format, shared, &context);
    CGLDestroyPixelFormat(format);
    return context;
}

// MARK: - CGL

static void TestLibrary(void) {
    GLint major = 0, minor = 0, value = -9;
    CGLGetVersion(&major, &minor);
    CHECK(major == 1 && minor == 2);
    CHECK(!strcmp(CGLErrorString(kCGLNoError), "no error"));
    CHECK(!strcmp(CGLErrorString(kCGLBadContext), "invalid context"));
    CHECK(CGLErrorString(kCGLBadMatch) == CGLErrorString(kCGLBadMatch));
    CHECK(CGLGetOption(kCGLGOFormatCacheSize, &value) == kCGLNoError && value == 5);
    CHECK(CGLSetOption(kCGLGORetainRenderers, 1) == kCGLNoError && CGLGetGlobalOption(kCGLGORetainRenderers, &value) == kCGLNoError && value == 1);
    CHECK(CGLGetOption(999, &value) == kCGLBadEnumeration);
#ifndef SYSTEM
    // With formats made before, the system never returns from these on macOS 27.0.
    CHECK(CGLSetOption(kCGLGOFormatCacheSize, -1) == kCGLBadValue);
    CHECK(CGLSetOption(kCGLGOFormatCacheSize, 7) == kCGLNoError && CGLGetOption(kCGLGOFormatCacheSize, &value) == kCGLNoError && value == 7);
#endif
}

static void TestFormats(void) {
    CGLPixelFormatObj format = NULL;
    GLint count = -9, value = -9;
    CGLPixelFormatAttribute usual[] = {kCGLPFADoubleBuffer, kCGLPFAColorSize, 24, kCGLPFADepthSize, 16, 0};
    CHECK(CGLChoosePixelFormat(usual, &format, &count) == kCGLNoError && format && count >= 1);
    CHECK(CGLDescribePixelFormat(format, 0, kCGLPFADoubleBuffer, &value) == kCGLNoError && value == 1);
    CHECK(CGLDescribePixelFormat(format, 0, kCGLPFAColorSize, &value) == kCGLNoError && value >= 24);
    CHECK(CGLDescribePixelFormat(format, 0, kCGLPFADepthSize, &value) == kCGLNoError && value >= 16);
    CHECK(CGLDescribePixelFormat(format, 5, kCGLPFADepthSize, &value) == kCGLBadValue);
    CHECK(CGLDescribePixelFormat(format, 0, 999, &value) == kCGLBadAttribute);
    CHECK(CGLGetPixelFormatRetainCount(format) == 1 && CGLRetainPixelFormat(format) == format && CGLGetPixelFormatRetainCount(format) == 2);
    CGLReleasePixelFormat(format);
    CHECK(CGLDestroyPixelFormat(format) == kCGLNoError);
    CHECK(CGLDestroyPixelFormat(NULL) == kCGLNoError && CGLGetPixelFormatRetainCount(NULL) == 0);
    CGLPixelFormatAttribute unknown[] = {999, 0}, nowhere[] = {kCGLPFADisplayMask, 0, 0};
    CHECK(CGLChoosePixelFormat(unknown, &format, &count) == kCGLBadAttribute && !format && !count);
    CHECK(CGLChoosePixelFormat(nowhere, &format, &count) == kCGLBadDisplay && !format);
    CHECK(CGLChoosePixelFormat(usual, NULL, &count) == kCGLBadAddress && CGLChoosePixelFormat(usual, &format, NULL) == kCGLBadAddress);

    CGLRendererInfoObj info = NULL;
    CHECK(CGLQueryRendererInfo(0, &info, &count) == kCGLBadDisplay && !count);
    CHECK(CGLQueryRendererInfo(0xFFFFFFFF, &info, &count) == kCGLNoError && info && count >= 1);
    CHECK(CGLDescribeRenderer(info, 0, kCGLRPAccelerated, &value) == kCGLNoError);
    CHECK(CGLDescribeRenderer(info, count, kCGLRPAccelerated, &value) == kCGLBadValue);
    CHECK(CGLDescribeRenderer(info, 0, 999, &value) == kCGLBadProperty);
    CHECK(CGLDestroyRendererInfo(info) == kCGLNoError);
    CHECK(!CGLGetDeviceFromGLRenderer(5));
}

static void TestContexts(void) {
    CGLPixelFormatObj format = Format((CGLPixelFormatAttribute)kCGLOGLPVersion_Legacy);
    CGLContextObj context = (CGLContextObj)7, other = NULL;
    GLint value = -9;
    CHECK(CGLCreateContext(NULL, NULL, &context) == kCGLBadPixelFormat && context == (CGLContextObj)7);
    CHECK(CGLCreateContext(format, NULL, &context) == kCGLNoError && context);
    CHECK(CGLGetPixelFormat(context) == format && CGLGetPixelFormatRetainCount(format) == 2);
    CHECK(CGLGetContextRetainCount(context) == 1 && CGLRetainContext(context) == context && CGLGetContextRetainCount(context) == 2);
    CHECK(CGLDestroyContext(context) == kCGLNoError && CGLGetContextRetainCount(context) == 1);
    CHECK(CGLSetCurrentContext(context) == kCGLNoError && CGLGetCurrentContext() == context && CGLGetContextRetainCount(context) == 1);
    CHECK(CGLCreateContext(format, context, &other) == kCGLNoError && CGLGetShareGroup(context) == CGLGetShareGroup(other));
    CGLContextObj core = Make((CGLPixelFormatAttribute)kCGLOGLPVersion_3_2_Core, NULL), mixed = (CGLContextObj)7;
    CHECK(core && CGLGetShareGroup(core) != CGLGetShareGroup(context));
    CHECK(CGLCreateContext(format, core, &mixed) == kCGLBadMatch && mixed == (CGLContextObj)7);

    // Without one.
    CHECK(CGLDestroyContext(NULL) == kCGLBadContext && !CGLRetainContext(NULL) && CGLGetContextRetainCount(NULL) == 0);
    CHECK(CGLFlushDrawable(NULL) == kCGLBadContext && CGLLockContext(NULL) == kCGLBadContext && !CGLGetPixelFormat(NULL) && !CGLGetShareGroup(NULL));
    CHECK(CGLGetParameter(NULL, kCGLCPSwapInterval, &value) == kCGLBadContext && CGLSetFullScreen(NULL) == kCGLBadContext);

    // Parameters and switches.
    CHECK(CGLGetParameter(context, kCGLCPSwapInterval, &value) == kCGLNoError && value == 1);
    value = 0;
    CHECK(CGLSetParameter(context, kCGLCPSwapInterval, &value) == kCGLNoError);
    value = 9;
    CHECK(CGLGetParameter(context, kCGLCPSwapInterval, &value) == kCGLNoError && value == 0);
    CHECK(CGLGetParameter(context, 999, &value) == kCGLBadEnumeration && CGLSetParameter(context, 999, &value) == kCGLBadValue);
    CHECK(CGLGetParameter(context, kCGLCPSwapInterval, NULL) == kCGLBadAddress);
    CHECK(CGLGetParameter(context, kCGLCPDispatchTableSize, &value) == kCGLNoError && value == sizeof(CGLContextObj) * 975);
    CHECK(CGLEnable(context, kCGLCESwapLimit) == kCGLNoError && CGLIsEnabled(context, kCGLCESwapLimit, &value) == kCGLNoError && value == 1);
    CHECK(CGLDisable(context, kCGLCESwapLimit) == kCGLNoError && CGLIsEnabled(context, kCGLCESwapLimit, &value) == kCGLNoError && value == 0);
    CHECK(CGLEnable(context, 999) == kCGLBadValue && CGLIsEnabled(context, 999, &value) == kCGLBadEnumeration);
    CHECK(CGLGetVirtualScreen(context, &value) == kCGLNoError && value == 0 && CGLSetVirtualScreen(context, 0) == kCGLNoError && CGLSetVirtualScreen(context, 9) == kCGLBadValue);

    // Nothing to draw into.
    CHECK(CGLFlushDrawable(context) == kCGLNoError && CGLClearDrawable(context) == kCGLNoError && CGLGetCurrentContext() == context);
    CHECK(glCheckFramebufferStatus(GL_FRAMEBUFFER) == 0x8219);
    CHECK(CGLSetOffScreen(context, 4, 4, 16, &value) == kCGLBadOffScreen);
    CGLPBufferObj buffer = NULL;
    CHECK(CGLCreatePBuffer(4, 4, GL_TEXTURE_RECTANGLE_ARB, GL_RGBA, 0, &buffer) == kCGLBadDrawable);
    CHECK(CGLDestroyPBuffer(NULL) == kCGLBadAddress && !CGLRetainPBuffer(NULL));
    CHECK(CGLLockContext(context) == kCGLNoError && CGLLockContext(context) == kCGLNoError && CGLUnlockContext(context) == kCGLNoError && CGLUnlockContext(context) == kCGLNoError);

    // Copying takes what the mask has.
    glEnable(GL_BLEND);
    glClearColor(1, 0, 0, 1);
    CHECK(CGLCopyContext(context, other, GL_ENABLE_BIT) == kCGLNoError && CGLCopyContext(context, NULL, 1) == kCGLBadContext);
    CGLSetCurrentContext(other);
    GLfloat color[4] = {9, 9, 9, 9};
    glGetFloatv(GL_COLOR_CLEAR_VALUE, color);
    CHECK(glIsEnabled(GL_BLEND) && color[0] == 0);

    // The one that is current when it ends.
    CHECK(CGLDestroyContext(other) == kCGLNoError && !CGLGetCurrentContext());
    CHECK(CGLSetCurrentContext(NULL) == kCGLNoError);
    CGLDestroyContext(core);
    CGLDestroyContext(context);
    CHECK(CGLGetPixelFormatRetainCount(format) == 1);
    CGLDestroyPixelFormat(format);
}

static void TestStrings(void) {
    CGLContextObj legacy = Make((CGLPixelFormatAttribute)kCGLOGLPVersion_Legacy, NULL), core = Make((CGLPixelFormatAttribute)kCGLOGLPVersion_GL4_Core, NULL);
    GLint major = 0, minor = 0;
    CGLSetCurrentContext(legacy);
    CHECK(!strncmp((const char *)glGetString(GL_VERSION), "2.1 ", 4) && !strcmp((const char *)glGetString(GL_SHADING_LANGUAGE_VERSION), "1.20"));
    CHECK(gluCheckExtension((const GLubyte *)"GL_ARB_multitexture", glGetString(GL_EXTENSIONS)));
    CHECK(gluCheckExtension((const GLubyte *)"GL_APPLE_fence", glGetString(GL_EXTENSIONS)));
    CHECK(glGetString(GL_VERSION) == glGetString(GL_VERSION));
    CGLSetCurrentContext(core);
    CHECK(!strncmp((const char *)glGetString(GL_VERSION), "4.1 ", 4) && !strcmp((const char *)glGetString(GL_SHADING_LANGUAGE_VERSION), "4.10"));
    glGetIntegerv(0x821B, &major);
    glGetIntegerv(0x821C, &minor);
    CHECK(major == 4 && minor == 1);
    CGLSetCurrentContext(NULL);
    CGLDestroyContext(legacy);
    CGLDestroyContext(core);
}

static void *OtherThread(void *context) {
    static GLfloat color[4];
    CGLSetCurrentContext(context);
    glGetFloatv(GL_COLOR_CLEAR_VALUE, color);
    glEnable(GL_BLEND);
    glFlush();
    CGLSetCurrentContext(NULL);
    return color;
}

static void TestTableAndThreads(void) {
    CGLContextObj one = Make((CGLPixelFormatAttribute)kCGLOGLPVersion_Legacy, NULL), two = Make((CGLPixelFormatAttribute)kCGLOGLPVersion_Legacy, NULL);
    GLfloat color[4] = {0};
    CHECK(one->rend && one->priv && !one->stak);
    void **table = (void **)&one->disp;
    int missing = 0;
    for (size_t i = 0; i < sizeof one->disp / sizeof(void *); i++) missing += !table[i];
    CHECK(!missing);
    // The table's functions go to its own context, whichever is current.
    CGLSetCurrentContext(two);
    one->disp.clear_color(one->rend, 0.25f, 0.5f, 0.75f, 1);
    glGetFloatv(GL_COLOR_CLEAR_VALUE, color);
    CHECK(color[0] == 0 && CGLGetCurrentContext() == two);
    CHECK(one->disp.is_enabled(one->rend, GL_BLEND) == GL_FALSE);
    CGLSetCurrentContext(one);
    glGetFloatv(GL_COLOR_CLEAR_VALUE, color);
    CHECK(color[0] == 0.25f && color[2] == 0.75f);

    pthread_t thread;
    __block void *seen = NULL;
    __block _Atomic bool isDone = false;
    dispatch_queue_t queue = dispatch_queue_create("tests", NULL);
    dispatch_async(queue, ^{ seen = OtherThread(one); isDone = true; });
    // A thread keeps what is current until it calls or waits for events. The system leaves it to programs to take turns.
#ifdef SYSTEM
    while (!isDone) usleep(1000);
#else
    while (!isDone) glGetFloatv(GL_COLOR_CLEAR_VALUE, color);
#endif
    CHECK(((GLfloat *)seen)[1] == 0.5f && glIsEnabled(GL_BLEND) && CGLGetCurrentContext() == one);
    CGLSetCurrentContext(NULL);
    CHECK(!pthread_create(&thread, NULL, OtherThread, two) && !pthread_join(thread, &seen) && ((GLfloat *)seen)[0] == 0);
    CGLDestroyContext(one);
    CGLDestroyContext(two);
}

// MARK: - Surfaces

static IOSurfaceRef Surface(int width, int height, int byte) {
    IOSurfaceRef surface = IOSurfaceCreate((__bridge CFDictionaryRef)@{
        (id)kIOSurfaceWidth: @(width), (id)kIOSurfaceHeight: @(height), (id)kIOSurfaceBytesPerElement: @4, (id)kIOSurfacePixelFormat: @('BGRA')});
    IOSurfaceLock(surface, 0, NULL);
    memset(IOSurfaceGetBaseAddress(surface), byte, IOSurfaceGetAllocSize(surface));
    IOSurfaceUnlock(surface, 0, NULL);
    return surface;
}

static void TestSurfaces(void) {
    enum { type = GL_UNSIGNED_INT_8_8_8_8_REV };
    CGLContextObj context = Make((CGLPixelFormatAttribute)kCGLOGLPVersion_Legacy, NULL);
    CGLSetCurrentContext(context);
    IOSurfaceRef surface = Surface(32, 4, 0x40);
    GLuint texture = 0, framebuffer = 0, pixels[128] = {0};
    glGenTextures(1, &texture);
    glBindTexture(GL_TEXTURE_RECTANGLE_ARB, texture);
    CHECK(CGLTexImageIOSurface2D(context, GL_TEXTURE_RECTANGLE_ARB, GL_RGBA8, 32, 4, GL_BGRA, type, surface, 0) == kCGLNoError);
    glGetTexImage(GL_TEXTURE_RECTANGLE_ARB, 0, GL_BGRA, type, pixels);
    // macOS 27.0 gives the first row only.
    CHECK(pixels[0] == 0x40404040 && pixels[31] == 0x40404040);
    // A change is there when the texture is bound again.
    IOSurfaceLock(surface, 0, NULL);
    memset(IOSurfaceGetBaseAddress(surface), 0x80, IOSurfaceGetAllocSize(surface));
    IOSurfaceUnlock(surface, 0, NULL);
    glBindTexture(GL_TEXTURE_RECTANGLE_ARB, texture);
    glGetTexImage(GL_TEXTURE_RECTANGLE_ARB, 0, GL_BGRA, type, pixels);
    CHECK(pixels[0] == 0x80808080);
    // What is drawn into the texture is in the surface after a flush.
    glGenFramebuffers(1, &framebuffer);
    glBindFramebuffer(GL_FRAMEBUFFER, framebuffer);
    glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_RECTANGLE_ARB, texture, 0);
    CHECK(glCheckFramebufferStatus(GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE);
    glClearColor(1, 0, 0, 1);
    glClear(GL_COLOR_BUFFER_BIT);
    glFinish();
    IOSurfaceLock(surface, kIOSurfaceLockReadOnly, NULL);
    const uint8_t *bytes = IOSurfaceGetBaseAddress(surface), *last = bytes + 3 * IOSurfaceGetBytesPerRow(surface) + 124;
    CHECK(bytes[0] == 0 && bytes[2] == 255 && last[2] == 255 && last[1] == 0);
    IOSurfaceUnlock(surface, kIOSurfaceLockReadOnly, NULL);
    CHECK(CGLTexImageIOSurface2D(context, GL_TEXTURE_2D, GL_RGBA8, 32, 4, GL_BGRA, type, surface, 0) == kCGLBadValue);
    CHECK(CGLTexImageIOSurface2D(context, GL_TEXTURE_RECTANGLE_ARB, GL_RGBA8, 32, 4, GL_BGRA, type, surface, 1) == kCGLBadValue);
    CHECK(CGLTexImageIOSurface2D(context, GL_TEXTURE_RECTANGLE_ARB, GL_RGBA8, 32, 4, GL_LUMINANCE, GL_UNSIGNED_BYTE, surface, 0) == kCGLBadValue);
    CHECK(CGLTexImageIOSurface2D(context, GL_TEXTURE_RECTANGLE_ARB, GL_RGBA8, 32, 4, GL_BGRA, type, NULL, 0) == kCGLBadValue);
    CHECK(CGLTexImageIOSurface2D(NULL, GL_TEXTURE_RECTANGLE_ARB, GL_RGBA8, 32, 4, GL_BGRA, type, surface, 0) == kCGLBadContext);
    glDeleteTextures(1, &texture);
    CFRelease(surface);
    CGLSetCurrentContext(NULL);
    CGLDestroyContext(context);
}

static void TestAppleExtensions(void) {
    CGLContextObj context = Make((CGLPixelFormatAttribute)kCGLOGLPVersion_Legacy, NULL);
    CGLSetCurrentContext(context);
    GLuint fences[2] = {0};
    glGenFencesAPPLE(2, fences);
    CHECK(fences[0] && fences[1] && fences[0] != fences[1]);
    glSetFenceAPPLE(fences[0]);
    glFinishFenceAPPLE(fences[0]);
    CHECK(glIsFenceAPPLE(fences[0]) && glTestFenceAPPLE(fences[0]) && !glIsFenceAPPLE(0));
    glDeleteFencesAPPLE(2, fences);
#ifndef SYSTEM
    // Handles are as wide as pointers here, and half as wide in the engine.
    GLhandleARB shader = glCreateShaderObjectARB(GL_VERTEX_SHADER_ARB), attached[2] = {0};
    GLsizei count = 0;
    CHECK(shader == (GLhandleARB)41 && glGetHandleARB(GL_PROGRAM_OBJECT_ARB) == (GLhandleARB)42);
    glGetAttachedObjectsARB(shader, 2, &count, attached);
    CHECK(count == 2 && attached[0] == (GLhandleARB)7 && attached[1] == (GLhandleARB)0xFFFFFFF0);
    int (*drawn)(void) = (int (*)(void))dlsym(RTLD_DEFAULT, "MockVertices");
    if (!drawn) drawn = (int (*)(void))dlsym(dlopen(getenv("TKP_EGL_LIBRARY"), RTLD_NOW), "MockVertices");
    const GLushort indices[] = {0, 0, 5, 1};
    drawn();
    glElementPointerAPPLE(GL_UNSIGNED_SHORT, indices);
    glDrawElementArrayAPPLE(GL_POINTS, 2, 2);
    CHECK(drawn() == 10);
    // A function that the engine hasn't.
    CHECK(glGenLists(1) == 0);
#endif
    CGLSetCurrentContext(NULL);
    CGLDestroyContext(context);
#ifndef SYSTEM
    // Without a context, which ends a program on the system.
    CHECK(!glGetString(GL_VERSION) && glGetError() == 0);
#endif
}

// MARK: - GLU

static bool Near(const double *a, const double *b, int count) {
    for (int i = 0; i < count; i++) if (fabs(a[i] - b[i]) > 1e-6) return false;
    return true;
}

static void TestMatrices(void) {
    CGLContextObj context = Make((CGLPixelFormatAttribute)kCGLOGLPVersion_Legacy, NULL), other = Make((CGLPixelFormatAttribute)kCGLOGLPVersion_Legacy, NULL);
    CGLSetCurrentContext(context);
    GLdouble m[16], x = -9, y = -9, z = -9, w = -9;
    const GLdouble unit[16] = {1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1}, none[16] = {0};
    const GLint view[4] = {0, 0, 100, 50};
    gluLookAt(0, 0, 5, 0, 0, 0, 0, 1, 0);
    glGetDoublev(GL_MODELVIEW_MATRIX, m);
    CHECK(Near(m, (double[]){1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, -5, 1}, 16));
    glLoadIdentity();
    gluPerspective(90, 2, 1, 3);
    glGetDoublev(GL_MODELVIEW_MATRIX, m);
    CHECK(Near(m, (double[]){0.5, 0, 0, 0, 0, 1, 0, 0, 0, 0, -2, -1, 0, 0, -3, 0}, 16));
    glLoadIdentity();
    gluPerspective(90, 0, 1, 3);
    glGetDoublev(GL_MODELVIEW_MATRIX, m);
    CHECK(Near(m, unit, 16));
    gluOrtho2D(-1, 3, 0, 8);
    glGetDoublev(GL_MODELVIEW_MATRIX, m);
    CHECK(Near(m, (double[]){0.5, 0, 0, 0, 0, 0.25, 0, 0, 0, 0, -1, 0, -0.5, -1, 0, 1}, 16));
    glLoadIdentity();
    gluPickMatrix(50, 25, 10, 5, view);
    glGetDoublev(GL_MODELVIEW_MATRIX, m);
    CHECK(Near(m, (double[]){10, 0, 0, 0, 0, 10, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1}, 16));
    CHECK(gluProject(0.5, 0, 0, unit, unit, view, &x, &y, &z) == GL_TRUE && x == 75 && y == 25 && z == 0.5);
    CHECK(gluUnProject(75, 25, 0.5, unit, unit, view, &x, &y, &z) == GL_TRUE && fabs(x - 0.5) < 1e-9 && fabs(y) < 1e-9);
    CHECK(gluUnProject4(75, 25, 0.5, 2, unit, unit, view, 0, 1, &x, &y, &z, &w) == GL_TRUE && fabs(w - 2) < 1e-9 && fabs(x - 0.5) < 1e-9);
    x = -9;
    CHECK(gluUnProject(75, 25, 0.5, unit, none, view, &x, &y, &z) == GL_FALSE && x == -9);
    CHECK(!strcmp((const char *)gluGetString(GLU_VERSION), "1.3 MacOSX") && !*gluGetString(GLU_EXTENSIONS) && !gluGetString(5));
    CHECK(!strcmp((const char *)gluErrorString(GL_INVALID_ENUM), "invalid enumerant") && !gluErrorString(99));
    CHECK(!gluCheckExtension((const GLubyte *)"GL_A", (const GLubyte *)"GL_AB") && gluCheckExtension((const GLubyte *)"GL_AB", (const GLubyte *)"GL_A GL_AB"));
#ifndef SYSTEM
    // In a context that isn't the current one.
    glLoadIdentity();
    void (*ortho)(CGLContextObj, GLdouble, GLdouble, GLdouble, GLdouble) = (void *)dlsym(RTLD_DEFAULT, "gluOrtho2DCTX");
    CHECK(ortho != NULL);
    if (ortho) ortho(other, -1, 3, 0, 8);
    glGetDoublev(GL_MODELVIEW_MATRIX, m);
    CHECK(Near(m, unit, 16) && CGLGetCurrentContext() == context);
    CGLSetCurrentContext(other);
    glGetDoublev(GL_MODELVIEW_MATRIX, m);
    CHECK(m[0] == 0.5);
#endif
    CGLSetCurrentContext(NULL);
    CGLDestroyContext(context);
    CGLDestroyContext(other);
}

static GLenum lastError;
static void Failed(GLenum code) { lastError = code; }

static void TestQuadrics(void) {
    CGLContextObj context = Make((CGLPixelFormatAttribute)kCGLOGLPVersion_Legacy, NULL);
    CGLSetCurrentContext(context);
    GLUquadric *quadric = gluNewQuadric();
    gluQuadricCallback(quadric, GLU_ERROR, (Function)Failed);
    gluQuadricDrawStyle(quadric, 5);
    CHECK(lastError == GLU_INVALID_ENUM);
    lastError = 0;
    gluSphere(quadric, -1, 4, 3);
    CHECK(lastError == GLU_INVALID_VALUE);
    lastError = 0;
#ifndef SYSTEM
    void *mock = dlopen(getenv("TKP_EGL_LIBRARY"), RTLD_NOW);
    int (*vertices)(void) = (int (*)(void))dlsym(mock, "MockVertices"), (*begins)(void) = (int (*)(void))dlsym(mock, "MockBegins");
    vertices(), begins();
    gluQuadricTexture(quadric, GL_TRUE);
    gluCylinder(quadric, 1, 1, 2, 8, 3);
    CHECK(vertices() == 3 * 18 && begins() == 3);
    gluQuadricDrawStyle(quadric, GLU_POINT);
    gluDisk(quadric, 1, 2, 8, 1);
    CHECK(vertices() > 0 && begins() == 1 && !lastError);
#endif
    gluDeleteQuadric(quadric);
    CGLSetCurrentContext(NULL);
    CGLDestroyContext(context);
}

static void TestImages(void) {
    CGLContextObj context = Make((CGLPixelFormatAttribute)kCGLOGLPVersion_Legacy, NULL);
    CGLSetCurrentContext(context);
    const GLubyte ramp[16] = {0, 10, 20, 30, 40, 50, 60, 70, 80, 90, 100, 110, 120, 130, 140, 250};
    GLubyte out[16] = {0};
    GLuint texture;
    GLint size = 0;
    CHECK(gluScaleImage(GL_LUMINANCE, 4, 4, GL_UNSIGNED_BYTE, ramp, 2, 2, GL_UNSIGNED_BYTE, out) == 0);
    // Rows are aligned to 4 bytes.
    CHECK(out[0] == 25 && out[1] == 45 && out[4] == 105 && out[5] == 150);
    CHECK(gluScaleImage(GL_LUMINANCE, -1, 4, GL_UNSIGNED_BYTE, ramp, 2, 2, GL_UNSIGNED_BYTE, out) == GLU_INVALID_VALUE);
    CHECK(gluScaleImage(5, 4, 4, GL_UNSIGNED_BYTE, ramp, 2, 2, GL_UNSIGNED_BYTE, out) == GLU_INVALID_ENUM);
    CHECK(gluScaleImage(GL_LUMINANCE, 0, 4, GL_UNSIGNED_BYTE, ramp, 2, 2, GL_UNSIGNED_BYTE, out) == 0);
    glPixelStorei(GL_UNPACK_ALIGNMENT, 1);
    glPixelStorei(GL_PACK_ALIGNMENT, 1);
    glGenTextures(1, &texture);
    glBindTexture(GL_TEXTURE_2D, texture);
    CHECK(gluBuild2DMipmaps(GL_TEXTURE_2D, GL_LUMINANCE8, 3, 5, GL_LUMINANCE, GL_UNSIGNED_BYTE, ramp) == 0);
    glGetTexLevelParameteriv(GL_TEXTURE_2D, 0, GL_TEXTURE_WIDTH, &size);
    CHECK(size == 4);
    glGetTexImage(GL_TEXTURE_2D, 0, GL_LUMINANCE, GL_UNSIGNED_BYTE, out);
    CHECK(!memcmp(out, (GLubyte[]){6, 12, 19, 26, 42, 48, 55, 62, 78, 84, 91, 98, 114, 120, 127, 134}, 16));
    glGetTexImage(GL_TEXTURE_2D, 1, GL_LUMINANCE, GL_UNSIGNED_BYTE, out);
    CHECK(!memcmp(out, (GLubyte[]){27, 41, 99, 113}, 4));
    glGetTexImage(GL_TEXTURE_2D, 2, GL_LUMINANCE, GL_UNSIGNED_BYTE, out);
    CHECK(out[0] == 70);
    glGetIntegerv(GL_UNPACK_ALIGNMENT, &size);
    CHECK(size == 1);
    CHECK(gluBuild2DMipmaps(GL_TEXTURE_2D, GL_LUMINANCE8, 0, 5, GL_LUMINANCE, GL_UNSIGNED_BYTE, ramp) == GLU_INVALID_VALUE);
    CHECK(gluBuild2DMipmapLevels(GL_TEXTURE_2D, GL_LUMINANCE8, 4, 4, GL_LUMINANCE, GL_UNSIGNED_BYTE, 1, 0, 2, ramp) == GLU_INVALID_VALUE);
    CGLSetCurrentContext(NULL);
    CGLDestroyContext(context);
}

static NSMutableArray<NSNumber *> *log_;
static int combined;
static void *polygon;
static GLenum lastMode;
static void Began(GLenum mode) { lastMode = mode; }
static void BeganWithData(GLenum mode, void *data) { lastMode = mode; polygon = data; }
static void Added(void *data) { [log_ addObject:@((long)data)]; }
static void Ended(void) {}
static void Flagged(GLboolean flag) {}
static void Combined(GLdouble place[3], void *from[4], GLfloat weights[4], void **out) {
    combined++;
    CHECK(place[0] == 2 && place[1] == 2 && fabsf(weights[0] + weights[1] + weights[2] + weights[3] - 1) < 1e-5f);
    *out = (void *)99;
}

static void Contour(GLUtesselator *tess, int count, const double *points, long first) {
    static double kept[64][3];
    gluTessBeginContour(tess);
    for (long i = 0; i < count; i++) {
        double *place = kept[first + i];
        place[0] = points[i * 2], place[1] = points[i * 2 + 1], place[2] = 0;
        gluTessVertex(tess, place, (void *)(first + i));
    }
    gluTessEndContour(tess);
}

static void TestTessellator(void) {
    GLUtesselator *tess = gluNewTess();
    GLdouble value = -9;
    log_ = [NSMutableArray array];
    gluTessCallback(tess, GLU_TESS_ERROR, (Function)Failed);
    gluTessCallback(tess, GLU_TESS_BEGIN, (Function)Began);
    gluTessCallback(tess, GLU_TESS_VERTEX, (Function)Added);
    gluTessCallback(tess, GLU_TESS_END, (Function)Ended);
    gluGetTessProperty(tess, GLU_TESS_WINDING_RULE, &value);
    CHECK(value == GLU_TESS_WINDING_ODD);
    lastError = 0;
    gluTessProperty(tess, GLU_TESS_WINDING_RULE, -1);
    CHECK(lastError == GLU_INVALID_VALUE);
    lastError = 0;
    gluTessProperty(tess, GLU_TESS_WINDING_RULE, 5);
    gluGetTessProperty(tess, GLU_TESS_BOUNDARY_ONLY, &value);
    CHECK(!lastError && value == 1);
    gluTessProperty(tess, GLU_TESS_BOUNDARY_ONLY, GL_FALSE);
    lastError = 0;
    gluTessProperty(tess, 5, 5);
    CHECK(lastError == GLU_INVALID_ENUM);

    const double square[] = {0, 0, 4, 0, 4, 4, 0, 4}, hole[] = {1, 1, 1, 3, 3, 3, 3, 1}, bow[] = {0, 0, 4, 4, 4, 0, 0, 4};
    lastError = 0;
    gluTessBeginPolygon(tess, NULL);
    Contour(tess, 4, square, 0);
    gluTessEndPolygon(tess);
    CHECK([log_ isEqual:@[@0, @1, @2, @3]] && lastMode == GL_TRIANGLE_FAN && !lastError);
    // Only triangles come when the program wants to know the edges.
    [log_ removeAllObjects];
    gluTessCallback(tess, GLU_TESS_EDGE_FLAG, (Function)Flagged);
    gluTessCallback(tess, GLU_TESS_BEGIN_DATA, (Function)BeganWithData);
    gluTessBeginPolygon(tess, (void *)77);
    Contour(tess, 4, square, 0);
    Contour(tess, 4, hole, 4);
    gluTessEndPolygon(tess);
    CHECK(log_.count == 24 && lastMode == GL_TRIANGLES && polygon == (void *)77 && !lastError);
    // Contours that cross need a function that makes vertices.
    [log_ removeAllObjects];
    gluTessBeginPolygon(tess, NULL);
    Contour(tess, 4, bow, 0);
    gluTessEndPolygon(tess);
    CHECK(lastError == GLU_TESS_NEED_COMBINE_CALLBACK && !log_.count);
    lastError = 0;
    gluTessCallback(tess, GLU_TESS_COMBINE, (Function)Combined);
    gluTessBeginPolygon(tess, NULL);
    Contour(tess, 4, bow, 0);
    gluTessEndPolygon(tess);
    CHECK(combined == 1 && log_.count == 6 && [log_ containsObject:@99] && !lastError);
    // Outlines, by the older functions.
    [log_ removeAllObjects];
    gluTessProperty(tess, GLU_TESS_BOUNDARY_ONLY, GL_TRUE);
    gluBeginPolygon(tess);
    for (long i = 0; i < 4; i++) gluTessVertex(tess, (double[]){square[i * 2], square[i * 2 + 1], 0}, (void *)i);
    gluEndPolygon(tess);
    CHECK(log_.count == 4 && lastMode == GL_LINE_LOOP);
    // Calls that are missing.
    lastError = 0;
    gluTessEndPolygon(tess);
    CHECK(lastError == GLU_TESS_MISSING_BEGIN_POLYGON);
    gluDeleteTess(tess);
}

static NSMutableString *shapes;
static void CurveBegan(GLenum mode) { [shapes appendFormat:@"[%u", mode]; }
static void CurveVertex(GLfloat *v) { [shapes appendFormat:@" %g,%g,%g", v[0], v[1], v[2]]; }
static void CurveEnded(void) { [shapes appendString:@"]"]; }

static void TestNurbs(void) {
    CGLContextObj context = Make((CGLPixelFormatAttribute)kCGLOGLPVersion_Legacy, NULL);
    CGLSetCurrentContext(context);
    GLUnurbs *nurbs = gluNewNurbsRenderer();
    GLfloat value = -9;
    gluGetNurbsProperty(nurbs, GLU_SAMPLING_TOLERANCE, &value);
    CHECK(value == 50);
    gluGetNurbsProperty(nurbs, GLU_DISPLAY_MODE, &value);
    CHECK(value == GLU_FILL);
    gluNurbsCallback(nurbs, GLU_NURBS_ERROR, (Function)Failed);
    lastError = 0;
    gluNurbsProperty(nurbs, 5, 1);
    CHECK(lastError == GLU_INVALID_ENUM);
    shapes = [NSMutableString string];
    gluNurbsCallback(nurbs, GLU_NURBS_BEGIN, (Function)CurveBegan);
    gluNurbsCallback(nurbs, GLU_NURBS_VERTEX, (Function)CurveVertex);
    gluNurbsCallback(nurbs, GLU_NURBS_END, (Function)CurveEnded);
    gluNurbsProperty(nurbs, GLU_NURBS_MODE, GLU_NURBS_TESSELLATOR);
    gluNurbsProperty(nurbs, GLU_SAMPLING_METHOD, GLU_DOMAIN_DISTANCE);
    gluNurbsProperty(nurbs, GLU_U_STEP, 1);
    gluNurbsProperty(nurbs, GLU_V_STEP, 1);
    GLfloat knots[] = {0, 0, 1, 1}, line[] = {0, 0, 0, 4, 2, 0}, square[] = {0, 0, 0, 0, 4, 0, 4, 0, 0, 4, 4, 0};
    lastError = 0;
    gluBeginCurve(nurbs);
    gluNurbsCurve(nurbs, 4, knots, 3, line, 2, GL_MAP1_VERTEX_3);
    gluEndCurve(nurbs);
    CHECK([shapes isEqual:@"[3 0,0,0 2,1,0 4,2,0]"] && !lastError);
    [shapes setString:@""];
    gluBeginSurface(nurbs);
    gluNurbsSurface(nurbs, 4, knots, 4, knots, 6, 3, square, 2, 2, GL_MAP2_VERTEX_3);
    gluEndSurface(nurbs);
    CHECK([shapes hasPrefix:@"[8 "] && !lastError);
    gluEndCurve(nurbs);
    CHECK(lastError == GLU_NURBS_ERROR7);
    gluDeleteNurbsRenderer(nurbs);
    CGLSetCurrentContext(NULL);
    CGLDestroyContext(context);
}

int main(void) {
    @autoreleasepool {
        setvbuf(stdout, NULL, _IONBF, 0);
        if (getenv("TKP_PLATFORM_LIBRARY")) setenv("TKP_EGL_LIBRARY", getenv("TKP_PLATFORM_LIBRARY"), 1);
        TestFormats();
        TestLibrary();
        TestContexts();
        TestStrings();
        TestTableAndThreads();
        TestSurfaces();
        TestAppleExtensions();
        TestMatrices();
        TestQuadrics();
        TestImages();
        TestTessellator();
        TestNurbs();
#ifndef SYSTEM
        int (*contexts)(void) = (int (*)(void))dlsym(dlopen(getenv("TKP_EGL_LIBRARY"), RTLD_NOW), "MockContexts");
        CHECK(contexts() == 0);
#endif
        printf("OpenGL: %d checks, %d failures\n", checks, failures);
        return failures != 0;
    }
}
