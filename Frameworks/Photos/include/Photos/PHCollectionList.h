#pragma once
#include <os/availability.h>
#import <Photos/PHCollection.h>
#import <Photos/PhotosTypes.h>

@class PHAssetCollection;
@class PHFetchResult<__covariant ObjectType>;
@class PHFetchOptions;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(8), tvos(10))
@interface PHCollectionList : PHCollection
@property (readonly, assign, nonatomic) PHCollectionListType collectionListType API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
@property (readonly, assign, nonatomic) PHCollectionListSubtype collectionListSubtype API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
@property (readonly, nonatomic, strong, nullable) NSDate *startDate API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
@property (readonly, nonatomic, strong, nullable) NSDate *endDate API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
@property (readonly, nonatomic, strong) NSArray<NSString *> * _Nonnull localizedLocationNames API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
+ (nonnull PHFetchResult<PHCollectionList *> *)fetchCollectionListsContainingCollection:(nonnull PHCollection *)collection options:(nullable PHFetchOptions *)options API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nonnull PHFetchResult<PHCollectionList *> *)fetchCollectionListsWithLocalIdentifiers:(nonnull NSArray<NSString *> *)identifiers options:(nullable PHFetchOptions *)options API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nonnull PHFetchResult<PHCollectionList *> *)fetchCollectionListsWithType:(PHCollectionListType)collectionListType subtype:(PHCollectionListSubtype)subtype options:(nullable PHFetchOptions *)options API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nonnull PHFetchResult<PHCollectionList *> *)fetchMomentListsWithSubtype:(PHCollectionListSubtype)momentListSubtype containingMoment:(nonnull PHAssetCollection *)moment options:(nullable PHFetchOptions *)options API_DEPRECATED("No longer supported.", ios(8, 13), tvos(10, 13)) API_UNAVAILABLE(macos);
+ (nonnull PHFetchResult<PHCollectionList *> *)fetchMomentListsWithSubtype:(PHCollectionListSubtype)momentListSubtype options:(nullable PHFetchOptions *)options API_DEPRECATED("No longer supported.", ios(8, 13), tvos(10, 13)) API_UNAVAILABLE(macos);
+ (nonnull PHCollectionList *)transientCollectionListWithCollections:(nonnull NSArray<PHCollection *> *)collections title:(nullable NSString *)title API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nonnull PHCollectionList *)transientCollectionListWithCollectionsFetchResult:(nonnull PHFetchResult<PHCollection *> *)fetchResult title:(nullable NSString *)title API_AVAILABLE(macos(10.15), ios(8), tvos(10));
@end

#ifdef __cplusplus
}
#endif
