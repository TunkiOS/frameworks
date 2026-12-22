#pragma once
#include <os/availability.h>
#include <OpenGL/gltypes.h>
#include <OpenGL/OpenGLAvailability.h>

#define GL_COMPARE_REF_TO_TEXTURE 0x884E
#define GL_CLIP_DISTANCE0 0x3000
#define GL_CLIP_DISTANCE1 0x3001
#define GL_CLIP_DISTANCE2 0x3002
#define GL_CLIP_DISTANCE3 0x3003
#define GL_CLIP_DISTANCE4 0x3004
#define GL_CLIP_DISTANCE5 0x3005
#define GL_CLIP_DISTANCE6 0x3006
#define GL_CLIP_DISTANCE7 0x3007
#define GL_MAX_CLIP_DISTANCES 0x0D32
#define GL_MAJOR_VERSION 0x821B
#define GL_MINOR_VERSION 0x821C
#define GL_NUM_EXTENSIONS 0x821D
#define GL_CONTEXT_FLAGS 0x821E
#define GL_COMPRESSED_RED 0x8225
#define GL_COMPRESSED_RG 0x8226
#define GL_CONTEXT_FLAG_FORWARD_COMPATIBLE_BIT 0x0001
#define GL_RGBA32F 0x8814
#define GL_RGB32F 0x8815
#define GL_RGBA16F 0x881A
#define GL_RGB16F 0x881B
#define GL_VERTEX_ATTRIB_ARRAY_INTEGER 0x88FD
#define GL_MAX_ARRAY_TEXTURE_LAYERS 0x88FF
#define GL_MIN_PROGRAM_TEXEL_OFFSET 0x8904
#define GL_MAX_PROGRAM_TEXEL_OFFSET 0x8905
#define GL_CLAMP_READ_COLOR 0x891C
#define GL_FIXED_ONLY 0x891D
#define GL_MAX_VARYING_COMPONENTS 0x8B4B
#define GL_TEXTURE_1D_ARRAY 0x8C18
#define GL_PROXY_TEXTURE_1D_ARRAY 0x8C19
#define GL_TEXTURE_2D_ARRAY 0x8C1A
#define GL_PROXY_TEXTURE_2D_ARRAY 0x8C1B
#define GL_TEXTURE_BINDING_1D_ARRAY 0x8C1C
#define GL_TEXTURE_BINDING_2D_ARRAY 0x8C1D
#define GL_R11F_G11F_B10F 0x8C3A
#define GL_UNSIGNED_INT_10F_11F_11F_REV 0x8C3B
#define GL_RGB9_E5 0x8C3D
#define GL_UNSIGNED_INT_5_9_9_9_REV 0x8C3E
#define GL_TEXTURE_SHARED_SIZE 0x8C3F
#define GL_TRANSFORM_FEEDBACK_VARYING_MAX_LENGTH 0x8C76
#define GL_TRANSFORM_FEEDBACK_BUFFER_MODE 0x8C7F
#define GL_MAX_TRANSFORM_FEEDBACK_SEPARATE_COMPONENTS 0x8C80
#define GL_TRANSFORM_FEEDBACK_VARYINGS 0x8C83
#define GL_TRANSFORM_FEEDBACK_BUFFER_START 0x8C84
#define GL_TRANSFORM_FEEDBACK_BUFFER_SIZE 0x8C85
#define GL_PRIMITIVES_GENERATED 0x8C87
#define GL_TRANSFORM_FEEDBACK_PRIMITIVES_WRITTEN 0x8C88
#define GL_RASTERIZER_DISCARD 0x8C89
#define GL_MAX_TRANSFORM_FEEDBACK_INTERLEAVED_COMPONENTS 0x8C8A
#define GL_MAX_TRANSFORM_FEEDBACK_SEPARATE_ATTRIBS 0x8C8B
#define GL_INTERLEAVED_ATTRIBS 0x8C8C
#define GL_SEPARATE_ATTRIBS 0x8C8D
#define GL_TRANSFORM_FEEDBACK_BUFFER 0x8C8E
#define GL_TRANSFORM_FEEDBACK_BUFFER_BINDING 0x8C8F
#define GL_RGBA32UI 0x8D70
#define GL_RGB32UI 0x8D71
#define GL_RGBA16UI 0x8D76
#define GL_RGB16UI 0x8D77
#define GL_RGBA8UI 0x8D7C
#define GL_RGB8UI 0x8D7D
#define GL_RGBA32I 0x8D82
#define GL_RGB32I 0x8D83
#define GL_RGBA16I 0x8D88
#define GL_RGB16I 0x8D89
#define GL_RGBA8I 0x8D8E
#define GL_RGB8I 0x8D8F
#define GL_RED_INTEGER 0x8D94
#define GL_GREEN_INTEGER 0x8D95
#define GL_BLUE_INTEGER 0x8D96
#define GL_RGB_INTEGER 0x8D98
#define GL_RGBA_INTEGER 0x8D99
#define GL_BGR_INTEGER 0x8D9A
#define GL_BGRA_INTEGER 0x8D9B
#define GL_SAMPLER_1D_ARRAY 0x8DC0
#define GL_SAMPLER_2D_ARRAY 0x8DC1
#define GL_SAMPLER_1D_ARRAY_SHADOW 0x8DC3
#define GL_SAMPLER_2D_ARRAY_SHADOW 0x8DC4
#define GL_SAMPLER_CUBE_SHADOW 0x8DC5
#define GL_UNSIGNED_INT_VEC2 0x8DC6
#define GL_UNSIGNED_INT_VEC3 0x8DC7
#define GL_UNSIGNED_INT_VEC4 0x8DC8
#define GL_INT_SAMPLER_1D 0x8DC9
#define GL_INT_SAMPLER_2D 0x8DCA
#define GL_INT_SAMPLER_3D 0x8DCB
#define GL_INT_SAMPLER_CUBE 0x8DCC
#define GL_INT_SAMPLER_1D_ARRAY 0x8DCE
#define GL_INT_SAMPLER_2D_ARRAY 0x8DCF
#define GL_UNSIGNED_INT_SAMPLER_1D 0x8DD1
#define GL_UNSIGNED_INT_SAMPLER_2D 0x8DD2
#define GL_UNSIGNED_INT_SAMPLER_3D 0x8DD3
#define GL_UNSIGNED_INT_SAMPLER_CUBE 0x8DD4
#define GL_UNSIGNED_INT_SAMPLER_1D_ARRAY 0x8DD6
#define GL_UNSIGNED_INT_SAMPLER_2D_ARRAY 0x8DD7
#define GL_QUERY_WAIT 0x8E13
#define GL_QUERY_NO_WAIT 0x8E14
#define GL_QUERY_BY_REGION_WAIT 0x8E15
#define GL_QUERY_BY_REGION_NO_WAIT 0x8E16
#define GL_BUFFER_ACCESS_FLAGS 0x911F
#define GL_BUFFER_MAP_LENGTH 0x9120
#define GL_BUFFER_MAP_OFFSET 0x9121
#define GL_SAMPLER_2D_RECT 0x8B63
#define GL_SAMPLER_2D_RECT_SHADOW 0x8B64
#define GL_SAMPLER_BUFFER 0x8DC2
#define GL_INT_SAMPLER_2D_RECT 0x8DCD
#define GL_INT_SAMPLER_BUFFER 0x8DD0
#define GL_UNSIGNED_INT_SAMPLER_2D_RECT 0x8DD5
#define GL_UNSIGNED_INT_SAMPLER_BUFFER 0x8DD8
#define GL_TEXTURE_BUFFER 0x8C2A
#define GL_MAX_TEXTURE_BUFFER_SIZE 0x8C2B
#define GL_TEXTURE_BINDING_BUFFER 0x8C2C
#define GL_TEXTURE_BUFFER_DATA_STORE_BINDING 0x8C2D
#define GL_TEXTURE_RECTANGLE 0x84F5
#define GL_TEXTURE_BINDING_RECTANGLE 0x84F6
#define GL_PROXY_TEXTURE_RECTANGLE 0x84F7
#define GL_MAX_RECTANGLE_TEXTURE_SIZE 0x84F8
#define GL_R8_SNORM 0x8F94
#define GL_RG8_SNORM 0x8F95
#define GL_RGB8_SNORM 0x8F96
#define GL_RGBA8_SNORM 0x8F97
#define GL_R16_SNORM 0x8F98
#define GL_RG16_SNORM 0x8F99
#define GL_RGB16_SNORM 0x8F9A
#define GL_RGBA16_SNORM 0x8F9B
#define GL_SIGNED_NORMALIZED 0x8F9C
#define GL_PRIMITIVE_RESTART 0x8F9D
#define GL_PRIMITIVE_RESTART_INDEX 0x8F9E
#define GL_CONTEXT_CORE_PROFILE_BIT 0x00000001
#define GL_CONTEXT_COMPATIBILITY_PROFILE_BIT 0x00000002
#define GL_LINES_ADJACENCY 0x000A
#define GL_LINE_STRIP_ADJACENCY 0x000B
#define GL_TRIANGLES_ADJACENCY 0x000C
#define GL_TRIANGLE_STRIP_ADJACENCY 0x000D
#define GL_PROGRAM_POINT_SIZE 0x8642
#define GL_MAX_GEOMETRY_TEXTURE_IMAGE_UNITS 0x8C29
#define GL_FRAMEBUFFER_ATTACHMENT_LAYERED 0x8DA7
#define GL_FRAMEBUFFER_INCOMPLETE_LAYER_TARGETS 0x8DA8
#define GL_GEOMETRY_SHADER 0x8DD9
#define GL_GEOMETRY_VERTICES_OUT 0x8916
#define GL_GEOMETRY_INPUT_TYPE 0x8917
#define GL_GEOMETRY_OUTPUT_TYPE 0x8918
#define GL_MAX_GEOMETRY_UNIFORM_COMPONENTS 0x8DDF
#define GL_MAX_GEOMETRY_OUTPUT_VERTICES 0x8DE0
#define GL_MAX_GEOMETRY_TOTAL_OUTPUT_COMPONENTS 0x8DE1
#define GL_MAX_VERTEX_OUTPUT_COMPONENTS 0x9122
#define GL_MAX_GEOMETRY_INPUT_COMPONENTS 0x9123
#define GL_MAX_GEOMETRY_OUTPUT_COMPONENTS 0x9124
#define GL_MAX_FRAGMENT_INPUT_COMPONENTS 0x9125
#define GL_CONTEXT_PROFILE_MASK 0x9126
#define GL_VERTEX_ATTRIB_ARRAY_DIVISOR 0x88FE
#define GL_SAMPLE_SHADING 0x8C36
#define GL_MIN_SAMPLE_SHADING_VALUE 0x8C37
#define GL_MIN_PROGRAM_TEXTURE_GATHER_OFFSET 0x8E5E
#define GL_MAX_PROGRAM_TEXTURE_GATHER_OFFSET 0x8E5F
#define GL_TEXTURE_CUBE_MAP_ARRAY 0x9009
#define GL_TEXTURE_BINDING_CUBE_MAP_ARRAY 0x900A
#define GL_PROXY_TEXTURE_CUBE_MAP_ARRAY 0x900B
#define GL_SAMPLER_CUBE_MAP_ARRAY 0x900C
#define GL_SAMPLER_CUBE_MAP_ARRAY_SHADOW 0x900D
#define GL_INT_SAMPLER_CUBE_MAP_ARRAY 0x900E
#define GL_UNSIGNED_INT_SAMPLER_CUBE_MAP_ARRAY 0x900F
#define GL_MAP_READ_BIT 0x0001
#define GL_MAP_WRITE_BIT 0x0002
#define GL_MAP_INVALIDATE_RANGE_BIT 0x0004
#define GL_MAP_INVALIDATE_BUFFER_BIT 0x0008
#define GL_MAP_FLUSH_EXPLICIT_BIT 0x0010
#define GL_MAP_UNSYNCHRONIZED_BIT 0x0020
#define GL_VERTEX_ARRAY_BINDING 0x85B5
#define GL_UNIFORM_BUFFER 0x8A11
#define GL_UNIFORM_BUFFER_BINDING 0x8A28
#define GL_UNIFORM_BUFFER_START 0x8A29
#define GL_UNIFORM_BUFFER_SIZE 0x8A2A
#define GL_MAX_VERTEX_UNIFORM_BLOCKS 0x8A2B
#define GL_MAX_GEOMETRY_UNIFORM_BLOCKS 0x8A2C
#define GL_MAX_FRAGMENT_UNIFORM_BLOCKS 0x8A2D
#define GL_MAX_COMBINED_UNIFORM_BLOCKS 0x8A2E
#define GL_MAX_UNIFORM_BUFFER_BINDINGS 0x8A2F
#define GL_MAX_UNIFORM_BLOCK_SIZE 0x8A30
#define GL_MAX_COMBINED_VERTEX_UNIFORM_COMPONENTS 0x8A31
#define GL_MAX_COMBINED_GEOMETRY_UNIFORM_COMPONENTS 0x8A32
#define GL_MAX_COMBINED_FRAGMENT_UNIFORM_COMPONENTS 0x8A33
#define GL_UNIFORM_BUFFER_OFFSET_ALIGNMENT 0x8A34
#define GL_ACTIVE_UNIFORM_BLOCK_MAX_NAME_LENGTH 0x8A35
#define GL_ACTIVE_UNIFORM_BLOCKS 0x8A36
#define GL_UNIFORM_TYPE 0x8A37
#define GL_UNIFORM_SIZE 0x8A38
#define GL_UNIFORM_NAME_LENGTH 0x8A39
#define GL_UNIFORM_BLOCK_INDEX 0x8A3A
#define GL_UNIFORM_OFFSET 0x8A3B
#define GL_UNIFORM_ARRAY_STRIDE 0x8A3C
#define GL_UNIFORM_MATRIX_STRIDE 0x8A3D
#define GL_UNIFORM_IS_ROW_MAJOR 0x8A3E
#define GL_UNIFORM_BLOCK_BINDING 0x8A3F
#define GL_UNIFORM_BLOCK_DATA_SIZE 0x8A40
#define GL_UNIFORM_BLOCK_NAME_LENGTH 0x8A41
#define GL_UNIFORM_BLOCK_ACTIVE_UNIFORMS 0x8A42
#define GL_UNIFORM_BLOCK_ACTIVE_UNIFORM_INDICES 0x8A43
#define GL_UNIFORM_BLOCK_REFERENCED_BY_VERTEX_SHADER 0x8A44
#define GL_UNIFORM_BLOCK_REFERENCED_BY_GEOMETRY_SHADER 0x8A45
#define GL_UNIFORM_BLOCK_REFERENCED_BY_FRAGMENT_SHADER 0x8A46
#define GL_INVALID_INDEX 0xFFFFFFFFu
#define GL_COPY_READ_BUFFER 0x8F36
#define GL_COPY_WRITE_BUFFER 0x8F37
#define GL_SAMPLE_POSITION 0x8E50
#define GL_SAMPLE_MASK 0x8E51
#define GL_SAMPLE_MASK_VALUE 0x8E52
#define GL_MAX_SAMPLE_MASK_WORDS 0x8E59
#define GL_TEXTURE_2D_MULTISAMPLE 0x9100
#define GL_PROXY_TEXTURE_2D_MULTISAMPLE 0x9101
#define GL_TEXTURE_2D_MULTISAMPLE_ARRAY 0x9102
#define GL_PROXY_TEXTURE_2D_MULTISAMPLE_ARRAY 0x9103
#define GL_TEXTURE_BINDING_2D_MULTISAMPLE 0x9104
#define GL_TEXTURE_BINDING_2D_MULTISAMPLE_ARRAY 0x9105
#define GL_TEXTURE_SAMPLES 0x9106
#define GL_TEXTURE_FIXED_SAMPLE_LOCATIONS 0x9107
#define GL_SAMPLER_2D_MULTISAMPLE 0x9108
#define GL_INT_SAMPLER_2D_MULTISAMPLE 0x9109
#define GL_UNSIGNED_INT_SAMPLER_2D_MULTISAMPLE 0x910A
#define GL_SAMPLER_2D_MULTISAMPLE_ARRAY 0x910B
#define GL_INT_SAMPLER_2D_MULTISAMPLE_ARRAY 0x910C
#define GL_UNSIGNED_INT_SAMPLER_2D_MULTISAMPLE_ARRAY 0x910D
#define GL_MAX_COLOR_TEXTURE_SAMPLES 0x910E
#define GL_MAX_DEPTH_TEXTURE_SAMPLES 0x910F
#define GL_MAX_INTEGER_SAMPLES 0x9110
#define GL_SRC1_COLOR 0x88F9
#define GL_SRC1_ALPHA 0x8589
#define GL_ONE_MINUS_SRC1_COLOR 0x88FA
#define GL_ONE_MINUS_SRC1_ALPHA 0x88FB
#define GL_MAX_DUAL_SOURCE_DRAW_BUFFERS 0x88FC
#define GL_ANY_SAMPLES_PASSED 0x8C2F
#define GL_SAMPLER_BINDING 0x8919
#define GL_RGB10_A2UI 0x906F
#define GL_TEXTURE_SWIZZLE_R 0x8E42
#define GL_TEXTURE_SWIZZLE_G 0x8E43
#define GL_TEXTURE_SWIZZLE_B 0x8E44
#define GL_TEXTURE_SWIZZLE_A 0x8E45
#define GL_TEXTURE_SWIZZLE_RGBA 0x8E46
#define GL_TIME_ELAPSED 0x88BF
#define GL_TIMESTAMP 0x8E28
#define GL_INT_2_10_10_10_REV 0x8D9F
#define GL_DRAW_INDIRECT_BUFFER 0x8F3F
#define GL_DRAW_INDIRECT_BUFFER_BINDING 0x8F43
#define GL_GEOMETRY_SHADER_INVOCATIONS 0x887F
#define GL_MAX_GEOMETRY_SHADER_INVOCATIONS 0x8E5A
#define GL_MIN_FRAGMENT_INTERPOLATION_OFFSET 0x8E5B
#define GL_MAX_FRAGMENT_INTERPOLATION_OFFSET 0x8E5C
#define GL_FRAGMENT_INTERPOLATION_OFFSET_BITS 0x8E5D
#define GL_DOUBLE_VEC2 0x8FFC
#define GL_DOUBLE_VEC3 0x8FFD
#define GL_DOUBLE_VEC4 0x8FFE
#define GL_DOUBLE_MAT2 0x8F46
#define GL_DOUBLE_MAT3 0x8F47
#define GL_DOUBLE_MAT4 0x8F48
#define GL_DOUBLE_MAT2x3 0x8F49
#define GL_DOUBLE_MAT2x4 0x8F4A
#define GL_DOUBLE_MAT3x2 0x8F4B
#define GL_DOUBLE_MAT3x4 0x8F4C
#define GL_DOUBLE_MAT4x2 0x8F4D
#define GL_DOUBLE_MAT4x3 0x8F4E
#define GL_ACTIVE_SUBROUTINES 0x8DE5
#define GL_ACTIVE_SUBROUTINE_UNIFORMS 0x8DE6
#define GL_ACTIVE_SUBROUTINE_UNIFORM_LOCATIONS 0x8E47
#define GL_ACTIVE_SUBROUTINE_MAX_LENGTH 0x8E48
#define GL_ACTIVE_SUBROUTINE_UNIFORM_MAX_LENGTH 0x8E49
#define GL_MAX_SUBROUTINES 0x8DE7
#define GL_MAX_SUBROUTINE_UNIFORM_LOCATIONS 0x8DE8
#define GL_NUM_COMPATIBLE_SUBROUTINES 0x8E4A
#define GL_COMPATIBLE_SUBROUTINES 0x8E4B
#define GL_PATCHES 0x000E
#define GL_PATCH_VERTICES 0x8E72
#define GL_PATCH_DEFAULT_INNER_LEVEL 0x8E73
#define GL_PATCH_DEFAULT_OUTER_LEVEL 0x8E74
#define GL_TESS_CONTROL_OUTPUT_VERTICES 0x8E75
#define GL_TESS_GEN_MODE 0x8E76
#define GL_TESS_GEN_SPACING 0x8E77
#define GL_TESS_GEN_VERTEX_ORDER 0x8E78
#define GL_TESS_GEN_POINT_MODE 0x8E79
#define GL_QUADS 0x0007
#define GL_ISOLINES 0x8E7A
#define GL_FRACTIONAL_ODD 0x8E7B
#define GL_FRACTIONAL_EVEN 0x8E7C
#define GL_MAX_PATCH_VERTICES 0x8E7D
#define GL_MAX_TESS_GEN_LEVEL 0x8E7E
#define GL_MAX_TESS_CONTROL_UNIFORM_COMPONENTS 0x8E7F
#define GL_MAX_TESS_EVALUATION_UNIFORM_COMPONENTS 0x8E80
#define GL_MAX_TESS_CONTROL_TEXTURE_IMAGE_UNITS 0x8E81
#define GL_MAX_TESS_EVALUATION_TEXTURE_IMAGE_UNITS 0x8E82
#define GL_MAX_TESS_CONTROL_OUTPUT_COMPONENTS 0x8E83
#define GL_MAX_TESS_PATCH_COMPONENTS 0x8E84
#define GL_MAX_TESS_CONTROL_TOTAL_OUTPUT_COMPONENTS 0x8E85
#define GL_MAX_TESS_EVALUATION_OUTPUT_COMPONENTS 0x8E86
#define GL_MAX_TESS_CONTROL_UNIFORM_BLOCKS 0x8E89
#define GL_MAX_TESS_EVALUATION_UNIFORM_BLOCKS 0x8E8A
#define GL_MAX_TESS_CONTROL_INPUT_COMPONENTS 0x886C
#define GL_MAX_TESS_EVALUATION_INPUT_COMPONENTS 0x886D
#define GL_MAX_COMBINED_TESS_CONTROL_UNIFORM_COMPONENTS 0x8E1E
#define GL_MAX_COMBINED_TESS_EVALUATION_UNIFORM_COMPONENTS 0x8E1F
#define GL_UNIFORM_BLOCK_REFERENCED_BY_TESS_CONTROL_SHADER 0x84F0
#define GL_UNIFORM_BLOCK_REFERENCED_BY_TESS_EVALUATION_SHADER 0x84F1
#define GL_TESS_EVALUATION_SHADER 0x8E87
#define GL_TESS_CONTROL_SHADER 0x8E88
#define GL_TRANSFORM_FEEDBACK 0x8E22
#define GL_TRANSFORM_FEEDBACK_BUFFER_PAUSED 0x8E23
#define GL_TRANSFORM_FEEDBACK_BUFFER_ACTIVE 0x8E24
#define GL_TRANSFORM_FEEDBACK_BINDING 0x8E25
#define GL_MAX_TRANSFORM_FEEDBACK_BUFFERS 0x8E70
#define GL_MAX_VERTEX_STREAMS 0x8E71
#define GL_FIXED 0x140C
#define GL_IMPLEMENTATION_COLOR_READ_TYPE 0x8B9A
#define GL_IMPLEMENTATION_COLOR_READ_FORMAT 0x8B9B
#define GL_LOW_FLOAT 0x8DF0
#define GL_MEDIUM_FLOAT 0x8DF1
#define GL_HIGH_FLOAT 0x8DF2
#define GL_LOW_INT 0x8DF3
#define GL_MEDIUM_INT 0x8DF4
#define GL_HIGH_INT 0x8DF5
#define GL_SHADER_COMPILER 0x8DFA
#define GL_SHADER_BINARY_FORMATS 0x8DF8
#define GL_NUM_SHADER_BINARY_FORMATS 0x8DF9
#define GL_MAX_VERTEX_UNIFORM_VECTORS 0x8DFB
#define GL_MAX_VARYING_VECTORS 0x8DFC
#define GL_MAX_FRAGMENT_UNIFORM_VECTORS 0x8DFD
#define GL_RGB565 0x8D62
#define GL_PROGRAM_BINARY_RETRIEVABLE_HINT 0x8257
#define GL_PROGRAM_BINARY_LENGTH 0x8741
#define GL_NUM_PROGRAM_BINARY_FORMATS 0x87FE
#define GL_PROGRAM_BINARY_FORMATS 0x87FF
#define GL_VERTEX_SHADER_BIT 0x00000001
#define GL_FRAGMENT_SHADER_BIT 0x00000002
#define GL_GEOMETRY_SHADER_BIT 0x00000004
#define GL_TESS_CONTROL_SHADER_BIT 0x00000008
#define GL_TESS_EVALUATION_SHADER_BIT 0x00000010
#define GL_ALL_SHADER_BITS 0xFFFFFFFF
#define GL_PROGRAM_SEPARABLE 0x8258
#define GL_ACTIVE_PROGRAM 0x8259
#define GL_PROGRAM_PIPELINE_BINDING 0x825A
#define GL_MAX_VIEWPORTS 0x825B
#define GL_VIEWPORT_SUBPIXEL_BITS 0x825C
#define GL_VIEWPORT_BOUNDS_RANGE 0x825D
#define GL_LAYER_PROVOKING_VERTEX 0x825E
#define GL_VIEWPORT_INDEX_PROVOKING_VERTEX 0x825F
#define GL_UNDEFINED_VERTEX 0x8260
#define GL_VERSION_1_0 1

