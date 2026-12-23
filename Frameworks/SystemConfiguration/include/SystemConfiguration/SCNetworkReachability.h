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
    /// The way goes over a connection that comes and goes, such as a tunnel.
    kSCNetworkReachabilityFlagsTransientConnection = 1 << 0,
    /// There is a way to the target.
    kSCNetworkReachabilityFlagsReachable = 1 << 1,
    /// A connection has to be made first.
    kSCNetworkReachabilityFlagsConnectionRequired = 1 << 2,
    /// The connection is made when something is sent.
    kSCNetworkReachabilityFlagsConnectionOnTraffic = 1 << 3,
    /// A person has to do something for the connection, such as type a password.
    kSCNetworkReachabilityFlagsInterventionRequired = 1 << 4,
    /// The connection is made when a program asks for the target through higher frameworks.
    kSCNetworkReachabilityFlagsConnectionOnDemand API_AVAILABLE(macos(10.6), ios(3.0)) = 1 << 5,
    /// The target is this machine.
    kSCNetworkReachabilityFlagsIsLocalAddress = 1 << 16,
    /// The target is on a network this machine is on, with no router between.
    kSCNetworkReachabilityFlagsIsDirect = 1 << 17,
    /// The way goes over the mobile network.
    kSCNetworkReachabilityFlagsIsWWAN API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(macos) = 1 << 18,
    /// Another name for `kSCNetworkReachabilityFlagsConnectionOnTraffic`.
    kSCNetworkReachabilityFlagsConnectionAutomatic = kSCNetworkReachabilityFlagsConnectionOnTraffic
};
#else
typedef uint32_t SCNetworkReachabilityFlags;

enum {
    /// The way goes over a connection that comes and goes, such as a tunnel.
    kSCNetworkReachabilityFlagsTransientConnection = 1 << 0,
    /// There is a way to the target.
    kSCNetworkReachabilityFlagsReachable = 1 << 1,
    /// A connection has to be made first.
    kSCNetworkReachabilityFlagsConnectionRequired = 1 << 2,
    /// The connection is made when something is sent.
    kSCNetworkReachabilityFlagsConnectionOnTraffic = 1 << 3,
    /// A person has to do something for the connection, such as type a password.
    kSCNetworkReachabilityFlagsInterventionRequired = 1 << 4,
    /// The connection is made when a program asks for the target through higher frameworks.
    kSCNetworkReachabilityFlagsConnectionOnDemand API_AVAILABLE(macos(10.6), ios(3.0)) = 1 << 5,
    /// The target is this machine.
    kSCNetworkReachabilityFlagsIsLocalAddress = 1 << 16,
    /// The target is on a network this machine is on, with no router between.
    kSCNetworkReachabilityFlagsIsDirect = 1 << 17,
    /// The way goes over the mobile network.
    kSCNetworkReachabilityFlagsIsWWAN API_AVAILABLE(ios(2.0)) API_UNAVAILABLE(macos) = 1 << 18,
    /// Another name for `kSCNetworkReachabilityFlagsConnectionOnTraffic`.
    kSCNetworkReachabilityFlagsConnectionAutomatic = kSCNetworkReachabilityFlagsConnectionOnTraffic
};
#endif
typedef void (*SCNetworkReachabilityCallBack)(SCNetworkReachabilityRef _Nonnull, SCNetworkReachabilityFlags, void * _Nullable);
/// A target for finding out whether an address can be reached. The address 0.0.0.0 stands for the network as a whole.
SCNetworkReachabilityRef _Nullable SCNetworkReachabilityCreateWithAddress(CFAllocatorRef _Nullable allocator, const struct sockaddr * _Nonnull address) API_DEPRECATED("No longer supported.", macos(10.3, 14.4), ios(2.0, 17.4));
/// A target for a connection between two addresses, one of which can be left out.
SCNetworkReachabilityRef _Nullable SCNetworkReachabilityCreateWithAddressPair(CFAllocatorRef _Nullable allocator, const struct sockaddr * _Nullable localAddress, const struct sockaddr * _Nullable remoteAddress) API_DEPRECATED("No longer supported.", macos(10.3, 14.4), ios(2.0, 17.4));
/// A target for finding out whether a host can be reached by its name.
SCNetworkReachabilityRef _Nullable SCNetworkReachabilityCreateWithName(CFAllocatorRef _Nullable allocator, const char * _Nonnull nodename) API_DEPRECATED("No longer supported.", macos(10.3, 14.4), ios(2.0, 17.4));
/// The Core Foundation type of reachability targets.
CFTypeID SCNetworkReachabilityGetTypeID(void) API_DEPRECATED("No longer supported.", macos(10.3, 14.4), ios(2.0, 17.4));
/// How a target could be reached now. No packet is sent, so it says nothing of whether the other side answers.
Boolean SCNetworkReachabilityGetFlags(SCNetworkReachabilityRef _Nonnull target, SCNetworkReachabilityFlags * _Nonnull flags) API_DEPRECATED("No longer supported.", macos(10.3, 14.4), ios(2.0, 17.4));
/// Sets what is called when the way to a target changes.
Boolean SCNetworkReachabilitySetCallback(SCNetworkReachabilityRef _Nonnull target, SCNetworkReachabilityCallBack _Nullable callout, SCNetworkReachabilityContext * _Nullable context) API_DEPRECATED("No longer supported.", macos(10.3, 14.4), ios(2.0, 17.4));
/// Watches a target, and calls its callback on a run loop.
Boolean SCNetworkReachabilityScheduleWithRunLoop(SCNetworkReachabilityRef _Nonnull target, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.3, 14.4), ios(2.0, 17.4));
/// No longer calls a target's callback on a run loop.
Boolean SCNetworkReachabilityUnscheduleFromRunLoop(SCNetworkReachabilityRef _Nonnull target, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_DEPRECATED("No longer supported.", macos(10.3, 14.4), ios(2.0, 17.4));
/// Watches a target, and calls its callback on a queue, or no longer if that is `NULL`.
Boolean SCNetworkReachabilitySetDispatchQueue(SCNetworkReachabilityRef _Nonnull target, dispatch_queue_t _Nullable queue) API_DEPRECATED("No longer supported.", macos(10.6, 14.4), ios(4.0, 17.4));

#ifdef __cplusplus
}
#endif
