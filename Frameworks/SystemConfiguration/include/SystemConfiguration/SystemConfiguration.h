#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    kSCStatusOK = 0,
    kSCStatusFailed = 1001,
    kSCStatusInvalidArgument = 1002,
    kSCStatusAccessError = 1003,
    kSCStatusNoKey = 1004,
    kSCStatusKeyExists = 1005,
    kSCStatusLocked = 1006,
    kSCStatusNeedLock = 1007,
    kSCStatusNoStoreSession = 2001,
    kSCStatusNoStoreServer = 2002,
    kSCStatusNotifierActive = 2003,
    kSCStatusNoPrefsSession = 3001,
    kSCStatusPrefsBusy = 3002,
    kSCStatusNoConfigFile = 3003,
    kSCStatusNoLink = 3004,
    kSCStatusStale = 3005,
    kSCStatusMaxLink = 3006,
    kSCStatusReachabilityUnknown = 4001,
    kSCStatusConnectionNoService API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios, tvos, watchos) = 5001,
    kSCStatusConnectionIgnore API_AVAILABLE(macos(10.9)) API_UNAVAILABLE(ios, tvos, watchos) = 5002
};

#ifdef __cplusplus
}
#endif

#include <SystemConfiguration/SCDynamicStore.h>
#include <SystemConfiguration/SCDynamicStoreKey.h>
#include <SystemConfiguration/SCDynamicStoreCopySpecific.h>
#include <SystemConfiguration/SCPreferences.h>
#include <SystemConfiguration/SCPreferencesPath.h>
#include <SystemConfiguration/SCPreferencesSetSpecific.h>
#include <SystemConfiguration/SCSchemaDefinitions.h>
#include <SystemConfiguration/SCNetworkConfiguration.h>
#include <SystemConfiguration/SCNetwork.h>
#include <SystemConfiguration/SCNetworkReachability.h>
#include <SystemConfiguration/SCNetworkConnection.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef _Nonnull kCFErrorDomainSystemConfiguration API_AVAILABLE(macos(10.5), ios(2.0));
CFErrorRef _Nonnull SCCopyLastError(void) API_AVAILABLE(macos(10.5), ios(2.0));
int SCError(void) API_AVAILABLE(macos(10.1), ios(2.0));
const char * _Nonnull SCErrorString(int status) API_AVAILABLE(macos(10.1), ios(2.0));

#ifdef __cplusplus
}
#endif
