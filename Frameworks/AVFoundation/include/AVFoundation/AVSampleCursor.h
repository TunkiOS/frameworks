#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMSampleBuffer.h>

@class AVSampleCursorInternal;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0))
@interface AVSampleCursor : NSObject <NSCopying> {
@private
    AVSampleCursorInternal *_sampleCursor;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
- (int64_t)stepInDecodeOrderByCount:(int64_t)stepCount;
- (int64_t)stepInPresentationOrderByCount:(int64_t)stepCount;
- (CMTime)stepByDecodeTime:(CMTime)deltaDecodeTime wasPinned:(nullable BOOL *)outWasPinned;
- (CMTime)stepByPresentationTime:(CMTime)deltaPresentationTime wasPinned:(nullable BOOL *)outWasPinned;
@end

API_AVAILABLE(ios(16.0), macos(10.10), tvos(16.0), watchos(9.0), visionos(1.0))
@interface AVSampleCursor(AVSampleCursorTemporalPosition)
@property (readonly, nonatomic) CMTime presentationTimeStamp;
@property (readonly, nonatomic) CMTime decodeTimeStamp;
- (NSComparisonResult)comparePositionInDecodeOrderWithPositionOfCursor:(nonnull AVSampleCursor *)cursor;
- (BOOL)samplesWithEarlierDecodeTimeStampsMayHaveLaterPresentationTimeStampsThanCursor:(nonnull AVSampleCursor *)cursor;
- (BOOL)samplesWithLaterDecodeTimeStampsMayHaveEarlierPresentationTimeStampsThanCursor:(nonnull AVSampleCursor *)cursor;
@end

typedef struct {
    BOOL sampleIsFullSync;
    BOOL sampleIsPartialSync;
    BOOL sampleIsDroppable;
} AVSampleCursorSyncInfo;

typedef struct {
    BOOL sampleIndicatesWhetherItHasDependentSamples;
    BOOL sampleHasDependentSamples;
    BOOL sampleIndicatesWhetherItDependsOnOthers;
    BOOL sampleDependsOnOthers;
    BOOL sampleIndicatesWhetherItHasRedundantCoding;
    BOOL sampleHasRedundantCoding;
} AVSampleCursorDependencyInfo;

typedef struct {
    BOOL audioSampleIsIndependentlyDecodable;
    NSInteger audioSamplePacketRefreshCount;
} AVSampleCursorAudioDependencyInfo;

API_AVAILABLE(ios(16.0), macos(10.10), tvos(16.0), watchos(9.0), visionos(1.0))
@interface AVSampleCursor(AVSampleCursorCurrentSampleInfo)
@property (readonly, nonatomic) CMTime currentSampleDuration;
- (nonnull CMFormatDescriptionRef)copyCurrentSampleFormatDescription __attribute__((cf_returns_retained));
@property (readonly, nonatomic) AVSampleCursorSyncInfo currentSampleSyncInfo;
@property (readonly, nonatomic) AVSampleCursorDependencyInfo currentSampleDependencyInfo;
@property (readonly, nonatomic, nullable) NSDictionary *currentSampleDependencyAttachments API_AVAILABLE(ios(16.0), macos(12.0), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readonly, nonatomic) AVSampleCursorAudioDependencyInfo currentSampleAudioDependencyInfo API_AVAILABLE(ios(16.0), macos(10.15), tvos(16.0), watchos(9.0), visionos(1.0));
@property (readonly, nonatomic) NSInteger samplesRequiredForDecoderRefresh API_AVAILABLE(ios(16.0), macos(10.11), tvos(16.0), watchos(9.0), visionos(1.0));
@end

typedef struct {
    int64_t offset;
    int64_t length;
} AVSampleCursorStorageRange;

typedef struct {
    int64_t chunkSampleCount;
    BOOL chunkHasUniformSampleSizes;
    BOOL chunkHasUniformSampleDurations;
    BOOL chunkHasUniformFormatDescriptions;
} AVSampleCursorChunkInfo;

API_AVAILABLE(ios(16.0), macos(10.10), tvos(16.0), watchos(9.0), visionos(1.0))
@interface AVSampleCursor(AVSampleCursorSampleStorageInfo)
@property (readonly, nonatomic, nullable) NSURL *currentChunkStorageURL;
@property (readonly, nonatomic) AVSampleCursorStorageRange currentChunkStorageRange;
@property (readonly, nonatomic) AVSampleCursorChunkInfo currentChunkInfo;
@property (readonly, nonatomic) int64_t currentSampleIndexInChunk;
@property (readonly, nonatomic) AVSampleCursorStorageRange currentSampleStorageRange;
@end

#ifdef __cplusplus
}
#endif
