#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVAsynchronousKeyValueLoading.h>
#import <AVFoundation/AVAsset.h>
#import <AVFoundation/AVAssetTrackSegment.h>
#import <AVFoundation/AVMediaFormat.h>
#import <AVFoundation/AVMetadataFormat.h>
#import <CoreMedia/CMTimeRange.h>

@class AVAssetTrackInternal;

#ifdef __cplusplus
extern "C" {
#endif

/// One track of an asset: its pictures, its sound, its text or something else.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVAssetTrack : NSObject <NSCopying, AVAsynchronousKeyValueLoading> {
@private
    AVAssetTrackInternal *_track;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The asset it belongs to.
@property (readonly, nonatomic, weak) AVAsset * _Nullable asset;
/// The number of the track, which no other one of the asset has.
@property (readonly, nonatomic) CMPersistentTrackID trackID;
@end

/// What a track is.
@interface AVAssetTrack(AVAssetTrackBasicPropertiesAndCharacteristics)
/// The type of its media.
@property (readonly, nonatomic) AVMediaType _Nonnull mediaType;
/// The formats its samples have, as CMFormatDescription objects.
@property (readonly, nonatomic) NSArray * _Nonnull formatDescriptions API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether it can be played.
@property (readonly, getter=isPlayable, nonatomic) BOOL playable API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether it can be decoded.
@property (readonly, getter=isDecodable, nonatomic) BOOL decodable API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0), visionos(1.0));
/// Whether it is played if nobody asks for something else.
@property (readonly, getter=isEnabled, nonatomic) BOOL enabled API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether all its samples are in the asset's own file.
@property (readonly, getter=isSelfContained, nonatomic) BOOL selfContained API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// How many bytes its samples have.
@property (readonly, nonatomic) long long totalSampleDataLength API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether it has a characteristic.
- (BOOL)hasMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic;
@end

/// Its times.
@interface AVAssetTrack(AVAssetTrackTemporalProperties)
/// Where it lies in the time of the asset.
@property (readonly, nonatomic) CMTimeRange timeRange API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// The time scale of its samples.
@property (readonly, nonatomic) CMTimeScale naturalTimeScale API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// About how many bits a second has.
@property (readonly, nonatomic) float estimatedDataRate API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@end

/// Its language.
@interface AVAssetTrack(AVAssetTrackLanguageProperties)
/// Its language in three letters, as ISO 639-2 has them.
@property (readonly, nonatomic, nullable) NSString *languageCode API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// Its language as a BCP 47 tag. Nil if none was set.
@property (readonly, nonatomic, nullable) NSString *extendedLanguageTag API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@end

/// What only pictures have.
@interface AVAssetTrack(AVAssetTrackPropertiesForVisualCharacteristic)
/// The size of its pictures.
@property (readonly, nonatomic) CGSize naturalSize API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// How its pictures have to be turned to be upright.
@property (readonly, nonatomic) CGAffineTransform preferredTransform API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@end

/// What only sound has.
@interface AVAssetTrack(AVAssetTrackPropertiesForAudibleCharacteristic)
/// How loud it should be played, where 1 is as it is.
@property (readonly, nonatomic) float preferredVolume API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether some of its samples of sound need others.
@property (readonly, nonatomic) BOOL hasAudioSampleDependencies API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0), visionos(1.0));
@end

/// What only tracks with frames have.
@interface AVAssetTrack(AVAssetTrackPropertiesForFrameBasedCharacteristic)
/// How many frames a second has.
@property (readonly, nonatomic) float nominalFrameRate API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// How long the shortest frame is.
@property (readonly, nonatomic) CMTime minFrameDuration API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether frames are stored in another order than they are shown.
@property (readonly, nonatomic) BOOL requiresFrameReordering API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
@end

