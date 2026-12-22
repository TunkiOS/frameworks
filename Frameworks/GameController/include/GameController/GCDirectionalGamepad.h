#pragma once
#include <os/availability.h>
#import <GameController/GCMicroGamepad.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull GCInputDirectionalDpad API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5));
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCInputDirectionalTouchSurfaceButton API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCInputDirectionalCardinalDpad API_AVAILABLE(macos(11.3), ios(14.5), tvos(14.5));
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCInputDirectionalCenterButton API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));

API_AVAILABLE(macos(11.1), ios(14.3), tvos(14.3))
@interface GCDirectionalGamepad : GCMicroGamepad
@end

#ifdef __cplusplus
}
#endif
