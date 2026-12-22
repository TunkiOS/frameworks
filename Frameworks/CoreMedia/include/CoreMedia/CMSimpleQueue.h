#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    kCMSimpleQueueError_AllocationFailed = -12770,
    kCMSimpleQueueError_RequiredParameterMissing = -12771,
    kCMSimpleQueueError_ParameterOutOfRange = -12772,
    kCMSimpleQueueError_QueueIsFull = -12773
};
#else

enum API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMSimpleQueueError_AllocationFailed = -12770,
    kCMSimpleQueueError_RequiredParameterMissing = -12771,
    kCMSimpleQueueError_ParameterOutOfRange = -12772,
    kCMSimpleQueueError_QueueIsFull = -12773
};
#endif
struct __attribute__((objc_bridge(id))) opaqueCMSimpleQueue;
typedef struct opaqueCMSimpleQueue *CMSimpleQueueRef API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFTypeID CMSimpleQueueGetTypeID(void) API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSimpleQueueCreate(CFAllocatorRef _Nullable allocator, int32_t capacity, __attribute__((cf_returns_retained)) CMSimpleQueueRef _Nullable * _Nonnull queueOut) API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSimpleQueueEnqueue(CMSimpleQueueRef _Nonnull queue, const void * _Nonnull element) API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const void * _Nullable CMSimpleQueueDequeue(CMSimpleQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const void * _Nullable CMSimpleQueueGetHead(CMSimpleQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSimpleQueueReset(CMSimpleQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern int32_t CMSimpleQueueGetCapacity(CMSimpleQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern int32_t CMSimpleQueueGetCount(CMSimpleQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
