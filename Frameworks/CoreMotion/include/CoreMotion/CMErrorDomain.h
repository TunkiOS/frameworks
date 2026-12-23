#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The domain of this framework's errors.
__attribute__((visibility("default"))) extern NSString *const _Nonnull CMErrorDomain API_AVAILABLE(macos(12.0), ios(4.0));

#ifdef __cplusplus
}
#endif
