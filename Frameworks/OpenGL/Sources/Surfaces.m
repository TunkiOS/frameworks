// Textures over the memory of an IOSurface. The engine doesn't share it: a texture is a copy, which is taken again when the texture
// is bound after a change, and put back when it was drawn into and the program flushes.
#include "Calls.h"
#include <IOSurface/IOSurface.h>
#include <OpenGL/CGLIOSurface.h>
#include <pthread.h>
#include <stdlib.h>

typedef struct Entry {
    struct Entry *next;
    void *group;
    GLuint texture;
    IOSurfaceRef surface;
    GLenum target, format, type;
    GLsizei width, height;
    uint32_t seed;
    bool isDrawnInto;
} Entry;

static pthread_mutex_t lock = PTHREAD_MUTEX_INITIALIZER;
static Entry *entries;

static void *Group(void) {
    GLObject *object = GLCurrentObject();
    return object ? GLObjectGroup(object) : NULL;
}

static Entry **Find(void *group, GLuint texture) {
    Entry **place = &entries;
    while (*place && ((*place)->group != group || (*place)->texture != texture)) place = &(*place)->next;
    return place;
}

static void Remove(Entry **place) {
    Entry *entry = *place;
    *place = entry->next;
    CFRelease(entry->surface);
    free(entry);
}

/// What of the texture the surface has.
static GLsizei Least(GLsizei size, size_t has) { return (size_t)size < has ? size : (GLsizei)has; }

enum { alignment, rowLength, skipRows, skipPixels, swapBytes, buffer, settings };
static const GLenum unpacking[settings] = {
    GL_UNPACK_ALIGNMENT, GL_UNPACK_ROW_LENGTH, GL_UNPACK_SKIP_ROWS, GL_UNPACK_SKIP_PIXELS, GL_UNPACK_SWAP_BYTES, GL_PIXEL_UNPACK_BUFFER_BINDING,
};
static const GLenum packing[settings] = {
    GL_PACK_ALIGNMENT, GL_PACK_ROW_LENGTH, GL_PACK_SKIP_ROWS, GL_PACK_SKIP_PIXELS, GL_PACK_SWAP_BYTES, GL_PIXEL_PACK_BUFFER_BINDING,
};

/// Has the rows of a surface for the next transfer, and keeps what was there.
static void Set(const GLenum *names, GLenum target, GLint *old, GLint length) {
    for (int i = 0; i < settings; i++) {
        old[i] = 0;
        glGetIntegerv(names[i], &old[i]);
        if (i != buffer) glPixelStorei(names[i], i == alignment ? 1 : i == rowLength ? length : 0);
    }
    if (old[buffer]) glBindBuffer(target, 0);
}

static void Restore(const GLenum *names, GLenum target, const GLint *old) {
    for (int i = 0; i < buffer; i++) glPixelStorei(names[i], old[i]);
    if (old[buffer]) glBindBuffer(target, (GLuint)old[buffer]);
}

static GLint RowLength(IOSurfaceRef surface) { return (GLint)(IOSurfaceGetBytesPerRow(surface) / IOSurfaceGetBytesPerElement(surface)); }

static void Read(Entry *entry) {
    GLint old[settings];
    entry->seed = IOSurfaceGetSeed(entry->surface);
    if (IOSurfaceLock(entry->surface, kIOSurfaceLockReadOnly, NULL)) return;
    Set(unpacking, GL_PIXEL_UNPACK_BUFFER, old, RowLength(entry->surface));
    glTexSubImage2D(entry->target, 0, 0, 0, Least(entry->width, IOSurfaceGetWidth(entry->surface)), Least(entry->height, IOSurfaceGetHeight(entry->surface)),
                    entry->format, entry->type, IOSurfaceGetBaseAddress(entry->surface));
    Restore(unpacking, GL_PIXEL_UNPACK_BUFFER, old);
    IOSurfaceUnlock(entry->surface, kIOSurfaceLockReadOnly, NULL);
}

