#pragma once
#include <os/availability.h>
#include <stdarg.h>
#include <OpenCL/cl.h>
#include <AvailabilityMacros.h>

#define CL_DEVICE_DOUBLE_FP_CONFIG 0x1032
#define CL_DEVICE_HALF_FP_CONFIG 0x1033

#ifdef __cplusplus
extern "C" {
#endif

cl_int clSetMemObjectDestructorAPPLE(cl_mem, void (*)(cl_mem, void *), void *) __attribute__((weak_import)) API_DEPRECATED("No longer supported.", macos(10.6, 10.7));
extern void clLogMessagesToSystemLogAPPLE(const char *, const void *, size_t, void *) __attribute__((weak_import)) API_AVAILABLE(macos(10.6));
extern void clLogMessagesToStdoutAPPLE(const char *, const void *, size_t, void *) __attribute__((weak_import)) API_AVAILABLE(macos(10.6));
extern void clLogMessagesToStderrAPPLE(const char *, const void *, size_t, void *) __attribute__((weak_import)) API_AVAILABLE(macos(10.6));
extern cl_int clCreateContextAndCommandQueueAPPLE(const cl_context_properties *, cl_uint, const cl_device_id *, void (*)(const char *, const void *, size_t, void *), void *, cl_command_queue_properties, cl_context *, cl_command_queue *) __attribute__((weak_import)) API_AVAILABLE(macos(10.7));
extern cl_int clCreateProgramAndKernelsWithSourceAPPLE(cl_context, cl_uint, const char **, const size_t *, cl_uint, const cl_device_id *, const char *, cl_uint, const char **, cl_program *, cl_kernel *) __attribute__((weak_import)) API_AVAILABLE(macos(10.7));
extern cl_int clSetKernelArgsListAPPLE(cl_kernel, cl_uint, ...) __attribute__((weak_import)) API_AVAILABLE(macos(10.7));
extern cl_int clSetKernelArgsVaListAPPLE(cl_kernel, cl_uint, va_list) __attribute__((weak_import)) API_AVAILABLE(macos(10.7));

#define CL_INVALID_ARG_NAME_APPLE -1060

extern cl_int clSetKernelArgByNameAPPLE(cl_kernel, const char *, size_t, const void *) __attribute__((weak_import)) API_AVAILABLE(macos(10.7));

#define CL_PROGRAM_NUM_KERNELS_APPLE 0x10000004
#define CL_PROGRAM_KERNEL_NAMES_APPLE 0x10000005
#define CL_1RGB_APPLE 0x10000006
#define CL_BGR1_APPLE 0x10000007
#define CL_SFIXED14_APPLE 0x10000008
#define CL_BIASED_HALF_APPLE 0x10000009
#define CL_YCbYCr_APPLE 0x10000010
#define CL_CbYCrY_APPLE 0x10000011
#define CL_ABGR_APPLE 0x10000012

struct _cl_dag;
typedef struct _cl_dag *cl_dag;
typedef int cl_dag_node;
cl_dag clCreateDAGAPPLE(cl_context c) __attribute__((weak_import)) API_AVAILABLE(macos(10.8));
void clReleaseDAGAPPLE(cl_dag dag) __attribute__((weak_import)) API_AVAILABLE(macos(10.8));
cl_dag_node clGetDAGNodeAPPLE(cl_dag d, cl_kernel f, cl_dag_node *args, unsigned int *arg_indices, unsigned int nargs) __attribute__((weak_import)) API_AVAILABLE(macos(10.8));
cl_kernel clCreateKernelFromDAGAPPLE(cl_dag d, cl_uint n, const cl_device_id *list) __attribute__((weak_import)) API_AVAILABLE(macos(10.8));

#define cl_APPLE_command_queue_priority 1
#define cl_APPLE_command_queue_select_compute_units 1

typedef intptr_t cl_queue_properties_APPLE;
extern cl_command_queue clCreateCommandQueueWithPropertiesAPPLE(cl_context, cl_device_id, const cl_queue_properties_APPLE *, cl_int *) __attribute__((weak_import)) API_AVAILABLE(macos(10.8));

#define CL_QUEUE_PRIORITY_APPLE 0x10000013
#define CL_QUEUE_NUM_COMPUTE_UNITS_APPLE 0x10000014
#define CL_QUEUE_PRIORITY_BACKGROUND_APPLE 0x10000015
#define CL_QUEUE_PRIORITY_DEFAULT_APPLE 0x10000016
#define CL_OBJECT_NAME_APPLE 0x10000018
#define CL_DEVICE_REGISTRY_ID_APPLE 0x10000030
#define CL_DEVICE_REMOVABLE_APPLE 0x10000031

#ifdef __cplusplus
}
#endif
