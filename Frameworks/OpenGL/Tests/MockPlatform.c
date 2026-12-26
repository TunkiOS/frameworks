// A tiny engine: EGL, and as much of OpenGL as the tests call. Matrices and state are kept, textures are bytes, and what is between
// glBegin and glEnd is counted.
#include <pthread.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

typedef struct { int width, height, size; uint8_t *bytes; } Image;
typedef struct { Image textures[64][8]; unsigned next; int users; } Shared;
typedef struct Context {
    Shared *shared;
    int isCore, major, minor;
    double matrices[2][16];
    int mode, store[0x20];
    uint8_t enabled[0x10000];
    float clear[4];
    unsigned rectangle, plain, framebuffer, attached[8], attribute;
    pthread_t owner;
    int isOwned;
} Context;
static __thread Context *current;
static int contexts, vertices, begins;

static Image *Bound(unsigned target, int level) { return &current->shared->textures[(target == 0x84F5 ? current->rectangle : current->plain) % 64][level % 8]; }

static void GetIntegerv(unsigned name, int *values) {
    switch (name) {
    case 0x84F6: *values = (int)current->rectangle; break;
    case 0x0D33: case 0x8073: *values = 1024; break;
    case 0x821B: *values = 4; break;
    case 0x821C: *values = 6; break;
    case 0x0BA2: values[0] = values[1] = 0; values[2] = values[3] = 100; break;
    case 0x0BE1: *values = 1; break;
    default: *values = name >= 0x0CF0 && name < 0x0D10 ? current->store[name - 0x0CF0] : 0;
    }
}
static void GetDoublev(unsigned name, double *values) {
    if (name == 0x0BA6 || name == 0x0BA7) memcpy(values, current->matrices[name - 0x0BA6], sizeof current->matrices[0]);
    else if (name == 0x0C22) for (int i = 0; i < 4; i++) values[i] = current->clear[i];
    else values[0] = 0;
}
static void GetFloatv(unsigned name, float *values) { double all[16] = {0}; GetDoublev(name, all); for (int i = 0; i < (name == 0x0C22 ? 4 : 1); i++) values[i] = (float)all[i]; }
static const uint8_t *GetString(unsigned name) {
    return (const uint8_t *)(name == 0x1F02 ? (current->isCore ? "4.6 (Core Profile) Mock" : "4.6 Mock") : name == 0x8B8C ? "4.60" : name == 0x1F03 ? "GL_ARB_multitexture GL_EXT_mock" : "Mock");
}
static unsigned GetError(void) { return 0; }
static void MatrixMode(unsigned mode) { current->mode = mode == 0x1701; }
static void LoadIdentity(void) { for (int i = 0; i < 16; i++) current->matrices[current->mode][i] = i % 5 == 0; }
static void MultMatrixd(const double *m) {
    double *to = current->matrices[current->mode], out[16] = {0};
    for (int c = 0; c < 4; c++) for (int r = 0; r < 4; r++) for (int k = 0; k < 4; k++) out[c * 4 + r] += to[k * 4 + r] * m[c * 4 + k];
    memcpy(to, out, sizeof out);
}
static void Enable(unsigned name) { current->enabled[name & 0xFFFF] = 1; }
static void Disable(unsigned name) { current->enabled[name & 0xFFFF] = 0; }
static uint8_t IsEnabled(unsigned name) { return current->enabled[name & 0xFFFF]; }
static void ClearColor(float r, float g, float b, float a) { float all[] = {r, g, b, a}; memcpy(current->clear, all, sizeof all); }
static void PixelStorei(unsigned name, int value) { if (name >= 0x0CF0 && name < 0x0D10) current->store[name - 0x0CF0] = value; }
static void Begin(unsigned mode) { begins++; }
static void End(void) {}
static void Vertex(const double *v) { vertices++; }
static void Nothing(const double *v) {}
static void Finish(void) {}

