// Placeholder bodies for what OpenGL declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <OpenGL/gl.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "OpenGL: %s is not implemented\n", name);
    abort();
}

void glActiveStencilFaceEXT(GLenum face) { Stop(__func__); }
void glActiveTextureARB(GLenum texture) { Stop(__func__); }
void glAttachObjectARB(GLhandleARB containerObj, GLhandleARB obj) { Stop(__func__); }
void glBeginConditionalRenderNV(GLuint id, GLenum mode) { Stop(__func__); }
void glBeginQueryARB(GLenum target, GLuint id) { Stop(__func__); }
void glBeginTransformFeedbackEXT(GLenum primitiveMode) { Stop(__func__); }
void glBindAttribLocationARB(GLhandleARB programObj, GLuint index, const GLcharARB *name) { Stop(__func__); }
void glBindBufferARB(GLenum target, GLuint buffer) { Stop(__func__); }
void glBindBufferBaseEXT(GLenum target, GLuint index, GLuint buffer) { Stop(__func__); }
void glBindBufferOffsetEXT(GLenum target, GLuint index, GLuint buffer, GLintptr offset) { Stop(__func__); }
void glBindBufferRangeEXT(GLenum target, GLuint index, GLuint buffer, GLintptr offset, GLsizeiptr size) { Stop(__func__); }
void glBindFragDataLocationEXT(GLuint program, GLuint colorNumber, const GLchar *name) { Stop(__func__); }
void glBindFramebuffer(GLenum target, GLuint framebuffer) { Stop(__func__); }
void glBindFramebufferEXT(GLenum target, GLuint framebuffer) { Stop(__func__); }
void glBindProgramARB(GLenum target, GLuint program) { Stop(__func__); }
void glBindRenderbuffer(GLenum target, GLuint renderbuffer) { Stop(__func__); }
void glBindRenderbufferEXT(GLenum target, GLuint renderbuffer) { Stop(__func__); }
void glBindVertexArrayAPPLE(GLuint id) { Stop(__func__); }
void glBlendColorEXT(GLclampf red, GLclampf green, GLclampf blue, GLclampf alpha) { Stop(__func__); }
void glBlendEquationEXT(GLenum mode) { Stop(__func__); }
void glBlendEquationSeparateATI(GLenum equationRGB, GLenum equationAlpha) { Stop(__func__); }
void glBlendEquationSeparateEXT(GLenum modeRGB, GLenum modeAlpha) { Stop(__func__); }
void glBlendFuncSeparateEXT(GLenum sfactorRGB, GLenum dfactorRGB, GLenum sfactorAlpha, GLenum dfactorAlpha) { Stop(__func__); }
void glBlitFramebuffer(GLint srcX0, GLint srcY0, GLint srcX1, GLint srcY1, GLint dstX0, GLint dstY0, GLint dstX1, GLint dstY1, GLbitfield mask, GLenum filter) { Stop(__func__); }
void glBlitFramebufferEXT(GLint srcX0, GLint srcY0, GLint srcX1, GLint srcY1, GLint dstX0, GLint dstY0, GLint dstX1, GLint dstY1, GLbitfield mask, GLenum filter) { Stop(__func__); }
void glBufferDataARB(GLenum target, GLsizeiptrARB size, const GLvoid *data, GLenum usage) { Stop(__func__); }
void glBufferParameteriAPPLE(GLenum target, GLenum pname, GLint param) { Stop(__func__); }
void glBufferSubDataARB(GLenum target, GLintptrARB offset, GLsizeiptrARB size, const GLvoid *data) { Stop(__func__); }
GLenum glCheckFramebufferStatus(GLenum target) { Stop(__func__); }
GLenum glCheckFramebufferStatusEXT(GLenum target) { Stop(__func__); }
void glClampColorARB(GLenum target, GLenum clamp) { Stop(__func__); }
void glClearColorIiEXT(GLint r, GLint g, GLint b, GLint a) { Stop(__func__); }
void glClearColorIuiEXT(GLuint r, GLuint g, GLuint b, GLuint a) { Stop(__func__); }
void glClientActiveTextureARB(GLenum texture) { Stop(__func__); }
GLenum glClientWaitSync(GLsync sync, GLbitfield flags, GLuint64 timeout) { Stop(__func__); }
void glColorMaskIndexedEXT(GLuint index, GLboolean r, GLboolean g, GLboolean b, GLboolean a) { Stop(__func__); }
void glCompileShaderARB(GLhandleARB shaderObj) { Stop(__func__); }
void glCompressedTexImage1DARB(GLenum target, GLint level, GLenum internalformat, GLsizei width, GLint border, GLsizei imageSize, const GLvoid *data) { Stop(__func__); }
void glCompressedTexImage2DARB(GLenum target, GLint level, GLenum internalformat, GLsizei width, GLsizei height, GLint border, GLsizei imageSize, const GLvoid *data) { Stop(__func__); }
void glCompressedTexImage3DARB(GLenum target, GLint level, GLenum internalformat, GLsizei width, GLsizei height, GLsizei depth, GLint border, GLsizei imageSize, const GLvoid *data) { Stop(__func__); }
void glCompressedTexSubImage1DARB(GLenum target, GLint level, GLint xoffset, GLsizei width, GLenum format, GLsizei imageSize, const GLvoid *data) { Stop(__func__); }
void glCompressedTexSubImage2DARB(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLsizei width, GLsizei height, GLenum format, GLsizei imageSize, const GLvoid *data) { Stop(__func__); }
void glCompressedTexSubImage3DARB(GLenum target, GLint level, GLint xoffset, GLint yoffset, GLint zoffset, GLsizei width, GLsizei height, GLsizei depth, GLenum format, GLsizei imageSize, const GLvoid *data) { Stop(__func__); }
GLhandleARB glCreateProgramObjectARB(void) { Stop(__func__); }
GLhandleARB glCreateShaderObjectARB(GLenum shaderType) { Stop(__func__); }
void glDeleteBuffersARB(GLsizei n, const GLuint *buffers) { Stop(__func__); }
void glDeleteFencesAPPLE(GLsizei n, const GLuint *fences) { Stop(__func__); }
void glDeleteFramebuffers(GLsizei n, const GLuint *framebuffers) { Stop(__func__); }
void glDeleteFramebuffersEXT(GLsizei n, const GLuint *framebuffers) { Stop(__func__); }
void glDeleteObjectARB(GLhandleARB obj) { Stop(__func__); }
void glDeleteProgramsARB(GLsizei n, const GLuint *programs) { Stop(__func__); }
void glDeleteQueriesARB(GLsizei n, const GLuint *ids) { Stop(__func__); }
void glDeleteRenderbuffers(GLsizei n, const GLuint *renderbuffers) { Stop(__func__); }
void glDeleteRenderbuffersEXT(GLsizei n, const GLuint *renderbuffers) { Stop(__func__); }
void glDeleteSync(GLsync sync) { Stop(__func__); }
void glDeleteVertexArraysAPPLE(GLsizei n, const GLuint *ids) { Stop(__func__); }
void glDepthBoundsEXT(GLclampd zmin, GLclampd zmax) { Stop(__func__); }
void glDetachObjectARB(GLhandleARB containerObj, GLhandleARB attachedObj) { Stop(__func__); }
void glDisableIndexedEXT(GLenum target, GLuint index) { Stop(__func__); }
void glDisableVertexAttribAPPLE(GLuint index, GLenum pname) { Stop(__func__); }
void glDisableVertexAttribArrayARB(GLuint index) { Stop(__func__); }
void glDrawArraysInstancedARB(GLenum mode, GLint first, GLsizei count, GLsizei primcount) { Stop(__func__); }
void glDrawBuffersARB(GLsizei n, const GLenum *bufs) { Stop(__func__); }
void glDrawElementArrayAPPLE(GLenum mode, GLint first, GLsizei count) { Stop(__func__); }
void glDrawElementsBaseVertex(GLenum mode, GLsizei count, GLenum type, const GLvoid *indices, GLint base_vertex) { Stop(__func__); }
void glDrawElementsInstancedARB(GLenum mode, GLsizei count, GLenum type, const GLvoid *indices, GLsizei primcount) { Stop(__func__); }
void glDrawElementsInstancedBaseVertex(GLenum mode, GLsizei count, GLenum type, const GLvoid *indices, GLsizei primcount, GLint base_vertex) { Stop(__func__); }
void glDrawRangeElementArrayAPPLE(GLenum mode, GLuint start, GLuint end, GLint first, GLsizei count) { Stop(__func__); }
void glDrawRangeElementsBaseVertex(GLenum mode, GLuint start, GLuint end, GLsizei count, GLenum type, const GLvoid *indices, GLint base_vertex) { Stop(__func__); }
void glDrawRangeElementsEXT(GLenum mode, GLuint start, GLuint end, GLsizei count, GLenum type, const GLvoid *indices) { Stop(__func__); }
void glElementPointerAPPLE(GLenum type, const GLvoid *pointer) { Stop(__func__); }
void glEnableIndexedEXT(GLenum target, GLuint index) { Stop(__func__); }
void glEnableVertexAttribAPPLE(GLuint index, GLenum pname) { Stop(__func__); }
void glEnableVertexAttribArrayARB(GLuint index) { Stop(__func__); }
void glEndConditionalRenderNV(void) { Stop(__func__); }
void glEndQueryARB(GLenum target) { Stop(__func__); }
void glEndTransformFeedbackEXT(void) { Stop(__func__); }
GLsync glFenceSync(GLenum condition, GLbitfield flags) { Stop(__func__); }
void glFinishFenceAPPLE(GLuint fence) { Stop(__func__); }
void glFinishObjectAPPLE(GLenum object, GLuint name) { Stop(__func__); }
void glFinishRenderAPPLE(void) { Stop(__func__); }
void glFlushMappedBufferRangeAPPLE(GLenum target, GLintptr offset, GLsizeiptr size) { Stop(__func__); }
void glFlushRenderAPPLE(void) { Stop(__func__); }
void glFlushVertexArrayRangeAPPLE(GLsizei length, const GLvoid *pointer) { Stop(__func__); }
void glFogCoordPointerEXT(GLenum type, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glFogCoorddEXT(GLdouble coord) { Stop(__func__); }
void glFogCoorddvEXT(const GLdouble *coord) { Stop(__func__); }
void glFogCoordfEXT(GLfloat coord) { Stop(__func__); }
void glFogCoordfvEXT(const GLfloat *coord) { Stop(__func__); }
void glFramebufferRenderbuffer(GLenum target, GLenum attachment, GLenum renderbuffertarget, GLuint renderbuffer) { Stop(__func__); }
void glFramebufferRenderbufferEXT(GLenum target, GLenum attachment, GLenum renderbuffertarget, GLuint renderbuffer) { Stop(__func__); }
void glFramebufferTexture1D(GLenum target, GLenum attachment, GLenum textarget, GLuint texture, GLint level) { Stop(__func__); }
void glFramebufferTexture1DEXT(GLenum target, GLenum attachment, GLenum textarget, GLuint texture, GLint level) { Stop(__func__); }
void glFramebufferTexture2D(GLenum target, GLenum attachment, GLenum textarget, GLuint texture, GLint level) { Stop(__func__); }
void glFramebufferTexture2DEXT(GLenum target, GLenum attachment, GLenum textarget, GLuint texture, GLint level) { Stop(__func__); }
void glFramebufferTexture3D(GLenum target, GLenum attachment, GLenum textarget, GLuint texture, GLint level, GLint zoffset) { Stop(__func__); }
void glFramebufferTexture3DEXT(GLenum target, GLenum attachment, GLenum textarget, GLuint texture, GLint level, GLint zoffset) { Stop(__func__); }
void glFramebufferTextureEXT(GLenum target, GLenum attachment, GLuint texture, GLint level) { Stop(__func__); }
void glFramebufferTextureFaceEXT(GLenum target, GLenum attachment, GLuint texture, GLint level, GLenum face) { Stop(__func__); }
void glFramebufferTextureLayer(GLenum target, GLenum attachment, GLuint texture, GLint level, GLint layer) { Stop(__func__); }
void glFramebufferTextureLayerEXT(GLenum target, GLenum attachment, GLuint texture, GLint level, GLint layer) { Stop(__func__); }
void glGenBuffersARB(GLsizei n, GLuint *buffers) { Stop(__func__); }
void glGenFencesAPPLE(GLsizei n, GLuint *fences) { Stop(__func__); }
void glGenFramebuffers(GLsizei n, GLuint *framebuffers) { Stop(__func__); }
void glGenFramebuffersEXT(GLsizei n, GLuint *framebuffers) { Stop(__func__); }
void glGenProgramsARB(GLsizei n, GLuint *programs) { Stop(__func__); }
void glGenQueriesARB(GLsizei n, GLuint *ids) { Stop(__func__); }
void glGenRenderbuffers(GLsizei n, GLuint *renderbuffers) { Stop(__func__); }
void glGenRenderbuffersEXT(GLsizei n, GLuint *renderbuffers) { Stop(__func__); }
void glGenVertexArraysAPPLE(GLsizei n, GLuint *ids) { Stop(__func__); }
void glGenerateMipmap(GLenum target) { Stop(__func__); }
void glGenerateMipmapEXT(GLenum target) { Stop(__func__); }
void glGetActiveAttribARB(GLhandleARB programObj, GLuint index, GLsizei maxLength, GLsizei *length, GLint *size, GLenum *type, GLcharARB *name) { Stop(__func__); }
void glGetActiveUniformARB(GLhandleARB programObj, GLuint index, GLsizei maxLength, GLsizei *length, GLint *size, GLenum *type, GLcharARB *name) { Stop(__func__); }
void glGetAttachedObjectsARB(GLhandleARB containerObj, GLsizei maxCount, GLsizei *count, GLhandleARB *obj) { Stop(__func__); }
GLint glGetAttribLocationARB(GLhandleARB programObj, const GLcharARB *name) { Stop(__func__); }
void glGetBooleanIndexedvEXT(GLenum param, GLuint index, GLboolean *values) { Stop(__func__); }
void glGetBufferParameterivARB(GLenum target, GLenum pname, GLint *params) { Stop(__func__); }
void glGetBufferPointervARB(GLenum target, GLenum pname, GLvoid **params) { Stop(__func__); }
void glGetBufferSubDataARB(GLenum target, GLintptrARB offset, GLsizeiptrARB size, GLvoid *data) { Stop(__func__); }
void glGetCompressedTexImageARB(GLenum target, GLint level, GLvoid *data) { Stop(__func__); }
GLint glGetFragDataLocationEXT(GLuint program, const GLchar *name) { Stop(__func__); }
void glGetFramebufferAttachmentParameteriv(GLenum target, GLenum attachment, GLenum pname, GLint *params) { Stop(__func__); }
void glGetFramebufferAttachmentParameterivEXT(GLenum target, GLenum attachment, GLenum pname, GLint *params) { Stop(__func__); }
GLhandleARB glGetHandleARB(GLenum pname) { Stop(__func__); }
void glGetInfoLogARB(GLhandleARB obj, GLsizei maxLength, GLsizei *length, GLcharARB *infoLog) { Stop(__func__); }
void glGetInteger64v(GLenum pname, GLint64 *params) { Stop(__func__); }
void glGetIntegerIndexedvEXT(GLenum param, GLuint index, GLint *values) { Stop(__func__); }
void glGetObjectLabelEXT(GLenum type, GLuint object, GLsizei bufSize, GLsizei *length, GLchar *label) { Stop(__func__); }
void glGetObjectParameterfvARB(GLhandleARB obj, GLenum pname, GLfloat *params) { Stop(__func__); }
void glGetObjectParameterivAPPLE(GLenum objectType, GLuint name, GLenum pname, GLint *params) { Stop(__func__); }
void glGetObjectParameterivARB(GLhandleARB obj, GLenum pname, GLint *params) { Stop(__func__); }
void glGetProgramEnvParameterdvARB(GLenum target, GLuint index, GLdouble *params) { Stop(__func__); }
void glGetProgramEnvParameterfvARB(GLenum target, GLuint index, GLfloat *params) { Stop(__func__); }
void glGetProgramLocalParameterdvARB(GLenum target, GLuint index, GLdouble *params) { Stop(__func__); }
void glGetProgramLocalParameterfvARB(GLenum target, GLuint index, GLfloat *params) { Stop(__func__); }
void glGetProgramStringARB(GLenum target, GLenum pname, GLvoid *string) { Stop(__func__); }
void glGetProgramivARB(GLenum target, GLenum pname, GLint *params) { Stop(__func__); }
void glGetQueryObjecti64vEXT(GLuint id, GLenum pname, GLint64EXT *params) { Stop(__func__); }
void glGetQueryObjectivARB(GLuint id, GLenum pname, GLint *params) { Stop(__func__); }
void glGetQueryObjectui64vEXT(GLuint id, GLenum pname, GLuint64EXT *params) { Stop(__func__); }
void glGetQueryObjectuivARB(GLuint id, GLenum pname, GLuint *params) { Stop(__func__); }
void glGetQueryivARB(GLenum target, GLenum pname, GLint *params) { Stop(__func__); }
void glGetRenderbufferParameteriv(GLenum target, GLenum pname, GLint *params) { Stop(__func__); }
void glGetRenderbufferParameterivEXT(GLenum target, GLenum pname, GLint *params) { Stop(__func__); }
void glGetShaderSourceARB(GLhandleARB obj, GLsizei maxLength, GLsizei *length, GLcharARB *source) { Stop(__func__); }
void glGetSynciv(GLsync sync, GLenum pname, GLsizei bufSize, GLsizei *length, GLint *values) { Stop(__func__); }
void glGetTexParameterIivEXT(GLenum target, GLenum pname, GLint *params) { Stop(__func__); }
void glGetTexParameterIuivEXT(GLenum target, GLenum pname, GLuint *params) { Stop(__func__); }
void glGetTexParameterPointervAPPLE(GLenum target, GLenum pname, GLvoid **params) { Stop(__func__); }
void glGetTransformFeedbackVaryingEXT(GLuint program, GLuint index, GLsizei bufSize, GLsizei *length, GLsizei *size, GLenum *type, GLchar *name) { Stop(__func__); }
GLint glGetUniformBufferSizeEXT(GLuint program, GLint location) { Stop(__func__); }
GLint glGetUniformLocationARB(GLhandleARB programObj, const GLcharARB *name) { Stop(__func__); }
GLintptr glGetUniformOffsetEXT(GLuint program, GLint location) { Stop(__func__); }
void glGetUniformfvARB(GLhandleARB programObj, GLint location, GLfloat *params) { Stop(__func__); }
void glGetUniformivARB(GLhandleARB programObj, GLint location, GLint *params) { Stop(__func__); }
void glGetUniformuivEXT(GLuint program, GLint location, GLuint *params) { Stop(__func__); }
void glGetVertexAttribIivEXT(GLuint index, GLenum pname, GLint *params) { Stop(__func__); }
void glGetVertexAttribIuivEXT(GLuint index, GLenum pname, GLuint *params) { Stop(__func__); }
void glGetVertexAttribPointervARB(GLuint index, GLenum pname, GLvoid **pointer) { Stop(__func__); }
void glGetVertexAttribdvARB(GLuint index, GLenum pname, GLdouble *params) { Stop(__func__); }
void glGetVertexAttribfvARB(GLuint index, GLenum pname, GLfloat *params) { Stop(__func__); }
void glGetVertexAttribivARB(GLuint index, GLenum pname, GLint *params) { Stop(__func__); }
void glInsertEventMarkerEXT(GLsizei length, const char *marker) { Stop(__func__); }
GLboolean glIsBufferARB(GLuint buffer) { Stop(__func__); }
GLboolean glIsEnabledIndexedEXT(GLenum target, GLuint index) { Stop(__func__); }
GLboolean glIsFenceAPPLE(GLuint fence) { Stop(__func__); }
GLboolean glIsFramebuffer(GLuint framebuffer) { Stop(__func__); }
GLboolean glIsFramebufferEXT(GLuint framebuffer) { Stop(__func__); }
GLboolean glIsProgramARB(GLuint program) { Stop(__func__); }
GLboolean glIsQueryARB(GLuint id) { Stop(__func__); }
GLboolean glIsRenderbuffer(GLuint renderbuffer) { Stop(__func__); }
GLboolean glIsRenderbufferEXT(GLuint renderbuffer) { Stop(__func__); }
GLboolean glIsSync(GLsync sync) { Stop(__func__); }
GLboolean glIsVertexArrayAPPLE(GLuint id) { Stop(__func__); }
GLboolean glIsVertexAttribEnabledAPPLE(GLuint index, GLenum pname) { Stop(__func__); }
void glLabelObjectEXT(GLenum type, GLuint object, GLsizei length, const GLchar *label) { Stop(__func__); }
void glLinkProgramARB(GLhandleARB programObj) { Stop(__func__); }
void glLoadTransposeMatrixdARB(const GLdouble *m) { Stop(__func__); }
void glLoadTransposeMatrixfARB(const GLfloat *m) { Stop(__func__); }
GLvoid *glMapBufferARB(GLenum target, GLenum access) { Stop(__func__); }
void glMapVertexAttrib1dAPPLE(GLuint index, GLuint size, GLdouble u1, GLdouble u2, GLint stride, GLint order, const GLdouble *points) { Stop(__func__); }
void glMapVertexAttrib1fAPPLE(GLuint index, GLuint size, GLfloat u1, GLfloat u2, GLint stride, GLint order, const GLfloat *points) { Stop(__func__); }
void glMapVertexAttrib2dAPPLE(GLuint index, GLuint size, GLdouble u1, GLdouble u2, GLint ustride, GLint uorder, GLdouble v1, GLdouble v2, GLint vstride, GLint vorder, const GLdouble *points) { Stop(__func__); }
void glMapVertexAttrib2fAPPLE(GLuint index, GLuint size, GLfloat u1, GLfloat u2, GLint ustride, GLint uorder, GLfloat v1, GLfloat v2, GLint vstride, GLint vorder, const GLfloat *points) { Stop(__func__); }
void glMultTransposeMatrixdARB(const GLdouble *m) { Stop(__func__); }
void glMultTransposeMatrixfARB(const GLfloat *m) { Stop(__func__); }
void glMultiDrawArraysEXT(GLenum mode, const GLint *first, const GLsizei *count, GLsizei primcount) { Stop(__func__); }
void glMultiDrawElementArrayAPPLE(GLenum mode, const GLint *first, const GLsizei *count, GLsizei primcount) { Stop(__func__); }
void glMultiDrawElementsBaseVertex(GLenum mode, const GLsizei *count, GLenum type, const GLvoid *const *indices, GLsizei primcount, const GLint *base_vertex) { Stop(__func__); }
void glMultiDrawElementsEXT(GLenum mode, const GLsizei *count, GLenum type, const GLvoid *const *indices, GLsizei primcount) { Stop(__func__); }
void glMultiDrawRangeElementArrayAPPLE(GLenum mode, GLuint start, GLuint end, const GLint *first, const GLsizei *count, GLsizei primcount) { Stop(__func__); }
void glMultiTexCoord1dARB(GLenum target, GLdouble s) { Stop(__func__); }
void glMultiTexCoord1dvARB(GLenum target, const GLdouble *v) { Stop(__func__); }
void glMultiTexCoord1fARB(GLenum target, GLfloat s) { Stop(__func__); }
void glMultiTexCoord1fvARB(GLenum target, const GLfloat *v) { Stop(__func__); }
void glMultiTexCoord1iARB(GLenum target, GLint s) { Stop(__func__); }
void glMultiTexCoord1ivARB(GLenum target, const GLint *v) { Stop(__func__); }
void glMultiTexCoord1sARB(GLenum target, GLshort s) { Stop(__func__); }
void glMultiTexCoord1svARB(GLenum target, const GLshort *v) { Stop(__func__); }
void glMultiTexCoord2dARB(GLenum target, GLdouble s, GLdouble t) { Stop(__func__); }
void glMultiTexCoord2dvARB(GLenum target, const GLdouble *v) { Stop(__func__); }
void glMultiTexCoord2fARB(GLenum target, GLfloat s, GLfloat t) { Stop(__func__); }
void glMultiTexCoord2fvARB(GLenum target, const GLfloat *v) { Stop(__func__); }
void glMultiTexCoord2iARB(GLenum target, GLint s, GLint t) { Stop(__func__); }
void glMultiTexCoord2ivARB(GLenum target, const GLint *v) { Stop(__func__); }
void glMultiTexCoord2sARB(GLenum target, GLshort s, GLshort t) { Stop(__func__); }
void glMultiTexCoord2svARB(GLenum target, const GLshort *v) { Stop(__func__); }
void glMultiTexCoord3dARB(GLenum target, GLdouble s, GLdouble t, GLdouble r) { Stop(__func__); }
void glMultiTexCoord3dvARB(GLenum target, const GLdouble *v) { Stop(__func__); }
void glMultiTexCoord3fARB(GLenum target, GLfloat s, GLfloat t, GLfloat r) { Stop(__func__); }
void glMultiTexCoord3fvARB(GLenum target, const GLfloat *v) { Stop(__func__); }
void glMultiTexCoord3iARB(GLenum target, GLint s, GLint t, GLint r) { Stop(__func__); }
void glMultiTexCoord3ivARB(GLenum target, const GLint *v) { Stop(__func__); }
void glMultiTexCoord3sARB(GLenum target, GLshort s, GLshort t, GLshort r) { Stop(__func__); }
void glMultiTexCoord3svARB(GLenum target, const GLshort *v) { Stop(__func__); }
void glMultiTexCoord4dARB(GLenum target, GLdouble s, GLdouble t, GLdouble r, GLdouble q) { Stop(__func__); }
void glMultiTexCoord4dvARB(GLenum target, const GLdouble *v) { Stop(__func__); }
void glMultiTexCoord4fARB(GLenum target, GLfloat s, GLfloat t, GLfloat r, GLfloat q) { Stop(__func__); }
void glMultiTexCoord4fvARB(GLenum target, const GLfloat *v) { Stop(__func__); }
void glMultiTexCoord4iARB(GLenum target, GLint s, GLint t, GLint r, GLint q) { Stop(__func__); }
void glMultiTexCoord4ivARB(GLenum target, const GLint *v) { Stop(__func__); }
void glMultiTexCoord4sARB(GLenum target, GLshort s, GLshort t, GLshort r, GLshort q) { Stop(__func__); }
void glMultiTexCoord4svARB(GLenum target, const GLshort *v) { Stop(__func__); }
GLenum glObjectPurgeableAPPLE(GLenum objectType, GLuint name, GLenum option) { Stop(__func__); }
GLenum glObjectUnpurgeableAPPLE(GLenum objectType, GLuint name, GLenum option) { Stop(__func__); }
void glPointParameterfARB(GLenum pname, GLfloat param) { Stop(__func__); }
void glPointParameterfvARB(GLenum pname, const GLfloat *params) { Stop(__func__); }
void glPointParameteriNV(GLenum pname, GLint param) { Stop(__func__); }
void glPointParameterivNV(GLenum pname, const GLint *params) { Stop(__func__); }
void glPointSizePointerAPPLE(GLenum type, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glPopGroupMarkerEXT(void) { Stop(__func__); }
void glProgramEnvParameter4dARB(GLenum target, GLuint index, GLdouble x, GLdouble y, GLdouble z, GLdouble w) { Stop(__func__); }
void glProgramEnvParameter4dvARB(GLenum target, GLuint index, const GLdouble *params) { Stop(__func__); }
void glProgramEnvParameter4fARB(GLenum target, GLuint index, GLfloat x, GLfloat y, GLfloat z, GLfloat w) { Stop(__func__); }
void glProgramEnvParameter4fvARB(GLenum target, GLuint index, const GLfloat *params) { Stop(__func__); }
void glProgramEnvParameters4fvEXT(GLenum target, GLuint index, GLsizei count, const GLfloat *params) { Stop(__func__); }
void glProgramLocalParameter4dARB(GLenum target, GLuint index, GLdouble x, GLdouble y, GLdouble z, GLdouble w) { Stop(__func__); }
void glProgramLocalParameter4dvARB(GLenum target, GLuint index, const GLdouble *params) { Stop(__func__); }
void glProgramLocalParameter4fARB(GLenum target, GLuint index, GLfloat x, GLfloat y, GLfloat z, GLfloat w) { Stop(__func__); }
void glProgramLocalParameter4fvARB(GLenum target, GLuint index, const GLfloat *params) { Stop(__func__); }
void glProgramLocalParameters4fvEXT(GLenum target, GLuint index, GLsizei count, const GLfloat *params) { Stop(__func__); }
void glProgramParameteriEXT(GLuint program, GLenum pname, GLint value) { Stop(__func__); }
void glProgramStringARB(GLenum target, GLenum format, GLsizei len, const GLvoid *string) { Stop(__func__); }
void glProvokingVertex(GLenum mode) { Stop(__func__); }
void glProvokingVertexEXT(GLenum mode) { Stop(__func__); }
void glPushGroupMarkerEXT(GLsizei length, const char *marker) { Stop(__func__); }
void glRenderbufferStorage(GLenum target, GLenum internalformat, GLsizei width, GLsizei height) { Stop(__func__); }
void glRenderbufferStorageEXT(GLenum target, GLenum internalformat, GLsizei width, GLsizei height) { Stop(__func__); }
void glRenderbufferStorageMultisample(GLenum target, GLsizei samples, GLenum internalformat, GLsizei width, GLsizei height) { Stop(__func__); }
void glRenderbufferStorageMultisampleEXT(GLenum target, GLsizei samples, GLenum internalformat, GLsizei width, GLsizei height) { Stop(__func__); }
void glSampleCoverageARB(GLclampf value, GLboolean invert) { Stop(__func__); }
void glSecondaryColor3bEXT(GLbyte red, GLbyte green, GLbyte blue) { Stop(__func__); }
void glSecondaryColor3bvEXT(const GLbyte *v) { Stop(__func__); }
void glSecondaryColor3dEXT(GLdouble red, GLdouble green, GLdouble blue) { Stop(__func__); }
void glSecondaryColor3dvEXT(const GLdouble *v) { Stop(__func__); }
void glSecondaryColor3fEXT(GLfloat red, GLfloat green, GLfloat blue) { Stop(__func__); }
void glSecondaryColor3fvEXT(const GLfloat *v) { Stop(__func__); }
void glSecondaryColor3iEXT(GLint red, GLint green, GLint blue) { Stop(__func__); }
void glSecondaryColor3ivEXT(const GLint *v) { Stop(__func__); }
void glSecondaryColor3sEXT(GLshort red, GLshort green, GLshort blue) { Stop(__func__); }
void glSecondaryColor3svEXT(const GLshort *v) { Stop(__func__); }
void glSecondaryColor3ubEXT(GLubyte red, GLubyte green, GLubyte blue) { Stop(__func__); }
void glSecondaryColor3ubvEXT(const GLubyte *v) { Stop(__func__); }
void glSecondaryColor3uiEXT(GLuint red, GLuint green, GLuint blue) { Stop(__func__); }
void glSecondaryColor3uivEXT(const GLuint *v) { Stop(__func__); }
void glSecondaryColor3usEXT(GLushort red, GLushort green, GLushort blue) { Stop(__func__); }
void glSecondaryColor3usvEXT(const GLushort *v) { Stop(__func__); }
void glSecondaryColorPointerEXT(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glSetFenceAPPLE(GLuint fence) { Stop(__func__); }
void glShaderSourceARB(GLhandleARB shaderObj, GLsizei count, const GLcharARB *const *string, const GLint *length) { Stop(__func__); }
void glStencilFuncSeparateATI(GLenum frontfunc, GLenum backfunc, GLint ref, GLuint mask) { Stop(__func__); }
void glStencilOpSeparateATI(GLenum face, GLenum sfail, GLenum dpfail, GLenum dppass) { Stop(__func__); }
void glSwapAPPLE(void) { Stop(__func__); }
GLboolean glTestFenceAPPLE(GLuint fence) { Stop(__func__); }
GLboolean glTestObjectAPPLE(GLenum object, GLuint name) { Stop(__func__); }
void glTexParameterIivEXT(GLenum target, GLenum pname, GLint *params) { Stop(__func__); }
void glTexParameterIuivEXT(GLenum target, GLenum pname, GLuint *params) { Stop(__func__); }
void glTextureBarrierNV(void) { Stop(__func__); }
void glTextureRangeAPPLE(GLenum target, GLsizei length, const GLvoid *pointer) { Stop(__func__); }
void glTransformFeedbackVaryingsEXT(GLuint program, GLsizei count, const GLchar *const *varyings, GLenum bufferMode) { Stop(__func__); }
void glUniform1fARB(GLint location, GLfloat v0) { Stop(__func__); }
void glUniform1fvARB(GLint location, GLsizei count, const GLfloat *value) { Stop(__func__); }
void glUniform1iARB(GLint location, GLint v0) { Stop(__func__); }
void glUniform1ivARB(GLint location, GLsizei count, const GLint *value) { Stop(__func__); }
void glUniform1uiEXT(GLint location, GLuint v0) { Stop(__func__); }
void glUniform1uivEXT(GLint location, GLsizei count, const GLuint *value) { Stop(__func__); }
void glUniform2fARB(GLint location, GLfloat v0, GLfloat v1) { Stop(__func__); }
void glUniform2fvARB(GLint location, GLsizei count, const GLfloat *value) { Stop(__func__); }
void glUniform2iARB(GLint location, GLint v0, GLint v1) { Stop(__func__); }
void glUniform2ivARB(GLint location, GLsizei count, const GLint *value) { Stop(__func__); }
void glUniform2uiEXT(GLint location, GLuint v0, GLuint v1) { Stop(__func__); }
void glUniform2uivEXT(GLint location, GLsizei count, const GLuint *value) { Stop(__func__); }
void glUniform3fARB(GLint location, GLfloat v0, GLfloat v1, GLfloat v2) { Stop(__func__); }
void glUniform3fvARB(GLint location, GLsizei count, const GLfloat *value) { Stop(__func__); }
void glUniform3iARB(GLint location, GLint v0, GLint v1, GLint v2) { Stop(__func__); }
void glUniform3ivARB(GLint location, GLsizei count, const GLint *value) { Stop(__func__); }
void glUniform3uiEXT(GLint location, GLuint v0, GLuint v1, GLuint v2) { Stop(__func__); }
void glUniform3uivEXT(GLint location, GLsizei count, const GLuint *value) { Stop(__func__); }
void glUniform4fARB(GLint location, GLfloat v0, GLfloat v1, GLfloat v2, GLfloat v3) { Stop(__func__); }
void glUniform4fvARB(GLint location, GLsizei count, const GLfloat *value) { Stop(__func__); }
void glUniform4iARB(GLint location, GLint v0, GLint v1, GLint v2, GLint v3) { Stop(__func__); }
void glUniform4ivARB(GLint location, GLsizei count, const GLint *value) { Stop(__func__); }
void glUniform4uiEXT(GLint location, GLuint v0, GLuint v1, GLuint v2, GLuint v3) { Stop(__func__); }
void glUniform4uivEXT(GLint location, GLsizei count, const GLuint *value) { Stop(__func__); }
void glUniformBufferEXT(GLuint program, GLint location, GLuint buffer) { Stop(__func__); }
void glUniformMatrix2fvARB(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glUniformMatrix3fvARB(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glUniformMatrix4fvARB(GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
GLboolean glUnmapBufferARB(GLenum target) { Stop(__func__); }
void glUseProgramObjectARB(GLhandleARB programObj) { Stop(__func__); }
void glValidateProgramARB(GLhandleARB programObj) { Stop(__func__); }
void glVertexArrayParameteriAPPLE(GLenum pname, GLint param) { Stop(__func__); }
void glVertexArrayRangeAPPLE(GLsizei length, const GLvoid *pointer) { Stop(__func__); }
void glVertexAttrib1dARB(GLuint index, GLdouble x) { Stop(__func__); }
void glVertexAttrib1dvARB(GLuint index, const GLdouble *v) { Stop(__func__); }
void glVertexAttrib1fARB(GLuint index, GLfloat x) { Stop(__func__); }
void glVertexAttrib1fvARB(GLuint index, const GLfloat *v) { Stop(__func__); }
void glVertexAttrib1sARB(GLuint index, GLshort x) { Stop(__func__); }
void glVertexAttrib1svARB(GLuint index, const GLshort *v) { Stop(__func__); }
void glVertexAttrib2dARB(GLuint index, GLdouble x, GLdouble y) { Stop(__func__); }
void glVertexAttrib2dvARB(GLuint index, const GLdouble *v) { Stop(__func__); }
void glVertexAttrib2fARB(GLuint index, GLfloat x, GLfloat y) { Stop(__func__); }
void glVertexAttrib2fvARB(GLuint index, const GLfloat *v) { Stop(__func__); }
void glVertexAttrib2sARB(GLuint index, GLshort x, GLshort y) { Stop(__func__); }
void glVertexAttrib2svARB(GLuint index, const GLshort *v) { Stop(__func__); }
void glVertexAttrib3dARB(GLuint index, GLdouble x, GLdouble y, GLdouble z) { Stop(__func__); }
void glVertexAttrib3dvARB(GLuint index, const GLdouble *v) { Stop(__func__); }
void glVertexAttrib3fARB(GLuint index, GLfloat x, GLfloat y, GLfloat z) { Stop(__func__); }
void glVertexAttrib3fvARB(GLuint index, const GLfloat *v) { Stop(__func__); }
void glVertexAttrib3sARB(GLuint index, GLshort x, GLshort y, GLshort z) { Stop(__func__); }
void glVertexAttrib3svARB(GLuint index, const GLshort *v) { Stop(__func__); }
void glVertexAttrib4NbvARB(GLuint index, const GLbyte *v) { Stop(__func__); }
void glVertexAttrib4NivARB(GLuint index, const GLint *v) { Stop(__func__); }
void glVertexAttrib4NsvARB(GLuint index, const GLshort *v) { Stop(__func__); }
void glVertexAttrib4NubARB(GLuint index, GLubyte x, GLubyte y, GLubyte z, GLubyte w) { Stop(__func__); }
void glVertexAttrib4NubvARB(GLuint index, const GLubyte *v) { Stop(__func__); }
void glVertexAttrib4NuivARB(GLuint index, const GLuint *v) { Stop(__func__); }
void glVertexAttrib4NusvARB(GLuint index, const GLushort *v) { Stop(__func__); }
void glVertexAttrib4bvARB(GLuint index, const GLbyte *v) { Stop(__func__); }
void glVertexAttrib4dARB(GLuint index, GLdouble x, GLdouble y, GLdouble z, GLdouble w) { Stop(__func__); }
void glVertexAttrib4dvARB(GLuint index, const GLdouble *v) { Stop(__func__); }
void glVertexAttrib4fARB(GLuint index, GLfloat x, GLfloat y, GLfloat z, GLfloat w) { Stop(__func__); }
void glVertexAttrib4fvARB(GLuint index, const GLfloat *v) { Stop(__func__); }
void glVertexAttrib4ivARB(GLuint index, const GLint *v) { Stop(__func__); }
void glVertexAttrib4sARB(GLuint index, GLshort x, GLshort y, GLshort z, GLshort w) { Stop(__func__); }
void glVertexAttrib4svARB(GLuint index, const GLshort *v) { Stop(__func__); }
void glVertexAttrib4ubvARB(GLuint index, const GLubyte *v) { Stop(__func__); }
void glVertexAttrib4uivARB(GLuint index, const GLuint *v) { Stop(__func__); }
void glVertexAttrib4usvARB(GLuint index, const GLushort *v) { Stop(__func__); }
void glVertexAttribDivisorARB(GLuint index, GLuint divisor) { Stop(__func__); }
void glVertexAttribI1iEXT(GLuint index, GLint x) { Stop(__func__); }
void glVertexAttribI1ivEXT(GLuint index, const GLint *v) { Stop(__func__); }
void glVertexAttribI1uiEXT(GLuint index, GLuint x) { Stop(__func__); }
void glVertexAttribI1uivEXT(GLuint index, const GLuint *v) { Stop(__func__); }
void glVertexAttribI2iEXT(GLuint index, GLint x, GLint y) { Stop(__func__); }
void glVertexAttribI2ivEXT(GLuint index, const GLint *v) { Stop(__func__); }
void glVertexAttribI2uiEXT(GLuint index, GLuint x, GLuint y) { Stop(__func__); }
void glVertexAttribI2uivEXT(GLuint index, const GLuint *v) { Stop(__func__); }
void glVertexAttribI3iEXT(GLuint index, GLint x, GLint y, GLint z) { Stop(__func__); }
void glVertexAttribI3ivEXT(GLuint index, const GLint *v) { Stop(__func__); }
void glVertexAttribI3uiEXT(GLuint index, GLuint x, GLuint y, GLuint z) { Stop(__func__); }
void glVertexAttribI3uivEXT(GLuint index, const GLuint *v) { Stop(__func__); }
void glVertexAttribI4bvEXT(GLuint index, const GLbyte *v) { Stop(__func__); }
void glVertexAttribI4iEXT(GLuint index, GLint x, GLint y, GLint z, GLint w) { Stop(__func__); }
void glVertexAttribI4ivEXT(GLuint index, const GLint *v) { Stop(__func__); }
void glVertexAttribI4svEXT(GLuint index, const GLshort *v) { Stop(__func__); }
void glVertexAttribI4ubvEXT(GLuint index, const GLubyte *v) { Stop(__func__); }
void glVertexAttribI4uiEXT(GLuint index, GLuint x, GLuint y, GLuint z, GLuint w) { Stop(__func__); }
void glVertexAttribI4uivEXT(GLuint index, const GLuint *v) { Stop(__func__); }
void glVertexAttribI4usvEXT(GLuint index, const GLushort *v) { Stop(__func__); }
void glVertexAttribIPointerEXT(GLuint index, GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glVertexAttribPointerARB(GLuint index, GLint size, GLenum type, GLboolean normalized, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glVertexBlendARB(GLint count) { Stop(__func__); }
void glVertexPointSizefAPPLE(GLfloat size) { Stop(__func__); }
void glWaitSync(GLsync sync, GLbitfield flags, GLuint64 timeout) { Stop(__func__); }
void glWeightPointerARB(GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glWeightbvARB(GLint size, const GLbyte *weights) { Stop(__func__); }
void glWeightdvARB(GLint size, const GLdouble *weights) { Stop(__func__); }
void glWeightfvARB(GLint size, const GLfloat *weights) { Stop(__func__); }
void glWeightivARB(GLint size, const GLint *weights) { Stop(__func__); }
void glWeightsvARB(GLint size, const GLshort *weights) { Stop(__func__); }
void glWeightubvARB(GLint size, const GLubyte *weights) { Stop(__func__); }
void glWeightuivARB(GLint size, const GLuint *weights) { Stop(__func__); }
void glWeightusvARB(GLint size, const GLushort *weights) { Stop(__func__); }
void glWindowPos2dARB(GLdouble x, GLdouble y) { Stop(__func__); }
void glWindowPos2dvARB(const GLdouble *p) { Stop(__func__); }
void glWindowPos2fARB(GLfloat x, GLfloat y) { Stop(__func__); }
void glWindowPos2fvARB(const GLfloat *p) { Stop(__func__); }
void glWindowPos2iARB(GLint x, GLint y) { Stop(__func__); }
void glWindowPos2ivARB(const GLint *p) { Stop(__func__); }
void glWindowPos2sARB(GLshort x, GLshort y) { Stop(__func__); }
void glWindowPos2svARB(const GLshort *p) { Stop(__func__); }
void glWindowPos3dARB(GLdouble x, GLdouble y, GLdouble z) { Stop(__func__); }
void glWindowPos3dvARB(const GLdouble *p) { Stop(__func__); }
void glWindowPos3fARB(GLfloat x, GLfloat y, GLfloat z) { Stop(__func__); }
void glWindowPos3fvARB(const GLfloat *p) { Stop(__func__); }
void glWindowPos3iARB(GLint x, GLint y, GLint z) { Stop(__func__); }
void glWindowPos3ivARB(const GLint *p) { Stop(__func__); }
void glWindowPos3sARB(GLshort x, GLshort y, GLshort z) { Stop(__func__); }
void glWindowPos3svARB(const GLshort *p) { Stop(__func__); }
