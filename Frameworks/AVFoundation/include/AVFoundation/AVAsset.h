#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>
#import <AVFoundation/AVAsynchronousKeyValueLoading.h>
#import <AVFoundation/AVContentKeySession.h>
#import <AVFoundation/AVMediaFormat.h>
#import <AVFoundation/AVMetadataFormat.h>
#import <AVFoundation/AVAssetVariant.h>
#import <CoreGraphics/CGAffineTransform.h>
#import <CoreMedia/CMTime.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

@class AVAssetTrack;
@class AVFragmentedAssetTrack;
@class AVMetadataItem;
@class AVMediaSelection;
@class AVCompositionTrack;
@class AVDisplayCriteria;
@class AVAssetInternal;

#ifdef __cplusplus
extern "C" {
#endif

/// Media with a time: a file, a stream, or something put together. Asking for a property may make the caller wait until it is
/// read. The methods that load don't.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVAsset : NSObject <NSCopying, AVAsynchronousKeyValueLoading> {
@private
    AVAssetInternal *_asset;
}
/// The asset at an address.
+ (nonnull instancetype)assetWithURL:(nonnull NSURL *)URL;
/// How long it is.
@property (readonly, nonatomic) CMTime duration API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// The rate it should be played at, usually 1.
@property (readonly, nonatomic) float preferredRate API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// How loud it should be played, where 1 is as it is.
@property (readonly, nonatomic) float preferredVolume API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// How its pictures have to be turned to be upright.
@property (readonly, nonatomic) CGAffineTransform preferredTransform API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// The size of its pictures. Those of each track are more exact.
@property (readonly, nonatomic) CGSize naturalSize API_DEPRECATED("No longer supported.", ios(4.0, 5.0), macos(10.7, 10.8), tvos(9.0, 9.0)) API_UNAVAILABLE(watchos, visionos);
/// What a display should be set to for it. Not offered on a Mac.
@property (readonly, nonatomic, nonnull) AVDisplayCriteria *preferredDisplayCriteria API_AVAILABLE(tvos(11.2), visionos(1.0)) API_UNAVAILABLE(ios, macos, watchos);
/// How close to the present a live stream may be played. Invalid for others.
@property (readonly, nonatomic) CMTime minimumTimeOffsetFromLive API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0), visionos(1.0));
/// The files it is made of.
@property (readonly, nonatomic, nonnull) NSArray<NSURL *> *constituentFileURLs API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

@interface AVAsset(AVAssetAsynchronousLoading)
/// Whether its duration and times are exact.
@property (readonly, nonatomic) BOOL providesPreciseDurationAndTiming API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// Stops loading what was asked for.
- (void)cancelLoading;
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAssetReferenceRestrictions : NSUInteger;
typedef enum AVAssetReferenceRestrictions AVAssetReferenceRestrictions;

/// Which other files a file may refer to.
enum AVAssetReferenceRestrictions : NSUInteger {
    /// Any.
    AVAssetReferenceRestrictionForbidNone = 0UL,
    /// No local ones from one on a server.
    AVAssetReferenceRestrictionForbidRemoteReferenceToLocal = (1UL << 0),
    /// None on a server from a local one.
    AVAssetReferenceRestrictionForbidLocalReferenceToRemote = (1UL << 1),
    /// None on another server.
    AVAssetReferenceRestrictionForbidCrossSiteReference = (1UL << 2),
    /// No local ones from a local one.
    AVAssetReferenceRestrictionForbidLocalReferenceToLocal = (1UL << 3),
    /// None at all.
    AVAssetReferenceRestrictionForbidAll = 65535UL,
    /// What holds if nothing is asked for.
    AVAssetReferenceRestrictionDefaultPolicy = AVAssetReferenceRestrictionForbidLocalReferenceToRemote
};

