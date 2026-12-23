#pragma once
#include <os/availability.h>
#include <OpenGLES/ES2/gl.h>
#include <Availability.h>

#define GL_APPLE_clip_distance 1
#define GL_APPLE_color_buffer_packed_float 1
#define GL_APPLE_copy_texture_levels 1
#define GL_APPLE_framebuffer_multisample 1
#define GL_APPLE_rgb_422 1
#define GL_APPLE_sync 1
#define GL_APPLE_texture_format_BGRA8888 1
#define GL_APPLE_texture_max_level 1
#define GL_APPLE_texture_packed_float 1
#define GL_EXT_blend_minmax 1
#define GL_EXT_color_buffer_half_float 1
#define GL_EXT_debug_label 1
#define GL_EXT_debug_marker 1
#define GL_EXT_discard_framebuffer 1
#define GL_EXT_draw_instanced 1
#define GL_EXT_instanced_arrays 1
#define GL_EXT_map_buffer_range 1
#define GL_EXT_occlusion_query_boolean 1
#define GL_EXT_pvrtc_sRGB 1
#define GL_EXT_read_format_bgra 1
#define GL_EXT_separate_shader_objects 1
#define GL_EXT_shader_framebuffer_fetch 1
#define GL_EXT_shader_texture_lod 1
#define GL_EXT_shadow_samplers 1
#define GL_EXT_sRGB 1
#define GL_EXT_texture_filter_anisotropic 1
#define GL_EXT_texture_rg 1
#define GL_EXT_texture_storage 1
#define GL_IMG_read_format 1
#define GL_IMG_texture_compression_pvrtc 1
#define GL_OES_depth_texture 1
#define GL_OES_depth24 1
#define GL_OES_element_index_uint 1
#define GL_OES_fbo_render_mipmap 1
#define GL_OES_mapbuffer 1
#define GL_OES_packed_depth_stencil 1
#define GL_OES_rgb8_rgba8 1
#define GL_OES_standard_derivatives 1
#define GL_OES_texture_float 1
#define GL_OES_texture_half_float 1
#define GL_OES_texture_half_float_linear 1
#define GL_OES_vertex_array_object 1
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
#define GL_RENDERBUFFER_SAMPLES_APPLE 0x8CAB
#define GL_FRAMEBUFFER_INCOMPLETE_MULTISAMPLE_APPLE 0x8D56
#define GL_MAX_SAMPLES_APPLE 0x8D57
#define GL_READ_FRAMEBUFFER_APPLE 0x8CA8
#define GL_DRAW_FRAMEBUFFER_APPLE 0x8CA9
#define GL_DRAW_FRAMEBUFFER_BINDING_APPLE 0x8CA6
#define GL_READ_FRAMEBUFFER_BINDING_APPLE 0x8CAA
#define GL_UNSIGNED_INT_10F_11F_11F_REV_APPLE 0x8C3B
#define GL_UNSIGNED_INT_5_9_9_9_REV_APPLE 0x8C3E
#define GL_RGB_422_APPLE 0x8A1F
#define GL_UNSIGNED_SHORT_8_8_APPLE 0x85BA
#define GL_UNSIGNED_SHORT_8_8_REV_APPLE 0x85BB
#define GL_MAX_SERVER_WAIT_TIMEOUT_APPLE 0x9111
#define GL_OBJECT_TYPE_APPLE 0x9112
#define GL_SYNC_CONDITION_APPLE 0x9113
#define GL_SYNC_STATUS_APPLE 0x9114
#define GL_SYNC_FLAGS_APPLE 0x9115
#define GL_SYNC_FENCE_APPLE 0x9116
#define GL_SYNC_GPU_COMMANDS_COMPLETE_APPLE 0x9117
#define GL_UNSIGNALED_APPLE 0x9118
#define GL_SIGNALED_APPLE 0x9119
#define GL_ALREADY_SIGNALED_APPLE 0x911A
#define GL_TIMEOUT_EXPIRED_APPLE 0x911B
#define GL_CONDITION_SATISFIED_APPLE 0x911C
#define GL_WAIT_FAILED_APPLE 0x911D
#define GL_SYNC_FLUSH_COMMANDS_BIT_APPLE 0x00000001
#define GL_TIMEOUT_IGNORED_APPLE 0xFFFFFFFFFFFFFFFFull
#define GL_SYNC_OBJECT_APPLE 0x8A53
#define GL_BGRA_EXT 0x80E1
#define GL_BGRA 0x80E1
#define GL_TEXTURE_MAX_LEVEL_APPLE 0x813D
#define GL_MIN_EXT 0x8007
#define GL_MAX_EXT 0x8008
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
#define GL_COLOR_EXT 0x1800
#define GL_DEPTH_EXT 0x1801
#define GL_STENCIL_EXT 0x1802
#define GL_VERTEX_ATTRIB_ARRAY_DIVISOR_EXT 0x88FE
#define GL_MAP_READ_BIT_EXT 0x0001
#define GL_MAP_WRITE_BIT_EXT 0x0002
#define GL_MAP_INVALIDATE_RANGE_BIT_EXT 0x0004
#define GL_MAP_INVALIDATE_BUFFER_BIT_EXT 0x0008
#define GL_MAP_FLUSH_EXPLICIT_BIT_EXT 0x0010
#define GL_MAP_UNSYNCHRONIZED_BIT_EXT 0x0020
#define GL_ANY_SAMPLES_PASSED_EXT 0x8C2F
#define GL_ANY_SAMPLES_PASSED_CONSERVATIVE_EXT 0x8D6A
#define GL_CURRENT_QUERY_EXT 0x8865
#define GL_QUERY_RESULT_EXT 0x8866
#define GL_QUERY_RESULT_AVAILABLE_EXT 0x8867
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
#define GL_SRGB_EXT 0x8C40
#define GL_SRGB_ALPHA_EXT 0x8C42
#define GL_SRGB8_ALPHA8_EXT 0x8C43
#define GL_FRAMEBUFFER_ATTACHMENT_COLOR_ENCODING_EXT 0x8210
#define GL_TEXTURE_MAX_ANISOTROPY_EXT 0x84FE
#define GL_MAX_TEXTURE_MAX_ANISOTROPY_EXT 0x84FF
#define GL_RED_EXT 0x1903
#define GL_RG_EXT 0x8227
#define GL_R8_EXT 0x8229
#define GL_RG8_EXT 0x822B
#define GL_TEXTURE_IMMUTABLE_FORMAT_EXT 0x912F
#define GL_ALPHA8_EXT 0x803C
#define GL_LUMINANCE8_EXT 0x8040
#define GL_LUMINANCE8_ALPHA8_EXT 0x8045
#define GL_BGRA8_EXT 0x93A1
#define GL_RGBA32F_EXT 0x8814
#define GL_RGB32F_EXT 0x8815
#define GL_RG32F_EXT 0x8230
#define GL_R32F_EXT 0x822E
#define GL_ALPHA32F_EXT 0x8816
#define GL_LUMINANCE32F_EXT 0x8818
#define GL_LUMINANCE_ALPHA32F_EXT 0x8819
#define GL_ALPHA16F_EXT 0x881C
#define GL_LUMINANCE16F_EXT 0x881E
#define GL_LUMINANCE_ALPHA16F_EXT 0x881F
#define GL_DEPTH_COMPONENT32_OES 0x81A7
#define GL_RGB_RAW_422_APPLE 0x8A51
#define GL_BGRA_IMG 0x80E1
#define GL_UNSIGNED_SHORT_4_4_4_4_REV_IMG 0x8365
#define GL_COMPRESSED_RGB_PVRTC_4BPPV1_IMG 0x8C00
#define GL_COMPRESSED_RGB_PVRTC_2BPPV1_IMG 0x8C01
#define GL_COMPRESSED_RGBA_PVRTC_4BPPV1_IMG 0x8C02
#define GL_COMPRESSED_RGBA_PVRTC_2BPPV1_IMG 0x8C03
#define GL_DEPTH_COMPONENT24_OES 0x81A6
#define GL_WRITE_ONLY_OES 0x88B9
#define GL_BUFFER_ACCESS_OES 0x88BB
#define GL_BUFFER_MAPPED_OES 0x88BC
#define GL_BUFFER_MAP_POINTER_OES 0x88BD
#define GL_DEPTH_STENCIL_OES 0x84F9
#define GL_UNSIGNED_INT_24_8_OES 0x84FA
#define GL_DEPTH24_STENCIL8_OES 0x88F0
#define GL_RGB8_OES 0x8051
#define GL_RGBA8_OES 0x8058
#define GL_FRAGMENT_SHADER_DERIVATIVE_HINT_OES 0x8B8B
#define GL_HALF_FLOAT_OES 0x8D61
#define GL_VERTEX_ARRAY_BINDING_OES 0x85B5

