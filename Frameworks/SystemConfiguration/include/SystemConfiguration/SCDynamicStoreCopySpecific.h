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

CFStringRef _Nullable SCDynamicStoreCopyComputerName(SCDynamicStoreRef _Nullable store, CFStringEncoding * _Nullable nameEncoding) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nullable SCDynamicStoreCopyConsoleUser(SCDynamicStoreRef _Nullable store, uid_t * _Nullable uid, gid_t * _Nullable gid) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nullable SCDynamicStoreCopyLocalHostName(SCDynamicStoreRef _Nullable store) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nullable SCDynamicStoreCopyLocation(SCDynamicStoreRef _Nullable store) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFDictionaryRef _Nullable SCDynamicStoreCopyProxies(SCDynamicStoreRef _Nullable store) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
