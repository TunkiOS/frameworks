#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What a value is in real units.
API_AVAILABLE(ios(26.2), macos(26.2), tvos(26.2), visionos(26.2))
@protocol GCPhysicalInputExtents <NSObject>
/// The value in those units.
@property (readonly) double scaledValue;
/// What 0 stands for.
@property (readonly) double minimumValue;
/// What 1 stands for.
@property (readonly) double maximumValue;
@end

#ifdef __cplusplus
}
#endif
