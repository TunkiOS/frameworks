#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVMediaFormat.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMBase.h>
#import <CoreMedia/CMTime.h>

@class AVAssetSegmentTrackReport;
@class AVAssetSegmentReportSampleInformation;

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) AVAssetSegmentType : NSInteger;
typedef enum AVAssetSegmentType AVAssetSegmentType;

enum API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos) AVAssetSegmentType : NSInteger {
    AVAssetSegmentTypeInitialization = 1,
    AVAssetSegmentTypeSeparable = 2
};

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetSegmentReport : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) AVAssetSegmentType segmentType;
@property (readonly, nonatomic) NSArray<AVAssetSegmentTrackReport *> * _Nonnull trackReports;
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetSegmentTrackReport : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The number of the track, which no other one of the asset has.
@property (readonly, nonatomic) CMPersistentTrackID trackID;
@property (readonly, nonatomic) AVMediaType _Nonnull mediaType;
@property (readonly, nonatomic) CMTime earliestPresentationTimeStamp;
@property (readonly, nonatomic) CMTime duration;
@property (readonly, nonatomic, nullable) AVAssetSegmentReportSampleInformation *firstVideoSampleInformation;
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0), visionos(1.0)) API_UNAVAILABLE(watchos)
@interface AVAssetSegmentReportSampleInformation : NSObject
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) CMTime presentationTimeStamp;
@property (readonly, nonatomic) NSInteger offset;
@property (readonly, nonatomic) NSInteger length;
@property (readonly, nonatomic) BOOL isSyncSample;
@end

#ifdef __cplusplus
}
#endif
