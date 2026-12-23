#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreFoundation/CoreFoundation.h>

/// The number of units in a time.
typedef int64_t CMTimeValue API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// How many units a second has.
typedef int32_t CMTimeScale API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));

/// The greatest scale.
#define kCMTimeMaxTimescale 0x7fffffffL

/// Tells apart times on different lines, such as the rounds of a loop.
typedef int64_t CMTimeEpoch API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
extern "C" {
#endif

#ifdef __OBJC__
enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) CMTimeFlags : uint32_t;
/// What is known of a time.
typedef enum CMTimeFlags CMTimeFlags;

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) CMTimeFlags : uint32_t {
    /// The time says something.
    kCMTimeFlags_Valid = 1UL << 0,
    /// The time was rounded.
    kCMTimeFlags_HasBeenRounded = 1UL << 1,
    /// The time is after all others.
    kCMTimeFlags_PositiveInfinity = 1UL << 2,
    /// The time is before all others.
    kCMTimeFlags_NegativeInfinity = 1UL << 3,
    /// The time isn't known.
    kCMTimeFlags_Indefinite = 1UL << 4,
    /// All flags of times without a value.
    kCMTimeFlags_ImpliedValueFlagsMask = kCMTimeFlags_PositiveInfinity | kCMTimeFlags_NegativeInfinity | kCMTimeFlags_Indefinite
};
#else
/// What is known of a time.
typedef uint32_t CMTimeFlags;

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// The time says something.
    kCMTimeFlags_Valid = 1UL << 0,
    /// The time was rounded.
    kCMTimeFlags_HasBeenRounded = 1UL << 1,
    /// The time is after all others.
    kCMTimeFlags_PositiveInfinity = 1UL << 2,
    /// The time is before all others.
    kCMTimeFlags_NegativeInfinity = 1UL << 3,
    /// The time isn't known.
    kCMTimeFlags_Indefinite = 1UL << 4,
    /// All flags of times without a value.
    kCMTimeFlags_ImpliedValueFlagsMask = kCMTimeFlags_PositiveInfinity | kCMTimeFlags_NegativeInfinity | kCMTimeFlags_Indefinite
};
#endif

#pragma pack(push, 4)
/// A time as a fraction of seconds.
typedef struct {
    CMTimeValue value;
    CMTimeScale timescale;
    CMTimeFlags flags;
    CMTimeEpoch epoch;
} CMTime API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#pragma pack(pop)
/// A time that says nothing.
extern const CMTime kCMTimeInvalid API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A time that isn't known.
extern const CMTime kCMTimeIndefinite API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A time after all others.
extern const CMTime kCMTimePositiveInfinity API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A time before all others.
extern const CMTime kCMTimeNegativeInfinity API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The time 0.
extern const CMTime kCMTimeZero API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a time of units and how many a second has.
extern CMTime CMTimeMake(int64_t value, int32_t timescale) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a time of an epoch.
extern CMTime CMTimeMakeWithEpoch(int64_t value, int32_t timescale, int64_t epoch) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes the time nearest to some seconds, in a scale that is made smaller if it doesn't fit.
extern CMTime CMTimeMakeWithSeconds(Float64 seconds, int32_t preferredTimescale) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A time in seconds.
extern Float64 CMTimeGetSeconds(CMTime time) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#ifdef __OBJC__
enum __attribute__((enum_extensibility(open))) CMTimeRoundingMethod : uint32_t;
/// How a time is rounded that doesn't fit its scale.
typedef enum CMTimeRoundingMethod CMTimeRoundingMethod;

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) CMTimeRoundingMethod : uint32_t {
    /// To the nearest, and a half away from 0.
    kCMTimeRoundingMethod_RoundHalfAwayFromZero = 1,
    /// Toward 0.
    kCMTimeRoundingMethod_RoundTowardZero = 2,
    /// Away from 0.
    kCMTimeRoundingMethod_RoundAwayFromZero = 3,
    /// Toward 0 to a finer scale, and away from 0 to a coarser one.
    kCMTimeRoundingMethod_QuickTime = 4,
    /// Up.
    kCMTimeRoundingMethod_RoundTowardPositiveInfinity = 5,
    /// Down.
    kCMTimeRoundingMethod_RoundTowardNegativeInfinity = 6,
    /// To the nearest, and a half away from 0.
    kCMTimeRoundingMethod_Default = kCMTimeRoundingMethod_RoundHalfAwayFromZero
};
#else
/// How a time is rounded that doesn't fit its scale.
typedef uint32_t CMTimeRoundingMethod;

