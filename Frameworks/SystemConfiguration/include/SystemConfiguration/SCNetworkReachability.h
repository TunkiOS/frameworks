#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <TargetConditionals.h>
#include <sys/cdefs.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <CoreFoundation/CoreFoundation.h>
#include <SystemConfiguration/SCNetwork.h>
#include <dispatch/dispatch.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __SCNetworkReachability;
typedef const struct __SCNetworkReachability *SCNetworkReachabilityRef;

typedef struct {
    CFIndex version;
    void * _Nullable info;
    const void * _Nonnull (* _Nullable retain)(const void * _Nonnull);
    void (* _Nullable release)(const void * _Nonnull);
    CFStringRef _Nonnull (* _Nullable copyDescription)(const void * _Nonnull);
} SCNetworkReachabilityContext;
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SCNetworkReachabilityFlags : uint32_t;
typedef enum SCNetworkReachabilityFlags SCNetworkReachabilityFlags;

enum SCNetworkReachabilityFlags : uint32_t {
    kSCNetworkReachabilityFlagsTransientConnection = 1 << 0,
    kSCNetworkReachabilityFlagsReachable = 1 << 1,
    kSCNetworkReachabilityFlagsConnectionRequired = 1 << 2,
    kSCNetworkReachabilityFlagsConnectionOnTraffic = 1 << 3,
    kSCNetworkReachabilityFlagsInterventionRequired = 1 << 4,
    kSCNetworkReachabilityFlagsConnectionOnDemand API_AVAILABLE(macos(10.6), ios(3.0)) = 1 << 5,
    kSCNetworkReachabilityFlagsIsLocalAddress = 1 << 16,
    kSCNetworkReachabilityFlagsIsDirect = 1 << 17,
    kSCNetworkReachabilityFlagsIsWWAN API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(macos) = 1 << 18,
    kSCNetworkReachabilityFlagsConnectionAutomatic = kSCNetworkReachabilityFlagsConnectionOnTraffic
};
#else
typedef uint32_t SCNetworkReachabilityFlags;

enum {
    kSCNetworkReachabilityFlagsTransientConnection = 1 << 0,
    kSCNetworkReachabilityFlagsReachable = 1 << 1,
    kSCNetworkReachabilityFlagsConnectionRequired = 1 << 2,
    kSCNetworkReachabilityFlagsConnectionOnTraffic = 1 << 3,
    kSCNetworkReachabilityFlagsInterventionRequired = 1 << 4,
    kSCNetworkReachabilityFlagsConnectionOnDemand API_AVAILABLE(macos(10.6), ios(3.0)) = 1 << 5,
    kSCNetworkReachabilityFlagsIsLocalAddress = 1 << 16,
    kSCNetworkReachabilityFlagsIsDirect = 1 << 17,
    kSCNetworkReachabilityFlagsIsWWAN API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(macos) = 1 << 18,
    kSCNetworkReachabilityFlagsConnectionAutomatic = kSCNetworkReachabilityFlagsConnectionOnTraffic
};
#endif
typedef void (*SCNetworkReachabilityCallBack)(SCNetworkReachabilityRef _Nonnull, SCNetworkReachabilityFlags, void * _Nullable);
SCNetworkReachabilityRef _Nullable SCNetworkReachabilityCreateWithAddress(CFAllocatorRef _Nullable allocator, const struct sockaddr * _Nonnull address) API_DEPRECATED("No longer supported.", macos(10.3, 14.4), ios(2.0, 17.4));
SCNetworkReachabilityRef _Nullable SCNetworkReachabilityCreateWithAddressPair(CFAllocatorRef _Nullable allocator, const struct sockaddr * _Nullable localAddress, const struct sockaddr * _Nullable remoteAddress) API_DEPRECATED("No longer supported.", macos(10.3, 14.4), ios(2.0, 17.4));
SCNetworkReachabilityRef _Nullable SCNetworkReachabilityCreateWithName(CFAllocatorRef _Nullable allocator, const char * _Nonnull nodename) API_DEPRECATED("No longer supported.", macos(10.3, 14.4), ios(2.0, 17.4));
CFTypeID SCNetworkReachabilityGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.3, 14.4), ios(2.0, 17.4));
Boolean SCNetworkReachabilityGetFlags(SCNetworkReachabilityRef _Nonnull target, SCNetworkReachabilityFlags * _Nonnull flags) API_DEPRECATED("No longer supported.", macos(10.3, 14.4), ios(2.0, 17.4));
Boolean SCNetworkReachabilitySetCallback(SCNetworkReachabilityRef _Nonnull target, SCNetworkReachabilityCallBack _Nullable callout, SCNetworkReachabilityContext * _Nullable context) API_DEPRECATED("No longer supported.", macos(10.3, 14.4), ios(2.0, 17.4));
Boolean SCNetworkReachabilityScheduleWithRunLoop(SCNetworkReachabilityRef _Nonnull target, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.3, 14.4), ios(2.0, 17.4));
Boolean SCNetworkReachabilityUnscheduleFromRunLoop(SCNetworkReachabilityRef _Nonnull target, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.3, 14.4), ios(2.0, 17.4));
Boolean SCNetworkReachabilitySetDispatchQueue(SCNetworkReachabilityRef _Nonnull target, dispatch_queue_t _Nullable queue) API_DEPRECATED("No longer supported.", macos(10.6, 14.4), ios(4.0, 17.4));

#ifdef __cplusplus
}
#endif
