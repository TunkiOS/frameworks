#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <GameController/GCExtern.h>
#import <GameController/GCDevice.h>

@class GCRacingWheelInput;

#ifdef __cplusplus
extern "C" {
#endif

/// A steering wheel was connected.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCRacingWheelDidConnectNotification API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);
/// A steering wheel is gone.
__attribute__((visibility("default"))) extern NSString *const _Nonnull GCRacingWheelDidDisconnectNotification API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos);

/// A steering wheel with its pedals.
API_AVAILABLE(macos(13.0), macCatalyst(16.0)) API_UNAVAILABLE(ios, tvos)
@interface GCRacingWheel : NSObject <GCDevice>
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// All that are connected.
@property (readonly, nonatomic, class) NSSet<GCRacingWheel *> * _Nonnull connectedRacingWheels;
/// Takes the wheel for this program, and returns whether that worked. It gives no input before.
- (BOOL)acquireDeviceWithError:(NSError * _Nullable * _Nullable)error;
/// Gives the wheel back.
- (void)relinquishDevice;
/// Whether this program has it.
@property (readonly, getter=isAcquired) BOOL acquired;
/// Its parts.
@property (readonly, strong) GCRacingWheelInput * _Nonnull wheelInput;
/// Whether this is a state that no longer changes.
@property (readonly, getter=isSnapshot, atomic) BOOL snapshot;
/// The wheel as it is now.
- (nonnull GCRacingWheel *)capture;
@end

#ifdef __cplusplus
}
#endif
