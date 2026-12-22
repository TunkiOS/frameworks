#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const GCProductCategoryDualSense API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryDualShock4 API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryMFi API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryXboxOne API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryHID API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
__attribute__((visibility("default"))) extern NSString *const GCProductCategorySpatialController API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0));
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryArcadeStick API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
__attribute__((visibility("default"))) extern NSString *const GCProductCategorySiriRemote1stGen API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern NSString *const GCProductCategorySiriRemote2ndGen API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryControlCenterRemote API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryUniversalElectronicsRemote API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryCoalescedRemote API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryMouse API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryKeyboard API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
__attribute__((visibility("default"))) extern NSString *const GCProductCategorySpatialStylus API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios, tvos);

#ifdef __cplusplus
}
#endif
