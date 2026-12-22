#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNObservation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface VNGenerateForegroundInstanceMaskRequest : VNImageBasedRequest
@property (readonly, copy, nullable) NSArray<VNInstanceMaskObservation *> *results;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) static const NSUInteger VNGenerateForegroundInstanceMaskRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
