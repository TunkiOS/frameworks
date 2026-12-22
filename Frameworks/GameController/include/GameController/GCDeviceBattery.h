#pragma once
#include <os/availability.h>
#import <GameController/GCExtern.h>
#import <Foundation/Foundation.h>

#ifdef __cplusplus
extern "C" {
#endif

enum __attribute__((enum_extensibility(open))) GCDeviceBatteryState : NSInteger;
typedef enum GCDeviceBatteryState GCDeviceBatteryState;

enum __attribute__((swift_name("GCDeviceBattery.State"))) API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0)) GCDeviceBatteryState : NSInteger {
    GCDeviceBatteryStateUnknown = -1,
    GCDeviceBatteryStateDischarging,
    GCDeviceBatteryStateCharging,
    GCDeviceBatteryStateFull
};

API_AVAILABLE(macos(11.0), ios(14.0), tvos(14.0))
@interface GCDeviceBattery : NSObject
- (nonnull instancetype)init __attribute__((unavailable));
@property (readonly, nonatomic) float batteryLevel;
@property (readonly, nonatomic) GCDeviceBatteryState batteryState;
@end

#ifdef __cplusplus
}
#endif
