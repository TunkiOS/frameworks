#pragma once
#include <os/availability.h>
#import <GameController/GCPhysicalInputElement.h>
#import <GameController/GCAxisInput.h>
#import <GameController/GCRelativeInput.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCAxisElement <GCPhysicalInputElement>
@property (readonly, nullable) id<GCAxisInput> absoluteInput;
@property (readonly) id<GCRelativeInput> _Nonnull relativeInput;
@end

#ifdef __cplusplus
}
#endif
