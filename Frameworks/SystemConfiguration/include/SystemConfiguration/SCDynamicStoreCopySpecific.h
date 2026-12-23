#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <sys/cdefs.h>
#include <sys/types.h>
#include <CoreFoundation/CoreFoundation.h>
#include <SystemConfiguration/SCDynamicStore.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The name a person gave the machine, and the encoding that suits it.
CFStringRef _Nullable SCDynamicStoreCopyComputerName(SCDynamicStoreRef _Nullable store, CFStringEncoding * _Nullable nameEncoding) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The name of the user who sits at the machine, with their user and group numbers.
CFStringRef _Nullable SCDynamicStoreCopyConsoleUser(SCDynamicStoreRef _Nullable store, uid_t * _Nullable uid, gid_t * _Nullable gid) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The machine's name on its local network, without a domain.
CFStringRef _Nullable SCDynamicStoreCopyLocalHostName(SCDynamicStoreRef _Nullable store) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The path of the network location in use, in preferences.
CFStringRef _Nullable SCDynamicStoreCopyLocation(SCDynamicStoreRef _Nullable store) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The proxies that programs are to use.
CFDictionaryRef _Nullable SCDynamicStoreCopyProxies(SCDynamicStoreRef _Nullable store) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
