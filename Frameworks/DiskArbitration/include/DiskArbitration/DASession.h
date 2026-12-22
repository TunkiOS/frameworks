#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __DASession;
typedef struct __DASession *DASessionRef API_AVAILABLE(macos(10.4));
extern CFTypeID DASessionGetTypeID(void) API_AVAILABLE(macos(10.4));
extern DASessionRef _Nullable DASessionCreate(CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.4));
extern void DASessionScheduleWithRunLoop(DASessionRef _Nonnull session, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.4));
extern void DASessionUnscheduleFromRunLoop(DASessionRef _Nonnull session, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.4));
extern void DASessionSetDispatchQueue(DASessionRef _Nonnull session, dispatch_queue_t _Nullable queue) API_AVAILABLE(macos(10.7));
struct __attribute__((objc_bridge(id))) __DASession;
typedef struct __DASession *DAApprovalSessionRef __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern CFTypeID DAApprovalSessionGetTypeID(void) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern DAApprovalSessionRef _Nullable DAApprovalSessionCreate(CFAllocatorRef _Nullable allocator) API_AVAILABLE(macCatalyst(13.1)) API_UNAVAILABLE(ios, tvos, watchos) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern void DAApprovalSessionScheduleWithRunLoop(DAApprovalSessionRef _Nonnull session, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macCatalyst(13.1)) API_UNAVAILABLE(ios, tvos, watchos) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));
extern void DAApprovalSessionUnscheduleFromRunLoop(DAApprovalSessionRef _Nonnull session, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macCatalyst(13.1)) API_UNAVAILABLE(ios, tvos, watchos) __attribute__((availability(swift, unavailable, message="Not available in Swift.")));

#ifdef __cplusplus
}
#endif
