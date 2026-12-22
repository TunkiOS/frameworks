#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreMotion/CMAvailability.h>

typedef void (^CMStepQueryHandler)(NSInteger, NSError * _Nullable) API_UNAVAILABLE(watchos, tvos);
typedef void (^CMStepUpdateHandler)(NSInteger, NSDate * _Nonnull __strong, NSError * _Nullable) API_UNAVAILABLE(watchos);

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_UNAVAILABLE(macos, watchos, tvos)
@interface CMStepCounter : NSObject
+ (BOOL)isStepCountingAvailable;
- (void)queryStepCountStartingFrom:(nonnull NSDate *)start to:(nonnull NSDate *)end toQueue:(nonnull NSOperationQueue *)queue withHandler:(nonnull CMStepQueryHandler)handler;
- (void)startStepCountingUpdatesToQueue:(nonnull NSOperationQueue *)queue updateOn:(NSInteger)stepCounts withHandler:(nonnull CMStepUpdateHandler)handler;
- (void)stopStepCountingUpdates;
@end

#ifdef __cplusplus
}
#endif
