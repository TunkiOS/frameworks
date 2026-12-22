#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>

#ifdef __cplusplus
extern "C" {
#endif

/// A PlayStation 5 controller.
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryDualSense API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// A PlayStation 4 controller.
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryDualShock4 API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// A controller made for Apple's devices.
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryMFi API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// An Xbox controller.
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryXboxOne API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// Any other controller.
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryHID API_AVAILABLE(macos(13.0), ios(16.0), tvos(16.0));
/// A controller whose place in space is known.
__attribute__((visibility("default"))) extern NSString *const GCProductCategorySpatialController API_AVAILABLE(macos(26.0), ios(26.0), tvos(26.0), visionos(26.0));
/// An arcade stick.
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryArcadeStick API_AVAILABLE(macos(14.0), ios(17.0), tvos(17.0));
/// The first remote of the Apple TV with a touch surface.
__attribute__((visibility("default"))) extern NSString *const GCProductCategorySiriRemote1stGen API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// The second remote of the Apple TV with a touch surface.
__attribute__((visibility("default"))) extern NSString *const GCProductCategorySiriRemote2ndGen API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// The remote in an iPhone's Control Center.
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryControlCenterRemote API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// A remote of a cable company.
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryUniversalElectronicsRemote API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// All remotes as one.
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryCoalescedRemote API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// A mouse.
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryMouse API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// A keyboard.
__attribute__((visibility("default"))) extern NSString *const GCProductCategoryKeyboard API_AVAILABLE(macos(12.0), ios(15.0), tvos(15.0));
/// A pen whose place in space is known.
__attribute__((visibility("default"))) extern NSString *const GCProductCategorySpatialStylus API_AVAILABLE(visionos(26.0)) API_UNAVAILABLE(macos, ios, tvos);

#ifdef __cplusplus
}
#endif
