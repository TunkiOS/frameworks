#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Photos/PHChangeRequest.h>
#import <Photos/PHFetchResult.h>

@class PHCollection;
@class PHCollectionList;
@class PHObjectPlaceholder;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(8), tvos(10))
@interface PHCollectionListChangeRequest : PHChangeRequest
+ (nonnull instancetype)creationRequestForCollectionListWithTitle:(nonnull NSString *)title API_AVAILABLE(macos(10.15), ios(8), tvos(10));
@property (readonly, nonatomic, strong) PHObjectPlaceholder * _Nonnull placeholderForCreatedCollectionList;
+ (void)deleteCollectionLists:(nonnull id<NSFastEnumeration>)collectionLists API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nullable instancetype)changeRequestForCollectionList:(nonnull PHCollectionList *)collectionList API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nullable instancetype)changeRequestForCollectionList:(nonnull PHCollectionList *)collectionList childCollections:(nonnull PHFetchResult<__kindof PHCollection *> *)childCollections API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nullable instancetype)changeRequestForTopLevelCollectionListUserCollections:(nonnull PHFetchResult<__kindof PHCollection *> *)childCollections API_AVAILABLE(macos(11), ios(14.2), tvos(14));
@property (readwrite, nonatomic, strong) NSString * _Nonnull title;
- (void)addChildCollections:(nonnull id<NSFastEnumeration>)collections API_AVAILABLE(macos(10.15), ios(8), tvos(10));
- (void)insertChildCollections:(nonnull id<NSFastEnumeration>)collections atIndexes:(nonnull NSIndexSet *)indexes API_AVAILABLE(macos(10.15), ios(8), tvos(10));
- (void)removeChildCollections:(nonnull id<NSFastEnumeration>)collections API_AVAILABLE(macos(10.15), ios(8), tvos(10));
- (void)removeChildCollectionsAtIndexes:(nonnull NSIndexSet *)indexes API_AVAILABLE(macos(10.15), ios(8), tvos(10));
- (void)replaceChildCollectionsAtIndexes:(nonnull NSIndexSet *)indexes withChildCollections:(nonnull id<NSFastEnumeration>)collections API_AVAILABLE(macos(10.15), ios(8), tvos(10));
- (void)moveChildCollectionsAtIndexes:(nonnull NSIndexSet *)indexes toIndex:(NSUInteger)toIndex API_AVAILABLE(macos(10.15), ios(8), tvos(10));
@end

#ifdef __cplusplus
}
#endif
