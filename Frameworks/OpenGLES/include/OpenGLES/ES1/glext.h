#pragma once
#include <os/availability.h>
#include <OpenGLES/ES1/gl.h>
#include <OpenGLES/OpenGLESAvailability.h>

#define GL_APPLE_copy_texture_levels 1
#define GL_APPLE_framebuffer_multisample 1
#define GL_APPLE_texture_2D_limited_npot 1
#define GL_APPLE_texture_format_BGRA8888 1
#define GL_APPLE_texture_max_level 1
#define GL_EXT_blend_minmax 1
#define GL_EXT_debug_label 1
#define GL_EXT_debug_marker 1
#define GL_EXT_discard_framebuffer 1
#define GL_EXT_map_buffer_range 1
#define GL_EXT_read_format_bgra 1
#define GL_EXT_texture_filter_anisotropic 1
#define GL_EXT_texture_lod_bias 1
#define GL_EXT_texture_storage 1
#define GL_IMG_read_format 1
#define GL_IMG_texture_compression_pvrtc 1
#define GL_OES_blend_equation_separate 1
#define GL_OES_blend_func_separate 1
#define GL_OES_blend_subtract 1
#define GL_OES_depth24 1
#define GL_OES_element_index_uint 1
#define GL_OES_fbo_render_mipmap 1
#define GL_OES_framebuffer_object 1
#define GL_OES_mapbuffer 1
#define GL_OES_packed_depth_stencil 1
#define GL_OES_rgb8_rgba8 1
#define GL_OES_stencil_wrap 1
#define GL_OES_stencil8 1
#define GL_OES_texture_mirrored_repeat 1
#define GL_OES_vertex_array_object 1
#define GL_RENDERBUFFER_SAMPLES_APPLE 0x8CAB
#define GL_FRAMEBUFFER_INCOMPLETE_MULTISAMPLE_APPLE 0x8D56
#define GL_MAX_SAMPLES_APPLE 0x8D57
#define GL_READ_FRAMEBUFFER_APPLE 0x8CA8
#define GL_DRAW_FRAMEBUFFER_APPLE 0x8CA9
#define GL_DRAW_FRAMEBUFFER_BINDING_APPLE 0x8CA6
#define GL_READ_FRAMEBUFFER_BINDING_APPLE 0x8CAA
#define GL_BGRA_EXT 0x80E1
#define GL_BGRA 0x80E1
#define GL_TEXTURE_MAX_LEVEL_APPLE 0x813D
#define GL_MIN_EXT 0x8007
#define GL_MAX_EXT 0x8008
#define GL_BUFFER_OBJECT_EXT 0x9151
#define GL_VERTEX_ARRAY_OBJECT_EXT 0x9154
#define GL_COLOR_EXT 0x1800
#define GL_DEPTH_EXT 0x1801
#define GL_STENCIL_EXT 0x1802
#define GL_MAP_READ_BIT_EXT 0x0001
#define GL_MAP_WRITE_BIT_EXT 0x0002
#define GL_MAP_INVALIDATE_RANGE_BIT_EXT 0x0004
#define GL_MAP_INVALIDATE_BUFFER_BIT_EXT 0x0008
#define GL_MAP_FLUSH_EXPLICIT_BIT_EXT 0x0010
#define GL_MAP_UNSYNCHRONIZED_BIT_EXT 0x0020
#define GL_UNSIGNED_SHORT_4_4_4_4_REV_EXT 0x8365
#define GL_UNSIGNED_SHORT_1_5_5_5_REV_EXT 0x8366
#define GL_UNSIGNED_SHORT_1_5_5_5_REV 0x8366
#define GL_UNSIGNED_SHORT_4_4_4_4_REV 0x8365
#define GL_TEXTURE_MAX_ANISOTROPY_EXT 0x84FE
#define GL_MAX_TEXTURE_MAX_ANISOTROPY_EXT 0x84FF
#define GL_MAX_TEXTURE_LOD_BIAS_EXT 0x84FD
#define GL_TEXTURE_FILTER_CONTROL_EXT 0x8500
#define GL_TEXTURE_LOD_BIAS_EXT 0x8501
#define GL_TEXTURE_IMMUTABLE_FORMAT_EXT 0x912F
#define GL_ALPHA8_EXT 0x803C
#define GL_LUMINANCE8_EXT 0x8040
#define GL_LUMINANCE8_ALPHA8_EXT 0x8045
#define GL_BGRA8_EXT 0x93A1
#define GL_BGRA_IMG 0x80E1
#define GL_UNSIGNED_SHORT_4_4_4_4_REV_IMG 0x8365
#define GL_COMPRESSED_RGB_PVRTC_4BPPV1_IMG 0x8C00
#define GL_COMPRESSED_RGB_PVRTC_2BPPV1_IMG 0x8C01
#define GL_COMPRESSED_RGBA_PVRTC_4BPPV1_IMG 0x8C02
#define GL_COMPRESSED_RGBA_PVRTC_2BPPV1_IMG 0x8C03
#define GL_BLEND_EQUATION_RGB_OES 0x8009
#define GL_BLEND_EQUATION_ALPHA_OES 0x883D
#define GL_BLEND_DST_RGB_OES 0x80C8
#define GL_BLEND_SRC_RGB_OES 0x80C9
#define GL_BLEND_DST_ALPHA_OES 0x80CA
#define GL_BLEND_SRC_ALPHA_OES 0x80CB
#define GL_BLEND_EQUATION_OES 0x8009
#define GL_FUNC_ADD_OES 0x8006
#define GL_FUNC_SUBTRACT_OES 0x800A
#define GL_FUNC_REVERSE_SUBTRACT_OES 0x800B
#define GL_DEPTH_COMPONENT24_OES 0x81A6
#define GL_UNSIGNED_INT_OES 0x1405
#define GL_FRAMEBUFFER_OES 0x8D40
#define GL_RENDERBUFFER_OES 0x8D41
#define GL_RGBA4_OES 0x8056
#define GL_RGB5_A1_OES 0x8057
#define GL_RGB565_OES 0x8D62
#define GL_DEPTH_COMPONENT16_OES 0x81A5
#define GL_RENDERBUFFER_WIDTH_OES 0x8D42
#define GL_RENDERBUFFER_HEIGHT_OES 0x8D43
#define GL_RENDERBUFFER_INTERNAL_FORMAT_OES 0x8D44
#define GL_RENDERBUFFER_RED_SIZE_OES 0x8D50
#define GL_RENDERBUFFER_GREEN_SIZE_OES 0x8D51
#define GL_RENDERBUFFER_BLUE_SIZE_OES 0x8D52
#define GL_RENDERBUFFER_ALPHA_SIZE_OES 0x8D53
#define GL_RENDERBUFFER_DEPTH_SIZE_OES 0x8D54
#define GL_RENDERBUFFER_STENCIL_SIZE_OES 0x8D55
#define GL_FRAMEBUFFER_ATTACHMENT_OBJECT_TYPE_OES 0x8CD0
#define GL_FRAMEBUFFER_ATTACHMENT_OBJECT_NAME_OES 0x8CD1
#define GL_FRAMEBUFFER_ATTACHMENT_TEXTURE_LEVEL_OES 0x8CD2
#define GL_FRAMEBUFFER_ATTACHMENT_TEXTURE_CUBE_MAP_FACE_OES 0x8CD3
#define GL_COLOR_ATTACHMENT0_OES 0x8CE0
#define GL_DEPTH_ATTACHMENT_OES 0x8D00
#define GL_STENCIL_ATTACHMENT_OES 0x8D20
#define GL_FRAMEBUFFER_COMPLETE_OES 0x8CD5
#define GL_FRAMEBUFFER_INCOMPLETE_ATTACHMENT_OES 0x8CD6
#define GL_FRAMEBUFFER_INCOMPLETE_MISSING_ATTACHMENT_OES 0x8CD7
#define GL_FRAMEBUFFER_INCOMPLETE_DIMENSIONS_OES 0x8CD9
#define GL_FRAMEBUFFER_INCOMPLETE_FORMATS_OES 0x8CDA
#define GL_FRAMEBUFFER_UNSUPPORTED_OES 0x8CDD
#define GL_FRAMEBUFFER_BINDING_OES 0x8CA6
#define GL_RENDERBUFFER_BINDING_OES 0x8CA7
#define GL_MAX_RENDERBUFFER_SIZE_OES 0x84E8
#define GL_INVALID_FRAMEBUFFER_OPERATION_OES 0x0506
#define GL_WRITE_ONLY_OES 0x88B9
#define GL_BUFFER_ACCESS_OES 0x88BB
#define GL_BUFFER_MAPPED_OES 0x88BC
#define GL_BUFFER_MAP_POINTER_OES 0x88BD
#define GL_DEPTH_STENCIL_OES 0x84F9
#define GL_UNSIGNED_INT_24_8_OES 0x84FA
#define GL_DEPTH24_STENCIL8_OES 0x88F0
#define GL_RGB8_OES 0x8051
#define GL_RGBA8_OES 0x8058
#define GL_INCR_WRAP_OES 0x8507
#define GL_DECR_WRAP_OES 0x8508
#define GL_STENCIL_INDEX8_OES 0x8D48
#define GL_MIRRORED_REPEAT_OES 0x8370
#define GL_VERTEX_ARRAY_BINDING_OES 0x85B5

