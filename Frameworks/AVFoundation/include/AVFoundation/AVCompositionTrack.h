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

/// A track of a composition.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVCompositionTrack : AVAssetTrack {
@private
    AVCompositionTrackInternal *_priv;
}
/// The parts of the track, each with the file it comes from.
@property (readonly, copy, nonatomic) NSArray<AVCompositionTrackSegment *> * _Nonnull segments;
/// The part at a time.
- (nullable AVCompositionTrackSegment *)segmentForTrackTime:(CMTime)trackTime;
/// The formats that are to be taken for others.
@property (readonly) NSArray<AVCompositionTrackFormatDescriptionReplacement *> * _Nonnull formatDescriptionReplacements API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0), visionos(1.0));
@end

@class AVMutableCompositionTrackInternal;

/// One that can be changed.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMutableCompositionTrack : AVCompositionTrack {
@private
    AVMutableCompositionTrackInternal *_mutablePriv;
}
/// Whether it is played if nobody asks for something else.
@property (getter=isEnabled, nonatomic) BOOL enabled API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The time scale of its samples.
@property (nonatomic) CMTimeScale naturalTimeScale;
/// Its language in three letters, as ISO 639-2 has them.
@property (copy, nonatomic, nullable) NSString *languageCode;
/// Its language as a BCP 47 tag. Nil if none was set.
@property (copy, nonatomic, nullable) NSString *extendedLanguageTag;
/// How its pictures have to be turned to be upright.
@property (nonatomic) CGAffineTransform preferredTransform;
/// How loud it should be played, where 1 is as it is.
@property (nonatomic) float preferredVolume;
/// The parts of the track. Setting parts that don't follow each other throws.
@property (copy, nonatomic, null_resettable) NSArray<AVCompositionTrackSegment *> *segments;
/// Inserts a part of a track. What is there moves to later.
- (BOOL)insertTimeRange:(CMTimeRange)timeRange ofTrack:(nonnull AVAssetTrack *)track atTime:(CMTime)startTime error:(NSError * _Nullable * _Nullable)outError;
/// Inserts parts of several tracks, one after another.
- (BOOL)insertTimeRanges:(nonnull NSArray<NSValue *> *)timeRanges ofTracks:(nonnull NSArray<AVAssetTrack *> *)tracks atTime:(CMTime)startTime error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.8), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Inserts time with nothing in it.
- (void)insertEmptyTimeRange:(CMTimeRange)timeRange;
/// Takes out some time. What comes after moves to earlier.
- (void)removeTimeRange:(CMTimeRange)timeRange;
/// Lets a part take longer or shorter.
- (void)scaleTimeRange:(CMTimeRange)timeRange toDuration:(CMTime)duration;
/// Whether parts could be those of a track, and why not.
- (BOOL)validateTrackSegments:(nonnull NSArray<AVCompositionTrackSegment *> *)trackSegments error:(NSError * _Nullable * _Nullable)outError;
/// Lets it refer to another track in some way.
- (void)addTrackAssociationToTrack:(nonnull AVCompositionTrack *)compositionTrack type:(nonnull AVTrackAssociationType)trackAssociationType API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0), visionos(1.0));
/// Ends such a reference.
- (void)removeTrackAssociationToTrack:(nonnull AVCompositionTrack *)compositionTrack type:(nonnull AVTrackAssociationType)trackAssociationType API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0), watchos(5.0), visionos(1.0));
@end

/// A format that is to be taken for another.
API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0))
@interface AVCompositionTrackFormatDescriptionReplacement : NSObject <NSSecureCoding>
/// The format as it is.
@property (readonly) CMFormatDescriptionRef _Nonnull originalFormatDescription;
/// The one to take instead.
@property (readonly) CMFormatDescriptionRef _Nonnull replacementFormatDescription;
@end

/// Correcting formats.
@interface AVMutableCompositionTrack(AVMutableCompositionTrackFormatDescriptionReplacement)
/// Takes a format for another. Nil takes it as it is again.
- (void)replaceFormatDescription:(nonnull CMFormatDescriptionRef)originalFormatDescription withFormatDescription:(nullable CMFormatDescriptionRef)replacementFormatDescription API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
@end

/// What is known at once.
@interface AVCompositionTrack(SynchronousTrackInterface)
/// Whether it has a characteristic.
- (BOOL)hasMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic;
/// The time in the media that a time of the track stands for.
- (CMTime)samplePresentationTimeForTrackTime:(CMTime)trackTime;
/// The metadata of one format.
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull AVMetadataFormat)format;
/// The tracks it refers to in one way.
- (nonnull NSArray<AVAssetTrack *> *)associatedTracksOfType:(nonnull AVTrackAssociationType)trackAssociationType API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
@end

#ifdef __cplusplus
}
#endif
