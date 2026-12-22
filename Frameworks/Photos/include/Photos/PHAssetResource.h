#pragma once
#include <os/availability.h>
#import <Photos/PhotosTypes.h>

@class PHAsset;
@class PHAssetResourceUploadJob;
@class PHLivePhoto;
@class UTType;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(macos(10.15), ios(9), tvos(10))
@interface PHAssetResource : NSObject
@property (readonly, assign, nonatomic) PHAssetResourceType type;
@property (readonly, copy, nonatomic) NSString * _Nonnull assetLocalIdentifier;
@property (readonly, copy, nonatomic) NSString * _Nonnull originalFilename API_DEPRECATED("No longer supported.", ios(9.0, 27.0), macos(10.15, 27.0), tvos(10.0, 27.0), visionos(1.0, 27.0));
@property (readonly, copy, nonatomic, nullable) NSString *filename API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
@property (readonly, copy, nonatomic) UTType * _Nonnull contentType API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0));
@property (readonly, copy, nonatomic) NSString * _Nonnull uniformTypeIdentifier API_DEPRECATED("No longer supported.", ios(9.0, 100000.0), macos(10.15, 100000.0), tvos(10.0, 100000.0), visionos(1.0, 100000.0));
@property (readonly, assign, nonatomic) NSInteger pixelWidth API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0));
@property (readonly, assign, nonatomic) NSInteger pixelHeight API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0));
@property (readonly, copy, nonatomic, nullable) NSNumber *dataSize __attribute__((swift_private)) API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), visionos(27.0));
+ (nonnull NSArray<PHAssetResource *> *)assetResourcesForAsset:(nonnull PHAsset *)asset API_AVAILABLE(macos(10.15), ios(9), tvos(10));
+ (nonnull NSArray<PHAssetResource *> *)assetResourcesForLivePhoto:(nonnull PHLivePhoto *)livePhoto API_AVAILABLE(ios(9.1), macos(10.15), tvos(10));
+ (nullable PHAssetResource *)assetResourceForUploadJob:(nonnull PHAssetResourceUploadJob *)job __attribute__((swift_name("assetResource(forUploadJob:)"))) API_AVAILABLE(ios(27), macCatalyst(27), macos(27)) API_UNAVAILABLE(tvos, visionos, watchos);
@end

#ifdef __cplusplus
}
#endif
