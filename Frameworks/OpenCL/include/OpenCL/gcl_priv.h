#pragma once
#include <os/availability.h>
#include <OpenCL/opencl.h>

typedef struct {
    void *block_ptr;
    cl_kernel kernel;
} block_kernel_pair;

#ifdef __cplusplus
extern "C" {
#endif

struct block_kernel_map {
    cl_program program;
    const size_t num_kernels;
    void (*initBlocks)(void);
    block_kernel_pair *map;
};
typedef struct block_kernel_map block_kernel_map;

struct block_kernel_map_table {
    block_kernel_map **table;
    size_t size;
    size_t capacity;
};
typedef struct block_kernel_map_table block_kernel_map_table;

struct kargs_struct {
    cl_bitfield *arg_flags;
    size_t *arg_sizes;
    void **arg_values;
};
typedef struct kargs_struct kargs_struct;
void gcl_log_warning(const char *fmt, ...);
void gcl_log_error(const char *fmt, ...);
void gcl_log_fatal(const char *fmt, ...);
void gcl_log_cl_error(int err, const char *fmt, ...);
void gcl_log_cl_fatal(int err, const char *fmt, ...);
void gclCreateArgsAPPLE(cl_kernel k, kargs_struct *args);
void gclDeleteArgsAPPLE(cl_kernel k, kargs_struct *args);
int gclSetKernelArgAPPLE(cl_kernel k, cl_uint arg_index, size_t arg_size, const void *arg_value, kargs_struct *args);
int gclSetKernelArgMemAPPLE(cl_kernel k, cl_uint arg_index, const void *arg_value, kargs_struct *args);
int gclSetKernelArgSamplerAPPLE(cl_kernel k, cl_uint arg_index, const void *arg_value, kargs_struct *args, cl_sampler *sampler);
int gclReleaseSampler(cl_sampler sampler);
int gclExecKernelAPPLE(cl_kernel k, const cl_ndrange *ndrange, kargs_struct *args);
int gclBuildProgramAPPLE(char *filename, block_kernel_map *map);
int gclBuildProgramBinaryAPPLE(const char *filename, const char *bundle_id, block_kernel_map *map, const char *build_opts);
void gclRegisterBlockKernelMap(block_kernel_map *map);

#ifdef __cplusplus
}
#endif
