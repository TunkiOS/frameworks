#pragma once
#include <os/availability.h>
#import <GameController/GCExtern.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GCDeviceBatteryState : NSInteger;
typedef enum GCDeviceBatteryState GCDeviceBatteryState;

/// What a battery does.
enum __attribute__((swift_name("GCDeviceBattery.State"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) GCDeviceBatteryState : NSInteger {
    /// It isn't known.
    GCDeviceBatteryStateUnknown = -1,
    /// It is being used.
    GCDeviceBatteryStateDischarging,
    /// It is being charged.
    GCDeviceBatteryStateCharging,
    /// It is full.
    GCDeviceBatteryStateFull
};

/// The battery of a device.
API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCDeviceBattery : NSObject
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// How full it is, from 0 to 1.
@property (readonly, nonatomic) float batteryLevel;
/// What it does.
@property (readonly, nonatomic) GCDeviceBatteryState batteryState;
@end

#ifdef __cplusplus
}
#endif
