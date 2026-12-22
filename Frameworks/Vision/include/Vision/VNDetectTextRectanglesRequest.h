#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNObservation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNDetectTextRectanglesRequest : VNImageBasedRequest
@property (assign, readwrite, nonatomic) BOOL reportCharacterBoxes;
@property (readonly, copy, nullable) NSArray<VNTextObservation *> *results;
@end

API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) static const NSUInteger VNDetectTextRectanglesRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
