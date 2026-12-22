#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

typedef NSString *MLModelMetadataKey __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

extern const MLModelMetadataKey MLModelDescriptionKey API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
extern const MLModelMetadataKey MLModelVersionStringKey API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
extern const MLModelMetadataKey MLModelAuthorKey API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
extern const MLModelMetadataKey MLModelLicenseKey API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));
extern const MLModelMetadataKey MLModelCreatorDefinedKey API_AVAILABLE(macos(10.13), ios(11.0), watchos(4.0), tvos(11.0));

#ifdef __cplusplus
}
#endif
