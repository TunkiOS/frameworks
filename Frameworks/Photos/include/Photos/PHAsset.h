#pragma once
#include <os/availability.h>
#import <Photos/PHObject.h>
#import <Photos/PhotosTypes.h>
#import <Photos/PHFetchResult.h>
#import <Photos/PHPhotoLibrary.h>
#import <ImageIO/ImageIO.h>
#import <CoreLocation/CLLocation.h>

@class UTType;
@class PHFetchOptions;
@class PHAssetCollection;
@class PHAssetExtendedMetadata;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(8), tvos(10))
@interface PHAsset : PHObject
@property (readonly, assign, nonatomic) PHAssetPlaybackStyle playbackStyle API_AVAILABLE(ios(11.0), macos(10.15), tvos(11.0));
@property (readonly, assign, nonatomic) PHAssetPlaybackVariation playbackVariation API_AVAILABLE(ios(11.0), macos(10.15), tvos(11.0));
@property (readonly, assign, nonatomic) PHAssetMediaType mediaType;
@property (readonly, assign, nonatomic) PHAssetMediaSubtype mediaSubtypes;
@property (readonly, copy, nonatomic) UTType * _Nonnull contentType API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0));
@property (readonly, assign, nonatomic) NSUInteger pixelWidth;
@property (readonly, assign, nonatomic) NSUInteger pixelHeight;
@property (readonly, nonatomic, strong, nullable) NSDate *creationDate;
@property (readonly, nonatomic, strong, nullable) NSDate *modificationDate;
@property (readonly, nonatomic, strong, nullable) NSDate *addedDate API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0));
@property (readonly, nonatomic, strong, nullable) CLLocation *location;
@property (readonly, assign, nonatomic) NSTimeInterval duration;
@property (readonly, getter=isHidden, assign, nonatomic) BOOL hidden;
@property (readonly, getter=isFavorite, assign, nonatomic) BOOL favorite;
@property (readonly, assign, nonatomic) PHAssetRating rating API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
@property (readonly, getter=isSyncFailureHidden, assign, nonatomic) BOOL syncFailureHidden API_DEPRECATED("No longer supported.", macos(10.14, 10.15)) API_UNAVAILABLE(ios, tvos, watchos);
@property (readonly, nonatomic, strong, nullable) NSString *burstIdentifier API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
@property (readonly, assign, nonatomic) PHAssetBurstSelectionType burstSelectionTypes API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
@property (readonly, assign, nonatomic) BOOL representsBurst API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
@property (readonly, assign, nonatomic) PHAssetSourceType sourceType API_AVAILABLE(ios(9.0), macos(10.13), tvos(10.0));
@property (readonly, assign, nonatomic) BOOL hasAdjustments API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@property (readonly, copy, nonatomic, nullable) NSString *adjustmentFormatIdentifier API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@property (readonly, assign, nonatomic) PHOriginalResourceChoice originalResourceChoice API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
@property (readonly, strong) PHAssetExtendedMetadata * _Nonnull extendedMetadata API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
@property (readonly, assign, nonatomic) PHAssetAdjustmentsState adjustmentsState API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0));
@property (readonly, nonatomic, strong, nullable) NSDate *adjustmentTimestamp API_AVAILABLE(ios(18.0), macos(15.0), tvos(18.0), visionos(2.0));
- (BOOL)canPerformEditOperation:(PHAssetEditOperation)editOperation API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nonnull PHFetchResult<PHAsset *> *)fetchAssetsInAssetCollection:(nonnull PHAssetCollection *)assetCollection options:(nullable PHFetchOptions *)options API_AVAILABLE(macos(10.13), ios(8), tvos(10));
+ (nonnull PHFetchResult<PHAsset *> *)fetchAssetsWithLocalIdentifiers:(nonnull NSArray<NSString *> *)identifiers options:(nullable PHFetchOptions *)options API_AVAILABLE(macos(10.13), ios(8), tvos(10));
+ (nullable PHFetchResult<PHAsset *> *)fetchKeyAssetsInAssetCollection:(nonnull PHAssetCollection *)assetCollection options:(nullable PHFetchOptions *)options API_AVAILABLE(macos(10.13), ios(8), tvos(10));
+ (nonnull PHFetchResult<PHAsset *> *)fetchAssetsWithBurstIdentifier:(nonnull NSString *)burstIdentifier options:(nullable PHFetchOptions *)options API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nonnull PHFetchResult<PHAsset *> *)fetchAssetsWithOptions:(nullable PHFetchOptions *)options API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nonnull PHFetchResult<PHAsset *> *)fetchAssetsWithMediaType:(PHAssetMediaType)mediaType options:(nullable PHFetchOptions *)options API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nonnull PHFetchResult<PHAsset *> *)fetchAssetsWithALAssetURLs:(nonnull NSArray<NSURL *> *)assetURLs options:(nullable PHFetchOptions *)options API_DEPRECATED("No longer supported.", ios(8, 11), tvos(8, 11)) API_UNAVAILABLE(macos);
@end

#ifdef __cplusplus
}
#endif
