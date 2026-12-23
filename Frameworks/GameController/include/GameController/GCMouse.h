#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>
#import <GameController/GCDevice.h>

@class GCMouseInput;

#ifdef __cplusplus
extern "C" {
#endif

/// A mouse was connected.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCMouseDidConnectNotification API_AVAILABLE(macos(11.0), ios(14.0));
/// A mouse is gone.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCMouseDidDisconnectNotification API_AVAILABLE(macos(11.0), ios(14.0));
/// Another mouse is being used.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCMouseDidBecomeCurrentNotification API_AVAILABLE(macos(11.0), ios(14.0));
/// A mouse is no longer the one being used.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCMouseDidStopBeingCurrentNotification API_AVAILABLE(macos(11.0), ios(14.0));

/// A mouse.
API_AVAILABLE(macos(11.0), ios(14.0))
@interface GCMouse : NSObject <GCDevice>
/// Its movement and buttons.
@property (readonly, nonatomic, strong, nullable) GCMouseInput *mouseInput;
/// The one that was used last.
@property (readonly, atomic, strong, class, nullable) GCMouse *current;
/// All that are connected.
+ (nonnull NSArray<GCMouse *> *)mice;
@end

#ifdef __cplusplus
}
#endif
