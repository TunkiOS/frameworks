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

/// How to open a monitor.
__attribute__((swift_private)) __attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLMonitorConfiguration : NSObject
/// Its name.
@property (readonly) NSString * _Nonnull name;
/// The queue that the handler is called on.
@property (readonly) dispatch_queue_t _Nonnull queue;
/// Called when a condition is met, or no longer is.
@property (readonly, nonatomic) void (^ _Nonnull eventHandler)(CLMonitor * _Nonnull __strong, CLMonitoringEvent * _Nonnull);
/// Makes one.
+ (nonnull CLMonitorConfiguration *)configWithMonitorName:(nonnull NSString *)name queue:(nonnull dispatch_queue_t)queue eventHandler:(nonnull void (^)(CLMonitor * _Nonnull __strong, CLMonitoringEvent * _Nonnull))eventHandler;
@end

#ifdef __cplusplus
}
#endif
