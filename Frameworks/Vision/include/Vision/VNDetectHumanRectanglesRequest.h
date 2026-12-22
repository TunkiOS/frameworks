#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNObservation.h>

@class VNHumanObservation;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0))
@interface VNDetectHumanRectanglesRequest : VNImageBasedRequest
@property (nonatomic) BOOL upperBodyOnly API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@property (readonly, copy, nullable) NSArray<VNHumanObservation *> *results;
@end

API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) static const NSUInteger VNDetectHumanRectanglesRequestRevision1 = 1;
API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0)) static const NSUInteger VNDetectHumanRectanglesRequestRevision2 = 2;

#ifdef __cplusplus
}
#endif
