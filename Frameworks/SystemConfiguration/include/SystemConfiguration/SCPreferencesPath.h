#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CoreFoundation.h>
#include <SystemConfiguration/SCPreferences.h>

#ifdef __cplusplus
extern "C" {
#endif

CFStringRef _Nullable SCPreferencesPathCreateUniqueChild(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull prefix) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFDictionaryRef _Nullable SCPreferencesPathGetValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull path) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFStringRef _Nullable SCPreferencesPathGetLink(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull path) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCPreferencesPathSetValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull path, CFDictionaryRef _Nonnull value) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCPreferencesPathSetLink(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull path, CFStringRef _Nonnull link) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCPreferencesPathRemoveValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull path) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
