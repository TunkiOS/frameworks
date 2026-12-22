#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>
#import <GameController/GCDevice.h>

@class GCRacingWheelInput;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) extern NSString *const _Nonnull GCRacingWheelDidConnectNotification API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCRacingWheelDidDisconnectNotification API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);

API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos)
@interface GCRacingWheel : NSObject <GCDevice>
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic, class) NSSet<GCRacingWheel *> * _Nonnull connectedRacingWheels;
- (BOOL)acquireDeviceWithError:(NSError * _Nullable * _Nullable)error;
- (void)relinquishDevice;
@property (readonly, getter=isAcquired) BOOL acquired;
@property (readonly, strong) GCRacingWheelInput * _Nonnull wheelInput;
@property (readonly, getter=isSnapshot, atomic) BOOL snapshot;
- (nonnull GCRacingWheel *)capture;
@end

#ifdef __cplusplus
}
#endif
