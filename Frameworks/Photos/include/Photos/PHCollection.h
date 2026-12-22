#pragma once
#include <os/availability.h>
#import <Photos/PHObject.h>
#import <Photos/PHFetchResult.h>
#import <Photos/PhotosTypes.h>

@class PHCollectionList;
@class PHFetchResult<__covariant ObjectType>;
@class PHFetchOptions;
@class CLLocation;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(8), tvos(10))
@interface PHCollection : PHObject
@property (readonly, assign, nonatomic) BOOL canContainAssets API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
@property (readonly, assign, nonatomic) BOOL canContainCollections API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
@property (readonly, nonatomic, strong, nullable) NSString *localizedTitle API_AVAILABLE(ios(8.0), macos(10.13), tvos(10.0));
@property (readonly, nonatomic, strong, nullable) NSDate *modificationDate API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0));
- (BOOL)canPerformEditOperation:(PHCollectionEditOperation)anOperation API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nonnull PHFetchResult<PHCollection *> *)fetchCollectionsInCollectionList:(nonnull PHCollectionList *)collectionList options:(nullable PHFetchOptions *)options API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nonnull PHFetchResult<PHCollection *> *)fetchTopLevelUserCollectionsWithOptions:(nullable PHFetchOptions *)options API_AVAILABLE(macos(10.15), ios(8), tvos(10));
@end

#ifdef __cplusplus
}
#endif

#import <Photos/PHAssetCollection.h>
#import <Photos/PHCollectionList.h>
