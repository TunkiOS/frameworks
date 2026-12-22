#pragma once
#include <os/availability.h>
#import <GameController/GCPhysicalInputElement.h>
#import <GameController/GCSwitchPositionInput.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCSwitchElement <GCPhysicalInputElement>
@property (readonly) id<GCSwitchPositionInput> _Nonnull positionInput;
@end

#ifdef __cplusplus
}
#endif
