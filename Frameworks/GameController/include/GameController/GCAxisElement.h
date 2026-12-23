#pragma once
#include <os/availability.h>
#import <GameController/GCPhysicalInputElement.h>
#import <GameController/GCAxisInput.h>
#import <GameController/GCRelativeInput.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A part of a device that moves along a line.
API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCAxisElement <GCPhysicalInputElement>
/// Where it is, if it has a place.
@property (readonly, nullable) id<GCAxisInput> absoluteInput;
/// How far it was moved, if it has no place.
@property (readonly) id<GCRelativeInput> _Nonnull relativeInput;
@end

#ifdef __cplusplus
}
#endif
