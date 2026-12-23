#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <sys/cdefs.h>
#include <sys/types.h>
#include <sys/socket.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kSCNetworkFlagsTransientConnection = 1 << 0,
    kSCNetworkFlagsReachable = 1 << 1,
    kSCNetworkFlagsConnectionRequired = 1 << 2,
    kSCNetworkFlagsConnectionAutomatic = 1 << 3,
    kSCNetworkFlagsInterventionRequired = 1 << 4,
    kSCNetworkFlagsIsLocalAddress = 1 << 16,
    kSCNetworkFlagsIsDirect = 1 << 17
};
typedef uint32_t SCNetworkConnectionFlags;
/// How an address could be reached now.
Boolean SCNetworkCheckReachabilityByAddress(const struct sockaddr * _Nonnull address, socklen_t addrlen, SCNetworkConnectionFlags * _Nonnull flags) API_DEPRECATED("No longer supported.", macos(10.1, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
/// How a host could be reached now, by its name.
Boolean SCNetworkCheckReachabilityByName(const char * _Nonnull nodename, SCNetworkConnectionFlags * _Nonnull flags) API_DEPRECATED("No longer supported.", macos(10.1, 10.6)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCNetworkInterfaceRefreshConfiguration(CFStringRef _Nonnull ifName) API_DEPRECATED("No longer supported.", macos(10.1, 10.5)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
