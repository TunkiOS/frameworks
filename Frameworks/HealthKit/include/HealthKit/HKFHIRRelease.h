#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

typedef NSString *HKFHIRRelease __attribute__((swift_wrapper(enum)));

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern const HKFHIRRelease HKFHIRReleaseDSTU2 __attribute__((swift_name("dstu2"))) API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const HKFHIRRelease HKFHIRReleaseR4 __attribute__((swift_name("r4"))) API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(13.0)) API_UNAVAILABLE(watchos);
__attribute__((visibility("default"))) extern const HKFHIRRelease HKFHIRReleaseUnknown API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(13.0)) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
}
#endif
