#pragma once
#include <os/availability.h>
#import <TargetConditionals.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Shows a short text at the top.
API_DEPRECATED("No longer supported.", ios(5.0, 17.0), tvos(9.0, 16.1), macos(10.8, 14.0))
@interface GKNotificationBanner : NSObject
/// Shows one, and calls a handler when it is gone.
+ (void)showBannerWithTitle:(nullable NSString *)title message:(nullable NSString *)message completionHandler:(void (^ _Nullable)(void))completionHandler API_DEPRECATED("No longer supported.", ios(5.0, 16.1), tvos(9.0, 16.1), macos(10.8, 13.0));
/// Shows one for some seconds.
+ (void)showBannerWithTitle:(nullable NSString *)title message:(nullable NSString *)message duration:(NSTimeInterval)duration completionHandler:(void (^ _Nullable)(void))completionHandler API_DEPRECATED("No longer supported.", ios(5.0, 16.1), tvos(9.0, 16.1), macos(10.8, 13.0));
@end

#ifdef __cplusplus
}
#endif
