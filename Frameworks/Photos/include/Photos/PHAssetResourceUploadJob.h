#pragma once
#include <os/availability.h>
#import <Photos/PHObject.h>
#import <Photos/PhotosTypes.h>

@class PHAssetResource;
@class PHFetchOptions;
@class PHFetchResult<__covariant ObjectType>;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.1), macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(tvos, visionos, watchos)
@interface PHAssetResourceUploadJob : PHObject
@property (readonly, class) NSInteger jobLimit;
@property (readonly, strong) PHAssetResource *resource API_DEPRECATED("No longer supported.", ios(26.1, 100000.0)) API_UNAVAILABLE(macCatalyst, macos);
@property (readonly, strong) NSURLRequest * _Nonnull destination;
@property (readonly, copy, nullable) NSDictionary<NSString *,NSString *> *responseHeaderFields API_AVAILABLE(ios(26.4));
@property (readonly) PHAssetResourceUploadJobState state;
@property (readonly) PHAssetResourceUploadJobType type;
@property (readonly, nullable) NSError *error API_AVAILABLE(ios(26.4));
+ (nonnull PHFetchResult<PHAssetResourceUploadJob *> *)fetchJobsWithAction:(PHAssetResourceUploadJobAction)action options:(nullable PHFetchOptions *)options __attribute__((swift_name("fetchJobs(action:options:)")));
@end

#ifdef __cplusplus
}
#endif
