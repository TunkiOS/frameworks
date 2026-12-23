#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreFoundation/CoreFoundation.h>
#include <CoreMedia/CMTime.h>

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    /// There wasn't enough memory.
    kCMBufferQueueError_AllocationFailed = -12760,
    /// Something that is needed was not given.
    kCMBufferQueueError_RequiredParameterMissing = -12761,
    /// The error: invalid CM buffer callbacks struct.
    kCMBufferQueueError_InvalidCMBufferCallbacksStruct = -12762,
    /// The error: enqueue after end of data.
    kCMBufferQueueError_EnqueueAfterEndOfData = -12763,
    /// The error: queue is full.
    kCMBufferQueueError_QueueIsFull = -12764,
    /// The error: bad trigger duration.
    kCMBufferQueueError_BadTriggerDuration = -12765,
    /// The error: cannot modify queue from trigger callback.
    kCMBufferQueueError_CannotModifyQueueFromTriggerCallback = -12766,
    /// The error: invalid trigger condition.
    kCMBufferQueueError_InvalidTriggerCondition = -12767,
    /// The error: invalid trigger token.
    kCMBufferQueueError_InvalidTriggerToken = -12768,
    /// The error: invalid buffer.
    kCMBufferQueueError_InvalidBuffer = -12769
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// There wasn't enough memory.
    kCMBufferQueueError_AllocationFailed = -12760,
    /// Something that is needed was not given.
    kCMBufferQueueError_RequiredParameterMissing = -12761,
    /// The error: invalid CM buffer callbacks struct.
    kCMBufferQueueError_InvalidCMBufferCallbacksStruct = -12762,
    /// The error: enqueue after end of data.
    kCMBufferQueueError_EnqueueAfterEndOfData = -12763,
    /// The error: queue is full.
    kCMBufferQueueError_QueueIsFull = -12764,
    /// The error: bad trigger duration.
    kCMBufferQueueError_BadTriggerDuration = -12765,
    /// The error: cannot modify queue from trigger callback.
    kCMBufferQueueError_CannotModifyQueueFromTriggerCallback = -12766,
    /// The error: invalid trigger condition.
    kCMBufferQueueError_InvalidTriggerCondition = -12767,
    /// The error: invalid trigger token.
    kCMBufferQueueError_InvalidTriggerToken = -12768,
    /// The error: invalid buffer.
    kCMBufferQueueError_InvalidBuffer = -12769
};
#endif
struct __attribute__((objc_bridge(id))) opaqueCMBufferQueue;
/// A queue of buffers with times.
typedef struct opaqueCMBufferQueue *CMBufferQueueRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Any object that a queue can hold.
typedef CFTypeRef CMBufferRef __attribute__((objc_bridge(id))) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Tells a time of a buffer.
typedef CMTime (*CMBufferGetTimeCallback)(CMBufferRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Tells a time of a buffer.
typedef CMTime (^CMBufferGetTimeHandler)(CMBufferRef _Nonnull) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
/// Tells whether something is true of a buffer.
typedef Boolean (*CMBufferGetBooleanCallback)(CMBufferRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Tells whether something is true of a buffer.
typedef Boolean (^CMBufferGetBooleanHandler)(CMBufferRef _Nonnull) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
/// Tells which of two buffers comes first.
typedef CFComparisonResult (*CMBufferCompareCallback)(CMBufferRef _Nonnull, CMBufferRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Tells which of two buffers comes first.
typedef CFComparisonResult (^CMBufferCompareHandler)(CMBufferRef _Nonnull, CMBufferRef _Nonnull) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
/// Tells how many bytes a buffer has.
typedef size_t (*CMBufferGetSizeCallback)(CMBufferRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.10), ios(7.1), tvos(9.0), watchos(6.0), visionos(1.0));
/// Tells how many bytes a buffer has.
typedef size_t (^CMBufferGetSizeHandler)(CMBufferRef _Nonnull) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));

