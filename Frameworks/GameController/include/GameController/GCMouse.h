#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>
#import <GameController/GCDevice.h>

@class GCMouseInput;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull GCMouseDidConnectNotification API_AVAILABLE(macos(11.0), ios(14.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCMouseDidDisconnectNotification API_AVAILABLE(macos(11.0), ios(14.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCMouseDidBecomeCurrentNotification API_AVAILABLE(macos(11.0), ios(14.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCMouseDidStopBeingCurrentNotification API_AVAILABLE(macos(11.0), ios(14.0));

API_AVAILABLE(macos(11.0), ios(14.0))
@interface GCMouse : NSObject <GCDevice>
@property (readonly, nonatomic, strong, nullable) GCMouseInput *mouseInput;
@property (readonly, atomic, strong, class, nullable) GCMouse *current;
+ (nonnull NSArray<GCMouse *> *)mice;
@end

#ifdef __cplusplus
}
#endif
