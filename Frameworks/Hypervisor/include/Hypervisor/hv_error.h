#pragma once
#include <os/availability.h>
#ifdef __x86_64__
#include <Hypervisor/hv_base.h>
#include <mach/error.h>
#endif

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __x86_64__

enum {
    HV_SUCCESS = 0,
    HV_ERROR = (((int)((((unsigned int)(62)) & 63) << 26)) | (((2981) & 4095) << 14)) | 1,
    HV_BUSY = (((int)((((unsigned int)(62)) & 63) << 26)) | (((2981) & 4095) << 14)) | 2,
    HV_BAD_ARGUMENT = (((int)((((unsigned int)(62)) & 63) << 26)) | (((2981) & 4095) << 14)) | 3,
    HV_NO_RESOURCES = (((int)((((unsigned int)(62)) & 63) << 26)) | (((2981) & 4095) << 14)) | 5,
    HV_NO_DEVICE = (((int)((((unsigned int)(62)) & 63) << 26)) | (((2981) & 4095) << 14)) | 6,
    HV_DENIED = (((int)((((unsigned int)(62)) & 63) << 26)) | (((2981) & 4095) << 14)) | 7,
    HV_FAULT = (((int)((((unsigned int)(62)) & 63) << 26)) | (((2981) & 4095) << 14)) | 8,
    HV_UNSUPPORTED = (((int)((((unsigned int)(62)) & 63) << 26)) | (((2981) & 4095) << 14)) | 15
};
typedef mach_error_t hv_return_t;
#endif

#ifdef __cplusplus
}
#endif
