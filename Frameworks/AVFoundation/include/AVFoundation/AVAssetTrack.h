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

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVAssetTrack : NSObject <NSCopying, AVAsynchronousKeyValueLoading> {
@private
    AVAssetTrackInternal *_track;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic, weak) AVAsset * _Nullable asset;
@property (readonly, nonatomic) CMPersistentTrackID trackID;
@end

@interface AVAssetTrack(AVAssetTrackBasicPropertiesAndCharacteristics)
@property (readonly, nonatomic) AVMediaType _Nonnull mediaType;
@property (readonly, nonatomic) NSArray * _Nonnull formatDescriptions API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, getter=isPlayable, nonatomic) BOOL playable API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, getter=isDecodable, nonatomic) BOOL decodable API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0), visionos(1.0));
@property (readonly, getter=isEnabled, nonatomic) BOOL enabled API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, getter=isSelfContained, nonatomic) BOOL selfContained API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) long long totalSampleDataLength API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
- (BOOL)hasMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic;
@end

@interface AVAssetTrack(AVAssetTrackTemporalProperties)
@property (readonly, nonatomic) CMTimeRange timeRange API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) CMTimeScale naturalTimeScale API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) float estimatedDataRate API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@interface AVAssetTrack(AVAssetTrackLanguageProperties)
@property (readonly, nonatomic, nullable) NSString *languageCode API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic, nullable) NSString *extendedLanguageTag API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@interface AVAssetTrack(AVAssetTrackPropertiesForVisualCharacteristic)
@property (readonly, nonatomic) CGSize naturalSize API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) CGAffineTransform preferredTransform API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@interface AVAssetTrack(AVAssetTrackPropertiesForAudibleCharacteristic)
@property (readonly, nonatomic) float preferredVolume API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) BOOL hasAudioSampleDependencies API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0), visionos(1.0));
@end

@interface AVAssetTrack(AVAssetTrackPropertiesForFrameBasedCharacteristic)
@property (readonly, nonatomic) float nominalFrameRate API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) CMTime minFrameDuration API_AVAILABLE(ios(7.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) BOOL requiresFrameReordering API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@interface AVAssetTrack(AVAssetTrackSegments)
@property (readonly, copy, nonatomic) NSArray<AVAssetTrackSegment *> * _Nonnull segments API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
- (nullable AVAssetTrackSegment *)segmentForTrackTime:(CMTime)trackTime API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadSegmentForTrackTime:(CMTime)trackTime completionHandler:(nonnull void (^)(AVAssetTrackSegment * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (CMTime)samplePresentationTimeForTrackTime:(CMTime)trackTime API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadSamplePresentationTimeForTrackTime:(CMTime)trackTime completionHandler:(nonnull void (^)(CMTime, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@interface AVAssetTrack(AVAssetTrackMetadataReading)
@property (readonly, nonatomic) NSArray<AVMetadataItem *> * _Nonnull commonMetadata API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) NSArray<AVMetadataItem *> * _Nonnull metadata API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) NSArray<AVMetadataFormat> * _Nonnull availableMetadataFormats API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull AVMetadataFormat)format API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadMetadataForFormat:(nonnull AVMetadataFormat)format completionHandler:(nonnull void (^)(NSArray<AVMetadataItem *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

typedef NSString *AVTrackAssociationType __attribute__((swift_wrapper(enum)));
extern const AVTrackAssociationType _Nonnull AVTrackAssociationTypeAudioFallback API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
extern const AVTrackAssociationType _Nonnull AVTrackAssociationTypeChapterList API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
extern const AVTrackAssociationType _Nonnull AVTrackAssociationTypeForcedSubtitlesOnly API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
extern const AVTrackAssociationType _Nonnull AVTrackAssociationTypeSelectionFollower API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
extern const AVTrackAssociationType _Nonnull AVTrackAssociationTypeTimecode API_AVAILABLE(macos(10.9), ios(7.0), tvos(9.0), watchos(1.0), visionos(1.0));
extern const AVTrackAssociationType _Nonnull AVTrackAssociationTypeMetadataReferent API_AVAILABLE(macos(10.10), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
extern const AVTrackAssociationType _Nonnull AVTrackAssociationTypeRenderMetadataSource API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), watchos(26.0), visionos(26.0));

@interface AVAssetTrack(AVAssetTrackTrackAssociations)
@property (readonly, nonatomic) NSArray<AVTrackAssociationType> * _Nonnull availableTrackAssociationTypes API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
- (nonnull NSArray<AVAssetTrack *> *)associatedTracksOfType:(nonnull AVTrackAssociationType)trackAssociationType API_DEPRECATED("No longer supported.", macos(10.9, 15.0), ios(7.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadAssociatedTracksOfType:(nonnull AVTrackAssociationType)trackAssociationType completionHandler:(nonnull void (^)(NSArray<AVAssetTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@class AVSampleCursor;

@interface AVAssetTrack(AVAssetTrackSampleCursorProvision)
@property (readonly, nonatomic) BOOL canProvideSampleCursors API_AVAILABLE(ios(16.0), macos(10.10), tvos(16.0), watchos(9.0), visionos(1.0));
- (nullable AVSampleCursor *)makeSampleCursorWithPresentationTimeStamp:(CMTime)presentationTimeStamp API_AVAILABLE(macos(10.10), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
- (nullable AVSampleCursor *)makeSampleCursorAtFirstSampleInDecodeOrder API_AVAILABLE(macos(10.10), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
- (nullable AVSampleCursor *)makeSampleCursorAtLastSampleInDecodeOrder API_AVAILABLE(macos(10.10), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
@end

extern NSString *const _Nonnull AVAssetTrackTimeRangeDidChangeNotification API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
extern NSString *const _Nonnull AVAssetTrackSegmentsDidChangeNotification API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
extern NSString *const _Nonnull AVAssetTrackTrackAssociationsDidChangeNotification API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
@class AVFragmentedAssetTrackInternal;

API_AVAILABLE(macos(10.11), ios(12.0), tvos(12.0), watchos(6.0), visionos(1.0))
@interface AVFragmentedAssetTrack : AVAssetTrack {
@private
    AVFragmentedAssetTrackInternal *_fragmentedAssetTrack;
}
@end

#ifdef __cplusplus
}
#endif
