#pragma once
#include <os/availability.h>
#include <CoreMedia/CMBase.h>
#include <CoreMedia/CMTime.h>
#include <CoreFoundation/CoreFoundation.h>

#pragma pack(push, 4)
typedef struct {
    CMTime start;
    CMTime duration;
} CMTimeRange API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#pragma pack(pop)

#ifdef __cplusplus
extern "C" {
#endif

extern const CMTimeRange kCMTimeRangeZero API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CMTimeRange kCMTimeRangeInvalid API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTimeRange CMTimeRangeMake(CMTime start, CMTime duration) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTimeRange CMTimeRangeGetUnion(CMTimeRange range, CMTimeRange otherRange) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTimeRange CMTimeRangeGetIntersection(CMTimeRange range, CMTimeRange otherRange) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMTimeRangeEqual(CMTimeRange range1, CMTimeRange range2) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMTimeRangeContainsTime(CMTimeRange range, CMTime time) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern Boolean CMTimeRangeContainsTimeRange(CMTimeRange range, CMTimeRange otherRange) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMTimeRangeGetEnd(CMTimeRange range) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMTimeMapTimeFromRangeToRange(CMTime t, CMTimeRange fromRange, CMTimeRange toRange) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMTimeClampToRange(CMTime time, CMTimeRange range) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMTimeMapDurationFromRangeToRange(CMTime dur, CMTimeRange fromRange, CMTimeRange toRange) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTime CMTimeFoldIntoRange(CMTime time, CMTimeRange foldRange) API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(6.0), visionos(1.0));
extern CMTimeRange CMTimeRangeFromTimeToTime(CMTime start, CMTime end) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFDictionaryRef _Nullable CMTimeRangeCopyAsDictionary(CMTimeRange range, CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTimeRange CMTimeRangeMakeFromDictionary(CFDictionaryRef _Nonnull dictionaryRepresentation) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTimeRangeStartKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTimeRangeDurationKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFStringRef _Nullable CMTimeRangeCopyDescription(CFAllocatorRef _Nullable allocator, CMTimeRange range) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern void CMTimeRangeShow(CMTimeRange range) API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));

#pragma pack(push, 4)
typedef struct {
    CMTimeRange source;
    CMTimeRange target;
} CMTimeMapping API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(6.0), visionos(1.0));
#pragma pack(pop)
extern const CMTimeMapping kCMTimeMappingInvalid API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTimeMapping CMTimeMappingMake(CMTimeRange source, CMTimeRange target) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTimeMapping CMTimeMappingMakeEmpty(CMTimeRange target) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFDictionaryRef _Nullable CMTimeMappingCopyAsDictionary(CMTimeMapping mapping, CFAllocatorRef _Nullable allocator) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CMTimeMapping CMTimeMappingMakeFromDictionary(CFDictionaryRef _Nonnull dictionaryRepresentation) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTimeMappingSourceKey API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern const CFStringRef _Nonnull kCMTimeMappingTargetKey API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern CFStringRef _Nullable CMTimeMappingCopyDescription(CFAllocatorRef _Nullable allocator, CMTimeMapping mapping) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));
extern void CMTimeMappingShow(CMTimeMapping mapping) API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(6.0), visionos(1.0));

#ifdef __cplusplus
}
#endif
