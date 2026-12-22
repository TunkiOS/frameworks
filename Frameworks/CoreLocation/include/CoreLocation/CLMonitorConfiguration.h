#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>
#import <CoreLocation/CLCondition.h>

@class CLLocationManager;
@class CLMonitor;
@class CLMonitoringEvent;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((swift_private)) __attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLMonitorConfiguration : NSObject
@property (readonly) NSString * _Nonnull name;
@property (readonly) dispatch_queue_t _Nonnull queue;
@property (readonly, nonatomic) void (^ _Nonnull eventHandler)(CLMonitor * _Nonnull __strong, CLMonitoringEvent * _Nonnull);
+ (nonnull CLMonitorConfiguration *)configWithMonitorName:(nonnull NSString *)name queue:(nonnull dispatch_queue_t)queue eventHandler:(nonnull void (^)(CLMonitor * _Nonnull __strong, CLMonitoringEvent * _Nonnull))eventHandler;
@end

#ifdef __cplusplus
}
#endif
