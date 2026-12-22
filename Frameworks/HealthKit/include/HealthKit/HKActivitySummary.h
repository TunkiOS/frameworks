#pragma once
#include <os/availability.h>
#import <Foundation/Foundation.h>
#import <HealthKit/HKDefines.h>

@class HKQuantity;

#ifdef __cplusplus
extern "C" {
#endif

__attribute__((visibility("default"))) API_AVAILABLE(ios(9.3), watchos(2.2), macCatalyst(13.0), macos(13.0))
@interface HKActivitySummary : NSObject <NSSecureCoding, NSCopying>
- (nonnull NSDateComponents *)dateComponentsForCalendar:(nonnull NSCalendar *)calendar;
@property (assign, nonatomic) HKActivityMoveMode activityMoveMode API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(13.0), watchos(7.0));
@property (getter=isPaused, assign, nonatomic) BOOL paused API_AVAILABLE(ios(18.0), macCatalyst(18.0), macos(15.0), watchos(11.0), visionos(2.0));
@property (nonatomic, strong) HKQuantity * _Nonnull activeEnergyBurned;
@property (nonatomic, strong) HKQuantity * _Nonnull appleMoveTime API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(13.0), watchos(7.0));
@property (nonatomic, strong) HKQuantity * _Nonnull appleExerciseTime;
@property (nonatomic, strong) HKQuantity * _Nonnull appleStandHours;
@property (nonatomic, strong) HKQuantity * _Nonnull activeEnergyBurnedGoal;
@property (nonatomic, strong) HKQuantity * _Nonnull appleMoveTimeGoal API_AVAILABLE(ios(14.0), macCatalyst(14.0), macos(13.0), watchos(7.0));
@property (nonatomic, strong) HKQuantity * _Nonnull appleExerciseTimeGoal API_DEPRECATED("No longer supported.", ios(9.3, 100000.0), watchos(2.2, 100000.0));
@property (nonatomic, strong, nullable) HKQuantity *exerciseTimeGoal API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), watchos(9.0));
@property (nonatomic, strong) HKQuantity * _Nonnull appleStandHoursGoal API_DEPRECATED("No longer supported.", ios(9.3, 100000.0), watchos(2.2, 100000.0));
@property (nonatomic, strong, nullable) HKQuantity *standHoursGoal API_AVAILABLE(ios(16.0), macCatalyst(16.0), macos(13.0), watchos(9.0));
@end

__attribute__((visibility("default"))) extern NSString *const _Nonnull HKPredicateKeyPathDateComponents API_AVAILABLE(ios(9.3), watchos(2.2), macCatalyst(13.0), macos(13.0));

#ifdef __cplusplus
}
#endif
