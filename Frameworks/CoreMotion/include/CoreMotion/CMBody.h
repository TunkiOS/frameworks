#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAvailability.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Something that can say what body it is the motion of.
__attribute__((visibility("default"))) API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), watchos(27.0), visionos(27.0))
@protocol CMBodyIdentifiable <NSObject>
@end

#ifdef __cplusplus
}
#endif