enum API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0)) {
    /// To the nearest, and a half away from 0.
    kCMTimeRoundingMethod_RoundHalfAwayFromZero = 1,
    /// Toward 0.
    kCMTimeRoundingMethod_RoundTowardZero = 2,
    /// Away from 0.
    kCMTimeRoundingMethod_RoundAwayFromZero = 3,
    /// Toward 0 to a finer scale, and away from 0 to a coarser one.
    kCMTimeRoundingMethod_QuickTime = 4,
    /// Up.
    kCMTimeRoundingMethod_RoundTowardPositiveInfinity = 5,
    /// Down.
    kCMTimeRoundingMethod_RoundTowardNegativeInfinity = 6,
    /// To the nearest, and a half away from 0.
    kCMTimeRoundingMethod_Default = kCMTimeRoundingMethod_RoundHalfAwayFromZero
};
#endif
/// A time in another scale.
extern CMTime CMTimeConvertScale(CMTime time, int32_t newTimescale, CMTimeRoundingMethod method) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The sum of two times.
extern CMTime CMTimeAdd(CMTime lhs, CMTime rhs) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The difference of two times.
extern CMTime CMTimeSubtract(CMTime lhs, CMTime rhs) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A time multiplied by a whole number.
extern CMTime CMTimeMultiply(CMTime time, int32_t multiplier) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A time multiplied by any number.
extern CMTime CMTimeMultiplyByFloat64(CMTime time, Float64 multiplier) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A time multiplied by a fraction.
extern CMTime CMTimeMultiplyByRatio(CMTime time, int32_t multiplier, int32_t divisor) API_AVAILABLE(macos(10.10), ios(7.1), tvos(9.0), watchos(6.0), visionos(1.0));
/// Below 0, 0 or above 0, as the first time is before, at or after the second.
extern int32_t CMTimeCompare(CMTime time1, CMTime time2) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The earlier of two times.
extern CMTime CMTimeMinimum(CMTime time1, CMTime time2) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The later of two times.
extern CMTime CMTimeMaximum(CMTime time1, CMTime time2) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A time without its sign.
extern CMTime CMTimeAbsoluteValue(CMTime time) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A dictionary that says the same as a time.
extern CFDictionaryRef _Nullable CMTimeCopyAsDictionary(CMTime time, CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The time that a dictionary tells of, or an invalid one.
extern CMTime CMTimeMakeFromDictionary(CFDictionaryRef _Nullable dictionaryRepresentation) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the value in the dictionary of a time.
extern const CFStringRef _Nonnull kCMTimeValueKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the scale in the dictionary of a time.
extern const CFStringRef _Nonnull kCMTimeScaleKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the epoch in the dictionary of a time.
extern const CFStringRef _Nonnull kCMTimeEpochKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the flags in the dictionary of a time.
extern const CFStringRef _Nonnull kCMTimeFlagsKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A time in words.
extern CFStringRef _Nullable CMTimeCopyDescription(CFAllocatorRef _Nullable allocator, CMTime time) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Prints a time.
extern void CMTimeShow(CMTime time) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));

/// Whether a time says something, which infinite and indefinite times do too.
#define CMTIME_IS_VALID(time) ((Boolean)(((time).flags & kCMTimeFlags_Valid) != 0))
/// Whether a time says nothing.
#define CMTIME_IS_INVALID(time) (!CMTIME_IS_VALID(time))
/// Whether a time is after all others.
#define CMTIME_IS_POSITIVE_INFINITY(time) \
    ((Boolean)(((time).flags & (kCMTimeFlags_Valid | kCMTimeFlags_PositiveInfinity)) == (kCMTimeFlags_Valid | kCMTimeFlags_PositiveInfinity)))
/// Whether a time is before all others.
#define CMTIME_IS_NEGATIVE_INFINITY(time) \
    ((Boolean)(((time).flags & (kCMTimeFlags_Valid | kCMTimeFlags_NegativeInfinity)) == (kCMTimeFlags_Valid | kCMTimeFlags_NegativeInfinity)))
/// Whether a time isn't known.
#define CMTIME_IS_INDEFINITE(time) \
    ((Boolean)(((time).flags & (kCMTimeFlags_Valid | kCMTimeFlags_Indefinite)) == (kCMTimeFlags_Valid | kCMTimeFlags_Indefinite)))
/// Whether a time has a value.
#define CMTIME_IS_NUMERIC(time) \
    ((Boolean)(((time).flags & (kCMTimeFlags_Valid | kCMTimeFlags_ImpliedValueFlagsMask)) == kCMTimeFlags_Valid))
/// Whether a time with a value was rounded.
#define CMTIME_HAS_BEEN_ROUNDED(time) (CMTIME_IS_NUMERIC(time) && ((time).flags & kCMTimeFlags_HasBeenRounded) != 0)
/// Compares two times with an operator, such as `<`.
#define CMTIME_COMPARE_INLINE(time1, comparator, time2) ((Boolean)(CMTimeCompare(time1, time2) comparator 0))

#ifdef __cplusplus
}
#endif
