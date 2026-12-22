#pragma once
#include <os/availability.h>
#import <Vision/VNTargetedImageRequest.h>
#import <Vision/VNObservation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNImageRegistrationRequest : VNTargetedImageRequest
@end

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNTranslationalImageRegistrationRequest : VNImageRegistrationRequest
@property (readonly, copy, nullable) NSArray<VNImageTranslationAlignmentObservation *> *results;
@end

API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) static const NSUInteger VNTranslationalImageRegistrationRequestRevision1 = 1;

API_AVAILABLE(macos(10.13), ios(11.0), tvos(11.0))
@interface VNHomographicImageRegistrationRequest : VNImageRegistrationRequest
@property (readonly, copy, nullable) NSArray<VNImageHomographicAlignmentObservation *> *results;
@end

API_AVAILABLE(macos(10.14), ios(12.0), tvos(12.0)) static const NSUInteger VNHomographicImageRegistrationRequestRevision1 = 1;

#ifdef __cplusplus
}
#endif
