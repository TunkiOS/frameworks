#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    /// There wasn't enough memory.
    kCMSimpleQueueError_AllocationFailed = -12770,
    /// Something that is needed was not given.
    kCMSimpleQueueError_RequiredParameterMissing = -12771,
    /// The error: parameter out of range.
    kCMSimpleQueueError_ParameterOutOfRange = -12772,
    /// The error: queue is full.
    kCMSimpleQueueError_QueueIsFull = -12773
};
#else

enum API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// There wasn't enough memory.
    kCMSimpleQueueError_AllocationFailed = -12770,
    /// Something that is needed was not given.
    kCMSimpleQueueError_RequiredParameterMissing = -12771,
    /// The error: parameter out of range.
    kCMSimpleQueueError_ParameterOutOfRange = -12772,
    /// The error: queue is full.
    kCMSimpleQueueError_QueueIsFull = -12773
};
#endif
struct __attribute__((objc_bridge(id))) opaqueCMSimpleQueue;
/// A queue of pointers, first in, first out, of a fixed size.
typedef struct opaqueCMSimpleQueue *CMSimpleQueueRef API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The Core Foundation type of simple queues.
extern CFTypeID CMSimpleQueueGetTypeID(void) API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a queue for some number of pointers.
extern OSStatus CMSimpleQueueCreate(CFAllocatorRef _Nullable allocator, int32_t capacity, __attribute__((cf_returns_retained)) CMSimpleQueueRef _Nullable * _Nonnull queueOut) API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Puts a pointer at the end.
extern OSStatus CMSimpleQueueEnqueue(CMSimpleQueueRef _Nonnull queue, const void * _Nonnull element) API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Takes the first pointer out.
extern const void * _Nullable CMSimpleQueueDequeue(CMSimpleQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The first pointer, which stays.
extern const void * _Nullable CMSimpleQueueGetHead(CMSimpleQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Takes all pointers out.
extern OSStatus CMSimpleQueueReset(CMSimpleQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How many pointers fit.
extern int32_t CMSimpleQueueGetCapacity(CMSimpleQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How many pointers are in a queue.
extern int32_t CMSimpleQueueGetCount(CMSimpleQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(6.0), visionos(1.0));

/// How full a queue is, from 0 to 1.
#define CMSimpleQueueGetFullness(queue) \
    (CMSimpleQueueGetCapacity(queue) > 0 ? (Float32)CMSimpleQueueGetCount(queue) / (Float32)CMSimpleQueueGetCapacity(queue) : 0.0f)

#ifdef __cplusplus
}
#endif
