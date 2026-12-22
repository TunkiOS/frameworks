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
    kCMBufferQueueError_AllocationFailed = -12760,
    kCMBufferQueueError_RequiredParameterMissing = -12761,
    kCMBufferQueueError_InvalidCMBufferCallbacksStruct = -12762,
    kCMBufferQueueError_EnqueueAfterEndOfData = -12763,
    kCMBufferQueueError_QueueIsFull = -12764,
    kCMBufferQueueError_BadTriggerDuration = -12765,
    kCMBufferQueueError_CannotModifyQueueFromTriggerCallback = -12766,
    kCMBufferQueueError_InvalidTriggerCondition = -12767,
    kCMBufferQueueError_InvalidTriggerToken = -12768,
    kCMBufferQueueError_InvalidBuffer = -12769
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMBufferQueueError_AllocationFailed = -12760,
    kCMBufferQueueError_RequiredParameterMissing = -12761,
    kCMBufferQueueError_InvalidCMBufferCallbacksStruct = -12762,
    kCMBufferQueueError_EnqueueAfterEndOfData = -12763,
    kCMBufferQueueError_QueueIsFull = -12764,
    kCMBufferQueueError_BadTriggerDuration = -12765,
    kCMBufferQueueError_CannotModifyQueueFromTriggerCallback = -12766,
    kCMBufferQueueError_InvalidTriggerCondition = -12767,
    kCMBufferQueueError_InvalidTriggerToken = -12768,
    kCMBufferQueueError_InvalidBuffer = -12769
};
#endif
struct __attribute__((objc_bridge(id))) opaqueCMBufferQueue;
typedef struct opaqueCMBufferQueue *CMBufferQueueRef API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef CFTypeRef CMBufferRef __attribute__((objc_bridge(id))) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef CMTime (*CMBufferGetTimeCallback)(CMBufferRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef CMTime (^CMBufferGetTimeHandler)(CMBufferRef _Nonnull) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
typedef Boolean (*CMBufferGetBooleanCallback)(CMBufferRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef Boolean (^CMBufferGetBooleanHandler)(CMBufferRef _Nonnull) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
typedef CFComparisonResult (*CMBufferCompareCallback)(CMBufferRef _Nonnull, CMBufferRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef CFComparisonResult (^CMBufferCompareHandler)(CMBufferRef _Nonnull, CMBufferRef _Nonnull) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
typedef size_t (*CMBufferGetSizeCallback)(CMBufferRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.10), ios(7.1), tvos(9.0), watchos(6.0), visionos(1.0));
typedef size_t (^CMBufferGetSizeHandler)(CMBufferRef _Nonnull) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));

