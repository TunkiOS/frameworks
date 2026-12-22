#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <TargetConditionals.h>
#include <sys/cdefs.h>
#include <dispatch/dispatch.h>
#include <CoreFoundation/CoreFoundation.h>
#include <SystemConfiguration/SCDynamicStore.h>
#include <Security/Security.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __SCPreferences;
typedef const struct __SCPreferences *SCPreferencesRef;
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SCPreferencesNotification : uint32_t;
typedef enum SCPreferencesNotification SCPreferencesNotification;

enum SCPreferencesNotification : uint32_t {
    kSCPreferencesNotificationCommit API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos) = 1 << 0,
    kSCPreferencesNotificationApply API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos) = 1 << 1
};
#else
typedef uint32_t SCPreferencesNotification;

enum {
    kSCPreferencesNotificationCommit API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos) = 1 << 0,
    kSCPreferencesNotificationApply API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos) = 1 << 1
};
#endif

typedef struct {
    CFIndex version;
    void * _Nullable info;
    const void * _Nonnull (* _Nullable retain)(const void * _Nonnull);
    void (* _Nullable release)(const void * _Nonnull);
    CFStringRef _Nonnull (* _Nullable copyDescription)(const void * _Nonnull);
} SCPreferencesContext;
typedef void (*SCPreferencesCallBack)(SCPreferencesRef _Nonnull, SCPreferencesNotification, void * _Nullable);
CFTypeID SCPreferencesGetTypeID(void) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
SCPreferencesRef _Nullable SCPreferencesCreate(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull name, CFStringRef _Nullable prefsID) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
SCPreferencesRef _Nullable SCPreferencesCreateWithAuthorization(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull name, CFStringRef _Nullable prefsID, AuthorizationRef _Nullable authorization) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCPreferencesLock(SCPreferencesRef _Nonnull prefs, Boolean wait) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCPreferencesCommitChanges(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCPreferencesApplyChanges(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCPreferencesUnlock(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFDataRef _Nullable SCPreferencesGetSignature(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nullable SCPreferencesCopyKeyList(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFPropertyListRef _Nullable SCPreferencesGetValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCPreferencesAddValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull key, CFPropertyListRef _Nonnull value) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCPreferencesSetValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull key, CFPropertyListRef _Nonnull value) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCPreferencesRemoveValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCPreferencesSetCallback(SCPreferencesRef _Nonnull prefs, SCPreferencesCallBack _Nullable callout, SCPreferencesContext * _Nullable context) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCPreferencesScheduleWithRunLoop(SCPreferencesRef _Nonnull prefs, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCPreferencesUnscheduleFromRunLoop(SCPreferencesRef _Nonnull prefs, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCPreferencesSetDispatchQueue(SCPreferencesRef _Nonnull prefs, dispatch_queue_t _Nullable queue) API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios, tvos, watchos);
void SCPreferencesSynchronize(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
