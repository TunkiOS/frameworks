#pragma once
#include <os/availability.h>
#import <Vision/VNRequest.h>
#import <Vision/VNObservation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface VNDetectContoursRequest : VNImageBasedRequest
@property (readwrite, nonatomic) float contrastAdjustment;
@property (readwrite, nonatomic, strong, nullable) NSNumber *contrastPivot API_AVAILABLE(ios(15.0), macos(12.0), tvos(15.0));
@property (readwrite, nonatomic) BOOL detectsDarkOnLight;
@property (readwrite, nonatomic) BOOL detectDarkOnLight API_DEPRECATED("No longer supported.", ios(14.0, 14.0), macos(11.0, 11.0), tvos(14.0, 14.0));
@property (readwrite, nonatomic) NSUInteger maximumImageDimension;
@property (readonly, copy, nullable) NSArray<VNContoursObservation *> *results;
@end

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) static const NSUInteger VNDetectContourRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