static void Write(Entry *entry) {
    // A texture that is larger than its surface would go past the end.
    if ((size_t)entry->width > IOSurfaceGetWidth(entry->surface) || (size_t)entry->height > IOSurfaceGetHeight(entry->surface)) return;
    GLint old[settings], bound = 0;
    if (IOSurfaceLock(entry->surface, 0, NULL)) return;
    glGetIntegerv(GL_TEXTURE_BINDING_RECTANGLE_ARB, &bound);
    Set(packing, GL_PIXEL_PACK_BUFFER, old, RowLength(entry->surface));
    static void *bind;
    if (GLEnter(&bind, "glBindTexture")) {
        ((__typeof__(&glBindTexture))bind)(entry->target, entry->texture);
        GLLeave();
        glGetTexImage(entry->target, 0, entry->format, entry->type, IOSurfaceGetBaseAddress(entry->surface));
    }
    if (GLEnter(&bind, "glBindTexture")) {
        ((__typeof__(&glBindTexture))bind)(entry->target, (GLuint)bound);
        GLLeave();
    }
    Restore(packing, GL_PIXEL_PACK_BUFFER, old);
    IOSurfaceUnlock(entry->surface, 0, NULL);
    entry->seed = IOSurfaceGetSeed(entry->surface);
}

void GLSurfacesWrite(void) {
    void *group = Group();
    if (!group) return;
    pthread_mutex_lock(&lock);
    for (Entry *entry = entries; entry; entry = entry->next) if (entry->group == group && entry->isDrawnInto) Write(entry);
    pthread_mutex_unlock(&lock);
}

void GLSurfacesBind(unsigned target, unsigned texture) {
    if (target != GL_TEXTURE_RECTANGLE_ARB || !texture) return;
    pthread_mutex_lock(&lock);
    Entry *entry = *Find(Group(), texture);
    if (entry && entry->seed != IOSurfaceGetSeed(entry->surface)) Read(entry);
    pthread_mutex_unlock(&lock);
}

void GLSurfacesAttach(unsigned target, unsigned texture) {
    if (target != GL_TEXTURE_RECTANGLE_ARB || !texture) return;
    pthread_mutex_lock(&lock);
    Entry *entry = *Find(Group(), texture);
    if (entry) entry->isDrawnInto = true;
    pthread_mutex_unlock(&lock);
}

void GLSurfacesForget(int count, const unsigned *textures) {
    void *group = Group();
    if (!group || !textures) return;
    pthread_mutex_lock(&lock);
    for (int i = 0; i < count; i++) {
        Entry **place = Find(group, textures[i]);
        if (*place) Remove(place);
    }
    pthread_mutex_unlock(&lock);
}

/// Has the texture of the rectangle target show a surface.
CGLError CGLTexImageIOSurface2D(CGLContextObj context, GLenum target, GLenum internal_format, GLsizei width, GLsizei height, GLenum format, GLenum type, IOSurfaceRef surface, GLuint plane) {
    if (!context) return kCGLBadContext;
    if (!surface || target != GL_TEXTURE_RECTANGLE_ARB || plane || width <= 0 || height <= 0) return kCGLBadValue;
    int size = OpenGLPixelSize(format, type);
    if (size && (size_t)size != IOSurfaceGetBytesPerElement(surface)) return kCGLBadValue;
    CGLContextObj before = CGLGetCurrentContext();
    if (before != context) CGLSetCurrentContext(context);
    GLint texture = 0;
    glGetIntegerv(GL_TEXTURE_BINDING_RECTANGLE_ARB, &texture);
    glTexImage2D(target, 0, (GLint)internal_format, width, height, 0, format, type, NULL);
    Entry *entry = calloc(1, sizeof *entry);
    *entry = (Entry){NULL, Group(), (GLuint)texture, (IOSurfaceRef)CFRetain(surface), target, format, type, width, height, 0, false};
    pthread_mutex_lock(&lock);
    Entry **old = Find(entry->group, entry->texture);
    if (*old) {
        entry->isDrawnInto = (*old)->isDrawnInto;
        Remove(old);
    }
    Read(entry);
    entry->next = entries;
    entries = entry;
    pthread_mutex_unlock(&lock);
    if (before != context) CGLSetCurrentContext(before);
    return kCGLNoError;
}
