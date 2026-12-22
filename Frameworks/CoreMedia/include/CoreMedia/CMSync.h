#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreMedia/CMTime.h>
#include <dispatch/dispatch.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) OpaqueCMClock;
typedef struct OpaqueCMClock *CMClockRef API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
struct __attribute__((objc_bridge(id))) OpaqueCMTimebase;
typedef struct OpaqueCMTimebase *CMTimebaseRef API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
typedef CFTypeRef CMClockOrTimebaseRef __attribute__((objc_bridge(id))) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));

#define CMTIMEBASE_USE_SOURCE_TERMINOLOGY 1
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    kCMClockError_MissingRequiredParameter = -12745,
    kCMClockError_InvalidParameter = -12746,
    kCMClockError_AllocationFailed = -12747,
    kCMClockError_UnsupportedOperation = -12756
};
#else

enum API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMClockError_MissingRequiredParameter = -12745,
    kCMClockError_InvalidParameter = -12746,
    kCMClockError_AllocationFailed = -12747,
    kCMClockError_UnsupportedOperation = -12756
};
#endif
#ifdef __OBJC__

enum API_AVAILABLE(macos(27.0), macCatalyst(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) : OSStatus {
    kCMClockError_PreferredStartTimeNotAvailable = -12758
};
#else

enum API_AVAILABLE(macos(27.0), macCatalyst(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) {
    kCMClockError_PreferredStartTimeNotAvailable = -12758
};
#endif
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    kCMTimebaseError_MissingRequiredParameter = -12748,
    kCMTimebaseError_InvalidParameter = -12749,
    kCMTimebaseError_AllocationFailed = -12750,
    kCMTimebaseError_TimerIntervalTooShort = -12751,
    kCMTimebaseError_ReadOnly = -12757
};
#else

enum API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMTimebaseError_MissingRequiredParameter = -12748,
    kCMTimebaseError_InvalidParameter = -12749,
    kCMTimebaseError_AllocationFailed = -12750,
    kCMTimebaseError_TimerIntervalTooShort = -12751,
    kCMTimebaseError_ReadOnly = -12757
};
#endif
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    kCMSyncError_MissingRequiredParameter = -12752,
    kCMSyncError_InvalidParameter = -12753,
    kCMSyncError_AllocationFailed = -12754,
    kCMSyncError_RateMustBeNonZero = -12755
};
#else

