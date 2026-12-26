// The functions of OpenGL that go on to the engine's as they are. Those that need more than that are in Fitted.m.
#include "Calls.h"

void glAccum(GLenum op, GLfloat value) { CALL(glAccum, op, value) }
void glActiveShaderProgram(GLuint pipeline, GLuint program) { CALL(glActiveShaderProgram, pipeline, program) }
void glActiveStencilFaceEXT(GLenum face) { CALL(glActiveStencilFaceEXT, face) }
void glActiveTexture(GLenum texture) { CALL(glActiveTexture, texture) }
void glActiveTextureARB(GLenum texture) { CALL(glActiveTextureARB, texture) }
void glAlphaFunc(GLenum func, GLclampf ref) { CALL(glAlphaFunc, func, ref) }
GLboolean glAreTexturesResident(GLsizei n, const GLuint *textures, GLboolean *residences) { RESULT(GLboolean, glAreTexturesResident, n, textures, residences) }
void glArrayElement(GLint i) { CALL(glArrayElement, i) }
void glAttachObjectARB(GLhandleARB containerObj, GLhandleARB obj) { CALL_AS(void (*)(GLuint, GLuint), glAttachObjectARB, NUMBER(containerObj), NUMBER(obj)) }
void glAttachShader(GLuint program, GLuint shader) { CALL(glAttachShader, program, shader) }
void glBegin(GLenum mode) { CALL(glBegin, mode) }
void glBeginConditionalRender(GLuint id, GLenum mode) { CALL(glBeginConditionalRender, id, mode) }
void glBeginConditionalRenderNV(GLuint id, GLenum mode) { CALL(glBeginConditionalRenderNV, id, mode) }
void glBeginQuery(GLenum target, GLuint id) { CALL(glBeginQuery, target, id) }
void glBeginQueryARB(GLenum target, GLuint id) { CALL(glBeginQueryARB, target, id) }
void glBeginQueryIndexed(GLenum target, GLuint index, GLuint id) { CALL(glBeginQueryIndexed, target, index, id) }
void glBeginTransformFeedback(GLenum primitiveMode) { CALL(glBeginTransformFeedback, primitiveMode) }
void glBeginTransformFeedbackEXT(GLenum primitiveMode) { CALL(glBeginTransformFeedbackEXT, primitiveMode) }
void glBindAttribLocation(GLuint program, GLuint index, const GLchar *name) { CALL(glBindAttribLocation, program, index, name) }
void glBindAttribLocationARB(GLhandleARB programObj, GLuint index, const GLcharARB *name) { CALL_AS(void (*)(GLuint, GLuint, const GLcharARB *), glBindAttribLocationARB, NUMBER(programObj), index, name) }
void glBindBuffer(GLenum target, GLuint buffer) { CALL(glBindBuffer, target, buffer) }
void glBindBufferARB(GLenum target, GLuint buffer) { CALL(glBindBufferARB, target, buffer) }
void glBindBufferBase(GLenum target, GLuint index, GLuint buffer) { CALL(glBindBufferBase, target, index, buffer) }
void glBindBufferBaseEXT(GLenum target, GLuint index, GLuint buffer) { CALL(glBindBufferBaseEXT, target, index, buffer) }
void glBindBufferOffsetEXT(GLenum target, GLuint index, GLuint buffer, GLintptr offset) { CALL(glBindBufferOffsetEXT, target, index, buffer, offset) }
void glBindBufferRange(GLenum target, GLuint index, GLuint buffer, GLintptr offset, GLsizeiptr size) { CALL(glBindBufferRange, target, index, buffer, offset, size) }
void glBindBufferRangeEXT(GLenum target, GLuint index, GLuint buffer, GLintptr offset, GLsizeiptr size) { CALL(glBindBufferRangeEXT, target, index, buffer, offset, size) }
void glBindFragDataLocation(GLuint program, GLuint color, const GLchar *name) { CALL(glBindFragDataLocation, program, color, name) }
void glBindFragDataLocationEXT(GLuint program, GLuint colorNumber, const GLchar *name) { CALL(glBindFragDataLocationEXT, program, colorNumber, name) }
void glBindFragDataLocationIndexed(GLuint program, GLuint colorNumber, GLuint index, const GLchar *name) { CALL(glBindFragDataLocationIndexed, program, colorNumber, index, name) }
void glBindFramebuffer(GLenum target, GLuint framebuffer) { CALL(glBindFramebuffer, target, framebuffer) }
void glBindFramebufferEXT(GLenum target, GLuint framebuffer) { CALL(glBindFramebufferEXT, target, framebuffer) }
void glBindProgramARB(GLenum target, GLuint program) { CALL(glBindProgramARB, target, program) }
void glBindProgramPipeline(GLuint pipeline) { CALL(glBindProgramPipeline, pipeline) }
void glBindRenderbuffer(GLenum target, GLuint renderbuffer) { CALL(glBindRenderbuffer, target, renderbuffer) }
void glBindRenderbufferEXT(GLenum target, GLuint renderbuffer) { CALL(glBindRenderbufferEXT, target, renderbuffer) }
void glBindSampler(GLuint unit, GLuint sampler) { CALL(glBindSampler, unit, sampler) }
void glBindTransformFeedback(GLenum target, GLuint id) { CALL(glBindTransformFeedback, target, id) }
void glBindVertexArray(GLuint array) { CALL(glBindVertexArray, array) }
void glBindVertexArrayAPPLE(GLuint id) { CALL(glBindVertexArrayAPPLE, id) }
void glBitmap(GLsizei width, GLsizei height, GLfloat xorig, GLfloat yorig, GLfloat xmove, GLfloat ymove, const GLubyte *bitmap) { CALL(glBitmap, width, height, xorig, yorig, xmove, ymove, bitmap) }
void glBlendColor(GLclampf red, GLclampf green, GLclampf blue, GLclampf alpha) { CALL(glBlendColor, red, green, blue, alpha) }
void glBlendColorEXT(GLclampf red, GLclampf green, GLclampf blue, GLclampf alpha) { CALL(glBlendColorEXT, red, green, blue, alpha) }
void glBlendEquation(GLenum mode) { CALL(glBlendEquation, mode) }
void glBlendEquationEXT(GLenum mode) { CALL(glBlendEquationEXT, mode) }
void glBlendEquationi(GLuint buf, GLenum mode) { CALL(glBlendEquationi, buf, mode) }
void glBlendEquationiARB(GLuint buf, GLenum mode) { CALL(glBlendEquationiARB, buf, mode) }
void glBlendEquationSeparate(GLenum modeRGB, GLenum modeAlpha) { CALL(glBlendEquationSeparate, modeRGB, modeAlpha) }
void glBlendEquationSeparateATI(GLenum equationRGB, GLenum equationAlpha) { CALL(glBlendEquationSeparateATI, equationRGB, equationAlpha) }
void glBlendEquationSeparateEXT(GLenum modeRGB, GLenum modeAlpha) { CALL(glBlendEquationSeparateEXT, modeRGB, modeAlpha) }
void glBlendEquationSeparatei(GLuint buf, GLenum modeRGB, GLenum modeAlpha) { CALL(glBlendEquationSeparatei, buf, modeRGB, modeAlpha) }
void glBlendEquationSeparateiARB(GLuint buf, GLenum modeRGB, GLenum modeAlpha) { CALL(glBlendEquationSeparateiARB, buf, modeRGB, modeAlpha) }
void glBlendFunc(GLenum sfactor, GLenum dfactor) { CALL(glBlendFunc, sfactor, dfactor) }
void glBlendFunci(GLuint buf, GLenum src, GLenum dst) { CALL(glBlendFunci, buf, src, dst) }
void glBlendFunciARB(GLuint buf, GLenum src, GLenum dst) { CALL(glBlendFunciARB, buf, src, dst) }
void glBlendFuncSeparate(GLenum srcRGB, GLenum dstRGB, GLenum srcAlpha, GLenum dstAlpha) { CALL(glBlendFuncSeparate, srcRGB, dstRGB, srcAlpha, dstAlpha) }
void glBlendFuncSeparateEXT(GLenum sfactorRGB, GLenum dfactorRGB, GLenum sfactorAlpha, GLenum dfactorAlpha) { CALL(glBlendFuncSeparateEXT, sfactorRGB, dfactorRGB, sfactorAlpha, dfactorAlpha) }
void glBlendFuncSeparatei(GLuint buf, GLenum srcRGB, GLenum dstRGB, GLenum srcAlpha, GLenum dstAlpha) { CALL(glBlendFuncSeparatei, buf, srcRGB, dstRGB, srcAlpha, dstAlpha) }
void glBlendFuncSeparateiARB(GLuint buf, GLenum srcRGB, GLenum dstRGB, GLenum srcAlpha, GLenum dstAlpha) { CALL(glBlendFuncSeparateiARB, buf, srcRGB, dstRGB, srcAlpha, dstAlpha) }
void glBlitFramebuffer(GLint srcX0, GLint srcY0, GLint srcX1, GLint srcY1, GLint dstX0, GLint dstY0, GLint dstX1, GLint dstY1, GLbitfield mask, GLenum filter) { CALL(glBlitFramebuffer, srcX0, srcY0, srcX1, srcY1, dstX0, dstY0, dstX1, dstY1, mask, filter) }
void glBlitFramebufferEXT(GLint srcX0, GLint srcY0, GLint srcX1, GLint srcY1, GLint dstX0, GLint dstY0, GLint dstX1, GLint dstY1, GLbitfield mask, GLenum filter) { CALL(glBlitFramebufferEXT, srcX0, srcY0, srcX1, srcY1, dstX0, dstY0, dstX1, dstY1, mask, filter) }
void glBufferData(GLenum target, GLsizeiptr size, const GLvoid *data, GLenum usage) { CALL(glBufferData, target, size, data, usage) }
void glBufferDataARB(GLenum target, GLsizeiptrARB size, const GLvoid *data, GLenum usage) { CALL(glBufferDataARB, target, size, data, usage) }
void glBufferSubData(GLenum target, GLintptr offset, GLsizeiptr size, const GLvoid *data) { CALL(glBufferSubData, target, offset, size, data) }
void glBufferSubDataARB(GLenum target, GLintptrARB offset, GLsizeiptrARB size, const GLvoid *data) { CALL(glBufferSubDataARB, target, offset, size, data) }
void glCallList(GLuint list) { CALL(glCallList, list) }
void glCallLists(GLsizei n, GLenum type, const GLvoid *lists) { CALL(glCallLists, n, type, lists) }
GLenum glCheckFramebufferStatus(GLenum target) { RESULT(GLenum, glCheckFramebufferStatus, target) }
GLenum glCheckFramebufferStatusEXT(GLenum target) { RESULT(GLenum, glCheckFramebufferStatusEXT, target) }
void glClampColor(GLenum target, GLenum clamp) { CALL(glClampColor, target, clamp) }
void glClampColorARB(GLenum target, GLenum clamp) { CALL(glClampColorARB, target, clamp) }
void glClear(GLbitfield mask) { CALL(glClear, mask) }
void glClearAccum(GLfloat red, GLfloat green, GLfloat blue, GLfloat alpha) { CALL(glClearAccum, red, green, blue, alpha) }
void glClearBufferfi(GLenum buffer, GLint drawbuffer, GLfloat depth, GLint stencil) { CALL(glClearBufferfi, buffer, drawbuffer, depth, stencil) }
void glClearBufferfv(GLenum buffer, GLint drawbuffer, const GLfloat *value) { CALL(glClearBufferfv, buffer, drawbuffer, value) }
void glClearBufferiv(GLenum buffer, GLint drawbuffer, const GLint *value) { CALL(glClearBufferiv, buffer, drawbuffer, value) }
void glClearBufferuiv(GLenum buffer, GLint drawbuffer, const GLuint *value) { CALL(glClearBufferuiv, buffer, drawbuffer, value) }
void glClearColor(GLclampf red, GLclampf green, GLclampf blue, GLclampf alpha) { CALL(glClearColor, red, green, blue, alpha) }
void glClearColorIiEXT(GLint r, GLint g, GLint b, GLint a) { CALL(glClearColorIiEXT, r, g, b, a) }
void glClearColorIuiEXT(GLuint r, GLuint g, GLuint b, GLuint a) { CALL(glClearColorIuiEXT, r, g, b, a) }
void glClearDepth(GLclampd depth) { CALL(glClearDepth, depth) }
void glClearDepthf(GLclampf d) { CALL(glClearDepthf, d) }
void glClearIndex(GLfloat c) { CALL(glClearIndex, c) }
void glClearStencil(GLint s) { CALL(glClearStencil, s) }
void glClientActiveTexture(GLenum texture) { CALL(glClientActiveTexture, texture) }
void glClientActiveTextureARB(GLenum texture) { CALL(glClientActiveTextureARB, texture) }
GLenum glClientWaitSync(GLsync sync, GLbitfield flags, GLuint64 timeout) { RESULT(GLenum, glClientWaitSync, sync, flags, timeout) }
void glClipPlane(GLenum plane, const GLdouble *equation) { CALL(glClipPlane, plane, equation) }
void glColor3b(GLbyte red, GLbyte green, GLbyte blue) { CALL(glColor3b, red, green, blue) }
void glColor3bv(const GLbyte *v) { CALL(glColor3bv, v) }
void glColor3d(GLdouble red, GLdouble green, GLdouble blue) { CALL(glColor3d, red, green, blue) }
void glColor3dv(const GLdouble *v) { CALL(glColor3dv, v) }
void glColor3f(GLfloat red, GLfloat green, GLfloat blue) { CALL(glColor3f, red, green, blue) }
void glColor3fv(const GLfloat *v) { CALL(glColor3fv, v) }
void glColor3i(GLint red, GLint green, GLint blue) { CALL(glColor3i, red, green, blue) }
void glColor3iv(const GLint *v) { CALL(glColor3iv, v) }
void glColor3s(GLshort red, GLshort green, GLshort blue) { CALL(glColor3s, red, green, blue) }
void glColor3sv(const GLshort *v) { CALL(glColor3sv, v) }
void glColor3ub(GLubyte red, GLubyte green, GLubyte blue) { CALL(glColor3ub, red, green, blue) }
void glColor3ubv(const GLubyte *v) { CALL(glColor3ubv, v) }
void glColor3ui(GLuint red, GLuint green, GLuint blue) { CALL(glColor3ui, red, green, blue) }
void glColor3uiv(const GLuint *v) { CALL(glColor3uiv, v) }
void glColor3us(GLushort red, GLushort green, GLushort blue) { CALL(glColor3us, red, green, blue) }
void glColor3usv(const GLushort *v) { CALL(glColor3usv, v) }
void glColor4b(GLbyte red, GLbyte green, GLbyte blue, GLbyte alpha) { CALL(glColor4b, red, green, blue, alpha) }
void glColor4bv(const GLbyte *v) { CALL(glColor4bv, v) }
void glColor4d(GLdouble red, GLdouble green, GLdouble blue, GLdouble alpha) { CALL(glColor4d, red, green, blue, alpha) }
void glColor4dv(const GLdouble *v) { CALL(glColor4dv, v) }
void glColor4f(GLfloat red, GLfloat green, GLfloat blue, GLfloat alpha) { CALL(glColor4f, red, green, blue, alpha) }
void glColor4fv(const GLfloat *v) { CALL(glColor4fv, v) }
void glColor4i(GLint red, GLint green, GLint blue, GLint alpha) { CALL(glColor4i, red, green, blue, alpha) }
void glColor4iv(const GLint *v) { CALL(glColor4iv, v) }
void glColor4s(GLshort red, GLshort green, GLshort blue, GLshort alpha) { CALL(glColor4s, red, green, blue, alpha) }
void glColor4sv(const GLshort *v) { CALL(glColor4sv, v) }
void glColor4ub(GLubyte red, GLubyte green, GLubyte blue, GLubyte alpha) { CALL(glColor4ub, red, green, blue, alpha) }
void glColor4ubv(const GLubyte *v) { CALL(glColor4ubv, v) }
void glColor4ui(GLuint red, GLuint green, GLuint blue, GLuint alpha) { CALL(glColor4ui, red, green, blue, alpha) }
void glColor4uiv(const GLuint *v) { CALL(glColor4uiv, v) }
void glColor4us(GLushort red, GLushort green, GLushort blue, GLushort alpha) { CALL(glColor4us, red, green, blue, alpha) }
void glColor4usv(const GLushort *v) { CALL(glColor4usv, v) }
void glColorMask(GLboolean red, GLboolean green, GLboolean blue, GLboolean alpha) { CALL(glColorMask, red, green, blue, alpha) }
void glColorMaski(GLuint index, GLboolean r, GLboolean g, GLboolean b, GLboolean a) { CALL(glColorMaski, index, r, g, b, a) }
void glColorMaskIndexedEXT(GLuint index, GLboolean r, GLboolean g, GLboolean b, GLboolean a) { CALL(glColorMaskIndexedEXT, index, r, g, b, a) }
void glColorMaterial(GLenum face, GLenum mode) { CALL(glColorMaterial, face, mode) }
void glColorPointer(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glColorPointer, size, type, stride, pointer) }
void glColorSubTable(GLenum target, GLsizei start, GLsizei count, GLenum format, GLenum type, const GLvoid *data) { CALL(glColorSubTable, target, start, count, format, type, data) }
void glColorTable(GLenum target, GLenum internalformat, GLsizei width, GLenum format, GLenum type, const GLvoid *table) { CALL(glColorTable, target, internalformat, width, format, type, table) }
void glColorTableParameterfv(GLenum target, GLenum pname, const GLfloat *params) { CALL(glColorTableParameterfv, target, pname, params) }
void glColorTableParameteriv(GLenum target, GLenum pname, const GLint *params) { CALL(glColorTableParameteriv, target, pname, params) }
void glCompileShader(GLuint shader) { CALL(glCompileShader, shader) }
void glCompileShaderARB(GLhandleARB shaderObj) { CALL_AS(void (*)(GLuint), glCompileShaderARB, NUMBER(shaderObj)) }
void glCompileShaderIncludeARB(GLuint shader, GLsizei count, const GLchar *const *path, const GLint *length) { CALL(glCompileShaderIncludeARB, shader, count, path, length) }
void glCompressedTexImage1D(GLenum target, GLint level, GLenum internalformat, GLsizei width, GLint border, GLsizei imageSize, const GLvoid *data) { CALL(glCompressedTexImage1D, target, level, internalformat, width, border, imageSize, data) }
void glCompressedTexImage1DARB(GLenum target, GLint level, GLenum internalformat, GLsizei width, GLint border, GLsizei imageSize, const GLvoid *data) { CALL(glCompressedTexImage1DARB, target, level, internalformat, width, border, imageSize, data) }
void glCompressedTexImage2D(GLenum target, GLint level, GLenum internalformat, GLsizei width, GLsizei height, GLint border, GLsizei imageSize, const GLvoid *data) { CALL(glCompressedTexImage2D, target, level, internalformat, width, height, border, imageSize, data) }
void glCompressedTexImage2DARB(GLenum target, GLint level, GLenum internalformat, GLsizei width, GLsizei height, GLint border, GLsizei imageSize, const GLvoid *data) { CALL(glCompressedTexImage2DARB, target, level, internalformat, width, height, border, imageSize, data) }
void glCompressedTexImage3D(GLenum target, GLint level, GLenum internalformat, GLsizei width, GLsizei height, GLsizei depth, GLint border, GLsizei imageSize, const GLvoid *data) { CALL(glCompressedTexImage3D, target, level, internalformat, width, height, depth, border, imageSize, data) }
void glCompressedTexImage3DARB(GLenum target, GLint level, GLenum internalformat, GLsizei width, GLsizei height, GLsizei depth, GLint border, GLsizei imageSize, const GLvoid *data) { CALL(glCompressedTexImage3DARB, target, level, internalformat, width, height, depth, border, imageSize, data) }
void glCompressedTexSubImage1D(GLenum target, GLint level, GLint xoffset, GLsizei width, GLenum format, GLsizei imageSize, const GLvoid *data) { CALL(glCompressedTexSubImage1D, target, level, xoffset, width, format, imageSize, data) }
void glCompressedTexSubImage1DARB(GLenum target, GLint level, GLint xoffset, GLsizei width, GLenum format, GLsizei imageSize, const GLvoid *data) { CALL(glCompressedTexSubImage1DARB, target, level, xoffset, width, format, imageSize, data) }
void glCompressedTexSubImage2D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLsizei width, GLsizei height, GLenum format, GLsizei imageSize, const GLvoid *data) { CALL(glCompressedTexSubImage2D, target, level, xoffset, yoffset, width, height, format, imageSize, data) }
void glCompressedTexSubImage2DARB(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLsizei width, GLsizei height, GLenum format, GLsizei imageSize, const GLvoid *data) { CALL(glCompressedTexSubImage2DARB, target, level, xoffset, yoffset, width, height, format, imageSize, data) }
void glCompressedTexSubImage3D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint zoffset, GLsizei width, GLsizei height, GLsizei depth, GLenum format, GLsizei imageSize, const GLvoid *data) { CALL(glCompressedTexSubImage3D, target, level, xoffset, yoffset, zoffset, width, height, depth, format, imageSize, data) }
void glCompressedTexSubImage3DARB(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint zoffset, GLsizei width, GLsizei height, GLsizei depth, GLenum format, GLsizei imageSize, const GLvoid *data) { CALL(glCompressedTexSubImage3DARB, target, level, xoffset, yoffset, zoffset, width, height, depth, format, imageSize, data) }
void glConvolutionFilter1D(GLenum target, GLenum internalformat, GLsizei width, GLenum format, GLenum type, const GLvoid *image) { CALL(glConvolutionFilter1D, target, internalformat, width, format, type, image) }
void glConvolutionFilter2D(GLenum target, GLenum internalformat, GLsizei width, GLsizei height, GLenum format, GLenum type, const GLvoid *image) { CALL(glConvolutionFilter2D, target, internalformat, width, height, format, type, image) }
void glConvolutionParameterf(GLenum target, GLenum pname, GLfloat params) { CALL(glConvolutionParameterf, target, pname, params) }
void glConvolutionParameterfv(GLenum target, GLenum pname, const GLfloat *params) { CALL(glConvolutionParameterfv, target, pname, params) }
void glConvolutionParameteri(GLenum target, GLenum pname, GLint params) { CALL(glConvolutionParameteri, target, pname, params) }
void glConvolutionParameteriv(GLenum target, GLenum pname, const GLint *params) { CALL(glConvolutionParameteriv, target, pname, params) }
void glCopyBufferSubData(GLenum readTarget, GLenum writeTarget, GLintptr readOffset, GLintptr writeOffset, GLsizeiptr size) { CALL(glCopyBufferSubData, readTarget, writeTarget, readOffset, writeOffset, size) }
void glCopyColorSubTable(GLenum target, GLsizei start, GLint x, GLint y, GLsizei width) { CALL(glCopyColorSubTable, target, start, x, y, width) }
void glCopyColorTable(GLenum target, GLenum internalformat, GLint x, GLint y, GLsizei width) { CALL(glCopyColorTable, target, internalformat, x, y, width) }
void glCopyConvolutionFilter1D(GLenum target, GLenum internalformat, GLint x, GLint y, GLsizei width) { CALL(glCopyConvolutionFilter1D, target, internalformat, x, y, width) }
void glCopyConvolutionFilter2D(GLenum target, GLenum internalformat, GLint x, GLint y, GLsizei width, GLsizei height) { CALL(glCopyConvolutionFilter2D, target, internalformat, x, y, width, height) }
void glCopyPixels(GLint x, GLint y, GLsizei width, GLsizei height, GLenum type) { CALL(glCopyPixels, x, y, width, height, type) }
void glCopyTexImage1D(GLenum target, GLint level, GLenum internalformat, GLint x, GLint y, GLsizei width, GLint border) { CALL(glCopyTexImage1D, target, level, internalformat, x, y, width, border) }
void glCopyTexImage2D(GLenum target, GLint level, GLenum internalformat, GLint x, GLint y, GLsizei width, GLsizei height, GLint border) { CALL(glCopyTexImage2D, target, level, internalformat, x, y, width, height, border) }
void glCopyTexSubImage1D(GLenum target, GLint level, GLint xoffset, GLint x, GLint y, GLsizei width) { CALL(glCopyTexSubImage1D, target, level, xoffset, x, y, width) }
void glCopyTexSubImage2D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint x, GLint y, GLsizei width, GLsizei height) { CALL(glCopyTexSubImage2D, target, level, xoffset, yoffset, x, y, width, height) }
void glCopyTexSubImage3D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint zoffset, GLint x, GLint y, GLsizei width, GLsizei height) { CALL(glCopyTexSubImage3D, target, level, xoffset, yoffset, zoffset, x, y, width, height) }
GLuint glCreateProgram(void) { RESULT(GLuint, glCreateProgram) }
GLhandleARB glCreateProgramObjectARB(void) { static void *function; GLuint result = 0; if (GLEnter(&function, "glCreateProgramObjectARB")) { result = ((GLuint (*)(void))function)(); GLLeave(); } return (GLhandleARB)(uintptr_t)result; }
GLuint glCreateShader(GLenum type) { RESULT(GLuint, glCreateShader, type) }
GLhandleARB glCreateShaderObjectARB(GLenum shaderType) { static void *function; GLuint result = 0; if (GLEnter(&function, "glCreateShaderObjectARB")) { result = ((GLuint (*)(GLenum))function)(shaderType); GLLeave(); } return (GLhandleARB)(uintptr_t)result; }
GLuint glCreateShaderProgramv(GLenum type, GLsizei count, const GLchar *const *strings) { RESULT(GLuint, glCreateShaderProgramv, type, count, strings) }
void glCullFace(GLenum mode) { CALL(glCullFace, mode) }
void glDeleteBuffers(GLsizei n, const GLuint *buffers) { CALL(glDeleteBuffers, n, buffers) }
void glDeleteBuffersARB(GLsizei n, const GLuint *buffers) { CALL(glDeleteBuffersARB, n, buffers) }
void glDeleteFramebuffers(GLsizei n, const GLuint *framebuffers) { CALL(glDeleteFramebuffers, n, framebuffers) }
void glDeleteFramebuffersEXT(GLsizei n, const GLuint *framebuffers) { CALL(glDeleteFramebuffersEXT, n, framebuffers) }
void glDeleteLists(GLuint list, GLsizei range) { CALL(glDeleteLists, list, range) }
void glDeleteNamedStringARB(GLint namelen, const GLchar *name) { CALL(glDeleteNamedStringARB, namelen, name) }
void glDeleteObjectARB(GLhandleARB obj) { CALL_AS(void (*)(GLuint), glDeleteObjectARB, NUMBER(obj)) }
void glDeleteProgram(GLuint program) { CALL(glDeleteProgram, program) }
void glDeleteProgramPipelines(GLsizei n, const GLuint *pipelines) { CALL(glDeleteProgramPipelines, n, pipelines) }
void glDeleteProgramsARB(GLsizei n, const GLuint *programs) { CALL(glDeleteProgramsARB, n, programs) }
void glDeleteQueries(GLsizei n, const GLuint *ids) { CALL(glDeleteQueries, n, ids) }
void glDeleteQueriesARB(GLsizei n, const GLuint *ids) { CALL(glDeleteQueriesARB, n, ids) }
void glDeleteRenderbuffers(GLsizei n, const GLuint *renderbuffers) { CALL(glDeleteRenderbuffers, n, renderbuffers) }
void glDeleteRenderbuffersEXT(GLsizei n, const GLuint *renderbuffers) { CALL(glDeleteRenderbuffersEXT, n, renderbuffers) }
void glDeleteSamplers(GLsizei count, const GLuint *samplers) { CALL(glDeleteSamplers, count, samplers) }
void glDeleteShader(GLuint shader) { CALL(glDeleteShader, shader) }
void glDeleteSync(GLsync sync) { CALL(glDeleteSync, sync) }
void glDeleteTransformFeedbacks(GLsizei n, const GLuint *ids) { CALL(glDeleteTransformFeedbacks, n, ids) }
void glDeleteVertexArrays(GLsizei n, const GLuint *arrays) { CALL(glDeleteVertexArrays, n, arrays) }
void glDeleteVertexArraysAPPLE(GLsizei n, const GLuint *ids) { CALL(glDeleteVertexArraysAPPLE, n, ids) }
void glDepthBoundsEXT(GLclampd zmin, GLclampd zmax) { CALL(glDepthBoundsEXT, zmin, zmax) }
void glDepthFunc(GLenum func) { CALL(glDepthFunc, func) }
void glDepthMask(GLboolean flag) { CALL(glDepthMask, flag) }
void glDepthRange(GLclampd zNear, GLclampd zFar) { CALL(glDepthRange, zNear, zFar) }
void glDepthRangeArrayv(GLuint first, GLsizei count, const GLclampd *v) { CALL(glDepthRangeArrayv, first, count, v) }
void glDepthRangef(GLclampf n, GLclampf f) { CALL(glDepthRangef, n, f) }
void glDepthRangeIndexed(GLuint index, GLclampd n, GLclampd f) { CALL(glDepthRangeIndexed, index, n, f) }
void glDetachObjectARB(GLhandleARB containerObj, GLhandleARB attachedObj) { CALL_AS(void (*)(GLuint, GLuint), glDetachObjectARB, NUMBER(containerObj), NUMBER(attachedObj)) }
void glDetachShader(GLuint program, GLuint shader) { CALL(glDetachShader, program, shader) }
void glDisable(GLenum cap) { CALL(glDisable, cap) }
void glDisableClientState(GLenum array) { CALL(glDisableClientState, array) }
void glDisablei(GLenum target, GLuint index) { CALL(glDisablei, target, index) }
void glDisableIndexedEXT(GLenum target, GLuint index) { CALL(glDisableIndexedEXT, target, index) }
void glDisableVertexAttribAPPLE(GLuint index, GLenum pname) { CALL(glDisableVertexAttribAPPLE, index, pname) }
void glDisableVertexAttribArray(GLuint index) { CALL(glDisableVertexAttribArray, index) }
void glDisableVertexAttribArrayARB(GLuint index) { CALL(glDisableVertexAttribArrayARB, index) }
void glDrawArrays(GLenum mode, GLint first, GLsizei count) { CALL(glDrawArrays, mode, first, count) }
void glDrawArraysIndirect(GLenum mode, const GLvoid *indirect) { CALL(glDrawArraysIndirect, mode, indirect) }
void glDrawArraysInstanced(GLenum mode, GLint first, GLsizei count, GLsizei instancecount) { CALL(glDrawArraysInstanced, mode, first, count, instancecount) }
void glDrawArraysInstancedARB(GLenum mode, GLint first, GLsizei count, GLsizei primcount) { CALL(glDrawArraysInstancedARB, mode, first, count, primcount) }
void glDrawBuffer(GLenum mode) { CALL(glDrawBuffer, mode) }
void glDrawBuffers(GLsizei n, const GLenum *bufs) { CALL(glDrawBuffers, n, bufs) }
void glDrawBuffersARB(GLsizei n, const GLenum *bufs) { CALL(glDrawBuffersARB, n, bufs) }
void glDrawElements(GLenum mode, GLsizei count, GLenum type, const GLvoid *indices) { CALL(glDrawElements, mode, count, type, indices) }
void glDrawElementsBaseVertex(GLenum mode, GLsizei count, GLenum type, const GLvoid *indices, GLint base_vertex) { CALL(glDrawElementsBaseVertex, mode, count, type, indices, base_vertex) }
void glDrawElementsIndirect(GLenum mode, GLenum type, const GLvoid *indirect) { CALL(glDrawElementsIndirect, mode, type, indirect) }
void glDrawElementsInstanced(GLenum mode, GLsizei count, GLenum type, const GLvoid *indices, GLsizei instancecount) { CALL(glDrawElementsInstanced, mode, count, type, indices, instancecount) }
void glDrawElementsInstancedARB(GLenum mode, GLsizei count, GLenum type, const GLvoid *indices, GLsizei primcount) { CALL(glDrawElementsInstancedARB, mode, count, type, indices, primcount) }
void glDrawElementsInstancedBaseVertex(GLenum mode, GLsizei count, GLenum type, const GLvoid *indices, GLsizei primcount, GLint base_vertex) { CALL(glDrawElementsInstancedBaseVertex, mode, count, type, indices, primcount, base_vertex) }
void glDrawPixels(GLsizei width, GLsizei height, GLenum format, GLenum type, const GLvoid *pixels) { CALL(glDrawPixels, width, height, format, type, pixels) }
void glDrawRangeElements(GLenum mode, GLuint start, GLuint end, GLsizei count, GLenum type, const GLvoid *indices) { CALL(glDrawRangeElements, mode, start, end, count, type, indices) }
void glDrawRangeElementsBaseVertex(GLenum mode, GLuint start, GLuint end, GLsizei count, GLenum type, const GLvoid *indices, GLint base_vertex) { CALL(glDrawRangeElementsBaseVertex, mode, start, end, count, type, indices, base_vertex) }
void glDrawRangeElementsEXT(GLenum mode, GLuint start, GLuint end, GLsizei count, GLenum type, const GLvoid *indices) { CALL(glDrawRangeElementsEXT, mode, start, end, count, type, indices) }
void glDrawTransformFeedback(GLenum mode, GLuint id) { CALL(glDrawTransformFeedback, mode, id) }
void glDrawTransformFeedbackStream(GLenum mode, GLuint id, GLuint stream) { CALL(glDrawTransformFeedbackStream, mode, id, stream) }
void glEdgeFlag(GLboolean flag) { CALL(glEdgeFlag, flag) }
void glEdgeFlagPointer(GLsizei stride, const GLvoid *pointer) { CALL(glEdgeFlagPointer, stride, pointer) }
void glEdgeFlagv(const GLboolean *flag) { CALL(glEdgeFlagv, flag) }
void glEnable(GLenum cap) { CALL(glEnable, cap) }
void glEnableClientState(GLenum array) { CALL(glEnableClientState, array) }
void glEnablei(GLenum target, GLuint index) { CALL(glEnablei, target, index) }
void glEnableIndexedEXT(GLenum target, GLuint index) { CALL(glEnableIndexedEXT, target, index) }
void glEnableVertexAttribAPPLE(GLuint index, GLenum pname) { CALL(glEnableVertexAttribAPPLE, index, pname) }
void glEnableVertexAttribArray(GLuint index) { CALL(glEnableVertexAttribArray, index) }
void glEnableVertexAttribArrayARB(GLuint index) { CALL(glEnableVertexAttribArrayARB, index) }
void glEnd(void) { CALL(glEnd) }
void glEndConditionalRender(void) { CALL(glEndConditionalRender) }
void glEndConditionalRenderNV(void) { CALL(glEndConditionalRenderNV) }
void glEndList(void) { CALL(glEndList) }
void glEndQuery(GLenum target) { CALL(glEndQuery, target) }
void glEndQueryARB(GLenum target) { CALL(glEndQueryARB, target) }
void glEndQueryIndexed(GLenum target, GLuint index) { CALL(glEndQueryIndexed, target, index) }
void glEndTransformFeedback(void) { CALL(glEndTransformFeedback) }
void glEndTransformFeedbackEXT(void) { CALL(glEndTransformFeedbackEXT) }
void glEvalCoord1d(GLdouble u) { CALL(glEvalCoord1d, u) }
void glEvalCoord1dv(const GLdouble *u) { CALL(glEvalCoord1dv, u) }
void glEvalCoord1f(GLfloat u) { CALL(glEvalCoord1f, u) }
void glEvalCoord1fv(const GLfloat *u) { CALL(glEvalCoord1fv, u) }
void glEvalCoord2d(GLdouble u, GLdouble v) { CALL(glEvalCoord2d, u, v) }
void glEvalCoord2dv(const GLdouble *u) { CALL(glEvalCoord2dv, u) }
void glEvalCoord2f(GLfloat u, GLfloat v) { CALL(glEvalCoord2f, u, v) }
void glEvalCoord2fv(const GLfloat *u) { CALL(glEvalCoord2fv, u) }
void glEvalMesh1(GLenum mode, GLint i1, GLint i2) { CALL(glEvalMesh1, mode, i1, i2) }
void glEvalMesh2(GLenum mode, GLint i1, GLint i2, GLint j1, GLint j2) { CALL(glEvalMesh2, mode, i1, i2, j1, j2) }
void glEvalPoint1(GLint i) { CALL(glEvalPoint1, i) }
void glEvalPoint2(GLint i, GLint j) { CALL(glEvalPoint2, i, j) }
void glFeedbackBuffer(GLsizei size, GLenum type, GLfloat *buffer) { CALL(glFeedbackBuffer, size, type, buffer) }
GLsync glFenceSync(GLenum condition, GLbitfield flags) { RESULT(GLsync, glFenceSync, condition, flags) }
void glFlushMappedBufferRange(GLenum target, GLintptr offset, GLsizeiptr length) { CALL(glFlushMappedBufferRange, target, offset, length) }
void glFlushMappedBufferRangeAPPLE(GLenum target, GLintptr offset, GLsizeiptr size) { CALL(glFlushMappedBufferRangeAPPLE, target, offset, size) }
void glFogCoordd(GLdouble coord) { CALL(glFogCoordd, coord) }
void glFogCoorddEXT(GLdouble coord) { CALL(glFogCoorddEXT, coord) }
void glFogCoorddv(const GLdouble *coord) { CALL(glFogCoorddv, coord) }
void glFogCoorddvEXT(const GLdouble *coord) { CALL(glFogCoorddvEXT, coord) }
void glFogCoordf(GLfloat coord) { CALL(glFogCoordf, coord) }
void glFogCoordfEXT(GLfloat coord) { CALL(glFogCoordfEXT, coord) }
void glFogCoordfv(const GLfloat *coord) { CALL(glFogCoordfv, coord) }
void glFogCoordfvEXT(const GLfloat *coord) { CALL(glFogCoordfvEXT, coord) }
void glFogCoordPointer(GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glFogCoordPointer, type, stride, pointer) }
void glFogCoordPointerEXT(GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glFogCoordPointerEXT, type, stride, pointer) }
void glFogf(GLenum pname, GLfloat param) { CALL(glFogf, pname, param) }
void glFogfv(GLenum pname, const GLfloat *params) { CALL(glFogfv, pname, params) }
void glFogi(GLenum pname, GLint param) { CALL(glFogi, pname, param) }
void glFogiv(GLenum pname, const GLint *params) { CALL(glFogiv, pname, params) }
void glFramebufferRenderbuffer(GLenum target, GLenum attachment, GLenum renderbuffertarget, GLuint renderbuffer) { CALL(glFramebufferRenderbuffer, target, attachment, renderbuffertarget, renderbuffer) }
void glFramebufferRenderbufferEXT(GLenum target, GLenum attachment, GLenum renderbuffertarget, GLuint renderbuffer) { CALL(glFramebufferRenderbufferEXT, target, attachment, renderbuffertarget, renderbuffer) }
void glFramebufferTexture(GLenum target, GLenum attachment, GLuint texture, GLint level) { CALL(glFramebufferTexture, target, attachment, texture, level) }
void glFramebufferTexture1D(GLenum target, GLenum attachment, GLenum textarget, GLuint texture, GLint level) { CALL(glFramebufferTexture1D, target, attachment, textarget, texture, level) }
void glFramebufferTexture1DEXT(GLenum target, GLenum attachment, GLenum textarget, GLuint texture, GLint level) { CALL(glFramebufferTexture1DEXT, target, attachment, textarget, texture, level) }
void glFramebufferTexture3D(GLenum target, GLenum attachment, GLenum textarget, GLuint texture, GLint level, GLint zoffset) { CALL(glFramebufferTexture3D, target, attachment, textarget, texture, level, zoffset) }
void glFramebufferTexture3DEXT(GLenum target, GLenum attachment, GLenum textarget, GLuint texture, GLint level, GLint zoffset) { CALL(glFramebufferTexture3DEXT, target, attachment, textarget, texture, level, zoffset) }
void glFramebufferTextureEXT(GLenum target, GLenum attachment, GLuint texture, GLint level) { CALL(glFramebufferTextureEXT, target, attachment, texture, level) }
void glFramebufferTextureFaceEXT(GLenum target, GLenum attachment, GLuint texture, GLint level, GLenum face) { CALL(glFramebufferTextureFaceEXT, target, attachment, texture, level, face) }
void glFramebufferTextureLayer(GLenum target, GLenum attachment, GLuint texture, GLint level, GLint layer) { CALL(glFramebufferTextureLayer, target, attachment, texture, level, layer) }
void glFramebufferTextureLayerEXT(GLenum target, GLenum attachment, GLuint texture, GLint level, GLint layer) { CALL(glFramebufferTextureLayerEXT, target, attachment, texture, level, layer) }
void glFrontFace(GLenum mode) { CALL(glFrontFace, mode) }
void glFrustum(GLdouble left, GLdouble right, GLdouble bottom, GLdouble top, GLdouble zNear, GLdouble zFar) { CALL(glFrustum, left, right, bottom, top, zNear, zFar) }
void glGenBuffers(GLsizei n, GLuint *buffers) { CALL(glGenBuffers, n, buffers) }
void glGenBuffersARB(GLsizei n, GLuint *buffers) { CALL(glGenBuffersARB, n, buffers) }
void glGenerateMipmap(GLenum target) { CALL(glGenerateMipmap, target) }
void glGenerateMipmapEXT(GLenum target) { CALL(glGenerateMipmapEXT, target) }
void glGenFramebuffers(GLsizei n, GLuint *framebuffers) { CALL(glGenFramebuffers, n, framebuffers) }
void glGenFramebuffersEXT(GLsizei n, GLuint *framebuffers) { CALL(glGenFramebuffersEXT, n, framebuffers) }
GLuint glGenLists(GLsizei range) { RESULT(GLuint, glGenLists, range) }
void glGenProgramPipelines(GLsizei n, GLuint *pipelines) { CALL(glGenProgramPipelines, n, pipelines) }
void glGenProgramsARB(GLsizei n, GLuint *programs) { CALL(glGenProgramsARB, n, programs) }
void glGenQueries(GLsizei n, GLuint *ids) { CALL(glGenQueries, n, ids) }
void glGenQueriesARB(GLsizei n, GLuint *ids) { CALL(glGenQueriesARB, n, ids) }
void glGenRenderbuffers(GLsizei n, GLuint *renderbuffers) { CALL(glGenRenderbuffers, n, renderbuffers) }
void glGenRenderbuffersEXT(GLsizei n, GLuint *renderbuffers) { CALL(glGenRenderbuffersEXT, n, renderbuffers) }
void glGenSamplers(GLsizei count, GLuint *samplers) { CALL(glGenSamplers, count, samplers) }
void glGenTextures(GLsizei n, GLuint *textures) { CALL(glGenTextures, n, textures) }
void glGenTransformFeedbacks(GLsizei n, GLuint *ids) { CALL(glGenTransformFeedbacks, n, ids) }
void glGenVertexArrays(GLsizei n, GLuint *arrays) { CALL(glGenVertexArrays, n, arrays) }
void glGenVertexArraysAPPLE(GLsizei n, GLuint *ids) { CALL(glGenVertexArraysAPPLE, n, ids) }
void glGetActiveAttrib(GLuint program, GLuint index, GLsizei bufSize, GLsizei *length, GLint *size, GLenum *type, GLchar *name) { CALL(glGetActiveAttrib, program, index, bufSize, length, size, type, name) }
void glGetActiveAttribARB(GLhandleARB programObj, GLuint index, GLsizei maxLength, GLsizei *length, GLint *size, GLenum *type, GLcharARB *name) { CALL_AS(void (*)(GLuint, GLuint, GLsizei, GLsizei *, GLint *, GLenum *, GLcharARB *), glGetActiveAttribARB, NUMBER(programObj), index, maxLength, length, size, type, name) }
void glGetActiveSubroutineName(GLuint program, GLenum shadertype, GLuint index, GLsizei bufsize, GLsizei *length, GLchar *name) { CALL(glGetActiveSubroutineName, program, shadertype, index, bufsize, length, name) }
void glGetActiveSubroutineUniformiv(GLuint program, GLenum shadertype, GLuint index, GLenum pname, GLint *values) { CALL(glGetActiveSubroutineUniformiv, program, shadertype, index, pname, values) }
void glGetActiveSubroutineUniformName(GLuint program, GLenum shadertype, GLuint index, GLsizei bufsize, GLsizei *length, GLchar *name) { CALL(glGetActiveSubroutineUniformName, program, shadertype, index, bufsize, length, name) }
void glGetActiveUniform(GLuint program, GLuint index, GLsizei bufSize, GLsizei *length, GLint *size, GLenum *type, GLchar *name) { CALL(glGetActiveUniform, program, index, bufSize, length, size, type, name) }
void glGetActiveUniformARB(GLhandleARB programObj, GLuint index, GLsizei maxLength, GLsizei *length, GLint *size, GLenum *type, GLcharARB *name) { CALL_AS(void (*)(GLuint, GLuint, GLsizei, GLsizei *, GLint *, GLenum *, GLcharARB *), glGetActiveUniformARB, NUMBER(programObj), index, maxLength, length, size, type, name) }
void glGetActiveUniformBlockiv(GLuint program, GLuint uniformBlockIndex, GLenum pname, GLint *params) { CALL(glGetActiveUniformBlockiv, program, uniformBlockIndex, pname, params) }
void glGetActiveUniformBlockName(GLuint program, GLuint uniformBlockIndex, GLsizei bufSize, GLsizei *length, GLchar *uniformBlockName) { CALL(glGetActiveUniformBlockName, program, uniformBlockIndex, bufSize, length, uniformBlockName) }
void glGetActiveUniformName(GLuint program, GLuint uniformIndex, GLsizei bufSize, GLsizei *length, GLchar *uniformName) { CALL(glGetActiveUniformName, program, uniformIndex, bufSize, length, uniformName) }
void glGetActiveUniformsiv(GLuint program, GLsizei uniformCount, const GLuint *uniformIndices, GLenum pname, GLint *params) { CALL(glGetActiveUniformsiv, program, uniformCount, uniformIndices, pname, params) }
void glGetAttachedShaders(GLuint program, GLsizei maxCount, GLsizei *count, GLuint *shaders) { CALL(glGetAttachedShaders, program, maxCount, count, shaders) }
GLint glGetAttribLocation(GLuint program, const GLchar *name) { RESULT(GLint, glGetAttribLocation, program, name) }
GLint glGetAttribLocationARB(GLhandleARB programObj, const GLcharARB *name) { RESULT_AS(GLint, GLint (*)(GLuint, const GLcharARB *), glGetAttribLocationARB, NUMBER(programObj), name) }
void glGetBooleani_v(GLenum target, GLuint index, GLboolean *data) { CALL(glGetBooleani_v, target, index, data) }
void glGetBooleanIndexedvEXT(GLenum param, GLuint index, GLboolean *values) { CALL(glGetBooleanIndexedvEXT, param, index, values) }
void glGetBooleanv(GLenum pname, GLboolean *params) { CALL(glGetBooleanv, pname, params) }
void glGetBufferParameteri64v(GLenum target, GLenum pname, GLint64 *params) { CALL(glGetBufferParameteri64v, target, pname, params) }
void glGetBufferParameteriv(GLenum target, GLenum pname, GLint *params) { CALL(glGetBufferParameteriv, target, pname, params) }
void glGetBufferParameterivARB(GLenum target, GLenum pname, GLint *params) { CALL(glGetBufferParameterivARB, target, pname, params) }
void glGetBufferPointerv(GLenum target, GLenum pname, GLvoid **params) { CALL(glGetBufferPointerv, target, pname, params) }
void glGetBufferPointervARB(GLenum target, GLenum pname, GLvoid **params) { CALL(glGetBufferPointervARB, target, pname, params) }
void glGetBufferSubData(GLenum target, GLintptr offset, GLsizeiptr size, GLvoid *data) { CALL(glGetBufferSubData, target, offset, size, data) }
void glGetBufferSubDataARB(GLenum target, GLintptrARB offset, GLsizeiptrARB size, GLvoid *data) { CALL(glGetBufferSubDataARB, target, offset, size, data) }
void glGetClipPlane(GLenum plane, GLdouble *equation) { CALL(glGetClipPlane, plane, equation) }
void glGetColorTable(GLenum target, GLenum format, GLenum type, GLvoid *table) { CALL(glGetColorTable, target, format, type, table) }
void glGetColorTableParameterfv(GLenum target, GLenum pname, GLfloat *params) { CALL(glGetColorTableParameterfv, target, pname, params) }
void glGetColorTableParameteriv(GLenum target, GLenum pname, GLint *params) { CALL(glGetColorTableParameteriv, target, pname, params) }
void glGetCompressedTexImage(GLenum target, GLint lod, GLvoid *img) { CALL(glGetCompressedTexImage, target, lod, img) }
void glGetCompressedTexImageARB(GLenum target, GLint level, GLvoid *data) { CALL(glGetCompressedTexImageARB, target, level, data) }
void glGetConvolutionFilter(GLenum target, GLenum format, GLenum type, GLvoid *image) { CALL(glGetConvolutionFilter, target, format, type, image) }
void glGetConvolutionParameterfv(GLenum target, GLenum pname, GLfloat *params) { CALL(glGetConvolutionParameterfv, target, pname, params) }
void glGetConvolutionParameteriv(GLenum target, GLenum pname, GLint *params) { CALL(glGetConvolutionParameteriv, target, pname, params) }
void glGetDoublei_v(GLenum target, GLuint index, GLdouble *data) { CALL(glGetDoublei_v, target, index, data) }
GLenum glGetError(void) { RESULT(GLenum, glGetError) }
void glGetFloati_v(GLenum target, GLuint index, GLfloat *data) { CALL(glGetFloati_v, target, index, data) }
GLint glGetFragDataIndex(GLuint program, const GLchar *name) { RESULT(GLint, glGetFragDataIndex, program, name) }
GLint glGetFragDataLocation(GLuint program, const GLchar *name) { RESULT(GLint, glGetFragDataLocation, program, name) }
GLint glGetFragDataLocationEXT(GLuint program, const GLchar *name) { RESULT(GLint, glGetFragDataLocationEXT, program, name) }
void glGetFramebufferAttachmentParameteriv(GLenum target, GLenum attachment, GLenum pname, GLint *params) { CALL(glGetFramebufferAttachmentParameteriv, target, attachment, pname, params) }
void glGetFramebufferAttachmentParameterivEXT(GLenum target, GLenum attachment, GLenum pname, GLint *params) { CALL(glGetFramebufferAttachmentParameterivEXT, target, attachment, pname, params) }
GLhandleARB glGetHandleARB(GLenum pname) { static void *function; GLuint result = 0; if (GLEnter(&function, "glGetHandleARB")) { result = ((GLuint (*)(GLenum))function)(pname); GLLeave(); } return (GLhandleARB)(uintptr_t)result; }
void glGetHistogram(GLenum target, GLboolean reset, GLenum format, GLenum type, GLvoid *values) { CALL(glGetHistogram, target, reset, format, type, values) }
void glGetHistogramParameterfv(GLenum target, GLenum pname, GLfloat *params) { CALL(glGetHistogramParameterfv, target, pname, params) }
void glGetHistogramParameteriv(GLenum target, GLenum pname, GLint *params) { CALL(glGetHistogramParameteriv, target, pname, params) }
void glGetInfoLogARB(GLhandleARB obj, GLsizei maxLength, GLsizei *length, GLcharARB *infoLog) { CALL_AS(void (*)(GLuint, GLsizei, GLsizei *, GLcharARB *), glGetInfoLogARB, NUMBER(obj), maxLength, length, infoLog) }
void glGetInteger64i_v(GLenum target, GLuint index, GLint64 *data) { CALL(glGetInteger64i_v, target, index, data) }
void glGetInteger64v(GLenum pname, GLint64 *params) { CALL(glGetInteger64v, pname, params) }
void glGetIntegeri_v(GLenum target, GLuint index, GLint *data) { CALL(glGetIntegeri_v, target, index, data) }
void glGetIntegerIndexedvEXT(GLenum param, GLuint index, GLint *values) { CALL(glGetIntegerIndexedvEXT, param, index, values) }
void glGetInternalformativ(GLenum target, GLenum internalformat, GLenum pname, GLsizei bufSize, GLint *params) { CALL(glGetInternalformativ, target, internalformat, pname, bufSize, params) }
void glGetLightfv(GLenum light, GLenum pname, GLfloat *params) { CALL(glGetLightfv, light, pname, params) }
void glGetLightiv(GLenum light, GLenum pname, GLint *params) { CALL(glGetLightiv, light, pname, params) }
void glGetMapdv(GLenum target, GLenum query, GLdouble *v) { CALL(glGetMapdv, target, query, v) }
void glGetMapfv(GLenum target, GLenum query, GLfloat *v) { CALL(glGetMapfv, target, query, v) }
void glGetMapiv(GLenum target, GLenum query, GLint *v) { CALL(glGetMapiv, target, query, v) }
void glGetMaterialfv(GLenum face, GLenum pname, GLfloat *params) { CALL(glGetMaterialfv, face, pname, params) }
void glGetMaterialiv(GLenum face, GLenum pname, GLint *params) { CALL(glGetMaterialiv, face, pname, params) }
void glGetMinmax(GLenum target, GLboolean reset, GLenum format, GLenum type, GLvoid *values) { CALL(glGetMinmax, target, reset, format, type, values) }
void glGetMinmaxParameterfv(GLenum target, GLenum pname, GLfloat *params) { CALL(glGetMinmaxParameterfv, target, pname, params) }
void glGetMinmaxParameteriv(GLenum target, GLenum pname, GLint *params) { CALL(glGetMinmaxParameteriv, target, pname, params) }
void glGetMultisamplefv(GLenum pname, GLuint index, GLfloat *val) { CALL(glGetMultisamplefv, pname, index, val) }
void glGetNamedStringARB(GLint namelen, const GLchar *name, GLsizei bufSize, GLint *stringlen, GLchar *string) { CALL(glGetNamedStringARB, namelen, name, bufSize, stringlen, string) }
void glGetNamedStringivARB(GLint namelen, const GLchar *name, GLenum pname, GLint *params) { CALL(glGetNamedStringivARB, namelen, name, pname, params) }
void glGetObjectLabelEXT(GLenum type, GLuint object, GLsizei bufSize, GLsizei *length, GLchar *label) { CALL(glGetObjectLabelEXT, type, object, bufSize, length, label) }
void glGetObjectParameterfvARB(GLhandleARB obj, GLenum pname, GLfloat *params) { CALL_AS(void (*)(GLuint, GLenum, GLfloat *), glGetObjectParameterfvARB, NUMBER(obj), pname, params) }
void glGetObjectParameterivARB(GLhandleARB obj, GLenum pname, GLint *params) { CALL_AS(void (*)(GLuint, GLenum, GLint *), glGetObjectParameterivARB, NUMBER(obj), pname, params) }
void glGetPixelMapfv(GLenum map, GLfloat *values) { CALL(glGetPixelMapfv, map, values) }
void glGetPixelMapuiv(GLenum map, GLuint *values) { CALL(glGetPixelMapuiv, map, values) }
void glGetPixelMapusv(GLenum map, GLushort *values) { CALL(glGetPixelMapusv, map, values) }
void glGetPointerv(GLenum pname, GLvoid **params) { CALL(glGetPointerv, pname, params) }
void glGetPolygonStipple(GLubyte *mask) { CALL(glGetPolygonStipple, mask) }
void glGetProgramBinary(GLuint program, GLsizei bufSize, GLsizei *length, GLenum *binaryFormat, GLvoid *binary) { CALL(glGetProgramBinary, program, bufSize, length, binaryFormat, binary) }
void glGetProgramEnvParameterdvARB(GLenum target, GLuint index, GLdouble *params) { CALL(glGetProgramEnvParameterdvARB, target, index, params) }
void glGetProgramEnvParameterfvARB(GLenum target, GLuint index, GLfloat *params) { CALL(glGetProgramEnvParameterfvARB, target, index, params) }
void glGetProgramInfoLog(GLuint program, GLsizei bufSize, GLsizei *length, GLchar *infoLog) { CALL(glGetProgramInfoLog, program, bufSize, length, infoLog) }
void glGetProgramiv(GLuint program, GLenum pname, GLint *params) { CALL(glGetProgramiv, program, pname, params) }
void glGetProgramivARB(GLenum target, GLenum pname, GLint *params) { CALL(glGetProgramivARB, target, pname, params) }
void glGetProgramLocalParameterdvARB(GLenum target, GLuint index, GLdouble *params) { CALL(glGetProgramLocalParameterdvARB, target, index, params) }
void glGetProgramLocalParameterfvARB(GLenum target, GLuint index, GLfloat *params) { CALL(glGetProgramLocalParameterfvARB, target, index, params) }
void glGetProgramPipelineInfoLog(GLuint pipeline, GLsizei bufSize, GLsizei *length, GLchar *infoLog) { CALL(glGetProgramPipelineInfoLog, pipeline, bufSize, length, infoLog) }
void glGetProgramPipelineiv(GLuint pipeline, GLenum pname, GLint *params) { CALL(glGetProgramPipelineiv, pipeline, pname, params) }
void glGetProgramStageiv(GLuint program, GLenum shadertype, GLenum pname, GLint *values) { CALL(glGetProgramStageiv, program, shadertype, pname, values) }
void glGetProgramStringARB(GLenum target, GLenum pname, GLvoid *string) { CALL(glGetProgramStringARB, target, pname, string) }
void glGetQueryIndexediv(GLenum target, GLuint index, GLenum pname, GLint *params) { CALL(glGetQueryIndexediv, target, index, pname, params) }
void glGetQueryiv(GLenum target, GLenum pname, GLint *params) { CALL(glGetQueryiv, target, pname, params) }
void glGetQueryivARB(GLenum target, GLenum pname, GLint *params) { CALL(glGetQueryivARB, target, pname, params) }
void glGetQueryObjecti64v(GLuint id, GLenum pname, GLint64 *params) { CALL(glGetQueryObjecti64v, id, pname, params) }
void glGetQueryObjecti64vEXT(GLuint id, GLenum pname, GLint64EXT *params) { CALL(glGetQueryObjecti64vEXT, id, pname, params) }
void glGetQueryObjectiv(GLuint id, GLenum pname, GLint *params) { CALL(glGetQueryObjectiv, id, pname, params) }
void glGetQueryObjectivARB(GLuint id, GLenum pname, GLint *params) { CALL(glGetQueryObjectivARB, id, pname, params) }
void glGetQueryObjectui64v(GLuint id, GLenum pname, GLuint64 *params) { CALL(glGetQueryObjectui64v, id, pname, params) }
void glGetQueryObjectui64vEXT(GLuint id, GLenum pname, GLuint64EXT *params) { CALL(glGetQueryObjectui64vEXT, id, pname, params) }
void glGetQueryObjectuiv(GLuint id, GLenum pname, GLuint *params) { CALL(glGetQueryObjectuiv, id, pname, params) }
void glGetQueryObjectuivARB(GLuint id, GLenum pname, GLuint *params) { CALL(glGetQueryObjectuivARB, id, pname, params) }
void glGetRenderbufferParameteriv(GLenum target, GLenum pname, GLint *params) { CALL(glGetRenderbufferParameteriv, target, pname, params) }
void glGetRenderbufferParameterivEXT(GLenum target, GLenum pname, GLint *params) { CALL(glGetRenderbufferParameterivEXT, target, pname, params) }
void glGetSamplerParameterfv(GLuint sampler, GLenum pname, GLfloat *params) { CALL(glGetSamplerParameterfv, sampler, pname, params) }
void glGetSamplerParameterIiv(GLuint sampler, GLenum pname, GLint *params) { CALL(glGetSamplerParameterIiv, sampler, pname, params) }
void glGetSamplerParameterIuiv(GLuint sampler, GLenum pname, GLuint *params) { CALL(glGetSamplerParameterIuiv, sampler, pname, params) }
void glGetSamplerParameteriv(GLuint sampler, GLenum pname, GLint *params) { CALL(glGetSamplerParameteriv, sampler, pname, params) }
void glGetSeparableFilter(GLenum target, GLenum format, GLenum type, GLvoid *row, GLvoid *column, GLvoid *span) { CALL(glGetSeparableFilter, target, format, type, row, column, span) }
void glGetShaderInfoLog(GLuint shader, GLsizei bufSize, GLsizei *length, GLchar *infoLog) { CALL(glGetShaderInfoLog, shader, bufSize, length, infoLog) }
void glGetShaderiv(GLuint shader, GLenum pname, GLint *params) { CALL(glGetShaderiv, shader, pname, params) }
void glGetShaderPrecisionFormat(GLenum shadertype, GLenum precisiontype, GLint *range, GLint *precision) { CALL(glGetShaderPrecisionFormat, shadertype, precisiontype, range, precision) }
void glGetShaderSource(GLuint shader, GLsizei bufSize, GLsizei *length, GLchar *source) { CALL(glGetShaderSource, shader, bufSize, length, source) }
void glGetShaderSourceARB(GLhandleARB obj, GLsizei maxLength, GLsizei *length, GLcharARB *source) { CALL_AS(void (*)(GLuint, GLsizei, GLsizei *, GLcharARB *), glGetShaderSourceARB, NUMBER(obj), maxLength, length, source) }
const GLubyte *glGetStringi(GLenum name, GLuint index) { RESULT(const GLubyte *, glGetStringi, name, index) }
GLuint glGetSubroutineIndex(GLuint program, GLenum shadertype, const GLchar *name) { RESULT(GLuint, glGetSubroutineIndex, program, shadertype, name) }
GLint glGetSubroutineUniformLocation(GLuint program, GLenum shadertype, const GLchar *name) { RESULT(GLint, glGetSubroutineUniformLocation, program, shadertype, name) }
void glGetSynciv(GLsync sync, GLenum pname, GLsizei bufSize, GLsizei *length, GLint *values) { CALL(glGetSynciv, sync, pname, bufSize, length, values) }
void glGetTexEnvfv(GLenum target, GLenum pname, GLfloat *params) { CALL(glGetTexEnvfv, target, pname, params) }
void glGetTexEnviv(GLenum target, GLenum pname, GLint *params) { CALL(glGetTexEnviv, target, pname, params) }
void glGetTexGendv(GLenum coord, GLenum pname, GLdouble *params) { CALL(glGetTexGendv, coord, pname, params) }
void glGetTexGenfv(GLenum coord, GLenum pname, GLfloat *params) { CALL(glGetTexGenfv, coord, pname, params) }
void glGetTexGeniv(GLenum coord, GLenum pname, GLint *params) { CALL(glGetTexGeniv, coord, pname, params) }
void glGetTexImage(GLenum target, GLint level, GLenum format, GLenum type, GLvoid *pixels) { CALL(glGetTexImage, target, level, format, type, pixels) }
void glGetTexLevelParameterfv(GLenum target, GLint level, GLenum pname, GLfloat *params) { CALL(glGetTexLevelParameterfv, target, level, pname, params) }
void glGetTexLevelParameteriv(GLenum target, GLint level, GLenum pname, GLint *params) { CALL(glGetTexLevelParameteriv, target, level, pname, params) }
void glGetTexParameterfv(GLenum target, GLenum pname, GLfloat *params) { CALL(glGetTexParameterfv, target, pname, params) }
void glGetTexParameterIiv(GLenum target, GLenum pname, GLint *params) { CALL(glGetTexParameterIiv, target, pname, params) }
void glGetTexParameterIivEXT(GLenum target, GLenum pname, GLint *params) { CALL(glGetTexParameterIivEXT, target, pname, params) }
void glGetTexParameterIuiv(GLenum target, GLenum pname, GLuint *params) { CALL(glGetTexParameterIuiv, target, pname, params) }
void glGetTexParameterIuivEXT(GLenum target, GLenum pname, GLuint *params) { CALL(glGetTexParameterIuivEXT, target, pname, params) }
void glGetTexParameteriv(GLenum target, GLenum pname, GLint *params) { CALL(glGetTexParameteriv, target, pname, params) }
void glGetTexParameterPointervAPPLE(GLenum target, GLenum pname, GLvoid **params) { CALL(glGetTexParameterPointervAPPLE, target, pname, params) }
void glGetTransformFeedbackVarying(GLuint program, GLuint index, GLsizei bufSize, GLsizei *length, GLsizei *size, GLenum *type, GLchar *name) { CALL(glGetTransformFeedbackVarying, program, index, bufSize, length, size, type, name) }
void glGetTransformFeedbackVaryingEXT(GLuint program, GLuint index, GLsizei bufSize, GLsizei *length, GLsizei *size, GLenum *type, GLchar *name) { CALL(glGetTransformFeedbackVaryingEXT, program, index, bufSize, length, size, type, name) }
GLuint glGetUniformBlockIndex(GLuint program, const GLchar *uniformBlockName) { RESULT(GLuint, glGetUniformBlockIndex, program, uniformBlockName) }
GLint glGetUniformBufferSizeEXT(GLuint program, GLint location) { RESULT(GLint, glGetUniformBufferSizeEXT, program, location) }
void glGetUniformdv(GLuint program, GLint location, GLdouble *params) { CALL(glGetUniformdv, program, location, params) }
void glGetUniformfv(GLuint program, GLint location, GLfloat *params) { CALL(glGetUniformfv, program, location, params) }
void glGetUniformfvARB(GLhandleARB programObj, GLint location, GLfloat *params) { CALL_AS(void (*)(GLuint, GLint, GLfloat *), glGetUniformfvARB, NUMBER(programObj), location, params) }
void glGetUniformIndices(GLuint program, GLsizei uniformCount, const GLchar *const *uniformNames, GLuint *uniformIndices) { CALL(glGetUniformIndices, program, uniformCount, uniformNames, uniformIndices) }
void glGetUniformiv(GLuint program, GLint location, GLint *params) { CALL(glGetUniformiv, program, location, params) }
void glGetUniformivARB(GLhandleARB programObj, GLint location, GLint *params) { CALL_AS(void (*)(GLuint, GLint, GLint *), glGetUniformivARB, NUMBER(programObj), location, params) }
GLint glGetUniformLocation(GLuint program, const GLchar *name) { RESULT(GLint, glGetUniformLocation, program, name) }
GLint glGetUniformLocationARB(GLhandleARB programObj, const GLcharARB *name) { RESULT_AS(GLint, GLint (*)(GLuint, const GLcharARB *), glGetUniformLocationARB, NUMBER(programObj), name) }
GLintptr glGetUniformOffsetEXT(GLuint program, GLint location) { RESULT(GLintptr, glGetUniformOffsetEXT, program, location) }
void glGetUniformSubroutineuiv(GLenum shadertype, GLint location, GLuint *params) { CALL(glGetUniformSubroutineuiv, shadertype, location, params) }
void glGetUniformuiv(GLuint program, GLint location, GLuint *params) { CALL(glGetUniformuiv, program, location, params) }
void glGetUniformuivEXT(GLuint program, GLint location, GLuint *params) { CALL(glGetUniformuivEXT, program, location, params) }
void glGetVertexAttribdv(GLuint index, GLenum pname, GLdouble *params) { CALL(glGetVertexAttribdv, index, pname, params) }
void glGetVertexAttribdvARB(GLuint index, GLenum pname, GLdouble *params) { CALL(glGetVertexAttribdvARB, index, pname, params) }
void glGetVertexAttribfv(GLuint index, GLenum pname, GLfloat *params) { CALL(glGetVertexAttribfv, index, pname, params) }
void glGetVertexAttribfvARB(GLuint index, GLenum pname, GLfloat *params) { CALL(glGetVertexAttribfvARB, index, pname, params) }
void glGetVertexAttribIiv(GLuint index, GLenum pname, GLint *params) { CALL(glGetVertexAttribIiv, index, pname, params) }
void glGetVertexAttribIivEXT(GLuint index, GLenum pname, GLint *params) { CALL(glGetVertexAttribIivEXT, index, pname, params) }
void glGetVertexAttribIuiv(GLuint index, GLenum pname, GLuint *params) { CALL(glGetVertexAttribIuiv, index, pname, params) }
void glGetVertexAttribIuivEXT(GLuint index, GLenum pname, GLuint *params) { CALL(glGetVertexAttribIuivEXT, index, pname, params) }
void glGetVertexAttribiv(GLuint index, GLenum pname, GLint *params) { CALL(glGetVertexAttribiv, index, pname, params) }
void glGetVertexAttribivARB(GLuint index, GLenum pname, GLint *params) { CALL(glGetVertexAttribivARB, index, pname, params) }
void glGetVertexAttribLdv(GLuint index, GLenum pname, GLdouble *params) { CALL(glGetVertexAttribLdv, index, pname, params) }
void glGetVertexAttribPointerv(GLuint index, GLenum pname, GLvoid **pointer) { CALL(glGetVertexAttribPointerv, index, pname, pointer) }
void glGetVertexAttribPointervARB(GLuint index, GLenum pname, GLvoid **pointer) { CALL(glGetVertexAttribPointervARB, index, pname, pointer) }
void glHint(GLenum target, GLenum mode) { CALL(glHint, target, mode) }
void glHistogram(GLenum target, GLsizei width, GLenum internalformat, GLboolean sink) { CALL(glHistogram, target, width, internalformat, sink) }
void glIndexd(GLdouble c) { CALL(glIndexd, c) }
void glIndexdv(const GLdouble *c) { CALL(glIndexdv, c) }
void glIndexf(GLfloat c) { CALL(glIndexf, c) }
void glIndexfv(const GLfloat *c) { CALL(glIndexfv, c) }
void glIndexi(GLint c) { CALL(glIndexi, c) }
void glIndexiv(const GLint *c) { CALL(glIndexiv, c) }
void glIndexMask(GLuint mask) { CALL(glIndexMask, mask) }
void glIndexPointer(GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glIndexPointer, type, stride, pointer) }
void glIndexs(GLshort c) { CALL(glIndexs, c) }
void glIndexsv(const GLshort *c) { CALL(glIndexsv, c) }
void glIndexub(GLubyte c) { CALL(glIndexub, c) }
void glIndexubv(const GLubyte *c) { CALL(glIndexubv, c) }
void glInitNames(void) { CALL(glInitNames) }
void glInsertEventMarkerEXT(GLsizei length, const char *marker) { CALL(glInsertEventMarkerEXT, length, marker) }
void glInterleavedArrays(GLenum format, GLsizei stride, const GLvoid *pointer) { CALL(glInterleavedArrays, format, stride, pointer) }
GLboolean glIsBuffer(GLuint buffer) { RESULT(GLboolean, glIsBuffer, buffer) }
GLboolean glIsBufferARB(GLuint buffer) { RESULT(GLboolean, glIsBufferARB, buffer) }
GLboolean glIsEnabled(GLenum cap) { RESULT(GLboolean, glIsEnabled, cap) }
GLboolean glIsEnabledi(GLenum target, GLuint index) { RESULT(GLboolean, glIsEnabledi, target, index) }
GLboolean glIsEnabledIndexedEXT(GLenum target, GLuint index) { RESULT(GLboolean, glIsEnabledIndexedEXT, target, index) }
GLboolean glIsFramebuffer(GLuint framebuffer) { RESULT(GLboolean, glIsFramebuffer, framebuffer) }
GLboolean glIsFramebufferEXT(GLuint framebuffer) { RESULT(GLboolean, glIsFramebufferEXT, framebuffer) }
GLboolean glIsList(GLuint list) { RESULT(GLboolean, glIsList, list) }
GLboolean glIsNamedStringARB(GLint namelen, const GLchar *name) { RESULT(GLboolean, glIsNamedStringARB, namelen, name) }
GLboolean glIsProgram(GLuint program) { RESULT(GLboolean, glIsProgram, program) }
GLboolean glIsProgramARB(GLuint program) { RESULT(GLboolean, glIsProgramARB, program) }
GLboolean glIsProgramPipeline(GLuint pipeline) { RESULT(GLboolean, glIsProgramPipeline, pipeline) }
GLboolean glIsQuery(GLuint id) { RESULT(GLboolean, glIsQuery, id) }
GLboolean glIsQueryARB(GLuint id) { RESULT(GLboolean, glIsQueryARB, id) }
GLboolean glIsRenderbuffer(GLuint renderbuffer) { RESULT(GLboolean, glIsRenderbuffer, renderbuffer) }
GLboolean glIsRenderbufferEXT(GLuint renderbuffer) { RESULT(GLboolean, glIsRenderbufferEXT, renderbuffer) }
GLboolean glIsSampler(GLuint sampler) { RESULT(GLboolean, glIsSampler, sampler) }
GLboolean glIsShader(GLuint shader) { RESULT(GLboolean, glIsShader, shader) }
GLboolean glIsSync(GLsync sync) { RESULT(GLboolean, glIsSync, sync) }
GLboolean glIsTexture(GLuint texture) { RESULT(GLboolean, glIsTexture, texture) }
GLboolean glIsTransformFeedback(GLuint id) { RESULT(GLboolean, glIsTransformFeedback, id) }
GLboolean glIsVertexArray(GLuint array) { RESULT(GLboolean, glIsVertexArray, array) }
GLboolean glIsVertexArrayAPPLE(GLuint id) { RESULT(GLboolean, glIsVertexArrayAPPLE, id) }
GLboolean glIsVertexAttribEnabledAPPLE(GLuint index, GLenum pname) { RESULT(GLboolean, glIsVertexAttribEnabledAPPLE, index, pname) }
void glLabelObjectEXT(GLenum type, GLuint object, GLsizei length, const GLchar *label) { CALL(glLabelObjectEXT, type, object, length, label) }
void glLightf(GLenum light, GLenum pname, GLfloat param) { CALL(glLightf, light, pname, param) }
void glLightfv(GLenum light, GLenum pname, const GLfloat *params) { CALL(glLightfv, light, pname, params) }
void glLighti(GLenum light, GLenum pname, GLint param) { CALL(glLighti, light, pname, param) }
void glLightiv(GLenum light, GLenum pname, const GLint *params) { CALL(glLightiv, light, pname, params) }
void glLightModelf(GLenum pname, GLfloat param) { CALL(glLightModelf, pname, param) }
void glLightModelfv(GLenum pname, const GLfloat *params) { CALL(glLightModelfv, pname, params) }
void glLightModeli(GLenum pname, GLint param) { CALL(glLightModeli, pname, param) }
void glLightModeliv(GLenum pname, const GLint *params) { CALL(glLightModeliv, pname, params) }
void glLineStipple(GLint factor, GLushort pattern) { CALL(glLineStipple, factor, pattern) }
void glLineWidth(GLfloat width) { CALL(glLineWidth, width) }
void glLinkProgram(GLuint program) { CALL(glLinkProgram, program) }
void glLinkProgramARB(GLhandleARB programObj) { CALL_AS(void (*)(GLuint), glLinkProgramARB, NUMBER(programObj)) }
void glListBase(GLuint base) { CALL(glListBase, base) }
void glLoadIdentity(void) { CALL(glLoadIdentity) }
void glLoadMatrixd(const GLdouble *m) { CALL(glLoadMatrixd, m) }
void glLoadMatrixf(const GLfloat *m) { CALL(glLoadMatrixf, m) }
void glLoadName(GLuint name) { CALL(glLoadName, name) }
void glLoadTransposeMatrixd(const GLdouble *m) { CALL(glLoadTransposeMatrixd, m) }
void glLoadTransposeMatrixdARB(const GLdouble *m) { CALL(glLoadTransposeMatrixdARB, m) }
void glLoadTransposeMatrixf(const GLfloat *m) { CALL(glLoadTransposeMatrixf, m) }
void glLoadTransposeMatrixfARB(const GLfloat *m) { CALL(glLoadTransposeMatrixfARB, m) }
void glLogicOp(GLenum opcode) { CALL(glLogicOp, opcode) }
void glMap1d(GLenum target, GLdouble u1, GLdouble u2, GLint stride, GLint order, const GLdouble *points) { CALL(glMap1d, target, u1, u2, stride, order, points) }
void glMap1f(GLenum target, GLfloat u1, GLfloat u2, GLint stride, GLint order, const GLfloat *points) { CALL(glMap1f, target, u1, u2, stride, order, points) }
void glMap2d(GLenum target, GLdouble u1, GLdouble u2, GLint ustride, GLint uorder, GLdouble v1, GLdouble v2, GLint vstride, GLint vorder, const GLdouble *points) { CALL(glMap2d, target, u1, u2, ustride, uorder, v1, v2, vstride, vorder, points) }
void glMap2f(GLenum target, GLfloat u1, GLfloat u2, GLint ustride, GLint uorder, GLfloat v1, GLfloat v2, GLint vstride, GLint vorder, const GLfloat *points) { CALL(glMap2f, target, u1, u2, ustride, uorder, v1, v2, vstride, vorder, points) }
GLvoid *glMapBuffer(GLenum target, GLenum access) { RESULT(GLvoid *, glMapBuffer, target, access) }
GLvoid *glMapBufferARB(GLenum target, GLenum access) { RESULT(GLvoid *, glMapBufferARB, target, access) }
GLvoid *glMapBufferRange(GLenum target, GLintptr offset, GLsizeiptr length, GLbitfield access) { RESULT(GLvoid *, glMapBufferRange, target, offset, length, access) }
void glMapGrid1d(GLint un, GLdouble u1, GLdouble u2) { CALL(glMapGrid1d, un, u1, u2) }
void glMapGrid1f(GLint un, GLfloat u1, GLfloat u2) { CALL(glMapGrid1f, un, u1, u2) }
void glMapGrid2d(GLint un, GLdouble u1, GLdouble u2, GLint vn, GLdouble v1, GLdouble v2) { CALL(glMapGrid2d, un, u1, u2, vn, v1, v2) }
void glMapGrid2f(GLint un, GLfloat u1, GLfloat u2, GLint vn, GLfloat v1, GLfloat v2) { CALL(glMapGrid2f, un, u1, u2, vn, v1, v2) }
void glMapVertexAttrib1dAPPLE(GLuint index, GLuint size, GLdouble u1, GLdouble u2, GLint stride, GLint order, const GLdouble *points) { CALL(glMapVertexAttrib1dAPPLE, index, size, u1, u2, stride, order, points) }
void glMapVertexAttrib1fAPPLE(GLuint index, GLuint size, GLfloat u1, GLfloat u2, GLint stride, GLint order, const GLfloat *points) { CALL(glMapVertexAttrib1fAPPLE, index, size, u1, u2, stride, order, points) }
void glMapVertexAttrib2dAPPLE(GLuint index, GLuint size, GLdouble u1, GLdouble u2, GLint ustride, GLint uorder, GLdouble v1, GLdouble v2, GLint vstride, GLint vorder, const GLdouble *points) { CALL(glMapVertexAttrib2dAPPLE, index, size, u1, u2, ustride, uorder, v1, v2, vstride, vorder, points) }
void glMapVertexAttrib2fAPPLE(GLuint index, GLuint size, GLfloat u1, GLfloat u2, GLint ustride, GLint uorder, GLfloat v1, GLfloat v2, GLint vstride, GLint vorder, const GLfloat *points) { CALL(glMapVertexAttrib2fAPPLE, index, size, u1, u2, ustride, uorder, v1, v2, vstride, vorder, points) }
void glMaterialf(GLenum face, GLenum pname, GLfloat param) { CALL(glMaterialf, face, pname, param) }
void glMaterialfv(GLenum face, GLenum pname, const GLfloat *params) { CALL(glMaterialfv, face, pname, params) }
void glMateriali(GLenum face, GLenum pname, GLint param) { CALL(glMateriali, face, pname, param) }
void glMaterialiv(GLenum face, GLenum pname, const GLint *params) { CALL(glMaterialiv, face, pname, params) }
void glMatrixMode(GLenum mode) { CALL(glMatrixMode, mode) }
void glMinmax(GLenum target, GLenum internalformat, GLboolean sink) { CALL(glMinmax, target, internalformat, sink) }
void glMinSampleShading(GLfloat value) { CALL(glMinSampleShading, value) }
void glMinSampleShadingARB(GLclampf value) { CALL(glMinSampleShadingARB, value) }
void glMultiDrawArrays(GLenum mode, const GLint *first, const GLsizei *count, GLsizei primcount) { CALL(glMultiDrawArrays, mode, first, count, primcount) }
void glMultiDrawArraysEXT(GLenum mode, const GLint *first, const GLsizei *count, GLsizei primcount) { CALL(glMultiDrawArraysEXT, mode, first, count, primcount) }
void glMultiDrawElements(GLenum mode, const GLsizei *count, GLenum type, const GLvoid *const *indices, GLsizei primcount) { CALL(glMultiDrawElements, mode, count, type, indices, primcount) }
void glMultiDrawElementsBaseVertex(GLenum mode, const GLsizei *count, GLenum type, const GLvoid *const *indices, GLsizei primcount, const GLint *base_vertex) { CALL(glMultiDrawElementsBaseVertex, mode, count, type, indices, primcount, base_vertex) }
void glMultiDrawElementsEXT(GLenum mode, const GLsizei *count, GLenum type, const GLvoid *const *indices, GLsizei primcount) { CALL(glMultiDrawElementsEXT, mode, count, type, indices, primcount) }
void glMultiTexCoord1d(GLenum target, GLdouble s) { CALL(glMultiTexCoord1d, target, s) }
void glMultiTexCoord1dARB(GLenum target, GLdouble s) { CALL(glMultiTexCoord1dARB, target, s) }
void glMultiTexCoord1dv(GLenum target, const GLdouble *v) { CALL(glMultiTexCoord1dv, target, v) }
void glMultiTexCoord1dvARB(GLenum target, const GLdouble *v) { CALL(glMultiTexCoord1dvARB, target, v) }
void glMultiTexCoord1f(GLenum target, GLfloat s) { CALL(glMultiTexCoord1f, target, s) }
void glMultiTexCoord1fARB(GLenum target, GLfloat s) { CALL(glMultiTexCoord1fARB, target, s) }
void glMultiTexCoord1fv(GLenum target, const GLfloat *v) { CALL(glMultiTexCoord1fv, target, v) }
void glMultiTexCoord1fvARB(GLenum target, const GLfloat *v) { CALL(glMultiTexCoord1fvARB, target, v) }
void glMultiTexCoord1i(GLenum target, GLint s) { CALL(glMultiTexCoord1i, target, s) }
void glMultiTexCoord1iARB(GLenum target, GLint s) { CALL(glMultiTexCoord1iARB, target, s) }
void glMultiTexCoord1iv(GLenum target, const GLint *v) { CALL(glMultiTexCoord1iv, target, v) }
void glMultiTexCoord1ivARB(GLenum target, const GLint *v) { CALL(glMultiTexCoord1ivARB, target, v) }
void glMultiTexCoord1s(GLenum target, GLshort s) { CALL(glMultiTexCoord1s, target, s) }
void glMultiTexCoord1sARB(GLenum target, GLshort s) { CALL(glMultiTexCoord1sARB, target, s) }
void glMultiTexCoord1sv(GLenum target, const GLshort *v) { CALL(glMultiTexCoord1sv, target, v) }
void glMultiTexCoord1svARB(GLenum target, const GLshort *v) { CALL(glMultiTexCoord1svARB, target, v) }
void glMultiTexCoord2d(GLenum target, GLdouble s, GLdouble t) { CALL(glMultiTexCoord2d, target, s, t) }
void glMultiTexCoord2dARB(GLenum target, GLdouble s, GLdouble t) { CALL(glMultiTexCoord2dARB, target, s, t) }
void glMultiTexCoord2dv(GLenum target, const GLdouble *v) { CALL(glMultiTexCoord2dv, target, v) }
void glMultiTexCoord2dvARB(GLenum target, const GLdouble *v) { CALL(glMultiTexCoord2dvARB, target, v) }
void glMultiTexCoord2f(GLenum target, GLfloat s, GLfloat t) { CALL(glMultiTexCoord2f, target, s, t) }
void glMultiTexCoord2fARB(GLenum target, GLfloat s, GLfloat t) { CALL(glMultiTexCoord2fARB, target, s, t) }
void glMultiTexCoord2fv(GLenum target, const GLfloat *v) { CALL(glMultiTexCoord2fv, target, v) }
void glMultiTexCoord2fvARB(GLenum target, const GLfloat *v) { CALL(glMultiTexCoord2fvARB, target, v) }
void glMultiTexCoord2i(GLenum target, GLint s, GLint t) { CALL(glMultiTexCoord2i, target, s, t) }
void glMultiTexCoord2iARB(GLenum target, GLint s, GLint t) { CALL(glMultiTexCoord2iARB, target, s, t) }
void glMultiTexCoord2iv(GLenum target, const GLint *v) { CALL(glMultiTexCoord2iv, target, v) }
void glMultiTexCoord2ivARB(GLenum target, const GLint *v) { CALL(glMultiTexCoord2ivARB, target, v) }
void glMultiTexCoord2s(GLenum target, GLshort s, GLshort t) { CALL(glMultiTexCoord2s, target, s, t) }
void glMultiTexCoord2sARB(GLenum target, GLshort s, GLshort t) { CALL(glMultiTexCoord2sARB, target, s, t) }
void glMultiTexCoord2sv(GLenum target, const GLshort *v) { CALL(glMultiTexCoord2sv, target, v) }
void glMultiTexCoord2svARB(GLenum target, const GLshort *v) { CALL(glMultiTexCoord2svARB, target, v) }
void glMultiTexCoord3d(GLenum target, GLdouble s, GLdouble t, GLdouble r) { CALL(glMultiTexCoord3d, target, s, t, r) }
void glMultiTexCoord3dARB(GLenum target, GLdouble s, GLdouble t, GLdouble r) { CALL(glMultiTexCoord3dARB, target, s, t, r) }
void glMultiTexCoord3dv(GLenum target, const GLdouble *v) { CALL(glMultiTexCoord3dv, target, v) }
void glMultiTexCoord3dvARB(GLenum target, const GLdouble *v) { CALL(glMultiTexCoord3dvARB, target, v) }
void glMultiTexCoord3f(GLenum target, GLfloat s, GLfloat t, GLfloat r) { CALL(glMultiTexCoord3f, target, s, t, r) }
void glMultiTexCoord3fARB(GLenum target, GLfloat s, GLfloat t, GLfloat r) { CALL(glMultiTexCoord3fARB, target, s, t, r) }
void glMultiTexCoord3fv(GLenum target, const GLfloat *v) { CALL(glMultiTexCoord3fv, target, v) }
void glMultiTexCoord3fvARB(GLenum target, const GLfloat *v) { CALL(glMultiTexCoord3fvARB, target, v) }
void glMultiTexCoord3i(GLenum target, GLint s, GLint t, GLint r) { CALL(glMultiTexCoord3i, target, s, t, r) }
void glMultiTexCoord3iARB(GLenum target, GLint s, GLint t, GLint r) { CALL(glMultiTexCoord3iARB, target, s, t, r) }
void glMultiTexCoord3iv(GLenum target, const GLint *v) { CALL(glMultiTexCoord3iv, target, v) }
void glMultiTexCoord3ivARB(GLenum target, const GLint *v) { CALL(glMultiTexCoord3ivARB, target, v) }
void glMultiTexCoord3s(GLenum target, GLshort s, GLshort t, GLshort r) { CALL(glMultiTexCoord3s, target, s, t, r) }
void glMultiTexCoord3sARB(GLenum target, GLshort s, GLshort t, GLshort r) { CALL(glMultiTexCoord3sARB, target, s, t, r) }
void glMultiTexCoord3sv(GLenum target, const GLshort *v) { CALL(glMultiTexCoord3sv, target, v) }
void glMultiTexCoord3svARB(GLenum target, const GLshort *v) { CALL(glMultiTexCoord3svARB, target, v) }
void glMultiTexCoord4d(GLenum target, GLdouble s, GLdouble t, GLdouble r, GLdouble q) { CALL(glMultiTexCoord4d, target, s, t, r, q) }
void glMultiTexCoord4dARB(GLenum target, GLdouble s, GLdouble t, GLdouble r, GLdouble q) { CALL(glMultiTexCoord4dARB, target, s, t, r, q) }
void glMultiTexCoord4dv(GLenum target, const GLdouble *v) { CALL(glMultiTexCoord4dv, target, v) }
void glMultiTexCoord4dvARB(GLenum target, const GLdouble *v) { CALL(glMultiTexCoord4dvARB, target, v) }
void glMultiTexCoord4f(GLenum target, GLfloat s, GLfloat t, GLfloat r, GLfloat q) { CALL(glMultiTexCoord4f, target, s, t, r, q) }
void glMultiTexCoord4fARB(GLenum target, GLfloat s, GLfloat t, GLfloat r, GLfloat q) { CALL(glMultiTexCoord4fARB, target, s, t, r, q) }
void glMultiTexCoord4fv(GLenum target, const GLfloat *v) { CALL(glMultiTexCoord4fv, target, v) }
void glMultiTexCoord4fvARB(GLenum target, const GLfloat *v) { CALL(glMultiTexCoord4fvARB, target, v) }
void glMultiTexCoord4i(GLenum target, GLint s, GLint t, GLint r, GLint q) { CALL(glMultiTexCoord4i, target, s, t, r, q) }
void glMultiTexCoord4iARB(GLenum target, GLint s, GLint t, GLint r, GLint q) { CALL(glMultiTexCoord4iARB, target, s, t, r, q) }
void glMultiTexCoord4iv(GLenum target, const GLint *v) { CALL(glMultiTexCoord4iv, target, v) }
void glMultiTexCoord4ivARB(GLenum target, const GLint *v) { CALL(glMultiTexCoord4ivARB, target, v) }
void glMultiTexCoord4s(GLenum target, GLshort s, GLshort t, GLshort r, GLshort q) { CALL(glMultiTexCoord4s, target, s, t, r, q) }
void glMultiTexCoord4sARB(GLenum target, GLshort s, GLshort t, GLshort r, GLshort q) { CALL(glMultiTexCoord4sARB, target, s, t, r, q) }
void glMultiTexCoord4sv(GLenum target, const GLshort *v) { CALL(glMultiTexCoord4sv, target, v) }
void glMultiTexCoord4svARB(GLenum target, const GLshort *v) { CALL(glMultiTexCoord4svARB, target, v) }
void glMultMatrixd(const GLdouble *m) { CALL(glMultMatrixd, m) }
void glMultMatrixf(const GLfloat *m) { CALL(glMultMatrixf, m) }
void glMultTransposeMatrixd(const GLdouble *m) { CALL(glMultTransposeMatrixd, m) }
void glMultTransposeMatrixdARB(const GLdouble *m) { CALL(glMultTransposeMatrixdARB, m) }
void glMultTransposeMatrixf(const GLfloat *m) { CALL(glMultTransposeMatrixf, m) }
void glMultTransposeMatrixfARB(const GLfloat *m) { CALL(glMultTransposeMatrixfARB, m) }
void glNamedStringARB(GLenum type, GLint namelen, const GLchar *name, GLint stringlen, const GLchar *string) { CALL(glNamedStringARB, type, namelen, name, stringlen, string) }
void glNewList(GLuint list, GLenum mode) { CALL(glNewList, list, mode) }
void glNormal3b(GLbyte nx, GLbyte ny, GLbyte nz) { CALL(glNormal3b, nx, ny, nz) }
void glNormal3bv(const GLbyte *v) { CALL(glNormal3bv, v) }
void glNormal3d(GLdouble nx, GLdouble ny, GLdouble nz) { CALL(glNormal3d, nx, ny, nz) }
void glNormal3dv(const GLdouble *v) { CALL(glNormal3dv, v) }
void glNormal3f(GLfloat nx, GLfloat ny, GLfloat nz) { CALL(glNormal3f, nx, ny, nz) }
void glNormal3fv(const GLfloat *v) { CALL(glNormal3fv, v) }
void glNormal3i(GLint nx, GLint ny, GLint nz) { CALL(glNormal3i, nx, ny, nz) }
void glNormal3iv(const GLint *v) { CALL(glNormal3iv, v) }
void glNormal3s(GLshort nx, GLshort ny, GLshort nz) { CALL(glNormal3s, nx, ny, nz) }
void glNormal3sv(const GLshort *v) { CALL(glNormal3sv, v) }
void glNormalPointer(GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glNormalPointer, type, stride, pointer) }
void glOrtho(GLdouble left, GLdouble right, GLdouble bottom, GLdouble top, GLdouble zNear, GLdouble zFar) { CALL(glOrtho, left, right, bottom, top, zNear, zFar) }
void glPassThrough(GLfloat token) { CALL(glPassThrough, token) }
void glPatchParameterfv(GLenum pname, const GLfloat *values) { CALL(glPatchParameterfv, pname, values) }
void glPatchParameteri(GLenum pname, GLint value) { CALL(glPatchParameteri, pname, value) }
void glPauseTransformFeedback(void) { CALL(glPauseTransformFeedback) }
void glPixelMapfv(GLenum map, GLint mapsize, const GLfloat *values) { CALL(glPixelMapfv, map, mapsize, values) }
void glPixelMapuiv(GLenum map, GLint mapsize, const GLuint *values) { CALL(glPixelMapuiv, map, mapsize, values) }
void glPixelMapusv(GLenum map, GLint mapsize, const GLushort *values) { CALL(glPixelMapusv, map, mapsize, values) }
void glPixelStoref(GLenum pname, GLfloat param) { CALL(glPixelStoref, pname, param) }
void glPixelStorei(GLenum pname, GLint param) { CALL(glPixelStorei, pname, param) }
void glPixelTransferf(GLenum pname, GLfloat param) { CALL(glPixelTransferf, pname, param) }
void glPixelTransferi(GLenum pname, GLint param) { CALL(glPixelTransferi, pname, param) }
void glPixelZoom(GLfloat xfactor, GLfloat yfactor) { CALL(glPixelZoom, xfactor, yfactor) }
void glPointParameterf(GLenum pname, GLfloat param) { CALL(glPointParameterf, pname, param) }
void glPointParameterfARB(GLenum pname, GLfloat param) { CALL(glPointParameterfARB, pname, param) }
void glPointParameterfv(GLenum pname, const GLfloat *params) { CALL(glPointParameterfv, pname, params) }
void glPointParameterfvARB(GLenum pname, const GLfloat *params) { CALL(glPointParameterfvARB, pname, params) }
void glPointParameteri(GLenum pname, GLint param) { CALL(glPointParameteri, pname, param) }
void glPointParameteriNV(GLenum pname, GLint param) { CALL(glPointParameteriNV, pname, param) }
void glPointParameteriv(GLenum pname, const GLint *params) { CALL(glPointParameteriv, pname, params) }
void glPointParameterivNV(GLenum pname, const GLint *params) { CALL(glPointParameterivNV, pname, params) }
void glPointSize(GLfloat size) { CALL(glPointSize, size) }
void glPointSizePointerAPPLE(GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glPointSizePointerAPPLE, type, stride, pointer) }
void glPolygonMode(GLenum face, GLenum mode) { CALL(glPolygonMode, face, mode) }
void glPolygonOffset(GLfloat factor, GLfloat units) { CALL(glPolygonOffset, factor, units) }
void glPolygonStipple(const GLubyte *mask) { CALL(glPolygonStipple, mask) }
void glPopAttrib(void) { CALL(glPopAttrib) }
void glPopClientAttrib(void) { CALL(glPopClientAttrib) }
void glPopGroupMarkerEXT(void) { CALL(glPopGroupMarkerEXT) }
void glPopMatrix(void) { CALL(glPopMatrix) }
void glPopName(void) { CALL(glPopName) }
void glPrimitiveRestartIndex(GLuint index) { CALL(glPrimitiveRestartIndex, index) }
void glPrioritizeTextures(GLsizei n, const GLuint *textures, const GLclampf *priorities) { CALL(glPrioritizeTextures, n, textures, priorities) }
void glProgramBinary(GLuint program, GLenum binaryFormat, const GLvoid *binary, GLsizei length) { CALL(glProgramBinary, program, binaryFormat, binary, length) }
void glProgramEnvParameter4dARB(GLenum target, GLuint index, GLdouble x, GLdouble y, GLdouble z, GLdouble w) { CALL(glProgramEnvParameter4dARB, target, index, x, y, z, w) }
void glProgramEnvParameter4dvARB(GLenum target, GLuint index, const GLdouble *params) { CALL(glProgramEnvParameter4dvARB, target, index, params) }
void glProgramEnvParameter4fARB(GLenum target, GLuint index, GLfloat x, GLfloat y, GLfloat z, GLfloat w) { CALL(glProgramEnvParameter4fARB, target, index, x, y, z, w) }
void glProgramEnvParameter4fvARB(GLenum target, GLuint index, const GLfloat *params) { CALL(glProgramEnvParameter4fvARB, target, index, params) }
void glProgramEnvParameters4fvEXT(GLenum target, GLuint index, GLsizei count, const GLfloat *params) { CALL(glProgramEnvParameters4fvEXT, target, index, count, params) }
void glProgramLocalParameter4dARB(GLenum target, GLuint index, GLdouble x, GLdouble y, GLdouble z, GLdouble w) { CALL(glProgramLocalParameter4dARB, target, index, x, y, z, w) }
void glProgramLocalParameter4dvARB(GLenum target, GLuint index, const GLdouble *params) { CALL(glProgramLocalParameter4dvARB, target, index, params) }
void glProgramLocalParameter4fARB(GLenum target, GLuint index, GLfloat x, GLfloat y, GLfloat z, GLfloat w) { CALL(glProgramLocalParameter4fARB, target, index, x, y, z, w) }
void glProgramLocalParameter4fvARB(GLenum target, GLuint index, const GLfloat *params) { CALL(glProgramLocalParameter4fvARB, target, index, params) }
void glProgramLocalParameters4fvEXT(GLenum target, GLuint index, GLsizei count, const GLfloat *params) { CALL(glProgramLocalParameters4fvEXT, target, index, count, params) }
void glProgramParameteri(GLuint program, GLenum pname, GLint value) { CALL(glProgramParameteri, program, pname, value) }
void glProgramParameteriEXT(GLuint program, GLenum pname, GLint value) { CALL(glProgramParameteriEXT, program, pname, value) }
void glProgramUniform1d(GLuint program, GLint location, GLdouble v0) { CALL(glProgramUniform1d, program, location, v0) }
void glProgramUniform1dv(GLuint program, GLint location, GLsizei count, const GLdouble *value) { CALL(glProgramUniform1dv, program, location, count, value) }
void glProgramUniform1f(GLuint program, GLint location, GLfloat v0) { CALL(glProgramUniform1f, program, location, v0) }
void glProgramUniform1fv(GLuint program, GLint location, GLsizei count, const GLfloat *value) { CALL(glProgramUniform1fv, program, location, count, value) }
void glProgramUniform1i(GLuint program, GLint location, GLint v0) { CALL(glProgramUniform1i, program, location, v0) }
void glProgramUniform1iv(GLuint program, GLint location, GLsizei count, const GLint *value) { CALL(glProgramUniform1iv, program, location, count, value) }
void glProgramUniform1ui(GLuint program, GLint location, GLuint v0) { CALL(glProgramUniform1ui, program, location, v0) }
void glProgramUniform1uiv(GLuint program, GLint location, GLsizei count, const GLuint *value) { CALL(glProgramUniform1uiv, program, location, count, value) }
void glProgramUniform2d(GLuint program, GLint location, GLdouble v0, GLdouble v1) { CALL(glProgramUniform2d, program, location, v0, v1) }
void glProgramUniform2dv(GLuint program, GLint location, GLsizei count, const GLdouble *value) { CALL(glProgramUniform2dv, program, location, count, value) }
void glProgramUniform2f(GLuint program, GLint location, GLfloat v0, GLfloat v1) { CALL(glProgramUniform2f, program, location, v0, v1) }
void glProgramUniform2fv(GLuint program, GLint location, GLsizei count, const GLfloat *value) { CALL(glProgramUniform2fv, program, location, count, value) }
void glProgramUniform2i(GLuint program, GLint location, GLint v0, GLint v1) { CALL(glProgramUniform2i, program, location, v0, v1) }
void glProgramUniform2iv(GLuint program, GLint location, GLsizei count, const GLint *value) { CALL(glProgramUniform2iv, program, location, count, value) }
void glProgramUniform2ui(GLuint program, GLint location, GLuint v0, GLuint v1) { CALL(glProgramUniform2ui, program, location, v0, v1) }
void glProgramUniform2uiv(GLuint program, GLint location, GLsizei count, const GLuint *value) { CALL(glProgramUniform2uiv, program, location, count, value) }
void glProgramUniform3d(GLuint program, GLint location, GLdouble v0, GLdouble v1, GLdouble v2) { CALL(glProgramUniform3d, program, location, v0, v1, v2) }
void glProgramUniform3dv(GLuint program, GLint location, GLsizei count, const GLdouble *value) { CALL(glProgramUniform3dv, program, location, count, value) }
void glProgramUniform3f(GLuint program, GLint location, GLfloat v0, GLfloat v1, GLfloat v2) { CALL(glProgramUniform3f, program, location, v0, v1, v2) }
void glProgramUniform3fv(GLuint program, GLint location, GLsizei count, const GLfloat *value) { CALL(glProgramUniform3fv, program, location, count, value) }
void glProgramUniform3i(GLuint program, GLint location, GLint v0, GLint v1, GLint v2) { CALL(glProgramUniform3i, program, location, v0, v1, v2) }
void glProgramUniform3iv(GLuint program, GLint location, GLsizei count, const GLint *value) { CALL(glProgramUniform3iv, program, location, count, value) }
void glProgramUniform3ui(GLuint program, GLint location, GLuint v0, GLuint v1, GLuint v2) { CALL(glProgramUniform3ui, program, location, v0, v1, v2) }
void glProgramUniform3uiv(GLuint program, GLint location, GLsizei count, const GLuint *value) { CALL(glProgramUniform3uiv, program, location, count, value) }
void glProgramUniform4d(GLuint program, GLint location, GLdouble v0, GLdouble v1, GLdouble v2, GLdouble v3) { CALL(glProgramUniform4d, program, location, v0, v1, v2, v3) }
void glProgramUniform4dv(GLuint program, GLint location, GLsizei count, const GLdouble *value) { CALL(glProgramUniform4dv, program, location, count, value) }
void glProgramUniform4f(GLuint program, GLint location, GLfloat v0, GLfloat v1, GLfloat v2, GLfloat v3) { CALL(glProgramUniform4f, program, location, v0, v1, v2, v3) }
void glProgramUniform4fv(GLuint program, GLint location, GLsizei count, const GLfloat *value) { CALL(glProgramUniform4fv, program, location, count, value) }
void glProgramUniform4i(GLuint program, GLint location, GLint v0, GLint v1, GLint v2, GLint v3) { CALL(glProgramUniform4i, program, location, v0, v1, v2, v3) }
void glProgramUniform4iv(GLuint program, GLint location, GLsizei count, const GLint *value) { CALL(glProgramUniform4iv, program, location, count, value) }
void glProgramUniform4ui(GLuint program, GLint location, GLuint v0, GLuint v1, GLuint v2, GLuint v3) { CALL(glProgramUniform4ui, program, location, v0, v1, v2, v3) }
void glProgramUniform4uiv(GLuint program, GLint location, GLsizei count, const GLuint *value) { CALL(glProgramUniform4uiv, program, location, count, value) }
void glProgramUniformMatrix2dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glProgramUniformMatrix2dv, program, location, count, transpose, value) }
void glProgramUniformMatrix2fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix2fv, program, location, count, transpose, value) }
void glProgramUniformMatrix2x3dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glProgramUniformMatrix2x3dv, program, location, count, transpose, value) }
void glProgramUniformMatrix2x3fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix2x3fv, program, location, count, transpose, value) }
void glProgramUniformMatrix2x4dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glProgramUniformMatrix2x4dv, program, location, count, transpose, value) }
void glProgramUniformMatrix2x4fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix2x4fv, program, location, count, transpose, value) }
void glProgramUniformMatrix3dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glProgramUniformMatrix3dv, program, location, count, transpose, value) }
void glProgramUniformMatrix3fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix3fv, program, location, count, transpose, value) }
void glProgramUniformMatrix3x2dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glProgramUniformMatrix3x2dv, program, location, count, transpose, value) }
void glProgramUniformMatrix3x2fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix3x2fv, program, location, count, transpose, value) }
void glProgramUniformMatrix3x4dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glProgramUniformMatrix3x4dv, program, location, count, transpose, value) }
void glProgramUniformMatrix3x4fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix3x4fv, program, location, count, transpose, value) }
void glProgramUniformMatrix4dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glProgramUniformMatrix4dv, program, location, count, transpose, value) }
void glProgramUniformMatrix4fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix4fv, program, location, count, transpose, value) }
void glProgramUniformMatrix4x2dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glProgramUniformMatrix4x2dv, program, location, count, transpose, value) }
void glProgramUniformMatrix4x2fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix4x2fv, program, location, count, transpose, value) }
void glProgramUniformMatrix4x3dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glProgramUniformMatrix4x3dv, program, location, count, transpose, value) }
void glProgramUniformMatrix4x3fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix4x3fv, program, location, count, transpose, value) }
void glProvokingVertex(GLenum mode) { CALL(glProvokingVertex, mode) }
void glProvokingVertexEXT(GLenum mode) { CALL(glProvokingVertexEXT, mode) }
void glPushAttrib(GLbitfield mask) { CALL(glPushAttrib, mask) }
void glPushClientAttrib(GLbitfield mask) { CALL(glPushClientAttrib, mask) }
void glPushGroupMarkerEXT(GLsizei length, const char *marker) { CALL(glPushGroupMarkerEXT, length, marker) }
void glPushMatrix(void) { CALL(glPushMatrix) }
void glPushName(GLuint name) { CALL(glPushName, name) }
void glQueryCounter(GLuint id, GLenum target) { CALL(glQueryCounter, id, target) }
void glRasterPos2d(GLdouble x, GLdouble y) { CALL(glRasterPos2d, x, y) }
void glRasterPos2dv(const GLdouble *v) { CALL(glRasterPos2dv, v) }
void glRasterPos2f(GLfloat x, GLfloat y) { CALL(glRasterPos2f, x, y) }
void glRasterPos2fv(const GLfloat *v) { CALL(glRasterPos2fv, v) }
void glRasterPos2i(GLint x, GLint y) { CALL(glRasterPos2i, x, y) }
void glRasterPos2iv(const GLint *v) { CALL(glRasterPos2iv, v) }
void glRasterPos2s(GLshort x, GLshort y) { CALL(glRasterPos2s, x, y) }
void glRasterPos2sv(const GLshort *v) { CALL(glRasterPos2sv, v) }
void glRasterPos3d(GLdouble x, GLdouble y, GLdouble z) { CALL(glRasterPos3d, x, y, z) }
void glRasterPos3dv(const GLdouble *v) { CALL(glRasterPos3dv, v) }
void glRasterPos3f(GLfloat x, GLfloat y, GLfloat z) { CALL(glRasterPos3f, x, y, z) }
void glRasterPos3fv(const GLfloat *v) { CALL(glRasterPos3fv, v) }
void glRasterPos3i(GLint x, GLint y, GLint z) { CALL(glRasterPos3i, x, y, z) }
void glRasterPos3iv(const GLint *v) { CALL(glRasterPos3iv, v) }
void glRasterPos3s(GLshort x, GLshort y, GLshort z) { CALL(glRasterPos3s, x, y, z) }
void glRasterPos3sv(const GLshort *v) { CALL(glRasterPos3sv, v) }
void glRasterPos4d(GLdouble x, GLdouble y, GLdouble z, GLdouble w) { CALL(glRasterPos4d, x, y, z, w) }
void glRasterPos4dv(const GLdouble *v) { CALL(glRasterPos4dv, v) }
void glRasterPos4f(GLfloat x, GLfloat y, GLfloat z, GLfloat w) { CALL(glRasterPos4f, x, y, z, w) }
void glRasterPos4fv(const GLfloat *v) { CALL(glRasterPos4fv, v) }
void glRasterPos4i(GLint x, GLint y, GLint z, GLint w) { CALL(glRasterPos4i, x, y, z, w) }
void glRasterPos4iv(const GLint *v) { CALL(glRasterPos4iv, v) }
void glRasterPos4s(GLshort x, GLshort y, GLshort z, GLshort w) { CALL(glRasterPos4s, x, y, z, w) }
void glRasterPos4sv(const GLshort *v) { CALL(glRasterPos4sv, v) }
void glReadBuffer(GLenum mode) { CALL(glReadBuffer, mode) }
void glReadPixels(GLint x, GLint y, GLsizei width, GLsizei height, GLenum format, GLenum type, GLvoid *pixels) { CALL(glReadPixels, x, y, width, height, format, type, pixels) }
void glRectd(GLdouble x1, GLdouble y1, GLdouble x2, GLdouble y2) { CALL(glRectd, x1, y1, x2, y2) }
void glRectdv(const GLdouble *v1, const GLdouble *v2) { CALL(glRectdv, v1, v2) }
void glRectf(GLfloat x1, GLfloat y1, GLfloat x2, GLfloat y2) { CALL(glRectf, x1, y1, x2, y2) }
void glRectfv(const GLfloat *v1, const GLfloat *v2) { CALL(glRectfv, v1, v2) }
void glRecti(GLint x1, GLint y1, GLint x2, GLint y2) { CALL(glRecti, x1, y1, x2, y2) }
void glRectiv(const GLint *v1, const GLint *v2) { CALL(glRectiv, v1, v2) }
void glRects(GLshort x1, GLshort y1, GLshort x2, GLshort y2) { CALL(glRects, x1, y1, x2, y2) }
void glRectsv(const GLshort *v1, const GLshort *v2) { CALL(glRectsv, v1, v2) }
void glReleaseShaderCompiler(void) { CALL(glReleaseShaderCompiler) }
void glRenderbufferStorage(GLenum target, GLenum internalformat, GLsizei width, GLsizei height) { CALL(glRenderbufferStorage, target, internalformat, width, height) }
void glRenderbufferStorageEXT(GLenum target, GLenum internalformat, GLsizei width, GLsizei height) { CALL(glRenderbufferStorageEXT, target, internalformat, width, height) }
void glRenderbufferStorageMultisample(GLenum target, GLsizei samples, GLenum internalformat, GLsizei width, GLsizei height) { CALL(glRenderbufferStorageMultisample, target, samples, internalformat, width, height) }
void glRenderbufferStorageMultisampleEXT(GLenum target, GLsizei samples, GLenum internalformat, GLsizei width, GLsizei height) { CALL(glRenderbufferStorageMultisampleEXT, target, samples, internalformat, width, height) }
GLint glRenderMode(GLenum mode) { RESULT(GLint, glRenderMode, mode) }
void glResetHistogram(GLenum target) { CALL(glResetHistogram, target) }
void glResetMinmax(GLenum target) { CALL(glResetMinmax, target) }
void glResumeTransformFeedback(void) { CALL(glResumeTransformFeedback) }
void glRotated(GLdouble angle, GLdouble x, GLdouble y, GLdouble z) { CALL(glRotated, angle, x, y, z) }
void glRotatef(GLfloat angle, GLfloat x, GLfloat y, GLfloat z) { CALL(glRotatef, angle, x, y, z) }
void glSampleCoverage(GLclampf value, GLboolean invert) { CALL(glSampleCoverage, value, invert) }
void glSampleCoverageARB(GLclampf value, GLboolean invert) { CALL(glSampleCoverageARB, value, invert) }
void glSampleMaski(GLuint index, GLbitfield mask) { CALL(glSampleMaski, index, mask) }
void glSamplerParameterf(GLuint sampler, GLenum pname, GLfloat param) { CALL(glSamplerParameterf, sampler, pname, param) }
void glSamplerParameterfv(GLuint sampler, GLenum pname, const GLfloat *param) { CALL(glSamplerParameterfv, sampler, pname, param) }
void glSamplerParameteri(GLuint sampler, GLenum pname, GLint param) { CALL(glSamplerParameteri, sampler, pname, param) }
void glSamplerParameterIiv(GLuint sampler, GLenum pname, const GLint *param) { CALL(glSamplerParameterIiv, sampler, pname, param) }
void glSamplerParameterIuiv(GLuint sampler, GLenum pname, const GLuint *param) { CALL(glSamplerParameterIuiv, sampler, pname, param) }
void glSamplerParameteriv(GLuint sampler, GLenum pname, const GLint *param) { CALL(glSamplerParameteriv, sampler, pname, param) }
void glScaled(GLdouble x, GLdouble y, GLdouble z) { CALL(glScaled, x, y, z) }
void glScalef(GLfloat x, GLfloat y, GLfloat z) { CALL(glScalef, x, y, z) }
void glScissor(GLint x, GLint y, GLsizei width, GLsizei height) { CALL(glScissor, x, y, width, height) }
void glScissorArrayv(GLuint first, GLsizei count, const GLint *v) { CALL(glScissorArrayv, first, count, v) }
void glScissorIndexed(GLuint index, GLint left, GLint bottom, GLsizei width, GLsizei height) { CALL(glScissorIndexed, index, left, bottom, width, height) }
void glScissorIndexedv(GLuint index, const GLint *v) { CALL(glScissorIndexedv, index, v) }
void glSecondaryColor3b(GLbyte red, GLbyte green, GLbyte blue) { CALL(glSecondaryColor3b, red, green, blue) }
void glSecondaryColor3bEXT(GLbyte red, GLbyte green, GLbyte blue) { CALL(glSecondaryColor3bEXT, red, green, blue) }
void glSecondaryColor3bv(const GLbyte *v) { CALL(glSecondaryColor3bv, v) }
void glSecondaryColor3bvEXT(const GLbyte *v) { CALL(glSecondaryColor3bvEXT, v) }
void glSecondaryColor3d(GLdouble red, GLdouble green, GLdouble blue) { CALL(glSecondaryColor3d, red, green, blue) }
void glSecondaryColor3dEXT(GLdouble red, GLdouble green, GLdouble blue) { CALL(glSecondaryColor3dEXT, red, green, blue) }
void glSecondaryColor3dv(const GLdouble *v) { CALL(glSecondaryColor3dv, v) }
void glSecondaryColor3dvEXT(const GLdouble *v) { CALL(glSecondaryColor3dvEXT, v) }
void glSecondaryColor3f(GLfloat red, GLfloat green, GLfloat blue) { CALL(glSecondaryColor3f, red, green, blue) }
void glSecondaryColor3fEXT(GLfloat red, GLfloat green, GLfloat blue) { CALL(glSecondaryColor3fEXT, red, green, blue) }
void glSecondaryColor3fv(const GLfloat *v) { CALL(glSecondaryColor3fv, v) }
void glSecondaryColor3fvEXT(const GLfloat *v) { CALL(glSecondaryColor3fvEXT, v) }
void glSecondaryColor3i(GLint red, GLint green, GLint blue) { CALL(glSecondaryColor3i, red, green, blue) }
void glSecondaryColor3iEXT(GLint red, GLint green, GLint blue) { CALL(glSecondaryColor3iEXT, red, green, blue) }
void glSecondaryColor3iv(const GLint *v) { CALL(glSecondaryColor3iv, v) }
void glSecondaryColor3ivEXT(const GLint *v) { CALL(glSecondaryColor3ivEXT, v) }
void glSecondaryColor3s(GLshort red, GLshort green, GLshort blue) { CALL(glSecondaryColor3s, red, green, blue) }
void glSecondaryColor3sEXT(GLshort red, GLshort green, GLshort blue) { CALL(glSecondaryColor3sEXT, red, green, blue) }
void glSecondaryColor3sv(const GLshort *v) { CALL(glSecondaryColor3sv, v) }
void glSecondaryColor3svEXT(const GLshort *v) { CALL(glSecondaryColor3svEXT, v) }
void glSecondaryColor3ub(GLubyte red, GLubyte green, GLubyte blue) { CALL(glSecondaryColor3ub, red, green, blue) }
void glSecondaryColor3ubEXT(GLubyte red, GLubyte green, GLubyte blue) { CALL(glSecondaryColor3ubEXT, red, green, blue) }
void glSecondaryColor3ubv(const GLubyte *v) { CALL(glSecondaryColor3ubv, v) }
void glSecondaryColor3ubvEXT(const GLubyte *v) { CALL(glSecondaryColor3ubvEXT, v) }
void glSecondaryColor3ui(GLuint red, GLuint green, GLuint blue) { CALL(glSecondaryColor3ui, red, green, blue) }
void glSecondaryColor3uiEXT(GLuint red, GLuint green, GLuint blue) { CALL(glSecondaryColor3uiEXT, red, green, blue) }
void glSecondaryColor3uiv(const GLuint *v) { CALL(glSecondaryColor3uiv, v) }
void glSecondaryColor3uivEXT(const GLuint *v) { CALL(glSecondaryColor3uivEXT, v) }
void glSecondaryColor3us(GLushort red, GLushort green, GLushort blue) { CALL(glSecondaryColor3us, red, green, blue) }
void glSecondaryColor3usEXT(GLushort red, GLushort green, GLushort blue) { CALL(glSecondaryColor3usEXT, red, green, blue) }
void glSecondaryColor3usv(const GLushort *v) { CALL(glSecondaryColor3usv, v) }
void glSecondaryColor3usvEXT(const GLushort *v) { CALL(glSecondaryColor3usvEXT, v) }
void glSecondaryColorPointer(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glSecondaryColorPointer, size, type, stride, pointer) }
void glSecondaryColorPointerEXT(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glSecondaryColorPointerEXT, size, type, stride, pointer) }
void glSelectBuffer(GLsizei size, GLuint *buffer) { CALL(glSelectBuffer, size, buffer) }
void glSeparableFilter2D(GLenum target, GLenum internalformat, GLsizei width, GLsizei height, GLenum format, GLenum type, const GLvoid *row, const GLvoid *column) { CALL(glSeparableFilter2D, target, internalformat, width, height, format, type, row, column) }
void glShadeModel(GLenum mode) { CALL(glShadeModel, mode) }
void glShaderBinary(GLsizei count, const GLuint *shaders, GLenum binaryformat, const GLvoid *binary, GLsizei length) { CALL(glShaderBinary, count, shaders, binaryformat, binary, length) }
void glShaderSource(GLuint shader, GLsizei count, const GLchar *const *string, const GLint *length) { CALL(glShaderSource, shader, count, string, length) }
void glShaderSourceARB(GLhandleARB shaderObj, GLsizei count, const GLcharARB *const *string, const GLint *length) { CALL_AS(void (*)(GLuint, GLsizei, const GLcharARB *const *, const GLint *), glShaderSourceARB, NUMBER(shaderObj), count, string, length) }
void glStencilFunc(GLenum func, GLint ref, GLuint mask) { CALL(glStencilFunc, func, ref, mask) }
void glStencilFuncSeparate(GLenum face, GLenum func, GLint ref, GLuint mask) { CALL(glStencilFuncSeparate, face, func, ref, mask) }
void glStencilFuncSeparateATI(GLenum frontfunc, GLenum backfunc, GLint ref, GLuint mask) { CALL(glStencilFuncSeparateATI, frontfunc, backfunc, ref, mask) }
void glStencilMask(GLuint mask) { CALL(glStencilMask, mask) }
void glStencilMaskSeparate(GLenum face, GLuint mask) { CALL(glStencilMaskSeparate, face, mask) }
void glStencilOp(GLenum fail, GLenum zfail, GLenum zpass) { CALL(glStencilOp, fail, zfail, zpass) }
void glStencilOpSeparate(GLenum face, GLenum fail, GLenum zfail, GLenum zpass) { CALL(glStencilOpSeparate, face, fail, zfail, zpass) }
void glStencilOpSeparateATI(GLenum face, GLenum sfail, GLenum dpfail, GLenum dppass) { CALL(glStencilOpSeparateATI, face, sfail, dpfail, dppass) }
void glTexBuffer(GLenum target, GLenum internalformat, GLuint buffer) { CALL(glTexBuffer, target, internalformat, buffer) }
void glTexCoord1d(GLdouble s) { CALL(glTexCoord1d, s) }
void glTexCoord1dv(const GLdouble *v) { CALL(glTexCoord1dv, v) }
void glTexCoord1f(GLfloat s) { CALL(glTexCoord1f, s) }
void glTexCoord1fv(const GLfloat *v) { CALL(glTexCoord1fv, v) }
void glTexCoord1i(GLint s) { CALL(glTexCoord1i, s) }
void glTexCoord1iv(const GLint *v) { CALL(glTexCoord1iv, v) }
void glTexCoord1s(GLshort s) { CALL(glTexCoord1s, s) }
void glTexCoord1sv(const GLshort *v) { CALL(glTexCoord1sv, v) }
void glTexCoord2d(GLdouble s, GLdouble t) { CALL(glTexCoord2d, s, t) }
void glTexCoord2dv(const GLdouble *v) { CALL(glTexCoord2dv, v) }
void glTexCoord2f(GLfloat s, GLfloat t) { CALL(glTexCoord2f, s, t) }
void glTexCoord2fv(const GLfloat *v) { CALL(glTexCoord2fv, v) }
void glTexCoord2i(GLint s, GLint t) { CALL(glTexCoord2i, s, t) }
void glTexCoord2iv(const GLint *v) { CALL(glTexCoord2iv, v) }
void glTexCoord2s(GLshort s, GLshort t) { CALL(glTexCoord2s, s, t) }
void glTexCoord2sv(const GLshort *v) { CALL(glTexCoord2sv, v) }
void glTexCoord3d(GLdouble s, GLdouble t, GLdouble r) { CALL(glTexCoord3d, s, t, r) }
void glTexCoord3dv(const GLdouble *v) { CALL(glTexCoord3dv, v) }
void glTexCoord3f(GLfloat s, GLfloat t, GLfloat r) { CALL(glTexCoord3f, s, t, r) }
void glTexCoord3fv(const GLfloat *v) { CALL(glTexCoord3fv, v) }
void glTexCoord3i(GLint s, GLint t, GLint r) { CALL(glTexCoord3i, s, t, r) }
void glTexCoord3iv(const GLint *v) { CALL(glTexCoord3iv, v) }
void glTexCoord3s(GLshort s, GLshort t, GLshort r) { CALL(glTexCoord3s, s, t, r) }
void glTexCoord3sv(const GLshort *v) { CALL(glTexCoord3sv, v) }
void glTexCoord4d(GLdouble s, GLdouble t, GLdouble r, GLdouble q) { CALL(glTexCoord4d, s, t, r, q) }
void glTexCoord4dv(const GLdouble *v) { CALL(glTexCoord4dv, v) }
void glTexCoord4f(GLfloat s, GLfloat t, GLfloat r, GLfloat q) { CALL(glTexCoord4f, s, t, r, q) }
void glTexCoord4fv(const GLfloat *v) { CALL(glTexCoord4fv, v) }
void glTexCoord4i(GLint s, GLint t, GLint r, GLint q) { CALL(glTexCoord4i, s, t, r, q) }
void glTexCoord4iv(const GLint *v) { CALL(glTexCoord4iv, v) }
void glTexCoord4s(GLshort s, GLshort t, GLshort r, GLshort q) { CALL(glTexCoord4s, s, t, r, q) }
void glTexCoord4sv(const GLshort *v) { CALL(glTexCoord4sv, v) }
void glTexCoordPointer(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glTexCoordPointer, size, type, stride, pointer) }
void glTexEnvf(GLenum target, GLenum pname, GLfloat param) { CALL(glTexEnvf, target, pname, param) }
void glTexEnvfv(GLenum target, GLenum pname, const GLfloat *params) { CALL(glTexEnvfv, target, pname, params) }
void glTexEnvi(GLenum target, GLenum pname, GLint param) { CALL(glTexEnvi, target, pname, param) }
void glTexEnviv(GLenum target, GLenum pname, const GLint *params) { CALL(glTexEnviv, target, pname, params) }
void glTexGend(GLenum coord, GLenum pname, GLdouble param) { CALL(glTexGend, coord, pname, param) }
void glTexGendv(GLenum coord, GLenum pname, const GLdouble *params) { CALL(glTexGendv, coord, pname, params) }
void glTexGenf(GLenum coord, GLenum pname, GLfloat param) { CALL(glTexGenf, coord, pname, param) }
void glTexGenfv(GLenum coord, GLenum pname, const GLfloat *params) { CALL(glTexGenfv, coord, pname, params) }
void glTexGeni(GLenum coord, GLenum pname, GLint param) { CALL(glTexGeni, coord, pname, param) }
void glTexGeniv(GLenum coord, GLenum pname, const GLint *params) { CALL(glTexGeniv, coord, pname, params) }
void glTexImage1D(GLenum target, GLint level, GLint internalformat, GLsizei width, GLint border, GLenum format, GLenum type, const GLvoid *pixels) { CALL(glTexImage1D, target, level, internalformat, width, border, format, type, pixels) }
void glTexImage2D(GLenum target, GLint level, GLint internalformat, GLsizei width, GLsizei height, GLint border, GLenum format, GLenum type, const GLvoid *pixels) { CALL(glTexImage2D, target, level, internalformat, width, height, border, format, type, pixels) }
void glTexImage2DMultisample(GLenum target, GLsizei samples, GLint internalformat, GLsizei width, GLsizei height, GLboolean fixedsamplelocations) { CALL(glTexImage2DMultisample, target, samples, internalformat, width, height, fixedsamplelocations) }
void glTexImage3D(GLenum target, GLint level, GLint internalformat, GLsizei width, GLsizei height, GLsizei depth, GLint border, GLenum format, GLenum type, const GLvoid *pixels) { CALL(glTexImage3D, target, level, internalformat, width, height, depth, border, format, type, pixels) }
void glTexImage3DMultisample(GLenum target, GLsizei samples, GLint internalformat, GLsizei width, GLsizei height, GLsizei depth, GLboolean fixedsamplelocations) { CALL(glTexImage3DMultisample, target, samples, internalformat, width, height, depth, fixedsamplelocations) }
void glTexParameterf(GLenum target, GLenum pname, GLfloat param) { CALL(glTexParameterf, target, pname, param) }
void glTexParameterfv(GLenum target, GLenum pname, const GLfloat *params) { CALL(glTexParameterfv, target, pname, params) }
void glTexParameteri(GLenum target, GLenum pname, GLint param) { CALL(glTexParameteri, target, pname, param) }
void glTexParameterIiv(GLenum target, GLenum pname, const GLint *params) { CALL(glTexParameterIiv, target, pname, params) }
void glTexParameterIivEXT(GLenum target, GLenum pname, GLint *params) { CALL(glTexParameterIivEXT, target, pname, params) }
void glTexParameterIuiv(GLenum target, GLenum pname, const GLuint *params) { CALL(glTexParameterIuiv, target, pname, params) }
void glTexParameterIuivEXT(GLenum target, GLenum pname, GLuint *params) { CALL(glTexParameterIuivEXT, target, pname, params) }
void glTexParameteriv(GLenum target, GLenum pname, const GLint *params) { CALL(glTexParameteriv, target, pname, params) }
void glTexStorage1D(GLenum target, GLsizei levels, GLenum internalformat, GLsizei width) { CALL(glTexStorage1D, target, levels, internalformat, width) }
void glTexStorage2D(GLenum target, GLsizei levels, GLenum internalformat, GLsizei width, GLsizei height) { CALL(glTexStorage2D, target, levels, internalformat, width, height) }
void glTexStorage3D(GLenum target, GLsizei levels, GLenum internalformat, GLsizei width, GLsizei height, GLsizei depth) { CALL(glTexStorage3D, target, levels, internalformat, width, height, depth) }
void glTexSubImage1D(GLenum target, GLint level, GLint xoffset, GLsizei width, GLenum format, GLenum type, const GLvoid *pixels) { CALL(glTexSubImage1D, target, level, xoffset, width, format, type, pixels) }
void glTexSubImage2D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLsizei width, GLsizei height, GLenum format, GLenum type, const GLvoid *pixels) { CALL(glTexSubImage2D, target, level, xoffset, yoffset, width, height, format, type, pixels) }
void glTexSubImage3D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint zoffset, GLsizei width, GLsizei height, GLsizei depth, GLenum format, GLenum type, const GLvoid *pixels) { CALL(glTexSubImage3D, target, level, xoffset, yoffset, zoffset, width, height, depth, format, type, pixels) }
void glTextureBarrierNV(void) { CALL(glTextureBarrierNV) }
void glTransformFeedbackVaryings(GLuint program, GLsizei count, const GLchar *const *varyings, GLenum bufferMode) { CALL(glTransformFeedbackVaryings, program, count, varyings, bufferMode) }
void glTransformFeedbackVaryingsEXT(GLuint program, GLsizei count, const GLchar *const *varyings, GLenum bufferMode) { CALL(glTransformFeedbackVaryingsEXT, program, count, varyings, bufferMode) }
void glTranslated(GLdouble x, GLdouble y, GLdouble z) { CALL(glTranslated, x, y, z) }
void glTranslatef(GLfloat x, GLfloat y, GLfloat z) { CALL(glTranslatef, x, y, z) }
void glUniform1d(GLint location, GLdouble x) { CALL(glUniform1d, location, x) }
void glUniform1dv(GLint location, GLsizei count, const GLdouble *value) { CALL(glUniform1dv, location, count, value) }
void glUniform1f(GLint location, GLfloat v0) { CALL(glUniform1f, location, v0) }
void glUniform1fARB(GLint location, GLfloat v0) { CALL(glUniform1fARB, location, v0) }
void glUniform1fv(GLint location, GLsizei count, const GLfloat *value) { CALL(glUniform1fv, location, count, value) }
void glUniform1fvARB(GLint location, GLsizei count, const GLfloat *value) { CALL(glUniform1fvARB, location, count, value) }
void glUniform1i(GLint location, GLint v0) { CALL(glUniform1i, location, v0) }
void glUniform1iARB(GLint location, GLint v0) { CALL(glUniform1iARB, location, v0) }
void glUniform1iv(GLint location, GLsizei count, const GLint *value) { CALL(glUniform1iv, location, count, value) }
void glUniform1ivARB(GLint location, GLsizei count, const GLint *value) { CALL(glUniform1ivARB, location, count, value) }
void glUniform1ui(GLint location, GLuint v0) { CALL(glUniform1ui, location, v0) }
void glUniform1uiEXT(GLint location, GLuint v0) { CALL(glUniform1uiEXT, location, v0) }
void glUniform1uiv(GLint location, GLsizei count, const GLuint *value) { CALL(glUniform1uiv, location, count, value) }
void glUniform1uivEXT(GLint location, GLsizei count, const GLuint *value) { CALL(glUniform1uivEXT, location, count, value) }
void glUniform2d(GLint location, GLdouble x, GLdouble y) { CALL(glUniform2d, location, x, y) }
void glUniform2dv(GLint location, GLsizei count, const GLdouble *value) { CALL(glUniform2dv, location, count, value) }
void glUniform2f(GLint location, GLfloat v0, GLfloat v1) { CALL(glUniform2f, location, v0, v1) }
void glUniform2fARB(GLint location, GLfloat v0, GLfloat v1) { CALL(glUniform2fARB, location, v0, v1) }
void glUniform2fv(GLint location, GLsizei count, const GLfloat *value) { CALL(glUniform2fv, location, count, value) }
void glUniform2fvARB(GLint location, GLsizei count, const GLfloat *value) { CALL(glUniform2fvARB, location, count, value) }
void glUniform2i(GLint location, GLint v0, GLint v1) { CALL(glUniform2i, location, v0, v1) }
void glUniform2iARB(GLint location, GLint v0, GLint v1) { CALL(glUniform2iARB, location, v0, v1) }
void glUniform2iv(GLint location, GLsizei count, const GLint *value) { CALL(glUniform2iv, location, count, value) }
void glUniform2ivARB(GLint location, GLsizei count, const GLint *value) { CALL(glUniform2ivARB, location, count, value) }
void glUniform2ui(GLint location, GLuint v0, GLuint v1) { CALL(glUniform2ui, location, v0, v1) }
void glUniform2uiEXT(GLint location, GLuint v0, GLuint v1) { CALL(glUniform2uiEXT, location, v0, v1) }
void glUniform2uiv(GLint location, GLsizei count, const GLuint *value) { CALL(glUniform2uiv, location, count, value) }
void glUniform2uivEXT(GLint location, GLsizei count, const GLuint *value) { CALL(glUniform2uivEXT, location, count, value) }
void glUniform3d(GLint location, GLdouble x, GLdouble y, GLdouble z) { CALL(glUniform3d, location, x, y, z) }
void glUniform3dv(GLint location, GLsizei count, const GLdouble *value) { CALL(glUniform3dv, location, count, value) }
void glUniform3f(GLint location, GLfloat v0, GLfloat v1, GLfloat v2) { CALL(glUniform3f, location, v0, v1, v2) }
void glUniform3fARB(GLint location, GLfloat v0, GLfloat v1, GLfloat v2) { CALL(glUniform3fARB, location, v0, v1, v2) }
void glUniform3fv(GLint location, GLsizei count, const GLfloat *value) { CALL(glUniform3fv, location, count, value) }
void glUniform3fvARB(GLint location, GLsizei count, const GLfloat *value) { CALL(glUniform3fvARB, location, count, value) }
void glUniform3i(GLint location, GLint v0, GLint v1, GLint v2) { CALL(glUniform3i, location, v0, v1, v2) }
void glUniform3iARB(GLint location, GLint v0, GLint v1, GLint v2) { CALL(glUniform3iARB, location, v0, v1, v2) }
void glUniform3iv(GLint location, GLsizei count, const GLint *value) { CALL(glUniform3iv, location, count, value) }
void glUniform3ivARB(GLint location, GLsizei count, const GLint *value) { CALL(glUniform3ivARB, location, count, value) }
void glUniform3ui(GLint location, GLuint v0, GLuint v1, GLuint v2) { CALL(glUniform3ui, location, v0, v1, v2) }
void glUniform3uiEXT(GLint location, GLuint v0, GLuint v1, GLuint v2) { CALL(glUniform3uiEXT, location, v0, v1, v2) }
void glUniform3uiv(GLint location, GLsizei count, const GLuint *value) { CALL(glUniform3uiv, location, count, value) }
void glUniform3uivEXT(GLint location, GLsizei count, const GLuint *value) { CALL(glUniform3uivEXT, location, count, value) }
void glUniform4d(GLint location, GLdouble x, GLdouble y, GLdouble z, GLdouble w) { CALL(glUniform4d, location, x, y, z, w) }
void glUniform4dv(GLint location, GLsizei count, const GLdouble *value) { CALL(glUniform4dv, location, count, value) }
void glUniform4f(GLint location, GLfloat v0, GLfloat v1, GLfloat v2, GLfloat v3) { CALL(glUniform4f, location, v0, v1, v2, v3) }
void glUniform4fARB(GLint location, GLfloat v0, GLfloat v1, GLfloat v2, GLfloat v3) { CALL(glUniform4fARB, location, v0, v1, v2, v3) }
void glUniform4fv(GLint location, GLsizei count, const GLfloat *value) { CALL(glUniform4fv, location, count, value) }
void glUniform4fvARB(GLint location, GLsizei count, const GLfloat *value) { CALL(glUniform4fvARB, location, count, value) }
void glUniform4i(GLint location, GLint v0, GLint v1, GLint v2, GLint v3) { CALL(glUniform4i, location, v0, v1, v2, v3) }
void glUniform4iARB(GLint location, GLint v0, GLint v1, GLint v2, GLint v3) { CALL(glUniform4iARB, location, v0, v1, v2, v3) }
void glUniform4iv(GLint location, GLsizei count, const GLint *value) { CALL(glUniform4iv, location, count, value) }
void glUniform4ivARB(GLint location, GLsizei count, const GLint *value) { CALL(glUniform4ivARB, location, count, value) }
void glUniform4ui(GLint location, GLuint v0, GLuint v1, GLuint v2, GLuint v3) { CALL(glUniform4ui, location, v0, v1, v2, v3) }
void glUniform4uiEXT(GLint location, GLuint v0, GLuint v1, GLuint v2, GLuint v3) { CALL(glUniform4uiEXT, location, v0, v1, v2, v3) }
void glUniform4uiv(GLint location, GLsizei count, const GLuint *value) { CALL(glUniform4uiv, location, count, value) }
void glUniform4uivEXT(GLint location, GLsizei count, const GLuint *value) { CALL(glUniform4uivEXT, location, count, value) }
void glUniformBlockBinding(GLuint program, GLuint uniformBlockIndex, GLuint uniformBlockBinding) { CALL(glUniformBlockBinding, program, uniformBlockIndex, uniformBlockBinding) }
void glUniformBufferEXT(GLuint program, GLint location, GLuint buffer) { CALL(glUniformBufferEXT, program, location, buffer) }
void glUniformMatrix2dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glUniformMatrix2dv, location, count, transpose, value) }
void glUniformMatrix2fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix2fv, location, count, transpose, value) }
void glUniformMatrix2fvARB(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix2fvARB, location, count, transpose, value) }
void glUniformMatrix2x3dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glUniformMatrix2x3dv, location, count, transpose, value) }
void glUniformMatrix2x3fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix2x3fv, location, count, transpose, value) }
void glUniformMatrix2x4dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glUniformMatrix2x4dv, location, count, transpose, value) }
void glUniformMatrix2x4fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix2x4fv, location, count, transpose, value) }
void glUniformMatrix3dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glUniformMatrix3dv, location, count, transpose, value) }
void glUniformMatrix3fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix3fv, location, count, transpose, value) }
void glUniformMatrix3fvARB(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix3fvARB, location, count, transpose, value) }
void glUniformMatrix3x2dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glUniformMatrix3x2dv, location, count, transpose, value) }
void glUniformMatrix3x2fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix3x2fv, location, count, transpose, value) }
void glUniformMatrix3x4dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glUniformMatrix3x4dv, location, count, transpose, value) }
void glUniformMatrix3x4fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix3x4fv, location, count, transpose, value) }
void glUniformMatrix4dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glUniformMatrix4dv, location, count, transpose, value) }
void glUniformMatrix4fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix4fv, location, count, transpose, value) }
void glUniformMatrix4fvARB(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix4fvARB, location, count, transpose, value) }
void glUniformMatrix4x2dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glUniformMatrix4x2dv, location, count, transpose, value) }
void glUniformMatrix4x2fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix4x2fv, location, count, transpose, value) }
void glUniformMatrix4x3dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { CALL(glUniformMatrix4x3dv, location, count, transpose, value) }
void glUniformMatrix4x3fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix4x3fv, location, count, transpose, value) }
void glUniformSubroutinesuiv(GLenum shadertype, GLsizei count, const GLuint *indices) { CALL(glUniformSubroutinesuiv, shadertype, count, indices) }
GLboolean glUnmapBuffer(GLenum target) { RESULT(GLboolean, glUnmapBuffer, target) }
GLboolean glUnmapBufferARB(GLenum target) { RESULT(GLboolean, glUnmapBufferARB, target) }
void glUseProgram(GLuint program) { CALL(glUseProgram, program) }
void glUseProgramObjectARB(GLhandleARB programObj) { CALL_AS(void (*)(GLuint), glUseProgramObjectARB, NUMBER(programObj)) }
void glUseProgramStages(GLuint pipeline, GLbitfield stages, GLuint program) { CALL(glUseProgramStages, pipeline, stages, program) }
void glValidateProgram(GLuint program) { CALL(glValidateProgram, program) }
void glValidateProgramARB(GLhandleARB programObj) { CALL_AS(void (*)(GLuint), glValidateProgramARB, NUMBER(programObj)) }
void glValidateProgramPipeline(GLuint pipeline) { CALL(glValidateProgramPipeline, pipeline) }
void glVertex2d(GLdouble x, GLdouble y) { CALL(glVertex2d, x, y) }
void glVertex2dv(const GLdouble *v) { CALL(glVertex2dv, v) }
void glVertex2f(GLfloat x, GLfloat y) { CALL(glVertex2f, x, y) }
void glVertex2fv(const GLfloat *v) { CALL(glVertex2fv, v) }
void glVertex2i(GLint x, GLint y) { CALL(glVertex2i, x, y) }
void glVertex2iv(const GLint *v) { CALL(glVertex2iv, v) }
void glVertex2s(GLshort x, GLshort y) { CALL(glVertex2s, x, y) }
void glVertex2sv(const GLshort *v) { CALL(glVertex2sv, v) }
void glVertex3d(GLdouble x, GLdouble y, GLdouble z) { CALL(glVertex3d, x, y, z) }
void glVertex3dv(const GLdouble *v) { CALL(glVertex3dv, v) }
void glVertex3f(GLfloat x, GLfloat y, GLfloat z) { CALL(glVertex3f, x, y, z) }
void glVertex3fv(const GLfloat *v) { CALL(glVertex3fv, v) }
void glVertex3i(GLint x, GLint y, GLint z) { CALL(glVertex3i, x, y, z) }
void glVertex3iv(const GLint *v) { CALL(glVertex3iv, v) }
void glVertex3s(GLshort x, GLshort y, GLshort z) { CALL(glVertex3s, x, y, z) }
void glVertex3sv(const GLshort *v) { CALL(glVertex3sv, v) }
void glVertex4d(GLdouble x, GLdouble y, GLdouble z, GLdouble w) { CALL(glVertex4d, x, y, z, w) }
void glVertex4dv(const GLdouble *v) { CALL(glVertex4dv, v) }
void glVertex4f(GLfloat x, GLfloat y, GLfloat z, GLfloat w) { CALL(glVertex4f, x, y, z, w) }
void glVertex4fv(const GLfloat *v) { CALL(glVertex4fv, v) }
void glVertex4i(GLint x, GLint y, GLint z, GLint w) { CALL(glVertex4i, x, y, z, w) }
void glVertex4iv(const GLint *v) { CALL(glVertex4iv, v) }
void glVertex4s(GLshort x, GLshort y, GLshort z, GLshort w) { CALL(glVertex4s, x, y, z, w) }
void glVertex4sv(const GLshort *v) { CALL(glVertex4sv, v) }
void glVertexAttrib1d(GLuint index, GLdouble x) { CALL(glVertexAttrib1d, index, x) }
void glVertexAttrib1dARB(GLuint index, GLdouble x) { CALL(glVertexAttrib1dARB, index, x) }
void glVertexAttrib1dv(GLuint index, const GLdouble *v) { CALL(glVertexAttrib1dv, index, v) }
void glVertexAttrib1dvARB(GLuint index, const GLdouble *v) { CALL(glVertexAttrib1dvARB, index, v) }
void glVertexAttrib1f(GLuint index, GLfloat x) { CALL(glVertexAttrib1f, index, x) }
void glVertexAttrib1fARB(GLuint index, GLfloat x) { CALL(glVertexAttrib1fARB, index, x) }
void glVertexAttrib1fv(GLuint index, const GLfloat *v) { CALL(glVertexAttrib1fv, index, v) }
void glVertexAttrib1fvARB(GLuint index, const GLfloat *v) { CALL(glVertexAttrib1fvARB, index, v) }
void glVertexAttrib1s(GLuint index, GLshort x) { CALL(glVertexAttrib1s, index, x) }
void glVertexAttrib1sARB(GLuint index, GLshort x) { CALL(glVertexAttrib1sARB, index, x) }
void glVertexAttrib1sv(GLuint index, const GLshort *v) { CALL(glVertexAttrib1sv, index, v) }
void glVertexAttrib1svARB(GLuint index, const GLshort *v) { CALL(glVertexAttrib1svARB, index, v) }
void glVertexAttrib2d(GLuint index, GLdouble x, GLdouble y) { CALL(glVertexAttrib2d, index, x, y) }
void glVertexAttrib2dARB(GLuint index, GLdouble x, GLdouble y) { CALL(glVertexAttrib2dARB, index, x, y) }
void glVertexAttrib2dv(GLuint index, const GLdouble *v) { CALL(glVertexAttrib2dv, index, v) }
void glVertexAttrib2dvARB(GLuint index, const GLdouble *v) { CALL(glVertexAttrib2dvARB, index, v) }
void glVertexAttrib2f(GLuint index, GLfloat x, GLfloat y) { CALL(glVertexAttrib2f, index, x, y) }
void glVertexAttrib2fARB(GLuint index, GLfloat x, GLfloat y) { CALL(glVertexAttrib2fARB, index, x, y) }
void glVertexAttrib2fv(GLuint index, const GLfloat *v) { CALL(glVertexAttrib2fv, index, v) }
void glVertexAttrib2fvARB(GLuint index, const GLfloat *v) { CALL(glVertexAttrib2fvARB, index, v) }
void glVertexAttrib2s(GLuint index, GLshort x, GLshort y) { CALL(glVertexAttrib2s, index, x, y) }
void glVertexAttrib2sARB(GLuint index, GLshort x, GLshort y) { CALL(glVertexAttrib2sARB, index, x, y) }
void glVertexAttrib2sv(GLuint index, const GLshort *v) { CALL(glVertexAttrib2sv, index, v) }
void glVertexAttrib2svARB(GLuint index, const GLshort *v) { CALL(glVertexAttrib2svARB, index, v) }
void glVertexAttrib3d(GLuint index, GLdouble x, GLdouble y, GLdouble z) { CALL(glVertexAttrib3d, index, x, y, z) }
void glVertexAttrib3dARB(GLuint index, GLdouble x, GLdouble y, GLdouble z) { CALL(glVertexAttrib3dARB, index, x, y, z) }
void glVertexAttrib3dv(GLuint index, const GLdouble *v) { CALL(glVertexAttrib3dv, index, v) }
void glVertexAttrib3dvARB(GLuint index, const GLdouble *v) { CALL(glVertexAttrib3dvARB, index, v) }
void glVertexAttrib3f(GLuint index, GLfloat x, GLfloat y, GLfloat z) { CALL(glVertexAttrib3f, index, x, y, z) }
void glVertexAttrib3fARB(GLuint index, GLfloat x, GLfloat y, GLfloat z) { CALL(glVertexAttrib3fARB, index, x, y, z) }
void glVertexAttrib3fv(GLuint index, const GLfloat *v) { CALL(glVertexAttrib3fv, index, v) }
void glVertexAttrib3fvARB(GLuint index, const GLfloat *v) { CALL(glVertexAttrib3fvARB, index, v) }
void glVertexAttrib3s(GLuint index, GLshort x, GLshort y, GLshort z) { CALL(glVertexAttrib3s, index, x, y, z) }
void glVertexAttrib3sARB(GLuint index, GLshort x, GLshort y, GLshort z) { CALL(glVertexAttrib3sARB, index, x, y, z) }
void glVertexAttrib3sv(GLuint index, const GLshort *v) { CALL(glVertexAttrib3sv, index, v) }
void glVertexAttrib3svARB(GLuint index, const GLshort *v) { CALL(glVertexAttrib3svARB, index, v) }
void glVertexAttrib4bv(GLuint index, const GLbyte *v) { CALL(glVertexAttrib4bv, index, v) }
void glVertexAttrib4bvARB(GLuint index, const GLbyte *v) { CALL(glVertexAttrib4bvARB, index, v) }
void glVertexAttrib4d(GLuint index, GLdouble x, GLdouble y, GLdouble z, GLdouble w) { CALL(glVertexAttrib4d, index, x, y, z, w) }
void glVertexAttrib4dARB(GLuint index, GLdouble x, GLdouble y, GLdouble z, GLdouble w) { CALL(glVertexAttrib4dARB, index, x, y, z, w) }
void glVertexAttrib4dv(GLuint index, const GLdouble *v) { CALL(glVertexAttrib4dv, index, v) }
void glVertexAttrib4dvARB(GLuint index, const GLdouble *v) { CALL(glVertexAttrib4dvARB, index, v) }
void glVertexAttrib4f(GLuint index, GLfloat x, GLfloat y, GLfloat z, GLfloat w) { CALL(glVertexAttrib4f, index, x, y, z, w) }
void glVertexAttrib4fARB(GLuint index, GLfloat x, GLfloat y, GLfloat z, GLfloat w) { CALL(glVertexAttrib4fARB, index, x, y, z, w) }
void glVertexAttrib4fv(GLuint index, const GLfloat *v) { CALL(glVertexAttrib4fv, index, v) }
void glVertexAttrib4fvARB(GLuint index, const GLfloat *v) { CALL(glVertexAttrib4fvARB, index, v) }
void glVertexAttrib4iv(GLuint index, const GLint *v) { CALL(glVertexAttrib4iv, index, v) }
void glVertexAttrib4ivARB(GLuint index, const GLint *v) { CALL(glVertexAttrib4ivARB, index, v) }
void glVertexAttrib4Nbv(GLuint index, const GLbyte *v) { CALL(glVertexAttrib4Nbv, index, v) }
void glVertexAttrib4NbvARB(GLuint index, const GLbyte *v) { CALL(glVertexAttrib4NbvARB, index, v) }
void glVertexAttrib4Niv(GLuint index, const GLint *v) { CALL(glVertexAttrib4Niv, index, v) }
void glVertexAttrib4NivARB(GLuint index, const GLint *v) { CALL(glVertexAttrib4NivARB, index, v) }
void glVertexAttrib4Nsv(GLuint index, const GLshort *v) { CALL(glVertexAttrib4Nsv, index, v) }
void glVertexAttrib4NsvARB(GLuint index, const GLshort *v) { CALL(glVertexAttrib4NsvARB, index, v) }
void glVertexAttrib4Nub(GLuint index, GLubyte x, GLubyte y, GLubyte z, GLubyte w) { CALL(glVertexAttrib4Nub, index, x, y, z, w) }
void glVertexAttrib4NubARB(GLuint index, GLubyte x, GLubyte y, GLubyte z, GLubyte w) { CALL(glVertexAttrib4NubARB, index, x, y, z, w) }
void glVertexAttrib4Nubv(GLuint index, const GLubyte *v) { CALL(glVertexAttrib4Nubv, index, v) }
void glVertexAttrib4NubvARB(GLuint index, const GLubyte *v) { CALL(glVertexAttrib4NubvARB, index, v) }
void glVertexAttrib4Nuiv(GLuint index, const GLuint *v) { CALL(glVertexAttrib4Nuiv, index, v) }
void glVertexAttrib4NuivARB(GLuint index, const GLuint *v) { CALL(glVertexAttrib4NuivARB, index, v) }
void glVertexAttrib4Nusv(GLuint index, const GLushort *v) { CALL(glVertexAttrib4Nusv, index, v) }
void glVertexAttrib4NusvARB(GLuint index, const GLushort *v) { CALL(glVertexAttrib4NusvARB, index, v) }
void glVertexAttrib4s(GLuint index, GLshort x, GLshort y, GLshort z, GLshort w) { CALL(glVertexAttrib4s, index, x, y, z, w) }
void glVertexAttrib4sARB(GLuint index, GLshort x, GLshort y, GLshort z, GLshort w) { CALL(glVertexAttrib4sARB, index, x, y, z, w) }
void glVertexAttrib4sv(GLuint index, const GLshort *v) { CALL(glVertexAttrib4sv, index, v) }
void glVertexAttrib4svARB(GLuint index, const GLshort *v) { CALL(glVertexAttrib4svARB, index, v) }
void glVertexAttrib4ubv(GLuint index, const GLubyte *v) { CALL(glVertexAttrib4ubv, index, v) }
void glVertexAttrib4ubvARB(GLuint index, const GLubyte *v) { CALL(glVertexAttrib4ubvARB, index, v) }
void glVertexAttrib4uiv(GLuint index, const GLuint *v) { CALL(glVertexAttrib4uiv, index, v) }
void glVertexAttrib4uivARB(GLuint index, const GLuint *v) { CALL(glVertexAttrib4uivARB, index, v) }
void glVertexAttrib4usv(GLuint index, const GLushort *v) { CALL(glVertexAttrib4usv, index, v) }
void glVertexAttrib4usvARB(GLuint index, const GLushort *v) { CALL(glVertexAttrib4usvARB, index, v) }
void glVertexAttribDivisor(GLuint index, GLuint divisor) { CALL(glVertexAttribDivisor, index, divisor) }
void glVertexAttribDivisorARB(GLuint index, GLuint divisor) { CALL(glVertexAttribDivisorARB, index, divisor) }
void glVertexAttribI1i(GLuint index, GLint x) { CALL(glVertexAttribI1i, index, x) }
void glVertexAttribI1iEXT(GLuint index, GLint x) { CALL(glVertexAttribI1iEXT, index, x) }
void glVertexAttribI1iv(GLuint index, const GLint *v) { CALL(glVertexAttribI1iv, index, v) }
void glVertexAttribI1ivEXT(GLuint index, const GLint *v) { CALL(glVertexAttribI1ivEXT, index, v) }
void glVertexAttribI1ui(GLuint index, GLuint x) { CALL(glVertexAttribI1ui, index, x) }
void glVertexAttribI1uiEXT(GLuint index, GLuint x) { CALL(glVertexAttribI1uiEXT, index, x) }
void glVertexAttribI1uiv(GLuint index, const GLuint *v) { CALL(glVertexAttribI1uiv, index, v) }
void glVertexAttribI1uivEXT(GLuint index, const GLuint *v) { CALL(glVertexAttribI1uivEXT, index, v) }
void glVertexAttribI2i(GLuint index, GLint x, GLint y) { CALL(glVertexAttribI2i, index, x, y) }
void glVertexAttribI2iEXT(GLuint index, GLint x, GLint y) { CALL(glVertexAttribI2iEXT, index, x, y) }
void glVertexAttribI2iv(GLuint index, const GLint *v) { CALL(glVertexAttribI2iv, index, v) }
void glVertexAttribI2ivEXT(GLuint index, const GLint *v) { CALL(glVertexAttribI2ivEXT, index, v) }
void glVertexAttribI2ui(GLuint index, GLuint x, GLuint y) { CALL(glVertexAttribI2ui, index, x, y) }
void glVertexAttribI2uiEXT(GLuint index, GLuint x, GLuint y) { CALL(glVertexAttribI2uiEXT, index, x, y) }
void glVertexAttribI2uiv(GLuint index, const GLuint *v) { CALL(glVertexAttribI2uiv, index, v) }
void glVertexAttribI2uivEXT(GLuint index, const GLuint *v) { CALL(glVertexAttribI2uivEXT, index, v) }
void glVertexAttribI3i(GLuint index, GLint x, GLint y, GLint z) { CALL(glVertexAttribI3i, index, x, y, z) }
void glVertexAttribI3iEXT(GLuint index, GLint x, GLint y, GLint z) { CALL(glVertexAttribI3iEXT, index, x, y, z) }
void glVertexAttribI3iv(GLuint index, const GLint *v) { CALL(glVertexAttribI3iv, index, v) }
void glVertexAttribI3ivEXT(GLuint index, const GLint *v) { CALL(glVertexAttribI3ivEXT, index, v) }
void glVertexAttribI3ui(GLuint index, GLuint x, GLuint y, GLuint z) { CALL(glVertexAttribI3ui, index, x, y, z) }
void glVertexAttribI3uiEXT(GLuint index, GLuint x, GLuint y, GLuint z) { CALL(glVertexAttribI3uiEXT, index, x, y, z) }
void glVertexAttribI3uiv(GLuint index, const GLuint *v) { CALL(glVertexAttribI3uiv, index, v) }
void glVertexAttribI3uivEXT(GLuint index, const GLuint *v) { CALL(glVertexAttribI3uivEXT, index, v) }
void glVertexAttribI4bv(GLuint index, const GLbyte *v) { CALL(glVertexAttribI4bv, index, v) }
void glVertexAttribI4bvEXT(GLuint index, const GLbyte *v) { CALL(glVertexAttribI4bvEXT, index, v) }
void glVertexAttribI4i(GLuint index, GLint x, GLint y, GLint z, GLint w) { CALL(glVertexAttribI4i, index, x, y, z, w) }
void glVertexAttribI4iEXT(GLuint index, GLint x, GLint y, GLint z, GLint w) { CALL(glVertexAttribI4iEXT, index, x, y, z, w) }
void glVertexAttribI4iv(GLuint index, const GLint *v) { CALL(glVertexAttribI4iv, index, v) }
void glVertexAttribI4ivEXT(GLuint index, const GLint *v) { CALL(glVertexAttribI4ivEXT, index, v) }
void glVertexAttribI4sv(GLuint index, const GLshort *v) { CALL(glVertexAttribI4sv, index, v) }
void glVertexAttribI4svEXT(GLuint index, const GLshort *v) { CALL(glVertexAttribI4svEXT, index, v) }
void glVertexAttribI4ubv(GLuint index, const GLubyte *v) { CALL(glVertexAttribI4ubv, index, v) }
void glVertexAttribI4ubvEXT(GLuint index, const GLubyte *v) { CALL(glVertexAttribI4ubvEXT, index, v) }
void glVertexAttribI4ui(GLuint index, GLuint x, GLuint y, GLuint z, GLuint w) { CALL(glVertexAttribI4ui, index, x, y, z, w) }
void glVertexAttribI4uiEXT(GLuint index, GLuint x, GLuint y, GLuint z, GLuint w) { CALL(glVertexAttribI4uiEXT, index, x, y, z, w) }
void glVertexAttribI4uiv(GLuint index, const GLuint *v) { CALL(glVertexAttribI4uiv, index, v) }
void glVertexAttribI4uivEXT(GLuint index, const GLuint *v) { CALL(glVertexAttribI4uivEXT, index, v) }
void glVertexAttribI4usv(GLuint index, const GLushort *v) { CALL(glVertexAttribI4usv, index, v) }
void glVertexAttribI4usvEXT(GLuint index, const GLushort *v) { CALL(glVertexAttribI4usvEXT, index, v) }
void glVertexAttribIPointer(GLuint index, GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glVertexAttribIPointer, index, size, type, stride, pointer) }
void glVertexAttribIPointerEXT(GLuint index, GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glVertexAttribIPointerEXT, index, size, type, stride, pointer) }
void glVertexAttribL1d(GLuint index, GLdouble x) { CALL(glVertexAttribL1d, index, x) }
void glVertexAttribL1dv(GLuint index, const GLdouble *v) { CALL(glVertexAttribL1dv, index, v) }
void glVertexAttribL2d(GLuint index, GLdouble x, GLdouble y) { CALL(glVertexAttribL2d, index, x, y) }
void glVertexAttribL2dv(GLuint index, const GLdouble *v) { CALL(glVertexAttribL2dv, index, v) }
void glVertexAttribL3d(GLuint index, GLdouble x, GLdouble y, GLdouble z) { CALL(glVertexAttribL3d, index, x, y, z) }
void glVertexAttribL3dv(GLuint index, const GLdouble *v) { CALL(glVertexAttribL3dv, index, v) }
void glVertexAttribL4d(GLuint index, GLdouble x, GLdouble y, GLdouble z, GLdouble w) { CALL(glVertexAttribL4d, index, x, y, z, w) }
void glVertexAttribL4dv(GLuint index, const GLdouble *v) { CALL(glVertexAttribL4dv, index, v) }
void glVertexAttribLPointer(GLuint index, GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glVertexAttribLPointer, index, size, type, stride, pointer) }
void glVertexAttribP1ui(GLuint index, GLenum type, GLboolean normalized, GLuint value) { CALL(glVertexAttribP1ui, index, type, normalized, value) }
void glVertexAttribP1uiv(GLuint index, GLenum type, GLboolean normalized, const GLuint *value) { CALL(glVertexAttribP1uiv, index, type, normalized, value) }
void glVertexAttribP2ui(GLuint index, GLenum type, GLboolean normalized, GLuint value) { CALL(glVertexAttribP2ui, index, type, normalized, value) }
void glVertexAttribP2uiv(GLuint index, GLenum type, GLboolean normalized, const GLuint *value) { CALL(glVertexAttribP2uiv, index, type, normalized, value) }
void glVertexAttribP3ui(GLuint index, GLenum type, GLboolean normalized, GLuint value) { CALL(glVertexAttribP3ui, index, type, normalized, value) }
void glVertexAttribP3uiv(GLuint index, GLenum type, GLboolean normalized, const GLuint *value) { CALL(glVertexAttribP3uiv, index, type, normalized, value) }
void glVertexAttribP4ui(GLuint index, GLenum type, GLboolean normalized, GLuint value) { CALL(glVertexAttribP4ui, index, type, normalized, value) }
void glVertexAttribP4uiv(GLuint index, GLenum type, GLboolean normalized, const GLuint *value) { CALL(glVertexAttribP4uiv, index, type, normalized, value) }
void glVertexAttribPointer(GLuint index, GLint size, GLenum type, GLboolean normalized, GLsizei stride, const GLvoid *pointer) { CALL(glVertexAttribPointer, index, size, type, normalized, stride, pointer) }
void glVertexAttribPointerARB(GLuint index, GLint size, GLenum type, GLboolean normalized, GLsizei stride, const GLvoid *pointer) { CALL(glVertexAttribPointerARB, index, size, type, normalized, stride, pointer) }
void glVertexBlendARB(GLint count) { CALL(glVertexBlendARB, count) }
void glVertexPointer(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glVertexPointer, size, type, stride, pointer) }
void glVertexPointSizefAPPLE(GLfloat size) { CALL(glVertexPointSizefAPPLE, size) }
void glViewport(GLint x, GLint y, GLsizei width, GLsizei height) { CALL(glViewport, x, y, width, height) }
void glViewportArrayv(GLuint first, GLsizei count, const GLfloat *v) { CALL(glViewportArrayv, first, count, v) }
void glViewportIndexedf(GLuint index, GLfloat x, GLfloat y, GLfloat w, GLfloat h) { CALL(glViewportIndexedf, index, x, y, w, h) }
void glViewportIndexedfv(GLuint index, const GLfloat *v) { CALL(glViewportIndexedfv, index, v) }
void glWaitSync(GLsync sync, GLbitfield flags, GLuint64 timeout) { CALL(glWaitSync, sync, flags, timeout) }
void glWeightbvARB(GLint size, const GLbyte *weights) { CALL(glWeightbvARB, size, weights) }
void glWeightdvARB(GLint size, const GLdouble *weights) { CALL(glWeightdvARB, size, weights) }
void glWeightfvARB(GLint size, const GLfloat *weights) { CALL(glWeightfvARB, size, weights) }
void glWeightivARB(GLint size, const GLint *weights) { CALL(glWeightivARB, size, weights) }
void glWeightPointerARB(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glWeightPointerARB, size, type, stride, pointer) }
void glWeightsvARB(GLint size, const GLshort *weights) { CALL(glWeightsvARB, size, weights) }
void glWeightubvARB(GLint size, const GLubyte *weights) { CALL(glWeightubvARB, size, weights) }
void glWeightuivARB(GLint size, const GLuint *weights) { CALL(glWeightuivARB, size, weights) }
void glWeightusvARB(GLint size, const GLushort *weights) { CALL(glWeightusvARB, size, weights) }
void glWindowPos2d(GLdouble x, GLdouble y) { CALL(glWindowPos2d, x, y) }
void glWindowPos2dARB(GLdouble x, GLdouble y) { CALL(glWindowPos2dARB, x, y) }
void glWindowPos2dv(const GLdouble *v) { CALL(glWindowPos2dv, v) }
void glWindowPos2dvARB(const GLdouble *p) { CALL(glWindowPos2dvARB, p) }
void glWindowPos2f(GLfloat x, GLfloat y) { CALL(glWindowPos2f, x, y) }
void glWindowPos2fARB(GLfloat x, GLfloat y) { CALL(glWindowPos2fARB, x, y) }
void glWindowPos2fv(const GLfloat *v) { CALL(glWindowPos2fv, v) }
void glWindowPos2fvARB(const GLfloat *p) { CALL(glWindowPos2fvARB, p) }
void glWindowPos2i(GLint x, GLint y) { CALL(glWindowPos2i, x, y) }
void glWindowPos2iARB(GLint x, GLint y) { CALL(glWindowPos2iARB, x, y) }
void glWindowPos2iv(const GLint *v) { CALL(glWindowPos2iv, v) }
void glWindowPos2ivARB(const GLint *p) { CALL(glWindowPos2ivARB, p) }
void glWindowPos2s(GLshort x, GLshort y) { CALL(glWindowPos2s, x, y) }
void glWindowPos2sARB(GLshort x, GLshort y) { CALL(glWindowPos2sARB, x, y) }
void glWindowPos2sv(const GLshort *v) { CALL(glWindowPos2sv, v) }
void glWindowPos2svARB(const GLshort *p) { CALL(glWindowPos2svARB, p) }
void glWindowPos3d(GLdouble x, GLdouble y, GLdouble z) { CALL(glWindowPos3d, x, y, z) }
void glWindowPos3dARB(GLdouble x, GLdouble y, GLdouble z) { CALL(glWindowPos3dARB, x, y, z) }
void glWindowPos3dv(const GLdouble *v) { CALL(glWindowPos3dv, v) }
void glWindowPos3dvARB(const GLdouble *p) { CALL(glWindowPos3dvARB, p) }
void glWindowPos3f(GLfloat x, GLfloat y, GLfloat z) { CALL(glWindowPos3f, x, y, z) }
void glWindowPos3fARB(GLfloat x, GLfloat y, GLfloat z) { CALL(glWindowPos3fARB, x, y, z) }
void glWindowPos3fv(const GLfloat *v) { CALL(glWindowPos3fv, v) }
void glWindowPos3fvARB(const GLfloat *p) { CALL(glWindowPos3fvARB, p) }
void glWindowPos3i(GLint x, GLint y, GLint z) { CALL(glWindowPos3i, x, y, z) }
void glWindowPos3iARB(GLint x, GLint y, GLint z) { CALL(glWindowPos3iARB, x, y, z) }
void glWindowPos3iv(const GLint *v) { CALL(glWindowPos3iv, v) }
void glWindowPos3ivARB(const GLint *p) { CALL(glWindowPos3ivARB, p) }
void glWindowPos3s(GLshort x, GLshort y, GLshort z) { CALL(glWindowPos3s, x, y, z) }
void glWindowPos3sARB(GLshort x, GLshort y, GLshort z) { CALL(glWindowPos3sARB, x, y, z) }
void glWindowPos3sv(const GLshort *v) { CALL(glWindowPos3sv, v) }
void glWindowPos3svARB(const GLshort *p) { CALL(glWindowPos3svARB, p) }
