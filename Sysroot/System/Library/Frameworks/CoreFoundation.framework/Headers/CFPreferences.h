/* Preferences: values by key for a program, a person and a computer. See
 * "Preferences Utilities" in Apple's Core Foundation documentation. */
#ifndef _SYSROOT_CF_PREFERENCES_H
#define _SYSROOT_CF_PREFERENCES_H

#include <CoreFoundation/CFArray.h>
#include <CoreFoundation/CFBase.h>
#include <CoreFoundation/CFDictionary.h>
#include <CoreFoundation/CFPropertyList.h>
#include <CoreFoundation/CFString.h>

CF_EXTERN_C_BEGIN
CF_IMPLICIT_BRIDGING_ENABLED
CF_ASSUME_NONNULL_BEGIN

/* Whose they are. */
CF_EXPORT const CFStringRef kCFPreferencesCurrentApplication;
CF_EXPORT const CFStringRef kCFPreferencesAnyApplication;
CF_EXPORT const CFStringRef kCFPreferencesCurrentUser;
CF_EXPORT const CFStringRef kCFPreferencesAnyUser;
CF_EXPORT const CFStringRef kCFPreferencesCurrentHost;
CF_EXPORT const CFStringRef kCFPreferencesAnyHost;

/* A program's, looked for everywhere it may have them. */
CF_EXPORT CFPropertyListRef _Nullable CFPreferencesCopyAppValue(CFStringRef key, CFStringRef application);
CF_EXPORT Boolean CFPreferencesGetAppBooleanValue(CFStringRef key, CFStringRef application, Boolean *_Nullable valid);
CF_EXPORT CFIndex CFPreferencesGetAppIntegerValue(CFStringRef key, CFStringRef application, Boolean *_Nullable valid);
CF_EXPORT void CFPreferencesSetAppValue(CFStringRef key, CFPropertyListRef _Nullable value, CFStringRef application);
CF_EXPORT Boolean CFPreferencesAppSynchronize(CFStringRef application);
CF_EXPORT Boolean CFPreferencesAppValueIsForced(CFStringRef key, CFStringRef application);
CF_EXPORT void CFPreferencesAddSuitePreferencesToApp(CFStringRef application, CFStringRef suite);
CF_EXPORT void CFPreferencesRemoveSuitePreferencesFromApp(CFStringRef application, CFStringRef suite);

/* Those of exactly one program, person and computer. */
CF_EXPORT CFPropertyListRef _Nullable CFPreferencesCopyValue(CFStringRef key, CFStringRef application, CFStringRef user,
                                                   CFStringRef host);
CF_EXPORT CFDictionaryRef CFPreferencesCopyMultiple(CFArrayRef _Nullable keys, CFStringRef application,
                                                    CFStringRef user, CFStringRef host);
CF_EXPORT CFArrayRef _Nullable CFPreferencesCopyKeyList(CFStringRef application, CFStringRef user, CFStringRef host);
CF_EXPORT void CFPreferencesSetValue(CFStringRef key, CFPropertyListRef _Nullable value, CFStringRef application,
                                     CFStringRef user, CFStringRef host);
CF_EXPORT void CFPreferencesSetMultiple(CFDictionaryRef _Nullable values, CFArrayRef _Nullable removed,
                                        CFStringRef application, CFStringRef user, CFStringRef host);
CF_EXPORT Boolean CFPreferencesSynchronize(CFStringRef application, CFStringRef user, CFStringRef host);

CF_ASSUME_NONNULL_END
CF_IMPLICIT_BRIDGING_DISABLED
CF_EXTERN_C_END

#endif
