#pragma once
#include <os/availability.h>
#include <OpenCL/cl.h>

typedef cl_uint cl_gl_object_type;
typedef cl_uint cl_gl_texture_info;
typedef cl_uint cl_gl_platform_info;

#ifdef __cplusplus
extern "C" {
#endif

struct __GLsync;
typedef struct __GLsync *cl_GLsync;

#define CL_GL_OBJECT_BUFFER 0x2000
#define CL_GL_OBJECT_TEXTURE2D 0x2001
#define CL_GL_OBJECT_TEXTURE3D 0x2002
#define CL_GL_OBJECT_RENDERBUFFER 0x2003
#define CL_GL_OBJECT_TEXTURE2D_ARRAY 0x200E
#define CL_GL_OBJECT_TEXTURE1D 0x200F
#define CL_GL_OBJECT_TEXTURE1D_ARRAY 0x2010
#define CL_GL_OBJECT_TEXTURE_BUFFER 0x2011
#define CL_GL_TEXTURE_TARGET 0x2004
#define CL_GL_MIPMAP_LEVEL 0x2005
#define CL_GL_NUM_SAMPLES 0x2012

extern cl_mem clCreateFromGLBuffer(cl_context, cl_mem_flags, cl_GLuint, int *) API_AVAILABLE(macos(10.6));
extern cl_mem clCreateFromGLTexture(cl_context, cl_mem_flags, cl_GLenum, cl_GLint, cl_GLuint, cl_int *) API_AVAILABLE(macos(10.8));
extern cl_mem clCreateFromGLRenderbuffer(cl_context, cl_mem_flags, cl_GLuint, cl_int *) API_AVAILABLE(macos(10.6));
extern cl_int clGetGLObjectInfo(cl_mem, cl_gl_object_type *, cl_GLuint *) API_AVAILABLE(macos(10.6));
extern cl_int clGetGLTextureInfo(cl_mem, cl_gl_texture_info, size_t, void *, size_t *) API_AVAILABLE(macos(10.6));
extern cl_int clEnqueueAcquireGLObjects(cl_command_queue, cl_uint, const cl_mem *, cl_uint, const cl_event *, cl_event *) API_AVAILABLE(macos(10.6));
extern cl_int clEnqueueReleaseGLObjects(cl_command_queue, cl_uint, const cl_mem *, cl_uint, const cl_event *, cl_event *) API_AVAILABLE(macos(10.6));
extern cl_mem clCreateFromGLTexture2D(cl_context, cl_mem_flags, cl_GLenum, cl_GLint, cl_GLuint, cl_int *) __attribute__((weak_import)) API_DEPRECATED("No longer supported.", macos(10.7, 10.8));
extern cl_mem clCreateFromGLTexture3D(cl_context, cl_mem_flags, cl_GLenum, cl_GLint, cl_GLuint, cl_int *) __attribute__((weak_import)) API_DEPRECATED("No longer supported.", macos(10.7, 10.8));

#ifdef __cplusplus
}
#endif
