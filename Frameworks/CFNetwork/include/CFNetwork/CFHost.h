#pragma once
#include <os/availability.h>
#include <CFNetwork/CFNetworkDefs.h>
#include <CoreFoundation/CFStream.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __CFHost;
/// A host with what was found out about it: its names, its addresses and whether it can be reached.
typedef struct __CFHost *CFHostRef;
/// The domain of errors that are numbers of `<netdb.h>`.
__attribute__((visibility("default"))) extern const SInt32 kCFStreamErrorDomainNetDB API_AVAILABLE(macos(10.3));
/// The domain of errors that are numbers of SystemConfiguration.
__attribute__((visibility("default"))) extern const SInt32 kCFStreamErrorDomainSystemConfiguration API_AVAILABLE(macos(10.3));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CFHostInfoType : int;
/// What can be found out about a host.
typedef enum CFHostInfoType CFHostInfoType;

enum CFHostInfoType : int {
    /// Its addresses, by its name.
    kCFHostAddresses = 0,
    /// Its names, by its address.
    kCFHostNames = 1,
    /// Whether it can be reached.
    kCFHostReachability = 2
};
#else
typedef int CFHostInfoType;

enum {
    /// Its addresses, by its name.
    kCFHostAddresses = 0,
    /// Its names, by its address.
    kCFHostNames = 1,
    /// Whether it can be reached.
    kCFHostReachability = 2
};
#endif

#pragma pack(push, 2)
/// What the callback of a host gets, and how it is kept.
struct CFHostClientContext {
    CFIndex version;
    void * _Nullable info;
    CFAllocatorRetainCallBack _Nullable retain;
    CFAllocatorReleaseCallBack _Nullable release;
    CFAllocatorCopyDescriptionCallBack _Nullable copyDescription;
};
#pragma pack(pop)
typedef struct CFHostClientContext CFHostClientContext;
/// Called when something was found out about a host, or couldn't be.
typedef void (*CFHostClientCallBack)(CFHostRef _Nonnull, CFHostInfoType, const CFStreamError * _Nullable, void * _Nullable);
/// The type of CFHostRef.
__attribute__((visibility("default"))) extern CFTypeID CFHostGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Makes a host by its name.
__attribute__((visibility("default"))) extern CFHostRef _Nonnull CFHostCreateWithName(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull hostname) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Makes a host by an address, a `sockaddr` in a CFDataRef.
__attribute__((visibility("default"))) extern CFHostRef _Nonnull CFHostCreateWithAddress(CFAllocatorRef _Nullable allocator, CFDataRef _Nonnull addr) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Makes a host that knows what another one knows. It has no client.
__attribute__((visibility("default"))) extern CFHostRef _Nonnull CFHostCreateCopy(CFAllocatorRef _Nullable alloc, CFHostRef _Nonnull host) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Finds something out. Without a client it waits for the answer; with one it returns at once and the client is called later.
__attribute__((visibility("default"))) extern Boolean CFHostStartInfoResolution(CFHostRef _Nonnull theHost, CFHostInfoType info, CFStreamError * _Nullable error) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The addresses, `sockaddr` values in CFDataRefs, or NULL. `hasBeenResolved` tells whether they were looked up.
__attribute__((visibility("default"))) extern CFArrayRef _Nullable CFHostGetAddressing(CFHostRef _Nonnull theHost, Boolean * _Nullable hasBeenResolved) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The names, or NULL. `hasBeenResolved` tells whether they were looked up.
__attribute__((visibility("default"))) extern CFArrayRef _Nullable CFHostGetNames(CFHostRef _Nonnull theHost, Boolean * _Nullable hasBeenResolved) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// The SCNetworkReachabilityFlags in a CFDataRef, or NULL. `hasBeenResolved` tells whether they were looked up.
__attribute__((visibility("default"))) extern CFDataRef _Nullable CFHostGetReachability(CFHostRef _Nonnull theHost, Boolean * _Nullable hasBeenResolved) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Stops finding something out. The client isn't called for it.
__attribute__((visibility("default"))) extern void CFHostCancelInfoResolution(CFHostRef _Nonnull theHost, CFHostInfoType info) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Sets who is called with the answers, or nobody for NULL.
__attribute__((visibility("default"))) extern Boolean CFHostSetClient(CFHostRef _Nonnull theHost, CFHostClientCallBack _Nullable clientCB, CFHostClientContext * _Nullable clientContext) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// Has the client called in a run loop.
__attribute__((visibility("default"))) extern void CFHostScheduleWithRunLoop(CFHostRef _Nonnull theHost, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));
/// No longer has the client called in a run loop.
__attribute__((visibility("default"))) extern void CFHostUnscheduleFromRunLoop(CFHostRef _Nonnull theHost, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.3, 100000), ios(2.0, 100000), watchos(2.0, 100000), tvos(9.0, 100000));

#ifdef __cplusplus
}
#endif
