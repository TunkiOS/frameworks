#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNObservation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNDetectRectanglesRequest : VNImageBasedRequest
@property (assign, readwrite, nonatomic) VNAspectRatio minimumAspectRatio;
@property (assign, readwrite, nonatomic) VNAspectRatio maximumAspectRatio;
@property (assign, readwrite, nonatomic) VNDegrees quadratureTolerance;
@property (assign, readwrite, nonatomic) float minimumSize;
@property (assign, readwrite, nonatomic) VNConfidence minimumConfidence;
@property (assign, readwrite, nonatomic) NSUInteger maximumObservations;
@property (readonly, copy, nullable) NSArray<VNRectangleObservation *> *results;
@end

API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) static const NSUInteger VNDetectRectanglesRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