@interface AVAsset(AVAssetReferenceRestrictions)
/// What other files it may refer to.
@property (readonly, nonatomic) AVAssetReferenceRestrictions referenceRestrictions API_AVAILABLE(ios(5.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetTrackGroup;

@interface AVAsset(AVAssetTrackInspection)
/// All tracks, in the order of the file.
@property (readonly, nonatomic) NSArray<AVAssetTrack *> * _Nonnull tracks API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// The track with a number, or nil.
- (nullable AVAssetTrack *)trackWithTrackID:(CMPersistentTrackID)trackID API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the track with a number, without making anyone wait.
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVAssetTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tracks of a type.
- (nonnull NSArray<AVAssetTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the tracks of a type, without making anyone wait.
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVAssetTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tracks with a characteristic.
- (nonnull NSArray<AVAssetTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the tracks with a characteristic, without making anyone wait.
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVAssetTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The groups of tracks of which one is played at a time.
@property (readonly, nonatomic) NSArray<AVAssetTrackGroup *> * _Nonnull trackGroups API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@interface AVAsset(AVAssetMetadataReading)
/// When it was made, or nil.
@property (readonly, nonatomic, nullable) AVMetadataItem *creationDate API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
/// The words of the song, or nil.
@property (readonly, nonatomic, nullable) NSString *lyrics API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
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

@class AVTimedMetadataGroup;

@interface AVAsset(AVAssetChapterInspection)
/// The languages that the chapters have titles in.
@property (readonly) NSArray<NSLocale *> * _Nonnull availableChapterLocales API_AVAILABLE(ios(4.3), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// The chapters in a language, each with its title and the other items asked for.
- (nonnull NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsWithTitleLocale:(nonnull NSLocale *)locale containingItemsWithCommonKeys:(nullable NSArray<AVMetadataKey> *)commonKeys API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.3, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the chapters in a language, without making anyone wait.
- (void)loadChapterMetadataGroupsWithTitleLocale:(nonnull NSLocale *)locale containingItemsWithCommonKeys:(nonnull NSArray<AVMetadataKey> *)commonKeys completionHandler:(nonnull void (^)(NSArray<AVTimedMetadataGroup *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The chapters in the language that fits a list best.
- (nonnull NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsBestMatchingPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages API_DEPRECATED("No longer supported.", macos(10.8, 15.0), ios(6.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the chapters in the best language, without making anyone wait.
- (void)loadChapterMetadataGroupsBestMatchingPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages completionHandler:(nonnull void (^)(NSArray<AVTimedMetadataGroup *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@class AVMediaSelectionGroup;

@interface AVAsset(AVAssetMediaSelection)
/// The characteristics that there are choices for.
@property (readonly, nonatomic) NSArray<AVMediaCharacteristic> * _Nonnull availableMediaCharacteristicsWithMediaSelectionOptions API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
/// The choices there are for a characteristic, or nil.
- (nullable AVMediaSelectionGroup *)mediaSelectionGroupForMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic API_DEPRECATED("No longer supported.", macos(10.8, 15.0), ios(5.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the choices for a characteristic, without making anyone wait.
- (void)loadMediaSelectionGroupForMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(AVMediaSelectionGroup * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The choices that are made if nobody asks for others.
@property (readonly, nonatomic) AVMediaSelection * _Nonnull preferredMediaSelection API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), watchos(2.0), visionos(1.0));
/// Every combination of choices.
@property (readonly, nonatomic) NSArray<AVMediaSelection *> * _Nonnull allMediaSelections API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0), visionos(1.0));
@end

@interface AVAsset(AVAssetProtectedContent)
/// Whether it is encrypted.
@property (readonly, nonatomic) BOOL hasProtectedContent API_AVAILABLE(ios(4.2), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@interface AVAsset(AVAssetFragments)
/// Whether fragments may be added to its file.
@property (readonly, nonatomic) BOOL canContainFragments API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether its file has fragments.
@property (readonly, nonatomic) BOOL containsFragments API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// How long it is said to become with all fragments.
@property (readonly, nonatomic) CMTime overallDurationHint API_AVAILABLE(ios(10.2), macos(10.12.2), tvos(10.2), watchos(3.2), visionos(1.0));
@end

@interface AVAsset(AVAssetUsability)
/// Whether it can be played.
@property (readonly, getter=isPlayable, nonatomic) BOOL playable API_AVAILABLE(ios(4.3), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether an export session can use it.
@property (readonly, getter=isExportable, nonatomic) BOOL exportable API_AVAILABLE(ios(4.3), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether an asset reader can use it.
@property (readonly, getter=isReadable, nonatomic) BOOL readable API_AVAILABLE(ios(4.3), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Whether it can be part of a composition.
@property (readonly, getter=isComposable, nonatomic) BOOL composable API_AVAILABLE(ios(4.3), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether it can go into the photo album.
@property (readonly, getter=isCompatibleWithSavedPhotosAlbum, nonatomic) BOOL compatibleWithSavedPhotosAlbum API_AVAILABLE(ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
/// Whether it can be sent to another device. Never here.
@property (readonly, getter=isCompatibleWithAirPlayVideo, nonatomic) BOOL compatibleWithAirPlayVideo API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// Whether duration and times have to be exact, which can take longer.
extern NSString *const _Nonnull AVURLAssetPreferPreciseDurationAndTimingKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The MIME type to believe instead of what the server says.
extern NSString *const _Nonnull AVURLAssetOverrideMIMETypeKey API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
/// Which other files it may refer to, as a number.
extern NSString *const _Nonnull AVURLAssetReferenceRestrictionsKey API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// The cookies that are sent to its server.
extern NSString *const _Nonnull AVURLAssetHTTPCookiesKey API_AVAILABLE(macos(10.15), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// Whether it may be loaded over a network of this kind: cellular.
extern NSString *const _Nonnull AVURLAssetAllowsCellularAccessKey API_AVAILABLE(macos(10.15), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0));
/// Whether it may be loaded over a network of this kind: expensive network.
extern NSString *const _Nonnull AVURLAssetAllowsExpensiveNetworkAccessKey API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// Whether it may be loaded over a network of this kind: constrained network.
extern NSString *const _Nonnull AVURLAssetAllowsConstrainedNetworkAccessKey API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
/// Whether aliases to other files are followed.
extern NSString *const _Nonnull AVURLAssetShouldSupportAliasDataReferencesKey API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
/// On whose behalf its requests are made.
extern NSString *const _Nonnull AVURLAssetURLRequestAttributionKey API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The name of the program that a server is told.
extern NSString *const _Nonnull AVURLAssetHTTPUserAgentKey API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// The number of the session that it belongs to.
extern NSString *const _Nonnull AVURLAssetPrimarySessionIdentifierKey API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
/// Whether marks for all-round pictures in a file are read.
extern NSString *const _Nonnull AVURLAssetShouldParseExternalSphericalTagsKey API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
@class AVURLAssetInternal;

/// The asset at an address, which can be a file or on a server.
API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVURLAsset : AVAsset {
@private
    AVURLAssetInternal *_URLAsset;
}
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
/// The kinds of files that can be opened, as type identifiers.
+ (nonnull NSArray<AVFileType> *)audiovisualTypes API_DEPRECATED("No longer supported.", macos(10.7, 27.0), ios(5.0, 27.0), tvos(9.0, 27.0), watchos(1.0, 27.0), visionos(1.0, 27.0));
/// The kinds of files that can be opened, as MIME types.
+ (nonnull NSArray<NSString *> *)audiovisualMIMETypes API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The kinds of files that can be opened.
@property (readonly, copy, class) NSArray<UTType *> * _Nonnull audiovisualContentTypes API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
/// Whether a MIME type with its codecs can be played.
+ (BOOL)isPlayableExtendedMIMEType:(nonnull NSString *)extendedMIMEType API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
/// The asset at an address, with some of the keys that begin with AVURLAsset.
+ (nonnull instancetype)URLAssetWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options;
/// Makes the asset at an address, with some of the keys that begin with AVURLAsset.
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options __attribute__((objc_designated_initializer));
/// The address.
@property (readonly, copy, nonatomic) NSURL * _Nonnull URL;
/// The number that its requests to servers have in common.
@property (readonly, nonatomic) NSUUID * _Nonnull httpSessionIdentifier API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@end

@class AVAssetResourceLoader;

/// Loading what the address stands for.
@interface AVURLAsset(AVURLAssetURLHandling)
/// Asks a delegate for the data of addresses that nothing else can load.
@property (readonly, nonatomic, nonnull) AVAssetResourceLoader *resourceLoader API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetCache;

/// What of it is on this machine.
@interface AVURLAsset(AVURLAssetCache)
/// What of it was stored. Nil here.
@property (readonly, nonatomic, nullable) AVAssetCache *assetCache API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

/// Finding a track for a composition.
@interface AVURLAsset(AVAssetCompositionUtility)
/// A track that can be added to a track of a composition as it is, or nil.
- (nullable AVAssetTrack *)compatibleTrackForCompositionTrack:(nonnull AVCompositionTrack *)compositionTrack API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Looks for a track that can be added to a track of a composition, without making anyone wait.
- (void)findCompatibleTrackForCompositionTrack:(nonnull AVCompositionTrack *)compositionTrack completionHandler:(nonnull void (^)(AVAssetTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

/// The versions of a stream.
@interface AVURLAsset(AVAssetVariantInspection)
/// The versions a stream comes in. Empty here.
@property (readonly, nonatomic) NSArray<AVAssetVariant *> * _Nonnull variants API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

/// Dragging and pasting assets.
@interface AVURLAsset(AVURLAssetNSItemProvider) <NSItemProviderReading, NSItemProviderWriting>
@end

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface AVMediaExtensionProperties : NSObject <NSCopying>
/// Not for use: it needs more to start with.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for use: it needs more to start with.
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) NSString * _Nonnull extensionIdentifier;
@property (readonly, nonatomic) NSString * _Nonnull extensionName;
@property (readonly, nonatomic) NSString * _Nonnull containingBundleName;
@property (readonly, nonatomic) NSURL * _Nonnull extensionURL;
@property (readonly, nonatomic) NSURL * _Nonnull containingBundleURL;
@end

/// Media that extensions read.
API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface AVURLAsset(AVMediaExtension)
/// The extension that reads it. Nil, as there are none here.
@property (readonly, nonatomic, nullable) AVMediaExtensionProperties *mediaExtensionProperties;
/// The other file that an extension reads with it. Nil here.
@property (readonly, nonatomic, nullable) NSURL *sidecarURL API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

/// Sent when this has changed in an asset that is looked after: duration.
extern NSString *const _Nonnull AVAssetDurationDidChangeNotification API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Sent when this has changed in an asset that is looked after: contains fragments.
extern NSString *const _Nonnull AVAssetContainsFragmentsDidChangeNotification API_AVAILABLE(macos(10.11), ios(12.0), tvos(12.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Sent when this has changed in an asset that is looked after: was defragmented.
extern NSString *const _Nonnull AVAssetWasDefragmentedNotification API_AVAILABLE(macos(10.11), ios(12.0), tvos(12.0), visionos(1.0)) API_UNAVAILABLE(watchos);
/// Sent when this has changed in an asset that is looked after: chapter metadata groups.
extern NSString *const _Nonnull AVAssetChapterMetadataGroupsDidChangeNotification API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
/// Sent when this has changed in an asset that is looked after: media selection groups.
extern NSString *const _Nonnull AVAssetMediaSelectionGroupsDidChangeNotification API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));

/// What an asset needs to be looked after.
@protocol AVFragmentMinding
/// Whether something looks after it.
@property (readonly, getter=isAssociatedWithFragmentMinder, nonatomic) BOOL associatedWithFragmentMinder API_AVAILABLE(ios(12.0), macos(10.11), tvos(12.0), watchos(6.0), visionos(1.0));
@end

@class AVFragmentedAssetInternal;

/// An asset whose file can still get longer.
API_AVAILABLE(macos(10.11), ios(12.0), tvos(12.0), watchos(6.0), visionos(1.0))
@interface AVFragmentedAsset : AVURLAsset <AVFragmentMinding> {
@private
    AVFragmentedAssetInternal *_fragmentedAsset;
}
/// The asset at an address.
+ (nonnull instancetype)fragmentedAssetWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options;
/// All tracks, in the order of the file.
@property (readonly, nonatomic) NSArray<AVFragmentedAssetTrack *> * _Nonnull tracks API_AVAILABLE(ios(12.0), macos(10.11), tvos(12.0), watchos(6.0), visionos(1.0));
@end

/// Finding its tracks.
@interface AVFragmentedAsset(AVFragmentedAssetTrackInspection)
/// The track with a number, or nil.
- (nullable AVFragmentedAssetTrack *)trackWithTrackID:(CMPersistentTrackID)trackID API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the track with a number, without making anyone wait.
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVFragmentedAssetTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tracks of a type.
- (nonnull NSArray<AVFragmentedAssetTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the tracks of a type, without making anyone wait.
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVFragmentedAssetTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
/// The tracks with a characteristic.
- (nonnull NSArray<AVFragmentedAssetTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
/// Finds the tracks with a characteristic, without making anyone wait.
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVFragmentedAssetTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@class AVFragmentedAssetMinderInternal;

/// Looks from time to time whether assets have got longer.
API_AVAILABLE(macos(10.11), ios(12.0), tvos(12.0), watchos(6.0), visionos(1.0))
@interface AVFragmentedAssetMinder : NSObject {
@private
    AVFragmentedAssetMinderInternal *_fragmentedAssetMinder;
}
/// One that looks after an asset, with a number of seconds between two looks.
+ (nonnull instancetype)fragmentedAssetMinderWithAsset:(nonnull AVAsset<AVFragmentMinding> *)asset mindingInterval:(NSTimeInterval)mindingInterval;
/// Makes one that looks after an asset, with a number of seconds between two looks.
- (nonnull instancetype)initWithAsset:(nonnull AVAsset<AVFragmentMinding> *)asset mindingInterval:(NSTimeInterval)mindingInterval;
/// The seconds between two looks.
@property (nonatomic) NSTimeInterval mindingInterval;
/// The assets it looks after.
@property (readonly, nonatomic) NSArray<AVAsset<AVFragmentMinding> *> * _Nonnull assets;
/// Looks after one more.
- (void)addFragmentedAsset:(nonnull AVAsset<AVFragmentMinding> *)asset;
/// Looks after one no more.
- (void)removeFragmentedAsset:(nonnull AVAsset<AVFragmentMinding> *)asset;
@end

/// Whether it takes part in the exchange of keys.
@interface AVURLAsset(AVURLAssetContentKeyEligibility) <AVContentKeyRecipient>
/// Whether its samples may need a key. Never here.
@property (readonly, nonatomic) BOOL mayRequireContentKeysForMediaDataProcessing API_AVAILABLE(ios(10.3), macos(10.12.4), tvos(10.2), watchos(3.3), visionos(1.0));
@end

/// Connecting to a server in advance.
@interface AVURLAsset(AVURLAssetConnectionPrewarming)
/// Connects to a server before anything is asked for.
+ (void)setUpConnectionForURL:(nonnull NSURL *)url options:(NSDictionary<NSString *,id> * _Nullable)options completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler __attribute__((swift_name("setUpConnection(for:options:completionHandler:)"))) API_AVAILABLE(macos(27.3), ios(27.3), tvos(27.3), watchos(27.3)) API_UNAVAILABLE(visionos);
@end

#ifdef __cplusplus
}
#endif
