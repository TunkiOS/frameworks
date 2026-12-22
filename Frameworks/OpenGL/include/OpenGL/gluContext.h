#pragma once
#include <os/availability.h>
#include <OpenGL/glu.h>
#include <OpenGL/CGLTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

extern GLint gluBuild1DMipmapsCTX(struct _CGLContextObject *ctx, GLenum target, GLint internalFormat, GLsizei width, GLenum format, GLenum type, const void *data) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern GLint gluBuild2DMipmapsCTX(struct _CGLContextObject *ctx, GLenum target, GLint internalFormat, GLsizei width, GLsizei height, GLenum format, GLenum type, const void *data) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern GLint gluBuild3DMipmapsCTX(struct _CGLContextObject *ctx, GLenum target, GLint internalFormat, GLsizei width, GLsizei height, GLsizei depth, GLenum format, GLenum type, const void *data) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
extern GLint gluBuild1DMipmapLevelsCTX(struct _CGLContextObject *ctx, GLenum target, GLint internalFormat, GLsizei width, GLenum format, GLenum type, GLint level, GLint base, GLint max, const void *data) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
extern GLint gluBuild2DMipmapLevelsCTX(struct _CGLContextObject *ctx, GLenum target, GLint internalFormat, GLsizei width, GLsizei height, GLenum format, GLenum type, GLint level, GLint base, GLint max, const void *data) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
extern GLint gluBuild3DMipmapLevelsCTX(struct _CGLContextObject *ctx, GLenum target, GLint internalFormat, GLsizei width, GLsizei height, GLsizei depth, GLenum format, GLenum type, GLint level, GLint base, GLint max, const void *data) API_DEPRECATED("No longer supported.", macos(10.2, 10.9));
extern void gluLookAtCTX(struct _CGLContextObject *ctx, GLdouble eyeX, GLdouble eyeY, GLdouble eyeZ, GLdouble centerX, GLdouble centerY, GLdouble centerZ, GLdouble upX, GLdouble upY, GLdouble upZ) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern GLUnurbs *gluNewNurbsRendererCTX(struct _CGLContextObject *ctx) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern GLUquadric *gluNewQuadricCTX(struct _CGLContextObject *ctx) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern GLUtesselator *gluNewTessCTX(struct _CGLContextObject *ctx) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void gluOrtho2DCTX(struct _CGLContextObject *ctx, GLdouble left, GLdouble right, GLdouble bottom, GLdouble top) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void gluPerspectiveCTX(struct _CGLContextObject *ctx, GLdouble fovy, GLdouble aspect, GLdouble zNear, GLdouble zFar) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void gluPickMatrixCTX(struct _CGLContextObject *ctx, GLdouble x, GLdouble y, GLdouble delX, GLdouble delY, GLint *viewport) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern GLint gluScaleImageCTX(struct _CGLContextObject *ctx, GLenum format, GLsizei wIn, GLsizei hIn, GLenum typeIn, const void *dataIn, GLsizei wOut, GLsizei hOut, GLenum typeOut, void *dataOut) API_DEPRECATED("No longer supported.", macos(10.0, 10.9));
extern void gluCylinderCTX(struct _CGLContextObject *ctx, GLUquadric *qobj, GLdouble baseRadiusd, GLdouble topRadiusd, GLdouble heightd, GLint slices, GLint stacks) API_DEPRECATED("No longer supported.", macos(10.9, 10.9));
extern void gluDiskCTX(struct _CGLContextObject *ctx, GLUquadric *qobj, GLdouble innerRadiusd, GLdouble outerRadiusd, GLint slices, GLint loops) API_DEPRECATED("No longer supported.", macos(10.9, 10.9));
extern void gluPartialDiskCTX(struct _CGLContextObject *ctx, GLUquadric *qobj, GLdouble innerRadiusd, GLdouble outerRadiusd, GLint slices, GLint loops, GLdouble startAngled, GLdouble sweepAngled) API_DEPRECATED("No longer supported.", macos(10.9, 10.9));
extern void gluSphereCTX(struct _CGLContextObject *ctx, GLUquadric *qobj, GLdouble radiusd, GLint slices, GLint stacks) API_DEPRECATED("No longer supported.", macos(10.9, 10.9));

#ifdef __cplusplus
}
#endif
