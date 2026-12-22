#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVMediaFormat.h>
#import <AVFoundation/AVAsset.h>
#import <AVFoundation/AVMovieTrack.h>

#ifdef __cplusplus
extern "C" {
#endif

extern NSString *const AVMovieReferenceRestrictionsKey API_AVAILABLE(macos(10.10), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@class AVMovieInternal;
@class AVMediaDataStorage;
@class AVMetadataItem;
@class AVMovie;
extern NSString *const AVMovieShouldSupportAliasDataReferencesKey API_AVAILABLE(macos(10.12)) API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos);

API_AVAILABLE(macos(10.10), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMovie : AVAsset <NSCopying, NSMutableCopying> {
@private
    AVMovieInternal *_movie;
}
+ (nonnull NSArray<AVFileType> *)movieTypes;
+ (nonnull instancetype)movieWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options;
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options __attribute__((objc_designated_initializer));
+ (nonnull instancetype)movieWithData:(nonnull NSData *)data options:(nullable NSDictionary<NSString *,id> *)options API_AVAILABLE(macos(10.11), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
- (nonnull instancetype)initWithData:(nonnull NSData *)data options:(nullable NSDictionary<NSString *,id> *)options __attribute__((objc_designated_initializer)) API_AVAILABLE(macos(10.11), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@property (readonly, nonatomic, nullable) NSURL *URL;
@property (readonly, nonatomic, nullable) NSData *data API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@property (readonly, nonatomic, nullable) AVMediaDataStorage *defaultMediaDataStorage API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@property (readonly, nonatomic) NSArray<AVMovieTrack *> * _Nonnull tracks;
@property (readonly, nonatomic) BOOL canContainMovieFragments;
@property (readonly, nonatomic) BOOL containsMovieFragments API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVMovieWritingOptions : NSUInteger;
typedef enum AVMovieWritingOptions AVMovieWritingOptions;

enum API_AVAILABLE(macos(10.11), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos) AVMovieWritingOptions : NSUInteger {
    AVMovieWritingAddMovieHeaderToDestination = 0,
    AVMovieWritingTruncateDestinationToMovieHeaderOnly = (1UL << 0)
};

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMovie(AVMovieMovieHeaderSupport)
- (nullable NSData *)movieHeaderWithFileType:(nonnull AVFileType)fileType error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.11), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
- (BOOL)writeMovieHeaderToURL:(nonnull NSURL *)URL fileType:(nonnull AVFileType)fileType options:(AVMovieWritingOptions)options error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.11), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
- (BOOL)isCompatibleWithFileType:(nonnull AVFileType)fileType API_AVAILABLE(macos(10.11), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@end

API_AVAILABLE(ios(13.0), macos(10.10), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMovie(AVMovieTrackInspection)
- (nullable AVMovieTrack *)trackWithTrackID:(CMPersistentTrackID)trackID API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVMovieTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nonnull NSArray<AVMovieTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVMovieTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nonnull NSArray<AVMovieTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVMovieTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@class AVAsset;
@class AVMovieTrack;
@class AVMutableMovieTrack;
@class AVMutableMovieInternal;

API_AVAILABLE(macos(10.11), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovie : AVMovie {
@private
    AVMutableMovieInternal *_mutableMovieInternal;
}
+ (nullable instancetype)movieWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError;
- (nullable instancetype)initWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError __attribute__((objc_designated_initializer));
+ (nullable instancetype)movieWithData:(nonnull NSData *)data options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError API_AVAILABLE(macos(10.11), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
- (nullable instancetype)initWithData:(nonnull NSData *)data options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError __attribute__((objc_designated_initializer));
+ (nullable instancetype)movieWithSettingsFromMovie:(nullable AVMovie *)movie options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError;
- (nullable instancetype)initWithSettingsFromMovie:(nullable AVMovie *)movie options:(nullable NSDictionary<NSString *,id> *)options error:(NSError * _Nullable * _Nullable)outError __attribute__((objc_designated_initializer));
@property (nonatomic) float preferredRate;
@property (nonatomic) float preferredVolume;
@property (nonatomic) CGAffineTransform preferredTransform;
@property (readwrite, nonatomic) CMTimeScale timescale;
@property (readonly, nonatomic) NSArray<AVMutableMovieTrack *> * _Nonnull tracks;
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovie(AVMutableMovieMovieLevelEditing)
@property (getter=isModified, nonatomic) BOOL modified;
@property (copy, nonatomic, nullable) AVMediaDataStorage *defaultMediaDataStorage;
@property (nonatomic) CMTime interleavingPeriod;
- (BOOL)insertTimeRange:(CMTimeRange)timeRange ofAsset:(nonnull AVAsset *)asset atTime:(CMTime)startTime copySampleData:(BOOL)copySampleData error:(NSError * _Nullable * _Nullable)outError;
- (void)insertEmptyTimeRange:(CMTimeRange)timeRange;
- (void)removeTimeRange:(CMTimeRange)timeRange;
- (void)scaleTimeRange:(CMTimeRange)timeRange toDuration:(CMTime)duration;
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovie(AVMutableMovieTrackLevelEditing)
- (nullable AVMutableMovieTrack *)mutableTrackCompatibleWithTrack:(nonnull AVAssetTrack *)track;
- (nullable AVMutableMovieTrack *)addMutableTrackWithMediaType:(nonnull AVMediaType)mediaType copySettingsFromTrack:(nullable AVAssetTrack *)track options:(nullable NSDictionary<NSString *,id> *)options;
- (nonnull NSArray<AVMutableMovieTrack *> *)addMutableTracksCopyingSettingsFromTracks:(nonnull NSArray<AVAssetTrack *> *)existingTracks options:(nullable NSDictionary<NSString *,id> *)options;
- (void)removeTrack:(nonnull AVMovieTrack *)track;
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovie(AVMutableMovieMetadataEditing)
@property (copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull metadata;
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovie(AVMutableMovieTrackInspection)
- (nullable AVMutableMovieTrack *)trackWithTrackID:(CMPersistentTrackID)trackID;
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVMutableMovieTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nonnull NSArray<AVMutableMovieTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType;
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVMutableMovieTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nonnull NSArray<AVMutableMovieTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic;
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVMutableMovieTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@class AVMediaDataStorageInternal;

API_AVAILABLE(macos(10.11), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMediaDataStorage : NSObject {
@private
    AVMediaDataStorageInternal *_mediaDataStorageInternal;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options __attribute__((objc_designated_initializer));
- (nullable NSURL *)URL;
@end

extern NSString *const AVFragmentedMovieContainsMovieFragmentsDidChangeNotification API_AVAILABLE(macos(10.10), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
extern NSString *const AVFragmentedMovieDurationDidChangeNotification API_AVAILABLE(macos(10.10), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
extern NSString *const AVFragmentedMovieWasDefragmentedNotification API_AVAILABLE(macos(10.10), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@class AVFragmentedMovieInternal;

API_AVAILABLE(macos(10.10), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVFragmentedMovie : AVMovie <AVFragmentMinding>
@property (readonly, nonatomic) NSArray<AVFragmentedMovieTrack *> * _Nonnull tracks;
@end

API_AVAILABLE(ios(13.0), macos(10.10), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVFragmentedMovie(AVFragmentedMovieTrackInspection)
- (nullable AVFragmentedMovieTrack *)trackWithTrackID:(CMPersistentTrackID)trackID API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVFragmentedMovieTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nonnull NSArray<AVFragmentedMovieTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVFragmentedMovieTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nonnull NSArray<AVFragmentedMovieTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVFragmentedMovieTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

API_AVAILABLE(macos(10.10), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVFragmentedMovieMinder : AVFragmentedAssetMinder
+ (nonnull instancetype)fragmentedMovieMinderWithMovie:(nonnull AVFragmentedMovie *)movie mindingInterval:(NSTimeInterval)mindingInterval;
- (nonnull instancetype)initWithMovie:(nonnull AVFragmentedMovie *)movie mindingInterval:(NSTimeInterval)mindingInterval __attribute__((objc_designated_initializer));
@property (nonatomic) NSTimeInterval mindingInterval;
@property (readonly, nonatomic) NSArray<AVFragmentedMovie *> * _Nonnull movies;
- (void)addFragmentedMovie:(nonnull AVFragmentedMovie *)movie;
- (void)removeFragmentedMovie:(nonnull AVFragmentedMovie *)movie;
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovie(SynchronousAssetInterface)
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull AVMetadataFormat)format;
- (nonnull NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsWithTitleLocale:(nonnull NSLocale *)locale containingItemsWithCommonKeys:(nullable NSArray<AVMetadataKey> *)commonKeys;
- (nonnull NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsBestMatchingPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages;
- (nullable AVMediaSelectionGroup *)mediaSelectionGroupForMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic;
- (CMPersistentTrackID)unusedTrackID;
@end

#ifdef __cplusplus
}
#endif
