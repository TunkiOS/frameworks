#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <TargetConditionals.h>
#include <sys/cdefs.h>
#include <dispatch/dispatch.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <CoreFoundation/CoreFoundation.h>
#include <SystemConfiguration/SystemConfiguration.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __SCNetworkConnection;
typedef const struct __SCNetworkConnection *SCNetworkConnectionRef;

typedef struct {
    CFIndex version;
    void * _Nullable info;
    const void * _Nonnull (* _Nullable retain)(const void * _Nonnull);
    void (* _Nullable release)(const void * _Nonnull);
    CFStringRef _Nonnull (* _Nullable copyDescription)(const void * _Nonnull);
} SCNetworkConnectionContext;
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SCNetworkConnectionStatus : int32_t;
typedef enum SCNetworkConnectionStatus SCNetworkConnectionStatus;

enum SCNetworkConnectionStatus : int32_t {
    kSCNetworkConnectionInvalid = -1,
    kSCNetworkConnectionDisconnected = 0,
    kSCNetworkConnectionConnecting = 1,
    kSCNetworkConnectionConnected = 2,
    kSCNetworkConnectionDisconnecting = 3
};
#else
typedef int32_t SCNetworkConnectionStatus;

enum {
    kSCNetworkConnectionInvalid = -1,
    kSCNetworkConnectionDisconnected = 0,
    kSCNetworkConnectionConnecting = 1,
    kSCNetworkConnectionConnected = 2,
    kSCNetworkConnectionDisconnecting = 3
};
#endif
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) SCNetworkConnectionPPPStatus : int32_t;
typedef enum SCNetworkConnectionPPPStatus SCNetworkConnectionPPPStatus;

enum SCNetworkConnectionPPPStatus : int32_t {
    kSCNetworkConnectionPPPDisconnected = 0,
    kSCNetworkConnectionPPPInitializing = 1,
    kSCNetworkConnectionPPPConnectingLink = 2,
    kSCNetworkConnectionPPPDialOnTraffic = 3,
    kSCNetworkConnectionPPPNegotiatingLink = 4,
    kSCNetworkConnectionPPPAuthenticating = 5,
    kSCNetworkConnectionPPPWaitingForCallBack = 6,
    kSCNetworkConnectionPPPNegotiatingNetwork = 7,
    kSCNetworkConnectionPPPConnected = 8,
    kSCNetworkConnectionPPPTerminating = 9,
    kSCNetworkConnectionPPPDisconnectingLink = 10,
    kSCNetworkConnectionPPPHoldingLinkOff = 11,
    kSCNetworkConnectionPPPSuspended = 12,
    kSCNetworkConnectionPPPWaitingForRedial = 13
};
#else
typedef int32_t SCNetworkConnectionPPPStatus;

enum {
    kSCNetworkConnectionPPPDisconnected = 0,
    kSCNetworkConnectionPPPInitializing = 1,
    kSCNetworkConnectionPPPConnectingLink = 2,
    kSCNetworkConnectionPPPDialOnTraffic = 3,
    kSCNetworkConnectionPPPNegotiatingLink = 4,
    kSCNetworkConnectionPPPAuthenticating = 5,
    kSCNetworkConnectionPPPWaitingForCallBack = 6,
    kSCNetworkConnectionPPPNegotiatingNetwork = 7,
    kSCNetworkConnectionPPPConnected = 8,
    kSCNetworkConnectionPPPTerminating = 9,
    kSCNetworkConnectionPPPDisconnectingLink = 10,
    kSCNetworkConnectionPPPHoldingLinkOff = 11,
    kSCNetworkConnectionPPPSuspended = 12,
    kSCNetworkConnectionPPPWaitingForRedial = 13
};
#endif
typedef void (*SCNetworkConnectionCallBack)(SCNetworkConnectionRef _Nonnull, SCNetworkConnectionStatus, void * _Nullable);

#define kSCNetworkConnectionBytesIn CFSTR("BytesIn")
#define kSCNetworkConnectionBytesOut CFSTR("BytesOut")
#define kSCNetworkConnectionPacketsIn CFSTR("PacketsIn")
#define kSCNetworkConnectionPacketsOut CFSTR("PacketsOut")
#define kSCNetworkConnectionErrorsIn CFSTR("ErrorsIn")
#define kSCNetworkConnectionErrorsOut CFSTR("ErrorsOut")
#define kSCNetworkConnectionSelectionOptionOnDemandHostName CFSTR("OnDemandHostName")
#define kSCNetworkConnectionSelectionOptionOnDemandRetry CFSTR("OnDemandRetry")

/// The Core Foundation type of network connections.
CFTypeID SCNetworkConnectionGetTypeID(void) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkConnectionCopyUserPreferences(CFDictionaryRef _Nullable selectionOptions, CFStringRef _Nullable * _Nonnull serviceID, CFDictionaryRef _Nullable * _Nonnull userOptions) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
SCNetworkConnectionRef _Nullable SCNetworkConnectionCreateWithServiceID(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull serviceID, SCNetworkConnectionCallBack _Nullable callout, SCNetworkConnectionContext * _Nullable context) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nullable SCNetworkConnectionCopyServiceID(SCNetworkConnectionRef _Nonnull connection) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
SCNetworkConnectionStatus SCNetworkConnectionGetStatus(SCNetworkConnectionRef _Nonnull connection) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
CFDictionaryRef _Nullable SCNetworkConnectionCopyExtendedStatus(SCNetworkConnectionRef _Nonnull connection) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
CFDictionaryRef _Nullable SCNetworkConnectionCopyStatistics(SCNetworkConnectionRef _Nonnull connection) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkConnectionStart(SCNetworkConnectionRef _Nonnull connection, CFDictionaryRef _Nullable userOptions, Boolean linger) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkConnectionStop(SCNetworkConnectionRef _Nonnull connection, Boolean forceDisconnect) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
CFDictionaryRef _Nullable SCNetworkConnectionCopyUserOptions(SCNetworkConnectionRef _Nonnull connection) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkConnectionScheduleWithRunLoop(SCNetworkConnectionRef _Nonnull connection, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkConnectionUnscheduleFromRunLoop(SCNetworkConnectionRef _Nonnull connection, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.3)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkConnectionSetDispatchQueue(SCNetworkConnectionRef _Nonnull connection, dispatch_queue_t _Nullable queue) API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
