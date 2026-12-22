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

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVComposition : AVAsset <NSMutableCopying> {
@private
    AVCompositionInternal *_priv;
}
@property (readonly, nonatomic) NSArray<AVCompositionTrack *> * _Nonnull tracks;
@property (readonly, nonatomic) CGSize naturalSize;
@property (readonly, copy, nonatomic) NSDictionary<NSString *,id> * _Nonnull URLAssetInitializationOptions API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), watchos(2.0), visionos(1.0));
@end

@interface AVComposition(AVCompositionTrackInspection)
- (nullable AVCompositionTrack *)trackWithTrackID:(CMPersistentTrackID)trackID;
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVCompositionTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nonnull NSArray<AVCompositionTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType;
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVCompositionTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nonnull NSArray<AVCompositionTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic;
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVCompositionTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@class AVMutableCompositionInternal;

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVMutableComposition : AVComposition {
@private
    AVMutableCompositionInternal *_mutablePriv;
}
@property (readonly, nonatomic) NSArray<AVMutableCompositionTrack *> * _Nonnull tracks;
@property (nonatomic) CGSize naturalSize;
+ (nonnull instancetype)composition;
+ (nonnull instancetype)compositionWithURLAssetInitializationOptions:(nullable NSDictionary<NSString *,id> *)URLAssetInitializationOptions API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
@end

@interface AVMutableComposition(AVMutableCompositionCompositionLevelEditing)
- (BOOL)insertTimeRange:(CMTimeRange)timeRange ofAsset:(nonnull AVAsset *)asset atTime:(CMTime)startTime error:(NSError * _Nullable * _Nullable)outError API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0), visionos(1.0, 2.0));
- (void)insertTimeRange:(CMTimeRange)timeRange ofAsset:(nonnull AVAsset *)asset atTime:(CMTime)startTime completionHandler:(nonnull void (^)(NSError * _Nullable))completionHandler __attribute__((swift_async(none)));
- (void)insertEmptyTimeRange:(CMTimeRange)timeRange;
- (void)removeTimeRange:(CMTimeRange)timeRange;
- (void)scaleTimeRange:(CMTimeRange)timeRange toDuration:(CMTime)duration;
@end

@interface AVMutableComposition(AVMutableCompositionTrackLevelEditing)
- (nullable AVMutableCompositionTrack *)addMutableTrackWithMediaType:(nonnull AVMediaType)mediaType preferredTrackID:(CMPersistentTrackID)preferredTrackID;
- (void)removeTrack:(nonnull AVCompositionTrack *)track;
- (nullable AVMutableCompositionTrack *)mutableTrackCompatibleWithTrack:(nonnull AVAssetTrack *)track;
@end

@interface AVMutableComposition(AVMutableCompositionTrackInspection)
- (nullable AVMutableCompositionTrack *)trackWithTrackID:(CMPersistentTrackID)trackID;
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVMutableCompositionTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nonnull NSArray<AVMutableCompositionTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType;
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVMutableCompositionTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nonnull NSArray<AVMutableCompositionTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic;
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVMutableCompositionTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@interface AVComposition(SynchronousAssetInterface)
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull AVMetadataFormat)format;
- (nonnull NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsWithTitleLocale:(nonnull NSLocale *)locale containingItemsWithCommonKeys:(nullable NSArray<AVMetadataKey> *)commonKeys;
- (nonnull NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsBestMatchingPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages;
- (nullable AVMediaSelectionGroup *)mediaSelectionGroupForMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic;
- (CMPersistentTrackID)unusedTrackID;
@end

#ifdef __cplusplus
}
#endif
