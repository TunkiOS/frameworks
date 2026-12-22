#pragma once
#include <os/availability.h>
#import <GameController/GCPhysicalInputElement.h>
#import <GameController/GCAxisElement.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos)
@interface GCSteeringWheelElement : NSObject <GCAxisElement>
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly) float maximumDegreesOfRotation;
@end

#ifdef __cplusplus
}
#endif
