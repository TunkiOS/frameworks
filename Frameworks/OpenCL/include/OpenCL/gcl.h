#pragma once
#include <os/availability.h>
#include <stdarg.h>
#include <stdint.h>
#include <AvailabilityMacros.h>
#include <OpenGL/gltypes.h>
#include <OpenCL/opencl.h>
#include <dispatch/dispatch.h>

#ifdef __cplusplus
extern "C" {
#endif

struct _cl_ndrange {
    size_t work_dim;
    size_t global_work_offset[3];
    size_t global_work_size[3];
    size_t local_work_size[3];
};
typedef struct _cl_ndrange cl_ndrange;
typedef cl_mem cl_image;
typedef uint64_t cl_timer;
typedef uintptr_t sampler_t;
typedef cl_bitfield cl_queue_flags;
typedef cl_bitfield cl_malloc_flags;
typedef cl_mem_object_type cl_image_type;

#define CL_IMAGE_2D CL_MEM_OBJECT_IMAGE2D
#define CL_IMAGE_3D CL_MEM_OBJECT_IMAGE3D
#define CL_DISPATCH_QUEUE_PRIORITY_DEFAULT ((cl_ulong)1 << 59)
#define CL_DISPATCH_QUEUE_PRIORITY_BACKGROUND ((cl_ulong)1 << 60)
#define CL_DISPATCH_QUEUE_PRIORITY_HIGH ((cl_ulong)1 << 62)
#define CL_DISPATCH_QUEUE_PRIORITY_LOW ((cl_ulong)1 << 63)
#define CL_DEVICE_TYPE_USE_ID ((cl_ulong)1 << 61)

enum clk_sampler_type {
    __CLK_ADDRESS_BASE = 0,
    CLK_ADDRESS_NONE = 0 << __CLK_ADDRESS_BASE,
    CLK_ADDRESS_CLAMP = 1 << __CLK_ADDRESS_BASE,
    CLK_ADDRESS_CLAMP_TO_EDGE = 2 << __CLK_ADDRESS_BASE,
    CLK_ADDRESS_REPEAT = 3 << __CLK_ADDRESS_BASE,
    CLK_ADDRESS_MIRRORED_REPEAT = 4 << __CLK_ADDRESS_BASE,
    __CLK_ADDRESS_MASK = CLK_ADDRESS_NONE | CLK_ADDRESS_CLAMP | CLK_ADDRESS_CLAMP_TO_EDGE | CLK_ADDRESS_REPEAT | CLK_ADDRESS_MIRRORED_REPEAT,
    __CLK_ADDRESS_BITS = 3,
    __CLK_NORMALIZED_BASE = __CLK_ADDRESS_BITS,
    CLK_NORMALIZED_COORDS_FALSE = 0,
    CLK_NORMALIZED_COORDS_TRUE = 1 << __CLK_NORMALIZED_BASE,
    __CLK_NORMALIZED_MASK = CLK_NORMALIZED_COORDS_FALSE | CLK_NORMALIZED_COORDS_TRUE,
    __CLK_NORMALIZED_BITS = 1,
    __CLK_FILTER_BASE = __CLK_NORMALIZED_BASE + __CLK_NORMALIZED_BITS,
    CLK_FILTER_NEAREST = 0 << __CLK_FILTER_BASE,
    CLK_FILTER_LINEAR = 1 << __CLK_FILTER_BASE,
    __CLK_FILTER_MASK = CLK_FILTER_NEAREST | CLK_FILTER_LINEAR,
    __CLK_FILTER_BITS = 2
};
typedef enum clk_sampler_type clk_sampler_type;
extern dispatch_queue_t _Nullable gcl_create_dispatch_queue(cl_queue_flags flags, cl_device_id _Nullable device_id) API_AVAILABLE(macos(10.7));
extern void * _Nullable gcl_malloc(size_t bytes, void * _Nullable host_ptr, cl_malloc_flags flags) API_AVAILABLE(macos(10.7));
extern void gcl_free(void * _Nonnull ptr) API_AVAILABLE(macos(10.7));
extern cl_image _Nullable gcl_create_image(const cl_image_format * _Nonnull image_format, size_t image_width, size_t image_height, size_t image_depth, IOSurfaceRef _Nullable io_surface) API_AVAILABLE(macos(10.7));
extern void gcl_retain_image(cl_image _Nonnull image) API_AVAILABLE(macos(10.7));
extern void gcl_release_image(cl_image _Nonnull image) API_AVAILABLE(macos(10.7));
extern void gcl_get_supported_image_formats(cl_device_id _Nonnull device_id, cl_image_type image_type, unsigned int num_entries, cl_image_format * _Nonnull image_formats, unsigned int * _Nullable num_image_formats) API_AVAILABLE(macos(10.7));
extern void gcl_memcpy(void * _Nonnull dst, const void * _Nonnull src, size_t size) API_AVAILABLE(macos(10.7));
extern void gcl_memcpy_rect(void * _Nonnull dst, const void * _Nonnull src, const size_t dst_origin[3], const size_t src_origin[3], const size_t region[3], size_t dst_row_pitch, size_t dst_slice_pitch, size_t src_row_pitch, size_t src_slice_pitch) API_AVAILABLE(macos(10.7));
extern void gcl_copy_image(cl_image _Nonnull dst_image, cl_image _Nonnull src_image, const size_t dst_origin[3], const size_t src_origin[3], const size_t region[3]) API_AVAILABLE(macos(10.7));
extern void gcl_copy_ptr_to_image(cl_mem _Nonnull dst_image, void * _Nonnull src_ptr, const size_t dst_origin[3], const size_t region[3]) API_AVAILABLE(macos(10.7));
extern void gcl_copy_image_to_ptr(void * _Nonnull dst_ptr, cl_image _Nonnull src_image, const size_t src_origin[3], const size_t region[3]) API_AVAILABLE(macos(10.7));
extern void * _Nullable gcl_map_ptr(void * _Nonnull ptr, cl_map_flags map_flags, size_t cb) API_AVAILABLE(macos(10.7));
extern void * _Nullable gcl_map_image(cl_image _Nonnull image, cl_map_flags map_flags, const size_t origin[3], const size_t region[3]) API_AVAILABLE(macos(10.7));
extern void gcl_unmap(void * _Nonnull) API_AVAILABLE(macos(10.7));
extern cl_kernel _Nullable gcl_create_kernel_from_block(void * _Nonnull kernel_block_ptr) API_AVAILABLE(macos(10.7));
extern void gcl_get_kernel_block_workgroup_info(void * _Nonnull kernel_block_ptr, cl_kernel_work_group_info param_name, size_t param_value_size, void * _Nonnull param_value, size_t * _Nullable param_value_size_ret) API_AVAILABLE(macos(10.7));
extern cl_device_id _Nullable gcl_get_device_id_with_dispatch_queue(dispatch_queue_t _Nonnull queue) API_AVAILABLE(macos(10.7));
extern void gcl_set_finalizer(void * _Nonnull object, void (* _Nonnull cl_pfn_finalizer)(void * _Nonnull, void * _Nullable), void * _Nullable user_data) API_AVAILABLE(macos(10.7));
extern cl_timer gcl_start_timer(void) API_AVAILABLE(macos(10.7));
extern double gcl_stop_timer(cl_timer t) API_AVAILABLE(macos(10.7));
extern cl_mem _Nullable gcl_create_buffer_from_ptr(void * _Nonnull ptr) API_AVAILABLE(macos(10.7));
extern void * _Nullable gcl_gl_create_ptr_from_buffer(GLuint bufobj) API_AVAILABLE(macos(10.7));
extern cl_image _Nullable gcl_gl_create_image_from_texture(GLenum texture_target, GLint mip_level, GLuint texture) API_AVAILABLE(macos(10.7));
extern cl_image _Nullable gcl_gl_create_image_from_renderbuffer(GLuint render_buffer) API_AVAILABLE(macos(10.7));
extern void gcl_gl_set_sharegroup(void * _Nonnull share) API_AVAILABLE(macos(10.7));
extern cl_context _Nullable gcl_get_context(void) API_AVAILABLE(macos(10.7));

#ifdef __cplusplus
}
#endif
