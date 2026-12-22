#pragma once
#include <os/availability.h>
#include <OpenGL/OpenGLAvailability.h>
#include <OpenGL/CGLCurrent.h>
#include <OpenGL/CGLDevice.h>
#include <OpenGL/CGLRenderers.h>
#include <OpenGL/CGLIOSurface.h>
#include <OpenGL/gltypes.h>

#define CGL_VERSION_1_0 1
#define CGL_VERSION_1_1 1
#define CGL_VERSION_1_2 1
#define CGL_VERSION_1_3 1

#ifdef __cplusplus
extern "C" {
#endif

extern CGLError CGLChoosePixelFormat(const CGLPixelFormatAttribute * _Nonnull attribs, CGLPixelFormatObj _Nullable * _Nonnull pix, GLint * _Nonnull npix) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLDestroyPixelFormat(CGLPixelFormatObj _Nonnull pix) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLDescribePixelFormat(CGLPixelFormatObj _Nonnull pix, GLint pix_num, CGLPixelFormatAttribute attrib, GLint * _Nonnull value) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern void CGLReleasePixelFormat(CGLPixelFormatObj _Nonnull pix) API_AVAILABLE(macos(10.5));
extern CGLPixelFormatObj _Nonnull CGLRetainPixelFormat(CGLPixelFormatObj _Nonnull pix) API_AVAILABLE(macos(10.5));
extern GLuint CGLGetPixelFormatRetainCount(CGLPixelFormatObj _Nonnull pix) API_AVAILABLE(macos(10.5));
extern CGLError CGLQueryRendererInfo(GLuint display_mask, CGLRendererInfoObj _Nullable * _Nonnull rend, GLint * _Nonnull nrend) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLDestroyRendererInfo(CGLRendererInfoObj _Nonnull rend) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLDescribeRenderer(CGLRendererInfoObj _Nonnull rend, GLint rend_num, CGLRendererProperty prop, GLint * _Nullable value) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLCreateContext(CGLPixelFormatObj _Nonnull pix, CGLContextObj _Nullable share, CGLContextObj _Nullable * _Nonnull ctx) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLDestroyContext(CGLContextObj _Nonnull ctx) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLCopyContext(CGLContextObj _Nonnull src, CGLContextObj _Nonnull dst, GLbitfield mask) API_DEPRECATED("No longer supported.", macos(10.0, 10.8));
extern CGLContextObj _Nonnull CGLRetainContext(CGLContextObj _Nonnull ctx);
extern void CGLReleaseContext(CGLContextObj _Nonnull ctx);
extern GLuint CGLGetContextRetainCount(CGLContextObj _Nonnull ctx) API_AVAILABLE(macos(10.5));
extern CGLPixelFormatObj _Nullable CGLGetPixelFormat(CGLContextObj _Nonnull ctx) API_AVAILABLE(macos(10.5));
extern CGLError CGLCreatePBuffer(GLsizei width, GLsizei height, GLenum target, GLenum internalFormat, GLint max_level, CGLPBufferObj _Nullable * _Nonnull pbuffer) API_DEPRECATED("No longer supported.", macos(10.3, 10.7));
extern CGLError CGLDestroyPBuffer(CGLPBufferObj _Nonnull pbuffer) API_DEPRECATED("No longer supported.", macos(10.3, 10.7));
extern CGLError CGLDescribePBuffer(CGLPBufferObj _Nonnull obj, GLsizei * _Nonnull width, GLsizei * _Nonnull height, GLenum * _Nonnull target, GLenum * _Nonnull internalFormat, GLint * _Nonnull mipmap) API_DEPRECATED("No longer supported.", macos(10.3, 10.7));
extern CGLError CGLTexImagePBuffer(CGLContextObj _Nonnull ctx, CGLPBufferObj _Nonnull pbuffer, GLenum source) API_DEPRECATED("No longer supported.", macos(10.3, 10.7));
extern CGLPBufferObj _Nonnull CGLRetainPBuffer(CGLPBufferObj _Nonnull pbuffer) API_DEPRECATED("No longer supported.", macos(10.5, 10.7));
extern void CGLReleasePBuffer(CGLPBufferObj _Nonnull pbuffer) API_DEPRECATED("No longer supported.", macos(10.5, 10.7));
extern GLuint CGLGetPBufferRetainCount(CGLPBufferObj _Nonnull pbuffer) API_DEPRECATED("No longer supported.", macos(10.5, 10.7));
extern CGLError CGLSetOffScreen(CGLContextObj _Nonnull ctx, GLsizei width, GLsizei height, GLint rowbytes, void * _Nonnull baseaddr) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern CGLError CGLGetOffScreen(CGLContextObj _Nonnull ctx, GLsizei * _Nonnull width, GLsizei * _Nonnull height, GLint * _Nonnull rowbytes, void * _Nullable * _Nonnull baseaddr) API_DEPRECATED("No longer supported.", macos(10.0, 10.7));
extern CGLError CGLSetFullScreen(CGLContextObj _Nonnull ctx) API_DEPRECATED("No longer supported.", macos(10.0, 10.6));
extern CGLError CGLSetFullScreenOnDisplay(CGLContextObj _Nonnull ctx, GLuint display_mask) API_DEPRECATED("No longer supported.", macos(10.5, 10.7));
extern CGLError CGLSetPBuffer(CGLContextObj _Nonnull ctx, CGLPBufferObj _Nonnull pbuffer, GLenum face, GLint level, GLint screen) API_DEPRECATED("No longer supported.", macos(10.3, 10.7));
extern CGLError CGLGetPBuffer(CGLContextObj _Nonnull ctx, CGLPBufferObj _Nullable * _Nonnull pbuffer, GLenum * _Nonnull face, GLint * _Nonnull level, GLint * _Nonnull screen) API_DEPRECATED("No longer supported.", macos(10.3, 10.7));
extern CGLError CGLClearDrawable(CGLContextObj _Nonnull ctx) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLFlushDrawable(CGLContextObj _Nonnull ctx) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLEnable(CGLContextObj _Nonnull ctx, CGLContextEnable pname) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLDisable(CGLContextObj _Nonnull ctx, CGLContextEnable pname) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLIsEnabled(CGLContextObj _Nonnull ctx, CGLContextEnable pname, GLint * _Nonnull enable) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLSetParameter(CGLContextObj _Nonnull ctx, CGLContextParameter pname, const GLint * _Nonnull params) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLGetParameter(CGLContextObj _Nonnull ctx, CGLContextParameter pname, GLint * _Nonnull params) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLSetVirtualScreen(CGLContextObj _Nonnull ctx, GLint screen) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLGetVirtualScreen(CGLContextObj _Nonnull ctx, GLint * _Nonnull screen) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLUpdateContext(CGLContextObj _Nonnull ctx) API_AVAILABLE(macos(10.7));
extern CGLError CGLSetGlobalOption(CGLGlobalOption pname, const GLint * _Nullable params) API_AVAILABLE(macos(10.6));
extern CGLError CGLGetGlobalOption(CGLGlobalOption pname, GLint * _Nonnull params) API_AVAILABLE(macos(10.6));
extern CGLError CGLSetOption(CGLGlobalOption pname, GLint param) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLGetOption(CGLGlobalOption pname, GLint * _Nonnull param) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
extern CGLError CGLLockContext(CGLContextObj _Nonnull ctx) API_AVAILABLE(macos(10.4));
extern CGLError CGLUnlockContext(CGLContextObj _Nonnull ctx) API_AVAILABLE(macos(10.4));
extern void CGLGetVersion(GLint * _Nullable majorvers, GLint * _Nullable minorvers) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));
const char * _Nonnull CGLErrorString(CGLError error) API_DEPRECATED("No longer supported.", macos(10.0, 10.14));

#ifdef __cplusplus
}
#endif