#pragma pack(push, 4)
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
extern const CMBufferCallbacks * _Nonnull CMBufferQueueGetCallbacksForUnsortedSampleBuffers(void) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CMBufferCallbacks * _Nonnull CMBufferQueueGetCallbacksForSampleBuffersSortedByOutputPTS(void) API_AVAILABLE(macos(10.7), ios(4.3), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBufferQueueCreate(CFAllocatorRef _Nullable allocator, CMItemCount capacity, const CMBufferCallbacks * _Nonnull callbacks, __attribute__((cf_returns_retained)) CMBufferQueueRef _Nullable * _Nonnull queueOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBufferQueueCreateWithHandlers(CFAllocatorRef _Nullable allocator, CMItemCount capacity, const CMBufferHandlers * _Nonnull handlers, __attribute__((cf_returns_retained)) CMBufferQueueRef _Nullable * _Nonnull queueOut) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
extern CFTypeID CMBufferQueueGetTypeID(void) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBufferQueueEnqueue(CMBufferQueueRef _Nonnull queue, CMBufferRef _Nonnull buf) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
__attribute__((cf_returns_retained)) extern CMBufferRef _Nullable CMBufferQueueDequeueAndRetain(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
__attribute__((cf_returns_retained)) extern CMBufferRef _Nullable CMBufferQueueDequeueIfDataReadyAndRetain(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMBufferRef _Nullable CMBufferQueueGetHead(CMBufferQueueRef _Nonnull queue) API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(6.0, 11.0), visionos(1.0, 2.0));
__attribute__((cf_returns_retained)) extern CMBufferRef _Nullable CMBufferQueueCopyHead(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern Boolean CMBufferQueueIsEmpty(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBufferQueueMarkEndOfData(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMBufferQueueContainsEndOfData(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMBufferQueueIsAtEndOfData(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBufferQueueReset(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBufferQueueResetWithCallback(CMBufferQueueRef _Nonnull queue, __attribute__((noescape)) void (*callback)(CMBufferRef _Nonnull, void * _Nullable), void * _Nullable refcon) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMItemCount CMBufferQueueGetBufferCount(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMBufferQueueGetDuration(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMBufferQueueGetMinDecodeTimeStamp(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMBufferQueueGetFirstDecodeTimeStamp(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMBufferQueueGetMinPresentationTimeStamp(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMBufferQueueGetFirstPresentationTimeStamp(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMBufferQueueGetMaxPresentationTimeStamp(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMBufferQueueGetEndPresentationTimeStamp(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern size_t CMBufferQueueGetTotalSize(CMBufferQueueRef _Nonnull queue) API_AVAILABLE(macos(10.10), ios(7.1), tvos(9.0), watchos(6.0), visionos(1.0));
struct opaqueCMBufferQueueTriggerToken;
typedef struct opaqueCMBufferQueueTriggerToken *CMBufferQueueTriggerToken API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef void (*CMBufferQueueTriggerCallback)(void * _Nullable, CMBufferQueueTriggerToken _Nonnull) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef void (^CMBufferQueueTriggerHandler)(CMBufferQueueTriggerToken _Nonnull) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
typedef int32_t CMBufferQueueTriggerCondition API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) : CMBufferQueueTriggerCondition {
    kCMBufferQueueTrigger_WhenDurationBecomesLessThan = 1,
    kCMBufferQueueTrigger_WhenDurationBecomesLessThanOrEqualTo = 2,
    kCMBufferQueueTrigger_WhenDurationBecomesGreaterThan = 3,
    kCMBufferQueueTrigger_WhenDurationBecomesGreaterThanOrEqualTo = 4,
    kCMBufferQueueTrigger_WhenMinPresentationTimeStampChanges = 5,
    kCMBufferQueueTrigger_WhenMaxPresentationTimeStampChanges = 6,
    kCMBufferQueueTrigger_WhenDataBecomesReady = 7,
    kCMBufferQueueTrigger_WhenEndOfDataReached = 8,
    kCMBufferQueueTrigger_WhenReset = 9,
    kCMBufferQueueTrigger_WhenBufferCountBecomesLessThan = 10,
    kCMBufferQueueTrigger_WhenBufferCountBecomesGreaterThan = 11,
    kCMBufferQueueTrigger_WhenDurationBecomesGreaterThanOrEqualToAndBufferCountBecomesGreaterThan = 12
};
#else

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMBufferQueueTrigger_WhenDurationBecomesLessThan = 1,
    kCMBufferQueueTrigger_WhenDurationBecomesLessThanOrEqualTo = 2,
    kCMBufferQueueTrigger_WhenDurationBecomesGreaterThan = 3,
    kCMBufferQueueTrigger_WhenDurationBecomesGreaterThanOrEqualTo = 4,
    kCMBufferQueueTrigger_WhenMinPresentationTimeStampChanges = 5,
    kCMBufferQueueTrigger_WhenMaxPresentationTimeStampChanges = 6,
    kCMBufferQueueTrigger_WhenDataBecomesReady = 7,
    kCMBufferQueueTrigger_WhenEndOfDataReached = 8,
    kCMBufferQueueTrigger_WhenReset = 9,
    kCMBufferQueueTrigger_WhenBufferCountBecomesLessThan = 10,
    kCMBufferQueueTrigger_WhenBufferCountBecomesGreaterThan = 11,
    kCMBufferQueueTrigger_WhenDurationBecomesGreaterThanOrEqualToAndBufferCountBecomesGreaterThan = 12
};
#endif
extern OSStatus CMBufferQueueInstallTrigger(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerCallback _Nullable callback, void * _Nullable refcon, CMBufferQueueTriggerCondition condition, CMTime time, CMBufferQueueTriggerToken _Nullable * _Nullable triggerTokenOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBufferQueueInstallTriggerWithIntegerThreshold(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerCallback _Nullable callback, void * _Nullable refcon, CMBufferQueueTriggerCondition condition, CMItemCount threshold, CMBufferQueueTriggerToken _Nullable * _Nullable triggerTokenOut) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBufferQueueInstallTriggerHandler(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerCondition condition, CMTime time, CMBufferQueueTriggerToken _Nullable * _Nullable triggerTokenOut, CMBufferQueueTriggerHandler _Nullable handler) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
extern OSStatus CMBufferQueueInstallTriggerHandlerWithIntegerThreshold(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerCondition condition, CMItemCount threshold, CMBufferQueueTriggerToken _Nullable * _Nullable triggerTokenOut, CMBufferQueueTriggerHandler _Nullable handler) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
extern OSStatus CMBufferQueueRemoveTrigger(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerToken _Nonnull triggerToken) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMBufferQueueTestTrigger(CMBufferQueueRef _Nonnull queue, CMBufferQueueTriggerToken _Nonnull triggerToken) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBufferQueueCallForEachBuffer(CMBufferQueueRef _Nonnull queue, __attribute__((noescape)) OSStatus (*callback)(CMBufferRef _Nonnull, void * _Nullable), void * _Nullable refcon) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef OSStatus (*CMBufferValidationCallback)(CMBufferQueueRef _Nonnull, CMBufferRef _Nonnull, void * _Nullable) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef OSStatus (^CMBufferValidationHandler)(CMBufferQueueRef _Nonnull, CMBufferRef _Nonnull) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));
extern OSStatus CMBufferQueueSetValidationCallback(CMBufferQueueRef _Nonnull queue, CMBufferValidationCallback _Nonnull callback, void * _Nullable refcon) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMBufferQueueSetValidationHandler(CMBufferQueueRef _Nonnull queue, CMBufferValidationHandler _Nonnull handler) API_AVAILABLE(macos(10.14.4), ios(12.2), tvos(12.2), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
