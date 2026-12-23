#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum {
    /// Nothing went wrong.
    kSCStatusOK = 0,
    /// It failed, for no particular reason.
    kSCStatusFailed = 1001,
    /// Something the function was given makes no sense to it.
    kSCStatusInvalidArgument = 1002,
    /// The program may not do this.
    kSCStatusAccessError = 1003,
    /// There is nothing under the key or path.
    kSCStatusNoKey = 1004,
    /// There is something under the key or name already.
    kSCStatusKeyExists = 1005,
    /// The lock is held already.
    kSCStatusLocked = 1006,
    /// This needs the lock.
    kSCStatusNeedLock = 1007,
    /// This is no session with the dynamic store.
    kSCStatusNoStoreSession = 2001,
    /// The dynamic store is not to be had.
    kSCStatusNoStoreServer = 2002,
    /// The session is told of changes in another way already.
    kSCStatusNotifierActive = 2003,
    /// These are no preferences.
    kSCStatusNoPrefsSession = 3001,
    /// Someone else is writing the preferences.
    kSCStatusPrefsBusy = 3002,
    /// The file of preferences is not there.
    kSCStatusNoConfigFile = 3003,
    /// The path is no link.
    kSCStatusNoLink = 3004,
    /// The file has changed since it was read.
    kSCStatusStale = 3005,
    /// One link leads to another too many times.
    kSCStatusMaxLink = 3006,
    /// It could not be found out how to reach the target.
    kSCStatusReachabilityUnknown = 4001,
    /// The connection has no service.
    kSCStatusConnectionNoService API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios, tvos, watchos) = 5001,
    /// Nothing is known of the connection now.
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
/// What `SCError` answers, as an error object whose code is the status. Release it.
CFErrorRef _Nonnull SCCopyLastError(void) API_AVAILABLE(macos(10.5), ios(2.0));
/// How the last function of this framework that failed on this thread did so. Functions that succeed may leave it as it was.
int SCError(void) API_AVAILABLE(macos(10.1), ios(2.0));
/// A short text for a status, in English. Statuses below 1000 are error numbers of the C library.
const char * _Nonnull SCErrorString(int status) API_AVAILABLE(macos(10.1), ios(2.0));

#ifdef __cplusplus
}
#endif
