#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreFoundation/CFBase.h>
#import <AVFoundation/AVVideoSettings.h>
#import <AVFoundation/AVComposition.h>
#import <AVFoundation/AVAssetWriterInput.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMTimeRange.h>
#import <VideoToolbox/VTCompressionSession.h>

typedef struct {
    NSInteger minimumFrameCount;
    CMTime minimumDuration;
} AVPlannedVideoSegmentBoundaryGuidelines API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos) __attribute__((swift_name("AVAssetWritingPlanner.SegmentBoundaryGuidelines")));
@class AVAssetTrackPlan;
@class AVPlannedVideoSegmentConfiguration;
@class AVPlannedSegmentWritingRequest;
@class AVAssetWritingPlannerProgress;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWritingPlanner : NSObject
- (nonnull instancetype)initWithDirectoryForTemporaryFiles:(nonnull NSURL *)directoryForTemporaryFiles __attribute__((objc_designated_initializer)) __attribute__((swift_private));
@property (readonly) AVAssetWritingPlannerProgress * _Nonnull progress;
+ (AVPlannedVideoSegmentBoundaryGuidelines)segmentBoundaryGuidelinesForVideoCodecType:(nonnull AVVideoCodecType)videoCodecType videoEncoderSpecification:(nonnull NSDictionary *)videoEncoderSpecification __attribute__((swift_private));
+ (nonnull NSArray<AVPlannedVideoSegmentConfiguration *> *)segmentBoundaryRecommendationsForVideoAVAssetTrack:(nonnull AVAssetTrack *)videoAssetTrack minimumSegmentDuration:(CMTime)minimumSegmentDuration minimumSegmentFrameCount:(NSInteger)minimumSegmentFrameCount __attribute__((swift_name("segmentBoundaryRecommendations(forVideoTrack:minimumSegmentDuration:minimumSegmentFrameCount:)")));
- (void)planTrack:(nonnull AVAssetTrackPlan *)trackPlan withSegmentsGeneratedBy:(nonnull void (^)(AVPlannedSegmentWritingRequest * _Nonnull))writingSegmentCallbackBlock __attribute__((swift_private));
- (void)executePlanWithCompletionHandler:(nonnull void (^)(AVComposition * _Nullable __strong, NSError * _Nullable))completionHandler __attribute__((swift_private));
- (void)executePlanOnQueue:(nonnull dispatch_queue_t)executionQueue withCompletionHandler:(nonnull void (^)(AVComposition * _Nullable __strong, NSError * _Nullable))completionHandler NS_SWIFT_UNAVAILABLE("Not available in Swift.");
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos)
@interface AVAssetWritingPlannerProgress : NSObject
- (float)progressForTrack:(CMPersistentTrackID)assemblyTrackID __attribute__((swift_name("progress(forTrack:)")));
@property (readonly) float overallProgress;
@end

API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos)
@interface AVPlannedSegmentConfiguration : NSObject
- (nonnull instancetype)initWithDuration:(CMTime)duration __attribute__((objc_designated_initializer));
@property (readonly) CMTime duration;
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos)
@interface AVPlannedVideoSegmentConfiguration : AVPlannedSegmentConfiguration
- (nonnull instancetype)initWithNumberOfFrames:(NSInteger)frameCount duration:(CMTime)duration __attribute__((objc_designated_initializer));
@property (readonly) NSInteger frameCount;
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos)
@interface AVAssetTrackPlan : NSObject
@property (readonly) CMPersistentTrackID assemblyTrackID;
@property (readonly) AVMediaType _Nonnull mediaType;
@property (readonly, copy) NSArray<AVPlannedSegmentConfiguration *> * _Nonnull segmentConfigurations;
- (nonnull instancetype)initWithMediaType:(nonnull AVMediaType)mediaType segmentConfigurations:(nonnull NSArray<AVPlannedSegmentConfiguration *> *)segmentConfigurations assemblyTrackID:(CMPersistentTrackID)trackID __attribute__((objc_designated_initializer));
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos)
@interface AVAssetVideoTrackPlan : AVAssetTrackPlan
@property (readonly) AVVideoCodecType _Nonnull videoCodecType;
- (nonnull instancetype)initWithVideoCodecType:(nonnull AVVideoCodecType)videoCodecType encoderSpecification:(nullable NSDictionary *)encoderSpecification mediaType:(nonnull AVMediaType)mediaType segmentConfigurations:(nonnull NSArray<AVPlannedSegmentConfiguration *> *)segmentConfigurations assemblyTrackID:(CMPersistentTrackID)trackID __attribute__((swift_private)) __attribute__((objc_designated_initializer));
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos)
@interface AVPlannedSegmentWritingRequest : NSObject
@property (readonly) NSURL * _Nonnull segmentFileOutputURL;
/// The part of the time that it is about.
@property (readonly) CMTimeRange timeRange;
@property (readonly) CMPersistentTrackID assemblyTrackID;
@property (readonly, nullable) NSData *clientStateToRestore;
@property (readonly) float progress;
- (void)finish __attribute__((swift_private));
- (void)finishWithClientState:(nullable NSData *)segmentEndingClientState __attribute__((swift_private));
- (void)finishWithError:(nullable NSError *)error __attribute__((swift_private));
- (void)cancel __attribute__((swift_private));
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

API_AVAILABLE(macos(27.0), ios(27.0), tvos(27.0), visionos(27.0)) API_UNAVAILABLE(watchos)
@interface AVPlannedVideoSegmentWritingRequest : AVPlannedSegmentWritingRequest
@property (readonly) NSInteger frameCount;
- (nullable AVAssetWriterInput *)resumableAssetWriterInputWithMediaType:(nonnull AVMediaType)mediaType outputSettings:(nullable NSDictionary<NSString *,id> *)outputSettings sourceFormatHint:(nullable CMFormatDescriptionRef)sourceFormatHint returningError:(NSError * _Nullable * _Nullable)errorOut __attribute__((swift_private));
- (nullable VTCompressionSessionRef)createResumableCompressionSessionWithAllocator:(nullable CFAllocatorRef)allocator width:(int32_t)width height:(int32_t)height codecType:(CMVideoCodecType)codecType encoderSpecification:(nullable NSDictionary *)encoderSpecification sourceImageBufferAttributes:(nullable NSDictionary *)sourceImageBufferAttributes compressedDataAllocator:(nullable CFAllocatorRef)compressedDataAllocator outputCallback:(nullable VTCompressionOutputCallback)outputCallback outputCallbackRefCon:(nullable void *)outputCallbackRefCon returningError:(NSError * _Nullable * _Nullable)errorOut __attribute__((cf_returns_retained)) __attribute__((swift_private));
@end

#ifdef __cplusplus
}
#endif