#ifdef __cplusplus
extern "C" {
#endif

extern GLvoid glCopyTextureLevelsAPPLE(GLuint destinationTexture, GLuint sourceTexture, GLint sourceBaseLevel, GLsizei sourceLevelCount) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glRenderbufferStorageMultisampleAPPLE(GLenum target, GLsizei samples, GLenum internalformat, GLsizei width, GLsizei height) API_DEPRECATED("No longer supported.", ios(4.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glResolveMultisampleFramebufferAPPLE(void);
extern GLvoid glLabelObjectEXT(GLenum type, GLuint object, GLsizei length, const char *label) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGetObjectLabelEXT(GLenum type, GLuint object, GLsizei bufSize, GLsizei *length, char *label) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glInsertEventMarkerEXT(GLsizei length, const char *marker) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glPushGroupMarkerEXT(GLsizei length, const char *marker) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glPopGroupMarkerEXT(void) API_DEPRECATED("No longer supported.", ios(5.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glDiscardFramebufferEXT(GLenum target, GLsizei numAttachments, const GLenum *attachments) API_DEPRECATED("No longer supported.", ios(4.0, 12.0), tvos(9.0, 12.0));
#ifdef __OBJC__
extern GLvoid *glMapBufferRangeEXT(GLenum target, GLintptr offset, GLsizeiptr length, GLbitfield access) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
#else
extern GLvoid *glMapBufferRangeEXT(GLenum target, GLintptr offset, GLsizeiptr length, int access) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
#endif
extern GLvoid glFlushMappedBufferRangeEXT(GLenum target, GLintptr offset, GLsizeiptr length) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glTexStorage2DEXT(GLenum target, GLsizei levels, GLenum internalformat, GLsizei width, GLsizei height) API_DEPRECATED("No longer supported.", ios(6.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glBlendEquationSeparateOES(GLenum modeRGB, GLenum modeAlpha) API_DEPRECATED("No longer supported.", ios(3.1, 12.0), tvos(9.0, 12.0));
extern GLvoid glBlendFuncSeparateOES(GLenum srcRGB, GLenum dstRGB, GLenum srcAlpha, GLenum dstAlpha) API_DEPRECATED("No longer supported.", ios(3.1, 12.0), tvos(9.0, 12.0));
extern GLvoid glBlendEquationOES(GLenum mode);
extern GLboolean glIsRenderbufferOES(GLuint renderbuffer) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glBindRenderbufferOES(GLenum target, GLuint renderbuffer) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glDeleteRenderbuffersOES(GLsizei n, const GLuint *renderbuffers) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGenRenderbuffersOES(GLsizei n, GLuint *renderbuffers) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glRenderbufferStorageOES(GLenum target, GLenum internalformat, GLsizei width, GLsizei height) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGetRenderbufferParameterivOES(GLenum target, GLenum pname, GLint *params) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLboolean glIsFramebufferOES(GLuint framebuffer) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glBindFramebufferOES(GLenum target, GLuint framebuffer) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glDeleteFramebuffersOES(GLsizei n, const GLuint *framebuffers) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGenFramebuffersOES(GLsizei n, GLuint *framebuffers) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLenum glCheckFramebufferStatusOES(GLenum target) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glFramebufferRenderbufferOES(GLenum target, GLenum attachment, GLenum renderbuffertarget, GLuint renderbuffer) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glFramebufferTexture2DOES(GLenum target, GLenum attachment, GLenum textarget, GLuint texture, GLint level) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGetFramebufferAttachmentParameterivOES(GLenum target, GLenum attachment, GLenum pname, GLint *params) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGenerateMipmapOES(GLenum target) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGetBufferPointervOES(GLenum target, GLenum pname, GLvoid **params) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLvoid *glMapBufferOES(GLenum target, GLenum access) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLboolean glUnmapBufferOES(GLenum target) API_DEPRECATED("No longer supported.", ios(2.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glBindVertexArrayOES(GLuint array) API_DEPRECATED("No longer supported.", ios(4.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glDeleteVertexArraysOES(GLsizei n, const GLuint *arrays) API_DEPRECATED("No longer supported.", ios(4.0, 12.0), tvos(9.0, 12.0));
extern GLvoid glGenVertexArraysOES(GLsizei n, GLuint *arrays) API_DEPRECATED("No longer supported.", ios(4.0, 12.0), tvos(9.0, 12.0));
extern GLboolean glIsVertexArrayOES(GLuint array) API_DEPRECATED("No longer supported.", ios(4.0, 12.0), tvos(9.0, 12.0));

#ifdef __cplusplus
}
#endif
