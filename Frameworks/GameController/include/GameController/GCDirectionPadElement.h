#pragma once
#include <os/availability.h>
#import <GameController/GCPhysicalInputElement.h>
#import <GameController/GCLinearInput.h>
#import <GameController/GCAxisInput.h>
#import <GameController/GCAxis2DInput.h>
#import <GameController/GCPressedStateInput.h>

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCDirectionPadElement <GCPhysicalInputElement>
@property (readonly) id<GCAxis2DInput> _Nonnull xyAxes API_AVAILABLE(ios(17.4), macos(14.3), tvos(17.4), visionos(1.1));
@property (readonly) id<GCAxisInput> _Nonnull xAxis;
@property (readonly) id<GCAxisInput> _Nonnull yAxis;
@property (readonly) id<GCLinearInput,GCPressedStateInput> _Nonnull up;
@property (readonly) id<GCLinearInput,GCPressedStateInput> _Nonnull down;
@property (readonly) id<GCLinearInput,GCPressedStateInput> _Nonnull left;
@property (readonly) id<GCLinearInput,GCPressedStateInput> _Nonnull right;
@end

#ifdef __cplusplus
}
#endif
