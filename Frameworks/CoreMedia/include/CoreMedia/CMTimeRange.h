#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreMedia/CMTime.h>
#include <CoreFoundation/CoreFoundation.h>

#pragma pack(push, 4)
/// A stretch of time.
typedef struct {
    CMTime start;
    CMTime duration;
} CMTimeRange API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#pragma pack(pop)

#ifdef __cplusplus
extern "C" {
#endif

/// A range of no length at 0.
extern const CMTimeRange kCMTimeRangeZero API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A range that says nothing.
extern const CMTimeRange kCMTimeRangeInvalid API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a range of a start and a duration.
extern CMTimeRange CMTimeRangeMake(CMTime start, CMTime duration) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The least range with both of two in it.
extern CMTimeRange CMTimeRangeGetUnion(CMTimeRange range, CMTimeRange otherRange) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The part that is in both of two ranges.
extern CMTimeRange CMTimeRangeGetIntersection(CMTimeRange range, CMTimeRange otherRange) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether two ranges are the same.
extern Boolean CMTimeRangeEqual(CMTimeRange range1, CMTimeRange range2) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether a time is in a range, whose end is not.
extern Boolean CMTimeRangeContainsTime(CMTimeRange range, CMTime time) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Whether all of a range is in another.
extern Boolean CMTimeRangeContainsTimeRange(CMTimeRange range, CMTimeRange otherRange) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Where a range ends.
extern CMTime CMTimeRangeGetEnd(CMTimeRange range) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The time that is in the same place of another range.
extern CMTime CMTimeMapTimeFromRangeToRange(CMTime t, CMTimeRange fromRange, CMTimeRange toRange) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The time in a range that is nearest to a time.
extern CMTime CMTimeClampToRange(CMTime time, CMTimeRange range) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A duration, longer or shorter as one range is than another.
extern CMTime CMTimeMapDurationFromRangeToRange(CMTime dur, CMTimeRange fromRange, CMTimeRange toRange) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The time in a range that is repeated without end.
extern CMTime CMTimeFoldIntoRange(CMTime time, CMTimeRange foldRange) API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(6.0), visionos(1.0));
/// Makes a range of a start and an end.
extern CMTimeRange CMTimeRangeFromTimeToTime(CMTime start, CMTime end) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A dictionary that says the same as a range.
extern CFDictionaryRef _Nullable CMTimeRangeCopyAsDictionary(CMTimeRange range, CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The range that a dictionary tells of, or an invalid one.
extern CMTimeRange CMTimeRangeMakeFromDictionary(CFDictionaryRef _Nonnull dictionaryRepresentation) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the start in the dictionary of a range.
extern const CFStringRef _Nonnull kCMTimeRangeStartKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the duration in the dictionary of a range.
extern const CFStringRef _Nonnull kCMTimeRangeDurationKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A range in words.
extern CFStringRef _Nullable CMTimeRangeCopyDescription(CFAllocatorRef _Nullable allocator, CMTimeRange range) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Prints a range.
extern void CMTimeRangeShow(CMTimeRange range) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));

#pragma pack(push, 4)
/// A stretch of time, and the one it is played in.
typedef struct {
    CMTimeRange source;
    CMTimeRange target;
} CMTimeMapping API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#pragma pack(pop)
/// A mapping that says nothing.
extern const CMTimeMapping kCMTimeMappingInvalid API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a mapping of a range to another.
extern CMTimeMapping CMTimeMappingMake(CMTimeRange source, CMTimeRange target) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Makes a mapping in which nothing is played.
extern CMTimeMapping CMTimeMappingMakeEmpty(CMTimeRange target) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A dictionary that says the same as a mapping.
extern CFDictionaryRef _Nullable CMTimeMappingCopyAsDictionary(CMTimeMapping mapping, CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The mapping that a dictionary tells of, or an invalid one.
extern CMTimeMapping CMTimeMappingMakeFromDictionary(CFDictionaryRef _Nonnull dictionaryRepresentation) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the source in the dictionary of a mapping.
extern const CFStringRef _Nonnull kCMTimeMappingSourceKey API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// The name of the target in the dictionary of a mapping.
extern const CFStringRef _Nonnull kCMTimeMappingTargetKey API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// A mapping in words.
extern CFStringRef _Nullable CMTimeMappingCopyDescription(CFAllocatorRef _Nullable allocator, CMTimeMapping mapping) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
/// Prints a mapping.
extern void CMTimeMappingShow(CMTimeMapping mapping) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));

/// Whether a range says something: both of its times do, and it isn't shorter than nothing.
#define CMTIMERANGE_IS_VALID(range) \
    (CMTIME_IS_VALID((range).start) && CMTIME_IS_VALID((range).duration) && (range).duration.epoch == 0 && (range).duration.value >= 0)
/// Whether a range says nothing.
#define CMTIMERANGE_IS_INVALID(range) (!CMTIMERANGE_IS_VALID(range))
/// Whether it isn't known where a range starts or how long it is.
#define CMTIMERANGE_IS_INDEFINITE(range) \
    (CMTIMERANGE_IS_VALID(range) && (CMTIME_IS_INDEFINITE((range).start) || CMTIME_IS_INDEFINITE((range).duration)))
/// Whether a range has no length.
#define CMTIMERANGE_IS_EMPTY(range) (CMTIMERANGE_IS_VALID(range) && CMTIME_COMPARE_INLINE((range).duration, ==, kCMTimeZero))
/// Whether a mapping says something, which only its target has to.
#define CMTIMEMAPPING_IS_VALID(mapping) CMTIMERANGE_IS_VALID((mapping).target)
/// Whether a mapping says nothing.
#define CMTIMEMAPPING_IS_INVALID(mapping) (!CMTIMEMAPPING_IS_VALID(mapping))
/// Whether nothing is played in the target of a mapping.
#define CMTIMEMAPPING_IS_EMPTY(mapping) (CMTIMEMAPPING_IS_VALID(mapping) && !CMTIME_IS_NUMERIC((mapping).source.start))

#ifdef __cplusplus
}
#endif
