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

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVAsset : NSObject <NSCopying, AVAsynchronousKeyValueLoading> {
@private
    AVAssetInternal *_asset;
}
+ (nonnull instancetype)assetWithURL:(nonnull NSURL *)URL;
@property (readonly, nonatomic) CMTime duration API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) float preferredRate API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) float preferredVolume API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) CGAffineTransform preferredTransform API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) CGSize naturalSize API_DEPRECATED("No longer supported.", ios(4.0, 5.0), macos(10.7, 10.8), tvos(9.0, 9.0)) API_UNAVAILABLE(watchos, visionos);
@property (readonly, nonatomic) AVDisplayCriteria *preferredDisplayCriteria API_AVAILABLE(tvos(11.2), visionos(1.0)) API_UNAVAILABLE(ios, macos, watchos);
@property (readonly, nonatomic) CMTime minimumTimeOffsetFromLive API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0), watchos(6.0), visionos(1.0));
@property (readonly, nonatomic) NSArray<NSURL *> *constituentFileURLs API_AVAILABLE(macos(27.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

@interface AVAsset(AVAssetAsynchronousLoading)
@property (readonly, nonatomic) BOOL providesPreciseDurationAndTiming API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
- (void)cancelLoading;
@end

enum __attribute__((flag_enum)) __attribute__((enum_extensibility(open))) AVAssetReferenceRestrictions : NSUInteger;
typedef enum AVAssetReferenceRestrictions AVAssetReferenceRestrictions;

enum AVAssetReferenceRestrictions : NSUInteger {
    AVAssetReferenceRestrictionForbidNone = 0UL,
    AVAssetReferenceRestrictionForbidRemoteReferenceToLocal = (1UL << 0),
    AVAssetReferenceRestrictionForbidLocalReferenceToRemote = (1UL << 1),
    AVAssetReferenceRestrictionForbidCrossSiteReference = (1UL << 2),
    AVAssetReferenceRestrictionForbidLocalReferenceToLocal = (1UL << 3),
    AVAssetReferenceRestrictionForbidAll = 65535UL,
    AVAssetReferenceRestrictionDefaultPolicy = AVAssetReferenceRestrictionForbidLocalReferenceToRemote
};

@interface AVAsset(AVAssetReferenceRestrictions)
@property (readonly, nonatomic) AVAssetReferenceRestrictions referenceRestrictions API_AVAILABLE(ios(5.0), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetTrackGroup;

@interface AVAsset(AVAssetTrackInspection)
@property (readonly, nonatomic) NSArray<AVAssetTrack *> * _Nonnull tracks API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
- (nullable AVAssetTrack *)trackWithTrackID:(CMPersistentTrackID)trackID API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVAssetTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nonnull NSArray<AVAssetTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVAssetTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nonnull NSArray<AVAssetTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVAssetTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@property (readonly, nonatomic) NSArray<AVAssetTrackGroup *> * _Nonnull trackGroups API_AVAILABLE(ios(7.0), macos(10.9), tvos(9.0), watchos(1.0), visionos(1.0));
@end

@interface AVAsset(AVAssetMetadataReading)
@property (readonly, nonatomic, nullable) AVMetadataItem *creationDate API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic, nullable) NSString *lyrics API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) NSArray<AVMetadataItem *> * _Nonnull commonMetadata API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) NSArray<AVMetadataItem *> * _Nonnull metadata API_AVAILABLE(ios(8.0), macos(10.10), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, nonatomic) NSArray<AVMetadataFormat> * _Nonnull availableMetadataFormats API_AVAILABLE(ios(4.0), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
- (nonnull NSArray<AVMetadataItem *> *)metadataForFormat:(nonnull AVMetadataFormat)format API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadMetadataForFormat:(nonnull AVMetadataFormat)format completionHandler:(nonnull void (^)(NSArray<AVMetadataItem *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@class AVTimedMetadataGroup;

@interface AVAsset(AVAssetChapterInspection)
@property (readonly) NSArray<NSLocale *> * _Nonnull availableChapterLocales API_AVAILABLE(ios(4.3), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
- (nonnull NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsWithTitleLocale:(nonnull NSLocale *)locale containingItemsWithCommonKeys:(nullable NSArray<AVMetadataKey> *)commonKeys API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.3, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadChapterMetadataGroupsWithTitleLocale:(nonnull NSLocale *)locale containingItemsWithCommonKeys:(nonnull NSArray<AVMetadataKey> *)commonKeys completionHandler:(nonnull void (^)(NSArray<AVTimedMetadataGroup *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nonnull NSArray<AVTimedMetadataGroup *> *)chapterMetadataGroupsBestMatchingPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages API_DEPRECATED("No longer supported.", macos(10.8, 15.0), ios(6.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadChapterMetadataGroupsBestMatchingPreferredLanguages:(nonnull NSArray<NSString *> *)preferredLanguages completionHandler:(nonnull void (^)(NSArray<AVTimedMetadataGroup *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@class AVMediaSelectionGroup;

@interface AVAsset(AVAssetMediaSelection)
@property (readonly, nonatomic) NSArray<AVMediaCharacteristic> * _Nonnull availableMediaCharacteristicsWithMediaSelectionOptions API_AVAILABLE(ios(5.0), macos(10.8), tvos(9.0), watchos(1.0), visionos(1.0));
- (nullable AVMediaSelectionGroup *)mediaSelectionGroupForMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic API_DEPRECATED("No longer supported.", macos(10.8, 15.0), ios(5.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadMediaSelectionGroupForMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(AVMediaSelectionGroup * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@property (readonly, nonatomic) AVMediaSelection * _Nonnull preferredMediaSelection API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), watchos(2.0), visionos(1.0));
@property (readonly, nonatomic) NSArray<AVMediaSelection *> * _Nonnull allMediaSelections API_AVAILABLE(ios(11.0), macos(10.13), tvos(11.0), watchos(4.0), visionos(1.0));
@end

@interface AVAsset(AVAssetProtectedContent)
@property (readonly, nonatomic) BOOL hasProtectedContent API_AVAILABLE(ios(4.2), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@interface AVAsset(AVAssetFragments)
@property (readonly, nonatomic) BOOL canContainFragments API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) BOOL containsFragments API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, nonatomic) CMTime overallDurationHint API_AVAILABLE(ios(10.2), macos(10.12.2), tvos(10.2), watchos(3.2), visionos(1.0));
@end

@interface AVAsset(AVAssetUsability)
@property (readonly, getter=isPlayable, nonatomic) BOOL playable API_AVAILABLE(ios(4.3), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, getter=isExportable, nonatomic) BOOL exportable API_AVAILABLE(ios(4.3), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, getter=isReadable, nonatomic) BOOL readable API_AVAILABLE(ios(4.3), macos(10.7), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@property (readonly, getter=isComposable, nonatomic) BOOL composable API_AVAILABLE(ios(4.3), macos(10.7), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, getter=isCompatibleWithSavedPhotosAlbum, nonatomic) BOOL compatibleWithSavedPhotosAlbum API_AVAILABLE(ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(macos, watchos);
@property (readonly, getter=isCompatibleWithAirPlayVideo, nonatomic) BOOL compatibleWithAirPlayVideo API_AVAILABLE(ios(9.0), macos(10.11), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

extern NSString *const _Nonnull AVURLAssetPreferPreciseDurationAndTimingKey API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0));
extern NSString *const _Nonnull AVURLAssetOverrideMIMETypeKey API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0), watchos(10.0), visionos(1.0));
extern NSString *const AVURLAssetReferenceRestrictionsKey API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const _Nonnull AVURLAssetHTTPCookiesKey API_AVAILABLE(macos(10.15), ios(8.0), tvos(9.0), watchos(1.0), visionos(1.0));
extern NSString *const _Nonnull AVURLAssetAllowsCellularAccessKey API_AVAILABLE(macos(10.15), ios(10.0), tvos(10.0), watchos(3.0), visionos(1.0));
extern NSString *const _Nonnull AVURLAssetAllowsExpensiveNetworkAccessKey API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
extern NSString *const _Nonnull AVURLAssetAllowsConstrainedNetworkAccessKey API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0), watchos(6.0), visionos(1.0));
extern NSString *const AVURLAssetShouldSupportAliasDataReferencesKey API_AVAILABLE(macos(10.10)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
extern NSString *const _Nonnull AVURLAssetURLRequestAttributionKey API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
extern NSString *const _Nonnull AVURLAssetHTTPUserAgentKey API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
extern NSString *const _Nonnull AVURLAssetPrimarySessionIdentifierKey API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0), watchos(9.0), visionos(1.0));
extern NSString *const _Nonnull AVURLAssetShouldParseExternalSphericalTagsKey API_AVAILABLE(macos(26.0), ios(26.0), visionos(26.0)) API_UNAVAILABLE(tvos, watchos);
@class AVURLAssetInternal;

API_AVAILABLE(macos(10.7), ios(4.0), tvos(9.0), watchos(1.0), visionos(1.0))
@interface AVURLAsset : AVAsset {
@private
    AVURLAssetInternal *_URLAsset;
}
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
+ (nonnull NSArray<AVFileType> *)audiovisualTypes API_DEPRECATED("No longer supported.", macos(10.7, 27.0), ios(5.0, 27.0), tvos(9.0, 27.0), watchos(1.0, 27.0), visionos(1.0, 27.0));
+ (nonnull NSArray<NSString *> *)audiovisualMIMETypes API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
@property (readonly, copy, class) NSArray<UTType *> * _Nonnull audiovisualContentTypes API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), watchos(26.0), visionos(26.0));
+ (BOOL)isPlayableExtendedMIMEType:(nonnull NSString *)extendedMIMEType API_AVAILABLE(macos(10.7), ios(5.0), tvos(9.0), watchos(1.0), visionos(1.0));
+ (nonnull instancetype)URLAssetWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options;
- (nonnull instancetype)initWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options __attribute__((objc_designated_initializer));
@property (readonly, copy, nonatomic) NSURL * _Nonnull URL;
@property (readonly, nonatomic) NSUUID * _Nonnull httpSessionIdentifier API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0), watchos(9.0), visionos(1.0));
@end

@class AVAssetResourceLoader;

@interface AVURLAsset(AVURLAssetURLHandling)
@property (readonly, nonatomic) AVAssetResourceLoader *resourceLoader API_AVAILABLE(ios(6.0), macos(10.9), tvos(9.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@class AVAssetCache;

@interface AVURLAsset(AVURLAssetCache)
@property (readonly, nonatomic, nullable) AVAssetCache *assetCache API_AVAILABLE(ios(10.0), macos(10.12), tvos(10.0), visionos(1.0)) API_UNAVAILABLE(watchos);
@end

@interface AVURLAsset(AVAssetCompositionUtility)
- (nullable AVAssetTrack *)compatibleTrackForCompositionTrack:(nonnull AVCompositionTrack *)compositionTrack API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)findCompatibleTrackForCompositionTrack:(nonnull AVCompositionTrack *)compositionTrack completionHandler:(nonnull void (^)(AVAssetTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@interface AVURLAsset(AVAssetVariantInspection)
@property (readonly, nonatomic) NSArray<AVAssetVariant *> * _Nonnull variants API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@interface AVURLAsset(AVURLAssetNSItemProvider) <NSItemProviderReading, NSItemProviderWriting>
@end

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface AVMediaExtensionProperties : NSObject <NSCopying>
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@property (readonly, nonatomic) NSString * _Nonnull extensionIdentifier;
@property (readonly, nonatomic) NSString * _Nonnull extensionName;
@property (readonly, nonatomic) NSString * _Nonnull containingBundleName;
@property (readonly, nonatomic) NSURL * _Nonnull extensionURL;
@property (readonly, nonatomic) NSURL * _Nonnull containingBundleURL;
@end

API_AVAILABLE(macos(15.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface AVURLAsset(AVMediaExtension)
@property (readonly, nonatomic, nullable) AVMediaExtensionProperties *mediaExtensionProperties;
@property (readonly, nonatomic, nullable) NSURL *sidecarURL API_AVAILABLE(macos(26.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos) NS_SWIFT_UNAVAILABLE("Not available in Swift.");
@end

extern NSString *const _Nonnull AVAssetDurationDidChangeNotification API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
extern NSString *const AVAssetContainsFragmentsDidChangeNotification API_AVAILABLE(macos(10.11), ios(12.0), tvos(12.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const AVAssetWasDefragmentedNotification API_AVAILABLE(macos(10.11), ios(12.0), tvos(12.0), visionos(1.0)) API_UNAVAILABLE(watchos);
extern NSString *const _Nonnull AVAssetChapterMetadataGroupsDidChangeNotification API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));
extern NSString *const _Nonnull AVAssetMediaSelectionGroupsDidChangeNotification API_AVAILABLE(macos(10.11), ios(9.0), tvos(9.0), watchos(2.0), visionos(1.0));

@protocol AVFragmentMinding
@property (readonly, getter=isAssociatedWithFragmentMinder, nonatomic) BOOL associatedWithFragmentMinder API_AVAILABLE(ios(12.0), macos(10.11), tvos(12.0), watchos(6.0), visionos(1.0));
@end

@class AVFragmentedAssetInternal;

API_AVAILABLE(macos(10.11), ios(12.0), tvos(12.0), watchos(6.0), visionos(1.0))
@interface AVFragmentedAsset : AVURLAsset <AVFragmentMinding> {
@private
    AVFragmentedAssetInternal *_fragmentedAsset;
}
+ (nonnull instancetype)fragmentedAssetWithURL:(nonnull NSURL *)URL options:(nullable NSDictionary<NSString *,id> *)options;
@property (readonly, nonatomic) NSArray<AVFragmentedAssetTrack *> * _Nonnull tracks API_AVAILABLE(ios(12.0), macos(10.11), tvos(12.0), watchos(6.0), visionos(1.0));
@end

@interface AVFragmentedAsset(AVFragmentedAssetTrackInspection)
- (nullable AVFragmentedAssetTrack *)trackWithTrackID:(CMPersistentTrackID)trackID API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadTrackWithTrackID:(CMPersistentTrackID)trackID completionHandler:(nonnull void (^)(AVFragmentedAssetTrack * _Nullable_result __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nonnull NSArray<AVFragmentedAssetTrack *> *)tracksWithMediaType:(nonnull AVMediaType)mediaType API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadTracksWithMediaType:(nonnull AVMediaType)mediaType completionHandler:(nonnull void (^)(NSArray<AVFragmentedAssetTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
- (nonnull NSArray<AVFragmentedAssetTrack *> *)tracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic API_DEPRECATED("No longer supported.", macos(10.7, 15.0), ios(4.0, 18.0), tvos(9.0, 18.0), watchos(1.0, 11.0)) API_UNAVAILABLE(visionos);
- (void)loadTracksWithMediaCharacteristic:(nonnull AVMediaCharacteristic)mediaCharacteristic completionHandler:(nonnull void (^)(NSArray<AVFragmentedAssetTrack *> * _Nullable __strong, NSError * _Nullable))completionHandler API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0), watchos(8.0), visionos(1.0));
@end

@class AVFragmentedAssetMinderInternal;

API_AVAILABLE(macos(10.11), ios(12.0), tvos(12.0), watchos(6.0), visionos(1.0))
@interface AVFragmentedAssetMinder : NSObject {
@private
    AVFragmentedAssetMinderInternal *_fragmentedAssetMinder;
}
+ (nonnull instancetype)fragmentedAssetMinderWithAsset:(nonnull AVAsset<AVFragmentMinding> *)asset mindingInterval:(NSTimeInterval)mindingInterval;
- (nonnull instancetype)initWithAsset:(nonnull AVAsset<AVFragmentMinding> *)asset mindingInterval:(NSTimeInterval)mindingInterval;
@property (nonatomic) NSTimeInterval mindingInterval;
@property (readonly, nonatomic) NSArray<AVAsset<AVFragmentMinding> *> * _Nonnull assets;
- (void)addFragmentedAsset:(nonnull AVAsset<AVFragmentMinding> *)asset;
- (void)removeFragmentedAsset:(nonnull AVAsset<AVFragmentMinding> *)asset;
@end

@interface AVURLAsset(AVURLAssetContentKeyEligibility) <AVContentKeyRecipient>
@property (readonly, nonatomic) BOOL mayRequireContentKeysForMediaDataProcessing API_AVAILABLE(ios(10.3), macos(10.12.4), tvos(10.2), watchos(3.3), visionos(1.0));
@end

@interface AVURLAsset(AVURLAssetConnectionPrewarming)
+ (void)setUpConnectionForURL:(nonnull NSURL *)url options:(NSDictionary<NSString *,id> * _Nullable)options completionHandler:(void (^ _Nullable)(NSError * _Nullable))completionHandler __attribute__((swift_name("setUpConnection(for:options:completionHandler:)"))) API_AVAILABLE(macos(27.3), ios(27.3), tvos(27.3), watchos(27.3)) API_UNAVAILABLE(visionos);
@end

#ifdef __cplusplus
}
#endif
