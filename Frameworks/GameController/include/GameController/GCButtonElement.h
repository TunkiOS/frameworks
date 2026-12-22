#pragma once
#include <os/availability.h>
#import <GameController/GCPhysicalInputElement.h>
#import <GameController/GCLinearInput.h>
#import <GameController/GCPressedStateInput.h>
#import <GameController/GCTouchedStateInput.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCButtonElement <GCPhysicalInputElement>
@property (readonly) id<GCPressedStateInput,GCLinearInput> _Nonnull pressedInput;
@property (readonly, nullable) id<GCTouchedStateInput> touchedInput;
@property (readonly, nullable) id<GCLinearInput> forceInput API_AVAILABLE(ios(26.0), macos(26.0), tvos(26.0), visionos(26.0));
@end

#ifdef __cplusplus
}
#endif
