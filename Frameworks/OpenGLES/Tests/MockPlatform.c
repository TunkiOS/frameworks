// A tiny engine: EGL, and as much of OpenGL ES as the tests call. Renderbuffers have one color, which glClear sets, and
// textures the pixels they were given last.
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

typedef struct { int api; struct { int width, height; uint8_t color[4]; unsigned format; } buffers[64]; unsigned bound, framebuffer, readFramebuffer, attached[64]; float clear[4]; int alignment; } Context;
static __thread Context *current;
static int contexts;
static char shader[256];
static uint8_t texture[4];
static unsigned textureFormat;

static void Integer(unsigned name, int *value) {
    switch (name) {
    case 0x8CA7: *value = (int)current->bound; break;
    case 0x8CA6: case 0x8CAA: *value = (int)current->framebuffer; break;
    case 0x0D05: case 0x0CF5: *value = current->alignment; break;
    case 0x8D57: *value = 4; break;
    default: *value = 0;
    }
}
static const uint8_t *String(unsigned name) { return (const uint8_t *)(name == 0x1F03 ? "GL_MOCK" : "Mock"); }
static void GenRenderbuffers(int n, unsigned *names) { static unsigned next; for (int i = 0; i < n; i++) names[i] = 1 + next++ % 62; }
static void GenFramebuffers(int n, unsigned *names) { static unsigned next; for (int i = 0; i < n; i++) names[i] = 1 + next++ % 62; }
static void Delete(int n, const unsigned *names) {}
static void BindRenderbuffer(unsigned target, unsigned name) { current->bound = name; }
static void BindFramebuffer(unsigned target, unsigned name) {
    if (target != 0x8CA8) current->framebuffer = name;
    if (target != 0x8CA9) current->readFramebuffer = name;
}
static void Storage(unsigned target, unsigned format, int width, int height) {
    current->buffers[current->bound].width = width;
    current->buffers[current->bound].height = height;
    current->buffers[current->bound].format = format;
}
static void SampledStorage(unsigned target, int samples, unsigned format, int width, int height) { Storage(target, format, width, height); }
static void Blit(int x, int y, int right, int top, int toX, int toY, int toRight, int toTop, unsigned mask, unsigned filter) {
    memcpy(current->buffers[current->attached[current->framebuffer]].color, current->buffers[current->attached[current->readFramebuffer]].color, 4);
}
static void Parameter(unsigned target, unsigned name, int *value) {
    *value = name == 0x8D42 ? current->buffers[current->bound].width : name == 0x8D43 ? current->buffers[current->bound].height : (int)current->buffers[current->bound].format;
}
static void Attach(unsigned target, unsigned place, unsigned kind, unsigned name) { if (place == 0x8CE0) current->attached[current->framebuffer] = name; }
static void AttachmentParameter(unsigned target, unsigned place, unsigned name, int *value) {
    unsigned buffer = current->attached[target == 0x8CA8 ? current->readFramebuffer : current->framebuffer];
    *value = name == 0x8CD0 ? (buffer ? 0x8D41 : 0) : (int)buffer;
}
static void ClearColor(float r, float g, float b, float a) { float c[] = {r, g, b, a}; memcpy(current->clear, c, sizeof c); }
static void Clear(unsigned mask) {
    for (int i = 0; i < 4; i++) current->buffers[current->attached[current->framebuffer]].color[i] = (uint8_t)(current->clear[i] * 255 + 0.5f);
}
static void ReadPixels(int x, int y, int width, int height, unsigned format, unsigned type, void *pixels) {
    for (int i = 0; i < width * height; i++) memcpy((char *)pixels + i * 4, current->buffers[current->attached[current->readFramebuffer]].color, 4);
}
static void PixelStore(unsigned name, int value) { if (name == 0x0D05 || name == 0x0CF5) current->alignment = value; }
static void TexImage(unsigned target, int level, int internal, int width, int height, int border, unsigned format, unsigned type, const void *pixels) {
    textureFormat = format;
    if (pixels) memcpy(texture, pixels, 4);
}
static void ShaderSource(unsigned name, int count, const char *const *strings, const int *lengths) { snprintf(shader, sizeof shader, "%s", strings[0]); }
static void GetShaderSource(unsigned name, int size, int *length, char *text) { snprintf(text, (size_t)size, "%s", shader); }
static void GenTextures(int n, unsigned *names) { for (int i = 0; i < n; i++) names[i] = 1; }
static void BindTexture(unsigned target, unsigned name) {}
static void FramebufferTexture(unsigned target, unsigned place, unsigned kind, unsigned name, int level) {
    current->attached[current->framebuffer] = 63;
    memcpy(current->buffers[63].color, texture, 4);
}
static void Finish(void) {}
static unsigned Error(void) { return 0; }

void *eglGetProcAddress(const char *name) {
    static const struct { const char *name; void *function; } functions[] = {
        {"glGetIntegerv", Integer}, {"glGetString", String}, {"glGenRenderbuffers", GenRenderbuffers}, {"glGenFramebuffers", GenFramebuffers},
        {"glDeleteRenderbuffers", Delete}, {"glDeleteFramebuffers", Delete}, {"glBindRenderbuffer", BindRenderbuffer},
        {"glBindFramebuffer", BindFramebuffer}, {"glRenderbufferStorage", Storage}, {"glGetRenderbufferParameteriv", Parameter},
        {"glFramebufferRenderbuffer", Attach}, {"glGetFramebufferAttachmentParameteriv", AttachmentParameter}, {"glClearColor", ClearColor}, {"glClear", Clear}, {"glReadPixels", ReadPixels},
        {"glPixelStorei", PixelStore}, {"glTexImage2D", TexImage}, {"glShaderSource", ShaderSource}, {"glGetShaderSource", GetShaderSource},
        {"glGenTextures", GenTextures}, {"glBindTexture", BindTexture}, {"glFramebufferTexture2D", FramebufferTexture}, {"glRenderbufferStorageMultisample", SampledStorage}, {"glBlitFramebuffer", Blit}, {"glFinish", Finish}, {"glGetError", Error},
    };
    for (size_t i = 0; i < sizeof functions / sizeof *functions; i++) if (!strcmp(name, functions[i].name)) return functions[i].function;
    return NULL;
}
void *eglGetDisplay(void *native) { return &contexts; }
unsigned eglInitialize(void *display, int *major, int *minor) { return 1; }
const char *eglQueryString(void *display, int name) { return "EGL_KHR_no_config_context EGL_KHR_surfaceless_context"; }
unsigned eglBindAPI(unsigned api) { return 1; }
void *eglCreateContext(void *display, void *config, void *shared, const int *attributes) {
    Context *context = calloc(1, sizeof *context);
    context->api = attributes[1];
    context->alignment = 4;
    contexts++;
    return context;
}
unsigned eglDestroyContext(void *display, void *context) { contexts--; free(context); return 1; }
unsigned eglMakeCurrent(void *display, void *draw, void *read, void *context) { current = context; return 1; }
/// How many contexts there are, for the tests.
int MockContextCount(void) { return contexts; }