#ifdef __cplusplus
extern "C" {
#endif

extern void glCullFace(GLenum mode);
extern void glFrontFace(GLenum mode);
extern void glHint(GLenum target, GLenum mode);
extern void glLineWidth(GLfloat width);
extern void glPointSize(GLfloat size);
extern void glPolygonMode(GLenum face, GLenum mode);
extern void glScissor(GLint x, GLint y, GLsizei width, GLsizei height);
extern void glTexParameterf(GLenum target, GLenum pname, GLfloat param);
extern void glTexParameterfv(GLenum target, GLenum pname, const GLfloat *params);
extern void glTexParameteri(GLenum target, GLenum pname, GLint param);
extern void glTexParameteriv(GLenum target, GLenum pname, const GLint *params);
extern void glTexImage1D(GLenum target, GLint level, GLint internalformat, GLsizei width, GLint border, GLenum format, GLenum type, const GLvoid *pixels);
extern void glTexImage2D(GLenum target, GLint level, GLint internalformat, GLsizei width, GLsizei height, GLint border, GLenum format, GLenum type, const GLvoid *pixels);
extern void glDrawBuffer(GLenum mode);
extern void glClear(GLbitfield mask);
extern void glClearColor(GLfloat red, GLfloat green, GLfloat blue, GLfloat alpha);
extern void glClearStencil(GLint s);
extern void glClearDepth(GLclampd depth);
extern void glStencilMask(GLuint mask);
extern void glColorMask(GLboolean red, GLboolean green, GLboolean blue, GLboolean alpha);
extern void glDepthMask(GLboolean flag);
extern void glDisable(GLenum cap);
extern void glEnable(GLenum cap);
extern void glFinish(void);
extern void glFlush(void);
extern void glBlendFunc(GLenum sfactor, GLenum dfactor);
extern void glLogicOp(GLenum opcode);
extern void glStencilFunc(GLenum func, GLint ref, GLuint mask);
extern void glStencilOp(GLenum fail, GLenum zfail, GLenum zpass);
extern void glDepthFunc(GLenum func);
extern void glPixelStoref(GLenum pname, GLfloat param);
extern void glPixelStorei(GLenum pname, GLint param);
extern void glReadBuffer(GLenum mode);
extern void glReadPixels(GLint x, GLint y, GLsizei width, GLsizei height, GLenum format, GLenum type, GLvoid *pixels);
extern void glGetBooleanv(GLenum pname, GLboolean *params);
extern void glGetDoublev(GLenum pname, GLdouble *params);
extern GLenum glGetError(void);
extern void glGetFloatv(GLenum pname, GLfloat *params);
extern void glGetIntegerv(GLenum pname, GLint *params);
extern const GLubyte *glGetString(GLenum name);
extern void glGetTexImage(GLenum target, GLint level, GLenum format, GLenum type, GLvoid *pixels);
extern void glGetTexParameterfv(GLenum target, GLenum pname, GLfloat *params);
extern void glGetTexParameteriv(GLenum target, GLenum pname, GLint *params);
extern void glGetTexLevelParameterfv(GLenum target, GLint level, GLenum pname, GLfloat *params);
extern void glGetTexLevelParameteriv(GLenum target, GLint level, GLenum pname, GLint *params);
extern GLboolean glIsEnabled(GLenum cap);
extern void glDepthRange(GLclampd near, GLclampd far);
extern void glViewport(GLint x, GLint y, GLsizei width, GLsizei height);
typedef void (*PFNGLCULLFACEPROC)(GLenum);
typedef void (*PFNGLFRONTFACEPROC)(GLenum);
typedef void (*PFNGLHINTPROC)(GLenum, GLenum);
typedef void (*PFNGLLINEWIDTHPROC)(GLfloat);
typedef void (*PFNGLPOINTSIZEPROC)(GLfloat);
typedef void (*PFNGLPOLYGONMODEPROC)(GLenum, GLenum);
typedef void (*PFNGLSCISSORPROC)(GLint, GLint, GLsizei, GLsizei);
typedef void (*PFNGLTEXPARAMETERFPROC)(GLenum, GLenum, GLfloat);
typedef void (*PFNGLTEXPARAMETERFVPROC)(GLenum, GLenum, const GLfloat *);
typedef void (*PFNGLTEXPARAMETERIPROC)(GLenum, GLenum, GLint);
typedef void (*PFNGLTEXPARAMETERIVPROC)(GLenum, GLenum, const GLint *);
typedef void (*PFNGLTEXIMAGE1DPROC)(GLenum, GLint, GLint, GLsizei, GLint, GLenum, GLenum, const GLvoid *);
typedef void (*PFNGLTEXIMAGE2DPROC)(GLenum, GLint, GLint, GLsizei, GLsizei, GLint, GLenum, GLenum, const GLvoid *);
typedef void (*PFNGLDRAWBUFFERPROC)(GLenum);
typedef void (*PFNGLCLEARPROC)(GLbitfield);
typedef void (*PFNGLCLEARCOLORPROC)(GLfloat, GLfloat, GLfloat, GLfloat);
typedef void (*PFNGLCLEARSTENCILPROC)(GLint);
typedef void (*PFNGLCLEARDEPTHPROC)(GLclampd);
typedef void (*PFNGLSTENCILMASKPROC)(GLuint);
typedef void (*PFNGLCOLORMASKPROC)(GLboolean, GLboolean, GLboolean, GLboolean);
typedef void (*PFNGLDEPTHMASKPROC)(GLboolean);
typedef void (*PFNGLDISABLEPROC)(GLenum);
typedef void (*PFNGLENABLEPROC)(GLenum);
typedef void (*PFNGLFINISHPROC)(void);
typedef void (*PFNGLFLUSHPROC)(void);
typedef void (*PFNGLBLENDFUNCPROC)(GLenum, GLenum);
typedef void (*PFNGLLOGICOPPROC)(GLenum);
typedef void (*PFNGLSTENCILFUNCPROC)(GLenum, GLint, GLuint);
typedef void (*PFNGLSTENCILOPPROC)(GLenum, GLenum, GLenum);
typedef void (*PFNGLDEPTHFUNCPROC)(GLenum);
typedef void (*PFNGLPIXELSTOREFPROC)(GLenum, GLfloat);
typedef void (*PFNGLPIXELSTOREIPROC)(GLenum, GLint);
typedef void (*PFNGLREADBUFFERPROC)(GLenum);
typedef void (*PFNGLREADPIXELSPROC)(GLint, GLint, GLsizei, GLsizei, GLenum, GLenum, GLvoid *);
typedef void (*PFNGLGETBOOLEANVPROC)(GLenum, GLboolean *);
typedef void (*PFNGLGETDOUBLEVPROC)(GLenum, GLdouble *);
typedef GLenum (*PFNGLGETERRORPROC)(void);
typedef void (*PFNGLGETFLOATVPROC)(GLenum, GLfloat *);
typedef void (*PFNGLGETINTEGERVPROC)(GLenum, GLint *);
typedef const GLubyte *(*PFNGLGETSTRINGPROC)(GLenum);
typedef void (*PFNGLGETTEXIMAGEPROC)(GLenum, GLint, GLenum, GLenum, GLvoid *);
typedef void (*PFNGLGETTEXPARAMETERFVPROC)(GLenum, GLenum, GLfloat *);
typedef void (*PFNGLGETTEXPARAMETERIVPROC)(GLenum, GLenum, GLint *);
typedef void (*PFNGLGETTEXLEVELPARAMETERFVPROC)(GLenum, GLint, GLenum, GLfloat *);
typedef void (*PFNGLGETTEXLEVELPARAMETERIVPROC)(GLenum, GLint, GLenum, GLint *);
typedef GLboolean (*PFNGLISENABLEDPROC)(GLenum);
typedef void (*PFNGLDEPTHRANGEPROC)(GLclampd, GLclampd);
typedef void (*PFNGLVIEWPORTPROC)(GLint, GLint, GLsizei, GLsizei);

#define GL_VERSION_3_0 1

extern void glColorMaski(GLuint index, GLboolean r, GLboolean g, GLboolean b, GLboolean a) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetBooleani_v(GLenum target, GLuint index, GLboolean *data) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetIntegeri_v(GLenum target, GLuint index, GLint *data) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glEnablei(GLenum target, GLuint index) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glDisablei(GLenum target, GLuint index) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern GLboolean glIsEnabledi(GLenum target, GLuint index) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glBeginTransformFeedback(GLenum primitiveMode) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glEndTransformFeedback(void) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glBindBufferRange(GLenum target, GLuint index, GLuint buffer, GLintptr offset, GLsizeiptr size) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glBindBufferBase(GLenum target, GLuint index, GLuint buffer) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glTransformFeedbackVaryings(GLuint program, GLsizei count, const GLchar *const *varyings, GLenum bufferMode) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetTransformFeedbackVarying(GLuint program, GLuint index, GLsizei bufSize, GLsizei *length, GLsizei *size, GLenum *type, GLchar *name) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glClampColor(GLenum target, GLenum clamp) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glBeginConditionalRender(GLuint id, GLenum mode) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glEndConditionalRender(void) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribIPointer(GLuint index, GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetVertexAttribIiv(GLuint index, GLenum pname, GLint *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetVertexAttribIuiv(GLuint index, GLenum pname, GLuint *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI1i(GLuint index, GLint x) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI2i(GLuint index, GLint x, GLint y) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI3i(GLuint index, GLint x, GLint y, GLint z) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI4i(GLuint index, GLint x, GLint y, GLint z, GLint w) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI1ui(GLuint index, GLuint x) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI2ui(GLuint index, GLuint x, GLuint y) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI3ui(GLuint index, GLuint x, GLuint y, GLuint z) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI4ui(GLuint index, GLuint x, GLuint y, GLuint z, GLuint w) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI1iv(GLuint index, const GLint *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI2iv(GLuint index, const GLint *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI3iv(GLuint index, const GLint *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI4iv(GLuint index, const GLint *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI1uiv(GLuint index, const GLuint *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI2uiv(GLuint index, const GLuint *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI3uiv(GLuint index, const GLuint *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI4uiv(GLuint index, const GLuint *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI4bv(GLuint index, const GLbyte *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI4sv(GLuint index, const GLshort *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI4ubv(GLuint index, const GLubyte *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribI4usv(GLuint index, const GLushort *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetUniformuiv(GLuint program, GLint location, GLuint *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glBindFragDataLocation(GLuint program, GLuint color, const GLchar *name) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern GLint glGetFragDataLocation(GLuint program, const GLchar *name) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniform1ui(GLint location, GLuint v0) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniform2ui(GLint location, GLuint v0, GLuint v1) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniform3ui(GLint location, GLuint v0, GLuint v1, GLuint v2) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniform4ui(GLint location, GLuint v0, GLuint v1, GLuint v2, GLuint v3) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniform1uiv(GLint location, GLsizei count, const GLuint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniform2uiv(GLint location, GLsizei count, const GLuint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniform3uiv(GLint location, GLsizei count, const GLuint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniform4uiv(GLint location, GLsizei count, const GLuint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glTexParameterIiv(GLenum target, GLenum pname, const GLint *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glTexParameterIuiv(GLenum target, GLenum pname, const GLuint *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetTexParameterIiv(GLenum target, GLenum pname, GLint *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetTexParameterIuiv(GLenum target, GLenum pname, GLuint *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glClearBufferiv(GLenum buffer, GLint drawbuffer, const GLint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glClearBufferuiv(GLenum buffer, GLint drawbuffer, const GLuint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glClearBufferfv(GLenum buffer, GLint drawbuffer, const GLfloat *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glClearBufferfi(GLenum buffer, GLint drawbuffer, GLfloat depth, GLint stencil) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern const GLubyte *glGetStringi(GLenum name, GLuint index) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLCOLORMASKIPROC)(GLuint, GLboolean, GLboolean, GLboolean, GLboolean);
typedef void (*PFNGLGETBOOLEANI_VPROC)(GLenum, GLuint, GLboolean *);
typedef void (*PFNGLGETINTEGERI_VPROC)(GLenum, GLuint, GLint *);
typedef void (*PFNGLENABLEIPROC)(GLenum, GLuint);
typedef void (*PFNGLDISABLEIPROC)(GLenum, GLuint);
typedef GLboolean (*PFNGLISENABLEDIPROC)(GLenum, GLuint);
typedef void (*PFNGLBEGINTRANSFORMFEEDBACKPROC)(GLenum);
typedef void (*PFNGLENDTRANSFORMFEEDBACKPROC)(void);
typedef void (*PFNGLBINDBUFFERRANGEPROC)(GLenum, GLuint, GLuint, GLintptr, GLsizeiptr);
typedef void (*PFNGLBINDBUFFERBASEPROC)(GLenum, GLuint, GLuint);
typedef void (*PFNGLTRANSFORMFEEDBACKVARYINGSPROC)(GLuint, GLsizei, const GLchar *const *, GLenum);
typedef void (*PFNGLGETTRANSFORMFEEDBACKVARYINGPROC)(GLuint, GLuint, GLsizei, GLsizei *, GLsizei *, GLenum *, GLchar *);
typedef void (*PFNGLCLAMPCOLORPROC)(GLenum, GLenum);
typedef void (*PFNGLBEGINCONDITIONALRENDERPROC)(GLuint, GLenum);
typedef void (*PFNGLENDCONDITIONALRENDERPROC)(void);
typedef void (*PFNGLVERTEXATTRIBIPOINTERPROC)(GLuint, GLint, GLenum, GLsizei, const GLvoid *);
typedef void (*PFNGLGETVERTEXATTRIBIIVPROC)(GLuint, GLenum, GLint *);
typedef void (*PFNGLGETVERTEXATTRIBIUIVPROC)(GLuint, GLenum, GLuint *);
typedef void (*PFNGLVERTEXATTRIBI1IPROC)(GLuint, GLint);
typedef void (*PFNGLVERTEXATTRIBI2IPROC)(GLuint, GLint, GLint);
typedef void (*PFNGLVERTEXATTRIBI3IPROC)(GLuint, GLint, GLint, GLint);
typedef void (*PFNGLVERTEXATTRIBI4IPROC)(GLuint, GLint, GLint, GLint, GLint);
typedef void (*PFNGLVERTEXATTRIBI1UIPROC)(GLuint, GLuint);
typedef void (*PFNGLVERTEXATTRIBI2UIPROC)(GLuint, GLuint, GLuint);
typedef void (*PFNGLVERTEXATTRIBI3UIPROC)(GLuint, GLuint, GLuint, GLuint);
typedef void (*PFNGLVERTEXATTRIBI4UIPROC)(GLuint, GLuint, GLuint, GLuint, GLuint);
typedef void (*PFNGLVERTEXATTRIBI1IVPROC)(GLuint, const GLint *);
typedef void (*PFNGLVERTEXATTRIBI2IVPROC)(GLuint, const GLint *);
typedef void (*PFNGLVERTEXATTRIBI3IVPROC)(GLuint, const GLint *);
typedef void (*PFNGLVERTEXATTRIBI4IVPROC)(GLuint, const GLint *);
typedef void (*PFNGLVERTEXATTRIBI1UIVPROC)(GLuint, const GLuint *);
typedef void (*PFNGLVERTEXATTRIBI2UIVPROC)(GLuint, const GLuint *);
typedef void (*PFNGLVERTEXATTRIBI3UIVPROC)(GLuint, const GLuint *);
typedef void (*PFNGLVERTEXATTRIBI4UIVPROC)(GLuint, const GLuint *);
typedef void (*PFNGLVERTEXATTRIBI4BVPROC)(GLuint, const GLbyte *);
typedef void (*PFNGLVERTEXATTRIBI4SVPROC)(GLuint, const GLshort *);
typedef void (*PFNGLVERTEXATTRIBI4UBVPROC)(GLuint, const GLubyte *);
typedef void (*PFNGLVERTEXATTRIBI4USVPROC)(GLuint, const GLushort *);
typedef void (*PFNGLGETUNIFORMUIVPROC)(GLuint, GLint, GLuint *);
typedef void (*PFNGLBINDFRAGDATALOCATIONPROC)(GLuint, GLuint, const GLchar *);
typedef GLint (*PFNGLGETFRAGDATALOCATIONPROC)(GLuint, const GLchar *);
typedef void (*PFNGLUNIFORM1UIPROC)(GLint, GLuint);
typedef void (*PFNGLUNIFORM2UIPROC)(GLint, GLuint, GLuint);
typedef void (*PFNGLUNIFORM3UIPROC)(GLint, GLuint, GLuint, GLuint);
typedef void (*PFNGLUNIFORM4UIPROC)(GLint, GLuint, GLuint, GLuint, GLuint);
typedef void (*PFNGLUNIFORM1UIVPROC)(GLint, GLsizei, const GLuint *);
typedef void (*PFNGLUNIFORM2UIVPROC)(GLint, GLsizei, const GLuint *);
typedef void (*PFNGLUNIFORM3UIVPROC)(GLint, GLsizei, const GLuint *);
typedef void (*PFNGLUNIFORM4UIVPROC)(GLint, GLsizei, const GLuint *);
typedef void (*PFNGLTEXPARAMETERIIVPROC)(GLenum, GLenum, const GLint *);
typedef void (*PFNGLTEXPARAMETERIUIVPROC)(GLenum, GLenum, const GLuint *);
typedef void (*PFNGLGETTEXPARAMETERIIVPROC)(GLenum, GLenum, GLint *);
typedef void (*PFNGLGETTEXPARAMETERIUIVPROC)(GLenum, GLenum, GLuint *);
typedef void (*PFNGLCLEARBUFFERIVPROC)(GLenum, GLint, const GLint *);
typedef void (*PFNGLCLEARBUFFERUIVPROC)(GLenum, GLint, const GLuint *);
typedef void (*PFNGLCLEARBUFFERFVPROC)(GLenum, GLint, const GLfloat *);
typedef void (*PFNGLCLEARBUFFERFIPROC)(GLenum, GLint, GLfloat, GLint);
typedef const GLubyte *(*PFNGLGETSTRINGIPROC)(GLenum, GLuint);

#define GL_VERSION_3_1 1

extern void glDrawArraysInstanced(GLenum mode, GLint first, GLsizei count, GLsizei instancecount) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glDrawElementsInstanced(GLenum mode, GLsizei count, GLenum type, const GLvoid *indices, GLsizei instancecount) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glTexBuffer(GLenum target, GLenum internalformat, GLuint buffer) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glPrimitiveRestartIndex(GLuint index) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLDRAWARRAYSINSTANCEDPROC)(GLenum, GLint, GLsizei, GLsizei);
typedef void (*PFNGLDRAWELEMENTSINSTANCEDPROC)(GLenum, GLsizei, GLenum, const GLvoid *, GLsizei);
typedef void (*PFNGLTEXBUFFERPROC)(GLenum, GLenum, GLuint);
typedef void (*PFNGLPRIMITIVERESTARTINDEXPROC)(GLuint);

#define GL_VERSION_3_2 1

extern void glGetInteger64i_v(GLenum target, GLuint index, GLint64 *data) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetBufferParameteri64v(GLenum target, GLenum pname, GLint64 *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glFramebufferTexture(GLenum target, GLenum attachment, GLuint texture, GLint level) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLGETINTEGER64I_VPROC)(GLenum, GLuint, GLint64 *);
typedef void (*PFNGLGETBUFFERPARAMETERI64VPROC)(GLenum, GLenum, GLint64 *);
typedef void (*PFNGLFRAMEBUFFERTEXTUREPROC)(GLenum, GLenum, GLuint, GLint);

#define GL_VERSION_3_3 1

extern void glVertexAttribDivisor(GLuint index, GLuint divisor);
typedef void (*PFNGLVERTEXATTRIBDIVISORPROC)(GLuint, GLuint);

#define GL_VERSION_4_0 1

extern void glMinSampleShading(GLfloat value) API_DEPRECATED("No longer supported.", macos(10.8, 10.14));
extern void glBlendEquationi(GLuint buf, GLenum mode) API_DEPRECATED("No longer supported.", macos(10.8, 10.14));
extern void glBlendEquationSeparatei(GLuint buf, GLenum modeRGB, GLenum modeAlpha) API_DEPRECATED("No longer supported.", macos(10.8, 10.14));
extern void glBlendFunci(GLuint buf, GLenum src, GLenum dst) API_DEPRECATED("No longer supported.", macos(10.8, 10.14));
extern void glBlendFuncSeparatei(GLuint buf, GLenum srcRGB, GLenum dstRGB, GLenum srcAlpha, GLenum dstAlpha) API_DEPRECATED("No longer supported.", macos(10.8, 10.14));
typedef void (*PFNGLMINSAMPLESHADINGPROC)(GLfloat);
typedef void (*PFNGLBLENDEQUATIONIPROC)(GLuint, GLenum);
typedef void (*PFNGLBLENDEQUATIONSEPARATEIPROC)(GLuint, GLenum, GLenum);
typedef void (*PFNGLBLENDFUNCIPROC)(GLuint, GLenum, GLenum);
typedef void (*PFNGLBLENDFUNCSEPARATEIPROC)(GLuint, GLenum, GLenum, GLenum, GLenum);

#define GL_VERSION_4_1 1
#define GL_ARB_map_buffer_range 1

extern GLvoid *glMapBufferRange(GLenum target, GLintptr offset, GLsizeiptr length, GLbitfield access);
extern void glFlushMappedBufferRange(GLenum target, GLintptr offset, GLsizeiptr length);
typedef GLvoid *(*PFNGLMAPBUFFERRANGEPROC)(GLenum, GLintptr, GLsizeiptr, GLbitfield);
typedef void (*PFNGLFLUSHMAPPEDBUFFERRANGEPROC)(GLenum, GLintptr, GLsizeiptr);

#define GL_ARB_vertex_array_object 1

extern void glBindVertexArray(GLuint array) API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
extern void glDeleteVertexArrays(GLsizei n, const GLuint *arrays) API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
extern void glGenVertexArrays(GLsizei n, GLuint *arrays) API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
extern GLboolean glIsVertexArray(GLuint array) API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
typedef void (*PFNGLBINDVERTEXARRAYPROC)(GLuint);
typedef void (*PFNGLDELETEVERTEXARRAYSPROC)(GLsizei, const GLuint *);
typedef void (*PFNGLGENVERTEXARRAYSPROC)(GLsizei, GLuint *);
typedef GLboolean (*PFNGLISVERTEXARRAYPROC)(GLuint);

#define GL_ARB_uniform_buffer_object 1

extern void glGetUniformIndices(GLuint program, GLsizei uniformCount, const GLchar *const *uniformNames, GLuint *uniformIndices) API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
extern void glGetActiveUniformsiv(GLuint program, GLsizei uniformCount, const GLuint *uniformIndices, GLenum pname, GLint *params) API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
extern void glGetActiveUniformName(GLuint program, GLuint uniformIndex, GLsizei bufSize, GLsizei *length, GLchar *uniformName) API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
extern GLuint glGetUniformBlockIndex(GLuint program, const GLchar *uniformBlockName) API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
extern void glGetActiveUniformBlockiv(GLuint program, GLuint uniformBlockIndex, GLenum pname, GLint *params) API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
extern void glGetActiveUniformBlockName(GLuint program, GLuint uniformBlockIndex, GLsizei bufSize, GLsizei *length, GLchar *uniformBlockName) API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
extern void glUniformBlockBinding(GLuint program, GLuint uniformBlockIndex, GLuint uniformBlockBinding) API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
typedef void (*PFNGLGETUNIFORMINDICESPROC)(GLuint, GLsizei, const GLchar *const *, GLuint *);
typedef void (*PFNGLGETACTIVEUNIFORMSIVPROC)(GLuint, GLsizei, const GLuint *, GLenum, GLint *);
typedef void (*PFNGLGETACTIVEUNIFORMNAMEPROC)(GLuint, GLuint, GLsizei, GLsizei *, GLchar *);
typedef GLuint (*PFNGLGETUNIFORMBLOCKINDEXPROC)(GLuint, const GLchar *);
typedef void (*PFNGLGETACTIVEUNIFORMBLOCKIVPROC)(GLuint, GLuint, GLenum, GLint *);
typedef void (*PFNGLGETACTIVEUNIFORMBLOCKNAMEPROC)(GLuint, GLuint, GLsizei, GLsizei *, GLchar *);
typedef void (*PFNGLUNIFORMBLOCKBINDINGPROC)(GLuint, GLuint, GLuint);

#define GL_ARB_copy_buffer 1

extern void glCopyBufferSubData(GLenum readTarget, GLenum writeTarget, GLintptr readOffset, GLintptr writeOffset, GLsizeiptr size) API_DEPRECATED("No longer supported.", macos(10.5, 10.14));
typedef void (*PFNGLCOPYBUFFERSUBDATAPROC)(GLenum, GLenum, GLintptr, GLintptr, GLsizeiptr);

#define GL_ARB_fragment_coord_conventions 1
#define GL_ARB_texture_multisample 1

extern void glTexImage2DMultisample(GLenum target, GLsizei samples, GLint internalformat, GLsizei width, GLsizei height, GLboolean fixedsamplelocations) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glTexImage3DMultisample(GLenum target, GLsizei samples, GLint internalformat, GLsizei width, GLsizei height, GLsizei depth, GLboolean fixedsamplelocations) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetMultisamplefv(GLenum pname, GLuint index, GLfloat *val) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glSampleMaski(GLuint index, GLbitfield mask) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLTEXIMAGE2DMULTISAMPLEPROC)(GLenum, GLsizei, GLint, GLsizei, GLsizei, GLboolean);
typedef void (*PFNGLTEXIMAGE3DMULTISAMPLEPROC)(GLenum, GLsizei, GLint, GLsizei, GLsizei, GLsizei, GLboolean);
typedef void (*PFNGLGETMULTISAMPLEFVPROC)(GLenum, GLuint, GLfloat *);
typedef void (*PFNGLSAMPLEMASKIPROC)(GLuint, GLbitfield);

#define GL_ARB_texture_query_lod 1
#define GL_ARB_blend_func_extended 1

extern void glBindFragDataLocationIndexed(GLuint program, GLuint colorNumber, GLuint index, const GLchar *name) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern GLint glGetFragDataIndex(GLuint program, const GLchar *name) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLBINDFRAGDATALOCATIONINDEXEDPROC)(GLuint, GLuint, GLuint, const GLchar *);
typedef GLint (*PFNGLGETFRAGDATAINDEXPROC)(GLuint, const GLchar *);

#define GL_ARB_explicit_attrib_location 1
#define GL_ARB_occlusion_query2 1
#define GL_ARB_sampler_objects 1

extern void glGenSamplers(GLsizei count, GLuint *samplers) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glDeleteSamplers(GLsizei count, const GLuint *samplers) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern GLboolean glIsSampler(GLuint sampler) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glBindSampler(GLuint unit, GLuint sampler) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glSamplerParameteri(GLuint sampler, GLenum pname, GLint param) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glSamplerParameteriv(GLuint sampler, GLenum pname, const GLint *param) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glSamplerParameterf(GLuint sampler, GLenum pname, GLfloat param) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glSamplerParameterfv(GLuint sampler, GLenum pname, const GLfloat *param) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glSamplerParameterIiv(GLuint sampler, GLenum pname, const GLint *param) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glSamplerParameterIuiv(GLuint sampler, GLenum pname, const GLuint *param) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetSamplerParameteriv(GLuint sampler, GLenum pname, GLint *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetSamplerParameterIiv(GLuint sampler, GLenum pname, GLint *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetSamplerParameterfv(GLuint sampler, GLenum pname, GLfloat *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetSamplerParameterIuiv(GLuint sampler, GLenum pname, GLuint *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLGENSAMPLERSPROC)(GLsizei, GLuint *);
typedef void (*PFNGLDELETESAMPLERSPROC)(GLsizei, const GLuint *);
typedef GLboolean (*PFNGLISSAMPLERPROC)(GLuint);
typedef void (*PFNGLBINDSAMPLERPROC)(GLuint, GLuint);
typedef void (*PFNGLSAMPLERPARAMETERIPROC)(GLuint, GLenum, GLint);
typedef void (*PFNGLSAMPLERPARAMETERIVPROC)(GLuint, GLenum, const GLint *);
typedef void (*PFNGLSAMPLERPARAMETERFPROC)(GLuint, GLenum, GLfloat);
typedef void (*PFNGLSAMPLERPARAMETERFVPROC)(GLuint, GLenum, const GLfloat *);
typedef void (*PFNGLSAMPLERPARAMETERIIVPROC)(GLuint, GLenum, const GLint *);
typedef void (*PFNGLSAMPLERPARAMETERIUIVPROC)(GLuint, GLenum, const GLuint *);
typedef void (*PFNGLGETSAMPLERPARAMETERIVPROC)(GLuint, GLenum, GLint *);
typedef void (*PFNGLGETSAMPLERPARAMETERIIVPROC)(GLuint, GLenum, GLint *);
typedef void (*PFNGLGETSAMPLERPARAMETERFVPROC)(GLuint, GLenum, GLfloat *);
typedef void (*PFNGLGETSAMPLERPARAMETERIUIVPROC)(GLuint, GLenum, GLuint *);

#define GL_ARB_shader_bit_encoding 1
#define GL_ARB_texture_rgb10_a2ui 1
#define GL_ARB_texture_swizzle 1
#define GL_ARB_timer_query 1

extern void glQueryCounter(GLuint id, GLenum target) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetQueryObjecti64v(GLuint id, GLenum pname, GLint64 *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetQueryObjectui64v(GLuint id, GLenum pname, GLuint64 *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLQUERYCOUNTERPROC)(GLuint, GLenum);
typedef void (*PFNGLGETQUERYOBJECTI64VPROC)(GLuint, GLenum, GLint64 *);
typedef void (*PFNGLGETQUERYOBJECTUI64VPROC)(GLuint, GLenum, GLuint64 *);

#define GL_ARB_vertex_type_2_10_10_10_rev 1

extern void glVertexAttribP1ui(GLuint index, GLenum type, GLboolean normalized, GLuint value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribP1uiv(GLuint index, GLenum type, GLboolean normalized, const GLuint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribP2ui(GLuint index, GLenum type, GLboolean normalized, GLuint value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribP2uiv(GLuint index, GLenum type, GLboolean normalized, const GLuint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribP3ui(GLuint index, GLenum type, GLboolean normalized, GLuint value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribP3uiv(GLuint index, GLenum type, GLboolean normalized, const GLuint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribP4ui(GLuint index, GLenum type, GLboolean normalized, GLuint value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribP4uiv(GLuint index, GLenum type, GLboolean normalized, const GLuint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLVERTEXATTRIBP1UIPROC)(GLuint, GLenum, GLboolean, GLuint);
typedef void (*PFNGLVERTEXATTRIBP1UIVPROC)(GLuint, GLenum, GLboolean, const GLuint *);
typedef void (*PFNGLVERTEXATTRIBP2UIPROC)(GLuint, GLenum, GLboolean, GLuint);
typedef void (*PFNGLVERTEXATTRIBP2UIVPROC)(GLuint, GLenum, GLboolean, const GLuint *);
typedef void (*PFNGLVERTEXATTRIBP3UIPROC)(GLuint, GLenum, GLboolean, GLuint);
typedef void (*PFNGLVERTEXATTRIBP3UIVPROC)(GLuint, GLenum, GLboolean, const GLuint *);
typedef void (*PFNGLVERTEXATTRIBP4UIPROC)(GLuint, GLenum, GLboolean, GLuint);
typedef void (*PFNGLVERTEXATTRIBP4UIVPROC)(GLuint, GLenum, GLboolean, const GLuint *);

#define GL_ARB_draw_indirect 1

extern void glDrawArraysIndirect(GLenum mode, const GLvoid *indirect) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glDrawElementsIndirect(GLenum mode, GLenum type, const GLvoid *indirect) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLDRAWARRAYSINDIRECTPROC)(GLenum, const GLvoid *);
typedef void (*PFNGLDRAWELEMENTSINDIRECTPROC)(GLenum, GLenum, const GLvoid *);

#define GL_ARB_gpu_shader5 1
#define GL_ARB_gpu_shader_fp64 1

extern void glUniform1d(GLint location, GLdouble x) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniform2d(GLint location, GLdouble x, GLdouble y) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniform3d(GLint location, GLdouble x, GLdouble y, GLdouble z) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniform4d(GLint location, GLdouble x, GLdouble y, GLdouble z, GLdouble w) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniform1dv(GLint location, GLsizei count, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniform2dv(GLint location, GLsizei count, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniform3dv(GLint location, GLsizei count, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniform4dv(GLint location, GLsizei count, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniformMatrix2dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniformMatrix3dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniformMatrix4dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniformMatrix2x3dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniformMatrix2x4dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniformMatrix3x2dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniformMatrix3x4dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniformMatrix4x2dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniformMatrix4x3dv(GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetUniformdv(GLuint program, GLint location, GLdouble *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLUNIFORM1DPROC)(GLint, GLdouble);
typedef void (*PFNGLUNIFORM2DPROC)(GLint, GLdouble, GLdouble);
typedef void (*PFNGLUNIFORM3DPROC)(GLint, GLdouble, GLdouble, GLdouble);
typedef void (*PFNGLUNIFORM4DPROC)(GLint, GLdouble, GLdouble, GLdouble, GLdouble);
typedef void (*PFNGLUNIFORM1DVPROC)(GLint, GLsizei, const GLdouble *);
typedef void (*PFNGLUNIFORM2DVPROC)(GLint, GLsizei, const GLdouble *);
typedef void (*PFNGLUNIFORM3DVPROC)(GLint, GLsizei, const GLdouble *);
typedef void (*PFNGLUNIFORM4DVPROC)(GLint, GLsizei, const GLdouble *);
typedef void (*PFNGLUNIFORMMATRIX2DVPROC)(GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLUNIFORMMATRIX3DVPROC)(GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLUNIFORMMATRIX4DVPROC)(GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLUNIFORMMATRIX2X3DVPROC)(GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLUNIFORMMATRIX2X4DVPROC)(GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLUNIFORMMATRIX3X2DVPROC)(GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLUNIFORMMATRIX3X4DVPROC)(GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLUNIFORMMATRIX4X2DVPROC)(GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLUNIFORMMATRIX4X3DVPROC)(GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLGETUNIFORMDVPROC)(GLuint, GLint, GLdouble *);

#define GL_ARB_shader_subroutine 1

extern GLint glGetSubroutineUniformLocation(GLuint program, GLenum shadertype, const GLchar *name) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern GLuint glGetSubroutineIndex(GLuint program, GLenum shadertype, const GLchar *name) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetActiveSubroutineUniformiv(GLuint program, GLenum shadertype, GLuint index, GLenum pname, GLint *values) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetActiveSubroutineUniformName(GLuint program, GLenum shadertype, GLuint index, GLsizei bufsize, GLsizei *length, GLchar *name) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetActiveSubroutineName(GLuint program, GLenum shadertype, GLuint index, GLsizei bufsize, GLsizei *length, GLchar *name) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glUniformSubroutinesuiv(GLenum shadertype, GLsizei count, const GLuint *indices) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetUniformSubroutineuiv(GLenum shadertype, GLint location, GLuint *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetProgramStageiv(GLuint program, GLenum shadertype, GLenum pname, GLint *values) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef GLint (*PFNGLGETSUBROUTINEUNIFORMLOCATIONPROC)(GLuint, GLenum, const GLchar *);
typedef GLuint (*PFNGLGETSUBROUTINEINDEXPROC)(GLuint, GLenum, const GLchar *);
typedef void (*PFNGLGETACTIVESUBROUTINEUNIFORMIVPROC)(GLuint, GLenum, GLuint, GLenum, GLint *);
typedef void (*PFNGLGETACTIVESUBROUTINEUNIFORMNAMEPROC)(GLuint, GLenum, GLuint, GLsizei, GLsizei *, GLchar *);
typedef void (*PFNGLGETACTIVESUBROUTINENAMEPROC)(GLuint, GLenum, GLuint, GLsizei, GLsizei *, GLchar *);
typedef void (*PFNGLUNIFORMSUBROUTINESUIVPROC)(GLenum, GLsizei, const GLuint *);
typedef void (*PFNGLGETUNIFORMSUBROUTINEUIVPROC)(GLenum, GLint, GLuint *);
typedef void (*PFNGLGETPROGRAMSTAGEIVPROC)(GLuint, GLenum, GLenum, GLint *);

#define GL_ARB_tessellation_shader 1

extern void glPatchParameteri(GLenum pname, GLint value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glPatchParameterfv(GLenum pname, const GLfloat *values) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLPATCHPARAMETERIPROC)(GLenum, GLint);
typedef void (*PFNGLPATCHPARAMETERFVPROC)(GLenum, const GLfloat *);

#define GL_ARB_texture_buffer_object_rgb32 1
#define GL_ARB_transform_feedback2 1

extern void glBindTransformFeedback(GLenum target, GLuint id) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glDeleteTransformFeedbacks(GLsizei n, const GLuint *ids) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGenTransformFeedbacks(GLsizei n, GLuint *ids) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern GLboolean glIsTransformFeedback(GLuint id) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glPauseTransformFeedback(void) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glResumeTransformFeedback(void) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glDrawTransformFeedback(GLenum mode, GLuint id) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLBINDTRANSFORMFEEDBACKPROC)(GLenum, GLuint);
typedef void (*PFNGLDELETETRANSFORMFEEDBACKSPROC)(GLsizei, const GLuint *);
typedef void (*PFNGLGENTRANSFORMFEEDBACKSPROC)(GLsizei, GLuint *);
typedef GLboolean (*PFNGLISTRANSFORMFEEDBACKPROC)(GLuint);
typedef void (*PFNGLPAUSETRANSFORMFEEDBACKPROC)(void);
typedef void (*PFNGLRESUMETRANSFORMFEEDBACKPROC)(void);
typedef void (*PFNGLDRAWTRANSFORMFEEDBACKPROC)(GLenum, GLuint);

#define GL_ARB_transform_feedback3 1

extern void glDrawTransformFeedbackStream(GLenum mode, GLuint id, GLuint stream) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glBeginQueryIndexed(GLenum target, GLuint index, GLuint id) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glEndQueryIndexed(GLenum target, GLuint index) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetQueryIndexediv(GLenum target, GLuint index, GLenum pname, GLint *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLDRAWTRANSFORMFEEDBACKSTREAMPROC)(GLenum, GLuint, GLuint);
typedef void (*PFNGLBEGINQUERYINDEXEDPROC)(GLenum, GLuint, GLuint);
typedef void (*PFNGLENDQUERYINDEXEDPROC)(GLenum, GLuint);
typedef void (*PFNGLGETQUERYINDEXEDIVPROC)(GLenum, GLuint, GLenum, GLint *);

#define GL_ARB_ES2_compatibility 1

extern void glReleaseShaderCompiler(void) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glShaderBinary(GLsizei count, const GLuint *shaders, GLenum binaryformat, const GLvoid *binary, GLsizei length) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetShaderPrecisionFormat(GLenum shadertype, GLenum precisiontype, GLint *range, GLint *precision) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glDepthRangef(GLclampf n, GLclampf f) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glClearDepthf(GLclampf d) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLRELEASESHADERCOMPILERPROC)(void);
typedef void (*PFNGLSHADERBINARYPROC)(GLsizei, const GLuint *, GLenum, const GLvoid *, GLsizei);
typedef void (*PFNGLGETSHADERPRECISIONFORMATPROC)(GLenum, GLenum, GLint *, GLint *);
typedef void (*PFNGLDEPTHRANGEFPROC)(GLclampf, GLclampf);
typedef void (*PFNGLCLEARDEPTHFPROC)(GLclampf);

#define GL_ARB_get_program_binary 1

extern void glGetProgramBinary(GLuint program, GLsizei bufSize, GLsizei *length, GLenum *binaryFormat, GLvoid *binary) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramBinary(GLuint program, GLenum binaryFormat, const GLvoid *binary, GLsizei length) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramParameteri(GLuint program, GLenum pname, GLint value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLGETPROGRAMBINARYPROC)(GLuint, GLsizei, GLsizei *, GLenum *, GLvoid *);
typedef void (*PFNGLPROGRAMBINARYPROC)(GLuint, GLenum, const GLvoid *, GLsizei);
typedef void (*PFNGLPROGRAMPARAMETERIPROC)(GLuint, GLenum, GLint);

#define GL_ARB_separate_shader_objects 1

extern void glUseProgramStages(GLuint pipeline, GLbitfield stages, GLuint program) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glActiveShaderProgram(GLuint pipeline, GLuint program) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern GLuint glCreateShaderProgramv(GLenum type, GLsizei count, const GLchar *const *strings) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glBindProgramPipeline(GLuint pipeline) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glDeleteProgramPipelines(GLsizei n, const GLuint *pipelines) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGenProgramPipelines(GLsizei n, GLuint *pipelines) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern GLboolean glIsProgramPipeline(GLuint pipeline) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetProgramPipelineiv(GLuint pipeline, GLenum pname, GLint *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform1i(GLuint program, GLint location, GLint v0) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform1iv(GLuint program, GLint location, GLsizei count, const GLint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform1f(GLuint program, GLint location, GLfloat v0) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform1fv(GLuint program, GLint location, GLsizei count, const GLfloat *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform1d(GLuint program, GLint location, GLdouble v0) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform1dv(GLuint program, GLint location, GLsizei count, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform1ui(GLuint program, GLint location, GLuint v0) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform1uiv(GLuint program, GLint location, GLsizei count, const GLuint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform2i(GLuint program, GLint location, GLint v0, GLint v1) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform2iv(GLuint program, GLint location, GLsizei count, const GLint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform2f(GLuint program, GLint location, GLfloat v0, GLfloat v1) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform2fv(GLuint program, GLint location, GLsizei count, const GLfloat *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform2d(GLuint program, GLint location, GLdouble v0, GLdouble v1) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform2dv(GLuint program, GLint location, GLsizei count, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform2ui(GLuint program, GLint location, GLuint v0, GLuint v1) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform2uiv(GLuint program, GLint location, GLsizei count, const GLuint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform3i(GLuint program, GLint location, GLint v0, GLint v1, GLint v2) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform3iv(GLuint program, GLint location, GLsizei count, const GLint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform3f(GLuint program, GLint location, GLfloat v0, GLfloat v1, GLfloat v2) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform3fv(GLuint program, GLint location, GLsizei count, const GLfloat *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform3d(GLuint program, GLint location, GLdouble v0, GLdouble v1, GLdouble v2) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform3dv(GLuint program, GLint location, GLsizei count, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform3ui(GLuint program, GLint location, GLuint v0, GLuint v1, GLuint v2) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform3uiv(GLuint program, GLint location, GLsizei count, const GLuint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform4i(GLuint program, GLint location, GLint v0, GLint v1, GLint v2, GLint v3) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform4iv(GLuint program, GLint location, GLsizei count, const GLint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform4f(GLuint program, GLint location, GLfloat v0, GLfloat v1, GLfloat v2, GLfloat v3) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform4fv(GLuint program, GLint location, GLsizei count, const GLfloat *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform4d(GLuint program, GLint location, GLdouble v0, GLdouble v1, GLdouble v2, GLdouble v3) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform4dv(GLuint program, GLint location, GLsizei count, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform4ui(GLuint program, GLint location, GLuint v0, GLuint v1, GLuint v2, GLuint v3) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniform4uiv(GLuint program, GLint location, GLsizei count, const GLuint *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix2fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix3fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix4fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix2dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix3dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix4dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix2x3fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix3x2fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix2x4fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix4x2fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix3x4fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix4x3fv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLfloat *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix2x3dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix3x2dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix2x4dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix4x2dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix3x4dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glProgramUniformMatrix4x3dv(GLuint program, GLint location, GLsizei count, GLboolean transpose, const GLdouble *value) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glValidateProgramPipeline(GLuint pipeline) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetProgramPipelineInfoLog(GLuint pipeline, GLsizei bufSize, GLsizei *length, GLchar *infoLog) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLUSEPROGRAMSTAGESPROC)(GLuint, GLbitfield, GLuint);
typedef void (*PFNGLACTIVESHADERPROGRAMPROC)(GLuint, GLuint);
typedef GLuint (*PFNGLCREATESHADERPROGRAMVPROC)(GLenum, GLsizei, const GLchar *const *);
typedef void (*PFNGLBINDPROGRAMPIPELINEPROC)(GLuint);
typedef void (*PFNGLDELETEPROGRAMPIPELINESPROC)(GLsizei, const GLuint *);
typedef void (*PFNGLGENPROGRAMPIPELINESPROC)(GLsizei, GLuint *);
typedef GLboolean (*PFNGLISPROGRAMPIPELINEPROC)(GLuint);
typedef void (*PFNGLGETPROGRAMPIPELINEIVPROC)(GLuint, GLenum, GLint *);
typedef void (*PFNGLPROGRAMUNIFORM1IPROC)(GLuint, GLint, GLint);
typedef void (*PFNGLPROGRAMUNIFORM1IVPROC)(GLuint, GLint, GLsizei, const GLint *);
typedef void (*PFNGLPROGRAMUNIFORM1FPROC)(GLuint, GLint, GLfloat);
typedef void (*PFNGLPROGRAMUNIFORM1FVPROC)(GLuint, GLint, GLsizei, const GLfloat *);
typedef void (*PFNGLPROGRAMUNIFORM1DPROC)(GLuint, GLint, GLdouble);
typedef void (*PFNGLPROGRAMUNIFORM1DVPROC)(GLuint, GLint, GLsizei, const GLdouble *);
typedef void (*PFNGLPROGRAMUNIFORM1UIPROC)(GLuint, GLint, GLuint);
typedef void (*PFNGLPROGRAMUNIFORM1UIVPROC)(GLuint, GLint, GLsizei, const GLuint *);
typedef void (*PFNGLPROGRAMUNIFORM2IPROC)(GLuint, GLint, GLint, GLint);
typedef void (*PFNGLPROGRAMUNIFORM2IVPROC)(GLuint, GLint, GLsizei, const GLint *);
typedef void (*PFNGLPROGRAMUNIFORM2FPROC)(GLuint, GLint, GLfloat, GLfloat);
typedef void (*PFNGLPROGRAMUNIFORM2FVPROC)(GLuint, GLint, GLsizei, const GLfloat *);
typedef void (*PFNGLPROGRAMUNIFORM2DPROC)(GLuint, GLint, GLdouble, GLdouble);
typedef void (*PFNGLPROGRAMUNIFORM2DVPROC)(GLuint, GLint, GLsizei, const GLdouble *);
typedef void (*PFNGLPROGRAMUNIFORM2UIPROC)(GLuint, GLint, GLuint, GLuint);
typedef void (*PFNGLPROGRAMUNIFORM2UIVPROC)(GLuint, GLint, GLsizei, const GLuint *);
typedef void (*PFNGLPROGRAMUNIFORM3IPROC)(GLuint, GLint, GLint, GLint, GLint);
typedef void (*PFNGLPROGRAMUNIFORM3IVPROC)(GLuint, GLint, GLsizei, const GLint *);
typedef void (*PFNGLPROGRAMUNIFORM3FPROC)(GLuint, GLint, GLfloat, GLfloat, GLfloat);
typedef void (*PFNGLPROGRAMUNIFORM3FVPROC)(GLuint, GLint, GLsizei, const GLfloat *);
typedef void (*PFNGLPROGRAMUNIFORM3DPROC)(GLuint, GLint, GLdouble, GLdouble, GLdouble);
typedef void (*PFNGLPROGRAMUNIFORM3DVPROC)(GLuint, GLint, GLsizei, const GLdouble *);
typedef void (*PFNGLPROGRAMUNIFORM3UIPROC)(GLuint, GLint, GLuint, GLuint, GLuint);
typedef void (*PFNGLPROGRAMUNIFORM3UIVPROC)(GLuint, GLint, GLsizei, const GLuint *);
typedef void (*PFNGLPROGRAMUNIFORM4IPROC)(GLuint, GLint, GLint, GLint, GLint, GLint);
typedef void (*PFNGLPROGRAMUNIFORM4IVPROC)(GLuint, GLint, GLsizei, const GLint *);
typedef void (*PFNGLPROGRAMUNIFORM4FPROC)(GLuint, GLint, GLfloat, GLfloat, GLfloat, GLfloat);
typedef void (*PFNGLPROGRAMUNIFORM4FVPROC)(GLuint, GLint, GLsizei, const GLfloat *);
typedef void (*PFNGLPROGRAMUNIFORM4DPROC)(GLuint, GLint, GLdouble, GLdouble, GLdouble, GLdouble);
typedef void (*PFNGLPROGRAMUNIFORM4DVPROC)(GLuint, GLint, GLsizei, const GLdouble *);
typedef void (*PFNGLPROGRAMUNIFORM4UIPROC)(GLuint, GLint, GLuint, GLuint, GLuint, GLuint);
typedef void (*PFNGLPROGRAMUNIFORM4UIVPROC)(GLuint, GLint, GLsizei, const GLuint *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX2FVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLfloat *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX3FVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLfloat *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX4FVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLfloat *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX2DVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX3DVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX4DVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX2X3FVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLfloat *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX3X2FVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLfloat *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX2X4FVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLfloat *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX4X2FVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLfloat *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX3X4FVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLfloat *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX4X3FVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLfloat *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX2X3DVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX3X2DVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX2X4DVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX4X2DVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX3X4DVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLPROGRAMUNIFORMMATRIX4X3DVPROC)(GLuint, GLint, GLsizei, GLboolean, const GLdouble *);
typedef void (*PFNGLVALIDATEPROGRAMPIPELINEPROC)(GLuint);
typedef void (*PFNGLGETPROGRAMPIPELINEINFOLOGPROC)(GLuint, GLsizei, GLsizei *, GLchar *);

#define GL_ARB_shader_precision 1
#define GL_ARB_vertex_attrib_64bit 1

extern void glVertexAttribL1d(GLuint index, GLdouble x) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribL2d(GLuint index, GLdouble x, GLdouble y) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribL3d(GLuint index, GLdouble x, GLdouble y, GLdouble z) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribL4d(GLuint index, GLdouble x, GLdouble y, GLdouble z, GLdouble w) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribL1dv(GLuint index, const GLdouble *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribL2dv(GLuint index, const GLdouble *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribL3dv(GLuint index, const GLdouble *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribL4dv(GLuint index, const GLdouble *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glVertexAttribLPointer(GLuint index, GLint size, GLenum type, GLsizei stride, const GLvoid *pointer) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetVertexAttribLdv(GLuint index, GLenum pname, GLdouble *params) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLVERTEXATTRIBL1DPROC)(GLuint, GLdouble);
typedef void (*PFNGLVERTEXATTRIBL2DPROC)(GLuint, GLdouble, GLdouble);
typedef void (*PFNGLVERTEXATTRIBL3DPROC)(GLuint, GLdouble, GLdouble, GLdouble);
typedef void (*PFNGLVERTEXATTRIBL4DPROC)(GLuint, GLdouble, GLdouble, GLdouble, GLdouble);
typedef void (*PFNGLVERTEXATTRIBL1DVPROC)(GLuint, const GLdouble *);
typedef void (*PFNGLVERTEXATTRIBL2DVPROC)(GLuint, const GLdouble *);
typedef void (*PFNGLVERTEXATTRIBL3DVPROC)(GLuint, const GLdouble *);
typedef void (*PFNGLVERTEXATTRIBL4DVPROC)(GLuint, const GLdouble *);
typedef void (*PFNGLVERTEXATTRIBLPOINTERPROC)(GLuint, GLint, GLenum, GLsizei, const GLvoid *);
typedef void (*PFNGLGETVERTEXATTRIBLDVPROC)(GLuint, GLenum, GLdouble *);

#define GL_ARB_viewport_array 1

extern void glViewportArrayv(GLuint first, GLsizei count, const GLfloat *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glViewportIndexedf(GLuint index, GLfloat x, GLfloat y, GLfloat w, GLfloat h) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glViewportIndexedfv(GLuint index, const GLfloat *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glScissorArrayv(GLuint first, GLsizei count, const GLint *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glScissorIndexed(GLuint index, GLint left, GLint bottom, GLsizei width, GLsizei height) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glScissorIndexedv(GLuint index, const GLint *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glDepthRangeArrayv(GLuint first, GLsizei count, const GLclampd *v) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glDepthRangeIndexed(GLuint index, GLclampd n, GLclampd f) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetFloati_v(GLenum target, GLuint index, GLfloat *data) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
extern void glGetDoublei_v(GLenum target, GLuint index, GLdouble *data) API_DEPRECATED("No longer supported.", macos(10.7, 10.14));
typedef void (*PFNGLVIEWPORTARRAYVPROC)(GLuint, GLsizei, const GLfloat *);
typedef void (*PFNGLVIEWPORTINDEXEDFPROC)(GLuint, GLfloat, GLfloat, GLfloat, GLfloat);
typedef void (*PFNGLVIEWPORTINDEXEDFVPROC)(GLuint, const GLfloat *);
typedef void (*PFNGLSCISSORARRAYVPROC)(GLuint, GLsizei, const GLint *);
typedef void (*PFNGLSCISSORINDEXEDPROC)(GLuint, GLint, GLint, GLsizei, GLsizei);
typedef void (*PFNGLSCISSORINDEXEDVPROC)(GLuint, const GLint *);
typedef void (*PFNGLDEPTHRANGEARRAYVPROC)(GLuint, GLsizei, const GLclampd *);
typedef void (*PFNGLDEPTHRANGEINDEXEDPROC)(GLuint, GLclampd, GLclampd);
typedef void (*PFNGLGETFLOATI_VPROC)(GLenum, GLuint, GLfloat *);
typedef void (*PFNGLGETDOUBLEI_VPROC)(GLenum, GLuint, GLdouble *);

#ifdef __cplusplus
}
#endif
