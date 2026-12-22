#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVAssetTrack.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMTimeRange.h>
#import <CoreMedia/CMFormatDescription.h>

@class AVAsset;
@class AVComposition;
@class AVCompositionTrackFormatDescriptionReplacement;
@class AVCompositionTrackInternal;
@class AVCompositionTrackSegment;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVCompositionTrack : AVAssetTrack {
@private
    AVCompositionTrackInternal *_priv;
}
@property (readonly, copy, nonatomic) NSArray<AVCompositionTrackSegment *> * _Nonnull segments;
- (nullable AVCompositionTrackSegment *)segmentForTrackTime:(CMTime)trackTime;
@property (readonly) NSArray<AVCompositionTrackFormatDescriptionReplacement *> * _Nonnull formatDescriptionReplacements API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0), visionos(1.0));
@end

@class AVMutableCompositionTrackInternal;

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMutableCompositionTrack : AVCompositionTrack {
@private
    AVMutableCompositionTrackInternal *_mutablePriv;
}
@property (getter=isEnabled, nonatomic) BOOL enabled API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (nonatomic) CMTimeScale naturalTimeScale;
@property (copy, nonatomic, nullable) NSString *languageCode;
@property (copy, nonatomic, nullable) NSString *extendedLanguageTag;
@property (nonatomic) CGAffineTransform preferredTransform;
@property (nonatomic) float preferredVolume;
@property (copy, nonatomic, null_resettable) NSArray<AVCompositionTrackSegment *> *segments;
- (BOOL)insertTimeRange:(CMTimeRange)timeRange ofTrack:(nonnull AVAssetTrack *)track atTime:(CMTime)startTime error:(NSError * _Nullable * _Nullable)outError;
- (BOOL)insertTimeRanges:(nonnull NSArray<NSValue *> *)timeRanges ofTracks:(nonnull NSArray<AVAssetTrack *> *)tracks atTime:(CMTime)startTime error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
- (void)insertEmptyTimeRange:(CMTimeRange)timeRange;
- (void)removeTimeRange:(CMTimeRange)timeRange;
- (void)scaleTimeRange:(CMTimeRange)timeRange toDuration:(CMTime)duration;
- (BOOL)validateTrackSegments:(nonnull NSArray<AVCompositionTrackSegment *> *)trackSegments error:(NSError * _Nullable * _Nullable)outError;
- (void)addTrackAssociationToTrack:(nonnull AVCompositionTrack *)compositionTrack type:(nonnull AVTrackAssociationType)trackAssociationType API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0), visionos(1.0));
- (void)removeTrackAssociationToTrack:(nonnull AVCompositionTrack *)compositionTrack type:(nonnull AVTrackAssociationType)trackAssociationType API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0), visionos(1.0));
@end

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0))
@interface AVCompositionTrackFormatDescriptionReplacement : NSObject <NSSecureCoding>
@property (readonly) CMFormatDescriptionRef _Nonnull originalFormatDescription;
@property (readonly) CMFormatDescriptionRef _Nonnull replacementFormatDescription;
@end

@interface AVMutableCompositionTrack(AVMutableCompositionTrackFormatDescriptionReplacement)
- (void)replaceFormatDescription:(nonnull CMFormatDescriptionRef)originalFormatDescription withFormatDescription:(nullable CMFormatDescriptionRef)replacementFormatDescription API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
@end

@interface AVCompositionTrack(SynchronousTrackInterface)
- (BOOL)hasMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic;
- (CMTime)samplePresentationTimeForTrackTime:(CMTime)trackTime;
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull AVMetadataFormat)format;
- (nonnull NSArray<AVAssetTrack *> *)associatedTracksOfType:(nonnull AVTrackAssociationType)trackAssociationType API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
@end

#ifdef __cplusplus
}
#endif
