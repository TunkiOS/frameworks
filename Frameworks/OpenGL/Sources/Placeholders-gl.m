// Placeholder bodies for what OpenGL declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <OpenGL/glu.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "OpenGL: %s is not implemented\n", name);
    abort();
}

void glAccum(GLenum op, GLfloat value) { Stop(__func__); }
void glActiveTexture(GLenum texture) { Stop(__func__); }
void glAlphaFunc(GLenum func, GLclampf ref) { Stop(__func__); }
GLboolean glAreTexturesResident(GLsizei n, const GLuint *textures, GLboolean *residences) { Stop(__func__); }
void glArrayElement(GLint i) { Stop(__func__); }
void glAttachShader(GLuint program, GLuint shader) { Stop(__func__); }
void glBegin(GLenum mode) { Stop(__func__); }
void glBeginQuery(GLenum target, GLuint id) { Stop(__func__); }
void glBindAttribLocation(GLuint program, GLuint index, const GLchar *name) { Stop(__func__); }
void glBindBuffer(GLenum target, GLuint buffer) { Stop(__func__); }
void glBindTexture(GLenum target, GLuint texture) { Stop(__func__); }
void glBitmap(GLsizei width, GLsizei height, GLfloat xorig, GLfloat yorig, GLfloat xmove, GLfloat ymove, const GLubyte *bitmap) { Stop(__func__); }
void glBlendColor(GLclampf red, GLclampf green, GLclampf blue, GLclampf alpha) { Stop(__func__); }
void glBlendEquation(GLenum mode) { Stop(__func__); }
void glBlendEquationSeparate(GLenum modeRGB, GLenum modeAlpha) { Stop(__func__); }
void glBlendFunc(GLenum sfactor, GLenum dfactor) { Stop(__func__); }
void glBlendFuncSeparate(GLenum srcRGB, GLenum dstRGB, GLenum srcAlpha, GLenum dstAlpha) { Stop(__func__); }
void glBufferData(GLenum target, GLsizeiptr size, const GLvoid *data, GLenum usage) { Stop(__func__); }
void glBufferSubData(GLenum target, GLintptr offset, GLsizeiptr size, const GLvoid *data) { Stop(__func__); }
void glCallList(GLuint list) { Stop(__func__); }
void glCallLists(GLsizei n, GLenum type, const GLvoid *lists) { Stop(__func__); }
void glClear(GLbitfield mask) { Stop(__func__); }
void glClearAccum(GLfloat red, GLfloat green, GLfloat blue, GLfloat alpha) { Stop(__func__); }
void glClearColor(GLclampf red, GLclampf green, GLclampf blue, GLclampf alpha) { Stop(__func__); }
void glClearDepth(GLclampd depth) { Stop(__func__); }
void glClearIndex(GLfloat c) { Stop(__func__); }
void glClearStencil(GLint s) { Stop(__func__); }
void glClientActiveTexture(GLenum texture) { Stop(__func__); }
void glClipPlane(GLenum plane, const GLdouble *equation) { Stop(__func__); }
void glColor3b(GLbyte red, GLbyte green, GLbyte blue) { Stop(__func__); }
void glColor3bv(const GLbyte *v) { Stop(__func__); }
void glColor3d(GLdouble red, GLdouble green, GLdouble blue) { Stop(__func__); }
void glColor3dv(const GLdouble *v) { Stop(__func__); }
void glColor3f(GLfloat red, GLfloat green, GLfloat blue) { Stop(__func__); }
void glColor3fv(const GLfloat *v) { Stop(__func__); }
void glColor3i(GLint red, GLint green, GLint blue) { Stop(__func__); }
void glColor3iv(const GLint *v) { Stop(__func__); }
void glColor3s(GLshort red, GLshort green, GLshort blue) { Stop(__func__); }
void glColor3sv(const GLshort *v) { Stop(__func__); }
void glColor3ub(GLubyte red, GLubyte green, GLubyte blue) { Stop(__func__); }
void glColor3ubv(const GLubyte *v) { Stop(__func__); }
void glColor3ui(GLuint red, GLuint green, GLuint blue) { Stop(__func__); }
void glColor3uiv(const GLuint *v) { Stop(__func__); }
void glColor3us(GLushort red, GLushort green, GLushort blue) { Stop(__func__); }
void glColor3usv(const GLushort *v) { Stop(__func__); }
void glColor4b(GLbyte red, GLbyte green, GLbyte blue, GLbyte alpha) { Stop(__func__); }
void glColor4bv(const GLbyte *v) { Stop(__func__); }
void glColor4d(GLdouble red, GLdouble green, GLdouble blue, GLdouble alpha) { Stop(__func__); }
void glColor4dv(const GLdouble *v) { Stop(__func__); }
void glColor4f(GLfloat red, GLfloat green, GLfloat blue, GLfloat alpha) { Stop(__func__); }
void glColor4fv(const GLfloat *v) { Stop(__func__); }
void glColor4i(GLint red, GLint green, GLint blue, GLint alpha) { Stop(__func__); }
void glColor4iv(const GLint *v) { Stop(__func__); }
void glColor4s(GLshort red, GLshort green, GLshort blue, GLshort alpha) { Stop(__func__); }
void glColor4sv(const GLshort *v) { Stop(__func__); }
void glColor4ub(GLubyte red, GLubyte green, GLubyte blue, GLubyte alpha) { Stop(__func__); }
void glColor4ubv(const GLubyte *v) { Stop(__func__); }
void glColor4ui(GLuint red, GLuint green, GLuint blue, GLuint alpha) { Stop(__func__); }
void glColor4uiv(const GLuint *v) { Stop(__func__); }
void glColor4us(GLushort red, GLushort green, GLushort blue, GLushort alpha) { Stop(__func__); }
void glColor4usv(const GLushort *v) { Stop(__func__); }
void glColorMask(GLboolean red, GLboolean green, GLboolean blue, GLboolean alpha) { Stop(__func__); }
void glColorMaterial(GLenum face, GLenum mode) { Stop(__func__); }
void glColorPointer(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glColorSubTable(GLenum target, GLsizei start, GLsizei count, GLenum format, GLenum type, const GLvoid *data) { Stop(__func__); }
void glColorTable(GLenum target, GLenum internalformat, GLsizei width, GLenum format, GLenum type, const GLvoid *table) { Stop(__func__); }
void glColorTableParameterfv(GLenum target, GLenum pname, const GLfloat *params) { Stop(__func__); }
void glColorTableParameteriv(GLenum target, GLenum pname, const GLint *params) { Stop(__func__); }
void glCompileShader(GLuint shader) { Stop(__func__); }
void glCompressedTexImage1D(GLenum target, GLint level, GLenum internalformat, GLsizei width, GLint border, GLsizei imageSize, const GLvoid *data) { Stop(__func__); }
void glCompressedTexImage2D(GLenum target, GLint level, GLenum internalformat, GLsizei width, GLsizei height, GLint border, GLsizei imageSize, const GLvoid *data) { Stop(__func__); }
void glCompressedTexImage3D(GLenum target, GLint level, GLenum internalformat, GLsizei width, GLsizei height, GLsizei depth, GLint border, GLsizei imageSize, const GLvoid *data) { Stop(__func__); }
void glCompressedTexSubImage1D(GLenum target, GLint level, GLint xoffset, GLsizei width, GLenum format, GLsizei imageSize, const GLvoid *data) { Stop(__func__); }
void glCompressedTexSubImage2D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLsizei width, GLsizei height, GLenum format, GLsizei imageSize, const GLvoid *data) { Stop(__func__); }
void glCompressedTexSubImage3D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint zoffset, GLsizei width, GLsizei height, GLsizei depth, GLenum format, GLsizei imageSize, const GLvoid *data) { Stop(__func__); }
void glConvolutionFilter1D(GLenum target, GLenum internalformat, GLsizei width, GLenum format, GLenum type, const GLvoid *image) { Stop(__func__); }
void glConvolutionFilter2D(GLenum target, GLenum internalformat, GLsizei width, GLsizei height, GLenum format, GLenum type, const GLvoid *image) { Stop(__func__); }
void glConvolutionParameterf(GLenum target, GLenum pname, GLfloat params) { Stop(__func__); }
void glConvolutionParameterfv(GLenum target, GLenum pname, const GLfloat *params) { Stop(__func__); }
void glConvolutionParameteri(GLenum target, GLenum pname, GLint params) { Stop(__func__); }
void glConvolutionParameteriv(GLenum target, GLenum pname, const GLint *params) { Stop(__func__); }
void glCopyColorSubTable(GLenum target, GLsizei start, GLint x, GLint y, GLsizei width) { Stop(__func__); }
void glCopyColorTable(GLenum target, GLenum internalformat, GLint x, GLint y, GLsizei width) { Stop(__func__); }
void glCopyConvolutionFilter1D(GLenum target, GLenum internalformat, GLint x, GLint y, GLsizei width) { Stop(__func__); }
void glCopyConvolutionFilter2D(GLenum target, GLenum internalformat, GLint x, GLint y, GLsizei width, GLsizei height) { Stop(__func__); }
void glCopyPixels(GLint x, GLint y, GLsizei width, GLsizei height, GLenum type) { Stop(__func__); }
void glCopyTexImage1D(GLenum target, GLint level, GLenum internalformat, GLint x, GLint y, GLsizei width, GLint border) { Stop(__func__); }
void glCopyTexImage2D(GLenum target, GLint level, GLenum internalformat, GLint x, GLint y, GLsizei width, GLsizei height, GLint border) { Stop(__func__); }
void glCopyTexSubImage1D(GLenum target, GLint level, GLint xoffset, GLint x, GLint y, GLsizei width) { Stop(__func__); }
void glCopyTexSubImage2D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint x, GLint y, GLsizei width, GLsizei height) { Stop(__func__); }
void glCopyTexSubImage3D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint zoffset, GLint x, GLint y, GLsizei width, GLsizei height) { Stop(__func__); }
GLuint glCreateProgram(void) { Stop(__func__); }
GLuint glCreateShader(GLenum type) { Stop(__func__); }
void glCullFace(GLenum mode) { Stop(__func__); }
void glDeleteBuffers(GLsizei n, const GLuint *buffers) { Stop(__func__); }
void glDeleteLists(GLuint list, GLsizei range) { Stop(__func__); }
void glDeleteProgram(GLuint program) { Stop(__func__); }
void glDeleteQueries(GLsizei n, const GLuint *ids) { Stop(__func__); }
void glDeleteShader(GLuint shader) { Stop(__func__); }
void glDeleteTextures(GLsizei n, const GLuint *textures) { Stop(__func__); }
void glDepthFunc(GLenum func) { Stop(__func__); }
void glDepthMask(GLboolean flag) { Stop(__func__); }
void glDepthRange(GLclampd zNear, GLclampd zFar) { Stop(__func__); }
void glDetachShader(GLuint program, GLuint shader) { Stop(__func__); }
void glDisable(GLenum cap) { Stop(__func__); }
void glDisableClientState(GLenum array) { Stop(__func__); }
void glDisableVertexAttribArray(GLuint index) { Stop(__func__); }
void glDrawArrays(GLenum mode, GLint first, GLsizei count) { Stop(__func__); }
void glDrawBuffer(GLenum mode) { Stop(__func__); }
void glDrawBuffers(GLsizei n, const GLenum *bufs) { Stop(__func__); }
void glDrawElements(GLenum mode, GLsizei count, GLenum type, const GLvoid *indices) { Stop(__func__); }
void glDrawPixels(GLsizei width, GLsizei height, GLenum format, GLenum type, const GLvoid *pixels) { Stop(__func__); }
void glDrawRangeElements(GLenum mode, GLuint start, GLuint end, GLsizei count, GLenum type, const GLvoid *indices) { Stop(__func__); }
void glEdgeFlag(GLboolean flag) { Stop(__func__); }
void glEdgeFlagPointer(GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glEdgeFlagv(const GLboolean *flag) { Stop(__func__); }
void glEnable(GLenum cap) { Stop(__func__); }
void glEnableClientState(GLenum array) { Stop(__func__); }
void glEnableVertexAttribArray(GLuint index) { Stop(__func__); }
void glEnd(void) { Stop(__func__); }
void glEndList(void) { Stop(__func__); }
void glEndQuery(GLenum target) { Stop(__func__); }
void glEvalCoord1d(GLdouble u) { Stop(__func__); }
void glEvalCoord1dv(const GLdouble *u) { Stop(__func__); }
void glEvalCoord1f(GLfloat u) { Stop(__func__); }
void glEvalCoord1fv(const GLfloat *u) { Stop(__func__); }
void glEvalCoord2d(GLdouble u, GLdouble v) { Stop(__func__); }
void glEvalCoord2dv(const GLdouble *u) { Stop(__func__); }
void glEvalCoord2f(GLfloat u, GLfloat v) { Stop(__func__); }
void glEvalCoord2fv(const GLfloat *u) { Stop(__func__); }
void glEvalMesh1(GLenum mode, GLint i1, GLint i2) { Stop(__func__); }
void glEvalMesh2(GLenum mode, GLint i1, GLint i2, GLint j1, GLint j2) { Stop(__func__); }
void glEvalPoint1(GLint i) { Stop(__func__); }
void glEvalPoint2(GLint i, GLint j) { Stop(__func__); }
void glFeedbackBuffer(GLsizei size, GLenum type, GLfloat *buffer) { Stop(__func__); }
void glFinish(void) { Stop(__func__); }
void glFlush(void) { Stop(__func__); }
void glFogCoordPointer(GLenum type, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glFogCoordd(GLdouble coord) { Stop(__func__); }
void glFogCoorddv(const GLdouble *coord) { Stop(__func__); }
void glFogCoordf(GLfloat coord) { Stop(__func__); }
void glFogCoordfv(const GLfloat *coord) { Stop(__func__); }
void glFogf(GLenum pname, GLfloat param) { Stop(__func__); }
void glFogfv(GLenum pname, const GLfloat *params) { Stop(__func__); }
void glFogi(GLenum pname, GLint param) { Stop(__func__); }
void glFogiv(GLenum pname, const GLint *params) { Stop(__func__); }
void glFrontFace(GLenum mode) { Stop(__func__); }
void glFrustum(GLdouble left, GLdouble right, GLdouble bottom, GLdouble top, GLdouble zNear, GLdouble zFar) { Stop(__func__); }
void glGenBuffers(GLsizei n, GLuint *buffers) { Stop(__func__); }
GLuint glGenLists(GLsizei range) { Stop(__func__); }
void glGenQueries(GLsizei n, GLuint *ids) { Stop(__func__); }
void glGenTextures(GLsizei n, GLuint *textures) { Stop(__func__); }
void glGetActiveAttrib(GLuint program, GLuint index, GLsizei bufSize, GLsizei *length, GLint *size, GLenum *type, GLchar *name) { Stop(__func__); }
void glGetActiveUniform(GLuint program, GLuint index, GLsizei bufSize, GLsizei *length, GLint *size, GLenum *type, GLchar *name) { Stop(__func__); }
void glGetAttachedShaders(GLuint program, GLsizei maxCount, GLsizei *count, GLuint *shaders) { Stop(__func__); }
GLint glGetAttribLocation(GLuint program, const GLchar *name) { Stop(__func__); }
void glGetBooleanv(GLenum pname, GLboolean *params) { Stop(__func__); }
void glGetBufferParameteriv(GLenum target, GLenum pname, GLint *params) { Stop(__func__); }
void glGetBufferPointerv(GLenum target, GLenum pname, GLvoid **params) { Stop(__func__); }
void glGetBufferSubData(GLenum target, GLintptr offset, GLsizeiptr size, GLvoid *data) { Stop(__func__); }
void glGetClipPlane(GLenum plane, GLdouble *equation) { Stop(__func__); }
void glGetColorTable(GLenum target, GLenum format, GLenum type, GLvoid *table) { Stop(__func__); }
void glGetColorTableParameterfv(GLenum target, GLenum pname, GLfloat *params) { Stop(__func__); }
void glGetColorTableParameteriv(GLenum target, GLenum pname, GLint *params) { Stop(__func__); }
void glGetCompressedTexImage(GLenum target, GLint lod, GLvoid *img) { Stop(__func__); }
void glGetConvolutionFilter(GLenum target, GLenum format, GLenum type, GLvoid *image) { Stop(__func__); }
void glGetConvolutionParameterfv(GLenum target, GLenum pname, GLfloat *params) { Stop(__func__); }
void glGetConvolutionParameteriv(GLenum target, GLenum pname, GLint *params) { Stop(__func__); }
void glGetDoublev(GLenum pname, GLdouble *params) { Stop(__func__); }
GLenum glGetError(void) { Stop(__func__); }
void glGetFloatv(GLenum pname, GLfloat *params) { Stop(__func__); }
void glGetHistogram(GLenum target, GLboolean reset, GLenum format, GLenum type, GLvoid *values) { Stop(__func__); }
void glGetHistogramParameterfv(GLenum target, GLenum pname, GLfloat *params) { Stop(__func__); }
void glGetHistogramParameteriv(GLenum target, GLenum pname, GLint *params) { Stop(__func__); }
void glGetIntegerv(GLenum pname, GLint *params) { Stop(__func__); }
void glGetLightfv(GLenum light, GLenum pname, GLfloat *params) { Stop(__func__); }
void glGetLightiv(GLenum light, GLenum pname, GLint *params) { Stop(__func__); }
void glGetMapdv(GLenum target, GLenum query, GLdouble *v) { Stop(__func__); }
void glGetMapfv(GLenum target, GLenum query, GLfloat *v) { Stop(__func__); }
void glGetMapiv(GLenum target, GLenum query, GLint *v) { Stop(__func__); }
void glGetMaterialfv(GLenum face, GLenum pname, GLfloat *params) { Stop(__func__); }
void glGetMaterialiv(GLenum face, GLenum pname, GLint *params) { Stop(__func__); }
void glGetMinmax(GLenum target, GLboolean reset, GLenum format, GLenum type, GLvoid *values) { Stop(__func__); }
void glGetMinmaxParameterfv(GLenum target, GLenum pname, GLfloat *params) { Stop(__func__); }
void glGetMinmaxParameteriv(GLenum target, GLenum pname, GLint *params) { Stop(__func__); }
void glGetPixelMapfv(GLenum map, GLfloat *values) { Stop(__func__); }
void glGetPixelMapuiv(GLenum map, GLuint *values) { Stop(__func__); }
void glGetPixelMapusv(GLenum map, GLushort *values) { Stop(__func__); }
void glGetPointerv(GLenum pname, GLvoid **params) { Stop(__func__); }
void glGetPolygonStipple(GLubyte *mask) { Stop(__func__); }
void glGetProgramInfoLog(GLuint program, GLsizei bufSize, GLsizei *length, GLchar *infoLog) { Stop(__func__); }
void glGetProgramiv(GLuint program, GLenum pname, GLint *params) { Stop(__func__); }
void glGetQueryObjectiv(GLuint id, GLenum pname, GLint *params) { Stop(__func__); }
void glGetQueryObjectuiv(GLuint id, GLenum pname, GLuint *params) { Stop(__func__); }
void glGetQueryiv(GLenum target, GLenum pname, GLint *params) { Stop(__func__); }
void glGetSeparableFilter(GLenum target, GLenum format, GLenum type, GLvoid *row, GLvoid *column, GLvoid *span) { Stop(__func__); }
void glGetShaderInfoLog(GLuint shader, GLsizei bufSize, GLsizei *length, GLchar *infoLog) { Stop(__func__); }
void glGetShaderSource(GLuint shader, GLsizei bufSize, GLsizei *length, GLchar *source) { Stop(__func__); }
void glGetShaderiv(GLuint shader, GLenum pname, GLint *params) { Stop(__func__); }
const GLubyte *glGetString(GLenum name) { Stop(__func__); }
void glGetTexEnvfv(GLenum target, GLenum pname, GLfloat *params) { Stop(__func__); }
void glGetTexEnviv(GLenum target, GLenum pname, GLint *params) { Stop(__func__); }
void glGetTexGendv(GLenum coord, GLenum pname, GLdouble *params) { Stop(__func__); }
void glGetTexGenfv(GLenum coord, GLenum pname, GLfloat *params) { Stop(__func__); }
void glGetTexGeniv(GLenum coord, GLenum pname, GLint *params) { Stop(__func__); }
void glGetTexImage(GLenum target, GLint level, GLenum format, GLenum type, GLvoid *pixels) { Stop(__func__); }
void glGetTexLevelParameterfv(GLenum target, GLint level, GLenum pname, GLfloat *params) { Stop(__func__); }
void glGetTexLevelParameteriv(GLenum target, GLint level, GLenum pname, GLint *params) { Stop(__func__); }
void glGetTexParameterfv(GLenum target, GLenum pname, GLfloat *params) { Stop(__func__); }
void glGetTexParameteriv(GLenum target, GLenum pname, GLint *params) { Stop(__func__); }
GLint glGetUniformLocation(GLuint program, const GLchar *name) { Stop(__func__); }
void glGetUniformfv(GLuint program, GLint location, GLfloat *params) { Stop(__func__); }
void glGetUniformiv(GLuint program, GLint location, GLint *params) { Stop(__func__); }
void glGetVertexAttribPointerv(GLuint index, GLenum pname, GLvoid **pointer) { Stop(__func__); }
void glGetVertexAttribdv(GLuint index, GLenum pname, GLdouble *params) { Stop(__func__); }
void glGetVertexAttribfv(GLuint index, GLenum pname, GLfloat *params) { Stop(__func__); }
void glGetVertexAttribiv(GLuint index, GLenum pname, GLint *params) { Stop(__func__); }
void glHint(GLenum target, GLenum mode) { Stop(__func__); }
void glHistogram(GLenum target, GLsizei width, GLenum internalformat, GLboolean sink) { Stop(__func__); }
void glIndexMask(GLuint mask) { Stop(__func__); }
void glIndexPointer(GLenum type, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glIndexd(GLdouble c) { Stop(__func__); }
void glIndexdv(const GLdouble *c) { Stop(__func__); }
void glIndexf(GLfloat c) { Stop(__func__); }
void glIndexfv(const GLfloat *c) { Stop(__func__); }
void glIndexi(GLint c) { Stop(__func__); }
void glIndexiv(const GLint *c) { Stop(__func__); }
void glIndexs(GLshort c) { Stop(__func__); }
void glIndexsv(const GLshort *c) { Stop(__func__); }
void glIndexub(GLubyte c) { Stop(__func__); }
void glIndexubv(const GLubyte *c) { Stop(__func__); }
void glInitNames(void) { Stop(__func__); }
void glInterleavedArrays(GLenum format, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
GLboolean glIsBuffer(GLuint buffer) { Stop(__func__); }
GLboolean glIsEnabled(GLenum cap) { Stop(__func__); }
GLboolean glIsList(GLuint list) { Stop(__func__); }
GLboolean glIsProgram(GLuint program) { Stop(__func__); }
GLboolean glIsQuery(GLuint id) { Stop(__func__); }
GLboolean glIsShader(GLuint shader) { Stop(__func__); }
GLboolean glIsTexture(GLuint texture) { Stop(__func__); }
void glLightModelf(GLenum pname, GLfloat param) { Stop(__func__); }
void glLightModelfv(GLenum pname, const GLfloat *params) { Stop(__func__); }
void glLightModeli(GLenum pname, GLint param) { Stop(__func__); }
void glLightModeliv(GLenum pname, const GLint *params) { Stop(__func__); }
void glLightf(GLenum light, GLenum pname, GLfloat param) { Stop(__func__); }
void glLightfv(GLenum light, GLenum pname, const GLfloat *params) { Stop(__func__); }
void glLighti(GLenum light, GLenum pname, GLint param) { Stop(__func__); }
void glLightiv(GLenum light, GLenum pname, const GLint *params) { Stop(__func__); }
void glLineStipple(GLint factor, GLushort pattern) { Stop(__func__); }
void glLineWidth(GLfloat width) { Stop(__func__); }
void glLinkProgram(GLuint program) { Stop(__func__); }
void glListBase(GLuint base) { Stop(__func__); }
void glLoadIdentity(void) { Stop(__func__); }
void glLoadMatrixd(const GLdouble *m) { Stop(__func__); }
void glLoadMatrixf(const GLfloat *m) { Stop(__func__); }
void glLoadName(GLuint name) { Stop(__func__); }
void glLoadTransposeMatrixd(const GLdouble *m) { Stop(__func__); }
void glLoadTransposeMatrixf(const GLfloat *m) { Stop(__func__); }
void glLogicOp(GLenum opcode) { Stop(__func__); }
void glMap1d(GLenum target, GLdouble u1, GLdouble u2, GLint stride, GLint order, const GLdouble *points) { Stop(__func__); }
void glMap1f(GLenum target, GLfloat u1, GLfloat u2, GLint stride, GLint order, const GLfloat *points) { Stop(__func__); }
void glMap2d(GLenum target, GLdouble u1, GLdouble u2, GLint ustride, GLint uorder, GLdouble v1, GLdouble v2, GLint vstride, GLint vorder, const GLdouble *points) { Stop(__func__); }
void glMap2f(GLenum target, GLfloat u1, GLfloat u2, GLint ustride, GLint uorder, GLfloat v1, GLfloat v2, GLint vstride, GLint vorder, const GLfloat *points) { Stop(__func__); }
GLvoid *glMapBuffer(GLenum target, GLenum access) { Stop(__func__); }
void glMapGrid1d(GLint un, GLdouble u1, GLdouble u2) { Stop(__func__); }
void glMapGrid1f(GLint un, GLfloat u1, GLfloat u2) { Stop(__func__); }
void glMapGrid2d(GLint un, GLdouble u1, GLdouble u2, GLint vn, GLdouble v1, GLdouble v2) { Stop(__func__); }
void glMapGrid2f(GLint un, GLfloat u1, GLfloat u2, GLint vn, GLfloat v1, GLfloat v2) { Stop(__func__); }
void glMaterialf(GLenum face, GLenum pname, GLfloat param) { Stop(__func__); }
void glMaterialfv(GLenum face, GLenum pname, const GLfloat *params) { Stop(__func__); }
void glMateriali(GLenum face, GLenum pname, GLint param) { Stop(__func__); }
void glMaterialiv(GLenum face, GLenum pname, const GLint *params) { Stop(__func__); }
void glMatrixMode(GLenum mode) { Stop(__func__); }
void glMinmax(GLenum target, GLenum internalformat, GLboolean sink) { Stop(__func__); }
void glMultMatrixd(const GLdouble *m) { Stop(__func__); }
void glMultMatrixf(const GLfloat *m) { Stop(__func__); }
void glMultTransposeMatrixd(const GLdouble *m) { Stop(__func__); }
void glMultTransposeMatrixf(const GLfloat *m) { Stop(__func__); }
void glMultiDrawArrays(GLenum mode, const GLint *first, const GLsizei *count, GLsizei primcount) { Stop(__func__); }
void glMultiDrawElements(GLenum mode, const GLsizei *count, GLenum type, const GLvoid *const *indices, GLsizei primcount) { Stop(__func__); }
void glMultiTexCoord1d(GLenum target, GLdouble s) { Stop(__func__); }
void glMultiTexCoord1dv(GLenum target, const GLdouble *v) { Stop(__func__); }
void glMultiTexCoord1f(GLenum target, GLfloat s) { Stop(__func__); }
void glMultiTexCoord1fv(GLenum target, const GLfloat *v) { Stop(__func__); }
void glMultiTexCoord1i(GLenum target, GLint s) { Stop(__func__); }
void glMultiTexCoord1iv(GLenum target, const GLint *v) { Stop(__func__); }
void glMultiTexCoord1s(GLenum target, GLshort s) { Stop(__func__); }
void glMultiTexCoord1sv(GLenum target, const GLshort *v) { Stop(__func__); }
void glMultiTexCoord2d(GLenum target, GLdouble s, GLdouble t) { Stop(__func__); }
void glMultiTexCoord2dv(GLenum target, const GLdouble *v) { Stop(__func__); }
void glMultiTexCoord2f(GLenum target, GLfloat s, GLfloat t) { Stop(__func__); }
void glMultiTexCoord2fv(GLenum target, const GLfloat *v) { Stop(__func__); }
void glMultiTexCoord2i(GLenum target, GLint s, GLint t) { Stop(__func__); }
void glMultiTexCoord2iv(GLenum target, const GLint *v) { Stop(__func__); }
void glMultiTexCoord2s(GLenum target, GLshort s, GLshort t) { Stop(__func__); }
void glMultiTexCoord2sv(GLenum target, const GLshort *v) { Stop(__func__); }
void glMultiTexCoord3d(GLenum target, GLdouble s, GLdouble t, GLdouble r) { Stop(__func__); }
void glMultiTexCoord3dv(GLenum target, const GLdouble *v) { Stop(__func__); }
void glMultiTexCoord3f(GLenum target, GLfloat s, GLfloat t, GLfloat r) { Stop(__func__); }
void glMultiTexCoord3fv(GLenum target, const GLfloat *v) { Stop(__func__); }
void glMultiTexCoord3i(GLenum target, GLint s, GLint t, GLint r) { Stop(__func__); }
void glMultiTexCoord3iv(GLenum target, const GLint *v) { Stop(__func__); }
void glMultiTexCoord3s(GLenum target, GLshort s, GLshort t, GLshort r) { Stop(__func__); }
void glMultiTexCoord3sv(GLenum target, const GLshort *v) { Stop(__func__); }
void glMultiTexCoord4d(GLenum target, GLdouble s, GLdouble t, GLdouble r, GLdouble q) { Stop(__func__); }
void glMultiTexCoord4dv(GLenum target, const GLdouble *v) { Stop(__func__); }
void glMultiTexCoord4f(GLenum target, GLfloat s, GLfloat t, GLfloat r, GLfloat q) { Stop(__func__); }
void glMultiTexCoord4fv(GLenum target, const GLfloat *v) { Stop(__func__); }
void glMultiTexCoord4i(GLenum target, GLint s, GLint t, GLint r, GLint q) { Stop(__func__); }
void glMultiTexCoord4iv(GLenum target, const GLint *v) { Stop(__func__); }
void glMultiTexCoord4s(GLenum target, GLshort s, GLshort t, GLshort r, GLshort q) { Stop(__func__); }
void glMultiTexCoord4sv(GLenum target, const GLshort *v) { Stop(__func__); }
void glNewList(GLuint list, GLenum mode) { Stop(__func__); }
void glNormal3b(GLbyte nx, GLbyte ny, GLbyte nz) { Stop(__func__); }
void glNormal3bv(const GLbyte *v) { Stop(__func__); }
void glNormal3d(GLdouble nx, GLdouble ny, GLdouble nz) { Stop(__func__); }
void glNormal3dv(const GLdouble *v) { Stop(__func__); }
void glNormal3f(GLfloat nx, GLfloat ny, GLfloat nz) { Stop(__func__); }
void glNormal3fv(const GLfloat *v) { Stop(__func__); }
void glNormal3i(GLint nx, GLint ny, GLint nz) { Stop(__func__); }
void glNormal3iv(const GLint *v) { Stop(__func__); }
void glNormal3s(GLshort nx, GLshort ny, GLshort nz) { Stop(__func__); }
void glNormal3sv(const GLshort *v) { Stop(__func__); }
void glNormalPointer(GLenum type, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glOrtho(GLdouble left, GLdouble right, GLdouble bottom, GLdouble top, GLdouble zNear, GLdouble zFar) { Stop(__func__); }
void glPassThrough(GLfloat token) { Stop(__func__); }
void glPixelMapfv(GLenum map, GLint mapsize, const GLfloat *values) { Stop(__func__); }
void glPixelMapuiv(GLenum map, GLint mapsize, const GLuint *values) { Stop(__func__); }
void glPixelMapusv(GLenum map, GLint mapsize, const GLushort *values) { Stop(__func__); }
void glPixelStoref(GLenum pname, GLfloat param) { Stop(__func__); }
void glPixelStorei(GLenum pname, GLint param) { Stop(__func__); }
void glPixelTransferf(GLenum pname, GLfloat param) { Stop(__func__); }
void glPixelTransferi(GLenum pname, GLint param) { Stop(__func__); }
void glPixelZoom(GLfloat xfactor, GLfloat yfactor) { Stop(__func__); }
void glPointParameterf(GLenum pname, GLfloat param) { Stop(__func__); }
void glPointParameterfv(GLenum pname, const GLfloat *params) { Stop(__func__); }
void glPointParameteri(GLenum pname, GLint param) { Stop(__func__); }
void glPointParameteriv(GLenum pname, const GLint *params) { Stop(__func__); }
void glPointSize(GLfloat size) { Stop(__func__); }
void glPolygonMode(GLenum face, GLenum mode) { Stop(__func__); }
void glPolygonOffset(GLfloat factor, GLfloat units) { Stop(__func__); }
void glPolygonStipple(const GLubyte *mask) { Stop(__func__); }
void glPopAttrib(void) { Stop(__func__); }
void glPopClientAttrib(void) { Stop(__func__); }
void glPopMatrix(void) { Stop(__func__); }
void glPopName(void) { Stop(__func__); }
void glPrioritizeTextures(GLsizei n, const GLuint *textures, const GLclampf *priorities) { Stop(__func__); }
void glPushAttrib(GLbitfield mask) { Stop(__func__); }
void glPushClientAttrib(GLbitfield mask) { Stop(__func__); }
void glPushMatrix(void) { Stop(__func__); }
void glPushName(GLuint name) { Stop(__func__); }
void glRasterPos2d(GLdouble x, GLdouble y) { Stop(__func__); }
void glRasterPos2dv(const GLdouble *v) { Stop(__func__); }
void glRasterPos2f(GLfloat x, GLfloat y) { Stop(__func__); }
void glRasterPos2fv(const GLfloat *v) { Stop(__func__); }
void glRasterPos2i(GLint x, GLint y) { Stop(__func__); }
void glRasterPos2iv(const GLint *v) { Stop(__func__); }
void glRasterPos2s(GLshort x, GLshort y) { Stop(__func__); }
void glRasterPos2sv(const GLshort *v) { Stop(__func__); }
void glRasterPos3d(GLdouble x, GLdouble y, GLdouble z) { Stop(__func__); }
void glRasterPos3dv(const GLdouble *v) { Stop(__func__); }
void glRasterPos3f(GLfloat x, GLfloat y, GLfloat z) { Stop(__func__); }
void glRasterPos3fv(const GLfloat *v) { Stop(__func__); }
void glRasterPos3i(GLint x, GLint y, GLint z) { Stop(__func__); }
void glRasterPos3iv(const GLint *v) { Stop(__func__); }
void glRasterPos3s(GLshort x, GLshort y, GLshort z) { Stop(__func__); }
void glRasterPos3sv(const GLshort *v) { Stop(__func__); }
void glRasterPos4d(GLdouble x, GLdouble y, GLdouble z, GLdouble w) { Stop(__func__); }
void glRasterPos4dv(const GLdouble *v) { Stop(__func__); }
void glRasterPos4f(GLfloat x, GLfloat y, GLfloat z, GLfloat w) { Stop(__func__); }
void glRasterPos4fv(const GLfloat *v) { Stop(__func__); }
void glRasterPos4i(GLint x, GLint y, GLint z, GLint w) { Stop(__func__); }
void glRasterPos4iv(const GLint *v) { Stop(__func__); }
void glRasterPos4s(GLshort x, GLshort y, GLshort z, GLshort w) { Stop(__func__); }
void glRasterPos4sv(const GLshort *v) { Stop(__func__); }
void glReadBuffer(GLenum mode) { Stop(__func__); }
void glReadPixels(GLint x, GLint y, GLsizei width, GLsizei height, GLenum format, GLenum type, GLvoid *pixels) { Stop(__func__); }
void glRectd(GLdouble x1, GLdouble y1, GLdouble x2, GLdouble y2) { Stop(__func__); }
void glRectdv(const GLdouble *v1, const GLdouble *v2) { Stop(__func__); }
void glRectf(GLfloat x1, GLfloat y1, GLfloat x2, GLfloat y2) { Stop(__func__); }
void glRectfv(const GLfloat *v1, const GLfloat *v2) { Stop(__func__); }
void glRecti(GLint x1, GLint y1, GLint x2, GLint y2) { Stop(__func__); }
void glRectiv(const GLint *v1, const GLint *v2) { Stop(__func__); }
void glRects(GLshort x1, GLshort y1, GLshort x2, GLshort y2) { Stop(__func__); }
void glRectsv(const GLshort *v1, const GLshort *v2) { Stop(__func__); }
GLint glRenderMode(GLenum mode) { Stop(__func__); }
void glResetHistogram(GLenum target) { Stop(__func__); }
void glResetMinmax(GLenum target) { Stop(__func__); }
void glRotated(GLdouble angle, GLdouble x, GLdouble y, GLdouble z) { Stop(__func__); }
void glRotatef(GLfloat angle, GLfloat x, GLfloat y, GLfloat z) { Stop(__func__); }
void glSampleCoverage(GLclampf value, GLboolean invert) { Stop(__func__); }
void glScaled(GLdouble x, GLdouble y, GLdouble z) { Stop(__func__); }
void glScalef(GLfloat x, GLfloat y, GLfloat z) { Stop(__func__); }
void glScissor(GLint x, GLint y, GLsizei width, GLsizei height) { Stop(__func__); }
void glSecondaryColor3b(GLbyte red, GLbyte green, GLbyte blue) { Stop(__func__); }
void glSecondaryColor3bv(const GLbyte *v) { Stop(__func__); }
void glSecondaryColor3d(GLdouble red, GLdouble green, GLdouble blue) { Stop(__func__); }
void glSecondaryColor3dv(const GLdouble *v) { Stop(__func__); }
void glSecondaryColor3f(GLfloat red, GLfloat green, GLfloat blue) { Stop(__func__); }
void glSecondaryColor3fv(const GLfloat *v) { Stop(__func__); }
void glSecondaryColor3i(GLint red, GLint green, GLint blue) { Stop(__func__); }
void glSecondaryColor3iv(const GLint *v) { Stop(__func__); }
void glSecondaryColor3s(GLshort red, GLshort green, GLshort blue) { Stop(__func__); }
void glSecondaryColor3sv(const GLshort *v) { Stop(__func__); }
void glSecondaryColor3ub(GLubyte red, GLubyte green, GLubyte blue) { Stop(__func__); }
void glSecondaryColor3ubv(const GLubyte *v) { Stop(__func__); }
void glSecondaryColor3ui(GLuint red, GLuint green, GLuint blue) { Stop(__func__); }
void glSecondaryColor3uiv(const GLuint *v) { Stop(__func__); }
void glSecondaryColor3us(GLushort red, GLushort green, GLushort blue) { Stop(__func__); }
void glSecondaryColor3usv(const GLushort *v) { Stop(__func__); }
void glSecondaryColorPointer(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glSelectBuffer(GLsizei size, GLuint *buffer) { Stop(__func__); }
void glSeparableFilter2D(GLenum target, GLenum internalformat, GLsizei width, GLsizei height, GLenum format, GLenum type, const GLvoid *row, const GLvoid *column) { Stop(__func__); }
void glShadeModel(GLenum mode) { Stop(__func__); }
void glShaderSource(GLuint shader, GLsizei count, const GLchar *const *string, const GLint *length) { Stop(__func__); }
void glStencilFunc(GLenum func, GLint ref, GLuint mask) { Stop(__func__); }
void glStencilFuncSeparate(GLenum face, GLenum func, GLint ref, GLuint mask) { Stop(__func__); }
void glStencilMask(GLuint mask) { Stop(__func__); }
void glStencilMaskSeparate(GLenum face, GLuint mask) { Stop(__func__); }
void glStencilOp(GLenum fail, GLenum zfail, GLenum zpass) { Stop(__func__); }
void glStencilOpSeparate(GLenum face, GLenum fail, GLenum zfail, GLenum zpass) { Stop(__func__); }
void glTexCoord1d(GLdouble s) { Stop(__func__); }
void glTexCoord1dv(const GLdouble *v) { Stop(__func__); }
void glTexCoord1f(GLfloat s) { Stop(__func__); }
void glTexCoord1fv(const GLfloat *v) { Stop(__func__); }
void glTexCoord1i(GLint s) { Stop(__func__); }
void glTexCoord1iv(const GLint *v) { Stop(__func__); }
void glTexCoord1s(GLshort s) { Stop(__func__); }
void glTexCoord1sv(const GLshort *v) { Stop(__func__); }
void glTexCoord2d(GLdouble s, GLdouble t) { Stop(__func__); }
void glTexCoord2dv(const GLdouble *v) { Stop(__func__); }
void glTexCoord2f(GLfloat s, GLfloat t) { Stop(__func__); }
void glTexCoord2fv(const GLfloat *v) { Stop(__func__); }
void glTexCoord2i(GLint s, GLint t) { Stop(__func__); }
void glTexCoord2iv(const GLint *v) { Stop(__func__); }
void glTexCoord2s(GLshort s, GLshort t) { Stop(__func__); }
void glTexCoord2sv(const GLshort *v) { Stop(__func__); }
void glTexCoord3d(GLdouble s, GLdouble t, GLdouble r) { Stop(__func__); }
void glTexCoord3dv(const GLdouble *v) { Stop(__func__); }
void glTexCoord3f(GLfloat s, GLfloat t, GLfloat r) { Stop(__func__); }
void glTexCoord3fv(const GLfloat *v) { Stop(__func__); }
void glTexCoord3i(GLint s, GLint t, GLint r) { Stop(__func__); }
void glTexCoord3iv(const GLint *v) { Stop(__func__); }
void glTexCoord3s(GLshort s, GLshort t, GLshort r) { Stop(__func__); }
void glTexCoord3sv(const GLshort *v) { Stop(__func__); }
void glTexCoord4d(GLdouble s, GLdouble t, GLdouble r, GLdouble q) { Stop(__func__); }
void glTexCoord4dv(const GLdouble *v) { Stop(__func__); }
void glTexCoord4f(GLfloat s, GLfloat t, GLfloat r, GLfloat q) { Stop(__func__); }
void glTexCoord4fv(const GLfloat *v) { Stop(__func__); }
void glTexCoord4i(GLint s, GLint t, GLint r, GLint q) { Stop(__func__); }
void glTexCoord4iv(const GLint *v) { Stop(__func__); }
void glTexCoord4s(GLshort s, GLshort t, GLshort r, GLshort q) { Stop(__func__); }
void glTexCoord4sv(const GLshort *v) { Stop(__func__); }
void glTexCoordPointer(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glTexEnvf(GLenum target, GLenum pname, GLfloat param) { Stop(__func__); }
void glTexEnvfv(GLenum target, GLenum pname, const GLfloat *params) { Stop(__func__); }
void glTexEnvi(GLenum target, GLenum pname, GLint param) { Stop(__func__); }
void glTexEnviv(GLenum target, GLenum pname, const GLint *params) { Stop(__func__); }
void glTexGend(GLenum coord, GLenum pname, GLdouble param) { Stop(__func__); }
void glTexGendv(GLenum coord, GLenum pname, const GLdouble *params) { Stop(__func__); }
void glTexGenf(GLenum coord, GLenum pname, GLfloat param) { Stop(__func__); }
void glTexGenfv(GLenum coord, GLenum pname, const GLfloat *params) { Stop(__func__); }
void glTexGeni(GLenum coord, GLenum pname, GLint param) { Stop(__func__); }
void glTexGeniv(GLenum coord, GLenum pname, const GLint *params) { Stop(__func__); }
void glTexImage1D(GLenum target, GLint level, GLint internalformat, GLsizei width, GLint border, GLenum format, GLenum type, const GLvoid *pixels) { Stop(__func__); }
void glTexImage2D(GLenum target, GLint level, GLint internalformat, GLsizei width, GLsizei height, GLint border, GLenum format, GLenum type, const GLvoid *pixels) { Stop(__func__); }
void glTexImage3D(GLenum target, GLint level, GLint internalformat, GLsizei width, GLsizei height, GLsizei depth, GLint border, GLenum format, GLenum type, const GLvoid *pixels) { Stop(__func__); }
void glTexParameterf(GLenum target, GLenum pname, GLfloat param) { Stop(__func__); }
void glTexParameterfv(GLenum target, GLenum pname, const GLfloat *params) { Stop(__func__); }
void glTexParameteri(GLenum target, GLenum pname, GLint param) { Stop(__func__); }
void glTexParameteriv(GLenum target, GLenum pname, const GLint *params) { Stop(__func__); }
void glTexSubImage1D(GLenum target, GLint level, GLint xoffset, GLsizei width, GLenum format, GLenum type, const GLvoid *pixels) { Stop(__func__); }
void glTexSubImage2D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLsizei width, GLsizei height, GLenum format, GLenum type, const GLvoid *pixels) { Stop(__func__); }
void glTexSubImage3D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint zoffset, GLsizei width, GLsizei height, GLsizei depth, GLenum format, GLenum type, const GLvoid *pixels) { Stop(__func__); }
void glTranslated(GLdouble x, GLdouble y, GLdouble z) { Stop(__func__); }
void glTranslatef(GLfloat x, GLfloat y, GLfloat z) { Stop(__func__); }
void glUniform1f(GLint location, GLfloat v0) { Stop(__func__); }
void glUniform1fv(GLint location, GLsizei count, const GLfloat *value) { Stop(__func__); }
void glUniform1i(GLint location, GLint v0) { Stop(__func__); }
void glUniform1iv(GLint location, GLsizei count, const GLint *value) { Stop(__func__); }
void glUniform2f(GLint location, GLfloat v0, GLfloat v1) { Stop(__func__); }
void glUniform2fv(GLint location, GLsizei count, const GLfloat *value) { Stop(__func__); }
void glUniform2i(GLint location, GLint v0, GLint v1) { Stop(__func__); }
void glUniform2iv(GLint location, GLsizei count, const GLint *value) { Stop(__func__); }
void glUniform3f(GLint location, GLfloat v0, GLfloat v1, GLfloat v2) { Stop(__func__); }
void glUniform3fv(GLint location, GLsizei count, const GLfloat *value) { Stop(__func__); }
void glUniform3i(GLint location, GLint v0, GLint v1, GLint v2) { Stop(__func__); }
void glUniform3iv(GLint location, GLsizei count, const GLint *value) { Stop(__func__); }
void glUniform4f(GLint location, GLfloat v0, GLfloat v1, GLfloat v2, GLfloat v3) { Stop(__func__); }
void glUniform4fv(GLint location, GLsizei count, const GLfloat *value) { Stop(__func__); }
void glUniform4i(GLint location, GLint v0, GLint v1, GLint v2, GLint v3) { Stop(__func__); }
void glUniform4iv(GLint location, GLsizei count, const GLint *value) { Stop(__func__); }
void glUniformMatrix2fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glUniformMatrix2x3fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glUniformMatrix2x4fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glUniformMatrix3fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glUniformMatrix3x2fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glUniformMatrix3x4fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glUniformMatrix4fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glUniformMatrix4x2fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glUniformMatrix4x3fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
GLboolean glUnmapBuffer(GLenum target) { Stop(__func__); }
void glUseProgram(GLuint program) { Stop(__func__); }
void glValidateProgram(GLuint program) { Stop(__func__); }
void glVertex2d(GLdouble x, GLdouble y) { Stop(__func__); }
void glVertex2dv(const GLdouble *v) { Stop(__func__); }
void glVertex2f(GLfloat x, GLfloat y) { Stop(__func__); }
void glVertex2fv(const GLfloat *v) { Stop(__func__); }
void glVertex2i(GLint x, GLint y) { Stop(__func__); }
void glVertex2iv(const GLint *v) { Stop(__func__); }
void glVertex2s(GLshort x, GLshort y) { Stop(__func__); }
void glVertex2sv(const GLshort *v) { Stop(__func__); }
void glVertex3d(GLdouble x, GLdouble y, GLdouble z) { Stop(__func__); }
void glVertex3dv(const GLdouble *v) { Stop(__func__); }
void glVertex3f(GLfloat x, GLfloat y, GLfloat z) { Stop(__func__); }
void glVertex3fv(const GLfloat *v) { Stop(__func__); }
void glVertex3i(GLint x, GLint y, GLint z) { Stop(__func__); }
void glVertex3iv(const GLint *v) { Stop(__func__); }
void glVertex3s(GLshort x, GLshort y, GLshort z) { Stop(__func__); }
void glVertex3sv(const GLshort *v) { Stop(__func__); }
void glVertex4d(GLdouble x, GLdouble y, GLdouble z, GLdouble w) { Stop(__func__); }
void glVertex4dv(const GLdouble *v) { Stop(__func__); }
void glVertex4f(GLfloat x, GLfloat y, GLfloat z, GLfloat w) { Stop(__func__); }
void glVertex4fv(const GLfloat *v) { Stop(__func__); }
void glVertex4i(GLint x, GLint y, GLint z, GLint w) { Stop(__func__); }
void glVertex4iv(const GLint *v) { Stop(__func__); }
void glVertex4s(GLshort x, GLshort y, GLshort z, GLshort w) { Stop(__func__); }
void glVertex4sv(const GLshort *v) { Stop(__func__); }
void glVertexAttrib1d(GLuint index, GLdouble x) { Stop(__func__); }
void glVertexAttrib1dv(GLuint index, const GLdouble *v) { Stop(__func__); }
void glVertexAttrib1f(GLuint index, GLfloat x) { Stop(__func__); }
void glVertexAttrib1fv(GLuint index, const GLfloat *v) { Stop(__func__); }
void glVertexAttrib1s(GLuint index, GLshort x) { Stop(__func__); }
void glVertexAttrib1sv(GLuint index, const GLshort *v) { Stop(__func__); }
void glVertexAttrib2d(GLuint index, GLdouble x, GLdouble y) { Stop(__func__); }
void glVertexAttrib2dv(GLuint index, const GLdouble *v) { Stop(__func__); }
void glVertexAttrib2f(GLuint index, GLfloat x, GLfloat y) { Stop(__func__); }
void glVertexAttrib2fv(GLuint index, const GLfloat *v) { Stop(__func__); }
void glVertexAttrib2s(GLuint index, GLshort x, GLshort y) { Stop(__func__); }
void glVertexAttrib2sv(GLuint index, const GLshort *v) { Stop(__func__); }
void glVertexAttrib3d(GLuint index, GLdouble x, GLdouble y, GLdouble z) { Stop(__func__); }
void glVertexAttrib3dv(GLuint index, const GLdouble *v) { Stop(__func__); }
void glVertexAttrib3f(GLuint index, GLfloat x, GLfloat y, GLfloat z) { Stop(__func__); }
void glVertexAttrib3fv(GLuint index, const GLfloat *v) { Stop(__func__); }
void glVertexAttrib3s(GLuint index, GLshort x, GLshort y, GLshort z) { Stop(__func__); }
void glVertexAttrib3sv(GLuint index, const GLshort *v) { Stop(__func__); }
void glVertexAttrib4Nbv(GLuint index, const GLbyte *v) { Stop(__func__); }
void glVertexAttrib4Niv(GLuint index, const GLint *v) { Stop(__func__); }
void glVertexAttrib4Nsv(GLuint index, const GLshort *v) { Stop(__func__); }
void glVertexAttrib4Nub(GLuint index, GLubyte x, GLubyte y, GLubyte z, GLubyte w) { Stop(__func__); }
void glVertexAttrib4Nubv(GLuint index, const GLubyte *v) { Stop(__func__); }
void glVertexAttrib4Nuiv(GLuint index, const GLuint *v) { Stop(__func__); }
void glVertexAttrib4Nusv(GLuint index, const GLushort *v) { Stop(__func__); }
void glVertexAttrib4bv(GLuint index, const GLbyte *v) { Stop(__func__); }
void glVertexAttrib4d(GLuint index, GLdouble x, GLdouble y, GLdouble z, GLdouble w) { Stop(__func__); }
void glVertexAttrib4dv(GLuint index, const GLdouble *v) { Stop(__func__); }
void glVertexAttrib4f(GLuint index, GLfloat x, GLfloat y, GLfloat z, GLfloat w) { Stop(__func__); }
void glVertexAttrib4fv(GLuint index, const GLfloat *v) { Stop(__func__); }
void glVertexAttrib4iv(GLuint index, const GLint *v) { Stop(__func__); }
void glVertexAttrib4s(GLuint index, GLshort x, GLshort y, GLshort z, GLshort w) { Stop(__func__); }
void glVertexAttrib4sv(GLuint index, const GLshort *v) { Stop(__func__); }
void glVertexAttrib4ubv(GLuint index, const GLubyte *v) { Stop(__func__); }
void glVertexAttrib4uiv(GLuint index, const GLuint *v) { Stop(__func__); }
void glVertexAttrib4usv(GLuint index, const GLushort *v) { Stop(__func__); }
void glVertexAttribPointer(GLuint index, GLint size, GLenum type, GLboolean normalized, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glVertexPointer(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glViewport(GLint x, GLint y, GLsizei width, GLsizei height) { Stop(__func__); }
void glWindowPos2d(GLdouble x, GLdouble y) { Stop(__func__); }
void glWindowPos2dv(const GLdouble *v) { Stop(__func__); }
void glWindowPos2f(GLfloat x, GLfloat y) { Stop(__func__); }
void glWindowPos2fv(const GLfloat *v) { Stop(__func__); }
void glWindowPos2i(GLint x, GLint y) { Stop(__func__); }
void glWindowPos2iv(const GLint *v) { Stop(__func__); }
void glWindowPos2s(GLshort x, GLshort y) { Stop(__func__); }
void glWindowPos2sv(const GLshort *v) { Stop(__func__); }
void glWindowPos3d(GLdouble x, GLdouble y, GLdouble z) { Stop(__func__); }
void glWindowPos3dv(const GLdouble *v) { Stop(__func__); }
void glWindowPos3f(GLfloat x, GLfloat y, GLfloat z) { Stop(__func__); }
void glWindowPos3fv(const GLfloat *v) { Stop(__func__); }
void glWindowPos3i(GLint x, GLint y, GLint z) { Stop(__func__); }
void glWindowPos3iv(const GLint *v) { Stop(__func__); }
void glWindowPos3s(GLshort x, GLshort y, GLshort z) { Stop(__func__); }
void glWindowPos3sv(const GLshort *v) { Stop(__func__); }
