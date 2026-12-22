#pragma once
#include <os/availability.h>
#include <OpenGL/gltypes.h>
#include <OpenGL/OpenGLAvailability.h>

#define GL_NUM_SAMPLE_COUNTS 0x9380
#define GL_SAMPLE_SHADING_ARB 0x8C36
#define GL_MIN_SAMPLE_SHADING_VALUE_ARB 0x8C37
#define GL_SHADER_INCLUDE_ARB 0x8DAE
#define GL_NAMED_STRING_LENGTH_ARB 0x8DE9
#define GL_NAMED_STRING_TYPE_ARB 0x8DEA
#define GL_TEXTURE_CUBE_MAP_ARRAY_ARB 0x9009
#define GL_TEXTURE_BINDING_CUBE_MAP_ARRAY_ARB 0x900A
#define GL_PROXY_TEXTURE_CUBE_MAP_ARRAY_ARB 0x900B
#define GL_SAMPLER_CUBE_MAP_ARRAY_ARB 0x900C
#define GL_SAMPLER_CUBE_MAP_ARRAY_SHADOW_ARB 0x900D
#define GL_INT_SAMPLER_CUBE_MAP_ARRAY_ARB 0x900E
#define GL_UNSIGNED_INT_SAMPLER_CUBE_MAP_ARRAY_ARB 0x900F
#define GL_MIN_PROGRAM_TEXTURE_GATHER_OFFSET_ARB 0x8E5E
#define GL_MAX_PROGRAM_TEXTURE_GATHER_OFFSET_ARB 0x8E5F
#define GL_MAX_PROGRAM_TEXTURE_GATHER_COMPONENTS_ARB 0x8F9F
#define GL_TEXTURE_IMMUTABLE_FORMAT 0x912F
#define GL_ARB_draw_buffers_blend 1

#ifdef __cplusplus
extern "C" {
#endif

extern void glBlendEquationiARB(GLuint buf, GLenum mode) API_DEPRECATED("No longer supported.", macos(10.6, 10.14));
extern void glBlendEquationSeparateiARB(GLuint buf, GLenum modeRGB, GLenum modeAlpha) API_DEPRECATED("No longer supported.", macos(10.6, 10.14));
extern void glBlendFunciARB(GLuint buf, GLenum src, GLenum dst) API_DEPRECATED("No longer supported.", macos(10.6, 10.14));
extern void glBlendFuncSeparateiARB(GLuint buf, GLenum srcRGB, GLenum dstRGB, GLenum srcAlpha, GLenum dstAlpha) API_DEPRECATED("No longer supported.", macos(10.6, 10.14));
typedef void (*PFNGLBLENDEQUATIONIARBPROC)(GLuint, GLenum);
typedef void (*PFNGLBLENDEQUATIONSEPARATEIARBPROC)(GLuint, GLenum, GLenum);
typedef void (*PFNGLBLENDFUNCIARBPROC)(GLuint, GLenum, GLenum);
typedef void (*PFNGLBLENDFUNCSEPARATEIARBPROC)(GLuint, GLenum, GLenum, GLenum, GLenum);

#define GL_ARB_internalformat_query 1

extern void glGetInternalformativ(GLenum target, GLenum internalformat, GLenum pname, GLsizei bufSize, GLint *params) API_DEPRECATED("No longer supported.", macos(10.6, 10.14));
typedef void (*PFNGLGETINTERNALFORMATIVPROC)(GLenum, GLenum, GLenum, GLsizei, GLint *);

#define GL_ARB_sample_shading 1

extern void glMinSampleShadingARB(GLclampf value) API_DEPRECATED("No longer supported.", macos(10.6, 10.14));
typedef void (*PFNGLMINSAMPLESHADINGARBPROC)(GLclampf);

#define GL_ARB_shading_language_include 1

extern void glNamedStringARB(GLenum type, GLint namelen, const GLchar *name, GLint stringlen, const GLchar *string) API_DEPRECATED("No longer supported.", macos(10.6, 10.14));
extern void glDeleteNamedStringARB(GLint namelen, const GLchar *name) API_DEPRECATED("No longer supported.", macos(10.6, 10.14));
extern void glCompileShaderIncludeARB(GLuint shader, GLsizei count, const GLchar *const *path, const GLint *length) API_DEPRECATED("No longer supported.", macos(10.6, 10.14));
extern GLboolean glIsNamedStringARB(GLint namelen, const GLchar *name) API_DEPRECATED("No longer supported.", macos(10.6, 10.14));
extern void glGetNamedStringARB(GLint namelen, const GLchar *name, GLsizei bufSize, GLint *stringlen, GLchar *string) API_DEPRECATED("No longer supported.", macos(10.6, 10.14));
extern void glGetNamedStringivARB(GLint namelen, const GLchar *name, GLenum pname, GLint *params) API_DEPRECATED("No longer supported.", macos(10.6, 10.14));
typedef void (*PFNGLNAMEDSTRINGARBPROC)(GLenum, GLint, const GLchar *, GLint, const GLchar *);
typedef void (*PFNGLDELETENAMEDSTRINGARBPROC)(GLint, const GLchar *);
typedef void (*PFNGLCOMPILESHADERINCLUDEARBPROC)(GLuint, GLsizei, const GLchar *const *, const GLint *);
typedef GLboolean (*PFNGLISNAMEDSTRINGARBPROC)(GLint, const GLchar *);
typedef void (*PFNGLGETNAMEDSTRINGARBPROC)(GLint, const GLchar *, GLsizei, GLint *, GLchar *);
typedef void (*PFNGLGETNAMEDSTRINGIVARBPROC)(GLint, const GLchar *, GLenum, GLint *);

#define GL_ARB_texture_cube_map_array 1
#define GL_ARB_texture_gather 1
#define GL_ARB_texture_storage 1

extern void glTexStorage1D(GLenum target, GLsizei levels, GLenum internalformat, GLsizei width) API_DEPRECATED("No longer supported.", macos(10.6, 10.14));
extern void glTexStorage2D(GLenum target, GLsizei levels, GLenum internalformat, GLsizei width, GLsizei height) API_DEPRECATED("No longer supported.", macos(10.6, 10.14));
extern void glTexStorage3D(GLenum target, GLsizei levels, GLenum internalformat, GLsizei width, GLsizei height, GLsizei depth) API_DEPRECATED("No longer supported.", macos(10.6, 10.14));
typedef void (*PFNGLTEXSTORAGE1DPROC)(GLenum, GLsizei, GLenum, GLsizei);
typedef void (*PFNGLTEXSTORAGE2DPROC)(GLenum, GLsizei, GLenum, GLsizei, GLsizei);
typedef void (*PFNGLTEXSTORAGE3DPROC)(GLenum, GLsizei, GLenum, GLsizei, GLsizei, GLsizei);

#define GL_APPLE_container_object_shareable 1

#ifdef __cplusplus
}
#endif