#pragma pack(push, 4)
/// The functions a queue asks about its buffers.
typedef struct {
    uint32_t version;
    void * _Nullable refcon;
    CMBufferGetTimeCallback _Nullable getDecodeTimeStamp;
    CMBufferGetTimeCallback _Nullable getPresentationTimeStamp;
    CMBufferGetTimeCallback _Nonnull getDuration;
    CMBufferGetBooleanCallback _Nullable isDataReady;
    CMBufferCompareCallback _Nullable compare;
    CFStringRef _Nullable dataBecameReadyNotification;
    CMBufferGetSizeCallback _Nullable getSize;
} CMBufferCallbacks API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#pragma pack(pop)

/// The blocks a queue asks about its buffers.
typedef struct {
    uintptr_t version;
    CMBufferGetTimeHandler _Nullable getDecodeTimeStamp;
    CMBufferGetTimeHandler _Nullable getPresentationTimeStamp;
    CMBufferGetTimeHandler _Nonnull getDuration;
    CMBufferGetBooleanHandler _Nullable isDataReady;
    CMBufferCompareHandler _Nullable compare;
    CFStringRef _Nullable dataBecameReadyNotification;
    CMBufferGetSizeHandler _Nullable getSize;
} CMBufferHandlers API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
/// The functions for sample buffers that stay in the order they come.
extern const CMBufferCallbacks * _Nonnull CMBufferQueueGetCallbacksForUnsortedSampleBuffers(void) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The functions for sample buffers in the order they are shown.
extern const CMBufferCallbacks * _Nonnull CMBufferQueueGetCallbacksForSampleBuffersSortedByOutputPTS(void) API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a queue that asks functions. A capacity of 0 is no limit.
extern OSStatus CMBufferQueueCreate(CFAllocatorRef _Nullable allocator, CMItemCount capacity, const CMBufferCallbacks * _Nonnull callbacks, __attribute__((cf_returns_retained)) CMBufferQueueRef _Nullable * _Nonnull queueOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a queue that asks blocks. A capacity of 0 is no limit.
extern OSStatus CMBufferQueueCreateWithHandlers(CFAllocatorRef _Nullable allocator, CMItemCount capacity, const CMBufferHandlers * _Nonnull handlers, __attribute__((cf_returns_retained)) CMBufferQueueRef _Nullable * _Nonnull queueOut) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
/// The Core Foundation type of buffer queues.
extern CFTypeID CMBufferQueueGetTypeID(void) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Puts a buffer into a queue.
extern OSStatus CMBufferQueueEnqueue(CMBufferQueueRef _Nonnull queue, CMBufferRef _Nonnull buf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Takes the first buffer out.
__attribute__((cf_returns_retained)) extern CMBufferRef _Nullable CMBufferQueueDequeueAndRetain(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Takes the first buffer out if its data has come.
__attribute__((cf_returns_retained)) extern CMBufferRef _Nullable CMBufferQueueDequeueIfDataReadyAndRetain(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The first buffer, which stays in the queue.
extern CMBufferRef _Nullable CMBufferQueueGetHead(CMBufferQueueRef _Nonnull queue) API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(6.0, 11.0), visionos(1.0, 2.0));
/// The first buffer, which stays in the queue. The caller releases it.
__attribute__((cf_returns_retained)) extern CMBufferRef _Nullable CMBufferQueueCopyHead(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Whether a queue has no buffers.
extern Boolean CMBufferQueueIsEmpty(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Tells a queue that no buffers will follow.
extern OSStatus CMBufferQueueMarkEndOfData(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether the end was marked.
extern Boolean CMBufferQueueContainsEndOfData(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether the end was marked and all buffers are out.
extern Boolean CMBufferQueueIsAtEndOfData(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Takes all buffers out, and the mark of the end.
extern OSStatus CMBufferQueueReset(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Takes all buffers out and shows each to a function.
extern OSStatus CMBufferQueueResetWithCallback(CMBufferQueueRef _Nonnull queue, __attribute__((noescape)) void (*callback)(CMBufferRef _Nonnull, void * _Nullable), void * _Nullable refcon) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How many buffers are in a queue.
extern CMItemCount CMBufferQueueGetBufferCount(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The durations of all buffers together.
extern CMTime CMBufferQueueGetDuration(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The first time at which a buffer is decoded.
extern CMTime CMBufferQueueGetMinDecodeTimeStamp(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// When the first buffer is decoded.
extern CMTime CMBufferQueueGetFirstDecodeTimeStamp(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The first time at which a buffer is shown.
extern CMTime CMBufferQueueGetMinPresentationTimeStamp(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// When the first buffer is shown.
extern CMTime CMBufferQueueGetFirstPresentationTimeStamp(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The last time at which a buffer is shown.
extern CMTime CMBufferQueueGetMaxPresentationTimeStamp(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The latest time at which a buffer ends.
extern CMTime CMBufferQueueGetEndPresentationTimeStamp(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The bytes of all buffers together.
extern size_t CMBufferQueueGetTotalSize(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.10), ios(7.1), tvos(9.0), watchos(6.0), visionos(1.0));
struct opaqueCMBufferQueueTriggerToken;
/// Names a trigger of a queue.
typedef struct opaqueCMBufferQueueTriggerToken *CMBufferQueueTriggerToken API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Told when a trigger goes off.
typedef void (*CMBufferQueueTriggerCallback)(void * _Nullable, CMBufferQueueTriggerToken _Nonnull) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Told when a trigger goes off.
typedef void (^CMBufferQueueTriggerHandler)(CMBufferQueueTriggerToken _Nonnull) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
/// When a trigger goes off.
typedef int32_t CMBufferQueueTriggerCondition API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMBufferQueueTriggerCondition {
    /// When duration becomes less than.
    kCMBufferQueueTrigger_WhenDurationBecomesLessThan = 1,
    /// When duration becomes less than or equal to.
    kCMBufferQueueTrigger_WhenDurationBecomesLessThanOrEqualTo = 2,
    /// When duration becomes greater than.
    kCMBufferQueueTrigger_WhenDurationBecomesGreaterThan = 3,
    /// When duration becomes greater than or equal to.
    kCMBufferQueueTrigger_WhenDurationBecomesGreaterThanOrEqualTo = 4,
    /// When min presentation time stamp changes.
    kCMBufferQueueTrigger_WhenMinPresentationTimeStampChanges = 5,
    /// When max presentation time stamp changes.
    kCMBufferQueueTrigger_WhenMaxPresentationTimeStampChanges = 6,
    /// When data becomes ready.
    kCMBufferQueueTrigger_WhenDataBecomesReady = 7,
    /// When end of data reached.
    kCMBufferQueueTrigger_WhenEndOfDataReached = 8,
    /// When reset.
    kCMBufferQueueTrigger_WhenReset = 9,
    /// When buffer count becomes less than.
    kCMBufferQueueTrigger_WhenBufferCountBecomesLessThan = 10,
    /// When buffer count becomes greater than.
    kCMBufferQueueTrigger_WhenBufferCountBecomesGreaterThan = 11,
    /// When duration becomes greater than or equal to and buffer count becomes greater than.
    kCMBufferQueueTrigger_WhenDurationBecomesGreaterThanOrEqualToAndBufferCountBecomesGreaterThan = 12
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// When duration becomes less than.
    kCMBufferQueueTrigger_WhenDurationBecomesLessThan = 1,
    /// When duration becomes less than or equal to.
    kCMBufferQueueTrigger_WhenDurationBecomesLessThanOrEqualTo = 2,
    /// When duration becomes greater than.
    kCMBufferQueueTrigger_WhenDurationBecomesGreaterThan = 3,
    /// When duration becomes greater than or equal to.
    kCMBufferQueueTrigger_WhenDurationBecomesGreaterThanOrEqualTo = 4,
    /// When min presentation time stamp changes.
    kCMBufferQueueTrigger_WhenMinPresentationTimeStampChanges = 5,
    /// When max presentation time stamp changes.
    kCMBufferQueueTrigger_WhenMaxPresentationTimeStampChanges = 6,
    /// When data becomes ready.
    kCMBufferQueueTrigger_WhenDataBecomesReady = 7,
    /// When end of data reached.
    kCMBufferQueueTrigger_WhenEndOfDataReached = 8,
    /// When reset.
    kCMBufferQueueTrigger_WhenReset = 9,
    /// When buffer count becomes less than.
    kCMBufferQueueTrigger_WhenBufferCountBecomesLessThan = 10,
    /// When buffer count becomes greater than.
    kCMBufferQueueTrigger_WhenBufferCountBecomesGreaterThan = 11,
    /// When duration becomes greater than or equal to and buffer count becomes greater than.
    kCMBufferQueueTrigger_WhenDurationBecomesGreaterThanOrEqualToAndBufferCountBecomesGreaterThan = 12
};
#endif
/// Has a function called when a condition with a time comes to be met.
extern OSStatus CMBufferQueueInstallTrigger(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerCallback _Nullable callback, void * _Nullable refcon, CMBufferQueueTriggerCondition condition, CMTime time, CMBufferQueueTriggerToken _Nullable * _Nullable triggerTokenOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Has a function called when a condition with a number comes to be met.
extern OSStatus CMBufferQueueInstallTriggerWithIntegerThreshold(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerCallback _Nullable callback, void * _Nullable refcon, CMBufferQueueTriggerCondition condition, CMItemCount threshold, CMBufferQueueTriggerToken _Nullable * _Nullable triggerTokenOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Has a block called when a condition with a time comes to be met.
extern OSStatus CMBufferQueueInstallTriggerHandler(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerCondition condition, CMTime time, CMBufferQueueTriggerToken _Nullable * _Nullable triggerTokenOut, CMBufferQueueTriggerHandler _Nullable handler) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
/// Has a block called when a condition with a number comes to be met.
extern OSStatus CMBufferQueueInstallTriggerHandlerWithIntegerThreshold(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerCondition condition, CMItemCount threshold, CMBufferQueueTriggerToken _Nullable * _Nullable triggerTokenOut, CMBufferQueueTriggerHandler _Nullable handler) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
/// Takes a trigger away.
extern OSStatus CMBufferQueueRemoveTrigger(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerToken _Nonnull triggerToken) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether the condition of a trigger is met.
extern Boolean CMBufferQueueTestTrigger(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerToken _Nonnull triggerToken) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Calls a function with each buffer, until it returns an error.
extern OSStatus CMBufferQueueCallForEachBuffer(CMBufferQueueRef _Nonnull queue, __attribute__((noescape)) OSStatus (*callback)(CMBufferRef _Nonnull, void * _Nullable), void * _Nullable refcon) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Tells with an error that a buffer may not enter a queue.
typedef OSStatus (*CMBufferValidationCallback)(CMBufferQueueRef _Nonnull, CMBufferRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Tells with an error that a buffer may not enter a queue.
typedef OSStatus (^CMBufferValidationHandler)(CMBufferQueueRef _Nonnull, CMBufferRef _Nonnull) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
/// Has a function look at each buffer before it enters.
extern OSStatus CMBufferQueueSetValidationCallback(CMBufferQueueRef _Nonnull queue, CMBufferValidationCallback _Nonnull callback, void * _Nullable refcon) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Has a block look at each buffer before it enters.
extern OSStatus CMBufferQueueSetValidationHandler(CMBufferQueueRef _Nonnull queue, CMBufferValidationHandler _Nonnull handler) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
