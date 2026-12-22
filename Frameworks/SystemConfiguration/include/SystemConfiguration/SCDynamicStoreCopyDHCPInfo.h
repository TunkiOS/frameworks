#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CoreFoundation.h>
#include <SystemConfiguration/SCDynamicStore.h>

#ifdef __cplusplus
extern "C" {
#endif

CFDictionaryRef _Nullable SCDynamicStoreCopyDHCPInfo(SCDynamicStoreRef _Nullable store, CFStringRef _Nullable serviceID) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFDataRef _Nullable DHCPInfoGetOptionData(CFDictionaryRef _Nonnull info, UInt8 code) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFDateRef _Nullable DHCPInfoGetLeaseStartTime(CFDictionaryRef _Nonnull info) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFDateRef _Nullable DHCPInfoGetLeaseExpirationTime(CFDictionaryRef _Nonnull info) API_AVAILABLE(macos(10.8)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
