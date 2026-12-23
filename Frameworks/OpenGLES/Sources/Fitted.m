// The functions that need more than a call of the engine's: PVRTC textures, which other GPUs can't sample, are decoded; Apple's
// multisampling is made of OpenGL ES 3's; shaders are fitted to stricter compilers; and the context describes itself as on iOS.
#define GLES_SILENCE_DEPRECATION 1
#import <OpenGLES/ES1/glext.h>
#import <OpenGLES/ES2/glext.h>
#import <OpenGLES/ES3/gl.h>
#include "Engine.h"
#include <stdlib.h>
#include <string.h>

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

#define CALL(name, ...) do { \
    static void *function; \
    if (GLEnter(&function, #name)) { ((__typeof__(&name))function)(__VA_ARGS__); GLLeave(); } \
} while (0)

/// The bits of a pixel in a PVRTC format, or 0 for others.
static int PVRTCBits(GLenum format) {
    switch (format) {
    case GL_COMPRESSED_RGB_PVRTC_4BPPV1_IMG: case GL_COMPRESSED_RGBA_PVRTC_4BPPV1_IMG: return 4;
    case GL_COMPRESSED_RGB_PVRTC_2BPPV1_IMG: case GL_COMPRESSED_RGBA_PVRTC_2BPPV1_IMG: return 2;
    default: return 0;
    }
}

/// Calls the block with the settings that pixels in memory are read with back to those of plain rows, and no buffer bound.
static void WithPlainRows(void (^body)(void)) {
    GLThread *thread = GLThreadCurrent();
    static const GLenum names[] = {GL_UNPACK_ALIGNMENT, GL_UNPACK_ROW_LENGTH, GL_UNPACK_SKIP_ROWS, GL_UNPACK_SKIP_PIXELS};
    GLint old[4] = {4, 0, 0, 0}, buffer = 0;
    // Before OpenGL ES 3 there is only the first.
    int count = !thread->context || thread->context->api < 3 ? 1 : 4;
    for (int i = 0; i < count; i++) {
        glGetIntegerv(names[i], &old[i]);
        glPixelStorei(names[i], i ? 0 : 4);
    }
    if (count == 4) {
        glGetIntegerv(GL_PIXEL_UNPACK_BUFFER_BINDING, &buffer);
        if (buffer) glBindBuffer(GL_PIXEL_UNPACK_BUFFER, 0);
    }
    body();
    if (buffer) glBindBuffer(GL_PIXEL_UNPACK_BUFFER, (GLuint)buffer);
    for (int i = 0; i < count; i++) glPixelStorei(names[i], old[i]);
}

/// The compressed data that a call gives: `data`, or a place in the bound buffer, which is mapped for the block.
static void WithData(const void *data, GLsizei size, void (^body)(const void *bytes)) {
    GLThread *thread = GLThreadCurrent();
    GLint buffer = 0;
    if (thread->context && thread->context->api >= 3) glGetIntegerv(GL_PIXEL_UNPACK_BUFFER_BINDING, &buffer);
    if (!buffer) return body(data);
    void *mapped = glMapBufferRange(GL_PIXEL_UNPACK_BUFFER, (GLintptr)data, size, GL_MAP_READ_BIT);
    if (!mapped) return;
    void *copy = malloc((size_t)size);
    memcpy(copy, mapped, (size_t)size);
    glUnmapBuffer(GL_PIXEL_UNPACK_BUFFER);
    body(copy);
    free(copy);
}

void glCompressedTexImage2D(GLenum target, GLint level, GLenum internalformat, GLsizei width, GLsizei height, GLint border, GLsizei imageSize, const GLvoid *data) {
    int bits = PVRTCBits(internalformat);
    if (!bits) { CALL(glCompressedTexImage2D, target, level, internalformat, width, height, border, imageSize, data); return; }
    WithData(data, imageSize, ^(const void *bytes) {
        void *pixels = bytes ? OpenGLESDecodePVRTC(bytes, imageSize, width, height, bits) : NULL;
        WithPlainRows(^{ glTexImage2D(target, level, GL_RGBA, width, height, 0, GL_RGBA, GL_UNSIGNED_BYTE, pixels); });
        free(pixels);
    });
}

void glCompressedTexSubImage2D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLsizei width, GLsizei height, GLenum format, GLsizei imageSize, const GLvoid *data) {
    int bits = PVRTCBits(format);
    if (!bits) { CALL(glCompressedTexSubImage2D, target, level, xoffset, yoffset, width, height, format, imageSize, data); return; }
    WithData(data, imageSize, ^(const void *bytes) {
        void *pixels = bytes ? OpenGLESDecodePVRTC(bytes, imageSize, width, height, bits) : NULL;
        if (!pixels) return;
        WithPlainRows(^{ glTexSubImage2D(target, level, xoffset, yoffset, width, height, GL_RGBA, GL_UNSIGNED_BYTE, pixels); });
        free(pixels);
    });
}

