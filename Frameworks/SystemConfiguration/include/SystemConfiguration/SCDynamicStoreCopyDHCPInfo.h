#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CoreFoundation.h>
#include <SystemConfiguration/SCDynamicStore.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The lease of a service, or of the primary one if none is named.
CFDictionaryRef _Nullable SCDynamicStoreCopyDHCPInfo(SCDynamicStoreRef _Nullable store, CFStringRef _Nullable serviceID) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The bytes of one of a lease's options, by its number.
CFDataRef _Nullable DHCPInfoGetOptionData(CFDictionaryRef _Nonnull info, UInt8 code) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// When a lease began.
CFDateRef _Nullable DHCPInfoGetLeaseStartTime(CFDictionaryRef _Nonnull info) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// When a lease ends.
CFDateRef _Nullable DHCPInfoGetLeaseExpirationTime(CFDictionaryRef _Nonnull info) API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
