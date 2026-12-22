// Placeholder bodies for what OpenGL declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <OpenGL/gl3.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "OpenGL: %s is not implemented\n", name);
    abort();
}

void glActiveShaderProgram(GLuint pipeline, GLuint program) { Stop(__func__); }
void glBeginConditionalRender(GLuint id, GLenum mode) { Stop(__func__); }
void glBeginQueryIndexed(GLenum target, GLuint index, GLuint id) { Stop(__func__); }
void glBeginTransformFeedback(GLenum primitiveMode) { Stop(__func__); }
void glBindBufferBase(GLenum target, GLuint index, GLuint buffer) { Stop(__func__); }
void glBindBufferRange(GLenum target, GLuint index, GLuint buffer, GLintptr offset, GLsizeiptr size) { Stop(__func__); }
void glBindFragDataLocation(GLuint program, GLuint color, const GLchar *name) { Stop(__func__); }
void glBindFragDataLocationIndexed(GLuint program, GLuint colorNumber, GLuint index, const GLchar *name) { Stop(__func__); }
void glBindProgramPipeline(GLuint pipeline) { Stop(__func__); }
void glBindSampler(GLuint unit, GLuint sampler) { Stop(__func__); }
void glBindTransformFeedback(GLenum target, GLuint id) { Stop(__func__); }
void glBindVertexArray(GLuint array) { Stop(__func__); }
void glBlendEquationSeparatei(GLuint buf, GLenum modeRGB, GLenum modeAlpha) { Stop(__func__); }
void glBlendEquationi(GLuint buf, GLenum mode) { Stop(__func__); }
void glBlendFuncSeparatei(GLuint buf, GLenum srcRGB, GLenum dstRGB, GLenum srcAlpha, GLenum dstAlpha) { Stop(__func__); }
void glBlendFunci(GLuint buf, GLenum src, GLenum dst) { Stop(__func__); }
void glClampColor(GLenum target, GLenum clamp) { Stop(__func__); }
void glClearBufferfi(GLenum buffer, GLint drawbuffer, GLfloat depth, GLint stencil) { Stop(__func__); }
void glClearBufferfv(GLenum buffer, GLint drawbuffer, const GLfloat *value) { Stop(__func__); }
void glClearBufferiv(GLenum buffer, GLint drawbuffer, const GLint *value) { Stop(__func__); }
void glClearBufferuiv(GLenum buffer, GLint drawbuffer, const GLuint *value) { Stop(__func__); }
void glClearDepthf(GLclampf d) { Stop(__func__); }
void glColorMaski(GLuint index, GLboolean r, GLboolean g, GLboolean b, GLboolean a) { Stop(__func__); }
void glCopyBufferSubData(GLenum readTarget, GLenum writeTarget, GLintptr readOffset, GLintptr writeOffset, GLsizeiptr size) { Stop(__func__); }
GLuint glCreateShaderProgramv(GLenum type, GLsizei count, const GLchar *const *strings) { Stop(__func__); }
void glDeleteProgramPipelines(GLsizei n, const GLuint *pipelines) { Stop(__func__); }
void glDeleteSamplers(GLsizei count, const GLuint *samplers) { Stop(__func__); }
void glDeleteTransformFeedbacks(GLsizei n, const GLuint *ids) { Stop(__func__); }
void glDeleteVertexArrays(GLsizei n, const GLuint *arrays) { Stop(__func__); }
void glDepthRangeArrayv(GLuint first, GLsizei count, const GLclampd *v) { Stop(__func__); }
void glDepthRangeIndexed(GLuint index, GLclampd n, GLclampd f) { Stop(__func__); }
void glDepthRangef(GLclampf n, GLclampf f) { Stop(__func__); }
void glDisablei(GLenum target, GLuint index) { Stop(__func__); }
void glDrawArraysIndirect(GLenum mode, const GLvoid *indirect) { Stop(__func__); }
void glDrawArraysInstanced(GLenum mode, GLint first, GLsizei count, GLsizei instancecount) { Stop(__func__); }
void glDrawElementsIndirect(GLenum mode, GLenum type, const GLvoid *indirect) { Stop(__func__); }
void glDrawElementsInstanced(GLenum mode, GLsizei count, GLenum type, const GLvoid *indices, GLsizei instancecount) { Stop(__func__); }
void glDrawTransformFeedback(GLenum mode, GLuint id) { Stop(__func__); }
void glDrawTransformFeedbackStream(GLenum mode, GLuint id, GLuint stream) { Stop(__func__); }
void glEnablei(GLenum target, GLuint index) { Stop(__func__); }
void glEndConditionalRender(void) { Stop(__func__); }
void glEndQueryIndexed(GLenum target, GLuint index) { Stop(__func__); }
void glEndTransformFeedback(void) { Stop(__func__); }
void glFlushMappedBufferRange(GLenum target, GLintptr offset, GLsizeiptr length) { Stop(__func__); }
void glFramebufferTexture(GLenum target, GLenum attachment, GLuint texture, GLint level) { Stop(__func__); }
void glGenProgramPipelines(GLsizei n, GLuint *pipelines) { Stop(__func__); }
void glGenSamplers(GLsizei count, GLuint *samplers) { Stop(__func__); }
void glGenTransformFeedbacks(GLsizei n, GLuint *ids) { Stop(__func__); }
void glGenVertexArrays(GLsizei n, GLuint *arrays) { Stop(__func__); }
void glGetActiveSubroutineName(GLuint program, GLenum shadertype, GLuint index, GLsizei bufsize, GLsizei *length, GLchar *name) { Stop(__func__); }
void glGetActiveSubroutineUniformName(GLuint program, GLenum shadertype, GLuint index, GLsizei bufsize, GLsizei *length, GLchar *name) { Stop(__func__); }
void glGetActiveSubroutineUniformiv(GLuint program, GLenum shadertype, GLuint index, GLenum pname, GLint *values) { Stop(__func__); }
void glGetActiveUniformBlockName(GLuint program, GLuint uniformBlockIndex, GLsizei bufSize, GLsizei *length, GLchar *uniformBlockName) { Stop(__func__); }
void glGetActiveUniformBlockiv(GLuint program, GLuint uniformBlockIndex, GLenum pname, GLint *params) { Stop(__func__); }
void glGetActiveUniformName(GLuint program, GLuint uniformIndex, GLsizei bufSize, GLsizei *length, GLchar *uniformName) { Stop(__func__); }
void glGetActiveUniformsiv(GLuint program, GLsizei uniformCount, const GLuint *uniformIndices, GLenum pname, GLint *params) { Stop(__func__); }
void glGetBooleani_v(GLenum target, GLuint index, GLboolean *data) { Stop(__func__); }
void glGetBufferParameteri64v(GLenum target, GLenum pname, GLint64 *params) { Stop(__func__); }
void glGetDoublei_v(GLenum target, GLuint index, GLdouble *data) { Stop(__func__); }
void glGetFloati_v(GLenum target, GLuint index, GLfloat *data) { Stop(__func__); }
GLint glGetFragDataIndex(GLuint program, const GLchar *name) { Stop(__func__); }
GLint glGetFragDataLocation(GLuint program, const GLchar *name) { Stop(__func__); }
void glGetInteger64i_v(GLenum target, GLuint index, GLint64 *data) { Stop(__func__); }
void glGetIntegeri_v(GLenum target, GLuint index, GLint *data) { Stop(__func__); }
void glGetMultisamplefv(GLenum pname, GLuint index, GLfloat *val) { Stop(__func__); }
void glGetProgramBinary(GLuint program, GLsizei bufSize, GLsizei *length, GLenum *binaryFormat, GLvoid *binary) { Stop(__func__); }
void glGetProgramPipelineInfoLog(GLuint pipeline, GLsizei bufSize, GLsizei *length, GLchar *infoLog) { Stop(__func__); }
void glGetProgramPipelineiv(GLuint pipeline, GLenum pname, GLint *params) { Stop(__func__); }
void glGetProgramStageiv(GLuint program, GLenum shadertype, GLenum pname, GLint *values) { Stop(__func__); }
void glGetQueryIndexediv(GLenum target, GLuint index, GLenum pname, GLint *params) { Stop(__func__); }
void glGetQueryObjecti64v(GLuint id, GLenum pname, GLint64 *params) { Stop(__func__); }
void glGetQueryObjectui64v(GLuint id, GLenum pname, GLuint64 *params) { Stop(__func__); }
void glGetSamplerParameterIiv(GLuint sampler, GLenum pname, GLint *params) { Stop(__func__); }
void glGetSamplerParameterIuiv(GLuint sampler, GLenum pname, GLuint *params) { Stop(__func__); }
void glGetSamplerParameterfv(GLuint sampler, GLenum pname, GLfloat *params) { Stop(__func__); }
void glGetSamplerParameteriv(GLuint sampler, GLenum pname, GLint *params) { Stop(__func__); }
void glGetShaderPrecisionFormat(GLenum shadertype, GLenum precisiontype, GLint *range, GLint *precision) { Stop(__func__); }
const GLubyte *glGetStringi(GLenum name, GLuint index) { Stop(__func__); }
GLuint glGetSubroutineIndex(GLuint program, GLenum shadertype, const GLchar *name) { Stop(__func__); }
GLint glGetSubroutineUniformLocation(GLuint program, GLenum shadertype, const GLchar *name) { Stop(__func__); }
void glGetTexParameterIiv(GLenum target, GLenum pname, GLint *params) { Stop(__func__); }
void glGetTexParameterIuiv(GLenum target, GLenum pname, GLuint *params) { Stop(__func__); }
void glGetTransformFeedbackVarying(GLuint program, GLuint index, GLsizei bufSize, GLsizei *length, GLsizei *size, GLenum *type, GLchar *name) { Stop(__func__); }
GLuint glGetUniformBlockIndex(GLuint program, const GLchar *uniformBlockName) { Stop(__func__); }
void glGetUniformIndices(GLuint program, GLsizei uniformCount, const GLchar *const *uniformNames, GLuint *uniformIndices) { Stop(__func__); }
void glGetUniformSubroutineuiv(GLenum shadertype, GLint location, GLuint *params) { Stop(__func__); }
void glGetUniformdv(GLuint program, GLint location, GLdouble *params) { Stop(__func__); }
void glGetUniformuiv(GLuint program, GLint location, GLuint *params) { Stop(__func__); }
void glGetVertexAttribIiv(GLuint index, GLenum pname, GLint *params) { Stop(__func__); }
void glGetVertexAttribIuiv(GLuint index, GLenum pname, GLuint *params) { Stop(__func__); }
void glGetVertexAttribLdv(GLuint index, GLenum pname, GLdouble *params) { Stop(__func__); }
GLboolean glIsEnabledi(GLenum target, GLuint index) { Stop(__func__); }
GLboolean glIsProgramPipeline(GLuint pipeline) { Stop(__func__); }
GLboolean glIsSampler(GLuint sampler) { Stop(__func__); }
GLboolean glIsTransformFeedback(GLuint id) { Stop(__func__); }
GLboolean glIsVertexArray(GLuint array) { Stop(__func__); }
GLvoid *glMapBufferRange(GLenum target, GLintptr offset, GLsizeiptr length, GLbitfield access) { Stop(__func__); }
void glMinSampleShading(GLfloat value) { Stop(__func__); }
void glPatchParameterfv(GLenum pname, const GLfloat *values) { Stop(__func__); }
void glPatchParameteri(GLenum pname, GLint value) { Stop(__func__); }
void glPauseTransformFeedback(void) { Stop(__func__); }
void glPrimitiveRestartIndex(GLuint index) { Stop(__func__); }
void glProgramBinary(GLuint program, GLenum binaryFormat, const GLvoid *binary, GLsizei length) { Stop(__func__); }
void glProgramParameteri(GLuint program, GLenum pname, GLint value) { Stop(__func__); }
void glProgramUniform1d(GLuint program, GLint location, GLdouble v0) { Stop(__func__); }
void glProgramUniform1dv(GLuint program, GLint location, GLsizei count, const GLdouble *value) { Stop(__func__); }
void glProgramUniform1f(GLuint program, GLint location, GLfloat v0) { Stop(__func__); }
void glProgramUniform1fv(GLuint program, GLint location, GLsizei count, const GLfloat *value) { Stop(__func__); }
void glProgramUniform1i(GLuint program, GLint location, GLint v0) { Stop(__func__); }
void glProgramUniform1iv(GLuint program, GLint location, GLsizei count, const GLint *value) { Stop(__func__); }
void glProgramUniform1ui(GLuint program, GLint location, GLuint v0) { Stop(__func__); }
void glProgramUniform1uiv(GLuint program, GLint location, GLsizei count, const GLuint *value) { Stop(__func__); }
void glProgramUniform2d(GLuint program, GLint location, GLdouble v0, GLdouble v1) { Stop(__func__); }
void glProgramUniform2dv(GLuint program, GLint location, GLsizei count, const GLdouble *value) { Stop(__func__); }
void glProgramUniform2f(GLuint program, GLint location, GLfloat v0, GLfloat v1) { Stop(__func__); }
void glProgramUniform2fv(GLuint program, GLint location, GLsizei count, const GLfloat *value) { Stop(__func__); }
void glProgramUniform2i(GLuint program, GLint location, GLint v0, GLint v1) { Stop(__func__); }
void glProgramUniform2iv(GLuint program, GLint location, GLsizei count, const GLint *value) { Stop(__func__); }
void glProgramUniform2ui(GLuint program, GLint location, GLuint v0, GLuint v1) { Stop(__func__); }
void glProgramUniform2uiv(GLuint program, GLint location, GLsizei count, const GLuint *value) { Stop(__func__); }
void glProgramUniform3d(GLuint program, GLint location, GLdouble v0, GLdouble v1, GLdouble v2) { Stop(__func__); }
void glProgramUniform3dv(GLuint program, GLint location, GLsizei count, const GLdouble *value) { Stop(__func__); }
void glProgramUniform3f(GLuint program, GLint location, GLfloat v0, GLfloat v1, GLfloat v2) { Stop(__func__); }
void glProgramUniform3fv(GLuint program, GLint location, GLsizei count, const GLfloat *value) { Stop(__func__); }
void glProgramUniform3i(GLuint program, GLint location, GLint v0, GLint v1, GLint v2) { Stop(__func__); }
void glProgramUniform3iv(GLuint program, GLint location, GLsizei count, const GLint *value) { Stop(__func__); }
void glProgramUniform3ui(GLuint program, GLint location, GLuint v0, GLuint v1, GLuint v2) { Stop(__func__); }
void glProgramUniform3uiv(GLuint program, GLint location, GLsizei count, const GLuint *value) { Stop(__func__); }
void glProgramUniform4d(GLuint program, GLint location, GLdouble v0, GLdouble v1, GLdouble v2, GLdouble v3) { Stop(__func__); }
void glProgramUniform4dv(GLuint program, GLint location, GLsizei count, const GLdouble *value) { Stop(__func__); }
void glProgramUniform4f(GLuint program, GLint location, GLfloat v0, GLfloat v1, GLfloat v2, GLfloat v3) { Stop(__func__); }
void glProgramUniform4fv(GLuint program, GLint location, GLsizei count, const GLfloat *value) { Stop(__func__); }
void glProgramUniform4i(GLuint program, GLint location, GLint v0, GLint v1, GLint v2, GLint v3) { Stop(__func__); }
void glProgramUniform4iv(GLuint program, GLint location, GLsizei count, const GLint *value) { Stop(__func__); }
void glProgramUniform4ui(GLuint program, GLint location, GLuint v0, GLuint v1, GLuint v2, GLuint v3) { Stop(__func__); }
void glProgramUniform4uiv(GLuint program, GLint location, GLsizei count, const GLuint *value) { Stop(__func__); }
void glProgramUniformMatrix2dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glProgramUniformMatrix2fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glProgramUniformMatrix2x3dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glProgramUniformMatrix2x3fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glProgramUniformMatrix2x4dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glProgramUniformMatrix2x4fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glProgramUniformMatrix3dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glProgramUniformMatrix3fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glProgramUniformMatrix3x2dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glProgramUniformMatrix3x2fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glProgramUniformMatrix3x4dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glProgramUniformMatrix3x4fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glProgramUniformMatrix4dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glProgramUniformMatrix4fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glProgramUniformMatrix4x2dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glProgramUniformMatrix4x2fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glProgramUniformMatrix4x3dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glProgramUniformMatrix4x3fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) { Stop(__func__); }
void glQueryCounter(GLuint id, GLenum target) { Stop(__func__); }
void glReleaseShaderCompiler(void) { Stop(__func__); }
void glResumeTransformFeedback(void) { Stop(__func__); }
void glSampleMaski(GLuint index, GLbitfield mask) { Stop(__func__); }
void glSamplerParameterIiv(GLuint sampler, GLenum pname, const GLint *param) { Stop(__func__); }
void glSamplerParameterIuiv(GLuint sampler, GLenum pname, const GLuint *param) { Stop(__func__); }
void glSamplerParameterf(GLuint sampler, GLenum pname, GLfloat param) { Stop(__func__); }
void glSamplerParameterfv(GLuint sampler, GLenum pname, const GLfloat *param) { Stop(__func__); }
void glSamplerParameteri(GLuint sampler, GLenum pname, GLint param) { Stop(__func__); }
void glSamplerParameteriv(GLuint sampler, GLenum pname, const GLint *param) { Stop(__func__); }
void glScissorArrayv(GLuint first, GLsizei count, const GLint *v) { Stop(__func__); }
void glScissorIndexed(GLuint index, GLint left, GLint bottom, GLsizei width, GLsizei height) { Stop(__func__); }
void glScissorIndexedv(GLuint index, const GLint *v) { Stop(__func__); }
void glShaderBinary(GLsizei count, const GLuint *shaders, GLenum binaryformat, const GLvoid *binary, GLsizei length) { Stop(__func__); }
void glTexBuffer(GLenum target, GLenum internalformat, GLuint buffer) { Stop(__func__); }
void glTexImage2DMultisample(GLenum target, GLsizei samples, GLint internalformat, GLsizei width, GLsizei height, GLboolean fixedsamplelocations) { Stop(__func__); }
void glTexImage3DMultisample(GLenum target, GLsizei samples, GLint internalformat, GLsizei width, GLsizei height, GLsizei depth, GLboolean fixedsamplelocations) { Stop(__func__); }
void glTexParameterIiv(GLenum target, GLenum pname, const GLint *params) { Stop(__func__); }
void glTexParameterIuiv(GLenum target, GLenum pname, const GLuint *params) { Stop(__func__); }
void glTransformFeedbackVaryings(GLuint program, GLsizei count, const GLchar *const *varyings, GLenum bufferMode) { Stop(__func__); }
void glUniform1d(GLint location, GLdouble x) { Stop(__func__); }
void glUniform1dv(GLint location, GLsizei count, const GLdouble *value) { Stop(__func__); }
void glUniform1ui(GLint location, GLuint v0) { Stop(__func__); }
void glUniform1uiv(GLint location, GLsizei count, const GLuint *value) { Stop(__func__); }
void glUniform2d(GLint location, GLdouble x, GLdouble y) { Stop(__func__); }
void glUniform2dv(GLint location, GLsizei count, const GLdouble *value) { Stop(__func__); }
void glUniform2ui(GLint location, GLuint v0, GLuint v1) { Stop(__func__); }
void glUniform2uiv(GLint location, GLsizei count, const GLuint *value) { Stop(__func__); }
void glUniform3d(GLint location, GLdouble x, GLdouble y, GLdouble z) { Stop(__func__); }
void glUniform3dv(GLint location, GLsizei count, const GLdouble *value) { Stop(__func__); }
void glUniform3ui(GLint location, GLuint v0, GLuint v1, GLuint v2) { Stop(__func__); }
void glUniform3uiv(GLint location, GLsizei count, const GLuint *value) { Stop(__func__); }
void glUniform4d(GLint location, GLdouble x, GLdouble y, GLdouble z, GLdouble w) { Stop(__func__); }
void glUniform4dv(GLint location, GLsizei count, const GLdouble *value) { Stop(__func__); }
void glUniform4ui(GLint location, GLuint v0, GLuint v1, GLuint v2, GLuint v3) { Stop(__func__); }
void glUniform4uiv(GLint location, GLsizei count, const GLuint *value) { Stop(__func__); }
void glUniformBlockBinding(GLuint program, GLuint uniformBlockIndex, GLuint uniformBlockBinding) { Stop(__func__); }
void glUniformMatrix2dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glUniformMatrix2x3dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glUniformMatrix2x4dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glUniformMatrix3dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glUniformMatrix3x2dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glUniformMatrix3x4dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glUniformMatrix4dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glUniformMatrix4x2dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glUniformMatrix4x3dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) { Stop(__func__); }
void glUniformSubroutinesuiv(GLenum shadertype, GLsizei count, const GLuint *indices) { Stop(__func__); }
void glUseProgramStages(GLuint pipeline, GLbitfield stages, GLuint program) { Stop(__func__); }
void glValidateProgramPipeline(GLuint pipeline) { Stop(__func__); }
void glVertexAttribDivisor(GLuint index, GLuint divisor) { Stop(__func__); }
void glVertexAttribI1i(GLuint index, GLint x) { Stop(__func__); }
void glVertexAttribI1iv(GLuint index, const GLint *v) { Stop(__func__); }
void glVertexAttribI1ui(GLuint index, GLuint x) { Stop(__func__); }
void glVertexAttribI1uiv(GLuint index, const GLuint *v) { Stop(__func__); }
void glVertexAttribI2i(GLuint index, GLint x, GLint y) { Stop(__func__); }
void glVertexAttribI2iv(GLuint index, const GLint *v) { Stop(__func__); }
void glVertexAttribI2ui(GLuint index, GLuint x, GLuint y) { Stop(__func__); }
void glVertexAttribI2uiv(GLuint index, const GLuint *v) { Stop(__func__); }
void glVertexAttribI3i(GLuint index, GLint x, GLint y, GLint z) { Stop(__func__); }
void glVertexAttribI3iv(GLuint index, const GLint *v) { Stop(__func__); }
void glVertexAttribI3ui(GLuint index, GLuint x, GLuint y, GLuint z) { Stop(__func__); }
void glVertexAttribI3uiv(GLuint index, const GLuint *v) { Stop(__func__); }
void glVertexAttribI4bv(GLuint index, const GLbyte *v) { Stop(__func__); }
void glVertexAttribI4i(GLuint index, GLint x, GLint y, GLint z, GLint w) { Stop(__func__); }
void glVertexAttribI4iv(GLuint index, const GLint *v) { Stop(__func__); }
void glVertexAttribI4sv(GLuint index, const GLshort *v) { Stop(__func__); }
void glVertexAttribI4ubv(GLuint index, const GLubyte *v) { Stop(__func__); }
void glVertexAttribI4ui(GLuint index, GLuint x, GLuint y, GLuint z, GLuint w) { Stop(__func__); }
void glVertexAttribI4uiv(GLuint index, const GLuint *v) { Stop(__func__); }
void glVertexAttribI4usv(GLuint index, const GLushort *v) { Stop(__func__); }
void glVertexAttribIPointer(GLuint index, GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glVertexAttribL1d(GLuint index, GLdouble x) { Stop(__func__); }
void glVertexAttribL1dv(GLuint index, const GLdouble *v) { Stop(__func__); }
void glVertexAttribL2d(GLuint index, GLdouble x, GLdouble y) { Stop(__func__); }
void glVertexAttribL2dv(GLuint index, const GLdouble *v) { Stop(__func__); }
void glVertexAttribL3d(GLuint index, GLdouble x, GLdouble y, GLdouble z) { Stop(__func__); }
void glVertexAttribL3dv(GLuint index, const GLdouble *v) { Stop(__func__); }
void glVertexAttribL4d(GLuint index, GLdouble x, GLdouble y, GLdouble z, GLdouble w) { Stop(__func__); }
void glVertexAttribL4dv(GLuint index, const GLdouble *v) { Stop(__func__); }
void glVertexAttribLPointer(GLuint index, GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) { Stop(__func__); }
void glVertexAttribP1ui(GLuint index, GLenum type, GLboolean normalized, GLuint value) { Stop(__func__); }
void glVertexAttribP1uiv(GLuint index, GLenum type, GLboolean normalized, const GLuint *value) { Stop(__func__); }
void glVertexAttribP2ui(GLuint index, GLenum type, GLboolean normalized, GLuint value) { Stop(__func__); }
void glVertexAttribP2uiv(GLuint index, GLenum type, GLboolean normalized, const GLuint *value) { Stop(__func__); }
void glVertexAttribP3ui(GLuint index, GLenum type, GLboolean normalized, GLuint value) { Stop(__func__); }
void glVertexAttribP3uiv(GLuint index, GLenum type, GLboolean normalized, const GLuint *value) { Stop(__func__); }
void glVertexAttribP4ui(GLuint index, GLenum type, GLboolean normalized, GLuint value) { Stop(__func__); }
void glVertexAttribP4uiv(GLuint index, GLenum type, GLboolean normalized, const GLuint *value) { Stop(__func__); }
void glViewportArrayv(GLuint first, GLsizei count, const GLfloat *v) { Stop(__func__); }
void glViewportIndexedf(GLuint index, GLfloat x, GLfloat y, GLfloat w, GLfloat h) { Stop(__func__); }
void glViewportIndexedfv(GLuint index, const GLfloat *v) { Stop(__func__); }
