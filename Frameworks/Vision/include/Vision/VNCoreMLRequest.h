#pragma once
#include <os/availability.h>
#import <CoreML/CoreML.h>
#import <Vision/VNRequest.h>
#import <Vision/VNTypes.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNCoreMLModel : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
+ (nullable instancetype)modelForMLModel:(nonnull MLModel *)model error:(NSError * _Nullable * _Nullable)error;
@property (readwrite, copy, nonatomic) NSString * _Nonnull inputImageFeatureName API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
@property (readwrite, nonatomic, strong, nullable) id<MLFeatureProvider> featureProvider API_AVAILABLE(ios(13.0), macos(10.15), tvos(13.0));
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNCoreMLRequest : VNImageBasedRequest
@property (readonly, nonatomic) VNCoreMLModel * _Nonnull model;
@property (nonatomic) VNImageCropAndScaleOption imageCropAndScaleOption;
- (nonnull instancetype)initWithModel:(nonnull VNCoreMLModel *)model;
- (nonnull instancetype)initWithModel:(nonnull VNCoreMLModel *)model completionHandler:(nullable VNRequestCompletionHandler)completionHandler __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) static const NSUInteger VNCoreMLRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
