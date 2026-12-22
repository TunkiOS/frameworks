#pragma once
#include <os/availability.h>
#import <GameController/GCPhysicalInputElement.h>
#import <GameController/GCSwitchPositionInput.h>
#import <GameController/GCRelativeInput.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos)
@interface GCGearShifterElement : NSObject <GCPhysicalInputElement>
@property (readonly, nullable) id<GCSwitchPositionInput> patternInput;
@property (readonly, nullable) id<GCRelativeInput> sequentialInput;
@end

#ifdef __cplusplus
}
#endif
