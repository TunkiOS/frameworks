#pragma once
#include <os/availability.h>
#import <AVFoundation/AVAsset.h>
#import <AVFoundation/AVCompositionTrack.h>
#import <CoreMedia/CMTime.h>
#import <CoreMedia/CMTimeRange.h>

@class AVCompositionInternal;

#ifdef __cplusplus
extern "C" {
#endif

/// An asset that is put together from parts of others.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVComposition : AVAsset <NSMutableCopying> {
@private
    AVCompositionInternal *_priv;
}
/// All tracks, in the order of the file.
@property (readonly, nonatomic) NSArray<AVCompositionTrack *> * _Nonnull tracks;
/// The size of its pictures. Without one set, it is that of the first track with pictures.
@property (readonly, nonatomic) CGSize naturalSize;
/// The options that its sources are opened with.
@property (readonly, copy, nonatomic) NSDictionary<NSString *,id> * _Nonnull URLAssetInitializationOptions API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), watchos(2.0), visionos(1.0));
@end

/// Finding its tracks.
@interface AVComposition(AVCompositionTrackInspection)
/// The track with a number, or nil.
- (nullable AVCompositionTrack *)trackWithTrackID:(CMPersistentTrackID)trackID;
/// Finds the track with a number, without making anyone wait.
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVCompositionTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tracks of a type.
- (nonnull NSArray<AVCompositionTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType;
/// Finds the tracks of a type, without making anyone wait.
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVCompositionTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tracks with a characteristic.
- (nonnull NSArray<AVCompositionTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic;
/// Finds the tracks with a characteristic, without making anyone wait.
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVCompositionTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@class AVMutableCompositionInternal;

/// One that can be changed.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMutableComposition : AVComposition {
@private
    AVMutableCompositionInternal *_mutablePriv;
}
/// All tracks, in the order of the file.
@property (readonly, nonatomic) NSArray<AVMutableCompositionTrack *> * _Nonnull tracks;
/// The size of its pictures.
@property (nonatomic) CGSize naturalSize;
/// An empty one.
+ (nonnull instancetype)composition;
/// An empty one, with options for opening its sources.
+ (nonnull instancetype)compositionWithURLAssetInitializationOptions:(nullable NSDictionary<NSString *,id> *)URLAssetInitializationOptions API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
@end

/// Changing all tracks at once.
@interface AVMutableComposition(AVMutableCompositionCompositionLevelEditing)
/// Inserts a part of an asset. What is there moves to later.
- (BOOL)insertTimeRange:(CMTimeRange)timeRange ofAsset:(nonnull AVAsset *)asset atTime:(CMTime)startTime error:(NSError * _Nullable * _Nullable)outError API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0), visionos(1.0, 2.0));
/// Inserts a part of an asset, without making anyone wait.
- (void)insertTimeRange:(CMTimeRange)timeRange ofAsset:(nonnull AVAsset *)asset atTime:(CMTime)startTime completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_async(none)));
/// Inserts time with nothing in it.
- (void)insertEmptyTimeRange:(CMTimeRange)timeRange;
/// Takes out some time. What comes after moves to earlier.
- (void)removeTimeRange:(CMTimeRange)timeRange;
/// Lets a part take longer or shorter.
- (void)scaleTimeRange:(CMTimeRange)timeRange toDuration:(CMTime)duration;
@end

/// Adding and removing tracks.
@interface AVMutableComposition(AVMutableCompositionTrackLevelEditing)
/// Adds an empty track, with a number of its own or one that is free. Nil if the number is taken.
- (nullable AVMutableCompositionTrack *)addMutableTrackWithMediaType:(nonnull AVMediaType)mediaType preferredTrackID:(CMPersistentTrackID)preferredTrackID;
/// Takes out a track.
- (void)removeTrack:(nonnull AVCompositionTrack *)track;
/// A track that a part of another can be added to as it is, or nil.
- (nullable AVMutableCompositionTrack *)mutableTrackCompatibleWithTrack:(nonnull AVAssetTrack *)track;
@end

/// Finding its tracks.
@interface AVMutableComposition(AVMutableCompositionTrackInspection)
/// The track with a number, or nil.
- (nullable AVMutableCompositionTrack *)trackWithTrackID:(CMPersistentTrackID)trackID;
/// Finds the track with a number, without making anyone wait.
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVMutableCompositionTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tracks of a type.
- (nonnull NSArray<AVMutableCompositionTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType;
/// Finds the tracks of a type, without making anyone wait.
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVMutableCompositionTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tracks with a characteristic.
- (nonnull NSArray<AVMutableCompositionTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic;
/// Finds the tracks with a characteristic, without making anyone wait.
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVMutableCompositionTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

/// What is known at once.
@interface AVComposition(SynchronousAssetInterface)
/// The metadata of one format.
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull AVMetadataFormat)format;
/// The chapters in a language, each with its title and the other items asked for.
- (nonnull NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsWithTitleLocale:(nonnull NSLocale *)locale containingItemsWithCommonKeys:(nullable NSArray<AVMetadataKey> *)commonKeys;
/// The chapters in the language that fits a list best.
- (nonnull NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsBestMatchingPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages;
/// The choices there are for a characteristic, or nil.
- (nullable AVMediaSelectionGroup *)mediaSelectionGroupForMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic;
/// A number that no track has.
- (CMPersistentTrackID)unusedTrackID;
@end

#ifdef __cplusplus
}
#endif
