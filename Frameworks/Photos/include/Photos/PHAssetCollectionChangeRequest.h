#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Photos/PHChangeRequest.h>
#import <Photos/PHFetchResult.h>

@class PHAsset;
@class PHAssetCollection;
@class PHObjectPlaceholder;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(8), tvos(10))
@interface PHAssetCollectionChangeRequest : PHChangeRequest
+ (nonnull instancetype)creationRequestForAssetCollectionWithTitle:(nonnull NSString *)title API_AVAILABLE(macos(10.15), ios(8), tvos(10));
@property (readonly, nonatomic, strong) PHObjectPlaceholder * _Nonnull placeholderForCreatedAssetCollection;
+ (void)deleteAssetCollections:(nonnull id<NSFastEnumeration>)assetCollections API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nullable instancetype)changeRequestForAssetCollection:(nonnull PHAssetCollection *)assetCollection API_AVAILABLE(macos(10.15), ios(8), tvos(10));
+ (nullable instancetype)changeRequestForAssetCollection:(nonnull PHAssetCollection *)assetCollection assets:(nullable PHFetchResult<PHAsset *> *)assets API_AVAILABLE(macos(10.15), ios(8), tvos(10));
@property (readwrite, nonatomic, strong) NSString * _Nonnull title;
- (void)addAssets:(nonnull id<NSFastEnumeration>)assets API_AVAILABLE(macos(10.15), ios(8), tvos(10));
- (void)insertAssets:(nonnull id<NSFastEnumeration>)assets atIndexes:(nonnull NSIndexSet *)indexes API_AVAILABLE(macos(10.15), ios(8), tvos(10));
- (void)removeAssets:(nonnull id<NSFastEnumeration>)assets API_AVAILABLE(macos(10.15), ios(8), tvos(10));
- (void)removeAssetsAtIndexes:(nonnull NSIndexSet *)indexes API_AVAILABLE(macos(10.15), ios(8), tvos(10));
- (void)replaceAssetsAtIndexes:(nonnull NSIndexSet *)indexes withAssets:(nonnull id<NSFastEnumeration>)assets API_AVAILABLE(macos(10.15), ios(8), tvos(10));
- (void)moveAssetsAtIndexes:(nonnull NSIndexSet *)fromIndexes toIndex:(NSUInteger)toIndex API_AVAILABLE(macos(10.15), ios(8), tvos(10));
@end

#ifdef __cplusplus
}
#endif
