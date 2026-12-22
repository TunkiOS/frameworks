// Placeholder bodies for what OpenGL declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <OpenGL/gluContext.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "OpenGL: %s is not implemented\n", name);
    abort();
}

GLint gluBuild1DMipmapLevelsCTX(struct _CGLContextObject *ctx, GLenum target, GLint internalFormat, GLsizei width, GLenum format, GLenum type, GLint level, GLint base, GLint max, const void *data) { Stop(__func__); }
GLint gluBuild1DMipmapsCTX(struct _CGLContextObject *ctx, GLenum target, GLint internalFormat, GLsizei width, GLenum format, GLenum type, const void *data) { Stop(__func__); }
GLint gluBuild2DMipmapLevelsCTX(struct _CGLContextObject *ctx, GLenum target, GLint internalFormat, GLsizei width, GLsizei height, GLenum format, GLenum type, GLint level, GLint base, GLint max, const void *data) { Stop(__func__); }
GLint gluBuild2DMipmapsCTX(struct _CGLContextObject *ctx, GLenum target, GLint internalFormat, GLsizei width, GLsizei height, GLenum format, GLenum type, const void *data) { Stop(__func__); }
GLint gluBuild3DMipmapLevelsCTX(struct _CGLContextObject *ctx, GLenum target, GLint internalFormat, GLsizei width, GLsizei height, GLsizei depth, GLenum format, GLenum type, GLint level, GLint base, GLint max, const void *data) { Stop(__func__); }
GLint gluBuild3DMipmapsCTX(struct _CGLContextObject *ctx, GLenum target, GLint internalFormat, GLsizei width, GLsizei height, GLsizei depth, GLenum format, GLenum type, const void *data) { Stop(__func__); }
void gluCylinderCTX(struct _CGLContextObject *ctx, GLUquadric *qobj, GLdouble baseRadiusd, GLdouble topRadiusd, GLdouble heightd, GLint slices, GLint stacks) { Stop(__func__); }
void gluDiskCTX(struct _CGLContextObject *ctx, GLUquadric *qobj, GLdouble innerRadiusd, GLdouble outerRadiusd, GLint slices, GLint loops) { Stop(__func__); }
void gluLookAtCTX(struct _CGLContextObject *ctx, GLdouble eyeX, GLdouble eyeY, GLdouble eyeZ, GLdouble centerX, GLdouble centerY, GLdouble centerZ, GLdouble upX, GLdouble upY, GLdouble upZ) { Stop(__func__); }
GLUnurbs *gluNewNurbsRendererCTX(struct _CGLContextObject *ctx) { Stop(__func__); }
GLUquadric *gluNewQuadricCTX(struct _CGLContextObject *ctx) { Stop(__func__); }
GLUtesselator *gluNewTessCTX(struct _CGLContextObject *ctx) { Stop(__func__); }
void gluOrtho2DCTX(struct _CGLContextObject *ctx, GLdouble left, GLdouble right, GLdouble bottom, GLdouble top) { Stop(__func__); }
void gluPartialDiskCTX(struct _CGLContextObject *ctx, GLUquadric *qobj, GLdouble innerRadiusd, GLdouble outerRadiusd, GLint slices, GLint loops, GLdouble startAngled, GLdouble sweepAngled) { Stop(__func__); }
void gluPerspectiveCTX(struct _CGLContextObject *ctx, GLdouble fovy, GLdouble aspect, GLdouble zNear, GLdouble zFar) { Stop(__func__); }
void gluPickMatrixCTX(struct _CGLContextObject *ctx, GLdouble x, GLdouble y, GLdouble delX, GLdouble delY, GLint *viewport) { Stop(__func__); }
GLint gluScaleImageCTX(struct _CGLContextObject *ctx, GLenum format, GLsizei wIn, GLsizei hIn, GLenum typeIn, const void *dataIn, GLsizei wOut, GLsizei hOut, GLenum typeOut, void *dataOut) { Stop(__func__); }
void gluSphereCTX(struct _CGLContextObject *ctx, GLUquadric *qobj, GLdouble radiusd, GLint slices, GLint stacks) { Stop(__func__); }
