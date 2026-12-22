#pragma once
#include <os/availability.h>
#import <Vision/VNStatefulRequest.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0))
@interface VNTrackTranslationalImageRegistrationRequest : VNStatefulRequest
- (nonnull instancetype)init;
- (nonnull instancetype)initWithCompletionHandler:(nullable VNRequestCompletionHandler)completionHandler;
@property (readonly, copy, nullable) NSArray<VNImageTranslationAlignmentObservation *> *results;
@end

API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0)) static const NSUInteger VNTrackTranslationalImageRegistrationRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
