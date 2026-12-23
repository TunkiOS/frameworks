#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <TargetConditionals.h>
#include <sys/cdefs.h>
#include <dispatch/dispatch.h>
#include <CoreFoundation/CoreFoundation.h>
#include <SystemConfiguration/SCDynamicStore.h>
#include <Security/Security.h>
#if !TARGET_OS_OSX
typedef const struct AuthorizationOpaqueRef *AuthorizationRef;
#endif

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __SCPreferences;
typedef const struct __SCPreferences *SCPreferencesRef;
#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) SCPreferencesNotification : uint32_t;
typedef enum SCPreferencesNotification SCPreferencesNotification;

enum SCPreferencesNotification : uint32_t {
    /// The file was written.
    kSCPreferencesNotificationCommit API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos) = 1 << 0,
    /// What the file says is to take effect.
    kSCPreferencesNotificationApply API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos) = 1 << 1
};
#else
typedef uint32_t SCPreferencesNotification;

enum {
    /// The file was written.
    kSCPreferencesNotificationCommit API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos) = 1 << 0,
    /// What the file says is to take effect.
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
/// The Core Foundation type of preferences.
CFTypeID SCPreferencesGetTypeID(void) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Opens a file of preferences: one in the system's folder for them, one at a full path, or that of the network if none is named. A file that isn't there gives empty preferences, and `SCError` says so.
SCPreferencesRef _Nullable SCPreferencesCreate(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull name, CFStringRef _Nullable prefsID) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Opens a file of preferences, as `SCPreferencesCreate` does. The authorization doesn't make it possible to write them.
SCPreferencesRef _Nullable SCPreferencesCreateWithAuthorization(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull name, CFStringRef _Nullable prefsID, AuthorizationRef _Nullable authorization) API_AVAILABLE(macos(10.5)) API_UNAVAILABLE(ios, tvos, watchos);
/// Keeps others from writing the file. Only the system may, so it fails with `kSCStatusAccessError`.
Boolean SCPreferencesLock(SCPreferencesRef _Nonnull prefs, Boolean wait) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Writes the changes to the file. Only the system may, so it fails with `kSCStatusAccessError`.
Boolean SCPreferencesCommitChanges(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Puts what the file says into effect. Only the system may, so it fails with `kSCStatusAccessError`.
Boolean SCPreferencesApplyChanges(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Lets others write the file again. It fails with `kSCStatusNeedLock`, as there is never a lock.
Boolean SCPreferencesUnlock(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Bytes that are different once the file has changed.
CFDataRef _Nullable SCPreferencesGetSignature(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The keys at the top of the preferences.
CFArrayRef _Nullable SCPreferencesCopyKeyList(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The value of a key at the top.
CFPropertyListRef _Nullable SCPreferencesGetValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Sets the value of a key that isn't there yet, in this copy of the preferences.
Boolean SCPreferencesAddValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull key, CFPropertyListRef _Nonnull value) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Sets the value of a key, in this copy of the preferences.
Boolean SCPreferencesSetValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull key, CFPropertyListRef _Nonnull value) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Removes a key, in this copy of the preferences.
Boolean SCPreferencesRemoveValue(SCPreferencesRef _Nonnull prefs, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Sets what is called when someone writes the file or puts it into effect.
Boolean SCPreferencesSetCallback(SCPreferencesRef _Nonnull prefs, SCPreferencesCallBack _Nullable callout, SCPreferencesContext * _Nullable context) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
/// Has the callback called on a run loop.
Boolean SCPreferencesScheduleWithRunLoop(SCPreferencesRef _Nonnull prefs, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
/// Has the callback no longer called on a run loop.
Boolean SCPreferencesUnscheduleFromRunLoop(SCPreferencesRef _Nonnull prefs, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
/// Has the callback called on a queue, or no longer if that is `NULL`.
Boolean SCPreferencesSetDispatchQueue(SCPreferencesRef _Nonnull prefs, dispatch_queue_t _Nullable queue) API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios, tvos, watchos);
/// Forgets the changes that weren't written, and reads the file again.
void SCPreferencesSynchronize(SCPreferencesRef _Nonnull prefs) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
