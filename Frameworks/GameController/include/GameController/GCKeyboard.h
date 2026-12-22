#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>
#import <GameController/GCDevice.h>

@class GCKeyboardInput;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull GCKeyboardDidConnectNotification API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCKeyboardDidDisconnectNotification API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0));

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCKeyboard : NSObject <GCDevice>
@property (readonly, nonatomic, strong, nullable) GCKeyboardInput *keyboardInput API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@property (readonly, atomic, strong, class, nullable) GCKeyboard *coalescedKeyboard API_AVAILABLE(ios(14.0), macos(11.0), tvos(14.0));
@end

#ifdef __cplusplus
}
#endif
