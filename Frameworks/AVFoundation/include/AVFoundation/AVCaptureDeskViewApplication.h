#pragma once
#include <os/availability.h>
#import <AVFoundation/AVBase.h>
#import <Foundation/Foundation.h>

@class AVCaptureDeskViewApplicationLaunchConfiguration;

#ifdef __cplusplus
extern "C" {
#endif

API_AVAILABLE(macos(13.0), macCatalyst(16.1)) API_UNAVAILABLE(ios, tvos, watchos, visionos)
@interface AVCaptureDeskViewApplication : NSObject
- (void)presentWithCompletionHandler:(nullable void (^)(NSError * _Nullable))completionHandler API_AVAILABLE(macos(13.0), macCatalyst(16.1)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
- (void)presentWithLaunchConfiguration:(nonnull AVCaptureDeskViewApplicationLaunchConfiguration *)launchConfiguration completionHandler:(nullable void (^)(NSError * _Nullable))completionHandler __attribute__((swift_name("present(launchConfiguration:completionHandler:)"))) API_AVAILABLE(macos(13.0), macCatalyst(16.1)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@end

API_AVAILABLE(macos(13.0), macCatalyst(16.1)) API_UNAVAILABLE(ios, tvos, watchos, visionos) __attribute__((swift_name("AVCaptureDeskViewApplication.LaunchConfiguration")))
@interface AVCaptureDeskViewApplicationLaunchConfiguration : NSObject
@property CGRect mainWindowFrame API_AVAILABLE(macCatalyst(16.1), macos(13.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@property BOOL requiresSetUpModeCompletion API_AVAILABLE(macCatalyst(16.1), macos(13.0)) API_UNAVAILABLE(ios, tvos, watchos, visionos);
@end

#ifdef __cplusplus
}
#endif