static void GenTextures(int n, unsigned *names) { for (int i = 0; i < n; i++) names[i] = ++current->shared->next; }
static void DeleteTextures(int n, const unsigned *names) {}
static void BindTexture(unsigned target, unsigned name) { if (target == 0x84F5) current->rectangle = name; else current->plain = name; }
static int Size(unsigned format) { return format == 0x1909 ? 1 : format == 0x1907 ? 3 : 4; }
static int Row(int first, int width, int size) {
    int length = current->store[first + 2] ? current->store[first + 2] : width, alignment = current->store[first + 5];
    return (length * size + alignment - 1) / alignment * alignment;
}
static void SubImage(unsigned target, int level, int x, int y, int width, int height, unsigned format, unsigned type, const void *pixels) {
    Image *image = Bound(target, level);
    int row = Row(0, width, image->size);
    for (int i = 0; i < height; i++) memcpy(image->bytes + ((y + i) * image->width + x) * image->size, (const char *)pixels + i * row, (size_t)(width * image->size));
}
static void TexImage2D(unsigned target, int level, int internal, int width, int height, int border, unsigned format, unsigned type, const void *pixels) {
    Image *image = Bound(target, level);
    free(image->bytes);
    *image = (Image){width, height, Size(format), calloc((size_t)width * height, (size_t)Size(format))};
    if (pixels) SubImage(target, level, 0, 0, width, height, format, type, pixels);
}
static void GetTexImage(unsigned target, int level, unsigned format, unsigned type, void *pixels) {
    Image *image = Bound(target, level);
    int row = Row(0x10, image->width, image->size);
    for (int i = 0; i < image->height; i++) memcpy((char *)pixels + i * row, image->bytes + i * image->width * image->size, (size_t)(image->width * image->size));
}
static void LevelParameter(unsigned target, int level, unsigned name, int *value) { Image *image = Bound(target, level); *value = name == 0x1000 ? image->width : image->height; }
static void GenFramebuffers(int n, unsigned *names) { for (int i = 0; i < n; i++) names[i] = 1; }
static void BindFramebuffer(unsigned target, unsigned name) { current->framebuffer = name; }
static unsigned CheckFramebuffer(unsigned target) { return current->framebuffer ? 0x8CD5 : 0x8219; }
static void FramebufferTexture(unsigned target, unsigned place, unsigned kind, unsigned name, int level) { current->attached[current->framebuffer] = name; }
/// Clears the texture of the framebuffer, whose bytes are blue, green, red and alpha.
static void Clear(unsigned mask) {
    Image *image = &current->shared->textures[current->attached[current->framebuffer]][0];
    static const int order[] = {2, 1, 0, 3};
    for (int i = 0; i < image->width * image->height * 4; i++) image->bytes[i] = (uint8_t)(current->clear[order[i % 4]] * 255 + 0.5f);
}
static unsigned CreateShader(unsigned type) { return 41; }
static unsigned GetHandle(unsigned name) { return 42; }
static void GetAttached(unsigned container, int most, int *count, unsigned *names) { if (container == 41 && most > 1) { names[0] = 7; names[1] = 0xFFFFFFF0; *count = 2; } }
static void DrawElements(unsigned mode, int count, unsigned type, const void *indices) { vertices += count * ((const unsigned short *)indices)[0]; }
static void VertexAttrib(unsigned index, float x) { current->attribute = index; }

void *eglGetProcAddress(const char *name) {
    static const struct { const char *name; void *function; } functions[] = {
        {"glGetIntegerv", GetIntegerv}, {"glGetDoublev", GetDoublev}, {"glGetFloatv", GetFloatv}, {"glGetString", GetString}, {"glGetError", GetError},
        {"glMatrixMode", MatrixMode}, {"glLoadIdentity", LoadIdentity}, {"glMultMatrixd", MultMatrixd}, {"glEnable", Enable}, {"glDisable", Disable},
        {"glIsEnabled", IsEnabled}, {"glClearColor", ClearColor}, {"glPixelStorei", PixelStorei}, {"glBegin", Begin}, {"glEnd", End},
        {"glVertex3dv", Vertex}, {"glNormal3dv", Nothing}, {"glTexCoord4dv", Nothing}, {"glFinish", Finish}, {"glFlush", Finish},
        {"glGenTextures", GenTextures}, {"glDeleteTextures", DeleteTextures}, {"glBindTexture", BindTexture}, {"glTexImage2D", TexImage2D},
        {"glTexSubImage2D", SubImage}, {"glGetTexImage", GetTexImage}, {"glGetTexLevelParameteriv", LevelParameter},
        {"glGenFramebuffers", GenFramebuffers}, {"glBindFramebuffer", BindFramebuffer}, {"glCheckFramebufferStatus", CheckFramebuffer},
        {"glFramebufferTexture2D", FramebufferTexture}, {"glClear", Clear}, {"glCreateShaderObjectARB", CreateShader}, {"glGetHandleARB", GetHandle},
        {"glGetAttachedObjectsARB", GetAttached}, {"glDrawElements", DrawElements}, {"glVertexAttrib1f", VertexAttrib},
    };
    for (size_t i = 0; i < sizeof functions / sizeof *functions; i++) if (!strcmp(name, functions[i].name)) return functions[i].function;
    return NULL;
}
void *eglGetDisplay(void *native) { return &contexts; }
unsigned eglInitialize(void *display, int *major, int *minor) { return 1; }
const char *eglQueryString(void *display, int name) { return "EGL_KHR_no_config_context EGL_KHR_surfaceless_context"; }
unsigned eglBindAPI(unsigned api) { return api == 0x30A2; }
void *eglCreateContext(void *display, void *config, void *shared, const int *attributes) {
    Context *context = calloc(1, sizeof *context);
    context->shared = shared ? ((Context *)shared)->shared : calloc(1, sizeof(Shared));
    context->shared->users++;
    context->isCore = attributes[0] == 0x3098;
    if (context->isCore) { context->major = attributes[1]; context->minor = attributes[3]; }
    context->store[0x05] = context->store[0x15] = 4;
    for (int m = 0; m < 2; m++) for (int i = 0; i < 16; i += 5) context->matrices[m][i] = 1;
    contexts++;
    return context;
}
unsigned eglDestroyContext(void *display, void *context) { contexts--; free(context); return 1; }
/// As in a real one, a context is current on one thread at most.
unsigned eglMakeCurrent(void *display, void *draw, void *read, void *made) {
    Context *context = made;
    if (context && context->isOwned && !pthread_equal(context->owner, pthread_self())) return 0;
    if (current) current->isOwned = 0;
    current = context;
    if (context) { context->owner = pthread_self(); context->isOwned = 1; }
    return 1;
}
/// For the tests: how many contexts, vertices and glBegin there were.
int MockContexts(void) { return contexts; }
int MockVertices(void) { int all = vertices; vertices = 0; return all; }
int MockBegins(void) { int all = begins; begins = 0; return all; }
