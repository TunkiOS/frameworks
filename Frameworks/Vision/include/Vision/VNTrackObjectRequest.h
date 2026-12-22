#pragma once
#include <os/availability.h>
#import <Vision/VNTrackingRequest.h>

@class VNDetectedObjectObservation;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNTrackObjectRequest : VNTrackingRequest
- (nonnull instancetype)initWithDetectedObjectObservation:(nonnull VNDetectedObjectObservation *)observation;
- (nonnull instancetype)initWithDetectedObjectObservation:(nonnull VNDetectedObjectObservation *)observation completionHandler:(nullable VNRequestCompletionHandler)completionHandler;
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) static const NSUInteger VNTrackObjectRequestRevision1 = 1;
API_AVAILABLE(macos(10.15), ios(13.0), tvos(13.0)) static const NSUInteger VNTrackObjectRequestRevision2 = 2;

#ifdef __cplusplus
}
#endif
