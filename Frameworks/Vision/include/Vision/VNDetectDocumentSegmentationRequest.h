#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0))
@interface VNDetectDocumentSegmentationRequest : VNImageBasedRequest
@property (readonly, copy, nullable) NSArray<VNRectangleObservation *> *results;
@end

API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) static const NSUInteger VNDetectDocumentSegmentationRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
