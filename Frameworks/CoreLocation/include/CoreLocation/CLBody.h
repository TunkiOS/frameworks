#pragma once
#include <os/availability.h>
#import <CoreLocation/CLAvailability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(27.0), macos(27.0), tvos(27.0), watchos(27.0), visionos(27.0))
@protocol CLBodyIdentifiable <NSObject>
@end

#ifdef __cplusplus
}
#endif
