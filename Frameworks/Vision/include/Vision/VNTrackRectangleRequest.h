#pragma once
#include <os/availability.h>
#import <Vision/VNTrackingRequest.h>

@class VNRectangleObservation;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNTrackRectangleRequest : VNTrackingRequest
- (nonnull instancetype)initWithRectangleObservation:(nonnull VNRectangleObservation *)observation;
- (nonnull instancetype)initWithRectangleObservation:(nonnull VNRectangleObservation *)observation completionHandler:(nullable VNRequestCompletionHandler)completionHandler __attribute__((objc_designated_initializer));
- (nonnull instancetype)init __attribute__((unavailable));
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler __attribute__((unavailable));
@end

API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) static const NSUInteger VNTrackRectangleRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
