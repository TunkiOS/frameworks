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

/// A direction pad or stick.
API_AVAILABLE(ios(16.0), macos(13.0), tvos(16.0))
@protocol GCDirectionPadElement <GCPhysicalInputElement>
/// Both directions together.
@property (readonly) id<GCAxis2DInput> _Nonnull xyAxes API_AVAILABLE(ios(17.4), macos(14.3), tvos(17.4), visionos(1.1));
/// How far it is moved across.
@property (readonly) id<GCAxisInput> _Nonnull xAxis;
/// How far it is moved up.
@property (readonly) id<GCAxisInput> _Nonnull yAxis;
/// Whether it is moved up.
@property (readonly) id<GCLinearInput,GCPressedStateInput> _Nonnull up;
/// Whether it is moved down.
@property (readonly) id<GCLinearInput,GCPressedStateInput> _Nonnull down;
/// Whether it is moved left.
@property (readonly) id<GCLinearInput,GCPressedStateInput> _Nonnull left;
/// Whether it is moved right.
@property (readonly) id<GCLinearInput,GCPressedStateInput> _Nonnull right;
@end

#ifdef __cplusplus
}
#endif
