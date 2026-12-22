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
CFTypeID SCDynamicStoreGetTypeID(void) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
SCDynamicStoreRef _Nullable SCDynamicStoreCreate(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull name, SCDynamicStoreCallBack _Nullable callout, SCDynamicStoreContext * _Nullable context) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
SCDynamicStoreRef _Nullable SCDynamicStoreCreateWithOptions(CFAllocatorRef _Nullable allocator, CFStringRef _Nonnull name, CFDictionaryRef _Nullable storeOptions, SCDynamicStoreCallBack _Nullable callout, SCDynamicStoreContext * _Nullable context) API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
extern const CFStringRef kSCDynamicStoreUseSessionKeys API_AVAILABLE(macos(10.4)) API_UNAVAILABLE(ios, tvos, watchos);
CFRunLoopSourceRef _Nullable SCDynamicStoreCreateRunLoopSource(CFAllocatorRef _Nullable allocator, SCDynamicStoreRef _Nonnull store, CFIndex order) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCDynamicStoreSetDispatchQueue(SCDynamicStoreRef _Nonnull store, dispatch_queue_t _Nullable queue) API_AVAILABLE(macos(10.6)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nullable SCDynamicStoreCopyKeyList(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull pattern) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCDynamicStoreAddValue(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull key, CFPropertyListRef _Nonnull value) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCDynamicStoreAddTemporaryValue(SCDynamicStoreRef _Nonnull store, CFStringRef _Nonnull key, CFPropertyListRef _Nonnull value) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFPropertyListRef _Nullable SCDynamicStoreCopyValue(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFDictionaryRef _Nullable SCDynamicStoreCopyMultiple(SCDynamicStoreRef _Nullable store, CFArrayRef _Nullable keys, CFArrayRef _Nullable patterns) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCDynamicStoreSetValue(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull key, CFPropertyListRef _Nonnull value) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCDynamicStoreSetMultiple(SCDynamicStoreRef _Nullable store, CFDictionaryRef _Nullable keysToSet, CFArrayRef _Nullable keysToRemove, CFArrayRef _Nullable keysToNotify) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCDynamicStoreRemoveValue(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCDynamicStoreNotifyValue(SCDynamicStoreRef _Nullable store, CFStringRef _Nonnull key) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
Boolean SCDynamicStoreSetNotificationKeys(SCDynamicStoreRef _Nonnull store, CFArrayRef _Nullable keys, CFArrayRef _Nullable patterns) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);
CFArrayRef _Nullable SCDynamicStoreCopyNotifiedKeys(SCDynamicStoreRef _Nonnull store) API_AVAILABLE(macos(10.1)) API_UNAVAILABLE(ios, tvos, watchos);

#ifdef __cplusplus
}
#endif
