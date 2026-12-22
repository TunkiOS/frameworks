// Placeholder bodies for what OpenGL declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <OpenGL/gl3ext.h>
#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "OpenGL: %s is not implemented\n", name);
    abort();
}

void glBlendEquationSeparateiARB(GLuint buf, GLenum modeRGB, GLenum modeAlpha) { Stop(__func__); }
void glBlendEquationiARB(GLuint buf, GLenum mode) { Stop(__func__); }
void glBlendFuncSeparateiARB(GLuint buf, GLenum srcRGB, GLenum dstRGB, GLenum srcAlpha, GLenum dstAlpha) { Stop(__func__); }
void glBlendFunciARB(GLuint buf, GLenum src, GLenum dst) { Stop(__func__); }
void glCompileShaderIncludeARB(GLuint shader, GLsizei count, const GLchar *const *path, const GLint *length) { Stop(__func__); }
void glDeleteNamedStringARB(GLint namelen, const GLchar *name) { Stop(__func__); }
void glGetInternalformativ(GLenum target, GLenum internalformat, GLenum pname, GLsizei bufSize, GLint *params) { Stop(__func__); }
void glGetNamedStringARB(GLint namelen, const GLchar *name, GLsizei bufSize, GLint *stringlen, GLchar *string) { Stop(__func__); }
void glGetNamedStringivARB(GLint namelen, const GLchar *name, GLenum pname, GLint *params) { Stop(__func__); }
GLboolean glIsNamedStringARB(GLint namelen, const GLchar *name) { Stop(__func__); }
void glMinSampleShadingARB(GLclampf value) { Stop(__func__); }
void glNamedStringARB(GLenum type, GLint namelen, const GLchar *name, GLint stringlen, const GLchar *string) { Stop(__func__); }
void glTexStorage1D(GLenum target, GLsizei levels, GLenum internalformat, GLsizei width) { Stop(__func__); }
void glTexStorage2D(GLenum target, GLsizei levels, GLenum internalformat, GLsizei width, GLsizei height) { Stop(__func__); }
void glTexStorage3D(GLenum target, GLsizei levels, GLenum internalformat, GLsizei width, GLsizei height, GLsizei depth) { Stop(__func__); }