void glTexStorage2D(GLenum target, GLsizei levels, GLenum internalformat, GLsizei width, GLsizei height) {
    CALL(glTexStorage2D, target, levels, PVRTCBits(internalformat) ? GL_RGBA8 : internalformat, width, height);
}

GLvoid glTexStorage2DEXT(GLenum target, GLsizei levels, GLenum internalformat, GLsizei width, GLsizei height) {
    CALL(glTexStorage2DEXT, target, levels, PVRTCBits(internalformat) ? GL_RGBA8 : internalformat, width, height);
}

void glShaderSource(GLuint shader, GLsizei count, const GLchar *const *string, const GLint *length) {
    size_t size = 0;
    for (GLsizei i = 0; string && i < count; i++) if (string[i]) size += length && length[i] >= 0 ? (size_t)length[i] : strlen(string[i]);
    char *source = malloc(size + 1), *end = source;
    for (GLsizei i = 0; string && i < count; i++) {
        if (!string[i]) continue;
        size_t part = length && length[i] >= 0 ? (size_t)length[i] : strlen(string[i]);
        memcpy(end, string[i], part);
        end += part;
    }
    *end = 0;
    char *fitted = OpenGLESFittedShader(source);
    if (fitted) CALL(glShaderSource, shader, 1, (const GLchar *const *)&fitted, NULL);
    else CALL(glShaderSource, shader, count, string, length);
    free(fitted);
    free(source);
}

GLvoid glRenderbufferStorageMultisampleAPPLE(GLenum target, GLsizei samples, GLenum internalformat, GLsizei width, GLsizei height) {
    // More samples than there are is an error elsewhere.
    GLint most = 0;
    glGetIntegerv(GL_MAX_SAMPLES, &most);
    if (most > 0 && samples > most) samples = most;
    CALL(glRenderbufferStorageMultisampleAPPLE, target, samples, internalformat, width, height);
}

GLvoid glResolveMultisampleFramebufferAPPLE(void) {
    GLint kind = 0, name = 0, bound = 0, width = 0, height = 0;
    glGetFramebufferAttachmentParameteriv(GL_READ_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_FRAMEBUFFER_ATTACHMENT_OBJECT_TYPE, &kind);
    if (kind != GL_RENDERBUFFER) return;
    glGetFramebufferAttachmentParameteriv(GL_READ_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_FRAMEBUFFER_ATTACHMENT_OBJECT_NAME, &name);
    glGetIntegerv(GL_RENDERBUFFER_BINDING, &bound);
    glBindRenderbuffer(GL_RENDERBUFFER, (GLuint)name);
    glGetRenderbufferParameteriv(GL_RENDERBUFFER, GL_RENDERBUFFER_WIDTH, &width);
    glGetRenderbufferParameteriv(GL_RENDERBUFFER, GL_RENDERBUFFER_HEIGHT, &height);
    glBindRenderbuffer(GL_RENDERBUFFER, (GLuint)bound);
    glBlitFramebuffer(0, 0, width, height, 0, 0, width, height, GL_COLOR_BUFFER_BIT, GL_NEAREST);
}

/// One copy of each string for the life of the program, as programs keep them.
static const GLubyte *Kept(char *text) {
    if (!text) return NULL;
    static NSMutableDictionary<NSString *, NSValue *> *kept;
    static dispatch_once_t once;
    dispatch_once(&once, ^{ kept = [NSMutableDictionary new]; });
    NSString *key = @(text);
    @synchronized (kept) {
        NSValue *value = key ? kept[key] : nil;
        if (value) { free(text); return value.pointerValue; }
        if (key) kept[key] = [NSValue valueWithPointer:text];
        return (const GLubyte *)text;
    }
}

const GLubyte *glGetString(GLenum name) {
    static void *function;
    if (!GLEnter(&function, "glGetString")) return NULL;
    const GLubyte *text = ((__typeof__(&glGetString))function)(name);
    int api = GLThreadCurrent()->context->api;
    GLLeave();
    if (!text) return NULL;
    static void *blit;
    switch (name) {
    case GL_VERSION: return Kept(OpenGLESVersion(api, (const char *)text));
    case GL_SHADING_LANGUAGE_VERSION: return Kept(OpenGLESShadingLanguageVersion(api));
    case GL_EXTENSIONS: {
        bool multisample = GLEnter(&blit, "glBlitFramebuffer");
        if (multisample) GLLeave();
        return Kept(OpenGLESExtensions((const char *)text, multisample));
    }
    default: return text;
    }
}
