#pragma once
#include <os/availability.h>

#define __COREFOUNDATION_CFPREFERENCES__ 1

#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFString.h>

#ifdef __cplusplus
extern "C" {
#endif

extern const CFStringRef _Nonnull kCFPreferencesAnyApplication;
extern const CFStringRef _Nonnull kCFPreferencesCurrentApplication;
extern const CFStringRef _Nonnull kCFPreferencesAnyHost;
extern const CFStringRef _Nonnull kCFPreferencesCurrentHost;
extern const CFStringRef _Nonnull kCFPreferencesAnyUser;
extern const CFStringRef _Nonnull kCFPreferencesCurrentUser;
extern CFPropertyListRef _Nullable CFPreferencesCopyAppValue(CFStringRef _Nonnull key, CFStringRef _Nonnull applicationID);
extern Boolean CFPreferencesGetAppBooleanValue(CFStringRef _Nonnull key, CFStringRef _Nonnull applicationID, Boolean * _Nullable keyExistsAndHasValidFormat);
extern CFIndex CFPreferencesGetAppIntegerValue(CFStringRef _Nonnull key, CFStringRef _Nonnull applicationID, Boolean * _Nullable keyExistsAndHasValidFormat);
extern void CFPreferencesSetAppValue(CFStringRef _Nonnull key, CFPropertyListRef _Nullable value, CFStringRef _Nonnull applicationID);
extern void CFPreferencesAddSuitePreferencesToApp(CFStringRef _Nonnull applicationID, CFStringRef _Nonnull suiteID);
extern void CFPreferencesRemoveSuitePreferencesFromApp(CFStringRef _Nonnull applicationID, CFStringRef _Nonnull suiteID);
extern Boolean CFPreferencesAppSynchronize(CFStringRef _Nonnull applicationID);
extern CFPropertyListRef _Nullable CFPreferencesCopyValue(CFStringRef _Nonnull key, CFStringRef _Nonnull applicationID, CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName);
extern CFDictionaryRef _Nonnull CFPreferencesCopyMultiple(CFArrayRef _Nullable keysToFetch, CFStringRef _Nonnull applicationID, CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName);
extern void CFPreferencesSetValue(CFStringRef _Nonnull key, CFPropertyListRef _Nullable value, CFStringRef _Nonnull applicationID, CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName);
extern void CFPreferencesSetMultiple(CFDictionaryRef _Nullable keysToSet, CFArrayRef _Nullable keysToRemove, CFStringRef _Nonnull applicationID, CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName);
extern Boolean CFPreferencesSynchronize(CFStringRef _Nonnull applicationID, CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName);
extern CFArrayRef _Nullable CFPreferencesCopyApplicationList(CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName) API_DEPRECATED("No longer supported.", macos(10.0, 10.9), ios(2.0, 7.0), watchos(2.0, 2.0), tvos(9.0, 9.0));
extern CFArrayRef _Nullable CFPreferencesCopyKeyList(CFStringRef _Nonnull applicationID, CFStringRef _Nonnull userName, CFStringRef _Nonnull hostName);
extern Boolean CFPreferencesAppValueIsForced(CFStringRef _Nonnull key, CFStringRef _Nonnull applicationID);

#ifdef __cplusplus
}
#endif
