#pragma once
#include <os/availability.h>
#import <GameController/GCPhysicalInputElement.h>
#import <GameController/GCAxisElement.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The wheel itself.
API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos)
@interface GCSteeringWheelElement : NSObject <GCAxisElement>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// How far it can be turned from one end to the other, in degrees.
@property (readonly) float maximumDegreesOfRotation;
@end

#ifdef __cplusplus
}
#endif