#ifdef __cplusplus
extern "C" {
#endif

extern GLvoid glCopyTextureLevelsAPPLE(GLuint destinationTexture, GLuint sourceTexture, GLint sourceBaseLevel, GLsizei sourceLevelCount) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glRenderbufferStorageMultisampleAPPLE(GLenum target, GLsizei samples, GLenum internalformat, GLsizei width, GLsizei height) API_DEPRECATED("No longer supported.", ios(4.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glResolveMultisampleFramebufferAPPLE(void) API_DEPRECATED("No longer supported.", ios(4.0, 12.0), tvos(9.0, 12.0));
#ifdef __OBJC__
extern GLsync glFenceSyncAPPLE(GLenum condition, GLbitfield flags) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
#else
extern GLsync glFenceSyncAPPLE(GLenum condition, int flags) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
#endif
extern GLboolean glIsSyncAPPLE(GLsync sync) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
extern void glDeleteSyncAPPLE(GLsync sync) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
#ifdef __OBJC__
extern GLenum glClientWaitSyncAPPLE(GLsync sync, GLbitfield flags, GLuint64 timeout) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
#else
extern GLenum glClientWaitSyncAPPLE(GLsync sync, int flags, GLuint64 timeout) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
#endif
#ifdef __OBJC__
extern void glWaitSyncAPPLE(GLsync sync, GLbitfield flags, GLuint64 timeout) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
#else
extern void glWaitSyncAPPLE(GLsync sync, int flags, GLuint64 timeout) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
#endif
extern void glGetInteger64vAPPLE(GLenum pname, GLint64 *params) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
extern void glGetSyncivAPPLE(GLsync sync, GLenum pname, GLsizei bufSize, GLsizei *length, GLint *values) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glLabelObjectEXT(GLenum type, GLuint object, GLsizei length, const GLchar *label) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGetObjectLabelEXT(GLenum type, GLuint object, GLsizei bufSize, GLsizei *length, GLchar *label) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glInsertEventMarkerEXT(GLsizei length, const GLchar *marker) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glPushGroupMarkerEXT(GLsizei length, const GLchar *marker) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glPopGroupMarkerEXT(void) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glDiscardFramebufferEXT(GLenum target, GLsizei numAttachments, const GLenum *attachments) API_DEPRECATED("No longer supported.", ios(4.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glDrawArraysInstancedEXT(GLenum mode, GLint first, GLsizei count, GLsizei instanceCount) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glDrawElementsInstancedEXT(GLenum mode, GLsizei count, GLenum type, const GLvoid *indices, GLsizei instanceCount) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glVertexAttribDivisorEXT(GLuint index, GLuint divisor) API_DEPRECATED("No longer supported.", ios(7.0, 12.0), tvos(9.0, 12.0));
#ifdef __OBJC__
extern GLvoid *glMapBufferRangeEXT(GLenum target, GLintptr offset, GLsizeiptr length, GLbitfield access) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
#else
extern GLvoid *glMapBufferRangeEXT(GLenum target, GLintptr offset, GLsizeiptr length, int access) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
#endif
extern GLvoid glFlushMappedBufferRangeEXT(GLenum target, GLintptr offset, GLsizeiptr length) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGenQueriesEXT(GLsizei n, GLuint *ids) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glDeleteQueriesEXT(GLsizei n, const GLuint *ids) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLboolean glIsQueryEXT(GLuint id) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glBeginQueryEXT(GLenum target, GLuint id) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glEndQueryEXT(GLenum target) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGetQueryivEXT(GLenum target, GLenum pname, GLint *params) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGetQueryObjectuivEXT(GLuint id, GLenum pname, GLuint *params) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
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
extern GLvoid glProgramUniform1ivEXT(GLuint program, GLint location, GLsizei count, const GLint *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform2ivEXT(GLuint program, GLint location, GLsizei count, const GLint *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform3ivEXT(GLuint program, GLint location, GLsizei count, const GLint *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform4ivEXT(GLuint program, GLint location, GLsizei count, const GLint *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform1fvEXT(GLuint program, GLint location, GLsizei count, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform2fvEXT(GLuint program, GLint location, GLsizei count, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform3fvEXT(GLuint program, GLint location, GLsizei count, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniform4fvEXT(GLuint program, GLint location, GLsizei count, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniformMatrix2fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniformMatrix3fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glProgramUniformMatrix4fvEXT(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glTexStorage2DEXT(GLenum target, GLsizei levels, GLenum internalformat, GLsizei width, GLsizei height) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGetBufferPointervOES(GLenum target, GLenum pname, GLvoid **params) API_DEPRECATED("No longer supported.", tvos(9.0, 12.0));
extern GLvoid *glMapBufferOES(GLenum target, GLenum access) API_DEPRECATED("No longer supported.", tvos(9.0, 12.0));
extern GLboolean glUnmapBufferOES(GLenum target) API_DEPRECATED("No longer supported.", tvos(9.0, 12.0));
extern GLvoid glBindVertexArrayOES(GLuint array) API_DEPRECATED("No longer supported.", ios(4.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glDeleteVertexArraysOES(GLsizei n, const GLuint *arrays) API_DEPRECATED("No longer supported.", ios(4.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGenVertexArraysOES(GLsizei n, GLuint *arrays) API_DEPRECATED("No longer supported.", ios(4.0, 12.0), tvos(9.0, 12.0));
extern GLboolean glIsVertexArrayOES(GLuint array) API_DEPRECATED("No longer supported.", ios(4.0, 12.0), tvos(9.0, 12.0));

#ifdef __cplusplus
}
#endif
