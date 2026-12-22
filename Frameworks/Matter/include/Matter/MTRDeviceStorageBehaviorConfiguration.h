#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <Matter/MTRDefines.h>

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(17.6), macos(14.6), watchos(10.6), tvos(17.6))
@interface MTRDeviceStorageBehaviorConfiguration : NSObject <NSCopying>
+ (nonnull instancetype)configurationWithDefaultStorageBehavior;
+ (nonnull instancetype)configurationWithStorageBehaviorOptimizationDisabled;
+ (nonnull instancetype)configurationWithReportToPersistenceDelayTime:(NSTimeInterval)reportToPersistenceDelayTime reportToPersistenceDelayTimeMax:(NSTimeInterval)reportToPersistenceDelayTimeMax recentReportTimesMaxCount:(NSUInteger)recentReportTimesMaxCount timeBetweenReportsTooShortThreshold:(NSTimeInterval)timeBetweenReportsTooShortThreshold timeBetweenReportsTooShortMinThreshold:(NSTimeInterval)timeBetweenReportsTooShortMinThreshold reportToPersistenceDelayMaxMultiplier:(double)reportToPersistenceDelayMaxMultiplier deviceReportingExcessivelyIntervalThreshold:(NSTimeInterval)deviceReportingExcessivelyIntervalThreshold;
@property (assign, nonatomic) BOOL disableStorageBehaviorOptimization;
@property (assign, nonatomic) NSTimeInterval reportToPersistenceDelayTime;
@property (assign, nonatomic) NSTimeInterval reportToPersistenceDelayTimeMax;
@property (assign, nonatomic) NSUInteger recentReportTimesMaxCount;
@property (assign, nonatomic) NSTimeInterval timeBetweenReportsTooShortThreshold;
@property (assign, nonatomic) NSTimeInterval timeBetweenReportsTooShortMinThreshold;
@property (assign, nonatomic) double reportToPersistenceDelayMaxMultiplier;
@property (assign, nonatomic) NSTimeInterval deviceReportingExcessivelyIntervalThreshold;
@end

#ifdef __cplusplus
}
#endif
