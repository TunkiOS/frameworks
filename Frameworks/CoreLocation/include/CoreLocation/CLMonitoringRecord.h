#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>
#import <CoreLocation/CLCondition.h>
#import <CoreLocation/CLMonitoringEvent.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_private)) __attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLMonitoringRecord : NSObject <NSSecureCoding>
@property (readonly, strong) __kindof CLCondition * _Nonnull condition;
@property (readonly, strong) CLMonitoringEvent * _Nonnull lastEvent;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
