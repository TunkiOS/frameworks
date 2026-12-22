// Placeholder bodies for what OpenCL declares and this repository has not written yet.
// Written by Scripts/scaffold-framework.py.
#import <OpenCL/cl.h>
#import <OpenCL/cl_ext.h>
#import <OpenCL/cl_gl.h>
#import <OpenCL/cl_gl_ext.h>
#import <OpenCL/cl_platform.h>
#import <OpenCL/gcl.h>
#import <OpenCL/gcl_priv.h>
#import <OpenCL/opencl.h>

// The frameworks the headers build on.
__asm__(".linker_option \"-framework\", \"CoreFoundation\"");
__asm__(".linker_option \"-framework\", \"OpenGL\"");

#include <stdio.h>
#include <stdlib.h>

__attribute__((noreturn, unused)) static void Stop(const char *name) {
    fprintf(stderr, "OpenCL: %s is not implemented\n", name);
    abort();
}

cl_int clBuildProgram(cl_program argument0, cl_uint argument1, const cl_device_id * argument2, const char * argument3, void (* argument4)(cl_program, void *), void * argument5) { Stop(__func__); }
cl_int clCompileProgram(cl_program argument0, cl_uint argument1, const cl_device_id * argument2, const char * argument3, cl_uint argument4, const cl_program * argument5, const char ** argument6, void (* argument7)(cl_program, void *), void * argument8) { Stop(__func__); }
cl_mem clCreateBuffer(cl_context argument0, cl_mem_flags argument1, size_t argument2, void * argument3, cl_int * argument4) { Stop(__func__); }
cl_command_queue clCreateCommandQueue(cl_context argument0, cl_device_id argument1, cl_command_queue_properties argument2, cl_int * argument3) { Stop(__func__); }
cl_command_queue clCreateCommandQueueWithPropertiesAPPLE(cl_context argument0, cl_device_id argument1, const cl_queue_properties_APPLE * argument2, cl_int * argument3) { Stop(__func__); }
cl_context clCreateContext(const cl_context_properties * argument0, cl_uint argument1, const cl_device_id * argument2, void (* argument3)(const char *, const void *, size_t, void *), void * argument4, cl_int * argument5) { Stop(__func__); }
cl_int clCreateContextAndCommandQueueAPPLE(const cl_context_properties * argument0, cl_uint argument1, const cl_device_id * argument2, void (* argument3)(const char *, const void *, size_t, void *), void * argument4, cl_command_queue_properties argument5, cl_context * argument6, cl_command_queue * argument7) { Stop(__func__); }
cl_context clCreateContextFromType(const cl_context_properties * argument0, cl_device_type argument1, void (* argument2)(const char *, const void *, size_t, void *), void * argument3, cl_int * argument4) { Stop(__func__); }
cl_dag clCreateDAGAPPLE(cl_context c) { Stop(__func__); }
cl_event clCreateEventFromGLsyncKHR(cl_context argument0, cl_GLsync argument1, cl_int * argument2) { Stop(__func__); }
cl_mem clCreateFromGLBuffer(cl_context argument0, cl_mem_flags argument1, cl_GLuint argument2, int * argument3) { Stop(__func__); }
cl_mem clCreateFromGLRenderbuffer(cl_context argument0, cl_mem_flags argument1, cl_GLuint argument2, cl_int * argument3) { Stop(__func__); }
cl_mem clCreateFromGLTexture(cl_context argument0, cl_mem_flags argument1, cl_GLenum argument2, cl_GLint argument3, cl_GLuint argument4, cl_int * argument5) { Stop(__func__); }
cl_mem clCreateFromGLTexture2D(cl_context argument0, cl_mem_flags argument1, cl_GLenum argument2, cl_GLint argument3, cl_GLuint argument4, cl_int * argument5) { Stop(__func__); }
cl_mem clCreateFromGLTexture3D(cl_context argument0, cl_mem_flags argument1, cl_GLenum argument2, cl_GLint argument3, cl_GLuint argument4, cl_int * argument5) { Stop(__func__); }
cl_mem clCreateImage(cl_context argument0, cl_mem_flags argument1, const cl_image_format * argument2, const cl_image_desc * argument3, void * argument4, cl_int * argument5) { Stop(__func__); }
cl_mem clCreateImage2D(cl_context argument0, cl_mem_flags argument1, const cl_image_format * argument2, size_t argument3, size_t argument4, size_t argument5, void * argument6, cl_int * argument7) { Stop(__func__); }
cl_mem clCreateImage3D(cl_context argument0, cl_mem_flags argument1, const cl_image_format * argument2, size_t argument3, size_t argument4, size_t argument5, size_t argument6, size_t argument7, void * argument8, cl_int * argument9) { Stop(__func__); }
cl_mem clCreateImageFromIOSurface2DAPPLE(cl_context argument0, cl_mem_flags argument1, const cl_image_format * argument2, size_t argument3, size_t argument4, IOSurfaceRef argument5, cl_int * argument6) { Stop(__func__); }
cl_mem clCreateImageFromIOSurfaceWithPropertiesAPPLE(cl_context argument0, cl_mem_flags argument1, const cl_image_format * argument2, const cl_image_desc * argument3, cl_iosurface_properties_APPLE * argument4, cl_int * argument5) { Stop(__func__); }
cl_kernel clCreateKernel(cl_program argument0, const char * argument1, cl_int * argument2) { Stop(__func__); }
cl_kernel clCreateKernelFromDAGAPPLE(cl_dag d, cl_uint n, const cl_device_id *list) { Stop(__func__); }
cl_int clCreateKernelsInProgram(cl_program argument0, cl_uint argument1, cl_kernel * argument2, cl_uint * argument3) { Stop(__func__); }
cl_int clCreateProgramAndKernelsWithSourceAPPLE(cl_context argument0, cl_uint argument1, const char ** argument2, const size_t * argument3, cl_uint argument4, const cl_device_id * argument5, const char * argument6, cl_uint argument7, const char ** argument8, cl_program * argument9, cl_kernel * argument10) { Stop(__func__); }
cl_program clCreateProgramWithBinary(cl_context argument0, cl_uint argument1, const cl_device_id * argument2, const size_t * argument3, const unsigned char ** argument4, cl_int * argument5, cl_int * argument6) { Stop(__func__); }
cl_program clCreateProgramWithBuiltInKernels(cl_context argument0, cl_uint argument1, const cl_device_id * argument2, const char * argument3, cl_int * argument4) { Stop(__func__); }
cl_program clCreateProgramWithSource(cl_context argument0, cl_uint argument1, const char ** argument2, const size_t * argument3, cl_int * argument4) { Stop(__func__); }
cl_sampler clCreateSampler(cl_context argument0, cl_bool argument1, cl_addressing_mode argument2, cl_filter_mode argument3, cl_int * argument4) { Stop(__func__); }
cl_mem clCreateSubBuffer(cl_mem argument0, cl_mem_flags argument1, cl_buffer_create_type argument2, const void * argument3, cl_int * argument4) { Stop(__func__); }
cl_int clCreateSubDevices(cl_device_id argument0, const cl_device_partition_property * argument1, cl_uint argument2, cl_device_id * argument3, cl_uint * argument4) { Stop(__func__); }
cl_event clCreateUserEvent(cl_context argument0, cl_int * argument1) { Stop(__func__); }
cl_int clEnqueueAcquireGLObjects(cl_command_queue argument0, cl_uint argument1, const cl_mem * argument2, cl_uint argument3, const cl_event * argument4, cl_event * argument5) { Stop(__func__); }
cl_int clEnqueueBarrier(cl_command_queue argument0) { Stop(__func__); }
cl_int clEnqueueBarrierWithWaitList(cl_command_queue argument0, cl_uint argument1, const cl_event * argument2, cl_event * argument3) { Stop(__func__); }
cl_int clEnqueueCopyBuffer(cl_command_queue argument0, cl_mem argument1, cl_mem argument2, size_t argument3, size_t argument4, size_t argument5, cl_uint argument6, const cl_event * argument7, cl_event * argument8) { Stop(__func__); }
cl_int clEnqueueCopyBufferRect(cl_command_queue argument0, cl_mem argument1, cl_mem argument2, const size_t * argument3, const size_t * argument4, const size_t * argument5, size_t argument6, size_t argument7, size_t argument8, size_t argument9, cl_uint argument10, const cl_event * argument11, cl_event * argument12) { Stop(__func__); }
cl_int clEnqueueCopyBufferToImage(cl_command_queue argument0, cl_mem argument1, cl_mem argument2, size_t argument3, const size_t * argument4, const size_t * argument5, cl_uint argument6, const cl_event * argument7, cl_event * argument8) { Stop(__func__); }
cl_int clEnqueueCopyImage(cl_command_queue argument0, cl_mem argument1, cl_mem argument2, const size_t * argument3, const size_t * argument4, const size_t * argument5, cl_uint argument6, const cl_event * argument7, cl_event * argument8) { Stop(__func__); }
cl_int clEnqueueCopyImageToBuffer(cl_command_queue argument0, cl_mem argument1, cl_mem argument2, const size_t * argument3, const size_t * argument4, size_t argument5, cl_uint argument6, const cl_event * argument7, cl_event * argument8) { Stop(__func__); }
cl_int clEnqueueFillBuffer(cl_command_queue argument0, cl_mem argument1, const void * argument2, size_t argument3, size_t argument4, size_t argument5, cl_uint argument6, const cl_event * argument7, cl_event * argument8) { Stop(__func__); }
cl_int clEnqueueFillImage(cl_command_queue argument0, cl_mem argument1, const void * argument2, const size_t * argument3, const size_t * argument4, cl_uint argument5, const cl_event * argument6, cl_event * argument7) { Stop(__func__); }
void * clEnqueueMapBuffer(cl_command_queue argument0, cl_mem argument1, cl_bool argument2, cl_map_flags argument3, size_t argument4, size_t argument5, cl_uint argument6, const cl_event * argument7, cl_event * argument8, cl_int * argument9) { Stop(__func__); }
void * clEnqueueMapImage(cl_command_queue argument0, cl_mem argument1, cl_bool argument2, cl_map_flags argument3, const size_t * argument4, const size_t * argument5, size_t * argument6, size_t * argument7, cl_uint argument8, const cl_event * argument9, cl_event * argument10, cl_int * argument11) { Stop(__func__); }
cl_int clEnqueueMarker(cl_command_queue argument0, cl_event * argument1) { Stop(__func__); }
cl_int clEnqueueMarkerWithWaitList(cl_command_queue argument0, cl_uint argument1, const cl_event * argument2, cl_event * argument3) { Stop(__func__); }
cl_int clEnqueueMigrateMemObjects(cl_command_queue argument0, cl_uint argument1, const cl_mem * argument2, cl_mem_migration_flags argument3, cl_uint argument4, const cl_event * argument5, cl_event * argument6) { Stop(__func__); }
cl_int clEnqueueNDRangeKernel(cl_command_queue argument0, cl_kernel argument1, cl_uint argument2, const size_t * argument3, const size_t * argument4, const size_t * argument5, cl_uint argument6, const cl_event * argument7, cl_event * argument8) { Stop(__func__); }
cl_int clEnqueueNativeKernel(cl_command_queue argument0, void (* argument1)(void *), void * argument2, size_t argument3, cl_uint argument4, const cl_mem * argument5, const void ** argument6, cl_uint argument7, const cl_event * argument8, cl_event * argument9) { Stop(__func__); }
cl_int clEnqueueReadBuffer(cl_command_queue argument0, cl_mem argument1, cl_bool argument2, size_t argument3, size_t argument4, void * argument5, cl_uint argument6, const cl_event * argument7, cl_event * argument8) { Stop(__func__); }
cl_int clEnqueueReadBufferRect(cl_command_queue argument0, cl_mem argument1, cl_bool argument2, const size_t * argument3, const size_t * argument4, const size_t * argument5, size_t argument6, size_t argument7, size_t argument8, size_t argument9, void * argument10, cl_uint argument11, const cl_event * argument12, cl_event * argument13) { Stop(__func__); }
cl_int clEnqueueReadImage(cl_command_queue argument0, cl_mem argument1, cl_bool argument2, const size_t * argument3, const size_t * argument4, size_t argument5, size_t argument6, void * argument7, cl_uint argument8, const cl_event * argument9, cl_event * argument10) { Stop(__func__); }
cl_int clEnqueueReleaseGLObjects(cl_command_queue argument0, cl_uint argument1, const cl_mem * argument2, cl_uint argument3, const cl_event * argument4, cl_event * argument5) { Stop(__func__); }
cl_int clEnqueueTask(cl_command_queue argument0, cl_kernel argument1, cl_uint argument2, const cl_event * argument3, cl_event * argument4) { Stop(__func__); }
cl_int clEnqueueUnmapMemObject(cl_command_queue argument0, cl_mem argument1, void * argument2, cl_uint argument3, const cl_event * argument4, cl_event * argument5) { Stop(__func__); }
cl_int clEnqueueWaitForEvents(cl_command_queue argument0, cl_uint argument1, const cl_event * argument2) { Stop(__func__); }
cl_int clEnqueueWriteBuffer(cl_command_queue argument0, cl_mem argument1, cl_bool argument2, size_t argument3, size_t argument4, const void * argument5, cl_uint argument6, const cl_event * argument7, cl_event * argument8) { Stop(__func__); }
cl_int clEnqueueWriteBufferRect(cl_command_queue argument0, cl_mem argument1, cl_bool argument2, const size_t * argument3, const size_t * argument4, const size_t * argument5, size_t argument6, size_t argument7, size_t argument8, size_t argument9, const void * argument10, cl_uint argument11, const cl_event * argument12, cl_event * argument13) { Stop(__func__); }
cl_int clEnqueueWriteImage(cl_command_queue argument0, cl_mem argument1, cl_bool argument2, const size_t * argument3, const size_t * argument4, size_t argument5, size_t argument6, const void * argument7, cl_uint argument8, const cl_event * argument9, cl_event * argument10) { Stop(__func__); }
cl_int clFinish(cl_command_queue argument0) { Stop(__func__); }
cl_int clFlush(cl_command_queue argument0) { Stop(__func__); }
cl_int clGetCommandQueueInfo(cl_command_queue argument0, cl_command_queue_info argument1, size_t argument2, void * argument3, size_t * argument4) { Stop(__func__); }
cl_int clGetContextInfo(cl_context argument0, cl_context_info argument1, size_t argument2, void * argument3, size_t * argument4) { Stop(__func__); }
cl_dag_node clGetDAGNodeAPPLE(cl_dag d, cl_kernel f, cl_dag_node *args, unsigned int *arg_indices, unsigned int nargs) { Stop(__func__); }
cl_int clGetDeviceIDs(cl_platform_id argument0, cl_device_type argument1, cl_uint argument2, cl_device_id * argument3, cl_uint * argument4) { Stop(__func__); }
cl_int clGetDeviceInfo(cl_device_id argument0, cl_device_info argument1, size_t argument2, void * argument3, size_t * argument4) { Stop(__func__); }
cl_int clGetEventInfo(cl_event argument0, cl_event_info argument1, size_t argument2, void * argument3, size_t * argument4) { Stop(__func__); }
cl_int clGetEventProfilingInfo(cl_event argument0, cl_profiling_info argument1, size_t argument2, void * argument3, size_t * argument4) { Stop(__func__); }
void * clGetExtensionFunctionAddress(const char * argument0) { Stop(__func__); }
void * clGetExtensionFunctionAddressForPlatform(cl_platform_id argument0, const char * argument1) { Stop(__func__); }
cl_int clGetGLContextInfoAPPLE(cl_context argument0, void * argument1, cl_gl_platform_info argument2, size_t argument3, void * argument4, size_t * argument5) { Stop(__func__); }
cl_int clGetGLObjectInfo(cl_mem argument0, cl_gl_object_type * argument1, cl_GLuint * argument2) { Stop(__func__); }
cl_int clGetGLTextureInfo(cl_mem argument0, cl_gl_texture_info argument1, size_t argument2, void * argument3, size_t * argument4) { Stop(__func__); }
cl_int clGetImageInfo(cl_mem argument0, cl_image_info argument1, size_t argument2, void * argument3, size_t * argument4) { Stop(__func__); }
cl_int clGetKernelArgInfo(cl_kernel argument0, cl_uint argument1, cl_kernel_arg_info argument2, size_t argument3, void * argument4, size_t * argument5) { Stop(__func__); }
cl_int clGetKernelInfo(cl_kernel argument0, cl_kernel_info argument1, size_t argument2, void * argument3, size_t * argument4) { Stop(__func__); }
cl_int clGetKernelWorkGroupInfo(cl_kernel argument0, cl_device_id argument1, cl_kernel_work_group_info argument2, size_t argument3, void * argument4, size_t * argument5) { Stop(__func__); }
cl_int clGetMemObjectInfo(cl_mem argument0, cl_mem_info argument1, size_t argument2, void * argument3, size_t * argument4) { Stop(__func__); }
cl_int clGetPlatformIDs(cl_uint argument0, cl_platform_id * argument1, cl_uint * argument2) { Stop(__func__); }
cl_int clGetPlatformInfo(cl_platform_id argument0, cl_platform_info argument1, size_t argument2, void * argument3, size_t * argument4) { Stop(__func__); }
cl_int clGetProgramBuildInfo(cl_program argument0, cl_device_id argument1, cl_program_build_info argument2, size_t argument3, void * argument4, size_t * argument5) { Stop(__func__); }
cl_int clGetProgramInfo(cl_program argument0, cl_program_info argument1, size_t argument2, void * argument3, size_t * argument4) { Stop(__func__); }
cl_int clGetSamplerInfo(cl_sampler argument0, cl_sampler_info argument1, size_t argument2, void * argument3, size_t * argument4) { Stop(__func__); }
cl_int clGetSupportedImageFormats(cl_context argument0, cl_mem_flags argument1, cl_mem_object_type argument2, cl_uint argument3, cl_image_format * argument4, cl_uint * argument5) { Stop(__func__); }
cl_program clLinkProgram(cl_context argument0, cl_uint argument1, const cl_device_id * argument2, const char * argument3, cl_uint argument4, const cl_program * argument5, void (* argument6)(cl_program, void *), void * argument7, cl_int * argument8) { Stop(__func__); }
void clLogMessagesToStderrAPPLE(const char * argument0, const void * argument1, size_t argument2, void * argument3) { Stop(__func__); }
void clLogMessagesToStdoutAPPLE(const char * argument0, const void * argument1, size_t argument2, void * argument3) { Stop(__func__); }
void clLogMessagesToSystemLogAPPLE(const char * argument0, const void * argument1, size_t argument2, void * argument3) { Stop(__func__); }
cl_int clReleaseCommandQueue(cl_command_queue argument0) { Stop(__func__); }
cl_int clReleaseContext(cl_context argument0) { Stop(__func__); }
void clReleaseDAGAPPLE(cl_dag dag) { Stop(__func__); }
cl_int clReleaseDevice(cl_device_id argument0) { Stop(__func__); }
cl_int clReleaseEvent(cl_event argument0) { Stop(__func__); }
cl_int clReleaseKernel(cl_kernel argument0) { Stop(__func__); }
cl_int clReleaseMemObject(cl_mem argument0) { Stop(__func__); }
cl_int clReleaseProgram(cl_program argument0) { Stop(__func__); }
cl_int clReleaseSampler(cl_sampler argument0) { Stop(__func__); }
cl_int clRetainCommandQueue(cl_command_queue argument0) { Stop(__func__); }
cl_int clRetainContext(cl_context argument0) { Stop(__func__); }
cl_int clRetainDevice(cl_device_id argument0) { Stop(__func__); }
cl_int clRetainEvent(cl_event argument0) { Stop(__func__); }
cl_int clRetainKernel(cl_kernel argument0) { Stop(__func__); }
cl_int clRetainMemObject(cl_mem argument0) { Stop(__func__); }
cl_int clRetainProgram(cl_program argument0) { Stop(__func__); }
cl_int clRetainSampler(cl_sampler argument0) { Stop(__func__); }
cl_int clSetEventCallback(cl_event argument0, cl_int argument1, void (* argument2)(cl_event, cl_int, void *), void * argument3) { Stop(__func__); }
cl_int clSetKernelArg(cl_kernel argument0, cl_uint argument1, size_t argument2, const void * argument3) { Stop(__func__); }
cl_int clSetKernelArgByNameAPPLE(cl_kernel argument0, const char * argument1, size_t argument2, const void * argument3) { Stop(__func__); }
cl_int clSetKernelArgsListAPPLE(cl_kernel argument0, cl_uint argument1, ...) { Stop(__func__); }
cl_int clSetKernelArgsVaListAPPLE(cl_kernel argument0, cl_uint argument1, va_list argument2) { Stop(__func__); }
cl_int clSetMemObjectDestructorAPPLE(cl_mem argument0, void (* argument1)(cl_mem, void *), void * argument2) { Stop(__func__); }
cl_int clSetMemObjectDestructorCallback(cl_mem argument0, void (* argument1)(cl_mem, void *), void * argument2) { Stop(__func__); }
cl_int clSetUserEventStatus(cl_event argument0, cl_int argument1) { Stop(__func__); }
cl_int clUnloadCompiler(void) { Stop(__func__); }
cl_int clUnloadPlatformCompiler(cl_platform_id argument0) { Stop(__func__); }
cl_int clWaitForEvents(cl_uint argument0, const cl_event * argument1) { Stop(__func__); }
int gclBuildProgramAPPLE(char *filename, block_kernel_map *map) { Stop(__func__); }
int gclBuildProgramBinaryAPPLE(const char *filename, const char *bundle_id, block_kernel_map *map, const char *build_opts) { Stop(__func__); }
void gclCreateArgsAPPLE(cl_kernel k, kargs_struct *args) { Stop(__func__); }
void gclDeleteArgsAPPLE(cl_kernel k, kargs_struct *args) { Stop(__func__); }
int gclExecKernelAPPLE(cl_kernel k, const cl_ndrange *ndrange, kargs_struct *args) { Stop(__func__); }
void gclRegisterBlockKernelMap(block_kernel_map *map) { Stop(__func__); }
int gclReleaseSampler(cl_sampler sampler) { Stop(__func__); }
int gclSetKernelArgAPPLE(cl_kernel k, cl_uint arg_index, size_t arg_size, const void *arg_value, kargs_struct *args) { Stop(__func__); }
int gclSetKernelArgMemAPPLE(cl_kernel k, cl_uint arg_index, const void *arg_value, kargs_struct *args) { Stop(__func__); }
int gclSetKernelArgSamplerAPPLE(cl_kernel k, cl_uint arg_index, const void *arg_value, kargs_struct *args, cl_sampler *sampler) { Stop(__func__); }
void gcl_copy_image(cl_image _Nonnull dst_image, cl_image _Nonnull src_image, const size_t dst_origin[3], const size_t src_origin[3], const size_t region[3]) { Stop(__func__); }
void gcl_copy_image_to_ptr(void * _Nonnull dst_ptr, cl_image _Nonnull src_image, const size_t src_origin[3], const size_t region[3]) { Stop(__func__); }
void gcl_copy_ptr_to_image(cl_mem _Nonnull dst_image, void * _Nonnull src_ptr, const size_t dst_origin[3], const size_t region[3]) { Stop(__func__); }
cl_mem _Nullable gcl_create_buffer_from_ptr(void * _Nonnull ptr) { Stop(__func__); }
dispatch_queue_t _Nullable gcl_create_dispatch_queue(cl_queue_flags flags, cl_device_id _Nullable device_id) { Stop(__func__); }
cl_image _Nullable gcl_create_image(const cl_image_format * _Nonnull image_format, size_t image_width, size_t image_height, size_t image_depth, IOSurfaceRef _Nullable io_surface) { Stop(__func__); }
cl_kernel _Nullable gcl_create_kernel_from_block(void * _Nonnull kernel_block_ptr) { Stop(__func__); }
void gcl_free(void * _Nonnull ptr) { Stop(__func__); }
cl_context _Nullable gcl_get_context(void) { Stop(__func__); }
cl_device_id _Nullable gcl_get_device_id_with_dispatch_queue(dispatch_queue_t _Nonnull queue) { Stop(__func__); }
void gcl_get_kernel_block_workgroup_info(void * _Nonnull kernel_block_ptr, cl_kernel_work_group_info param_name, size_t param_value_size, void * _Nonnull param_value, size_t * _Nullable param_value_size_ret) { Stop(__func__); }
void gcl_get_supported_image_formats(cl_device_id _Nonnull device_id, cl_image_type image_type, unsigned int num_entries, cl_image_format * _Nonnull image_formats, unsigned int * _Nullable num_image_formats) { Stop(__func__); }
cl_image _Nullable gcl_gl_create_image_from_renderbuffer(GLuint render_buffer) { Stop(__func__); }
cl_image _Nullable gcl_gl_create_image_from_texture(GLenum texture_target, GLint mip_level, GLuint texture) { Stop(__func__); }
void * _Nullable gcl_gl_create_ptr_from_buffer(GLuint bufobj) { Stop(__func__); }
void gcl_gl_set_sharegroup(void * _Nonnull share) { Stop(__func__); }
void gcl_log_cl_error(int err, const char *fmt, ...) { Stop(__func__); }
void gcl_log_cl_fatal(int err, const char *fmt, ...) { Stop(__func__); }
void gcl_log_error(const char *fmt, ...) { Stop(__func__); }
void gcl_log_fatal(const char *fmt, ...) { Stop(__func__); }
void gcl_log_warning(const char *fmt, ...) { Stop(__func__); }
void * _Nullable gcl_malloc(size_t bytes, void * _Nullable host_ptr, cl_malloc_flags flags) { Stop(__func__); }
void * _Nullable gcl_map_image(cl_image _Nonnull image, cl_map_flags map_flags, const size_t origin[3], const size_t region[3]) { Stop(__func__); }
void * _Nullable gcl_map_ptr(void * _Nonnull ptr, cl_map_flags map_flags, size_t cb) { Stop(__func__); }
void gcl_memcpy(void * _Nonnull dst, const void * _Nonnull src, size_t size) { Stop(__func__); }
void gcl_memcpy_rect(void * _Nonnull dst, const void * _Nonnull src, const size_t dst_origin[3], const size_t src_origin[3], const size_t region[3], size_t dst_row_pitch, size_t dst_slice_pitch, size_t src_row_pitch, size_t src_slice_pitch) { Stop(__func__); }
void gcl_release_image(cl_image _Nonnull image) { Stop(__func__); }
void gcl_retain_image(cl_image _Nonnull image) { Stop(__func__); }
void gcl_set_finalizer(void * _Nonnull object, void (* _Nonnull cl_pfn_finalizer)(void * _Nonnull, void * _Nullable), void * _Nullable user_data) { Stop(__func__); }
cl_timer gcl_start_timer(void) { Stop(__func__); }
double gcl_stop_timer(cl_timer t) { Stop(__func__); }
void gcl_unmap(void * argument0) { Stop(__func__); }
