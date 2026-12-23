#pragma once
#include <os/availability.h>
#import <GameController/GCMicroGamepad.h>

#ifdef __cplusplus
extern "C" {
#endif

/// The touch surface of a remote as a direction pad.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCInputDirectionalDpad API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5));
/// Pressing the touch surface of a remote.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCInputDirectionalTouchSurfaceButton API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// The ring of buttons on a remote.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCInputDirectionalCardinalDpad API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5));
/// The button in the middle of that ring.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCInputDirectionalCenterButton API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));

/// The parts of a remote with a ring of buttons.
API_AVAILABLE(macos(11.1), ios(14.3), tvos(14.3))
@interface GCDirectionalGamepad : GCMicroGamepad
@end

#ifdef __cplusplus
}
#endif
