#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreMedia/CMTime.h>
#include <dispatch/dispatch.h>

#ifdef __cplusplus
extern "C" {
#endif

struct __attribute__((objc_bridge(id))) OpaqueCMClock;
/// Something that time goes on in, by itself.
typedef struct OpaqueCMClock *CMClockRef API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
struct __attribute__((objc_bridge(id))) OpaqueCMTimebase;
/// A time that a program controls, and that follows a clock or another timebase.
typedef struct OpaqueCMTimebase *CMTimebaseRef API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A clock or a timebase.
typedef CFTypeRef CMClockOrTimebaseRef __attribute__((objc_bridge(id))) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));

#define CMTIMEBASE_USE_SOURCE_TERMINOLOGY 1
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    /// Something that is needed was not given.
    kCMClockError_MissingRequiredParameter = -12745,
    /// An argument makes no sense.
    kCMClockError_InvalidParameter = -12746,
    /// There wasn't enough memory.
    kCMClockError_AllocationFailed = -12747,
    /// The error: unsupported operation.
    kCMClockError_UnsupportedOperation = -12756
};
#else

enum API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// Something that is needed was not given.
    kCMClockError_MissingRequiredParameter = -12745,
    /// An argument makes no sense.
    kCMClockError_InvalidParameter = -12746,
    /// There wasn't enough memory.
    kCMClockError_AllocationFailed = -12747,
    /// The error: unsupported operation.
    kCMClockError_UnsupportedOperation = -12756
};
#endif
#ifdef __OBJC__

enum API_AVAILABLE(macos(27.0), macCatalyst(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) : OSStatus {
    /// The error: preferred start time not available.
    kCMClockError_PreferredStartTimeNotAvailable = -12758
};
#else

enum API_AVAILABLE(macos(27.0), macCatalyst(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0)) {
    /// The error: preferred start time not available.
    kCMClockError_PreferredStartTimeNotAvailable = -12758
};
#endif
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    /// Something that is needed was not given.
    kCMTimebaseError_MissingRequiredParameter = -12748,
    /// An argument makes no sense.
    kCMTimebaseError_InvalidParameter = -12749,
    /// There wasn't enough memory.
    kCMTimebaseError_AllocationFailed = -12750,
    /// The error: timer interval too short.
    kCMTimebaseError_TimerIntervalTooShort = -12751,
    /// The error: read only.
    kCMTimebaseError_ReadOnly = -12757
};
#else

enum API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// Something that is needed was not given.
    kCMTimebaseError_MissingRequiredParameter = -12748,
    /// An argument makes no sense.
    kCMTimebaseError_InvalidParameter = -12749,
    /// There wasn't enough memory.
    kCMTimebaseError_AllocationFailed = -12750,
    /// The error: timer interval too short.
    kCMTimebaseError_TimerIntervalTooShort = -12751,
    /// The error: read only.
    kCMTimebaseError_ReadOnly = -12757
};
#endif
#ifdef __OBJC__

enum API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0)) : OSStatus {
    /// Something that is needed was not given.
    kCMSyncError_MissingRequiredParameter = -12752,
    /// An argument makes no sense.
    kCMSyncError_InvalidParameter = -12753,
    /// There wasn't enough memory.
    kCMSyncError_AllocationFailed = -12754,
    /// The error: rate must be non zero.
    kCMSyncError_RateMustBeNonZero = -12755
};
#else

