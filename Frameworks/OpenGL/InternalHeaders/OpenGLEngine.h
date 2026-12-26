// What the Swift and the C of this framework have of each other.
#pragma once
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#define GL_INTERNAL __attribute__((visibility("hidden")))

// MARK: - The engine: an implementation of EGL that has OpenGL (Engine.m)

/// A `CGLContextObj` whose storage begins as CGLContext.h has it. The rest is the engine's.
typedef struct GLObject GLObject;

/// A context for a profile (`CGLOpenGLProfile`) that shares its objects with another one's, or NULL if the engine has none.
/// `state` is what `GLObjectState` gives, and `release` is called with it at the end.
GL_INTERNAL GLObject *_Nullable GLObjectCreate(int profile, GLObject *_Nullable shared, void *_Nonnull state, void (*_Nonnull release)(void *_Nonnull));
GL_INTERNAL void *_Nonnull GLObjectState(GLObject *_Nonnull object);
/// What is the same for all contexts that share their objects.
GL_INTERNAL void *_Nonnull GLObjectGroup(GLObject *_Nonnull object);
/// Ends a context. Its storage stays as long as it is current on a thread.
GL_INTERNAL void GLObjectDestroy(GLObject *_Nonnull object);
/// Holds the context for a thread, which may do so more than once.
GL_INTERNAL void GLObjectLock(GLObject *_Nonnull object);
GL_INTERNAL void GLObjectUnlock(GLObject *_Nonnull object);

/// The thread's context.
GL_INTERNAL GLObject *_Nullable GLCurrentObject(void);
/// The engine's context follows with the first call.
GL_INTERNAL void GLSetCurrentObject(GLObject *_Nullable object);

/// Begins a call of a function: finds it, and has the thread's context current. False if that can't be done; the call is left out.
GL_INTERNAL bool GLEnter(void *_Nullable *_Nonnull function, const char *_Nonnull name);
/// Ends it.
GL_INTERNAL void GLLeave(void);

/// Whether the thread's context has one of the newer profiles.
GL_INTERNAL bool GLCurrentIsCore(void);

/// Where a context keeps something it is asked for: its version, shading language version and extensions.
GL_INTERNAL char *_Nullable *_Nullable GLCurrentText(int index);

/// The functions of CGLContext.h's table (Table.m), for each of which the first argument is the context.
GL_INTERNAL void GLFillTable(void *_Nonnull table);

// MARK: - Textures over surfaces (Surfaces.m)

/// Puts what was drawn into surfaces.
GL_INTERNAL void GLSurfacesWrite(void);
/// The texture is bound: if it has a surface that changed, it gets its pixels.
GL_INTERNAL void GLSurfacesBind(unsigned target, unsigned texture);
/// The texture is drawn into from now on.
GL_INTERNAL void GLSurfacesAttach(unsigned target, unsigned texture);
GL_INTERNAL void GLSurfacesForget(int count, const unsigned *_Nullable textures);

// MARK: - The private module, for the C here (Bridge.swift)

/// Calls the block with each name that a function may have, until it returns true.
extern void OpenGLNames(const char *_Nonnull name, bool (^_Nonnull body)(const char *_Nonnull name));
/// New strings, which the caller frees. 0 is the version, 1 the shading language's, 2 the extensions.
extern char *_Nullable OpenGLText(int index, bool isCore, const char *_Nonnull engine);
/// The most that a number may be, or -1.
extern int OpenGLLimit(unsigned name, bool isCore);
/// The text of a program in assembly language as other compilers take it, which the caller frees, or NULL if it is fine.
extern char *_Nullable OpenGLFittedProgram(const char *_Nonnull text, long length);
/// The bytes of a pixel, or 0 for a format that isn't known.
extern int OpenGLPixelSize(unsigned format, unsigned type);

// MARK: - The functions of OpenGL that GLU and CGL use

extern void glBegin(unsigned mode);
extern void glEnd(void);
extern void glEdgeFlag(unsigned char flag);
extern void glVertex3dv(const double *_Nonnull v);
extern void glVertex4dv(const double *_Nonnull v);
extern void glNormal3dv(const double *_Nonnull v);
extern void glColor4dv(const double *_Nonnull v);
extern void glIndexdv(const double *_Nonnull v);
extern void glTexCoord4dv(const double *_Nonnull v);
extern void glMultMatrixd(const double *_Nonnull m);
extern void glGetDoublev(unsigned name, double *_Nonnull values);
extern void glGetIntegerv(unsigned name, int *_Nonnull values);
extern unsigned glGetError(void);
extern unsigned char glIsEnabled(unsigned name);
extern void glEnable(unsigned name);
extern void glDisable(unsigned name);
extern void glFlush(void);
extern void glPixelStorei(unsigned name, int value);
extern void glTexImage1D(unsigned target, int level, int internal, int width, int border, unsigned format, unsigned type, const void *_Nullable data);
extern void glTexImage2D(unsigned target, int level, int internal, int width, int height, int border, unsigned format, unsigned type, const void *_Nullable data);
extern void glTexImage3D(unsigned target, int level, int internal, int width, int height, int depth, int border, unsigned format, unsigned type, const void *_Nullable data);
extern void glPointSize(float size);
extern void glLineWidth(float width);
extern void glLineStipple(int factor, unsigned short pattern);
extern void glCullFace(unsigned mode);
extern void glFrontFace(unsigned mode);
extern void glPolygonMode(unsigned face, unsigned mode);
extern void glDepthFunc(unsigned function);
extern void glDepthMask(unsigned char flag);
extern void glClearDepth(double depth);
extern void glDepthRange(double near, double far);
extern void glStencilFunc(unsigned function, int reference, unsigned mask);
extern void glStencilOp(unsigned fail, unsigned zfail, unsigned zpass);
extern void glStencilMask(unsigned mask);
extern void glClearStencil(int value);
extern void glViewport(int x, int y, int width, int height);
extern void glScissor(int x, int y, int width, int height);
extern void glMatrixMode(unsigned mode);
extern void glClearColor(float red, float green, float blue, float alpha);
extern void glColorMask(unsigned char red, unsigned char green, unsigned char blue, unsigned char alpha);
extern void glBlendFunc(unsigned source, unsigned destination);
extern void glAlphaFunc(unsigned function, float reference);
extern void glLogicOp(unsigned operation);
extern void glHint(unsigned target, unsigned mode);
