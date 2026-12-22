#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNFaceObservationAccepting.h>
#import <Vision/VNObservation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0))
@interface VNDetectFaceCaptureQualityRequest : VNImageBasedRequest <VNFaceObservationAccepting>
@property (readonly, copy, nullable) NSArray<VNFaceObservation *> *results;
@end

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) static const NSUInteger VNDetectFaceCaptureQualityRequestRevision1 = 1;
API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) static const NSUInteger VNDetectFaceCaptureQualityRequestRevision2 = 2;
API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) static const NSUInteger VNDetectFaceCaptureQualityRequestRevision3 = 3;

#ifdef __cplusplus
}
#endif
