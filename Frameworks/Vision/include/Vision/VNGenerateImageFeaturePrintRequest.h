#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNObservation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0))
@interface VNGenerateImageFeaturePrintRequest : VNImageBasedRequest
@property (assign, readwrite, nonatomic) VNImageCropAndScaleOption imageCropAndScaleOption;
@property (readonly, copy, nullable) NSArray<VNFeaturePrintObservation *> *results;
@end

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) static const NSUInteger VNGenerateImageFeaturePrintRequestRevision1 = 1;
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) static const NSUInteger VNGenerateImageFeaturePrintRequestRevision2 = 2;

#ifdef __cplusplus
}
#endif
