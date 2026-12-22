#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAvailability.h>

/// Gets how many steps there were.
typedef void (^CMStepQueryHandler)(NSInteger, NSError * _Nullable) API_UNAVAILABLE(watchos, tvos);
/// Gets how many steps there were since the start.
typedef void (^CMStepUpdateHandler)(NSInteger, NSDate * _Nonnull __strong, NSError * _Nullable) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
extern "C" {
#endif

/// An older class that counts steps. `CMPedometer` has taken its place.
__attribute__((visibility("default"))) API_UNAVAILABLE(macos, watchos, tvos)
@interface CMStepCounter : NSObject
/// Whether steps can be counted.
+ (BOOL)isStepCountingAvailable;
/// Finds the steps between two dates.
- (void)queryStepCountStartingFrom:(nonnull NSDate *)start to:(nonnull NSDate *)end toQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMStepQueryHandler)handler;
/// Starts to count, and calls a handler each time there were some more steps.
- (void)startStepCountingUpdatesToQueue:(nonnull NSOperationQueue *)queue updateOn:(NSInteger)stepCounts withHandler:(nonnull CMStepUpdateHandler)handler;
/// Stops counting.
- (void)stopStepCountingUpdates;
@end

#ifdef __cplusplus
}
#endif
