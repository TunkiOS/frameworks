#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNObservation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNDetectFaceRectanglesRequest : VNImageBasedRequest
@property (readonly, copy, nullable) NSArray<VNFaceObservation *> *results;
@end

API_DEPRECATED("No longer supported.", macos(10.14, 13.0), ios(12.0, 16.0), tvos(12.0, 16.0)) static const NSUInteger VNDetectFaceRectanglesRequestRevision1 = 1;
API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) static const NSUInteger VNDetectFaceRectanglesRequestRevision2 = 2;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) static const NSUInteger VNDetectFaceRectanglesRequestRevision3 = 3;

#ifdef __cplusplus
}
#endif