enum API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    kCMSyncError_MissingRequiredParameter = -12752,
    kCMSyncError_InvalidParameter = -12753,
    kCMSyncError_AllocationFailed = -12754,
    kCMSyncError_RateMustBeNonZero = -12755
};
#endif
extern CFTypeID CMClockGetTypeID(void) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMClockRef _Nonnull CMClockGetHostTimeClock(void) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern uint64_t CMClockConvertHostTimeToSystemUnits(CMTime hostTime) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMClockMakeHostTimeFromSystemUnits(uint64_t hostTime) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMClockGetTime(CMClockRef _Nonnull clock) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMClockGetAnchorTime(CMClockRef _Nonnull clock, CMTime * _Nonnull clockTimeOut, CMTime * _Nonnull referenceClockTimeOut) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMClockMightDrift(CMClockRef _Nonnull clock, CMClockRef _Nonnull otherClock) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMClockImplementsGetPreferredStartTimePattern(CMClockRef _Nonnull clock) __attribute__((swift_private)) API_AVAILABLE(macos(27.0), macCatalyst(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
extern OSStatus CMClockGetPreferredStartTimePattern(CMClockRef _Nonnull clock, CMTime * _Nullable outClockStartTime, CMTime * _Nullable outHostClockStartTime, CMTime * _Nullable outDeltaBetweenPreferredStartTimes) __attribute__((swift_private)) API_AVAILABLE(macos(27.0), macCatalyst(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
extern void CMClockInvalidate(CMClockRef _Nonnull clock) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFTypeID CMTimebaseGetTypeID(void) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseCreateWithSourceClock(CFAllocatorRef _Nullable allocator, CMClockRef _Nonnull sourceClock, __attribute__((cf_returns_retained)) CMTimebaseRef _Nullable * _Nonnull timebaseOut) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseCreateWithSourceTimebase(CFAllocatorRef _Nullable allocator, CMTimebaseRef _Nonnull sourceTimebase, __attribute__((cf_returns_retained)) CMTimebaseRef _Nullable * _Nonnull timebaseOut) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTimebaseRef _Nullable CMTimebaseCopySourceTimebase(CMTimebaseRef _Nonnull timebase) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMClockRef _Nullable CMTimebaseCopySourceClock(CMTimebaseRef _Nonnull timebase) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMClockOrTimebaseRef _Nonnull CMTimebaseCopySource(CMTimebaseRef _Nonnull timebase) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMClockRef _Nonnull CMTimebaseCopyUltimateSourceClock(CMTimebaseRef _Nonnull timebase) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTimebaseRef _Nullable CMTimebaseGetMasterTimebase(CMTimebaseRef _Nonnull timebase) API_DEPRECATED("No longer supported.", macos(10.8, 10.11), ios(6.0, 9.0), tvos(9.0, 9.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
extern CMClockRef _Nullable CMTimebaseGetMasterClock(CMTimebaseRef _Nonnull timebase) API_DEPRECATED("No longer supported.", macos(10.8, 10.11), ios(6.0, 9.0), tvos(9.0, 9.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
extern CMClockOrTimebaseRef _Nullable CMTimebaseGetMaster(CMTimebaseRef _Nonnull timebase) API_DEPRECATED("No longer supported.", macos(10.8, 10.11), ios(6.0, 9.0), tvos(9.0, 9.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
extern CMClockRef _Nullable CMTimebaseGetUltimateMasterClock(CMTimebaseRef _Nonnull timebase) API_DEPRECATED("No longer supported.", macos(10.8, 10.11), ios(6.0, 9.0), tvos(9.0, 9.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
extern OSStatus CMTimebaseSetSourceClock(CMTimebaseRef _Nonnull timebase, CMClockRef _Nonnull newSourceClock) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseSetSourceTimebase(CMTimebaseRef _Nonnull timebase, CMTimebaseRef _Nonnull newSourceTimebase) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMTimebaseGetTime(CMTimebaseRef _Nonnull timebase) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMTimebaseGetTimeWithTimeScale(CMTimebaseRef _Nonnull timebase, CMTimeScale timescale, CMTimeRoundingMethod method) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseSetTime(CMTimebaseRef _Nonnull timebase, CMTime time) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseSetAnchorTime(CMTimebaseRef _Nonnull timebase, CMTime timebaseTime, CMTime immediateSourceTime) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Float64 CMTimebaseGetRate(CMTimebaseRef _Nonnull timebase) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseGetTimeAndRate(CMTimebaseRef _Nonnull timebase, CMTime * _Nullable timeOut, Float64 * _Nullable rateOut) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseSetRate(CMTimebaseRef _Nonnull timebase, Float64 rate) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseSetRateAndAnchorTime(CMTimebaseRef _Nonnull timebase, Float64 rate, CMTime timebaseTime, CMTime immediateSourceTime) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Float64 CMTimebaseGetEffectiveRate(CMTimebaseRef _Nonnull timebase) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseAddTimer(CMTimebaseRef _Nonnull timebase, CFRunLoopTimerRef _Nonnull timer, CFRunLoopRef _Nonnull runloop) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseRemoveTimer(CMTimebaseRef _Nonnull timebase, CFRunLoopTimerRef _Nonnull timer) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseSetTimerNextFireTime(CMTimebaseRef _Nonnull timebase, CFRunLoopTimerRef _Nonnull timer, CMTime fireTime, uint32_t flags) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseSetTimerToFireImmediately(CMTimebaseRef _Nonnull timebase, CFRunLoopTimerRef _Nonnull timer) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseAddTimerDispatchSource(CMTimebaseRef _Nonnull timebase, dispatch_source_t _Nonnull timerSource) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseRemoveTimerDispatchSource(CMTimebaseRef _Nonnull timebase, dispatch_source_t _Nonnull timerSource) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseSetTimerDispatchSourceNextFireTime(CMTimebaseRef _Nonnull timebase, dispatch_source_t _Nonnull timerSource, CMTime fireTime, uint32_t flags) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseSetTimerDispatchSourceToFireImmediately(CMTimebaseRef _Nonnull timebase, dispatch_source_t _Nonnull timerSource) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Float64 CMSyncGetRelativeRate(CMClockOrTimebaseRef _Nonnull ofClockOrTimebase, CMClockOrTimebaseRef _Nonnull relativeToClockOrTimebase) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMSyncGetRelativeRateAndAnchorTime(CMClockOrTimebaseRef _Nonnull ofClockOrTimebase, CMClockOrTimebaseRef _Nonnull relativeToClockOrTimebase, Float64 * _Nullable outRelativeRate, CMTime * _Nullable outOfClockOrTimebaseAnchorTime, CMTime * _Nullable outRelativeToClockOrTimebaseAnchorTime) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMSyncConvertTime(CMTime time, CMClockOrTimebaseRef _Nonnull fromClockOrTimebase, CMClockOrTimebaseRef _Nonnull toClockOrTimebase) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMSyncMightDrift(CMClockOrTimebaseRef _Nonnull clockOrTimebase1, CMClockOrTimebaseRef _Nonnull clockOrTimebase2) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMSyncGetTime(CMClockOrTimebaseRef _Nonnull clockOrTimebase) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern OSStatus CMTimebaseNotificationBarrier(CMTimebaseRef _Nonnull timebase) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTimebaseNotification_EffectiveRateChanged API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTimebaseNotification_TimeJumped API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTimebaseNotificationKey_EventTime API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
