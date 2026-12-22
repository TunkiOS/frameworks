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

__attribute__((swift_private)) __attribute__((visibility("default"))) API_AVAILABLE(macos(14.0), ios(17.0)) API_UNAVAILABLE(watchos, tvos, visionos)
@interface CLMonitor : NSObject
+ (void)requestMonitorWithConfiguration:(nonnull CLMonitorConfiguration *)config completion:(nonnull void (^)(CLMonitor * _Nonnull))completionHandler __attribute__((swift_private)) __attribute__((swift_async(not_swift_private, 2)));
@property (readonly, nonatomic) NSString * _Nonnull name;
@property (readonly, nonatomic) NSArray<NSString *> * _Nonnull monitoredIdentifiers;
- (void)addConditionForMonitoring:(nonnull CLCondition *)condition identifier:(nonnull NSString *)identifier;
- (void)addConditionForMonitoring:(nonnull CLCondition *)condition identifier:(nonnull NSString *)identifier assumedState:(CLMonitoringState)state;
- (void)removeConditionFromMonitoringWithIdentifier:(nonnull NSString *)identifier;
- (nullable CLMonitoringRecord *)monitoringRecordForIdentifier:(nonnull NSString *)identifier;
- (nonnull instancetype)init __attribute__((unavailable));
+ (nonnull instancetype)new __attribute__((unavailable));
@end

#ifdef __cplusplus
}
#endif
