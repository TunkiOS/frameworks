#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVAssetTrack.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMTimeRange.h>
#import <CoreMedia/CMSampleBuffer.h>

@class AVMovieTrackInternal;
@class AVMediaDataStorage;
@class AVMetadataItem;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.10), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMovieTrack : AVAssetTrack {
@private
    AVMovieTrackInternal *_movieTrackInternal;
}
@property (readonly, nonatomic) CMTimeRange mediaPresentationTimeRange API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@property (readonly, nonatomic) CMTimeRange mediaDecodeTimeRange API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@property (readonly, nonatomic) NSInteger alternateGroupID API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMovieTrack(AVMovieTrackMediaDataStorage)
@property (readonly, copy, nonatomic, nullable) AVMediaDataStorage *mediaDataStorage API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@end

@class AVMutableMovieTrackInternal;

API_AVAILABLE(macos(10.11), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovieTrack : AVMovieTrack {
@private
    AVMutableMovieTrackInternal *_mutableMovieTrackInternal;
}
@property (copy, nonatomic, nullable) AVMediaDataStorage *mediaDataStorage;
@property (copy, nonatomic, nullable) NSURL *sampleReferenceBaseURL;
@property (getter=isEnabled, nonatomic) BOOL enabled;
@property (nonatomic) NSInteger alternateGroupID;
@property (getter=isModified, nonatomic) BOOL modified;
@property (readonly, nonatomic) BOOL hasProtectedContent;
@property (readwrite, nonatomic) CMTimeScale timescale;
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovieTrack(AVMutableMovieTrackLanguageProperties)
/// Its language in three letters, as ISO 639-2 has them.
@property (copy, nonatomic, nullable) NSString *languageCode;
/// Its language as a BCP 47 tag. Nil if none was set.
@property (copy, nonatomic, nullable) NSString *extendedLanguageTag;
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovieTrack(AVMutableMovieTrackVisualProperties)
/// The size of its pictures.
@property (nonatomic) CGSize naturalSize;
/// How its pictures have to be turned to be upright.
@property (nonatomic) CGAffineTransform preferredTransform;
@property (nonatomic) NSInteger layer;
@property (nonatomic) CGSize cleanApertureDimensions;
@property (nonatomic) CGSize productionApertureDimensions;
@property (nonatomic) CGSize encodedPixelsDimensions;
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovieTrack(AVMutableMovieTrackAudibleProperties)
/// How loud it should be played, where 1 is as it is.
@property (nonatomic) float preferredVolume;
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovieTrack(AVMutableMovieTrackChunkProperties)
@property (nonatomic) NSInteger preferredMediaChunkSize;
@property (nonatomic) CMTime preferredMediaChunkDuration;
@property (nonatomic) NSInteger preferredMediaChunkAlignment;
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovieTrack(AVMutableMovieTrackTrackLevelEditing)
- (BOOL)insertTimeRange:(CMTimeRange)timeRange ofTrack:(nonnull AVAssetTrack *)track atTime:(CMTime)startTime copySampleData:(BOOL)copySampleData error:(NSError * _Nullable * _Nullable)outError;
- (void)insertEmptyTimeRange:(CMTimeRange)timeRange;
- (void)removeTimeRange:(CMTimeRange)timeRange;
- (void)scaleTimeRange:(CMTimeRange)timeRange toDuration:(CMTime)duration;
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovieTrack(AVMutableMovieTrackMetadataEditing)
/// What is known about it: its title, who made it and so on.
@property (copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull metadata;
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovieTrack(AVMutableMovieTrackTrackAssociations)
- (void)addTrackAssociationToTrack:(nonnull AVMovieTrack *)movieTrack type:(nonnull AVTrackAssociationType)trackAssociationType;
- (void)removeTrackAssociationToTrack:(nonnull AVMovieTrack *)movieTrack type:(nonnull AVTrackAssociationType)trackAssociationType;
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovieTrack(AVMutableMovieTrackFormatDescriptions)
- (void)replaceFormatDescription:(nonnull CMFormatDescriptionRef)formatDescription withFormatDescription:(nonnull CMFormatDescriptionRef)newFormatDescription API_AVAILABLE(macos(10.13), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovieTrack(AVMutableMovieTrackSampleLevelEditing)
- (BOOL)appendSampleBuffer:(nonnull CMSampleBufferRef)sampleBuffer decodeTime:(nullable CMTime *)outDecodeTime presentationTime:(nullable CMTime *)outPresentationTime error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.12), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
- (BOOL)insertMediaTimeRange:(CMTimeRange)mediaTimeRange intoTimeRange:(CMTimeRange)trackTimeRange API_AVAILABLE(macos(10.12), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@end

/// Sent when this has changed in a movie that is looked after: time range.
extern NSString *const _Nonnull AVFragmentedMovieTrackTimeRangeDidChangeNotification API_AVAILABLE(macos(10.10), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
/// Sent when this has changed in a movie that is looked after: segments.
extern NSString *const _Nonnull AVFragmentedMovieTrackSegmentsDidChangeNotification API_AVAILABLE(macos(10.10), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
/// Sent when this has changed in a movie that is looked after: total sample data length.
extern NSString *const _Nonnull AVFragmentedMovieTrackTotalSampleDataLengthDidChangeNotification API_DEPRECATED("No longer supported.", macos(10.10, 10.11)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@class AVFragmentedMovieTrackInternal;

API_AVAILABLE(macos(10.10), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVFragmentedMovieTrack : AVMovieTrack {
@private
    AVFragmentedMovieTrackInternal *_fragmentedMovieTrack;
}
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovieTrack(SynchronousTrackInterface)
/// Whether it has a characteristic.
- (BOOL)hasMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic;
- (nullable AVAssetTrackSegment *)segmentForTrackTime:(CMTime)trackTime;
- (CMTime)samplePresentationTimeForTrackTime:(CMTime)trackTime;
/// The metadata of one format.
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull AVMetadataFormat)format;
- (nonnull NSArray<AVAssetTrack *> *)associatedTracksOfType:(nonnull AVTrackAssociationType)trackAssociationType API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
@end

#ifdef __cplusplus
}
#endif
