#pragma once
#include <os/availability.h>
#include <mach/error.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kDAReturnSuccess = 0,
    kDAReturnError = ((int)((((unsigned int)(62)) & 63) << 26)) | (((872) & 4095) << 14) | 1,
    kDAReturnBusy = ((int)((((unsigned int)(62)) & 63) << 26)) | (((872) & 4095) << 14) | 2,
    kDAReturnBadArgument = ((int)((((unsigned int)(62)) & 63) << 26)) | (((872) & 4095) << 14) | 3,
    kDAReturnExclusiveAccess = ((int)((((unsigned int)(62)) & 63) << 26)) | (((872) & 4095) << 14) | 4,
    kDAReturnNoResources = ((int)((((unsigned int)(62)) & 63) << 26)) | (((872) & 4095) << 14) | 5,
    kDAReturnNotFound = ((int)((((unsigned int)(62)) & 63) << 26)) | (((872) & 4095) << 14) | 6,
    kDAReturnNotMounted = ((int)((((unsigned int)(62)) & 63) << 26)) | (((872) & 4095) << 14) | 7,
    kDAReturnNotPermitted = ((int)((((unsigned int)(62)) & 63) << 26)) | (((872) & 4095) << 14) | 8,
    kDAReturnNotPrivileged = ((int)((((unsigned int)(62)) & 63) << 26)) | (((872) & 4095) << 14) | 9,
    kDAReturnNotReady = ((int)((((unsigned int)(62)) & 63) << 26)) | (((872) & 4095) << 14) | 10,
    kDAReturnNotWritable = ((int)((((unsigned int)(62)) & 63) << 26)) | (((872) & 4095) << 14) | 11,
    kDAReturnUnsupported = ((int)((((unsigned int)(62)) & 63) << 26)) | (((872) & 4095) << 14) | 12
};
typedef mach_error_t DAReturn;
struct __attribute__((objc_bridge(id))) __DADissenter;
typedef const struct __DADissenter *DADissenterRef;
extern DADissenterRef _Nonnull DADissenterCreate(CFAllocatorRef _Nullable allocator, DAReturn status, CFStringRef _Nullable string) API_AVAILABLE(macos(10.4));
extern DAReturn DADissenterGetStatus(DADissenterRef _Nonnull dissenter) API_AVAILABLE(macos(10.4));
extern CFStringRef _Nullable DADissenterGetStatusString(DADissenterRef _Nonnull dissenter) API_AVAILABLE(macos(10.4));

#ifdef __cplusplus
}
#endif
