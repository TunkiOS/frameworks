#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreMedia/CMBase.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) OpaqueCMMemoryPool;
typedef struct OpaqueCMMemoryPool *CMMemoryPoolRef API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    kCMMemoryPoolError_AllocationFailed = -15490,
    kCMMemoryPoolError_InvalidParameter = -15491
};
#else

enum API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMMemoryPoolError_AllocationFailed = -15490,
    kCMMemoryPoolError_InvalidParameter = -15491
};
#endif
extern CFTypeID CMMemoryPoolGetTypeID(void) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFStringRef _Nonnull const kCMMemoryPoolOption_AgeOutPeriod API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMMemoryPoolRef _Nonnull CMMemoryPoolCreate(CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFAllocatorRef _Nonnull CMMemoryPoolGetAllocator(CMMemoryPoolRef _Nonnull pool) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern void CMMemoryPoolFlush(CMMemoryPoolRef _Nonnull pool) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern void CMMemoryPoolInvalidate(CMMemoryPoolRef _Nonnull pool) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
