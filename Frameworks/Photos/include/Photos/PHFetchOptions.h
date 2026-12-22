#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Photos/PhotosTypes.h>

@class PHObject;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.13), ios(8), tvos(10))
@interface PHFetchOptions : NSObject <NSCopying>
@property (nonatomic, strong, nullable) NSPredicate *predicate;
@property (nonatomic, strong, nullable) NSArray<NSSortDescriptor *> *sortDescriptors;
@property (assign, nonatomic) BOOL includeHiddenAssets;
@property (assign, nonatomic) BOOL includeAllBurstAssets API_AVAILABLE(ios(8.0), macos(10.15), tvos(10.0));
@property (assign, nonatomic) PHAssetSourceType includeAssetSourceTypes API_AVAILABLE(ios(9.0), macos(10.13), tvos(10.0));
@property (assign, readwrite, nonatomic) NSUInteger fetchLimit API_AVAILABLE(ios(9.0), macos(10.13), tvos(10.0));
@property (assign, nonatomic) BOOL wantsIncrementalChangeDetails;
@property (assign, nonatomic) BOOL prefetchAssetExtendedMetadata API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
@end

#ifdef __cplusplus
}
#endif
