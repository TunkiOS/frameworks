#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNObservation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0))
@interface VNCalculateImageAestheticsScoresRequest : VNImageBasedRequest
@property (readonly, copy, nullable) NSArray<VNImageAestheticsScoresObservation *> *results;
@end

API_AVAILABLE(macos(15.0), ios(18.0), tvos(18.0), visionos(2.0)) static const NSUInteger VNCalculateImageAestheticsScoresRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
