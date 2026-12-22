#pragma once
#include <os/availability.h>
#import <Photos/PHCollection.h>
#import <Photos/PhotosTypes.h>

@class PHAsset;
@class PHCollectionList;
@class PHFetchResult<__covariant ObjectType>;
@class PHFetchOptions;
@class CLLocation;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(8), tvos(10))
@interface PHAssetCollection : PHCollection
@property (readonly, assign, nonatomic) PHAssetCollectionType assetCollectionType API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
@property (readonly, assign, nonatomic) PHAssetCollectionSubtype assetCollectionSubtype API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
@property (readonly, assign, nonatomic) NSUInteger estimatedAssetCount API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
@property (readonly, nonatomic, strong, nullable) NSDate *startDate API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
@property (readonly, nonatomic, strong, nullable) NSDate *endDate API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
@property (readonly, nonatomic, strong, nullable) CLLocation *approximateLocation API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
@property (readonly, nonatomic, strong) NSArray<NSString *> * _Nonnull localizedLocationNames API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
+ (nonnull PHFetchResult<PHAssetCollection *> *)fetchAssetCollectionsWithLocalIdentifiers:(nonnull NSArray<NSString *> *)identifiers options:(nullable PHFetchOptions *)options API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nonnull PHFetchResult<PHAssetCollection *> *)fetchAssetCollectionsWithType:(PHAssetCollectionType)type subtype:(PHAssetCollectionSubtype)subtype options:(nullable PHFetchOptions *)options API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nonnull PHFetchResult<PHAssetCollection *> *)fetchAssetCollectionsContainingAsset:(nonnull PHAsset *)asset withType:(PHAssetCollectionType)type options:(nullable PHFetchOptions *)options API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nonnull PHFetchResult<PHAssetCollection *> *)fetchAssetCollectionsWithALAssetGroupURLs:(nonnull NSArray<NSURL *> *)assetGroupURLs options:(nullable PHFetchOptions *)options API_DEPRECATED("No longer supported.", ios(8, 16), tvos(10, 16), macos(10.15, 13));
+ (nonnull PHFetchResult<PHAssetCollection *> *)fetchMomentsInMomentList:(nonnull PHCollectionList *)momentList options:(nullable PHFetchOptions *)options API_DEPRECATED("No longer supported.", ios(8, 13), tvos(10, 13)) API_UNAVAILABLE(macos);
+ (nonnull PHFetchResult<PHAssetCollection *> *)fetchMomentsWithOptions:(nullable PHFetchOptions *)options API_DEPRECATED("No longer supported.", ios(8, 13), tvos(10, 13)) API_UNAVAILABLE(macos);
+ (nonnull PHAssetCollection *)transientAssetCollectionWithAssets:(nonnull NSArray<PHAsset *> *)assets title:(nullable NSString *)title API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nonnull PHAssetCollection *)transientAssetCollectionWithAssetFetchResult:(nonnull PHFetchResult<PHAsset *> *)fetchResult title:(nullable NSString *)title API_AVAILABLE(macos(10.15), ios(8), tvos(10));
@end

#ifdef __cplusplus
}
#endif
