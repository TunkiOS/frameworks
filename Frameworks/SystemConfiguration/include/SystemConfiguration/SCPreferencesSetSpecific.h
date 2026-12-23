#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CoreFoundation.h>
#include <SystemConfiguration/SCPreferences.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Sets the computer's name in these preferences, or removes it.
Boolean SCPreferencesSetComputerName(SCPreferencesRef _Nonnull prefs, CFStringRef _Nullable name, CFStringEncoding nameEncoding) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Sets the machine's name on its local network in these preferences, or removes it. It can only have letters, digits and hyphens.
Boolean SCPreferencesSetLocalHostName(SCPreferencesRef _Nonnull prefs, CFStringRef _Nullable name) API_AVAILABLE(macos(10.2)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
