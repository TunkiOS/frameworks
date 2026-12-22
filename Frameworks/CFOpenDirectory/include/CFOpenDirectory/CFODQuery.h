#pragma once
#include <os/availability.h>

#define __OPENDIRECTORY_CFODQUERY__ 1

#include <CFOpenDirectory/CFOpenDirectory.h>

typedef void (*ODQueryCallback)(ODQueryRef, CFArrayRef, CFErrorRef, void *);

#ifdef __cplusplus
extern "C" {
#endif

extern CFTypeID ODQueryGetTypeID(void) API_AVAILABLE(macos(10.6));
extern ODQueryRef ODQueryCreateWithNode(CFAllocatorRef allocator, ODNodeRef node, CFTypeRef recordTypeOrList, ODAttributeType attribute, ODMatchType matchType, CFTypeRef queryValueOrList, CFTypeRef returnAttributeOrList, CFIndex maxResults, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern ODQueryRef ODQueryCreateWithNodeType(CFAllocatorRef allocator, ODNodeType nodeType, CFTypeRef recordTypeOrList, ODAttributeType attribute, ODMatchType matchType, CFTypeRef queryValueOrList, CFTypeRef returnAttributeOrList, CFIndex maxResults, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern CFArrayRef ODQueryCopyResults(ODQueryRef query, bool allowPartialResults, CFErrorRef *error) API_AVAILABLE(macos(10.6));
extern void ODQuerySynchronize(ODQueryRef query) API_AVAILABLE(macos(10.6));
extern void ODQuerySetCallback(ODQueryRef query, ODQueryCallback callback, void *userInfo) API_AVAILABLE(macos(10.6));
extern void ODQueryScheduleWithRunLoop(ODQueryRef query, CFRunLoopRef runLoop, CFStringRef runLoopMode) API_AVAILABLE(macos(10.6));
extern void ODQueryUnscheduleFromRunLoop(ODQueryRef query, CFRunLoopRef runLoop, CFStringRef runLoopMode) API_AVAILABLE(macos(10.6));
extern void ODQuerySetDispatchQueue(ODQueryRef query, dispatch_queue_t queue) API_AVAILABLE(macos(10.6));

#ifdef __cplusplus
}
#endif
