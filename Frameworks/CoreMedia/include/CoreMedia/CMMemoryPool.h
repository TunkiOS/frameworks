#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreMedia/CMBase.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) OpaqueCMMemoryPool;
/// Memory that is used again for blocks of the same size.
typedef struct OpaqueCMMemoryPool *CMMemoryPoolRef API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    /// There wasn't enough memory.
    kCMMemoryPoolError_AllocationFailed = -15490,
    /// An argument makes no sense.
    kCMMemoryPoolError_InvalidParameter = -15491
};
#else

enum API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// There wasn't enough memory.
    kCMMemoryPoolError_AllocationFailed = -15490,
    /// An argument makes no sense.
    kCMMemoryPoolError_InvalidParameter = -15491
};
#endif
/// The Core Foundation type of memory pools.
extern CFTypeID CMMemoryPoolGetTypeID(void) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFStringRef _Nonnull const kCMMemoryPoolOption_AgeOutPeriod API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a pool.
extern CMMemoryPoolRef _Nonnull CMMemoryPoolCreate(CFDictionaryRef _Nullable options) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The allocator that takes memory from a pool.
extern CFAllocatorRef _Nonnull CMMemoryPoolGetAllocator(CMMemoryPoolRef _Nonnull pool) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Frees the memory that isn't used now.
extern void CMMemoryPoolFlush(CMMemoryPoolRef _Nonnull pool) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Has a pool keep no memory from now on.
extern void CMMemoryPoolInvalidate(CMMemoryPoolRef _Nonnull pool) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
