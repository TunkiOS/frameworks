#pragma once
#include <os/availability.h>
#include <OpenGLES/ES3/gl.h>
#include <OpenGLES/OpenGLESAvailability.h>

#define GL_APPLE_clip_distance 1
#define GL_APPLE_color_buffer_packed_float 1
#define GL_APPLE_copy_texture_levels 1
#define GL_APPLE_rgb_422 1
#define GL_APPLE_texture_format_BGRA8888 1
#define GL_EXT_color_buffer_half_float 1
#define GL_EXT_debug_label 1
#define GL_EXT_debug_marker 1
#define GL_EXT_pvrtc_sRGB 1
#define GL_EXT_read_format_bgra 1
#define GL_EXT_separate_shader_objects 1
#define GL_EXT_shader_framebuffer_fetch 1
#define GL_EXT_shader_texture_lod 1
#define GL_EXT_shadow_samplers 1
#define GL_EXT_shader_framebuffer_fetch 1
#define GL_EXT_texture_filter_anisotropic 1
#define GL_IMG_read_format 1
#define GL_IMG_texture_compression_pvrtc 1
#define GL_KHR_texture_compression_astc_ldr 1
#define GL_OES_standard_derivatives 1
#define GL_R11F_G11F_B10F_APPLE 0x8C3A
#define GL_RGB9_E5_APPLE 0x8C3D
#define GL_CLIP_DISTANCE0_APPLE 0x3000
#define GL_CLIP_DISTANCE1_APPLE 0x3001
#define GL_CLIP_DISTANCE2_APPLE 0x3002
#define GL_CLIP_DISTANCE3_APPLE 0x3003
#define GL_CLIP_DISTANCE4_APPLE 0x3004
#define GL_CLIP_DISTANCE5_APPLE 0x3005
#define GL_CLIP_DISTANCE6_APPLE 0x3006
#define GL_CLIP_DISTANCE7_APPLE 0x3007
#define GL_MAX_CLIP_DISTANCES_APPLE 0x0D32
#define GL_RGB_422_APPLE 0x8A1F
#define GL_UNSIGNED_SHORT_8_8_APPLE 0x85BA
#define GL_UNSIGNED_SHORT_8_8_REV_APPLE 0x85BB
#define GL_RGB_RAW_422_APPLE 0x8A51
#define GL_BGRA_EXT 0x80E1
#define GL_BGRA8_EXT 0x93A1
#define GL_BGRA 0x80E1
#define GL_RGBA16F_EXT 0x881A
#define GL_RGB16F_EXT 0x881B
#define GL_RG16F_EXT 0x822F
#define GL_R16F_EXT 0x822D
#define GL_FRAMEBUFFER_ATTACHMENT_COMPONENT_TYPE_EXT 0x8211
#define GL_UNSIGNED_NORMALIZED_EXT 0x8C17
#define GL_BUFFER_OBJECT_EXT 0x9151
#define GL_SHADER_OBJECT_EXT 0x8B48
#define GL_PROGRAM_OBJECT_EXT 0x8B40
#define GL_QUERY_OBJECT_EXT 0x9153
#define GL_VERTEX_ARRAY_OBJECT_EXT 0x9154
#define GL_PROGRAM_PIPELINE_OBJECT_EXT 0x8A4F
#define GL_SYNC_OBJECT_APPLE 0x8A53
#define GL_SAMPLER 0x82E6
#define GL_COMPRESSED_SRGB_PVRTC_2BPPV1_EXT 0x8A54
#define GL_COMPRESSED_SRGB_PVRTC_4BPPV1_EXT 0x8A55
#define GL_COMPRESSED_SRGB_ALPHA_PVRTC_2BPPV1_EXT 0x8A56
#define GL_COMPRESSED_SRGB_ALPHA_PVRTC_4BPPV1_EXT 0x8A57
#define GL_UNSIGNED_SHORT_4_4_4_4_REV_EXT 0x8365
#define GL_UNSIGNED_SHORT_1_5_5_5_REV_EXT 0x8366
#define GL_UNSIGNED_SHORT_1_5_5_5_REV 0x8366
#define GL_UNSIGNED_SHORT_4_4_4_4_REV 0x8365
#define GL_VERTEX_SHADER_BIT_EXT 0x00000001
#define GL_FRAGMENT_SHADER_BIT_EXT 0x00000002
#define GL_ALL_SHADER_BITS_EXT 0xFFFFFFFF
#define GL_PROGRAM_SEPARABLE_EXT 0x8258
#define GL_ACTIVE_PROGRAM_EXT 0x8259
#define GL_PROGRAM_PIPELINE_BINDING_EXT 0x825A
#define GL_FRAGMENT_SHADER_DISCARDS_SAMPLES_EXT 0x8A52
#define GL_TEXTURE_COMPARE_MODE_EXT 0x884C
#define GL_TEXTURE_COMPARE_FUNC_EXT 0x884D
#define GL_COMPARE_REF_TO_TEXTURE_EXT 0x884E
#define GL_SAMPLER_2D_SHADOW_EXT 0x8B62
#define GL_TEXTURE_MAX_ANISOTROPY_EXT 0x84FE
#define GL_MAX_TEXTURE_MAX_ANISOTROPY_EXT 0x84FF
#define GL_BGRA_IMG 0x80E1
#define GL_UNSIGNED_SHORT_4_4_4_4_REV_IMG 0x8365
#define GL_COMPRESSED_RGB_PVRTC_4BPPV1_IMG 0x8C00
#define GL_COMPRESSED_RGB_PVRTC_2BPPV1_IMG 0x8C01
#define GL_COMPRESSED_RGBA_PVRTC_4BPPV1_IMG 0x8C02
#define GL_COMPRESSED_RGBA_PVRTC_2BPPV1_IMG 0x8C03
#define GL_COMPRESSED_RGBA_ASTC_4x4_KHR 0x93B0
#define GL_COMPRESSED_RGBA_ASTC_5x4_KHR 0x93B1
#define GL_COMPRESSED_RGBA_ASTC_5x5_KHR 0x93B2
#define GL_COMPRESSED_RGBA_ASTC_6x5_KHR 0x93B3
#define GL_COMPRESSED_RGBA_ASTC_6x6_KHR 0x93B4
#define GL_COMPRESSED_RGBA_ASTC_8x5_KHR 0x93B5
#define GL_COMPRESSED_RGBA_ASTC_8x6_KHR 0x93B6
#define GL_COMPRESSED_RGBA_ASTC_8x8_KHR 0x93B7
#define GL_COMPRESSED_RGBA_ASTC_10x5_KHR 0x93B8
#define GL_COMPRESSED_RGBA_ASTC_10x6_KHR 0x93B9
#define GL_COMPRESSED_RGBA_ASTC_10x8_KHR 0x93BA
#define GL_COMPRESSED_RGBA_ASTC_10x10_KHR 0x93BB
#define GL_COMPRESSED_RGBA_ASTC_12x10_KHR 0x93BC
#define GL_COMPRESSED_RGBA_ASTC_12x12_KHR 0x93BD
#define GL_COMPRESSED_SRGB8_ALPHA8_ASTC_4x4_KHR 0x93D0
#define GL_COMPRESSED_SRGB8_ALPHA8_ASTC_5x4_KHR 0x93D1
#define GL_COMPRESSED_SRGB8_ALPHA8_ASTC_5x5_KHR 0x93D2
#define GL_COMPRESSED_SRGB8_ALPHA8_ASTC_6x5_KHR 0x93D3
#define GL_COMPRESSED_SRGB8_ALPHA8_ASTC_6x6_KHR 0x93D4
#define GL_COMPRESSED_SRGB8_ALPHA8_ASTC_8x5_KHR 0x93D5
#define GL_COMPRESSED_SRGB8_ALPHA8_ASTC_8x6_KHR 0x93D6
#define GL_COMPRESSED_SRGB8_ALPHA8_ASTC_8x8_KHR 0x93D7
#define GL_COMPRESSED_SRGB8_ALPHA8_ASTC_10x5_KHR 0x93D8
#define GL_COMPRESSED_SRGB8_ALPHA8_ASTC_10x6_KHR 0x93D9
#define GL_COMPRESSED_SRGB8_ALPHA8_ASTC_10x8_KHR 0x93DA
#define GL_COMPRESSED_SRGB8_ALPHA8_ASTC_10x10_KHR 0x93DB
#define GL_COMPRESSED_SRGB8_ALPHA8_ASTC_12x10_KHR 0x93DC
#define GL_COMPRESSED_SRGB8_ALPHA8_ASTC_12x12_KHR 0x93DD
#define GL_FRAGMENT_SHADER_DERIVATIVE_HINT_OES 0x8B8B

