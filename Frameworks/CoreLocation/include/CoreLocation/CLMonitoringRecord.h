#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>
#import <CoreLocation/CLCondition.h>
#import <CoreLocation/CLMonitoringEvent.h>

#ifdef __cplusplus
extern "C" {
#endif

/// What is known of a condition.
__attribute__((swift_private)) __attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLMonitoringRecord : NSObject <NSSecureCoding>
/// The condition.
@property (readonly, strong) __kindof CLCondition * _Nonnull condition;
/// What last became of it.
@property (readonly, strong) CLMonitoringEvent * _Nonnull lastEvent;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
