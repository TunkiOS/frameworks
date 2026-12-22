#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>
#include <CoreFoundation/CFStream.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __CFHost;
typedef struct __CFHost *CFHostRef;
__attribute__((visibility("default"))) extern const SInt32 kCFStreamErrorDomainNetDB API_AVAILABLE(macos(10.3));
__attribute__((visibility("default"))) extern const SInt32 kCFStreamErrorDomainSystemConfiguration API_AVAILABLE(macos(10.3));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFHostInfoType : int;
typedef enum CFHostInfoType CFHostInfoType;

enum CFHostInfoType : int {
    kCFHostAddresses = 0,
    kCFHostNames = 1,
    kCFHostReachability = 2
};
#else
typedef int CFHostInfoType;

enum {
    kCFHostAddresses = 0,
    kCFHostNames = 1,
    kCFHostReachability = 2
};
#endif

#pragma pack(push, 2)
struct CFHostClientContext {
    CFIndex version;
    void * _Nullable info;
    CFAllocatorRetainCallBack _Nullable retain;
    CFAllocatorReleaseCallBack _Nullable release;
    CFAllocatorCopyDescriptionCallBack _Nullable copyDescription;
};
#pragma pack(pop)
typedef struct CFHostClientContext CFHostClientContext;
typedef void (*CFHostClientCallBack)(CFHostRef _Nonnull, CFHostInfoType, const CFStreamError * _Nullable, void * _Nullable);
__attribute__((visibility("default"))) extern CFTypeID CFHostGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFHostRef _Nonnull CFHostCreateWithName(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull hostname) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFHostRef _Nonnull CFHostCreateWithAddress(CFAllocatorRef _Nullable allocator, CFDataRef _Nonnull addr) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFHostRef _Nonnull CFHostCreateCopy(CFAllocatorRef _Nullable alloc, CFHostRef _Nonnull host) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern Boolean CFHostStartInfoResolution(CFHostRef _Nonnull theHost, CFHostInfoType info, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFArrayRef _Nullable CFHostGetAddressing(CFHostRef _Nonnull theHost, Boolean * _Nullable hasBeenResolved) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFArrayRef _Nullable CFHostGetNames(CFHostRef _Nonnull theHost, Boolean * _Nullable hasBeenResolved) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern CFDataRef _Nullable CFHostGetReachability(CFHostRef _Nonnull theHost, Boolean * _Nullable hasBeenResolved) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern void CFHostCancelInfoResolution(CFHostRef _Nonnull theHost, CFHostInfoType info) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern Boolean CFHostSetClient(CFHostRef _Nonnull theHost, CFHostClientCallBack _Nullable clientCB, CFHostClientContext * _Nullable clientContext) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern void CFHostScheduleWithRunLoop(CFHostRef _Nonnull theHost, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
__attribute__((visibility("default"))) extern void CFHostUnscheduleFromRunLoop(CFHostRef _Nonnull theHost, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));

#ifdef __cplusplus
}
#endif