#ifdef __cplusplus
extern "C" {
#endif

extern GLvoid glCopyTextureLevelsAPPLE(GLuint destinationTexture, GLuint sourceTexture, GLint sourceBaseLevel, GLsizei sourceLevelCount) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glLabelObjectEXT(GLenum type, GLuint object, GLsizei length, const GLchar *label) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGetObjectLabelEXT(GLenum type, GLuint object, GLsizei bufSize, GLsizei *length, GLchar *label) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glInsertEventMarkerEXT(GLsizei length, const GLchar *marker) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glPushGroupMarkerEXT(GLsizei length, const GLchar *marker) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glPopGroupMarkerEXT(void) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
#ifdef __OBJC__
extern GLvoid glUseProgramStagesEXT(GLuint pipeline, GLbitfield stages, GLuint program) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
#else
extern GLvoid glUseProgramStagesEXT(GLuint pipeline, int stages, GLuint program) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
#endif
extern GLvoid glActiveShaderProgramEXT(GLuint pipeline, GLuint program) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLuint glCreateShaderProgramvEXT(GLenum type, GLsizei count, const GLchar *const *strings) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glBindProgramPipelineEXT(GLuint pipeline) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glDeleteProgramPipelinesEXT(GLsizei n, const GLuint *pipelines) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGenProgramPipelinesEXT(GLsizei n, GLuint *pipelines) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLboolean glIsProgramPipelineEXT(GLuint pipeline) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramParameteriEXT(GLuint program, GLenum pname, GLint value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGetProgramPipelineivEXT(GLuint pipeline, GLenum pname, GLint *params) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glValidateProgramPipelineEXT(GLuint pipeline) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGetProgramPipelineInfoLogEXT(GLuint pipeline, GLsizei bufSize, GLsizei *length, GLchar *infoLog) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform1iEXT(GLuint program, GLint location, GLint x) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform2iEXT(GLuint program, GLint location, GLint x, GLint y) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform3iEXT(GLuint program, GLint location, GLint x, GLint y, GLint z) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform4iEXT(GLuint program, GLint location, GLint x, GLint y, GLint z, GLint w) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform1fEXT(GLuint program, GLint location, GLfloat x) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform2fEXT(GLuint program, GLint location, GLfloat x, GLfloat y) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform3fEXT(GLuint program, GLint location, GLfloat x, GLfloat y, GLfloat z) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform4fEXT(GLuint program, GLint location, GLfloat x, GLfloat y, GLfloat z, GLfloat w) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform1uiEXT(GLuint program, GLint location, GLuint x) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform2uiEXT(GLuint program, GLint location, GLuint x, GLuint y) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform3uiEXT(GLuint program, GLint location, GLuint x, GLuint y, GLuint z) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform4uiEXT(GLuint program, GLint location, GLuint x, GLuint y, GLuint z, GLuint w) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform1ivEXT(GLuint program, GLint location, GLsizei count, const GLint *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform2ivEXT(GLuint program, GLint location, GLsizei count, const GLint *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform3ivEXT(GLuint program, GLint location, GLsizei count, const GLint *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform4ivEXT(GLuint program, GLint location, GLsizei count, const GLint *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform1fvEXT(GLuint program, GLint location, GLsizei count, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform2fvEXT(GLuint program, GLint location, GLsizei count, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform3fvEXT(GLuint program, GLint location, GLsizei count, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform4fvEXT(GLuint program, GLint location, GLsizei count, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform1uivEXT(GLuint program, GLint location, GLsizei count, const GLuint *value) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform2uivEXT(GLuint program, GLint location, GLsizei count, const GLuint *value) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform3uivEXT(GLuint program, GLint location, GLsizei count, const GLuint *value) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform4uivEXT(GLuint program, GLint location, GLsizei count, const GLuint *value) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniformMatrix2fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniformMatrix3fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniformMatrix4fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniformMatrix2x3fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniformMatrix3x2fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniformMatrix2x4fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniformMatrix4x2fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniformMatrix3x4fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniformMatrix4x3fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));

#ifdef __cplusplus
}
#endif
