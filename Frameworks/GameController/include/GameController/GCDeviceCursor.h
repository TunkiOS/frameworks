#pragma once
#include <os/availability.h>
#import <GameController/GCControllerDirectionPad.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A direction pad that says where a pointer is.
API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCDeviceCursor : GCControllerDirectionPad
@end

#ifdef __cplusplus
}
#endif
