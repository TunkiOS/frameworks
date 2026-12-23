#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

Boolean CNSetSupportedSSIDs(CFArrayRef _Nonnull ssidArray) API_AVAILABLE(macos(10.8)) API_DEPRECATED("No longer supported.", ios(4.0, 9.0)) API_UNAVAILABLE(tvos, watchos);
Boolean CNMarkPortalOnline(CFStringRef _Nonnull interfaceName) API_AVAILABLE(macos(10.8)) API_DEPRECATED("No longer supported.", ios(4.0, 9.0)) API_UNAVAILABLE(tvos, watchos);
Boolean CNMarkPortalOffline(CFStringRef _Nonnull interfaceName) API_AVAILABLE(macos(10.8)) API_DEPRECATED("No longer supported.", ios(4.0, 9.0)) API_UNAVAILABLE(tvos, watchos);
/// The names of the Wi-Fi interfaces, or `NULL` if there are none.
CFArrayRef _Nullable CNCopySupportedInterfaces(void) API_AVAILABLE(macos(10.8), ios(4.1)) API_UNAVAILABLE(tvos, watchos);
extern const CFStringRef kCNNetworkInfoKeySSIDData API_AVAILABLE(ios(4.1)) API_UNAVAILABLE(macos, tvos, watchos);
extern const CFStringRef kCNNetworkInfoKeySSID API_AVAILABLE(ios(4.1)) API_UNAVAILABLE(macos, tvos, watchos);
extern const CFStringRef kCNNetworkInfoKeyBSSID API_AVAILABLE(ios(4.1)) API_UNAVAILABLE(macos, tvos, watchos);
/// The Wi-Fi network an interface is on. Programs aren't told here, so it answers `NULL`.
CFDictionaryRef _Nullable CNCopyCurrentNetworkInfo(CFStringRef _Nonnull interfaceName) API_DEPRECATED("No longer supported.", ios(4.1, 100000), macCatalyst(14.0, 100000)) API_UNAVAILABLE(macos, tvos, watchos, visionos);

#ifdef __cplusplus
}
#endif
