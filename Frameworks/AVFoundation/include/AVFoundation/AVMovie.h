#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <AVFoundation/AVMediaFormat.h>
#import <AVFoundation/AVAsset.h>
#import <AVFoundation/AVMovieTrack.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Which other files a movie may refer to, as a number.
extern NSString *const _Nonnull AVMovieReferenceRestrictionsKey API_AVAILABLE(macos(10.10), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@class AVMovieInternal;
@class AVMediaDataStorage;
@class AVMetadataItem;
@class AVMovie;
/// Whether aliases to other files are followed.
extern NSString *const _Nonnull AVMovieShouldSupportAliasDataReferencesKey API_AVAILABLE(macos(10.12)) API_DEPRECATED("No longer supported.", ios(13.0, 27.0), watchos(6.0, 27.0), visionos(1.0, 27.0)) API_UNAVAILABLE(tvos);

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
/// All tracks, in the order of the file.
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
/// The track with a number, or nil.
- (nullable AVMovieTrack *)trackWithTrackID:(CMPersistentTrackID)trackID API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the track with a number, without making anyone wait.
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVMovieTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tracks of a type.
- (nonnull NSArray<AVMovieTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the tracks of a type, without making anyone wait.
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVMovieTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tracks with a characteristic.
- (nonnull NSArray<AVMovieTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the tracks with a characteristic, without making anyone wait.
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
/// How loud it should be played, where 1 is as it is.
@property (nonatomic) float preferredVolume;
/// How its pictures have to be turned to be upright.
@property (nonatomic) CGAffineTransform preferredTransform;
@property (readwrite, nonatomic) CMTimeScale timescale;
/// All tracks, in the order of the file.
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
/// What is known about it: its title, who made it and so on.
@property (copy, nonatomic) NSArray<AVMetadataItem *> * _Nonnull metadata;
@end

API_AVAILABLE(ios(13.0), macos(10.11), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMutableMovie(AVMutableMovieTrackInspection)
/// The track with a number, or nil.
- (nullable AVMutableMovieTrack *)trackWithTrackID:(CMPersistentTrackID)trackID;
/// Finds the track with a number, without making anyone wait.
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVMutableMovieTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tracks of a type.
- (nonnull NSArray<AVMutableMovieTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType;
/// Finds the tracks of a type, without making anyone wait.
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVMutableMovieTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tracks with a characteristic.
- (nonnull NSArray<AVMutableMovieTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic;
/// Finds the tracks with a characteristic, without making anyone wait.
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVMutableMovieTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@class AVMediaDataStorageInternal;

API_AVAILABLE(macos(10.11), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVMediaDataStorage : NSObject {
@private
    AVMediaDataStorageInternal *_mediaDataStorageInternal;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options __attribute__((objc_designated_initializer));
- (nullable NSURL *)URL;
@end

/// Sent when this has changed in a movie that is looked after: contains movie fragments.
extern NSString *const _Nonnull AVFragmentedMovieContainsMovieFragmentsDidChangeNotification API_AVAILABLE(macos(10.10), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
/// Sent when this has changed in a movie that is looked after: duration.
extern NSString *const _Nonnull AVFragmentedMovieDurationDidChangeNotification API_AVAILABLE(macos(10.10), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
/// Sent when this has changed in a movie that is looked after: was defragmented.
extern NSString *const _Nonnull AVFragmentedMovieWasDefragmentedNotification API_AVAILABLE(macos(10.10), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos);
@class AVFragmentedMovieInternal;

API_AVAILABLE(macos(10.10), ios(13.0), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVFragmentedMovie : AVMovie <AVFragmentMinding>
/// All tracks, in the order of the file.
@property (readonly, nonatomic) NSArray<AVFragmentedMovieTrack *> * _Nonnull tracks;
@end

API_AVAILABLE(ios(13.0), macos(10.10), watchos(6.0), visionos(1.0)) API_UNAVAILABLE(tvos)
@interface AVFragmentedMovie(AVFragmentedMovieTrackInspection)
/// The track with a number, or nil.
- (nullable AVFragmentedMovieTrack *)trackWithTrackID:(CMPersistentTrackID)trackID API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the track with a number, without making anyone wait.
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVFragmentedMovieTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tracks of a type.
- (nonnull NSArray<AVFragmentedMovieTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the tracks of a type, without making anyone wait.
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVFragmentedMovieTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tracks with a characteristic.
- (nonnull NSArray<AVFragmentedMovieTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the tracks with a characteristic, without making anyone wait.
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
