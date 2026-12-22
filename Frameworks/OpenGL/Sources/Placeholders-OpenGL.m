// Placeholder bodies for what OpenGL declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <OpenGL/OpenGL.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "OpenGL: %s is not implemented\n", name);
    abort();
}

CGLError CGLChoosePixelFormat(const CGLPixelFormatAttribute * _Nonnull attribs, CGLPixelFormatObj _Nullable * _Nonnull pix, GLint * _Nonnull npix) { Stop(__func__); }
CGLError CGLClearDrawable(CGLContextObj _Nonnull ctx) { Stop(__func__); }
CGLError CGLCopyContext(CGLContextObj _Nonnull src, CGLContextObj _Nonnull dst, GLbitfield mask) { Stop(__func__); }
CGLError CGLCreateContext(CGLPixelFormatObj _Nonnull pix, CGLContextObj _Nullable share, CGLContextObj _Nullable * _Nonnull ctx) { Stop(__func__); }
CGLError CGLCreatePBuffer(GLsizei width, GLsizei height, GLenum target, GLenum internalFormat, GLint max_level, CGLPBufferObj _Nullable * _Nonnull pbuffer) { Stop(__func__); }
CGLError CGLDescribePBuffer(CGLPBufferObj _Nonnull obj, GLsizei * _Nonnull width, GLsizei * _Nonnull height, GLenum * _Nonnull target, GLenum * _Nonnull internalFormat, GLint * _Nonnull mipmap) { Stop(__func__); }
CGLError CGLDescribePixelFormat(CGLPixelFormatObj _Nonnull pix, GLint pix_num, CGLPixelFormatAttribute attrib, GLint * _Nonnull value) { Stop(__func__); }
CGLError CGLDescribeRenderer(CGLRendererInfoObj _Nonnull rend, GLint rend_num, CGLRendererProperty prop, GLint * _Nullable value) { Stop(__func__); }
CGLError CGLDestroyContext(CGLContextObj _Nonnull ctx) { Stop(__func__); }
CGLError CGLDestroyPBuffer(CGLPBufferObj _Nonnull pbuffer) { Stop(__func__); }
CGLError CGLDestroyPixelFormat(CGLPixelFormatObj _Nonnull pix) { Stop(__func__); }
CGLError CGLDestroyRendererInfo(CGLRendererInfoObj _Nonnull rend) { Stop(__func__); }
CGLError CGLDisable(CGLContextObj _Nonnull ctx, CGLContextEnable pname) { Stop(__func__); }
CGLError CGLEnable(CGLContextObj _Nonnull ctx, CGLContextEnable pname) { Stop(__func__); }
const char * _Nonnull CGLErrorString(CGLError error) { Stop(__func__); }
CGLError CGLFlushDrawable(CGLContextObj _Nonnull ctx) { Stop(__func__); }
GLuint CGLGetContextRetainCount(CGLContextObj _Nonnull ctx) { Stop(__func__); }
CGLError CGLGetGlobalOption(CGLGlobalOption pname, GLint * _Nonnull params) { Stop(__func__); }
CGLError CGLGetOffScreen(CGLContextObj _Nonnull ctx, GLsizei * _Nonnull width, GLsizei * _Nonnull height, GLint * _Nonnull rowbytes, void * _Nullable * _Nonnull baseaddr) { Stop(__func__); }
CGLError CGLGetOption(CGLGlobalOption pname, GLint * _Nonnull param) { Stop(__func__); }
CGLError CGLGetPBuffer(CGLContextObj _Nonnull ctx, CGLPBufferObj _Nullable * _Nonnull pbuffer, GLenum * _Nonnull face, GLint * _Nonnull level, GLint * _Nonnull screen) { Stop(__func__); }
GLuint CGLGetPBufferRetainCount(CGLPBufferObj _Nonnull pbuffer) { Stop(__func__); }
CGLError CGLGetParameter(CGLContextObj _Nonnull ctx, CGLContextParameter pname, GLint * _Nonnull params) { Stop(__func__); }
CGLPixelFormatObj _Nullable CGLGetPixelFormat(CGLContextObj _Nonnull ctx) { Stop(__func__); }
GLuint CGLGetPixelFormatRetainCount(CGLPixelFormatObj _Nonnull pix) { Stop(__func__); }
void CGLGetVersion(GLint * _Nullable majorvers, GLint * _Nullable minorvers) { Stop(__func__); }
CGLError CGLGetVirtualScreen(CGLContextObj _Nonnull ctx, GLint * _Nonnull screen) { Stop(__func__); }
CGLError CGLIsEnabled(CGLContextObj _Nonnull ctx, CGLContextEnable pname, GLint * _Nonnull enable) { Stop(__func__); }
CGLError CGLLockContext(CGLContextObj _Nonnull ctx) { Stop(__func__); }
CGLError CGLQueryRendererInfo(GLuint display_mask, CGLRendererInfoObj _Nullable * _Nonnull rend, GLint * _Nonnull nrend) { Stop(__func__); }
void CGLReleaseContext(CGLContextObj _Nonnull ctx) { Stop(__func__); }
void CGLReleasePBuffer(CGLPBufferObj _Nonnull pbuffer) { Stop(__func__); }
void CGLReleasePixelFormat(CGLPixelFormatObj _Nonnull pix) { Stop(__func__); }
CGLContextObj _Nonnull CGLRetainContext(CGLContextObj _Nonnull ctx) { Stop(__func__); }
CGLPBufferObj _Nonnull CGLRetainPBuffer(CGLPBufferObj _Nonnull pbuffer) { Stop(__func__); }
CGLPixelFormatObj _Nonnull CGLRetainPixelFormat(CGLPixelFormatObj _Nonnull pix) { Stop(__func__); }
CGLError CGLSetFullScreen(CGLContextObj _Nonnull ctx) { Stop(__func__); }
CGLError CGLSetFullScreenOnDisplay(CGLContextObj _Nonnull ctx, GLuint display_mask) { Stop(__func__); }
CGLError CGLSetGlobalOption(CGLGlobalOption pname, const GLint * _Nullable params) { Stop(__func__); }
CGLError CGLSetOffScreen(CGLContextObj _Nonnull ctx, GLsizei width, GLsizei height, GLint rowbytes, void * _Nonnull baseaddr) { Stop(__func__); }
CGLError CGLSetOption(CGLGlobalOption pname, GLint param) { Stop(__func__); }
CGLError CGLSetPBuffer(CGLContextObj _Nonnull ctx, CGLPBufferObj _Nonnull pbuffer, GLenum face, GLint level, GLint screen) { Stop(__func__); }
CGLError CGLSetParameter(CGLContextObj _Nonnull ctx, CGLContextParameter pname, const GLint * _Nonnull params) { Stop(__func__); }
CGLError CGLSetVirtualScreen(CGLContextObj _Nonnull ctx, GLint screen) { Stop(__func__); }
CGLError CGLTexImagePBuffer(CGLContextObj _Nonnull ctx, CGLPBufferObj _Nonnull pbuffer, GLenum source) { Stop(__func__); }
CGLError CGLUnlockContext(CGLContextObj _Nonnull ctx) { Stop(__func__); }
CGLError CGLUpdateContext(CGLContextObj _Nonnull ctx) { Stop(__func__); }
