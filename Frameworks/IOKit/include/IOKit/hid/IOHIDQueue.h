#pragma once
#include <os/availability.h>
#include <CoreFoundation/CoreFoundation.h>
#include <IOKit/hid/IOHIDBase.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) __IOHIDQueue;
typedef struct __IOHIDQueue *IOHIDQueueRef;
/// The type of a queue.
extern CFTypeID IOHIDQueueGetTypeID(void) API_AVAILABLE(macos(10.5));
/// A queue for up to so many values of a device's elements.
extern IOHIDQueueRef _Nullable IOHIDQueueCreate(CFAllocatorRef _Nullable allocator, IOHIDDeviceRef _Nonnull device, CFIndex depth, IOOptionBits options) API_AVAILABLE(macos(10.5));
/// The device of a queue.
extern IOHIDDeviceRef _Nonnull IOHIDQueueGetDevice(IOHIDQueueRef _Nonnull queue) API_AVAILABLE(macos(10.5));
/// How many values a queue has room for.
extern CFIndex IOHIDQueueGetDepth(IOHIDQueueRef _Nonnull queue) API_AVAILABLE(macos(10.5));
/// Changes how many values a queue has room for.
extern void IOHIDQueueSetDepth(IOHIDQueueRef _Nonnull queue, CFIndex depth) API_AVAILABLE(macos(10.5));
/// Has the queue take the values of an element.
extern void IOHIDQueueAddElement(IOHIDQueueRef _Nonnull queue, IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// Has the queue no longer take the values of an element.
extern void IOHIDQueueRemoveElement(IOHIDQueueRef _Nonnull queue, IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// Whether the queue takes the values of an element.
extern Boolean IOHIDQueueContainsElement(IOHIDQueueRef _Nonnull queue, IOHIDElementRef _Nonnull element) API_AVAILABLE(macos(10.5));
/// Starts to take values.
extern void IOHIDQueueStart(IOHIDQueueRef _Nonnull queue) API_AVAILABLE(macos(10.5));
/// Takes no more values.
extern void IOHIDQueueStop(IOHIDQueueRef _Nonnull queue) API_AVAILABLE(macos(10.5));
/// Has a queue call the program on a run loop.
extern void IOHIDQueueScheduleWithRunLoop(IOHIDQueueRef _Nonnull queue, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.5));
/// Ends what `IOHIDQueueScheduleWithRunLoop` began.
extern void IOHIDQueueUnscheduleFromRunLoop(IOHIDQueueRef _Nonnull queue, CFRunLoopRef _Nonnull runLoop, CFStringRef _Nonnull runLoopMode) API_AVAILABLE(macos(10.5));
/// Has a queue call the program on a dispatch queue, once it is activated.
extern void IOHIDQueueSetDispatchQueue(IOHIDQueueRef _Nonnull queue, dispatch_queue_t _Nonnull dispatchQueue) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// Sets what is called on the dispatch queue once the queue is cancelled.
extern void IOHIDQueueSetCancelHandler(IOHIDQueueRef _Nonnull queue, dispatch_block_t _Nonnull handler) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// Starts the calls on the dispatch queue.
extern void IOHIDQueueActivate(IOHIDQueueRef _Nonnull queue) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// Ends the calls on the dispatch queue.
extern void IOHIDQueueCancel(IOHIDQueueRef _Nonnull queue) API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0));
/// Calls the program when a queue that was empty has a value.
extern void IOHIDQueueRegisterValueAvailableCallback(IOHIDQueueRef _Nonnull queue, IOHIDCallback _Nonnull callback, void * _Nullable context) API_AVAILABLE(macos(10.5));
/// Takes the oldest value from the queue, or gives null.
extern IOHIDValueRef _Nullable IOHIDQueueCopyNextValue(IOHIDQueueRef _Nonnull queue) API_AVAILABLE(macos(10.5));
/// Takes the oldest value from the queue, and waits so many seconds for one.
extern IOHIDValueRef _Nullable IOHIDQueueCopyNextValueWithTimeout(IOHIDQueueRef _Nonnull queue, CFTimeInterval timeout) API_AVAILABLE(macos(10.5));

#ifdef __cplusplus
}
#endif
