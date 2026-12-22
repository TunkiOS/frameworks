#pragma once
#include <os/availability.h>
#import <Photos/PHChangeRequest.h>

@class PHAssetResource;
@class PHAssetResourceUploadJob;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.1), macCatalyst(27.0), macos(27.0)) API_UNAVAILABLE(tvos, visionos, watchos)
@interface PHAssetResourceUploadJobChangeRequest : PHChangeRequest
+ (void)createJobWithDestination:(nonnull NSURLRequest *)destination resource:(nonnull PHAssetResource *)resource __attribute__((swift_name("createJob(destination:resource:)"))) API_DEPRECATED("No longer supported.", ios(26.1, 26.4));
+ (nonnull instancetype)creationRequestForJobWithDestination:(nonnull NSURLRequest *)destination resource:(nonnull PHAssetResource *)resource __attribute__((swift_name("creationRequestForJob(destination:resource:)"))) API_AVAILABLE(ios(26.4));
+ (nonnull instancetype)creationRequestForDownloadJobWithResource:(nonnull PHAssetResource *)resource __attribute__((swift_name("creationRequestForDownloadJob(resource:)"))) API_AVAILABLE(ios(26.4));
@property (readonly, nonatomic, strong, nullable) PHObjectPlaceholder *placeholderForCreatedAssetResourceUploadJob;
+ (nullable instancetype)changeRequestForUploadJob:(nonnull PHAssetResourceUploadJob *)job;
- (void)acknowledge;
- (void)retryWithDestination:(nullable NSURLRequest *)destination __attribute__((swift_name("retry(destination:)")));
- (void)cancel API_AVAILABLE(ios(26.4));
@end

#ifdef __cplusplus
}
#endif
