#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDBase.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __IOHIDQueue;
typedef struct __IOHIDQueue *IOHIDQueueRef;
extern CFTypeID IOHIDQueueGetTypeID(void) API_AVAILABLE(macos(10.5));
extern IOHIDQueueRef _Nullable IOHIDQueueCreate(CFAllocatorRef _Nullable allocator, IOHIDDeviceRef _Nonnull device, CFIndex depth, IOOptionBits options) API_AVAILABLE(macos(10.5));
extern IOHIDDeviceRef _Nonnull IOHIDQueueGetDevice(IOHIDQueueRef _Nonnull queue) API_AVAILABLE(macos(10.5));
extern CFIndex IOHIDQueueGetDepth(IOHIDQueueRef _Nonnull queue) API_AVAILABLE(macos(10.5));
extern void IOHIDQueueSetDepth(IOHIDQueueRef _Nonnull queue, CFIndex depth) API_AVAILABLE(macos(10.5));
extern void IOHIDQueueAddElement(IOHIDQueueRef _Nonnull queue, IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern void IOHIDQueueRemoveElement(IOHIDQueueRef _Nonnull queue, IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern Boolean IOHIDQueueContainsElement(IOHIDQueueRef _Nonnull queue, IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
extern void IOHIDQueueStart(IOHIDQueueRef _Nonnull queue) API_AVAILABLE(macos(10.5));
extern void IOHIDQueueStop(IOHIDQueueRef _Nonnull queue) API_AVAILABLE(macos(10.5));
extern void IOHIDQueueScheduleWithRunLoop(IOHIDQueueRef _Nonnull queue, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.5));
extern void IOHIDQueueUnscheduleFromRunLoop(IOHIDQueueRef _Nonnull queue, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.5));
extern void IOHIDQueueSetDispatchQueue(IOHIDQueueRef _Nonnull queue, dispatch_queue_t _Nonnull dispatchQueue) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDQueueSetCancelHandler(IOHIDQueueRef _Nonnull queue, dispatch_block_t _Nonnull handler) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDQueueActivate(IOHIDQueueRef _Nonnull queue) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDQueueCancel(IOHIDQueueRef _Nonnull queue) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
extern void IOHIDQueueRegisterValueAvailableCallback(IOHIDQueueRef _Nonnull queue, IOHIDCallback _Nonnull callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
extern IOHIDValueRef _Nullable IOHIDQueueCopyNextValue(IOHIDQueueRef _Nonnull queue) API_AVAILABLE(macos(10.5));
extern IOHIDValueRef _Nullable IOHIDQueueCopyNextValueWithTimeout(IOHIDQueueRef _Nonnull queue, CFTimeInterval timeout) API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
