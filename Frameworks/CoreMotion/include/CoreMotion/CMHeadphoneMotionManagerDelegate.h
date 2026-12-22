#pragma once
#include <os/availability.h>
#import <Availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMHeadphoneMotionManager.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(14.0), macos(14.0), watchos(7.0)) API_UNAVAILABLE(tvos, visionos)
@protocol CMHeadphoneMotionManagerDelegate <NSObject>
@optional
- (void)headphoneMotionManagerDidConnect:(nonnull CMHeadphoneMotionManager *)manager;
- (void)headphoneMotionManagerDidDisconnect:(nonnull CMHeadphoneMotionManager *)manager;
@end

#ifdef __cplusplus
}
#endif
