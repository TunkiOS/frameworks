#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(26.2), macos(26.2), tvos(26.2), visionos(26.2))
@protocol GCPhysicalInputExtents <NSObject>
@property (readonly) double scaledValue;
@property (readonly) double minimumValue;
@property (readonly) double maximumValue;
@end

#ifdef __cplusplus
}
#endif
