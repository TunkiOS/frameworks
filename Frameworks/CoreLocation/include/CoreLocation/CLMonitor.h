#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <CoreLocation/CLAvailability.h>
#import <CoreLocation/CLCondition.h>
#import <CoreLocation/CLMonitoringRecord.h>
#import <CoreLocation/CLMonitorConfiguration.h>

#ifdef __cplusplus
extern "C" {
#endif

/// Watches conditions, even after the program was ended.
__attribute__((swift_private)) __attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLMonitor : NSObject
/// Opens the monitor with a name, or makes it.
+ (void)requestMonitorWithConfiguration:(nonnull CLMonitorConfiguration *)config completion:(nonnull void (^)(CLMonitor * _Nonnull))completionHandler __attribute__((swift_private)) __attribute__((swift_async(not_swift_private, 2)));
/// Its name.
@property (readonly, nonatomic) NSString * _Nonnull name;
/// What it watches.
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull monitoredIdentifiers;
/// Starts to watch a condition.
- (void)addConditionForMonitoring:(nonnull CLCondition *)condition identifier:(nonnull NSString *)identifier;
/// Starts to watch a condition that is taken to be met, or not.
- (void)addConditionForMonitoring:(nonnull CLCondition *)condition identifier:(nonnull NSString *)identifier assumedState:(CLMonitoringState)state;
/// Stops watching a condition.
- (void)removeConditionFromMonitoringWithIdentifier:(nonnull NSString *)identifier;
/// What is known of a condition, or nil.
- (nullable CLMonitoringRecord *)monitoringRecordForIdentifier:(nonnull NSString *)identifier;
/// Not for programs.
- (nonnull instancetype)init __attribute__((unavailable));
/// Not for programs.
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
