#pragma once
#include <os/availability.h>
#include <os/availability.h>
#include <TargetConditionals.h>
#include <sys/cdefs.h>
#include <dispatch/dispatch.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __SCDynamicStore;
typedef const struct __SCDynamicStore *SCDynamicStoreRef;

typedef struct {
    CFIndex version;
    void * _Nullable info;
    const void * _Nonnull (* _Nullable retain)(const void * _Nonnull);
    void (* _Nullable release)(const void * _Nonnull);
    CFStringRef _Nonnull (* _Nullable copyDescription)(const void * _Nonnull);
} SCDynamicStoreContext;
typedef void (*SCDynamicStoreCallBack)(SCDynamicStoreRef _Nonnull, CFArrayRef _Nonnull, void * _Nullable);
/// The Core Foundation type of sessions with the dynamic store.
CFTypeID SCDynamicStoreGetTypeID(void) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Begins a session with the dynamic store. The callback is given the keys that changed, once the session has keys to watch and a run loop source or a queue.
SCDynamicStoreRef _Nullable SCDynamicStoreCreate(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull name, SCDynamicStoreCallBack _Nullable callout, SCDynamicStoreContext * _Nullable context) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Begins a session, as `SCDynamicStoreCreate` does. The options are for sessions that write, so they change nothing here.
SCDynamicStoreRef _Nullable SCDynamicStoreCreateWithOptions(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull name, CFDictionaryRef _Nullable storeOptions, SCDynamicStoreCallBack _Nullable callout, SCDynamicStoreContext * _Nullable context) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCDynamicStoreUseSessionKeys API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
/// The source that calls a session's callback. A session has a single one, with the order it was first asked for. It fails if the session has a queue.
CFRunLoopSourceRef _Nullable SCDynamicStoreCreateRunLoopSource(CFAllocatorRef _Nullable allocator, SCDynamicStoreRef _Nonnull store, CFIndex order) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Calls a session's callback on a queue, or no longer if that is `NULL`. It fails if the session has, or had, a run loop source.
Boolean SCDynamicStoreSetDispatchQueue(SCDynamicStoreRef _Nonnull store, dispatch_queue_t _Nullable queue) API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios, tvos, watchos);
/// The keys that a regular expression matches as a whole.
CFArrayRef _Nullable SCDynamicStoreCopyKeyList(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull pattern) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Adds a value under a new key. Only the system may, so it fails with `kSCStatusAccessError`.
Boolean SCDynamicStoreAddValue(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull key, CFPropertyListRef _Nonnull value) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Adds a value for as long as the session exists. Only the system may, so it fails with `kSCStatusAccessError`.
Boolean SCDynamicStoreAddTemporaryValue(SCDynamicStoreRef _Nonnull store, CFStringRef _Nonnull key, CFPropertyListRef _Nonnull value) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The value under a key. Without a session it can be read too.
CFPropertyListRef _Nullable SCDynamicStoreCopyValue(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The values under some keys, and under those that patterns match, in one dictionary. What isn't there is left out.
CFDictionaryRef _Nullable SCDynamicStoreCopyMultiple(SCDynamicStoreRef _Nullable store, CFArrayRef _Nullable keys, CFArrayRef _Nullable patterns) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Sets the value under a key. Only the system may, so it fails with `kSCStatusAccessError`.
Boolean SCDynamicStoreSetValue(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull key, CFPropertyListRef _Nonnull value) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Sets, removes and announces several keys at once. Only the system may, so it fails if there is anything to do.
Boolean SCDynamicStoreSetMultiple(SCDynamicStoreRef _Nullable store, CFDictionaryRef _Nullable keysToSet, CFArrayRef _Nullable keysToRemove, CFArrayRef _Nullable keysToNotify) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Removes a key. Only the system may, so it fails with `kSCStatusAccessError`.
Boolean SCDynamicStoreRemoveValue(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Announces a key as changed. Only the system may, so it fails with `kSCStatusAccessError`.
Boolean SCDynamicStoreNotifyValue(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// Says which keys a session hears of: the ones named, and those that a pattern matches. They replace the ones before.
Boolean SCDynamicStoreSetNotificationKeys(SCDynamicStoreRef _Nonnull store, CFArrayRef _Nullable keys, CFArrayRef _Nullable patterns) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
/// The watched keys that have changed since this was last asked, or since the last callback.
CFArrayRef _Nullable SCDynamicStoreCopyNotifiedKeys(SCDynamicStoreRef _Nonnull store) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
