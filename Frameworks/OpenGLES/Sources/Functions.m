// The functions of OpenGL ES: each goes on to the engine's, with the thread's context current (Engine.m). Without a context, or
// where the engine has no such function, a call does nothing and gives 0.
// Those that need more than that are in Fitted.m.
#define GLES_SILENCE_DEPRECATION 1
#import <OpenGLES/EAGL.h>
#import <OpenGLES/EAGLDrawable.h>
#import <OpenGLES/EAGLIOSurface.h>
#import <OpenGLES/ES1/gl.h>
#import <OpenGLES/ES1/glext.h>
#import <OpenGLES/ES2/gl.h>
#import <OpenGLES/ES2/glext.h>
#import <OpenGLES/ES3/gl.h>
#import <OpenGLES/ES3/glext.h>
#import <OpenGLES/OpenGLESAvailability.h>
#import <OpenGLES/gltypes.h>
#include "Engine.h"

#pragma clang diagnostic ignored "-Wdeprecated-declarations"

#define CALL(name, ...) \
    static void *function; \
    if (GLEnter(&function, #name)) { ((__typeof__(&name))function)(__VA_ARGS__); GLLeave(); }
#define RESULT(type, name, ...) \
    static void *function; \
    type result = 0; \
    if (GLEnter(&function, #name)) { result = ((__typeof__(&name))function)(__VA_ARGS__); GLLeave(); } \
    return result;

GLvoid glActiveShaderProgramEXT(GLuint pipeline, GLuint program) { CALL(glActiveShaderProgramEXT, pipeline, program) }
void glActiveTexture(GLenum texture) { CALL(glActiveTexture, texture) }
void glAlphaFunc(GLenum func, GLclampf ref) { CALL(glAlphaFunc, func, ref) }
void glAlphaFuncx(GLenum func, GLclampx ref) { CALL(glAlphaFuncx, func, ref) }
void glAttachShader(GLuint program, GLuint shader) { CALL(glAttachShader, program, shader) }
void glBeginQuery(GLenum target, GLuint id) { CALL(glBeginQuery, target, id) }
GLvoid glBeginQueryEXT(GLenum target, GLuint id) { CALL(glBeginQueryEXT, target, id) }
void glBeginTransformFeedback(GLenum primitiveMode) { CALL(glBeginTransformFeedback, primitiveMode) }
void glBindAttribLocation(GLuint program, GLuint index, const GLchar *name) { CALL(glBindAttribLocation, program, index, name) }
void glBindBuffer(GLenum target, GLuint buffer) { CALL(glBindBuffer, target, buffer) }
void glBindBufferBase(GLenum target, GLuint index, GLuint buffer) { CALL(glBindBufferBase, target, index, buffer) }
void glBindBufferRange(GLenum target, GLuint index, GLuint buffer, GLintptr offset, GLsizeiptr size) { CALL(glBindBufferRange, target, index, buffer, offset, size) }
void glBindFramebuffer(GLenum target, GLuint framebuffer) { CALL(glBindFramebuffer, target, framebuffer) }
GLvoid glBindFramebufferOES(GLenum target, GLuint framebuffer) { CALL(glBindFramebufferOES, target, framebuffer) }
GLvoid glBindProgramPipelineEXT(GLuint pipeline) { CALL(glBindProgramPipelineEXT, pipeline) }
void glBindRenderbuffer(GLenum target, GLuint renderbuffer) { CALL(glBindRenderbuffer, target, renderbuffer) }
GLvoid glBindRenderbufferOES(GLenum target, GLuint renderbuffer) { CALL(glBindRenderbufferOES, target, renderbuffer) }
void glBindSampler(GLuint unit, GLuint sampler) { CALL(glBindSampler, unit, sampler) }
void glBindTexture(GLenum target, GLuint texture) { CALL(glBindTexture, target, texture) }
void glBindTransformFeedback(GLenum target, GLuint id) { CALL(glBindTransformFeedback, target, id) }
void glBindVertexArray(GLuint array) { CALL(glBindVertexArray, array) }
GLvoid glBindVertexArrayOES(GLuint array) { CALL(glBindVertexArrayOES, array) }
void glBlendColor(GLfloat red, GLfloat green, GLfloat blue, GLfloat alpha) { CALL(glBlendColor, red, green, blue, alpha) }
void glBlendEquation(GLenum mode) { CALL(glBlendEquation, mode) }
GLvoid glBlendEquationOES(GLenum mode) { CALL(glBlendEquationOES, mode) }
void glBlendEquationSeparate(GLenum modeRGB, GLenum modeAlpha) { CALL(glBlendEquationSeparate, modeRGB, modeAlpha) }
GLvoid glBlendEquationSeparateOES(GLenum modeRGB, GLenum modeAlpha) { CALL(glBlendEquationSeparateOES, modeRGB, modeAlpha) }
void glBlendFunc(GLenum sfactor, GLenum dfactor) { CALL(glBlendFunc, sfactor, dfactor) }
void glBlendFuncSeparate(GLenum srcRGB, GLenum dstRGB, GLenum srcAlpha, GLenum dstAlpha) { CALL(glBlendFuncSeparate, srcRGB, dstRGB, srcAlpha, dstAlpha) }
GLvoid glBlendFuncSeparateOES(GLenum srcRGB, GLenum dstRGB, GLenum srcAlpha, GLenum dstAlpha) { CALL(glBlendFuncSeparateOES, srcRGB, dstRGB, srcAlpha, dstAlpha) }
void glBlitFramebuffer(GLint srcX0, GLint srcY0, GLint srcX1, GLint srcY1, GLint dstX0, GLint dstY0, GLint dstX1, GLint dstY1, GLbitfield mask, GLenum filter) { CALL(glBlitFramebuffer, srcX0, srcY0, srcX1, srcY1, dstX0, dstY0, dstX1, dstY1, mask, filter) }
void glBufferData(GLenum target, GLsizeiptr size, const GLvoid *data, GLenum usage) { CALL(glBufferData, target, size, data, usage) }
void glBufferSubData(GLenum target, GLintptr offset, GLsizeiptr size, const GLvoid *data) { CALL(glBufferSubData, target, offset, size, data) }
GLenum glCheckFramebufferStatus(GLenum target) { RESULT(GLenum, glCheckFramebufferStatus, target) }
GLenum glCheckFramebufferStatusOES(GLenum target) { RESULT(GLenum, glCheckFramebufferStatusOES, target) }
void glClear(GLbitfield mask) { CALL(glClear, mask) }
void glClearBufferfi(GLenum buffer, GLint drawbuffer, GLfloat depth, GLint stencil) { CALL(glClearBufferfi, buffer, drawbuffer, depth, stencil) }
void glClearBufferfv(GLenum buffer, GLint drawbuffer, const GLfloat *value) { CALL(glClearBufferfv, buffer, drawbuffer, value) }
void glClearBufferiv(GLenum buffer, GLint drawbuffer, const GLint *value) { CALL(glClearBufferiv, buffer, drawbuffer, value) }
void glClearBufferuiv(GLenum buffer, GLint drawbuffer, const GLuint *value) { CALL(glClearBufferuiv, buffer, drawbuffer, value) }
void glClearColor(GLclampf red, GLclampf green, GLclampf blue, GLclampf alpha) { CALL(glClearColor, red, green, blue, alpha) }
void glClearColorx(GLclampx red, GLclampx green, GLclampx blue, GLclampx alpha) { CALL(glClearColorx, red, green, blue, alpha) }
void glClearDepthf(GLclampf depth) { CALL(glClearDepthf, depth) }
void glClearDepthx(GLclampx depth) { CALL(glClearDepthx, depth) }
void glClearStencil(GLint s) { CALL(glClearStencil, s) }
void glClientActiveTexture(GLenum texture) { CALL(glClientActiveTexture, texture) }
GLenum glClientWaitSync(GLsync sync, GLbitfield flags, GLuint64 timeout) { RESULT(GLenum, glClientWaitSync, sync, flags, timeout) }
GLenum glClientWaitSyncAPPLE(GLsync sync, GLbitfield flags, GLuint64 timeout) { RESULT(GLenum, glClientWaitSyncAPPLE, sync, flags, timeout) }
void glClipPlanef(GLenum plane, const GLfloat *equation) { CALL(glClipPlanef, plane, equation) }
void glClipPlanex(GLenum plane, const GLfixed *equation) { CALL(glClipPlanex, plane, equation) }
void glColor4f(GLfloat red, GLfloat green, GLfloat blue, GLfloat alpha) { CALL(glColor4f, red, green, blue, alpha) }
void glColor4ub(GLubyte red, GLubyte green, GLubyte blue, GLubyte alpha) { CALL(glColor4ub, red, green, blue, alpha) }
void glColor4x(GLfixed red, GLfixed green, GLfixed blue, GLfixed alpha) { CALL(glColor4x, red, green, blue, alpha) }
void glColorMask(GLboolean red, GLboolean green, GLboolean blue, GLboolean alpha) { CALL(glColorMask, red, green, blue, alpha) }
void glColorPointer(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glColorPointer, size, type, stride, pointer) }
void glCompileShader(GLuint shader) { CALL(glCompileShader, shader) }
void glCompressedTexImage3D(GLenum target, GLint level, GLenum internalformat, GLsizei width, GLsizei height, GLsizei depth, GLint border, GLsizei imageSize, const GLvoid *data) { CALL(glCompressedTexImage3D, target, level, internalformat, width, height, depth, border, imageSize, data) }
void glCompressedTexSubImage3D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint zoffset, GLsizei width, GLsizei height, GLsizei depth, GLenum format, GLsizei imageSize, const GLvoid *data) { CALL(glCompressedTexSubImage3D, target, level, xoffset, yoffset, zoffset, width, height, depth, format, imageSize, data) }
void glCopyBufferSubData(GLenum readTarget, GLenum writeTarget, GLintptr readOffset, GLintptr writeOffset, GLsizeiptr size) { CALL(glCopyBufferSubData, readTarget, writeTarget, readOffset, writeOffset, size) }
void glCopyTexImage2D(GLenum target, GLint level, GLenum internalformat, GLint x, GLint y, GLsizei width, GLsizei height, GLint border) { CALL(glCopyTexImage2D, target, level, internalformat, x, y, width, height, border) }
void glCopyTexSubImage2D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint x, GLint y, GLsizei width, GLsizei height) { CALL(glCopyTexSubImage2D, target, level, xoffset, yoffset, x, y, width, height) }
void glCopyTexSubImage3D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint zoffset, GLint x, GLint y, GLsizei width, GLsizei height) { CALL(glCopyTexSubImage3D, target, level, xoffset, yoffset, zoffset, x, y, width, height) }
GLvoid glCopyTextureLevelsAPPLE(GLuint destinationTexture, GLuint sourceTexture, GLint sourceBaseLevel, GLsizei sourceLevelCount) { CALL(glCopyTextureLevelsAPPLE, destinationTexture, sourceTexture, sourceBaseLevel, sourceLevelCount) }
GLuint glCreateProgram(void) { RESULT(GLuint, glCreateProgram) }
GLuint glCreateShader(GLenum type) { RESULT(GLuint, glCreateShader, type) }
GLuint glCreateShaderProgramvEXT(GLenum type, GLsizei count, const GLchar *const *strings) { RESULT(GLuint, glCreateShaderProgramvEXT, type, count, strings) }
void glCullFace(GLenum mode) { CALL(glCullFace, mode) }
void glCurrentPaletteMatrixOES(GLuint matrixpaletteindex) { CALL(glCurrentPaletteMatrixOES, matrixpaletteindex) }
void glDeleteBuffers(GLsizei n, const GLuint *buffers) { CALL(glDeleteBuffers, n, buffers) }
void glDeleteFramebuffers(GLsizei n, const GLuint *framebuffers) { CALL(glDeleteFramebuffers, n, framebuffers) }
GLvoid glDeleteFramebuffersOES(GLsizei n, const GLuint *framebuffers) { CALL(glDeleteFramebuffersOES, n, framebuffers) }
void glDeleteProgram(GLuint program) { CALL(glDeleteProgram, program) }
GLvoid glDeleteProgramPipelinesEXT(GLsizei n, const GLuint *pipelines) { CALL(glDeleteProgramPipelinesEXT, n, pipelines) }
void glDeleteQueries(GLsizei n, const GLuint *ids) { CALL(glDeleteQueries, n, ids) }
GLvoid glDeleteQueriesEXT(GLsizei n, const GLuint *ids) { CALL(glDeleteQueriesEXT, n, ids) }
void glDeleteRenderbuffers(GLsizei n, const GLuint *renderbuffers) { CALL(glDeleteRenderbuffers, n, renderbuffers) }
GLvoid glDeleteRenderbuffersOES(GLsizei n, const GLuint *renderbuffers) { CALL(glDeleteRenderbuffersOES, n, renderbuffers) }
void glDeleteSamplers(GLsizei count, const GLuint *samplers) { CALL(glDeleteSamplers, count, samplers) }
void glDeleteShader(GLuint shader) { CALL(glDeleteShader, shader) }
void glDeleteSync(GLsync sync) { CALL(glDeleteSync, sync) }
void glDeleteSyncAPPLE(GLsync sync) { CALL(glDeleteSyncAPPLE, sync) }
void glDeleteTextures(GLsizei n, const GLuint *textures) { CALL(glDeleteTextures, n, textures) }
void glDeleteTransformFeedbacks(GLsizei n, const GLuint *ids) { CALL(glDeleteTransformFeedbacks, n, ids) }
void glDeleteVertexArrays(GLsizei n, const GLuint *arrays) { CALL(glDeleteVertexArrays, n, arrays) }
GLvoid glDeleteVertexArraysOES(GLsizei n, const GLuint *arrays) { CALL(glDeleteVertexArraysOES, n, arrays) }
void glDepthFunc(GLenum func) { CALL(glDepthFunc, func) }
void glDepthMask(GLboolean flag) { CALL(glDepthMask, flag) }
void glDepthRangef(GLclampf zNear, GLclampf zFar) { CALL(glDepthRangef, zNear, zFar) }
void glDepthRangex(GLclampx zNear, GLclampx zFar) { CALL(glDepthRangex, zNear, zFar) }
void glDetachShader(GLuint program, GLuint shader) { CALL(glDetachShader, program, shader) }
void glDisable(GLenum cap) { CALL(glDisable, cap) }
void glDisableClientState(GLenum array) { CALL(glDisableClientState, array) }
void glDisableVertexAttribArray(GLuint index) { CALL(glDisableVertexAttribArray, index) }
GLvoid glDiscardFramebufferEXT(GLenum target, GLsizei numAttachments, const GLenum *attachments) { CALL(glDiscardFramebufferEXT, target, numAttachments, attachments) }
void glDrawArrays(GLenum mode, GLint first, GLsizei count) { CALL(glDrawArrays, mode, first, count) }
void glDrawArraysInstanced(GLenum mode, GLint first, GLsizei count, GLsizei instancecount) { CALL(glDrawArraysInstanced, mode, first, count, instancecount) }
GLvoid glDrawArraysInstancedEXT(GLenum mode, GLint first, GLsizei count, GLsizei instanceCount) { CALL(glDrawArraysInstancedEXT, mode, first, count, instanceCount) }
void glDrawBuffers(GLsizei n, const GLenum *bufs) { CALL(glDrawBuffers, n, bufs) }
void glDrawElements(GLenum mode, GLsizei count, GLenum type, const GLvoid *indices) { CALL(glDrawElements, mode, count, type, indices) }
void glDrawElementsInstanced(GLenum mode, GLsizei count, GLenum type, const GLvoid *indices, GLsizei instancecount) { CALL(glDrawElementsInstanced, mode, count, type, indices, instancecount) }
GLvoid glDrawElementsInstancedEXT(GLenum mode, GLsizei count, GLenum type, const GLvoid *indices, GLsizei instanceCount) { CALL(glDrawElementsInstancedEXT, mode, count, type, indices, instanceCount) }
void glDrawRangeElements(GLenum mode, GLuint start, GLuint end, GLsizei count, GLenum type, const GLvoid *indices) { CALL(glDrawRangeElements, mode, start, end, count, type, indices) }
void glDrawTexfOES(GLfloat x, GLfloat y, GLfloat z, GLfloat width, GLfloat height) { CALL(glDrawTexfOES, x, y, z, width, height) }
void glDrawTexfvOES(const GLfloat *coords) { CALL(glDrawTexfvOES, coords) }
void glDrawTexiOES(GLint x, GLint y, GLint z, GLint width, GLint height) { CALL(glDrawTexiOES, x, y, z, width, height) }
void glDrawTexivOES(const GLint *coords) { CALL(glDrawTexivOES, coords) }
void glDrawTexsOES(GLshort x, GLshort y, GLshort z, GLshort width, GLshort height) { CALL(glDrawTexsOES, x, y, z, width, height) }
void glDrawTexsvOES(const GLshort *coords) { CALL(glDrawTexsvOES, coords) }
void glDrawTexxOES(GLfixed x, GLfixed y, GLfixed z, GLfixed width, GLfixed height) { CALL(glDrawTexxOES, x, y, z, width, height) }
void glDrawTexxvOES(const GLfixed *coords) { CALL(glDrawTexxvOES, coords) }
void glEnable(GLenum cap) { CALL(glEnable, cap) }
void glEnableClientState(GLenum array) { CALL(glEnableClientState, array) }
void glEnableVertexAttribArray(GLuint index) { CALL(glEnableVertexAttribArray, index) }
void glEndQuery(GLenum target) { CALL(glEndQuery, target) }
GLvoid glEndQueryEXT(GLenum target) { CALL(glEndQueryEXT, target) }
void glEndTransformFeedback(void) { CALL(glEndTransformFeedback) }
GLsync glFenceSync(GLenum condition, GLbitfield flags) { RESULT(GLsync, glFenceSync, condition, flags) }
GLsync glFenceSyncAPPLE(GLenum condition, GLbitfield flags) { RESULT(GLsync, glFenceSyncAPPLE, condition, flags) }
void glFinish(void) { CALL(glFinish) }
void glFlush(void) { CALL(glFlush) }
void glFlushMappedBufferRange(GLenum target, GLintptr offset, GLsizeiptr length) { CALL(glFlushMappedBufferRange, target, offset, length) }
GLvoid glFlushMappedBufferRangeEXT(GLenum target, GLintptr offset, GLsizeiptr length) { CALL(glFlushMappedBufferRangeEXT, target, offset, length) }
void glFogf(GLenum pname, GLfloat param) { CALL(glFogf, pname, param) }
void glFogfv(GLenum pname, const GLfloat *params) { CALL(glFogfv, pname, params) }
void glFogx(GLenum pname, GLfixed param) { CALL(glFogx, pname, param) }
void glFogxv(GLenum pname, const GLfixed *params) { CALL(glFogxv, pname, params) }
void glFramebufferRenderbuffer(GLenum target, GLenum attachment, GLenum renderbuffertarget, GLuint renderbuffer) { CALL(glFramebufferRenderbuffer, target, attachment, renderbuffertarget, renderbuffer) }
GLvoid glFramebufferRenderbufferOES(GLenum target, GLenum attachment, GLenum renderbuffertarget, GLuint renderbuffer) { CALL(glFramebufferRenderbufferOES, target, attachment, renderbuffertarget, renderbuffer) }
void glFramebufferTexture2D(GLenum target, GLenum attachment, GLenum textarget, GLuint texture, GLint level) { CALL(glFramebufferTexture2D, target, attachment, textarget, texture, level) }
GLvoid glFramebufferTexture2DOES(GLenum target, GLenum attachment, GLenum textarget, GLuint texture, GLint level) { CALL(glFramebufferTexture2DOES, target, attachment, textarget, texture, level) }
void glFramebufferTextureLayer(GLenum target, GLenum attachment, GLuint texture, GLint level, GLint layer) { CALL(glFramebufferTextureLayer, target, attachment, texture, level, layer) }
void glFrontFace(GLenum mode) { CALL(glFrontFace, mode) }
void glFrustumf(GLfloat left, GLfloat right, GLfloat bottom, GLfloat top, GLfloat zNear, GLfloat zFar) { CALL(glFrustumf, left, right, bottom, top, zNear, zFar) }
void glFrustumx(GLfixed left, GLfixed right, GLfixed bottom, GLfixed top, GLfixed zNear, GLfixed zFar) { CALL(glFrustumx, left, right, bottom, top, zNear, zFar) }
void glGenBuffers(GLsizei n, GLuint *buffers) { CALL(glGenBuffers, n, buffers) }
void glGenFramebuffers(GLsizei n, GLuint *framebuffers) { CALL(glGenFramebuffers, n, framebuffers) }
GLvoid glGenFramebuffersOES(GLsizei n, GLuint *framebuffers) { CALL(glGenFramebuffersOES, n, framebuffers) }
GLvoid glGenProgramPipelinesEXT(GLsizei n, GLuint *pipelines) { CALL(glGenProgramPipelinesEXT, n, pipelines) }
void glGenQueries(GLsizei n, GLuint *ids) { CALL(glGenQueries, n, ids) }
GLvoid glGenQueriesEXT(GLsizei n, GLuint *ids) { CALL(glGenQueriesEXT, n, ids) }
void glGenRenderbuffers(GLsizei n, GLuint *renderbuffers) { CALL(glGenRenderbuffers, n, renderbuffers) }
GLvoid glGenRenderbuffersOES(GLsizei n, GLuint *renderbuffers) { CALL(glGenRenderbuffersOES, n, renderbuffers) }
void glGenSamplers(GLsizei count, GLuint *samplers) { CALL(glGenSamplers, count, samplers) }
void glGenTextures(GLsizei n, GLuint *textures) { CALL(glGenTextures, n, textures) }
void glGenTransformFeedbacks(GLsizei n, GLuint *ids) { CALL(glGenTransformFeedbacks, n, ids) }
void glGenVertexArrays(GLsizei n, GLuint *arrays) { CALL(glGenVertexArrays, n, arrays) }
GLvoid glGenVertexArraysOES(GLsizei n, GLuint *arrays) { CALL(glGenVertexArraysOES, n, arrays) }
void glGenerateMipmap(GLenum target) { CALL(glGenerateMipmap, target) }
GLvoid glGenerateMipmapOES(GLenum target) { CALL(glGenerateMipmapOES, target) }
void glGetActiveAttrib(GLuint program, GLuint index, GLsizei bufsize, GLsizei *length, GLint *size, GLenum *type, GLchar *name) { CALL(glGetActiveAttrib, program, index, bufsize, length, size, type, name) }
void glGetActiveUniform(GLuint program, GLuint index, GLsizei bufsize, GLsizei *length, GLint *size, GLenum *type, GLchar *name) { CALL(glGetActiveUniform, program, index, bufsize, length, size, type, name) }
void glGetActiveUniformBlockName(GLuint program, GLuint uniformBlockIndex, GLsizei bufSize, GLsizei *length, GLchar *uniformBlockName) { CALL(glGetActiveUniformBlockName, program, uniformBlockIndex, bufSize, length, uniformBlockName) }
void glGetActiveUniformBlockiv(GLuint program, GLuint uniformBlockIndex, GLenum pname, GLint *params) { CALL(glGetActiveUniformBlockiv, program, uniformBlockIndex, pname, params) }
void glGetActiveUniformsiv(GLuint program, GLsizei uniformCount, const GLuint *uniformIndices, GLenum pname, GLint *params) { CALL(glGetActiveUniformsiv, program, uniformCount, uniformIndices, pname, params) }
void glGetAttachedShaders(GLuint program, GLsizei maxcount, GLsizei *count, GLuint *shaders) { CALL(glGetAttachedShaders, program, maxcount, count, shaders) }
int glGetAttribLocation(GLuint program, const GLchar *name) { RESULT(int, glGetAttribLocation, program, name) }
void glGetBooleanv(GLenum pname, GLboolean *params) { CALL(glGetBooleanv, pname, params) }
void glGetBufferParameteri64v(GLenum target, GLenum pname, GLint64 *params) { CALL(glGetBufferParameteri64v, target, pname, params) }
void glGetBufferParameteriv(GLenum target, GLenum pname, GLint *params) { CALL(glGetBufferParameteriv, target, pname, params) }
void glGetBufferPointerv(GLenum target, GLenum pname, GLvoid **params) { CALL(glGetBufferPointerv, target, pname, params) }
GLvoid glGetBufferPointervOES(GLenum target, GLenum pname, GLvoid **params) { CALL(glGetBufferPointervOES, target, pname, params) }
void glGetClipPlanef(GLenum pname, GLfloat *equation) { CALL(glGetClipPlanef, pname, equation) }
void glGetClipPlanex(GLenum pname, GLfixed eqn[4]) { CALL(glGetClipPlanex, pname, eqn) }
GLenum glGetError(void) { RESULT(GLenum, glGetError) }
void glGetFixedv(GLenum pname, GLfixed *params) { CALL(glGetFixedv, pname, params) }
void glGetFloatv(GLenum pname, GLfloat *params) { CALL(glGetFloatv, pname, params) }
GLint glGetFragDataLocation(GLuint program, const GLchar *name) { RESULT(GLint, glGetFragDataLocation, program, name) }
void glGetFramebufferAttachmentParameteriv(GLenum target, GLenum attachment, GLenum pname, GLint *params) { CALL(glGetFramebufferAttachmentParameteriv, target, attachment, pname, params) }
GLvoid glGetFramebufferAttachmentParameterivOES(GLenum target, GLenum attachment, GLenum pname, GLint *params) { CALL(glGetFramebufferAttachmentParameterivOES, target, attachment, pname, params) }
void glGetInteger64i_v(GLenum target, GLuint index, GLint64 *data) { CALL(glGetInteger64i_v, target, index, data) }
void glGetInteger64v(GLenum pname, GLint64 *params) { CALL(glGetInteger64v, pname, params) }
void glGetInteger64vAPPLE(GLenum pname, GLint64 *params) { CALL(glGetInteger64vAPPLE, pname, params) }
void glGetIntegeri_v(GLenum target, GLuint index, GLint *data) { CALL(glGetIntegeri_v, target, index, data) }
void glGetIntegerv(GLenum pname, GLint *params) { CALL(glGetIntegerv, pname, params) }
void glGetInternalformativ(GLenum target, GLenum internalformat, GLenum pname, GLsizei bufSize, GLint *params) { CALL(glGetInternalformativ, target, internalformat, pname, bufSize, params) }
void glGetLightfv(GLenum light, GLenum pname, GLfloat *params) { CALL(glGetLightfv, light, pname, params) }
void glGetLightxv(GLenum light, GLenum pname, GLfixed *params) { CALL(glGetLightxv, light, pname, params) }
void glGetMaterialfv(GLenum face, GLenum pname, GLfloat *params) { CALL(glGetMaterialfv, face, pname, params) }
void glGetMaterialxv(GLenum face, GLenum pname, GLfixed *params) { CALL(glGetMaterialxv, face, pname, params) }
GLvoid glGetObjectLabelEXT(GLenum type, GLuint object, GLsizei bufSize, GLsizei *length, char *label) { CALL(glGetObjectLabelEXT, type, object, bufSize, length, label) }
void glGetPointerv(GLenum pname, void **params) { CALL(glGetPointerv, pname, params) }
void glGetProgramBinary(GLuint program, GLsizei bufSize, GLsizei *length, GLenum *binaryFormat, GLvoid *binary) { CALL(glGetProgramBinary, program, bufSize, length, binaryFormat, binary) }
void glGetProgramInfoLog(GLuint program, GLsizei bufsize, GLsizei *length, GLchar *infolog) { CALL(glGetProgramInfoLog, program, bufsize, length, infolog) }
GLvoid glGetProgramPipelineInfoLogEXT(GLuint pipeline, GLsizei bufSize, GLsizei *length, GLchar *infoLog) { CALL(glGetProgramPipelineInfoLogEXT, pipeline, bufSize, length, infoLog) }
GLvoid glGetProgramPipelineivEXT(GLuint pipeline, GLenum pname, GLint *params) { CALL(glGetProgramPipelineivEXT, pipeline, pname, params) }
void glGetProgramiv(GLuint program, GLenum pname, GLint *params) { CALL(glGetProgramiv, program, pname, params) }
void glGetQueryObjectuiv(GLuint id, GLenum pname, GLuint *params) { CALL(glGetQueryObjectuiv, id, pname, params) }
GLvoid glGetQueryObjectuivEXT(GLuint id, GLenum pname, GLuint *params) { CALL(glGetQueryObjectuivEXT, id, pname, params) }
void glGetQueryiv(GLenum target, GLenum pname, GLint *params) { CALL(glGetQueryiv, target, pname, params) }
GLvoid glGetQueryivEXT(GLenum target, GLenum pname, GLint *params) { CALL(glGetQueryivEXT, target, pname, params) }
void glGetRenderbufferParameteriv(GLenum target, GLenum pname, GLint *params) { CALL(glGetRenderbufferParameteriv, target, pname, params) }
GLvoid glGetRenderbufferParameterivOES(GLenum target, GLenum pname, GLint *params) { CALL(glGetRenderbufferParameterivOES, target, pname, params) }
void glGetSamplerParameterfv(GLuint sampler, GLenum pname, GLfloat *params) { CALL(glGetSamplerParameterfv, sampler, pname, params) }
void glGetSamplerParameteriv(GLuint sampler, GLenum pname, GLint *params) { CALL(glGetSamplerParameteriv, sampler, pname, params) }
void glGetShaderInfoLog(GLuint shader, GLsizei bufsize, GLsizei *length, GLchar *infolog) { CALL(glGetShaderInfoLog, shader, bufsize, length, infolog) }
void glGetShaderPrecisionFormat(GLenum shadertype, GLenum precisiontype, GLint *range, GLint *precision) { CALL(glGetShaderPrecisionFormat, shadertype, precisiontype, range, precision) }
void glGetShaderSource(GLuint shader, GLsizei bufsize, GLsizei *length, GLchar *source) { CALL(glGetShaderSource, shader, bufsize, length, source) }
void glGetShaderiv(GLuint shader, GLenum pname, GLint *params) { CALL(glGetShaderiv, shader, pname, params) }
const GLubyte * glGetStringi(GLenum name, GLuint index) { RESULT(const GLubyte *, glGetStringi, name, index) }
void glGetSynciv(GLsync sync, GLenum pname, GLsizei bufSize, GLsizei *length, GLint *values) { CALL(glGetSynciv, sync, pname, bufSize, length, values) }
void glGetSyncivAPPLE(GLsync sync, GLenum pname, GLsizei bufSize, GLsizei *length, GLint *values) { CALL(glGetSyncivAPPLE, sync, pname, bufSize, length, values) }
void glGetTexEnvfv(GLenum env, GLenum pname, GLfloat *params) { CALL(glGetTexEnvfv, env, pname, params) }
void glGetTexEnviv(GLenum env, GLenum pname, GLint *params) { CALL(glGetTexEnviv, env, pname, params) }
void glGetTexEnvxv(GLenum env, GLenum pname, GLfixed *params) { CALL(glGetTexEnvxv, env, pname, params) }
void glGetTexParameterfv(GLenum target, GLenum pname, GLfloat *params) { CALL(glGetTexParameterfv, target, pname, params) }
void glGetTexParameteriv(GLenum target, GLenum pname, GLint *params) { CALL(glGetTexParameteriv, target, pname, params) }
void glGetTexParameterxv(GLenum target, GLenum pname, GLfixed *params) { CALL(glGetTexParameterxv, target, pname, params) }
void glGetTransformFeedbackVarying(GLuint program, GLuint index, GLsizei bufSize, GLsizei *length, GLsizei *size, GLenum *type, GLchar *name) { CALL(glGetTransformFeedbackVarying, program, index, bufSize, length, size, type, name) }
GLuint glGetUniformBlockIndex(GLuint program, const GLchar *uniformBlockName) { RESULT(GLuint, glGetUniformBlockIndex, program, uniformBlockName) }
void glGetUniformIndices(GLuint program, GLsizei uniformCount, const GLchar *const *uniformNames, GLuint *uniformIndices) { CALL(glGetUniformIndices, program, uniformCount, uniformNames, uniformIndices) }
int glGetUniformLocation(GLuint program, const GLchar *name) { RESULT(int, glGetUniformLocation, program, name) }
void glGetUniformfv(GLuint program, GLint location, GLfloat *params) { CALL(glGetUniformfv, program, location, params) }
void glGetUniformiv(GLuint program, GLint location, GLint *params) { CALL(glGetUniformiv, program, location, params) }
void glGetUniformuiv(GLuint program, GLint location, GLuint *params) { CALL(glGetUniformuiv, program, location, params) }
void glGetVertexAttribIiv(GLuint index, GLenum pname, GLint *params) { CALL(glGetVertexAttribIiv, index, pname, params) }
void glGetVertexAttribIuiv(GLuint index, GLenum pname, GLuint *params) { CALL(glGetVertexAttribIuiv, index, pname, params) }
void glGetVertexAttribPointerv(GLuint index, GLenum pname, GLvoid **pointer) { CALL(glGetVertexAttribPointerv, index, pname, pointer) }
void glGetVertexAttribfv(GLuint index, GLenum pname, GLfloat *params) { CALL(glGetVertexAttribfv, index, pname, params) }
void glGetVertexAttribiv(GLuint index, GLenum pname, GLint *params) { CALL(glGetVertexAttribiv, index, pname, params) }
void glHint(GLenum target, GLenum mode) { CALL(glHint, target, mode) }
GLvoid glInsertEventMarkerEXT(GLsizei length, const char *marker) { CALL(glInsertEventMarkerEXT, length, marker) }
void glInvalidateFramebuffer(GLenum target, GLsizei numAttachments, const GLenum *attachments) { CALL(glInvalidateFramebuffer, target, numAttachments, attachments) }
void glInvalidateSubFramebuffer(GLenum target, GLsizei numAttachments, const GLenum *attachments, GLint x, GLint y, GLsizei width, GLsizei height) { CALL(glInvalidateSubFramebuffer, target, numAttachments, attachments, x, y, width, height) }
GLboolean glIsBuffer(GLuint buffer) { RESULT(GLboolean, glIsBuffer, buffer) }
GLboolean glIsEnabled(GLenum cap) { RESULT(GLboolean, glIsEnabled, cap) }
GLboolean glIsFramebuffer(GLuint framebuffer) { RESULT(GLboolean, glIsFramebuffer, framebuffer) }
GLboolean glIsFramebufferOES(GLuint framebuffer) { RESULT(GLboolean, glIsFramebufferOES, framebuffer) }
GLboolean glIsProgram(GLuint program) { RESULT(GLboolean, glIsProgram, program) }
GLboolean glIsProgramPipelineEXT(GLuint pipeline) { RESULT(GLboolean, glIsProgramPipelineEXT, pipeline) }
GLboolean glIsQuery(GLuint id) { RESULT(GLboolean, glIsQuery, id) }
GLboolean glIsQueryEXT(GLuint id) { RESULT(GLboolean, glIsQueryEXT, id) }
GLboolean glIsRenderbuffer(GLuint renderbuffer) { RESULT(GLboolean, glIsRenderbuffer, renderbuffer) }
GLboolean glIsRenderbufferOES(GLuint renderbuffer) { RESULT(GLboolean, glIsRenderbufferOES, renderbuffer) }
GLboolean glIsSampler(GLuint sampler) { RESULT(GLboolean, glIsSampler, sampler) }
GLboolean glIsShader(GLuint shader) { RESULT(GLboolean, glIsShader, shader) }
GLboolean glIsSync(GLsync sync) { RESULT(GLboolean, glIsSync, sync) }
GLboolean glIsSyncAPPLE(GLsync sync) { RESULT(GLboolean, glIsSyncAPPLE, sync) }
GLboolean glIsTexture(GLuint texture) { RESULT(GLboolean, glIsTexture, texture) }
GLboolean glIsTransformFeedback(GLuint id) { RESULT(GLboolean, glIsTransformFeedback, id) }
GLboolean glIsVertexArray(GLuint array) { RESULT(GLboolean, glIsVertexArray, array) }
GLboolean glIsVertexArrayOES(GLuint array) { RESULT(GLboolean, glIsVertexArrayOES, array) }
GLvoid glLabelObjectEXT(GLenum type, GLuint object, GLsizei length, const char *label) { CALL(glLabelObjectEXT, type, object, length, label) }
void glLightModelf(GLenum pname, GLfloat param) { CALL(glLightModelf, pname, param) }
void glLightModelfv(GLenum pname, const GLfloat *params) { CALL(glLightModelfv, pname, params) }
void glLightModelx(GLenum pname, GLfixed param) { CALL(glLightModelx, pname, param) }
void glLightModelxv(GLenum pname, const GLfixed *params) { CALL(glLightModelxv, pname, params) }
void glLightf(GLenum light, GLenum pname, GLfloat param) { CALL(glLightf, light, pname, param) }
void glLightfv(GLenum light, GLenum pname, const GLfloat *params) { CALL(glLightfv, light, pname, params) }
void glLightx(GLenum light, GLenum pname, GLfixed param) { CALL(glLightx, light, pname, param) }
void glLightxv(GLenum light, GLenum pname, const GLfixed *params) { CALL(glLightxv, light, pname, params) }
void glLineWidth(GLfloat width) { CALL(glLineWidth, width) }
void glLineWidthx(GLfixed width) { CALL(glLineWidthx, width) }
void glLinkProgram(GLuint program) { CALL(glLinkProgram, program) }
void glLoadIdentity(void) { CALL(glLoadIdentity) }
void glLoadMatrixf(const GLfloat *m) { CALL(glLoadMatrixf, m) }
void glLoadMatrixx(const GLfixed *m) { CALL(glLoadMatrixx, m) }
void glLoadPaletteFromModelViewMatrixOES(void) { CALL(glLoadPaletteFromModelViewMatrixOES) }
void glLogicOp(GLenum opcode) { CALL(glLogicOp, opcode) }
GLvoid * glMapBufferOES(GLenum target, GLenum access) { RESULT(GLvoid *, glMapBufferOES, target, access) }
GLvoid * glMapBufferRange(GLenum target, GLintptr offset, GLsizeiptr length, GLbitfield access) { RESULT(GLvoid *, glMapBufferRange, target, offset, length, access) }
GLvoid * glMapBufferRangeEXT(GLenum target, GLintptr offset, GLsizeiptr length, GLbitfield access) { RESULT(GLvoid *, glMapBufferRangeEXT, target, offset, length, access) }
void glMaterialf(GLenum face, GLenum pname, GLfloat param) { CALL(glMaterialf, face, pname, param) }
void glMaterialfv(GLenum face, GLenum pname, const GLfloat *params) { CALL(glMaterialfv, face, pname, params) }
void glMaterialx(GLenum face, GLenum pname, GLfixed param) { CALL(glMaterialx, face, pname, param) }
void glMaterialxv(GLenum face, GLenum pname, const GLfixed *params) { CALL(glMaterialxv, face, pname, params) }
void glMatrixIndexPointerOES(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glMatrixIndexPointerOES, size, type, stride, pointer) }
void glMatrixMode(GLenum mode) { CALL(glMatrixMode, mode) }
void glMultMatrixf(const GLfloat *m) { CALL(glMultMatrixf, m) }
void glMultMatrixx(const GLfixed *m) { CALL(glMultMatrixx, m) }
void glMultiTexCoord4f(GLenum target, GLfloat s, GLfloat t, GLfloat r, GLfloat q) { CALL(glMultiTexCoord4f, target, s, t, r, q) }
void glMultiTexCoord4x(GLenum target, GLfixed s, GLfixed t, GLfixed r, GLfixed q) { CALL(glMultiTexCoord4x, target, s, t, r, q) }
void glNormal3f(GLfloat nx, GLfloat ny, GLfloat nz) { CALL(glNormal3f, nx, ny, nz) }
void glNormal3x(GLfixed nx, GLfixed ny, GLfixed nz) { CALL(glNormal3x, nx, ny, nz) }
void glNormalPointer(GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glNormalPointer, type, stride, pointer) }
void glOrthof(GLfloat left, GLfloat right, GLfloat bottom, GLfloat top, GLfloat zNear, GLfloat zFar) { CALL(glOrthof, left, right, bottom, top, zNear, zFar) }
void glOrthox(GLfixed left, GLfixed right, GLfixed bottom, GLfixed top, GLfixed zNear, GLfixed zFar) { CALL(glOrthox, left, right, bottom, top, zNear, zFar) }
void glPauseTransformFeedback(void) { CALL(glPauseTransformFeedback) }
void glPixelStorei(GLenum pname, GLint param) { CALL(glPixelStorei, pname, param) }
void glPointParameterf(GLenum pname, GLfloat param) { CALL(glPointParameterf, pname, param) }
void glPointParameterfv(GLenum pname, const GLfloat *params) { CALL(glPointParameterfv, pname, params) }
void glPointParameterx(GLenum pname, GLfixed param) { CALL(glPointParameterx, pname, param) }
void glPointParameterxv(GLenum pname, const GLfixed *params) { CALL(glPointParameterxv, pname, params) }
void glPointSize(GLfloat size) { CALL(glPointSize, size) }
void glPointSizePointerOES(GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glPointSizePointerOES, type, stride, pointer) }
void glPointSizex(GLfixed size) { CALL(glPointSizex, size) }
void glPolygonOffset(GLfloat factor, GLfloat units) { CALL(glPolygonOffset, factor, units) }
void glPolygonOffsetx(GLfixed factor, GLfixed units) { CALL(glPolygonOffsetx, factor, units) }
GLvoid glPopGroupMarkerEXT(void) { CALL(glPopGroupMarkerEXT) }
void glPopMatrix(void) { CALL(glPopMatrix) }
void glProgramBinary(GLuint program, GLenum binaryFormat, const GLvoid *binary, GLsizei length) { CALL(glProgramBinary, program, binaryFormat, binary, length) }
void glProgramParameteri(GLuint program, GLenum pname, GLint value) { CALL(glProgramParameteri, program, pname, value) }
GLvoid glProgramParameteriEXT(GLuint program, GLenum pname, GLint value) { CALL(glProgramParameteriEXT, program, pname, value) }
GLvoid glProgramUniform1fEXT(GLuint program, GLint location, GLfloat x) { CALL(glProgramUniform1fEXT, program, location, x) }
GLvoid glProgramUniform1fvEXT(GLuint program, GLint location, GLsizei count, const GLfloat *value) { CALL(glProgramUniform1fvEXT, program, location, count, value) }
GLvoid glProgramUniform1iEXT(GLuint program, GLint location, GLint x) { CALL(glProgramUniform1iEXT, program, location, x) }
GLvoid glProgramUniform1ivEXT(GLuint program, GLint location, GLsizei count, const GLint *value) { CALL(glProgramUniform1ivEXT, program, location, count, value) }
GLvoid glProgramUniform1uiEXT(GLuint program, GLint location, GLuint x) { CALL(glProgramUniform1uiEXT, program, location, x) }
GLvoid glProgramUniform1uivEXT(GLuint program, GLint location, GLsizei count, const GLuint *value) { CALL(glProgramUniform1uivEXT, program, location, count, value) }
GLvoid glProgramUniform2fEXT(GLuint program, GLint location, GLfloat x, GLfloat y) { CALL(glProgramUniform2fEXT, program, location, x, y) }
GLvoid glProgramUniform2fvEXT(GLuint program, GLint location, GLsizei count, const GLfloat *value) { CALL(glProgramUniform2fvEXT, program, location, count, value) }
GLvoid glProgramUniform2iEXT(GLuint program, GLint location, GLint x, GLint y) { CALL(glProgramUniform2iEXT, program, location, x, y) }
GLvoid glProgramUniform2ivEXT(GLuint program, GLint location, GLsizei count, const GLint *value) { CALL(glProgramUniform2ivEXT, program, location, count, value) }
GLvoid glProgramUniform2uiEXT(GLuint program, GLint location, GLuint x, GLuint y) { CALL(glProgramUniform2uiEXT, program, location, x, y) }
GLvoid glProgramUniform2uivEXT(GLuint program, GLint location, GLsizei count, const GLuint *value) { CALL(glProgramUniform2uivEXT, program, location, count, value) }
GLvoid glProgramUniform3fEXT(GLuint program, GLint location, GLfloat x, GLfloat y, GLfloat z) { CALL(glProgramUniform3fEXT, program, location, x, y, z) }
GLvoid glProgramUniform3fvEXT(GLuint program, GLint location, GLsizei count, const GLfloat *value) { CALL(glProgramUniform3fvEXT, program, location, count, value) }
GLvoid glProgramUniform3iEXT(GLuint program, GLint location, GLint x, GLint y, GLint z) { CALL(glProgramUniform3iEXT, program, location, x, y, z) }
GLvoid glProgramUniform3ivEXT(GLuint program, GLint location, GLsizei count, const GLint *value) { CALL(glProgramUniform3ivEXT, program, location, count, value) }
GLvoid glProgramUniform3uiEXT(GLuint program, GLint location, GLuint x, GLuint y, GLuint z) { CALL(glProgramUniform3uiEXT, program, location, x, y, z) }
GLvoid glProgramUniform3uivEXT(GLuint program, GLint location, GLsizei count, const GLuint *value) { CALL(glProgramUniform3uivEXT, program, location, count, value) }
GLvoid glProgramUniform4fEXT(GLuint program, GLint location, GLfloat x, GLfloat y, GLfloat z, GLfloat w) { CALL(glProgramUniform4fEXT, program, location, x, y, z, w) }
GLvoid glProgramUniform4fvEXT(GLuint program, GLint location, GLsizei count, const GLfloat *value) { CALL(glProgramUniform4fvEXT, program, location, count, value) }
GLvoid glProgramUniform4iEXT(GLuint program, GLint location, GLint x, GLint y, GLint z, GLint w) { CALL(glProgramUniform4iEXT, program, location, x, y, z, w) }
GLvoid glProgramUniform4ivEXT(GLuint program, GLint location, GLsizei count, const GLint *value) { CALL(glProgramUniform4ivEXT, program, location, count, value) }
GLvoid glProgramUniform4uiEXT(GLuint program, GLint location, GLuint x, GLuint y, GLuint z, GLuint w) { CALL(glProgramUniform4uiEXT, program, location, x, y, z, w) }
GLvoid glProgramUniform4uivEXT(GLuint program, GLint location, GLsizei count, const GLuint *value) { CALL(glProgramUniform4uivEXT, program, location, count, value) }
GLvoid glProgramUniformMatrix2fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix2fvEXT, program, location, count, transpose, value) }
GLvoid glProgramUniformMatrix2x3fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix2x3fvEXT, program, location, count, transpose, value) }
GLvoid glProgramUniformMatrix2x4fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix2x4fvEXT, program, location, count, transpose, value) }
GLvoid glProgramUniformMatrix3fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix3fvEXT, program, location, count, transpose, value) }
GLvoid glProgramUniformMatrix3x2fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix3x2fvEXT, program, location, count, transpose, value) }
GLvoid glProgramUniformMatrix3x4fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix3x4fvEXT, program, location, count, transpose, value) }
GLvoid glProgramUniformMatrix4fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix4fvEXT, program, location, count, transpose, value) }
GLvoid glProgramUniformMatrix4x2fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix4x2fvEXT, program, location, count, transpose, value) }
GLvoid glProgramUniformMatrix4x3fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glProgramUniformMatrix4x3fvEXT, program, location, count, transpose, value) }
GLvoid glPushGroupMarkerEXT(GLsizei length, const char *marker) { CALL(glPushGroupMarkerEXT, length, marker) }
void glPushMatrix(void) { CALL(glPushMatrix) }
void glReadBuffer(GLenum mode) { CALL(glReadBuffer, mode) }
void glReadPixels(GLint x, GLint y, GLsizei width, GLsizei height, GLenum format, GLenum type, GLvoid *pixels) { CALL(glReadPixels, x, y, width, height, format, type, pixels) }
void glReleaseShaderCompiler(void) { CALL(glReleaseShaderCompiler) }
void glRenderbufferStorage(GLenum target, GLenum internalformat, GLsizei width, GLsizei height) { CALL(glRenderbufferStorage, target, internalformat, width, height) }
void glRenderbufferStorageMultisample(GLenum target, GLsizei samples, GLenum internalformat, GLsizei width, GLsizei height) { CALL(glRenderbufferStorageMultisample, target, samples, internalformat, width, height) }
GLvoid glRenderbufferStorageOES(GLenum target, GLenum internalformat, GLsizei width, GLsizei height) { CALL(glRenderbufferStorageOES, target, internalformat, width, height) }
void glResumeTransformFeedback(void) { CALL(glResumeTransformFeedback) }
void glRotatef(GLfloat angle, GLfloat x, GLfloat y, GLfloat z) { CALL(glRotatef, angle, x, y, z) }
void glRotatex(GLfixed angle, GLfixed x, GLfixed y, GLfixed z) { CALL(glRotatex, angle, x, y, z) }
void glSampleCoverage(GLclampf value, GLboolean invert) { CALL(glSampleCoverage, value, invert) }
void glSampleCoveragex(GLclampx value, GLboolean invert) { CALL(glSampleCoveragex, value, invert) }
void glSamplerParameterf(GLuint sampler, GLenum pname, GLfloat param) { CALL(glSamplerParameterf, sampler, pname, param) }
void glSamplerParameterfv(GLuint sampler, GLenum pname, const GLfloat *param) { CALL(glSamplerParameterfv, sampler, pname, param) }
void glSamplerParameteri(GLuint sampler, GLenum pname, GLint param) { CALL(glSamplerParameteri, sampler, pname, param) }
void glSamplerParameteriv(GLuint sampler, GLenum pname, const GLint *param) { CALL(glSamplerParameteriv, sampler, pname, param) }
void glScalef(GLfloat x, GLfloat y, GLfloat z) { CALL(glScalef, x, y, z) }
void glScalex(GLfixed x, GLfixed y, GLfixed z) { CALL(glScalex, x, y, z) }
void glScissor(GLint x, GLint y, GLsizei width, GLsizei height) { CALL(glScissor, x, y, width, height) }
void glShadeModel(GLenum mode) { CALL(glShadeModel, mode) }
void glShaderBinary(GLsizei n, const GLuint *shaders, GLenum binaryformat, const GLvoid *binary, GLsizei length) { CALL(glShaderBinary, n, shaders, binaryformat, binary, length) }
void glStencilFunc(GLenum func, GLint ref, GLuint mask) { CALL(glStencilFunc, func, ref, mask) }
void glStencilFuncSeparate(GLenum face, GLenum func, GLint ref, GLuint mask) { CALL(glStencilFuncSeparate, face, func, ref, mask) }
void glStencilMask(GLuint mask) { CALL(glStencilMask, mask) }
void glStencilMaskSeparate(GLenum face, GLuint mask) { CALL(glStencilMaskSeparate, face, mask) }
void glStencilOp(GLenum fail, GLenum zfail, GLenum zpass) { CALL(glStencilOp, fail, zfail, zpass) }
void glStencilOpSeparate(GLenum face, GLenum fail, GLenum zfail, GLenum zpass) { CALL(glStencilOpSeparate, face, fail, zfail, zpass) }
void glTexCoordPointer(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glTexCoordPointer, size, type, stride, pointer) }
void glTexEnvf(GLenum target, GLenum pname, GLfloat param) { CALL(glTexEnvf, target, pname, param) }
void glTexEnvfv(GLenum target, GLenum pname, const GLfloat *params) { CALL(glTexEnvfv, target, pname, params) }
void glTexEnvi(GLenum target, GLenum pname, GLint param) { CALL(glTexEnvi, target, pname, param) }
void glTexEnviv(GLenum target, GLenum pname, const GLint *params) { CALL(glTexEnviv, target, pname, params) }
void glTexEnvx(GLenum target, GLenum pname, GLfixed param) { CALL(glTexEnvx, target, pname, param) }
void glTexEnvxv(GLenum target, GLenum pname, const GLfixed *params) { CALL(glTexEnvxv, target, pname, params) }
void glTexImage2D(GLenum target, GLint level, GLint internalformat, GLsizei width, GLsizei height, GLint border, GLenum format, GLenum type, const GLvoid *pixels) { CALL(glTexImage2D, target, level, internalformat, width, height, border, format, type, pixels) }
void glTexImage3D(GLenum target, GLint level, GLint internalformat, GLsizei width, GLsizei height, GLsizei depth, GLint border, GLenum format, GLenum type, const GLvoid *pixels) { CALL(glTexImage3D, target, level, internalformat, width, height, depth, border, format, type, pixels) }
void glTexParameterf(GLenum target, GLenum pname, GLfloat param) { CALL(glTexParameterf, target, pname, param) }
void glTexParameterfv(GLenum target, GLenum pname, const GLfloat *params) { CALL(glTexParameterfv, target, pname, params) }
void glTexParameteri(GLenum target, GLenum pname, GLint param) { CALL(glTexParameteri, target, pname, param) }
void glTexParameteriv(GLenum target, GLenum pname, const GLint *params) { CALL(glTexParameteriv, target, pname, params) }
void glTexParameterx(GLenum target, GLenum pname, GLfixed param) { CALL(glTexParameterx, target, pname, param) }
void glTexParameterxv(GLenum target, GLenum pname, const GLfixed *params) { CALL(glTexParameterxv, target, pname, params) }
void glTexStorage3D(GLenum target, GLsizei levels, GLenum internalformat, GLsizei width, GLsizei height, GLsizei depth) { CALL(glTexStorage3D, target, levels, internalformat, width, height, depth) }
void glTexSubImage2D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLsizei width, GLsizei height, GLenum format, GLenum type, const GLvoid *pixels) { CALL(glTexSubImage2D, target, level, xoffset, yoffset, width, height, format, type, pixels) }
void glTexSubImage3D(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint zoffset, GLsizei width, GLsizei height, GLsizei depth, GLenum format, GLenum type, const GLvoid *pixels) { CALL(glTexSubImage3D, target, level, xoffset, yoffset, zoffset, width, height, depth, format, type, pixels) }
void glTransformFeedbackVaryings(GLuint program, GLsizei count, const GLchar *const *varyings, GLenum bufferMode) { CALL(glTransformFeedbackVaryings, program, count, varyings, bufferMode) }
void glTranslatef(GLfloat x, GLfloat y, GLfloat z) { CALL(glTranslatef, x, y, z) }
void glTranslatex(GLfixed x, GLfixed y, GLfixed z) { CALL(glTranslatex, x, y, z) }
void glUniform1f(GLint location, GLfloat x) { CALL(glUniform1f, location, x) }
void glUniform1fv(GLint location, GLsizei count, const GLfloat *v) { CALL(glUniform1fv, location, count, v) }
void glUniform1i(GLint location, GLint x) { CALL(glUniform1i, location, x) }
void glUniform1iv(GLint location, GLsizei count, const GLint *v) { CALL(glUniform1iv, location, count, v) }
void glUniform1ui(GLint location, GLuint v0) { CALL(glUniform1ui, location, v0) }
void glUniform1uiv(GLint location, GLsizei count, const GLuint *value) { CALL(glUniform1uiv, location, count, value) }
void glUniform2f(GLint location, GLfloat x, GLfloat y) { CALL(glUniform2f, location, x, y) }
void glUniform2fv(GLint location, GLsizei count, const GLfloat *v) { CALL(glUniform2fv, location, count, v) }
void glUniform2i(GLint location, GLint x, GLint y) { CALL(glUniform2i, location, x, y) }
void glUniform2iv(GLint location, GLsizei count, const GLint *v) { CALL(glUniform2iv, location, count, v) }
void glUniform2ui(GLint location, GLuint v0, GLuint v1) { CALL(glUniform2ui, location, v0, v1) }
void glUniform2uiv(GLint location, GLsizei count, const GLuint *value) { CALL(glUniform2uiv, location, count, value) }
void glUniform3f(GLint location, GLfloat x, GLfloat y, GLfloat z) { CALL(glUniform3f, location, x, y, z) }
void glUniform3fv(GLint location, GLsizei count, const GLfloat *v) { CALL(glUniform3fv, location, count, v) }
void glUniform3i(GLint location, GLint x, GLint y, GLint z) { CALL(glUniform3i, location, x, y, z) }
void glUniform3iv(GLint location, GLsizei count, const GLint *v) { CALL(glUniform3iv, location, count, v) }
void glUniform3ui(GLint location, GLuint v0, GLuint v1, GLuint v2) { CALL(glUniform3ui, location, v0, v1, v2) }
void glUniform3uiv(GLint location, GLsizei count, const GLuint *value) { CALL(glUniform3uiv, location, count, value) }
void glUniform4f(GLint location, GLfloat x, GLfloat y, GLfloat z, GLfloat w) { CALL(glUniform4f, location, x, y, z, w) }
void glUniform4fv(GLint location, GLsizei count, const GLfloat *v) { CALL(glUniform4fv, location, count, v) }
void glUniform4i(GLint location, GLint x, GLint y, GLint z, GLint w) { CALL(glUniform4i, location, x, y, z, w) }
void glUniform4iv(GLint location, GLsizei count, const GLint *v) { CALL(glUniform4iv, location, count, v) }
void glUniform4ui(GLint location, GLuint v0, GLuint v1, GLuint v2, GLuint v3) { CALL(glUniform4ui, location, v0, v1, v2, v3) }
void glUniform4uiv(GLint location, GLsizei count, const GLuint *value) { CALL(glUniform4uiv, location, count, value) }
void glUniformBlockBinding(GLuint program, GLuint uniformBlockIndex, GLuint uniformBlockBinding) { CALL(glUniformBlockBinding, program, uniformBlockIndex, uniformBlockBinding) }
void glUniformMatrix2fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix2fv, location, count, transpose, value) }
void glUniformMatrix2x3fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix2x3fv, location, count, transpose, value) }
void glUniformMatrix2x4fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix2x4fv, location, count, transpose, value) }
void glUniformMatrix3fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix3fv, location, count, transpose, value) }
void glUniformMatrix3x2fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix3x2fv, location, count, transpose, value) }
void glUniformMatrix3x4fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix3x4fv, location, count, transpose, value) }
void glUniformMatrix4fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix4fv, location, count, transpose, value) }
void glUniformMatrix4x2fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix4x2fv, location, count, transpose, value) }
void glUniformMatrix4x3fv(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { CALL(glUniformMatrix4x3fv, location, count, transpose, value) }
GLboolean glUnmapBuffer(GLenum target) { RESULT(GLboolean, glUnmapBuffer, target) }
GLboolean glUnmapBufferOES(GLenum target) { RESULT(GLboolean, glUnmapBufferOES, target) }
void glUseProgram(GLuint program) { CALL(glUseProgram, program) }
GLvoid glUseProgramStagesEXT(GLuint pipeline, GLbitfield stages, GLuint program) { CALL(glUseProgramStagesEXT, pipeline, stages, program) }
void glValidateProgram(GLuint program) { CALL(glValidateProgram, program) }
GLvoid glValidateProgramPipelineEXT(GLuint pipeline) { CALL(glValidateProgramPipelineEXT, pipeline) }
void glVertexAttrib1f(GLuint indx, GLfloat x) { CALL(glVertexAttrib1f, indx, x) }
void glVertexAttrib1fv(GLuint indx, const GLfloat *values) { CALL(glVertexAttrib1fv, indx, values) }
void glVertexAttrib2f(GLuint indx, GLfloat x, GLfloat y) { CALL(glVertexAttrib2f, indx, x, y) }
void glVertexAttrib2fv(GLuint indx, const GLfloat *values) { CALL(glVertexAttrib2fv, indx, values) }
void glVertexAttrib3f(GLuint indx, GLfloat x, GLfloat y, GLfloat z) { CALL(glVertexAttrib3f, indx, x, y, z) }
void glVertexAttrib3fv(GLuint indx, const GLfloat *values) { CALL(glVertexAttrib3fv, indx, values) }
void glVertexAttrib4f(GLuint indx, GLfloat x, GLfloat y, GLfloat z, GLfloat w) { CALL(glVertexAttrib4f, indx, x, y, z, w) }
void glVertexAttrib4fv(GLuint indx, const GLfloat *values) { CALL(glVertexAttrib4fv, indx, values) }
void glVertexAttribDivisor(GLuint index, GLuint divisor) { CALL(glVertexAttribDivisor, index, divisor) }
GLvoid glVertexAttribDivisorEXT(GLuint index, GLuint divisor) { CALL(glVertexAttribDivisorEXT, index, divisor) }
void glVertexAttribI4i(GLuint index, GLint x, GLint y, GLint z, GLint w) { CALL(glVertexAttribI4i, index, x, y, z, w) }
void glVertexAttribI4iv(GLuint index, const GLint *v) { CALL(glVertexAttribI4iv, index, v) }
void glVertexAttribI4ui(GLuint index, GLuint x, GLuint y, GLuint z, GLuint w) { CALL(glVertexAttribI4ui, index, x, y, z, w) }
void glVertexAttribI4uiv(GLuint index, const GLuint *v) { CALL(glVertexAttribI4uiv, index, v) }
void glVertexAttribIPointer(GLuint index, GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glVertexAttribIPointer, index, size, type, stride, pointer) }
void glVertexAttribPointer(GLuint indx, GLint size, GLenum type, GLboolean normalized, GLsizei stride, const GLvoid *ptr) { CALL(glVertexAttribPointer, indx, size, type, normalized, stride, ptr) }
void glVertexPointer(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glVertexPointer, size, type, stride, pointer) }
void glViewport(GLint x, GLint y, GLsizei width, GLsizei height) { CALL(glViewport, x, y, width, height) }
void glWaitSync(GLsync sync, GLbitfield flags, GLuint64 timeout) { CALL(glWaitSync, sync, flags, timeout) }
void glWaitSyncAPPLE(GLsync sync, GLbitfield flags, GLuint64 timeout) { CALL(glWaitSyncAPPLE, sync, flags, timeout) }
void glWeightPointerOES(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { CALL(glWeightPointerOES, size, type, stride, pointer) }