enum API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// Something that is needed was not given.
    kCMSyncError_MissingRequiredParameter = -12752,
    /// An argument makes no sense.
    kCMSyncError_InvalidParameter = -12753,
    /// There wasn't enough memory.
    kCMSyncError_AllocationFailed = -12754,
    /// The error: rate must be non zero.
    kCMSyncError_RateMustBeNonZero = -12755
};
#endif
/// The Core Foundation type of clocks.
extern CFTypeID CMClockGetTypeID(void) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The clock of the computer.
extern CMClockRef _Nonnull CMClockGetHostTimeClock(void) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The units of `mach_absolute_time` for a time of the computer's clock.
extern uint64_t CMClockConvertHostTimeToSystemUnits(CMTime hostTime) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The time of the computer's clock for units of `mach_absolute_time`.
extern CMTime CMClockMakeHostTimeFromSystemUnits(uint64_t hostTime) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// What time it is.
extern CMTime CMClockGetTime(CMClockRef _Nonnull clock) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The time of a clock and that of the clock it is measured by, at one moment.
extern OSStatus CMClockGetAnchorTime(CMClockRef _Nonnull clock, CMTime * _Nonnull clockTimeOut, CMTime * _Nonnull referenceClockTimeOut) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether two clocks can come to differ.
extern Boolean CMClockMightDrift(CMClockRef _Nonnull clock, CMClockRef _Nonnull otherClock) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether a clock has times at which it would like something to start.
extern Boolean CMClockImplementsGetPreferredStartTimePattern(CMClockRef _Nonnull clock) __attribute__((swift_private)) API_AVAILABLE(macos(27.0), macCatalyst(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
/// The times at which a clock would like something to start.
extern OSStatus CMClockGetPreferredStartTimePattern(CMClockRef _Nonnull clock, CMTime * _Nullable outClockStartTime, CMTime * _Nullable outHostClockStartTime, CMTime * _Nullable outDeltaBetweenPreferredStartTimes) __attribute__((swift_private)) API_AVAILABLE(macos(27.0), macCatalyst(27.0), ios(27.0), tvos(27.0), watchos(27.0), visionos(27.0));
/// Has a clock hold on to nothing. The computer's clock isn't changed.
extern void CMClockInvalidate(CMClockRef _Nonnull clock) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The Core Foundation type of timebases.
extern CFTypeID CMTimebaseGetTypeID(void) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a timebase that follows a clock. It stands at 0.
extern OSStatus CMTimebaseCreateWithSourceClock(CFAllocatorRef _Nullable allocator, CMClockRef _Nonnull sourceClock, __attribute__((cf_returns_retained)) CMTimebaseRef _Nullable * _Nonnull timebaseOut) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a timebase that follows another. It stands at 0.
extern OSStatus CMTimebaseCreateWithSourceTimebase(CFAllocatorRef _Nullable allocator, CMTimebaseRef _Nonnull sourceTimebase, __attribute__((cf_returns_retained)) CMTimebaseRef _Nullable * _Nonnull timebaseOut) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The timebase that a timebase follows, if it isn't a clock.
extern CMTimebaseRef _Nullable CMTimebaseCopySourceTimebase(CMTimebaseRef _Nonnull timebase) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The clock that a timebase follows, if it isn't a timebase.
extern CMClockRef _Nullable CMTimebaseCopySourceClock(CMTimebaseRef _Nonnull timebase) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// What a timebase follows.
extern CMClockOrTimebaseRef _Nonnull CMTimebaseCopySource(CMTimebaseRef _Nonnull timebase) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The clock that a timebase follows in the end.
extern CMClockRef _Nonnull CMTimebaseCopyUltimateSourceClock(CMTimebaseRef _Nonnull timebase) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The timebase that a timebase follows, which the caller doesn't release.
extern CMTimebaseRef _Nullable CMTimebaseGetMasterTimebase(CMTimebaseRef _Nonnull timebase) API_DEPRECATED("No longer supported.", macos(10.8, 10.11), ios(6.0, 9.0), tvos(9.0, 9.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// The clock that a timebase follows, which the caller doesn't release.
extern CMClockRef _Nullable CMTimebaseGetMasterClock(CMTimebaseRef _Nonnull timebase) API_DEPRECATED("No longer supported.", macos(10.8, 10.11), ios(6.0, 9.0), tvos(9.0, 9.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// What a timebase follows, which the caller doesn't release.
extern CMClockOrTimebaseRef _Nullable CMTimebaseGetMaster(CMTimebaseRef _Nonnull timebase) API_DEPRECATED("No longer supported.", macos(10.8, 10.11), ios(6.0, 9.0), tvos(9.0, 9.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// The clock that a timebase follows in the end, which the caller doesn't release.
extern CMClockRef _Nullable CMTimebaseGetUltimateMasterClock(CMTimebaseRef _Nonnull timebase) API_DEPRECATED("No longer supported.", macos(10.8, 10.11), ios(6.0, 9.0), tvos(9.0, 9.0), visionos(1.0, 1.0)) API_UNAVAILABLE(watchos);
/// Has a timebase follow a clock from now on.
extern OSStatus CMTimebaseSetSourceClock(CMTimebaseRef _Nonnull timebase, CMClockRef _Nonnull newSourceClock) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Has a timebase follow another from now on.
extern OSStatus CMTimebaseSetSourceTimebase(CMTimebaseRef _Nonnull timebase, CMTimebaseRef _Nonnull newSourceTimebase) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// What time it is.
extern CMTime CMTimebaseGetTime(CMTimebaseRef _Nonnull timebase) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// What time it is, in a scale.
extern CMTime CMTimebaseGetTimeWithTimeScale(CMTimebaseRef _Nonnull timebase, CMTimeScale timescale, CMTimeRoundingMethod method) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Moves a timebase to another time.
extern OSStatus CMTimebaseSetTime(CMTimebaseRef _Nonnull timebase, CMTime time) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Sets the time that goes with one of the source.
extern OSStatus CMTimebaseSetAnchorTime(CMTimebaseRef _Nonnull timebase, CMTime timebaseTime, CMTime immediateSourceTime) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How fast a timebase goes against its source.
extern Float64 CMTimebaseGetRate(CMTimebaseRef _Nonnull timebase) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The time and the rate at one moment.
extern OSStatus CMTimebaseGetTimeAndRate(CMTimebaseRef _Nonnull timebase, CMTime * _Nullable timeOut, Float64 * _Nullable rateOut) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Sets how fast a timebase goes. At 0 it stands still.
extern OSStatus CMTimebaseSetRate(CMTimebaseRef _Nonnull timebase, Float64 rate) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Sets the rate, and the time that goes with one of the source.
extern OSStatus CMTimebaseSetRateAndAnchorTime(CMTimebaseRef _Nonnull timebase, Float64 rate, CMTime timebaseTime, CMTime immediateSourceTime) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How fast a timebase goes against the clock at the end.
extern Float64 CMTimebaseGetEffectiveRate(CMTimebaseRef _Nonnull timebase) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Has a timebase set a timer, which the program puts on a run loop.
extern OSStatus CMTimebaseAddTimer(CMTimebaseRef _Nonnull timebase, CFRunLoopTimerRef _Nonnull timer, CFRunLoopRef _Nonnull runloop) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Has a timebase leave a timer alone.
extern OSStatus CMTimebaseRemoveTimer(CMTimebaseRef _Nonnull timebase, CFRunLoopTimerRef _Nonnull timer) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Sets the time at which a timer goes off next.
extern OSStatus CMTimebaseSetTimerNextFireTime(CMTimebaseRef _Nonnull timebase, CFRunLoopTimerRef _Nonnull timer, CMTime fireTime, uint32_t flags) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Has a timer go off now.
extern OSStatus CMTimebaseSetTimerToFireImmediately(CMTimebaseRef _Nonnull timebase, CFRunLoopTimerRef _Nonnull timer) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Has a timebase set a timer on a queue.
extern OSStatus CMTimebaseAddTimerDispatchSource(CMTimebaseRef _Nonnull timebase, dispatch_source_t _Nonnull timerSource) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Has a timebase leave a timer on a queue alone.
extern OSStatus CMTimebaseRemoveTimerDispatchSource(CMTimebaseRef _Nonnull timebase, dispatch_source_t _Nonnull timerSource) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Sets the time at which a timer on a queue goes off next.
extern OSStatus CMTimebaseSetTimerDispatchSourceNextFireTime(CMTimebaseRef _Nonnull timebase, dispatch_source_t _Nonnull timerSource, CMTime fireTime, uint32_t flags) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Has a timer on a queue go off now.
extern OSStatus CMTimebaseSetTimerDispatchSourceToFireImmediately(CMTimebaseRef _Nonnull timebase, dispatch_source_t _Nonnull timerSource) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How fast a clock or timebase goes against another.
extern Float64 CMSyncGetRelativeRate(CMClockOrTimebaseRef _Nonnull ofClockOrTimebase, CMClockOrTimebaseRef _Nonnull relativeToClockOrTimebase) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How fast a clock or timebase goes against another, and a moment in the time of both.
extern OSStatus CMSyncGetRelativeRateAndAnchorTime(CMClockOrTimebaseRef _Nonnull ofClockOrTimebase, CMClockOrTimebaseRef _Nonnull relativeToClockOrTimebase, Float64 * _Nullable outRelativeRate, CMTime * _Nullable outOfClockOrTimebaseAnchorTime, CMTime * _Nullable outRelativeToClockOrTimebaseAnchorTime) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The time of one clock or timebase when it is some time on another.
extern CMTime CMSyncConvertTime(CMTime time, CMClockOrTimebaseRef _Nonnull fromClockOrTimebase, CMClockOrTimebaseRef _Nonnull toClockOrTimebase) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether two clocks or timebases can come to differ.
extern Boolean CMSyncMightDrift(CMClockOrTimebaseRef _Nonnull clockOrTimebase1, CMClockOrTimebaseRef _Nonnull clockOrTimebase2) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// What time it is on a clock or timebase.
extern CMTime CMSyncGetTime(CMClockOrTimebaseRef _Nonnull clockOrTimebase) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Waits until all have been told of the changes so far.
extern OSStatus CMTimebaseNotificationBarrier(CMTimebaseRef _Nonnull timebase) API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Posted by a timebase that goes faster or slower against its clock.
extern const CFStringRef _Nonnull kCMTimebaseNotification_EffectiveRateChanged API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Posted by a timebase that was moved.
extern const CFStringRef _Nonnull kCMTimebaseNotification_TimeJumped API_AVAILABLE(macos(10.8), ios(6.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The time of the timebase after a change, as a dictionary.
extern const CFStringRef _Nonnull kCMTimebaseNotificationKey_EventTime API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(6.0), visionos(1.0));

/// A length of time in seconds, 256 years, for a timer that is to repeat but whose next time the timebase sets.
#define kCMTimebaseVeryLongCFTimeInterval ((CFTimeInterval)(256.0 * 365.0 * 24.0 * 60.0 * 60.0))
/// A date far off, for a timer that isn't to go off before the timebase says when.
#define kCMTimebaseFarFutureCFAbsoluteTime ((CFAbsoluteTime)kCMTimebaseVeryLongCFTimeInterval)

// What the source of a timebase was called before.

/// Makes a timebase that follows a clock.
static inline OSStatus CMTimebaseCreateWithMasterClock(CFAllocatorRef _Nullable allocator, CMClockRef _Nonnull masterClock, __attribute__((cf_returns_retained)) CMTimebaseRef _Nullable * _Nonnull timebaseOut) API_DEPRECATED_WITH_REPLACEMENT("CMTimebaseCreateWithSourceClock", macos(10.8, 10.10), ios(6.0, 8.0), tvos(9.0, 9.0), watchos(6.0, 6.0), visionos(1.0, 1.0)) { return CMTimebaseCreateWithSourceClock(allocator, masterClock, timebaseOut); }
/// Makes a timebase follow another clock.
static inline OSStatus CMTimebaseSetMasterClock(CMTimebaseRef _Nonnull timebase, CMClockRef _Nonnull newMasterClock) API_DEPRECATED_WITH_REPLACEMENT("CMTimebaseSetSourceClock", macos(10.8, 10.10), ios(6.0, 8.0), tvos(9.0, 9.0), watchos(6.0, 6.0), visionos(1.0, 1.0)) { return CMTimebaseSetSourceClock(timebase, newMasterClock); }
/// The clock that a timebase follows, or NULL if it follows none.
static inline CMClockRef _Nullable CMTimebaseCopyMasterClock(CMTimebaseRef _Nonnull timebase) API_DEPRECATED_WITH_REPLACEMENT("CMTimebaseCopySourceClock", macos(10.11, 10.11), ios(9.0, 9.0), tvos(9.0, 9.0), watchos(6.0, 6.0), visionos(1.0, 1.0)) { return CMTimebaseCopySourceClock(timebase); }
/// Makes a timebase that follows a timebase.
static inline OSStatus CMTimebaseCreateWithMasterTimebase(CFAllocatorRef _Nullable allocator, CMTimebaseRef _Nonnull masterTimebase, __attribute__((cf_returns_retained)) CMTimebaseRef _Nullable * _Nonnull timebaseOut) API_DEPRECATED_WITH_REPLACEMENT("CMTimebaseCreateWithSourceTimebase", macos(10.8, 10.10), ios(6.0, 8.0), tvos(9.0, 9.0), watchos(6.0, 6.0), visionos(1.0, 1.0)) { return CMTimebaseCreateWithSourceTimebase(allocator, masterTimebase, timebaseOut); }
/// Makes a timebase follow another timebase.
static inline OSStatus CMTimebaseSetMasterTimebase(CMTimebaseRef _Nonnull timebase, CMTimebaseRef _Nonnull newMasterTimebase) API_DEPRECATED_WITH_REPLACEMENT("CMTimebaseSetSourceTimebase", macos(10.8, 10.10), ios(6.0, 8.0), tvos(9.0, 9.0), watchos(6.0, 6.0), visionos(1.0, 1.0)) { return CMTimebaseSetSourceTimebase(timebase, newMasterTimebase); }
/// The timebase that a timebase follows, or NULL if it follows none.
static inline CMTimebaseRef _Nullable CMTimebaseCopyMasterTimebase(CMTimebaseRef _Nonnull timebase) API_DEPRECATED_WITH_REPLACEMENT("CMTimebaseCopySourceTimebase", macos(10.11, 10.11), ios(9.0, 9.0), tvos(9.0, 9.0), watchos(6.0, 6.0), visionos(1.0, 1.0)) { return CMTimebaseCopySourceTimebase(timebase); }
/// The clock or timebase that a timebase follows.
static inline CMClockOrTimebaseRef _Nonnull CMTimebaseCopyMaster(CMTimebaseRef _Nonnull timebase) API_DEPRECATED_WITH_REPLACEMENT("CMTimebaseCopySource", macos(10.11, 10.11), ios(9.0, 9.0), tvos(9.0, 9.0), watchos(6.0, 6.0), visionos(1.0, 1.0)) { return CMTimebaseCopySource(timebase); }
/// The clock at the end of the timebases that a timebase follows.
static inline CMClockRef _Nonnull CMTimebaseCopyUltimateMasterClock(CMTimebaseRef _Nonnull timebase) API_DEPRECATED_WITH_REPLACEMENT("CMTimebaseCopyUltimateSourceClock", macos(10.11, 10.11), ios(9.0, 9.0), tvos(9.0, 9.0), watchos(6.0, 6.0), visionos(1.0, 1.0)) { return CMTimebaseCopyUltimateSourceClock(timebase); }

#ifdef __cplusplus
}
#endif