/// How its media lies in its time.
@interface AVAssetTrack(AVAssetTrackSegments)
/// The parts of the track, one after another.
@property (readonly, copy, nonatomic) NSArray<AVAssetTrackSegment *> * _Nonnull segments API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// The part at a time.
- (nullable AVAssetTrackSegment *)segmentForTrackTime:(CMTime)trackTime API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the part at a time, without making anyone wait.
- (void)loadSegmentForTrackTime:(CMTime)trackTime completionHandler:(nonnull void (^)(AVAssetTrackSegment * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The time in the media that a time of the track stands for.
- (CMTime)samplePresentationTimeForTrackTime:(CMTime)trackTime API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the time in the media, without making anyone wait.
- (void)loadSamplePresentationTimeForTrackTime:(CMTime)trackTime completionHandler:(nonnull void (^)(CMTime, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

/// What is known about the track.
@interface AVAssetTrack(AVAssetTrackMetadataReading)
/// The metadata that has a common key.
@property (readonly, nonatomic) NSArray<AVMetadataItem *> * _Nonnull commonMetadata API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// What is known about it: its title, who made it and so on.
@property (readonly, nonatomic) NSArray<AVMetadataItem *> * _Nonnull metadata API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
/// The formats of metadata that there are.
@property (readonly, nonatomic) NSArray<AVMetadataFormat> * _Nonnull availableMetadataFormats API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// The metadata of one format.
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull AVMetadataFormat)format API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the metadata of one format, without making anyone wait.
- (void)loadMetadataForFormat:(nonnull AVMetadataFormat)format completionHandler:(nonnull void (^)(NSArray<AVMetadataItem *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

/// How a track refers to another.
typedef NSString *AVTrackAssociationType __attribute__((swift_wrapper(enum)));
/// The same sound in a format that more devices play.
extern const AVTrackAssociationType _Nonnull AVTrackAssociationTypeAudioFallback API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The titles or pictures of the chapters.
extern const AVTrackAssociationType _Nonnull AVTrackAssociationTypeChapterList API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Only those subtitles that everybody needs.
extern const AVTrackAssociationType _Nonnull AVTrackAssociationTypeForcedSubtitlesOnly API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Is chosen when this one is.
extern const AVTrackAssociationType _Nonnull AVTrackAssociationTypeSelectionFollower API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The time code.
extern const AVTrackAssociationType _Nonnull AVTrackAssociationTypeTimecode API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// What the metadata is about.
extern const AVTrackAssociationType _Nonnull AVTrackAssociationTypeMetadataReferent API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Metadata that is needed to show it.
extern const AVTrackAssociationType _Nonnull AVTrackAssociationTypeRenderMetadataSource API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));

/// How it belongs to other tracks.
@interface AVAssetTrack(AVAssetTrackTrackAssociations)
/// The ways it refers to other tracks.
@property (readonly, nonatomic) NSArray<AVTrackAssociationType> * _Nonnull availableTrackAssociationTypes API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
/// The tracks it refers to in one way.
- (nonnull NSArray<AVAssetTrack *> *)associatedTracksOfType:(nonnull AVTrackAssociationType)trackAssociationType API_DEPRECATED("No longer supported.", macos(10.9, 15.0), ios(7.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the tracks it refers to in one way, without making anyone wait.
- (void)loadAssociatedTracksOfType:(nonnull AVTrackAssociationType)trackAssociationType completionHandler:(nonnull void (^)(NSArray<AVAssetTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@class AVSampleCursor;

/// Going through its samples by hand.
@interface AVAssetTrack(AVAssetTrackSampleCursorProvision)
/// Whether there are cursors for its samples. Never here.
@property (readonly, nonatomic) BOOL canProvideSampleCursors API_AVAILABLE(ios(16.0), macos(10.10), tvos(16.0), watchos(9.0), visionos(1.0));
/// A cursor at a time. Nil here.
- (nullable AVSampleCursor *)makeSampleCursorWithPresentationTimeStamp:(CMTime)presentationTimeStamp API_AVAILABLE(macos(10.10), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// A cursor at the first sample. Nil here.
- (nullable AVSampleCursor *)makeSampleCursorAtFirstSampleInDecodeOrder API_AVAILABLE(macos(10.10), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// A cursor at the last sample. Nil here.
- (nullable AVSampleCursor *)makeSampleCursorAtLastSampleInDecodeOrder API_AVAILABLE(macos(10.10), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
@end

/// Sent when this has changed in a track of an asset that is looked after: time range.
extern NSString *const _Nonnull AVAssetTrackTimeRangeDidChangeNotification API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Sent when this has changed in a track of an asset that is looked after: segments.
extern NSString *const _Nonnull AVAssetTrackSegmentsDidChangeNotification API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Sent when this has changed in a track of an asset that is looked after: track associations.
extern NSString *const _Nonnull AVAssetTrackTrackAssociationsDidChangeNotification API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
@class AVFragmentedAssetTrackInternal;

/// A track of an asset that can still get longer.
API_AVAILABLE(macos(10.11), ios(12.0), tvos(12.0), watchos(6.0), visionos(1.0))
@interface AVFragmentedAssetTrack : AVAssetTrack {
@private
    AVFragmentedAssetTrackInternal *_fragmentedAssetTrack;
}
@end

#ifdef __cplusplus
}
#endif
