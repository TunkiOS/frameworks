#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <sys/cdefs.h>
#include <CoreFoundation/CoreFoundation.h>
#include <SystemConfiguration/SCPreferences.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Makes an empty dictionary under a path, with a name nothing else has, and answers its path.
CFStringRef _Nullable SCPreferencesPathCreateUniqueChild(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull prefix) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The dictionary at a path. Links on the way are followed.
CFDictionaryRef _Nullable SCPreferencesPathGetValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull path) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Where the link at a path leads.
CFStringRef _Nullable SCPreferencesPathGetLink(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull path) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Puts a dictionary at a path, and makes those above it that are missing.
Boolean SCPreferencesPathSetValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull path, CFDictionaryRef _Nonnull value) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Makes a path a link to another one, which has to exist.
Boolean SCPreferencesPathSetLink(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull path, CFStringRef _Nonnull link) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Removes what is at a path, and the dictionaries above that are empty then.
Boolean SCPreferencesPathRemoveValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull path) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
